# OnlineStore Local Environment

## What This Repo Is

This workspace orchestrates the local OnlineStore stack. It is not the source repo for most application code.

- Primary surfaces here: `docker-compose.yml`, `start-with-ghcr.ps1`, `run_all.ps1`, `.env`, Helm assets, and generated service output folders.
- Most service implementations live in sibling repositories referenced by `run_all.ps1` and by the folder layout documented in [README.md](README.md).
- Empty folders such as `online-store-ui/` or `services/` can be placeholders for build output or bind-mounted artifacts; confirm intent before deleting or repurposing them.

## Working Rules For Agents

- Start from the environment entry point relevant to the task: `docker-compose.yml` for runtime wiring, `start-with-ghcr.ps1` for GHCR startup, `run_all.ps1` for local image builds, `helm/` for chart work.
- Keep changes local to this orchestration repo unless the user explicitly asks for cross-repo work.
- Do not invent missing application code here. If a problem is caused by a referenced sibling repo, call that out instead of patching around it in compose or scripts.
- Verify the current tree before following README instructions literally. The README mentions paths such as `k8s/` and Helm docs that may be absent in this workspace.
- Preserve published service names, environment variable names, ports, and gateway route prefixes unless the user asks for a coordinated change across the stack.
- Treat credentials in this repo as local-development defaults. Do not rotate or “secure” them as part of unrelated work.

## Common Commands

- GHCR-backed startup: `./start-with-ghcr.ps1`
- Stop containers: `./start-with-ghcr.ps1 -Down`
- Legacy ACR rollback: `./start-with-acr.ps1`
- Build local images then start Compose: `./run_all.ps1`
- Inspect running stack: `docker-compose ps`
- Follow logs: `docker-compose logs -f`

## Validation

- For compose edits, prefer `docker-compose config` as the first validation step.
- For PowerShell script edits, run the narrow script help or the smallest safe invocation relevant to the change.
- If a task depends on sibling repositories, state that validation is limited in this workspace.

## Reference Docs

- Setup and operator workflow: [README.md](README.md)
- Helm migration notes: [HELM-MIGRATION-GUIDE.md](HELM-MIGRATION-GUIDE.md)
