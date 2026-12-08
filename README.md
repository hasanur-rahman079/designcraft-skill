# DesignCraft Skill for AI Agents

A general-purpose AI agent skill for driving [DesignCraft](https://getartcraft.com/apps/designcraft) (`designcraft-cli`) for publishing and page-layout design — either connected live to a DesignCraft GUI window (`--control 7979`) or headlessly for deterministic PDF/X-4 workflows.

## What's Inside

- **`SKILL.md`** — Complete agent runbook covering live `--control 7979` connection, command discovery (`commands` / `describe`), batch `.dcscript` execution, visual PNG QA, PDF/X-4 validation, and hard-won DesignCraft CLI gotchas (UTF-8 byte offsets, `\ue000` master page numbers, keep rules, right-to-left `anchored.insert`, CMYK swatches, sRGB ICC profiling, and interactive PDF hyperlinks).
- **`scripts/launch-designcraft.sh`** — One-command launcher that starts DesignCraft with `--control 7979` (or detects if it's already listening) and waits until the control port is ready.

## Prerequisites

- macOS with [DesignCraft](https://getartcraft.com/apps/designcraft) installed at `/Applications/DesignCraft.app`.

## Quick Start

Launch DesignCraft with the live control port enabled:
```bash
bash scripts/launch-designcraft.sh
```
*(Optional zsh alias: `alias dc-live='bash /path/to/designcraft-skill/scripts/launch-designcraft.sh'`)*

## Installing as an AI Agent Skill

- **Antigravity (global):** Copy or point `~/.gemini/config/skills/designcraft/SKILL.md` to this repo.
- **Universal `.agents` skills:** Symlink into `~/.agents/skills/designcraft`.

## Related

- [academic-typesetter](https://github.com/hasanur-rahman079/academic-typesetter) — Scholarly `.docx` → PDF/X-4 journal typesetting engine and brand profiles built on top of this workflow.

## License

[MIT](./LICENSE) © MD. Hasanur Rahman
