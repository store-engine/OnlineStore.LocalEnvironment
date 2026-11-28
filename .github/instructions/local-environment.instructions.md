---
description: "Use when editing Docker Compose, PowerShell startup scripts, Helm deployment assets, or other local environment orchestration files in this workspace."
applyTo: "docker-compose.yml,*.ps1,helm/**,.env,.env.*"
---

# Local Environment Instructions

- This workspace coordinates containers and deployment metadata; optimize for correctness of wiring, not application-level feature work.
- When changing `docker-compose.yml`, keep service names, container names, exposed ports, and gateway upstream URLs internally consistent.
- Before changing image names or build flows, check whether the stack is expected to pull from GHCR via `.env` and `start-with-ghcr.ps1`, from legacy ACR via `start-with-acr.ps1`, or build locally via `run_all.ps1`.
- Assume service code, Dockerfiles, and project files may live outside this workspace. Do not replace missing upstream assets with local hacks.
- Validate path-based documentation claims against the actual workspace tree before relying on them.
- Prefer the smallest possible environment change and note any cross-repo coordination the user will need.