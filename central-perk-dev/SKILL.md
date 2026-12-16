---
name: central-perk-dev
description: Develop a feature or work a Jira task with a Friends-themed agent team. Ross orchestrates; Joey develops, Chandler tests, Monica reviews (incl. security), Rachel designs, Phoebe brainstorms requirements and edge cases. Works in Claude Code, Codex, GitHub Copilot CLI, Gemini CLI or any agent that reads markdown and runs shell. Use when the user hands over a Jira ticket or feature request and wants the Central Perk team on it.
compatibility: Requires git and bash. Optional - python3 for the HTML report; Jira/wiki connector or CLI; claude, codex, copilot, gemini or any added CLI for per-Friend models.
---

# Central Perk Dev Team

Jira task in. Reviewed code out. Six Friends do the work, plus Gunther when you need a tech scout. Each one has own folder and own instructions file.

## Cast

| Friend | Job | File | Model tier |
|---|---|---|---|
| Ross | Boss. Reads task, finds repos, makes folders, runs team | `agents/ross.md` | top |
| Phoebe | Acceptance criteria, weird edge cases | `agents/phoebe.md` | top |
| Gunther | Tech scout (on demand): narrows scope with you, compares technologies, recommends | `agents/gunther.md` | top |
| Rachel | Design: UI, API shape, text | `agents/rachel.md` | top |
| Joey | Writes code | `agents/joey.md` | standard |
| Chandler | Tests | `agents/chandler.md` | standard |
| Monica | Code review + security review | `agents/monica.md` | top |

Tiers above = defaults. Tiers map to real models in `models.yaml`. Change with `scripts/configure.sh` (asks you, per group).
Team lines live in `phrases.md`. Own words only. Never quote show scripts or songs.
One spec file per task: `SPEC.md`, from `templates/SPEC.md`. Plan at start, what was done at end.

## Works with any agent

Plain markdown + bash. No tool that only one vendor has.
- **Claude Code:** spawn each Friend as subagent. Pass model from `models.yaml` (`opus` / `sonnet`).
- **Codex, Copilot, Gemini CLI, others:** if agent can spawn subagents with model choice, do same. If not, run `scripts/run_role.sh <task-id> <friend>` — it calls the CLI set in `models.yaml` with right model. If no CLI there either, Ross plays each Friend himself, one by one, reading their file.
- Mixing is fine: Ross in Claude, Joey in Codex. `models.yaml` decides.
- **Add your own AI tool:** in `models.yaml` add a block under `tiers:` and one line under `cli:` with the same name (`{model}` gets filled, prompt goes last). Run `scripts/configure.sh` — it shows in the menu. Nothing else to change.
- Follows open Agent Skills format (agentskills.io). Install = copy this folder:
  - Claude Code: `.claude/skills/central-perk-dev/` (repo) or `~/.claude/skills/`
  - Codex: `.agents/skills/central-perk-dev/` (repo) or `~/.agents/skills/`
  - GitHub Copilot CLI: `.github/skills/central-perk-dev/` (repo) or `~/.copilot/skills/`. Call with `/central-perk-dev`.
  - Gemini CLI / others: their skills folder, or point agent at this `SKILL.md`.

## Steps (Ross runs)

0. **First run: pick models.** If `models.yaml` says `configured: false`, ask user before anything else (use agent's question tool if it has one, else plain question):
   - Planners (Ross + Phoebe + Gunther): which tool — Claude, Codex, Gemini, Copilot? Top or standard?
   - Designer (Rachel): which tool? Top or standard?
   - Builders (Joey + Chandler + Monica): which tool? Top or standard?
   - Any single Friend different? (e.g. Monica on top for security)
   Show current values as default. Then run `scripts/configure.sh planners=<tool>:<tier> rachel=<tool>:<tier> builders=<tool>:<tier> [friend=<tool>:<tier>]`. It saves and sets `configured: true`. User can also run `scripts/configure.sh` alone anytime to change.
1. **Get task.** Jira key/link → fetch with Jira connector/CLI if have one. No access → ask user to paste ticket. Task id = Jira key (`PROJ-123`) or short slug.
2. **Find repos.** User named them → use. Else search ticket text for service names, components, paths; grep known repos. Make ranked list, one-line reason each. Not sure → ask user. Clone/pull into `work/<task-id>/repos/`. Make branch `feature/<task-id>`.
3. **Make folders.** Run `scripts/setup_task.sh <task-id> [friends...]`. Makes:
   ```
   work/<task-id>/
     TASK.md  REPOS.md  STATUS.md  SPEC.md  repos/
     <friend>/INSTRUCTIONS.md  BRIEF.md  OUTPUT.md
   ```
   Only Friends task needs. Joey, Chandler, Monica always. Gunther only when sent (gets extra `gunther/research/` folder).
4. **Run team, in order.** Each Friend gets: own `INSTRUCTIONS.md`, `BRIEF.md`, `TASK.md`, `REPOS.md`, outputs of Friends before.
   1. Phoebe → criteria + edge cases
   2. Gunther (only if sent) → first writes scope questions. Ross asks user, saves answers in `gunther/SCOPE.md`. Then Gunther researches + recommends. Ross shows user the pick; user decides.
   3. Rachel (if UI/API) → design. Can run with Phoebe same time. Runs after Gunther if Gunther's pick changes the design.
   4. Ross → `ross/PLAN.md`. Fill `SPEC.md` Part 1 (plan). Status = IN PROGRESS. Commit SPEC to repo (see step 6) so plan is in repo before code.
   5. Joey → code
   6. Chandler → tests
   7. Monica → review. APPROVED or CHANGES REQUESTED.
5. **Fix loop.** Chandler fails or Monica asks changes → back to Joey → test + review again. Max 3 rounds. Still bad → stop, tell user.
6. **Wrap up — spec.** Ross fills `SPEC.md` Part 2: steps taken, changes, changes vs plan, how tested, review + security, open questions. Status = DONE (or STOPPED + why). Then:
   - **Repo:** copy to `docs/specs/<task-id>.md` in main repo (or folder repo already uses for specs/ADRs). Commit on feature branch, so it goes in with the PR.
   - **Jira:** post short summary + spec as comment on ticket.
   - **Wiki:** create or update page in project space (Confluence, GitHub wiki, Notion — whatever project has).
   - Use connector or CLI if have one. None → tell user, give spec text to paste.
   - Show user spec first. Post to Jira / wiki only after user OK.
   - Also give PR title + text. No push, no PR without user OK.
7. **Final report (ask first: "Want final report, MD + HTML?" — unattended → yes, it's free).** Run `scripts/build_report.py <task-id>`. Makes `REPORT.md` + `REPORT.html` in task folder: per Friend what they did, why, why best; verdicts; cost per step; open questions. Built by script from each Friend's `## Report` section → 0 model tokens. Never write the report with a model. Copy both next to spec in repo if user wants (`docs/specs/<task-id>-report.*`).

## Save tokens (cost first, no gimmicks)
- Report + HTML = script, 0 tokens. Folders, spec skeleton, cost log = scripts, 0 tokens.
- Top model only where it pays: planning, design, security. Standard for code, tests, anything mechanical.
- Briefs ≤ 15 lines. Pass file paths, not file text. Each Friend reads only files its brief names.
- `OUTPUT.md` ≤ 60 lines. `## Report` ≤ 5 lines. Caveman style everywhere.
- Skip Rachel without UI/API change. Gunther only when sent.
- Fix rounds: send only failing items, not whole history. Max 3.
- `COSTS.md`: one row per step (friend, tool, model, time). `run_role.sh` adds rows. If tool shows tokens or cost (Claude Code `/cost`, Codex and Copilot stats), Ross writes them in. Expensive step → tell user.

## Rules for all
- No copyright risk: no quotes, lyrics or scripts from the show or anything else. Names + own lines only.
- Team lines only in status updates. One per update max. Code, commits, reports = plain and serious.
- Stay in `work/<task-id>/`. Write only own folder (Joey also repos).
- No force-push. No secrets in code.
- Not sure → write in "Open questions", tell Ross.

## Known limits
- Jira needs connector or CLI. Else paste ticket, and paste spec back yourself.
- Wiki update needs connector/CLI for that wiki. Else paste.
- Private repos need git access where skill runs.
- Gunther's prices/limits are from web at that date. Re-check before buying.
- Repo finding = best guess. Add `repos-map.md` (Jira component → repo) to make it sure.
- Special repo setup (DB, Docker, env vars) → put in brief.
- Package CVE check only if audit tool installed.
- Model names in `models.yaml` get old. Update when new models come out.
- `run_role.sh` CLI flags may change between CLI versions. Check if a call fails.
