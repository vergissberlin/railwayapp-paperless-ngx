# AGENTS.md

## Purpose
Template-specific agent conventions for `railwayapp-paperless-ngx`. The workspace root `AGENTS.md` also applies.

## Conventions
- Use Conventional Commits in English.
- Keep all documentation in English.
- Store credentials and local secrets in `.env` files, never commit them.

## Template rules
- All images are pinned to an exact version (Postgres to the major tag `:18`). Never use `latest`.
- `template/serialized-config.json` is the source of truth for the Railway template. After a Renovate image bump, merge it, test the config in a sandbox project, then sync the Railway template and keep `docker-compose.yml` in step.
- The Paperless service has exactly one volume (Railway limit), mounted at `/usr/src/paperless/storage`. Data, media and consume are subfolders of it via `PAPERLESS_DATA_DIR`, `PAPERLESS_MEDIA_ROOT` and `PAPERLESS_CONSUMPTION_DIR`.
- Railway `startCommand` is not run through a shell. Wrap anything that needs variable expansion in `sh -c '...'` (see Valkey).
- `healthcheck.railway.app` must stay in `PAPERLESS_ALLOWED_HOSTS`, otherwise the Railway healthcheck gets HTTP 400.
- Do not publish the template without the owner's approval.

## Railway checks
- Keep `healthcheckPath` and `healthcheckTimeout` consistent with runtime behavior.
- Test changes by deploying the template into a throw-away project, log in, upload a PDF and a DOCX, then delete the project.
