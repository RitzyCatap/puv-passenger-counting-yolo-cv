from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, Field
from pathlib import Path
from threading import BoundedSemaphore
from psycopg.rows import dict_row
from psycopg import Error as DatabaseError

import base64
import binascii
import json
import logging
import os
import subprocess
import tempfile
import uuid

from db import get_connection
from app.core.authorization import get_current_user


router = APIRouter(
    prefix="/api/counting-records",
    tags=["Passenger Counting"]
)

logger = logging.getLogger(__name__)

MAX_IMAGE_BYTES = 10 * 1024 * 1024

MAX_BASE64_LENGTH = (
    (MAX_IMAGE_BYTES + 2) // 3
) * 4

BASE = Path(
    os.environ.get("LOCALAPPDATA", str(Path.home()))
) / "SakaySense"

AI_PYTHON = Path(
    os.getenv(
        "SAKAYSENSE_AI_PYTHON",
        str(BASE / "AI/.venv/Scripts/python.exe")
    )
)

MODEL_PATH = Path(
    os.getenv(
        "SAKAYSENSE_MODEL_PATH",
        str(
            BASE /
            "Refinement_20261129_212202" /
            "runs/refined_model/weights/best.pt"
        )
    )
)

WORKER_PATH = (
    Path(__file__).resolve().parents[2]
    / "services/passenger_worker.py"
)

IMAGE_STORAGE = Path(
    os.getenv(
        "SAKAYSENSE_IMAGE_STORAGE",
        str(BASE / "Counting_Images")
    )
)

INFERENCE_LOCK = BoundedSemaphore(1)


class CountingRequest(BaseModel):

    image_base64: str = Field(
        min_length=4,
        max_length=MAX_BASE64_LENGTH
    )

    confidence_threshold: float = Field(
        default=0.25,
        ge=0,
        le=1,
        allow_inf_nan=False
    )

    puv_id: int | None = Field(
        default=None,
        gt=0,
        le=2147483647
    )


@router.post("", status_code=201)
def create_counting_record(
    body: CountingRequest,
    user: dict = Depends(get_current_user)
):

    if user["role"] not in {"admin", "operator"}:
        raise HTTPException(
            status_code=403,
            detail="Access denied."
        )

    try:
        image_bytes = base64.b64decode(
            body.image_base64,
            validate=True
        )

    except (ValueError, binascii.Error):
        raise HTTPException(
            status_code=400,
            detail="Invalid image encoding."
        ) from None

    if not image_bytes:
        raise HTTPException(
            status_code=400,
            detail="Image is empty."
        )

    if len(image_bytes) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=413,
            detail="Image exceeds 10 MB."
        )

    if not (
        image_bytes.startswith(b"\xff\xd8\xff")
        or image_bytes.startswith(
            b"\x89PNG\r\n\x1a\n"
        )
    ):
        raise HTTPException(
            status_code=400,
            detail="Only JPEG and PNG images are supported."
        )

    for path in (AI_PYTHON, MODEL_PATH, WORKER_PATH):

        if not path.is_file():
            raise HTTPException(
                status_code=503,
                detail="Passenger detection is unavailable."
            )

    if not INFERENCE_LOCK.acquire(blocking=False):
        raise HTTPException(
            status_code=429,
            detail="Another image is being processed."
        )

    saved_path = None
    committed = False

    try:

        with tempfile.TemporaryDirectory(
            prefix="sakaysense_"
        ) as folder:

            temporary = Path(folder)

            input_path = temporary / "input.image"
            output_path = temporary / "result.json"

            input_path.write_bytes(image_bytes)

            try:
                process = subprocess.run(
                    [
                        str(AI_PYTHON),
                        str(WORKER_PATH),
                        str(MODEL_PATH),
                        str(input_path),
                        str(output_path),
                        str(body.confidence_threshold)
                    ],
                    capture_output=True,
                    text=True,
                    timeout=90,
                    check=False
                )

            except subprocess.TimeoutExpired:
                raise HTTPException(
                    status_code=504,
                    detail="Passenger detection timed out."
                ) from None

            if process.returncode == 2:
                raise HTTPException(
                    status_code=422,
                    detail="Invalid or unsupported image."
                )

            if (
                process.returncode != 0
                or not output_path.is_file()
            ):
                logger.error(
                    "Inference worker failed: %s",
                    process.stderr[-2000:]
                )

                raise HTTPException(
                    status_code=503,
                    detail="Passenger detection failed."
                )

            result = json.loads(
                output_path.read_text(
                    encoding="utf-8"
                )
            )

            detections = result["detections"]

            if result["passenger_count"] != len(detections):
                raise RuntimeError("Invalid detection result.")

            normalized_bytes = (
                temporary / "normalized.jpg"
            ).read_bytes()

            IMAGE_STORAGE.mkdir(
                parents=True,
                exist_ok=True
            )

            filename = uuid.uuid4().hex + ".jpg"

            saved_path = IMAGE_STORAGE / filename

            saved_path.write_bytes(normalized_bytes)

            with get_connection() as conn:

                with conn.cursor() as cur:

                    if body.puv_id is not None:

                        cur.execute(
                            """
                            SELECT puv_id
                            FROM passenger_counting.puvs_tbl
                            WHERE puv_id = %s
                            FOR KEY SHARE
                            """,
                            (body.puv_id,)
                        )

                        if cur.fetchone() is None:
                            raise HTTPException(
                                status_code=404,
                                detail="Selected PUV was not found."
                            )

                    cur.execute(
                        """
                        INSERT INTO
                        passenger_counting.counting_records_tbl
                        (
                            user_id,
                            puv_id,
                            image_path,
                            passenger_count,
                            confidence_threshold,
                            status
                        )
                        VALUES (
                            %s, %s, %s, %s, %s, 'completed'
                        )
                        RETURNING count_id, processed_at
                        """,
                        (
                            user["user_id"],
                            body.puv_id,
                            filename,
                            result["passenger_count"],
                            body.confidence_threshold
                        )
                    )

                    count_id, processed_at = cur.fetchone()

                    for detection in detections:

                        cur.execute(
                            """
                            INSERT INTO
                            passenger_counting.detection_tbl
                            (
                                count_id,
                                object_class,
                                confidence,
                                x1, y1, x2, y2
                            )
                            VALUES (
                                %s, %s, %s, %s, %s, %s, %s
                            )
                            """,
                            (
                                count_id,
                                detection["object_class"],
                                detection["confidence"],
                                detection["x1"],
                                detection["y1"],
                                detection["x2"],
                                detection["y2"]
                            )
                        )

                conn.commit()

                committed = True

            result.update({
                "count_id": count_id,
                "puv_id": body.puv_id,
                "status": "completed",
                "processed_at": (
                    processed_at.isoformat()
                    if processed_at else None
                ),
                "image_base64": base64.b64encode(
                    normalized_bytes
                ).decode("ascii")
            })

            return result

    except HTTPException:
        raise

    except DatabaseError:

        logger.exception("Counting database operation failed.")

        raise HTTPException(
            status_code=503,
            detail="Unable to save counting record."
        ) from None

    except Exception:

        logger.exception("Passenger counting failed.")

        raise HTTPException(
            status_code=500,
            detail="Unable to complete passenger counting."
        ) from None

    finally:

        try:
            if saved_path is not None and not committed:
                saved_path.unlink(missing_ok=True)

        finally:
            INFERENCE_LOCK.release()


@router.get("")
def list_counting_records(
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    user: dict = Depends(get_current_user)
):

    try:
        with get_connection() as conn:

            with conn.cursor(row_factory=dict_row) as cur:

                cur.execute(
                    """
                    SELECT
                        c.count_id,
                        c.user_id,
                        u.full_name AS operator_name,
                        c.puv_id,
                        p.puv_type,
                        c.passenger_count,
                        c.confidence_threshold::float,
                        c.processed_at,
                        c.status
                    FROM passenger_counting.counting_records_tbl c

                    JOIN passenger_counting.users_tbl u
                        ON u.user_id = c.user_id

                    LEFT JOIN passenger_counting.puvs_tbl p
                        ON p.puv_id = c.puv_id

                    WHERE (%s = 'admin' OR c.user_id = %s)

                    ORDER BY c.count_id DESC
                    LIMIT %s OFFSET %s
                    """,
                    (
                        user["role"],
                        user["user_id"],
                        limit,
                        offset
                    )
                )

                return cur.fetchall()

    except DatabaseError:

        raise HTTPException(
            status_code=503,
            detail="Counting history is unavailable."
        ) from None