---
name: use-platform
description: Deploy and test a Git repository on Hickory, manage environment variables, domains and PostgreSQL, inspect release logs, and promote a human-approved production candidate.
---

# Use Platform

## First use

Resolve `platformctl` on PATH. If it is absent, check the per-user installation at `$HOME/.local/bin/platformctl` on Linux/macOS or `$env:LOCALAPPDATA/Hickory/bin/platformctl.exe` on Windows. If both checks miss, **run the installer bundled with this skill** before the first platform command. Resolve the script relative to this SKILL.md, independent of the project's working directory.

- Linux/macOS: run `sh "<skill-directory>/scripts/install.sh"`.
- Windows: invoke `& "<skill-directory>/scripts/install.ps1"` in PowerShell.

Each installer selects the native OS/architecture, downloads v0.1.0 over HTTPS, verifies the pinned SHA-256 before installation, and prints the executable path. Use that path for subsequent commands when the user bin directory is outside PATH. Installation needs no administrator rights or Hickory credentials. Run `platformctl schema --json` to verify connectivity. The CLI defaults to https://edge.eliteencoder.net.

## Use the platform

Target team `hickory`. Paperclip jobs use their assigned PLATFORM_SERVICE_USER, PLATFORM_SERVICE_PASSWORD and PLATFORM_SERVICE_CLIENT_ID bindings. Interactive Cursor users run `platformctl login`. Check `platformctl whoami --json` before changing anything. Keep credentials in the calling process and out of transcripts. Use `platformctl schema` for the live API contract.

1. **Find or create the project.** Run `platformctl projects --json` and match the repository and team. For a new repository run `platformctl project create --team hickory --git-url URL --branch BRANCH --json`. Set PLATFORM_PROJECT to the returned slug. Inspect `platformctl project show --json`. Private repositories require an authorized repository connection.
2. **Configure the target.** Use production, preview (shared defaults), or pr-N (specific preview). Read current scope settings before editing. Pipe the complete desired public runtime map into `platformctl variables set --env pr-N --stdin`. Pipe public NEXT_PUBLIC_ build inputs into `platformctl settings set --env pr-N --stdin`. Both replace their own scope map. Pipe a secret directly from the approved credential source into `platformctl secret set NAME --env pr-N --stdin`. Existing releases retain their snapshots.
3. **Provision the database when needed.** Preview operators can select `--database` when registering an app that requires a private database. The project-level provision and restore commands below belong to Systems Engineers. Inspect `platformctl db status --json`. Run `platformctl db provision --key KEY --wait --json` for the selected project. App deployments receive their private database binding. For interactive SQL, `platformctl db connect` needs private network reachability, psql and a project SQL grant. Check backup status before recovery. Use `platformctl db restore --time RFC3339 --key KEY --wait --json` for an authorized point-in-time recovery.
4. **Deploy and test.** Resolve the requested Git revision to its full SHA. Review platform.yaml health, migration, port and replica settings. Run `platformctl deploy --env pr-N --ref SHA --key KEY --wait --json`. Use a stable key for retries of that same request. Resume interrupted polling with `platformctl operation OP_ID --wait --json`. Verify the returned release, preview HTTPS health path and a representative app flow. For a requested alias, use `platformctl domain add HOST --env pr-N --wait`. Choose the environment's managed web zone and verify DNS and HTTPS after reconciliation.
5. **Diagnose.** Use `platformctl logs --operation OP_ID` for build and worker events, `platformctl logs --runtime RELEASE_ID` for running pods and `platformctl logs --release RELEASE_ID --range 24h --search TEXT --json` for historical Loki records. Report the failing stage, timestamp and a redacted excerpt.
6. **Production change control.** Software Engineers 1–3 and both engineering VPs use preview credentials. For any production app change, prepare a Paperclip change request with Systems Engineer 1 or 2. Record project, preview evidence, exact commit and digest, domain and configuration changes (secret names and versions only), database migrations, impact, execution window, named executor, ordered steps, health checks, rollback triggers and rollback steps. Link the reviewed plan and approval in the issue before executing. The assigned Systems Engineer executes the approved steps and records operation IDs and post-change checks.

7. **Ship production.** Give the human approver the preview URL, test results, image and production settings to review in Deployments. A matching build can be promoted there in one click. Different public build inputs require a fresh production candidate and approval. An agent can promote an approved production release with `platformctl release promote ID --key KEY --wait --json`. Verify the production health path and release ID. Report project, environment, commit, release, operation and URL.

### Runtimes without the CLI

Use the same API contract at https://edge.eliteencoder.net/openapi.json. From the agent process, exchange its service bindings at https://auth.eliteencoder.net/application/o/token/ using a form POST with grant_type=client_credentials, client_id=PLATFORM_SERVICE_CLIENT_ID, username=PLATFORM_SERVICE_USER, password=PLATFORM_SERVICE_PASSWORD and scope="openid profile platform". Keep the access token in memory. Send it as a Bearer token only to the platform HTTPS origin. GET /v1/me checks the identity. POST /v1/projects accepts team, git_url and branch. POST /v1/projects/{project}/deployments accepts environment and revision. Poll GET /v1/projects/{project}/operations/{id} to terminal status. A 403 on a production operation means hand off through change control.

[Platform guide](https://wiki.eliteencoder.net/link/127) · [Operations guide](https://wiki.eliteencoder.net/link/121)
