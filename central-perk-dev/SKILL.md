---
name: central-perk-dev
description: Develop a feature or work a Jira task with a Friends-themed agent team. Ross orchestrates; Joey develops, Chandler tests, Monica reviews (incl. security), Rachel designs, Janice checks usage and flow (how users and API clients will use it, docs), Phoebe brainstorms requirements and edge cases. Works in Claude Code, Codex, GitHub Copilot CLI, Gemini CLI or any agent that reads markdown and runs shell. Use when the user hands over a Jira ticket or feature request and wants the Central Perk team on it.
compatibility: Requires git and bash. Optional - python3 for the HTML report; Jira/wiki connector or CLI; claude, codex, copilot, gemini or any added CLI for per-Friend models.
---

# Central Perk Dev Team

Jira task in. Reviewed code out. Seven Friends do the work, plus Gunther when you need a tech scout. Each one has own folder and own instructions file.

## Cast

| Friend | Job | File | Model |
|---|---|---|---|
| Ross | Boss. Reads task, finds repos, makes folders, runs team | `agents/ross.md` | you pick |
| Phoebe | Acceptance criteria, weird edge cases | `agents/phoebe.md` | you pick |
| Gunther | Tech scout (on demand): narrows scope with you, compares technologies, recommends | `agents/gunther.md` | you pick |
| Rachel | Design: UI, API shape, text | `agents/rachel.md` | you pick |
| Janice | Usage + flow: who uses it, flow before vs after, API/CLI usage examples, what breaks for old clients; walks the finished feature as a user, updates docs | `agents/janice.md` | you pick |
| Joey | Writes code | `agents/joey.md` | you pick |
| Chandler | Tests | `agents/chandler.md` | you pick |
| Monica | Code review + security review + simplicity check (change must not make code more complex) | `agents/monica.md` | you pick |

Each Friend = one line in `models.yaml`: tool + model. User picks. Change anytime with `scripts/configure.sh`.
Team lines live in `phrases.md`. Own words only. Never quote show scripts or songs.
One spec file per task: `SPEC.md`, from `templates/SPEC.md`. Plan at start, what was done at end.

## Works with any agent

Plain markdown + bash. No tool that only one vendor has.
- **Host = the AI tool you run in right now** (Claude Code, Codex, Copilot CLI, Gemini CLI, other). You know which one you are. Say its name and use its models. In Codex never say "Claude"; in Copilot say Copilot; etc. Defaults, questions, examples, cost tips: all for the host. Other tools only if user picks them.
  - Name key in `models.yaml`: Claude Code = `claude`, Codex = `openai` (`codex` also works), Copilot CLI = `copilot`, Gemini CLI = `gemini`.
- **Host can spawn subagents with model choice** (e.g. Claude Code): spawn each Friend as subagent, model from `models.yaml`.
- **Codex, Copilot, Gemini CLI, others:** if agent can spawn subagents with model choice, do same. If not, run `scripts/run_role.sh <task-id> <friend>` — it calls the CLI set in `models.yaml` with right model. If no CLI there either, Ross plays each Friend himself, one by one, reading their file.
- Mixing is fine: Ross in Claude, Joey in Codex. `models.yaml` decides.
- **Add your own AI tool:** in `models.yaml` add one line under `cli:` (`{model}` gets filled, prompt goes last) and one under `models:` with the same name. Run `scripts/configure.sh` — it shows in the menu. Nothing else to change.
- Follows open Agent Skills format (agentskills.io). Install = copy this folder:
  - Claude Code: `.claude/skills/central-perk-dev/` (repo) or `~/.claude/skills/`
  - Codex: `.agents/skills/central-perk-dev/` (repo) or `~/.agents/skills/`
  - GitHub Copilot CLI: `.github/skills/central-perk-dev/` (repo) or `~/.copilot/skills/`. Call with `/central-perk-dev`.
  - Gemini CLI / others: their skills folder, or point agent at this `SKILL.md`.

## Steps (Ross runs)

0. **First run: pick models.** If `models.yaml` says `configured: false`, ask user before anything else (host's question tool if it has one, else plain question). Two questions, no more:
   1. "Which model for the team?" Options: host's models from `models.yaml` `models:` (host listed first), "host default", or type any model name. Other tools only if user asks.
   2. "Different model for any Friend?" Show the 8 Friends with what they get now. Add one tip line: strongest model pays off for Ross, Phoebe, Gunther, Rachel, Monica; cheaper fine for Joey, Chandler, Janice. User names Friend + model, or says no.
   Then run `scripts/configure.sh all=<tool>:<model> [<friend>=<tool>:<model> ...]` (model left out = tool default). It saves and sets `configured: true`.
   - Host has no model list (e.g. Copilot) → tell user to run `/model` in host and pick a name, or keep host default.
   - Already `configured: true` but Friends on a tool that is not the host → say so once, ask "Keep, or move to <host>?".
   - User can run `scripts/configure.sh` alone anytime to change.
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
   4. Janice pass 1 (if user-facing: UI, API, CLI, config, behaviour) → `janice/FLOW.md`: flow before vs after, usage examples, breaking changes, docs to change. Same time as Rachel. Flow questions → user before code.
   5. Ross → `ross/PLAN.md`. Fill `SPEC.md` Part 1 (plan). Status = IN PROGRESS. Commit SPEC to repo (see step 6) so plan is in repo before code.
   6. Joey → code
   7. Chandler → tests
   8. Janice pass 2 (if ran pass 1) → walks it as each user, updates docs + CHANGELOG, writes PR "How to use". FLOW OK or FLOW ISSUES.
   9. Monica → review: code, security, simplicity (runs `scripts/simplicity.sh` first, 0 tokens). APPROVED or CHANGES REQUESTED. More complex without a reason = changes requested.
5. **Fix loop.** Chandler fails, Janice finds flow issues or Monica asks changes → back to Joey → test + walk + review again. Max 3 rounds. Still bad → stop, tell user.
6. **Wrap up — spec.** Ross fills `SPEC.md` Part 2: steps taken, changes, changes vs plan, how tested, review + security, open questions. Status = DONE (or STOPPED + why). Then:
   - **Repo:** copy to `docs/specs/<task-id>.md` in main repo (or folder repo already uses for specs/ADRs). Commit on feature branch, so it goes in with the PR.
   - **Jira:** post short summary + spec as comment on ticket.
   - **Wiki:** create or update page in project space (Confluence, GitHub wiki, Notion — whatever project has).
   - Use connector or CLI if have one. None → tell user, give spec text to paste.
   - Show user spec first. Post to Jira / wiki only after user OK.
   - Also give PR title + text. No push, no PR without user OK.
7. **Final report (ask first: "Want final report, MD + HTML?" — unattended → yes, it's free).** Run `scripts/build_report.py <task-id>`. Makes `REPORT.md` + `REPORT.html` in task folder: per Friend what they did, why, why best; verdicts; cost per step; open questions. Built by script from each Friend's `## Report` section → 0 model tokens. Never write the report with a model. Copy both next to spec in repo if user wants (`docs/specs/<task-id>-report.*`).

## Stay on track (long tasks)
Long tasks fill the context. Then Friends get dropped and questions get lost. Rules:
- **`STATUS.md` is the memory.** Ross updates its top block after every step: `Now:`, `Next:`, `Waiting on user:`, `Fix round:`. Anyone resuming (after compact, new session, other tool) reads `STATUS.md` first and carries on from `Next:`.
- **User asks something mid-task → Ross answers first,** in plain words, then says which step comes next and continues. Never skip a question. Never go quiet. Question waiting on user → it is in `Waiting on user:` and in the message, and Ross stops and waits.
- **Every message during a task says who talks** (`Ross:`, `Phoebe:`...) and ends with a short status: done / next / waiting.
- **Compact at checkpoints.** Ross saves `STATUS.md`, then compacts (or asks user to run it if host only lets user): after planning (step 4.4), after each fix round, after every 3 Friend steps, and any time context is over ~60% full or long tool output came in. Command per host: Claude Code `/compact`, Codex `/compact`, Copilot CLI `/compact`, Gemini CLI `/compress`, others: their own. After compact: read `STATUS.md`, `SPEC.md` Part 1, the next Friend's `BRIEF.md`. Nothing else.
- Friends as subagents/CLI runs keep their own context: main chat gets back only "done, see OUTPUT.md" + verdict. Never paste whole outputs into chat.
- Ross playing all Friends himself (no subagents, no CLI) → compact more: after every Friend.

## Save tokens (cost first, no gimmicks)
- Report + HTML = script, 0 tokens. Folders, spec skeleton, cost log = scripts, 0 tokens.
- Suggest strongest model only where it pays: planning, design, security. Cheaper for code, tests, anything mechanical. User decides.
- Briefs ≤ 15 lines. Pass file paths, not file text. Each Friend reads only files its brief names.
- `OUTPUT.md` ≤ 60 lines. `## Report` ≤ 5 lines. Caveman style everywhere.
- Skip Rachel without UI/API change. Skip Janice without user-facing change. Gunther only when sent.
- Fix rounds: send only failing items, not whole history. Max 3.
- `COSTS.md`: one row per step (friend, tool, model, time). `run_role.sh` adds rows. If tool shows tokens or cost (Claude Code `/cost`, Codex and Copilot stats), Ross writes them in. Expensive step → tell user.

## Rules for all
- No copyright risk: no quotes, lyrics or scripts from the show or anything else. Names + own lines only.
- Team lines only in status updates. One per update max. Code, commits, reports = plain and serious.
- Stay in `work/<task-id>/`. Write only own folder (Joey also repos; Janice also docs files in repos).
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
