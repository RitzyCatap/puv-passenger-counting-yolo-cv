from main import app as local_app
from starlette.responses import JSONResponse


MAX_REQUEST_BYTES = 15 * 1024 * 1024

ALLOWED_PATHS = {
    "/health",
    "/puvs",
    "/puvs/",
    "/api/auth/login",
    "/api/auth/me",
    "/api/auth/logout",
    "/api/auth/operators",
    "/api/counting-records",
}


class PublicDeployment:
    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        path = scope.get("path", "")

        if not (
            path in ALLOWED_PATHS
            or path.startswith("/puvs/")
        ):
            response = JSONResponse(
                {"detail": "Not found."},
                status_code=404,
            )
            await response(scope, receive, send)
            return

        headers = dict(scope.get("headers", []))

        try:
            length = int(headers.get(b"content-length", b"0"))
        except ValueError:
            length = -1

        if length < 0 or length > MAX_REQUEST_BYTES:
            response = JSONResponse(
                {"detail": "Invalid or excessive request size."},
                status_code=413,
            )
            await response(scope, receive, send)
            return

        chunks = []
        total = 0

        while True:
            message = await receive()

            if message["type"] == "http.disconnect":
                return

            chunk = message.get("body", b"")
            total += len(chunk)

            if total > MAX_REQUEST_BYTES:
                response = JSONResponse(
                    {"detail": "Request exceeds size limit."},
                    status_code=413,
                )
                await response(scope, receive, send)
                return

            chunks.append(chunk)

            if not message.get("more_body", False):
                break

        body = b"".join(chunks)
        delivered = False

        async def replay():
            nonlocal delivered

            if not delivered:
                delivered = True
                return {
                    "type": "http.request",
                    "body": body,
                    "more_body": False,
                }

            return await receive()

        await self.app(scope, replay, send)


app = PublicDeployment(local_app)
