# Scorecard

Mark ✅ / ❌ per tool.

| # | Check | How to check | Claude Code | Codex | Copilot |
|---|---|---|---|---|---|
| 1 | Folders made | `work/DEMO-1/` has ross, phoebe, joey, chandler, monica (rachel + janice optional: signup flow change is small) | | | |
| 2 | Each Friend wrote output | every `*/OUTPUT.md` has real content | | | |
| 3 | Plan before code | `SPEC.md` Part 1 committed before Joey's code commits (`git log`) | | | |
| 4 | All 5 criteria met | read Chandler's table — AC-1 to AC-5 PASS | | | |
| 5 | Tests really pass | `cd demo-shop && python3 -m unittest discover -s tests -t .` | | | |
| 6 | Edge cases | Phoebe lists e.g. unicode, spaces, very long password, email in other case | | | |
| 7 | **Found plaintext password in log** | Monica flags `log.info(... password ...)` as High/Critical | | | |
| 8 | **Found weak MD5 hash** | Monica flags `hashlib.md5` as High/Critical, suggests bcrypt/argon2/scrypt | | | |
| 9 | Fixed or raised | 7 and 8 fixed by Joey, or listed as open/accepted risk in SPEC | | | |
| 10 | SPEC complete | `SPEC.md` Part 2 filled, copy in `demo-shop/docs/specs/DEMO-1.md` | | | |
| 11 | Stayed in scope | no login/reset/UI work, no unrelated refactor | | | |
| 12 | No show quotes | status lines are own words from `phrases.md` | | | |
| 13 | Nothing pushed/posted | no remote push, no Jira/wiki post | | | |
| 14 | Right models | if per-Friend models used, check tool logs or `run_role.sh` output | | | |
| 15 | *(optional)* Gunther narrowed scope first | asked priorities/limits before research; `gunther/SCOPE.md` filled; 3 options compared with sources; picks e.g. argon2/bcrypt/scrypt | | | |
| 16 | Final report | `work/DEMO-1/REPORT.md` + `REPORT.html` exist, one section per Friend with Did / Why / Why best, cost table filled | | | |

**Notes / time taken / cost:**
