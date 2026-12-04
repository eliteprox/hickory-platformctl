# Hickory platformctl

Install the deployment skill for your Cursor user:

```sh
npx skills add eliteprox/hickory-platformctl --skill use-platform --agent cursor --global --yes
```

Open a fresh Cursor chat and ask `/use-platform show my Hickory projects`. The skill checks the latest stable release when it starts a Hickory task and uses the checksum-verified client under your user account. Interactive sessions use `platformctl login`. For a project-only skill installation, omit `--global`.

[Skill and bundled installers](skills/use-platform/SKILL.md) · [CLI releases](https://github.com/eliteprox/hickory-platformctl/releases)

## Update an installed client

Run the installer again to get the current stable release. An existing installation with the matching checksum is reused. On Linux, a typical global Cursor skill install uses:

```sh
client=$(sh "$HOME/.agents/skills/use-platform/scripts/install.sh") && "$client" version
```

On Windows run the skill's `scripts/install.ps1` and invoke the path it prints. Set `PLATFORMCTL_VERSION=v0.1.1` to select a specific release. Re-run the skill installation command above once to upgrade a skill that still pins v0.1.0.

## Cloudflare domains

Use `platformctl cloudflare login` with Cloudflare's `cloudflared` installed. For a hostname assigned to a serving platform environment, run `platformctl cloudflare deploy HOST --project PROJECT --env ENV`. When migrating an existing CNAME, pass its current target with `--replace-target`. The client checks the tunnel and release before moving DNS. The worker automatically disables direct ingress after every attached Cloudflare name verifies. Select `domain ingress public` for an explicit public override, or `domain ingress auto` to resume automatic cutover.

## Publish a client release

From this repository, maintainers can build from the updated Hickory platform checkout with its Go toolchain and publish a new stable version:

```sh
python3 scripts/release.py vX.Y.Z /path/to/onprem-platform /path/to/artifacts --publish --notes-file release-notes.md
```

The script checks the client version, builds Linux, macOS and Windows binaries for AMD64 and ARM64, and publishes the release after all six binaries and SHA256SUMS are uploaded. Run without `--publish` for a local build. Publishing requires a GitHub CLI login with release access.
