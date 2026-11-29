from pathlib import Path
from PIL import Image, ImageOps, UnidentifiedImageError
from ultralytics import YOLO

import json
import math
import sys


def main():
    model_path = Path(sys.argv[1])
    input_path = Path(sys.argv[2])
    output_path = Path(sys.argv[3])
    confidence = float(sys.argv[4])

    Image.MAX_IMAGE_PIXELS = 25_000_000

    try:
        with Image.open(input_path) as source:

            if source.format not in {"JPEG", "PNG"}:
                return 2

            if source.width * source.height > 25_000_000:
                return 2

            if getattr(source, "n_frames", 1) != 1:
                return 2

            image = ImageOps.exif_transpose(source).convert("RGB")

    except (
        UnidentifiedImageError,
        Image.DecompressionBombError,
        OSError,
        ValueError
    ):
        return 2

    image.thumbnail((1920, 1920))

    width, height = image.size

    normalized = output_path.parent / "normalized.jpg"

    image.save(
        normalized,
        format="JPEG",
        quality=90
    )

    model = YOLO(str(model_path))

    if model.task != "detect":
        raise RuntimeError("Invalid detection model.")

    if len(model.names) != 1 or model.names[0] != "passenger":
        raise RuntimeError("Unexpected model classes.")

    result = model.predict(
        source=str(normalized),
        imgsz=640,
        conf=max(confidence, 0.001),
        iou=0.45,
        max_det=300,
        device="cpu",
        verbose=False,
        save=False
    )[0]

    detections = []

    for box in result.boxes:

        cls = int(box.cls.item())
        score = float(box.conf.item())

        if cls != 0 or score < confidence:
            continue

        x1, y1, x2, y2 = map(
            float,
            box.xyxy[0].tolist()
        )

        if not all(
            math.isfinite(v)
            for v in (score, x1, y1, x2, y2)
        ):
            continue

        x1 = max(0.0, min(x1, float(width)))
        x2 = max(0.0, min(x2, float(width)))

        y1 = max(0.0, min(y1, float(height)))
        y2 = max(0.0, min(y2, float(height)))

        if x2 <= x1 or y2 <= y1:
            continue

        detections.append({
            "object_class": "passenger",
            "confidence": round(score, 4),
            "x1": round(x1, 2),
            "y1": round(y1, 2),
            "x2": round(x2, 2),
            "y2": round(y2, 2)
        })

    payload = {
        "image_width": width,
        "image_height": height,
        "passenger_count": len(detections),
        "confidence_threshold": confidence,
        "detections": detections
    }

    output_path.write_text(
        json.dumps(payload, allow_nan=False),
        encoding="utf-8"
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())