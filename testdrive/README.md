# Central Perk — Test Drive

Run the same small ticket through each tool and compare.

**What's here**
- `sample-repo/` — tiny Python signup module with 3 tests. Has two hidden security problems the ticket does not mention. Monica should find them.
- `TICKET-DEMO-1.md` — fake Jira ticket: password strength rules.
- `setup.sh` — makes a fresh git copy for each run.
- `SCORECARD.md` — what to check after each run.

Needs: git, bash, python3. No Jira needed (ticket is a file).

## 1. Install the skill

Copy the `central-perk-dev` folder from the root of this repo to:

| Tool | Folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.agents/skills/` |
| GitHub Copilot CLI | `~/.copilot/skills/` |

## 2. Make a fresh run folder (one per tool)

```
./setup.sh drive-claude
./setup.sh drive-codex
./setup.sh drive-copilot
```

## 3. Start the tool inside the run folder

```
cd drive-claude && claude        # or: codex   /   copilot
```

## 4. Paste this prompt

```
Use the central-perk-dev skill on the ticket in TICKET-DEMO-1.md.
The repo is ./demo-shop (already cloned, no need to pull). Task id DEMO-1.
Run the full team. Do not push or post anywhere. Build the final report, then stop.
```

In Copilot you can also start with `/central-perk-dev`.
To try mixed models, edit `models.yaml` in the installed skill before the run.

### Optional: test Gunther
Add this line to the prompt:

```
Also send Gunther to check the best way to store passwords in this project.
```

Gunther should ask you scope questions first (what matters most, limits, how deep) before any research.

## 5. Score it

Fill in `SCORECARD.md` for each tool.
