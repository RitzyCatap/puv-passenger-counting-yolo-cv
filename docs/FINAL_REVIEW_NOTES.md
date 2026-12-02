# SakaySense Final Documentation Review Notes

This file records items to verify before treating the documentation package as final.

## Required team confirmations

1. **Production ASGI entry point:** Confirm whether the public service runs `main:app` or `public_main:app`. The inspected public wrapper does not allow `/db-health`, while the team reported that the deployed database health URL works.
2. **Backend host lifecycle:** Confirm who is responsible for keeping the backend host, FastAPI process, and Tailscale Funnel available during the defense.
3. **Database environment configuration:** Verify the exact variable names in `backend/db.py`. Do not place secret values in documentation or Git.
4. **AI runtime and model:** Verify the deployed AI Python executable, Pillow/Ultralytics installation, model file location, and image-storage directory on the actual backend host.
5. **Methodology Matrix:** Add the group's completed, approved Methodology Matrix to the repository if it is required as a methodology artifact. This package does not recreate or replace the group's original matrix.
6. **Team and academic metadata:** Add the exact project title, member names, section, instructor, and course details required by the submission format.
7. **Evaluation survey:** Insert only actual collected responses and calculated results. Do not present assumed or sample responses as completed evaluation data.
8. **Screenshots:** Attach the team's actual system screenshots and test evidence. The test summary in this package is based on the team's reported results.
9. **Untracked files:** Review `SakaySense_Lib.zip`, `SakaySense_UI_Review.zip`, and the two local backup folders. Do not commit them automatically. Confirm that no secrets, redundant build files, or private data are included.
10. **Secrets:** Confirm `.env`, database passwords, JWT secrets, access tokens, and local AI assets are excluded from Git unless a specific safe, non-secret configuration example is provided.

## Recommended Git addition

Copy the root `README.md`, replace the generic `frontend/README.md`, and copy the `docs/` directory into the repository. Review all placeholders and notes before committing. Do not change backend or frontend source code as part of this documentation-only update.
