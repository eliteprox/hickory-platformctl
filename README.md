# Hickory platformctl

Install the deployment skill for your Cursor user:

```sh
npx skills add eliteprox/hickory-platformctl --skill use-platform --agent cursor --global --yes
```

Open a fresh Cursor chat and ask `/use-platform show my Hickory projects`. On first use the agent locates the CLI or installs the checksum-verified binary under your user account. Interactive sessions use `platformctl login`. For a project-only skill installation, omit `--global`.

[Skill and bundled installers](skills/use-platform/SKILL.md) · [CLI releases](https://github.com/eliteprox/hickory-platformctl/releases)
