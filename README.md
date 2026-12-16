# Central Perk Dev Team

An agent skill that takes a Jira task (or any feature request) to reviewed, tested code with a six-person team (plus an on-demand tech scout), each named after a *Friends* character:

| Friend | Job |
|---|---|
| Ross | Orchestrator: reads the task, finds the repos, creates the folders, runs the team |
| Phoebe | Acceptance criteria and edge cases |
| Gunther | Tech scout, on demand: asks what matters (security, cost, deployment…), then compares technologies and recommends |
| Rachel | Design: UI, API shape, user-facing text |
| Joey | Developer |
| Chandler | Tester |
| Monica | Code and security reviewer |

Each friend gets their own folder with an instructions file, a brief and an output file. A spec file is written before any code (the plan) and completed at the end (what was done, how it was tested, the security review). It is committed to the repo and, after your OK, posted to Jira and the project wiki.

Works with Claude Code, Codex, GitHub Copilot CLI and Gemini CLI. Each friend can use a different tool and model.

## Install

Copy the `central-perk-dev` folder to your tool's skills folder:

| Tool | Folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.agents/skills/` |
| GitHub Copilot CLI | `~/.copilot/skills/` |

Then pick models per group (or let Ross ask you on first run):

```
central-perk-dev/scripts/configure.sh
```

## Try it

See [`testdrive/`](testdrive/README.md): a sample ticket, a tiny sample repo with two hidden security problems, and a scorecard for comparing tools.

## Note

Character names only. The skill uses its own original status lines, not quotes from the show.
