# Central Perk Dev Team

An agent skill that takes a Jira task (or any feature request) to reviewed, tested code with a seven-person team (plus an on-demand tech scout), each named after a *Friends* character:

| Friend | Job |
|---|---|
| Ross | Orchestrator: reads the task, finds the repos, creates the folders, runs the team |
| Phoebe | Acceptance criteria and edge cases |
| Gunther | Tech scout, on demand: asks what matters (security, cost, deployment…), then compares technologies and recommends |
| Rachel | Design: UI, API shape, user-facing text |
| Janice | Usage and flow: how users and API clients will use the feature, what changes in their flow, what breaks for old clients; walks through the finished feature and updates the docs |
| Joey | Developer |
| Chandler | Tester |
| Monica | Code, security and simplicity reviewer: checks the change doesn't make the code more complicated than the task needs |

Each friend gets their own folder with an instructions file, a brief and an output file. A spec file is written before any code (the plan) and completed at the end (what was done, how it was tested, the security review). It is committed to the repo and, after your OK, posted to Jira and the project wiki.

At the end you get a **final report** (`REPORT.md` + `REPORT.html`): what each teammate did, why, and why it was the best approach, plus test and security verdicts and a cost-per-step table. A script builds it from notes the teammates already wrote, so it costs zero model tokens.

Works with Claude Code, Codex, GitHub Copilot CLI and Gemini CLI. Each friend can use a different tool and model. Using another AI tool? Add two lines to `central-perk-dev/models.yaml` and it shows up in the setup menu.

Built to save tokens: you pick the model for each teammate (use your strongest only for planning, design and security); short briefs that pass file paths, not file contents; scripts for everything mechanical.

## Install

Copy the `central-perk-dev` folder to your tool's skills folder:

| Tool | Folder |
|---|---|
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.agents/skills/` |
| GitHub Copilot CLI | `~/.copilot/skills/` |

Then pick a model for the team, and a different one for any teammate if you like (or let Ross ask you on first run):

```
central-perk-dev/scripts/configure.sh
# or in one line, e.g. everyone on Codex, Joey on a cheaper model:
central-perk-dev/scripts/configure.sh all=codex:gpt-6.2-sol joey=codex:gpt-6.1-sol
```

## Try it

See [`testdrive/`](testdrive/README.md): a sample ticket, a tiny sample repo with two hidden security problems, and a scorecard for comparing tools.

## License

MIT. See [LICENSE](LICENSE). The licence covers the code and text in this repo only, not the *Friends* names or trademarks (see below).

## About the names

Fan-made tribute, not affiliated with or endorsed by the makers of *Friends*. Character and place names are used only as role labels; no images, logos, quotes or other material from the show are used, and all text, code and design are original. "Friends", "Central Perk" and the character names are trademarks of their respective owners. See [NOTICE.md](NOTICE.md).
