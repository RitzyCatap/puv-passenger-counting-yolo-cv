# Development Methodology and Project Progress

## 1. Purpose of this record

This document summarizes the incremental development stages evidenced by the SakaySense repository structure, SQL scripts, backend/frontend implementation, and Git history. It is a project-progress summary, not a claim that the team followed formal Scrum ceremonies or maintained sprint records that have not been supplied.

> **Team action before submission:** Compare this summary with the group's completed Methodology Matrix. Keep the exact methodology name, dates, member assignments, milestones, and remarks from the approved matrix. Do not invent sprint dates or individual contributions.

## 2. Development approach

The repository shows an incremental approach: database and backend capabilities, frontend workflows, security controls, detection integration, and deployment were added and refined in separate changes. Git commits provide a record of progressive implementation.

## 3. Development stages

| Stage | Main activities | Evidence in the project |
|---|---|---|
| 1. Requirements and scope | Identify the PUV passenger-counting problem, target users, roles, and required workflows. | Project requirements and presentation materials maintained by the team. |
| 2. Data modeling and database design | Define the PostgreSQL database, schema, entities, keys, relationships, and constraints. | `database/01_create_database.sql`, `database/02_create_schema.sql`, and the IT 108 Activity 4 data-modeling document. |
| 3. Backend and API implementation | Implement authentication, role authorization, PUV CRUD, counting endpoints, database access, and health checks. | `backend/main.py`, `backend/app/api/routes/`, `backend/db.py`, and backend tests. |
| 4. Frontend implementation | Build Flutter authentication, dashboards, PUV management, counting, history, and reports screens. | `frontend/lib/screens/`, `frontend/lib/services/`, `frontend/lib/routes/`, and `frontend/lib/widgets/`. |
| 5. YOLO integration | Connect the FastAPI counting route to a separate inference worker and trained model; normalize images and return detections. | `backend/app/api/routes/counting_records.py` and `backend/app/services/passenger_worker.py`. |
| 6. Security and integration testing | Verify roles, token revocation, input validation, frontend/backend communication, database persistence, and error handling. | `backend/app/core/`, `backend/tests/`, SQL token-revocation migration, and the team's reported test results. |
| 7. Deployment and final verification | Deploy the Flutter website, connect the public backend, build the Android release APK, and verify health and user workflows. | Cloudflare Pages deployment, Tailscale Funnel backend address, release build command, and team-reported verification record. |

## 4. Repository evidence of incremental development

The following recent commits were shown by the team on December 2, 2026. They are examples of progressive, descriptive commits; the full repository history remains the authoritative record.

| Commit | Message |
|---|---|
| `26c1c27` | Optimize Gradle memory usage for release builds |
| `d071af9` | Add admin PUV deletion |
| `581c5a1` | Add post-login loading and improve passenger detection results |
| `246d9d4` | Allow deployed Cloudflare frontend through CORS |
| `add62a7` | Trigger Cloudflare deployment for system-integration |
| `8b1b889` | Add protected public backend entry point |
| `534c092` | Configure SakaySense Android application and local network access |
| `6a7a87a` | Add custom SakaySense branding and application icons |
| `3b0d0fe` | Polish SakaySense premium responsive UI and animations |
| `7c5a899` | Integrate live counting history, reports and dashboard statistics |

At the time of the reported check, branch `system-integration` was synchronized with `origin/system-integration`. The only untracked items shown were two ZIP archives and two local backup folders; these should not be committed unless the team has a specific reason and has checked that they contain no secrets or unnecessary files.

## 5. Methodology Matrix alignment

Use the group's actual Methodology Matrix as the primary evidence for the required methodology artifact. This document can be used as a supporting narrative, but it does not replace the matrix.

Before submission, confirm that the matrix includes:

- The methodology or development approach actually selected by the group.
- The phases or stages used by the group.
- Activities performed in each stage.
- Deliverables or evidence for each stage.
- Actual remarks/status based on completed work.
- Dates and member responsibilities, if required by the template.

## 6. Team contribution record

Complete this table using the group's actual records. Do not infer ownership from commit author names alone.

| Member | Actual assigned responsibility | Evidence / deliverable |
|---|---|---|
| [Member 1] | [Fill in] | [Fill in] |
| [Member 2] | [Fill in] | [Fill in] |
| [Member 3] | [Fill in] | [Fill in] |

## 7. Evaluation and acceptance evidence

Attach or reference the group's actual evaluation survey instrument, completed responses, summary results, and screenshots if required by the instructor. Do not report assumed responses as collected results. The manual verification checks are summarized separately in `TESTING_EVIDENCE.md`.
