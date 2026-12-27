# The mechanisms of the rivals beside ours (code of 2026-12-27)

Nothing of theirs was run. Paths are inside each repository; `≈` = the line is approximate. **skills** = `vercel-labs/skills` main cf40f6e, **gh** =
`cli/cli` 0c8853f, **mise** c63e9a7, **clawhub** 4a4ad16 (June, part of the code), **SkUpd** = `Kowjirow/skill-update`, **ASU** = `choonhows/agent-skills-updater`,
**tide** = `nexcore-skilltide`, **Hub** = `qufei1993/skills-hub`, **Manager** = `xingkongliang/skills-manager`, **skillhub** = `nimonht/skillhub`, **six** =
`sixmillorcore-star/skill-updater`, **sxx** = `sxxrfx/skills-update`, **porter** = `agent-skill-porter`. "Ours" = `design.md`; line numbers of ours are of
`skill-refresher.sh` fdb9b69. Sizes of proposals in lines (sh / PowerShell) are estimates.

## 1. Where an installed skill came from

| Tool | Asks, in order | Login | Compares | Chooses; when not certain |
|---|---|---|---|---|
| SkUpd `origin.mjs:17-96`, `skill-update.mjs:873-925` | lock of `npx skills`; GitHub links in the skill's own text files; repositories of skills already tracked; Claude Code marketplaces on disk; skills.sh by name (and by the owner a link names), 5 most installed | no; git clones | all files with every commit of the folder, up to 200 | first exact match in that order; not exact: shows how many files differ, a person decides; can be re-tracked |
| ASU `agent_skills_updater.py` `resolve_all` | git remote; locks; links in the head of SKILL.md; known repositories, most stars first; skills.sh, 4 most installed; repositories of that name; GitHub code search by `name:` + 8 words of the description | only for code search | likeness of the text or share of equal files with HEAD only, ≥ 60% | likeness, +5 points beat installs; a guess under 100 stars or 75% is never updated until `pin` (`:56-57,653`) |
| tide `sources.js:71-103` | remote; lock; `official_repository`/`repository`/`source` in the head; README link to a repository named like the skill | no | nothing at that point | first; no search at all |
| gh `update.go:230-255` | its own metadata in SKILL.md, with the repository's number | yes | tree hash | asks the person; no terminal: skips |
| clawhub `skills.ts:188-195,1483` | its registry by folder name **and** hash | no | sha256 of lines `path:sha256` | match or "local changes" |
| skills, mise, dotagents, tackroom, Hub, Manager, skillhub, sxx, six, agent-sync, porter, ags | only their own record or that of `npx skills`; a person may give the address (Manager, skillhub, Hub partly) | | | "local", never updated |

**Catalogues that answer by a hash.** None gives a repository for a bare hash without a key:
- clawhub: `https://clawhub.ai/api/v1/resolve?slug=pdf&ownerHandle=awspace&hash={sha256 of "SKILL.md:{sha256 of the file}"}` → `{"match":{"version":"0.1.0"}…}`; without `slug`
  400, a slug of several owners 409. It proves a version of a skill in its registry, not a git repository.
- agentskill.sh: `https://agentskill.sh/api/agent/skills/version?slugs=anthropics/pdf` → first 7 hex digits of sha256 of SKILL.md; without a slug 400; 503 once in four calls.
- Software Heritage knows git's own file hash: `POST https://archive.softwareheritage.org/api/1/known/` with `["swh:1:cnt:{hash}"]` → `true` (120 an hour), but where the
  file is, `/api/1/provenance/whereis/…`, answers 401.
- Search by content without a login: Sourcegraph (`https://sourcegraph.com/.api/search/stream?q=…`) answers, in 30 to 40 s, from part of GitHub, copies first; grep.app gives a browser check (429).

**Numbers.** 120 skills (two draws of 60: `measure/gather.py 9` and `10`, `judge.py`), 82 of them also in an older version. "Bought copy": a stranger puts the very same
file into a new repository and buys the most installs, as was done in December; columns: fresh, and prepared a month ahead with 100 stars.

| Rule | present: right / wrong / to a person | older: right / wrong / to a person | falls for a bought copy (of 120): fresh / prepared |
|---|---|---|---|
| tide | 8 / 0 / 112 | 7 / 0 / 75 | 0 / 0 |
| ASU without code search | 99 / 3 / 18 | 30 / **14** / 38 | 0 / 113 |
| SkUpd | 112 / 3 / 5 | 78 / 2 / 2 | **108** / 108 |
| **ours now: proved, installs, then stars** | 114 / 2 / 4 | 78 / 3 / 1 | **120** / 120 |
| proved, stars, then installs | 110 / 6 / 4 | 77 / 4 / 1 | 6 / 16 |
| proved, who had it first | 108 / 8 / 4 | 68 / 13 / 1 | 120 / 120 |
| proved, official author, then ours | 114 / 2 / 4 | 78 / 3 / 1 | 78 / 78 |
| proved, 30 days, one owner leads both (R3) | 109 / 2 / 9 | 76 / 1 / 5 | 0 / 17 |
| **N**: below | **114 / 0 / 6** | **78 / 1 / 3** | **0 / 13** |
| N, and at least 100 installs or stars | 113 / 0 / 7 | 78 / 0 / 4 | 0 / 13 |

**N**, tested as an own idea: (1) a proved repository that the installed SKILL.md itself links to is taken; (2) forks are left out, a fork's parent is looked at in its place; (3) of
those that had the skill 30 days ago, one owner that leads by installs and by stars; (4) else the leader by installs, if on skills.sh's official list; (5) else a person.
- (1) needs no trust in any number: the user's own file names the source, and a stranger cannot alter it. Rare (8 of 120), 8 right of 8. A link without the proof is not enough:
  collections name the author they changed the file of (`rmyndharis/antigravity-skills`).
- (2) both present errors of ours were `Nuos/code-hyperframes`, a fork; its parent is the author, whom neither the catalogue nor the name search had named.
- How to cheat N: prepare for a month, buy more stars than the author has; works on authors with under 100 stars (10 of 120, among them `clerk`, `prisma`, `twilio`) and where no other source is known.
- Right or wrong is by owner. For 14 skills the repository they were taken from is not the author's, or not the only right one; `measure/truth.json` has the decisions, by dates of the file, by who is named, by the vendor (Twilio, Temporal, Resemble).
  ASU was re-made by the likeness of SKILL.md alone, so its numbers are close, not exact. No skills of small unknown authors are in the set beyond those of collections.

**What each needs.** Candidates: mean 45, most 128. The five most installed and the first five by name hold the right one for 112 of 120, with 7 questions a skill; all of them, 113.
Counted requests of the 60: histories 1.2 a skill now, 1.4 with N; N adds one search (10 a minute: stars, birthday, `fork`) and `HEAD@{30.days.ago}` of a file, not counted;
the search says that a repository is a fork, not whose: the parent is one counted request, `/repos/{owner}/{repo}`, wanted only if the leader is a fork. Without a login throughout.

**The quick question is not without a limit.** After some 4,000 in three minutes GitHub answered **401 "Repository not found" for every repository** to `POST …/git-upload-pack`, `anthropics/skills`
too, also to the daily question for the latest commit; seen from 20:00, 200 again at 20:09. `GET …/info/refs`, Atom, raw and the API went on answering. `search` (`:450`) takes this for a certain "no"
and drops the author in silence; `refs` (`:255,587,737,930`) takes it for a deleted repository. `add-all` of a hundred skills asks some 4,500 such questions, twice that where a file has CRLF.

**The catalogue's own signs.** Installs: one GET `https://www.skills.sh/tele/t?event=install&source=…&skills=…`, no key and no identity of a machine in it (`telemetry.ts:3,70-111`, `pipeline.ts:1494-1570`), sent by `add`
only, not by `update`: whoever can call curl can count; whether the server drops repeats is not visible, and was not tried. "First Seen" is on the skill's page only (120 KB): right for `hyperframes` (the copy has
none), `gsap-react` (Mar 20 against Apr 17), `figma-generate-design` (Mar 24, Aug 26), but it says no more than `HEAD@{30.days.ago}`, which is lighter. Official: 103 owners; the author is one for 44 of
120; alone it errs (OpenAI's copy of Twilio's skill). A confirmed domain (`isVerified`): 63 of the right sources, 24 copies too.

- **Leave out step 4**: it decides 2 of the 120 (`figma-generate-design`, `notion-meeting-intelligence`, both of `openai/skills`) and 1 of the 82 (`agents-sdk` of Cloudflare), and saves from no bought copy. Without it N gives 112 / 0 / 8 and 77 / 1 / 4, bought copies 0 / 13.
- **Take N without step 4 in place of "installs, then stars"**, for `add-all` and `add <name>` without a terminal; in the dialogue the same order, with "names itself in the skill", "fork" and "new" shown. ~45 / 40 lines.
- **Take the short list and the 401 rule**: ask the first 5 + 5, the rest only if none is proved; a 401 to a POST counts only if `GET {repo}.git/info/refs?service=git-upload-pack` says 401 too. ~10 / 10 lines. Saves 6 of 7 questions.
- **Take from ASU and SkUpd: repositories already known first.** The list of a repository in which one skill was proved is there already: look in it for the very file of the others (ASU `bundle_sweep`). It would reach
  the 4 of 120 that no search names (two of `openai/plugins`, one of ComposioHQ, one of sickn33) once another skill of theirs is there. ~8 / 8 lines, no request.
- **Leave** the proof by history: likeness with HEAD (ASU) made 14 errors on 82 older versions, ours 3. **Leave out** clawhub, agentskill.sh, code search.

## 2. The wait

| Tool | Clock and measure | Too young | Default |
|---|---|---|---|
| mise `install_before.rs:13`, `github.rs:1320-1478` | committer date | newest old-enough first-parent commit; never moves backwards | **24 h**; exclusions |
| skills `commit-policy.ts:22-60` | HEAD of the repository; the later of committer date and GitHub's `verified_at` | nothing; a signature is required | off |
| dotagents `git.ts:145-187` | committer date, no `--first-parent`: a merged old-dated commit passes | the previous one, may be older than the installed | off; exclusions |
| tackroom `skill_sources.go:34`, `cooldown.go` | committer date; the code itself says it is the author's | update: nothing; add: the previous one | 72 h |
| porter `git-repo-cache.ts:146-165` | committer date of the folder | the previous one, also downgrades | off |

Others: not found. Ours measures from the day we saw it, by the host's clock, for the skill's own files: a forged date does not deceive it. It deceives all of theirs, except `skills` with signatures on. Worse: a
skill changed more often than every 3 days waits (2% over two weeks, `docs/research.md`); theirs do not, at the price of versions already withdrawn. **Leave.** Taking `verified_at` is no gain: unsigned commits lack it.

## 3. Noticing a new version

| Tool | Asks | Limits |
|---|---|---|
| skills `blob.ts:101-292,581` | one recursive tree a repository, compares the folder's tree hash | without a login first; token only after 403 or 404 |
| gh `update.go:287-340` | repository, latest release, tree; so follows releases, not the branch | login |
| skillhub `sh_git.c:124,202`, Manager `git_fetcher.rs:1899`, tide, sxx `clones.rs:39` | `git ls-remote`, then a fetch if it moved; Manager and skillhub compare the folder's tree | none counted |
| Hub `installer.rs:1202-1330` | a shallow clone each day | none counted |
| gstack `gstack-update-check:390-485` | `ls-remote`, answer kept 60 min, failure 10 min | – |

No ETag anywhere. Ours, 54 bytes for the latest commit, one counted request only if it moved, is the lightest. **Leave**, with the 401 rule above: it matters here most, a machine behind a shared address would see "the repository is
no longer there". gstack
learned the same (`:60-63`, after 45 releases of silence): no answer is written as "unknown", never as "up to date"; the `status` of ours gives the day it last asked.

## 4. Looking at what is new

| Tool | Looks for | On a bad mark |
|---|---|---|
| skillhub `sh_engine.c:91-107,751`, `sh_review.c:36`, `sh_scan.c:279-370`, `sh_reports.c:24-325` | new or changed script; new finding (pipe to shell, bidi and tag characters); **an audit worse than at the last update** | held back until a person agrees; the notification forgets to say so |
| SkUpd `risks.mjs:13-69` | new script, hook or MCP settings, changed `allowed-tools`, `curl … \| sh`, `sudo`; only added lines | shown; a person applies anyway |
| tackroom `audit_rules.go:35-47,483` | injection, stealing, invisible characters | critical stops it; accepted by name |
| skills `audit.ts:16-23,513-540` | the catalogue's three auditors | asks; without a terminal stops at "critical" only; no answer = go on |
| agent-sync `audit.py:21-85` | a separate command, not asked before an update | – |
| mise, dotagents, Hub, Manager, gh, porter, six | nothing in the text | – |

**The auditors** (`measure/audits.py`: 60 repositories changed last, 329 skills; `https://add-skill.vercel.sh/audit` and `https://www.skills.sh/tele/audit` answered the same; five auditors with a summary at
`https://skills.sh/api/v1/skills/audit/{owner}/{repo}/{skill}`). Analysed after the latest change: of 11 skills changed within a day, 2 (Gen, Snyk) and 1 (Socket); within 1 to 2 days 7 of 9 and 4 of 9; 2 to 3
days 4 of 4; **3 to 7 days 45 of 46**. So at the end of our wait the new version has nearly always been looked at. The answer names a time, not a version: that it was the new text is inferred.
Bad marks: Gen high 13 of 328, Socket critical 17, **Snyk high or critical 100**: Snyk's mark cannot stop anything.

- **Take: ask the auditors when the wait is over.** Hold if Gen or Socket is high or critical now and was not when the version in place was put (skillhub's baseline); an analysis older than the change, or no answer, holds nothing. `status` and the dialogue say why;
  `add` again agrees. ~20 / 18 lines, one request a new version, GitHub only. It sends the skill's name to skills.sh, as the search does; README should say so.
- **Measure** first: ask daily for two weeks for the 329 skills and count how many turn bad and stay so; the share of false holds is not known.
- **Measure** new scripts, hooks, `allowed-tools`: over the histories of `s.json`, how many updates bring one. If a few percent, a line in `status`, not a stop: a silent program that waits for a person is one that stopped.

## 5. Putting it in place

| Tool | How | Edited by the user | A way back |
|---|---|---|---|
| skills `installer.ts:192,502` | deletes the folder, copies; can be left half done | lost, added files too | no |
| gh `update.go:470-573` | prepares aside, moves the contents out and in, puts back on failure; no recovery after a kill; its help promises to keep added files (`:108`), the code deletes them | lost | no |
| skillhub `sh_store.c:665-781` | journal, two renames, finished at the next start | lost in the automatic run | 3 copies, `rollback` and hold |
| Hub `sync_engine.rs:776`, `content_recovery.rs:291`, `skill_store.rs:1413` | two renames | refuses the update | 1 copy; what was rolled back does not return |
| Manager `skills.rs:247,3968`; six `Backend.ps1:216`; clawhub `skills.ts:1800` | two renames | held back, or asks | six: copies |
| mise `declared.rs:1024,3649` | whole version aside, mark written last | set aside as `.name.edited-N`, reported | store |
| SkUpd `core.mjs:387-420`; gstack `gstack-ff-update:278-338` | file by file | three-way merge by git; what does not merge is kept apart | backups; a git reference |
| sxx `keep.rs:90-131,377` | atomic exchange, note before the start | skips | restores what was cut short |

Ours: file by file, probe first, list of the previous version, unfinished work finished later; only SkUpd and porter also keep added files and go on updating. On Windows a renamed folder fails where a terminal stands in it: ours is safer. Worse:
an edited file is overwritten without a trace; all but skills, gh, dotagents, porter and skillhub spare it.
- **Take: keep the edited file.** If a file to be replaced or deleted has neither the old nor the new hash, copy it to `~/.skill-refresher/<skill>/edited/<date>/` first and say so in `status`. The hashes are known already. ~8 / 8 lines, no request.
- **Leave** merging (needs git) and going back: old versions are in the repository.

## 6. Where to

Lists: skills ~78 harnesses (`definitions.ts`), skillhub 75 (made from the former by a script), Hub 67, Manager 59, gh 50, ours 96 folders. All theirs link to one copy (junction on Windows), copy if that fails; Antigravity does not read junctions (Manager `sync_engine.rs:293`): copies are right.
No later harness is filled by itself except by tackroom and dotagents `sync`. **Every fixed folder of `skills` is in ours.** Missing, found in others:
- `forge/skills` (ForgeCode, Hub `mod.rs:920`), `.rovo/skills` (Hub `:978`, Manager `:796`), `.studio/skills` (WordPress Studio, gh `registry.go:352`), `.tirion/user/skills` (gh `:334`), `.devin/skills` (gh `:178`; skills says `.config/devin`), `.openclaw-autoclaw/skills` (Manager `:892`),
  `.workbuddy-ai/skills` (Manager `:939`); on Windows `AppData/Roaming/reasonix/skills` (skills `definitions.ts:44-48`). **Take**: 8 lines in each list; `.devin` and `.studio` rest on one source each.
- Folders moved by a variable: `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, `XDG_CONFIG_HOME`, `GROK_HOME`, `VIBE_HOME`, `HERMES_HOME`, `QWEN_HOME`, `AUTOHAND_HOME`, `OPENCLAW_STATE_DIR` (`definitions.ts`). Ours knows none; a scheduled start does not see a shell's variables, so skillhub writes them down when turned on
  (`sh_auto.c:528-560`). **Take**: at `add`, note the folders they point to. ~12 / 10 lines.

## 7. The schedule

| Tool | Windows | macOS | Linux |
|---|---|---|---|
| skillhub `sh_auto.c:127-432` | XML: StartWhenAvailable, on battery, only with a network, random 30 min; no console | calendar, background | OnCalendar, Persistent, OnStartup |
| agent-sync `schedule.py:71-176` | `conhost --headless`, hourly and at logon, works once in 20 h | every hour, at load | hourly; its `Persistent` has no effect on such a timer |
| Hub `system_scheduler.rs:111-258` | `schtasks` flags: no catching up, not on battery | interval or 03:00 | Persistent |
| six `Install.ps1:75-96` | 08:00, no catching up on purpose | – | – |
| tackroom `cron_apply.go:503-632`; sxx `daily.rs:111` | – | all under one name in Settings; sxx 10:00 | systemd or crontab; sxx prints a cron line |

skills, gh, mise, dotagents, porter, clawhub: none. One task for everything in all; ours one a skill, by the user's decision. Ours has what the best have (login and noon, catching up, battery, no window). **Leave.** A network condition is no gain: ours tries again after 1 and 10 minutes.

## 8. Its own renewal and removal

skillhub `sh_selfupdate.c:270-617`: signed list of hashes, tries the new file (`--version`) before the swap, only by a click. Hub, Manager: signed, by a click. six: hash from the API. agent-sync `tools.py:679-728`: newest version tag, unattended, no check. gstack: git, parses the incoming hooks first (`gstack-session-update:141-186`).
Ours: unattended, by hash, parsed, after the wait. No signature: whoever takes the author's account reaches every machine in 3 days; a signature needs a tool that sh and PowerShell 5.1 do not both have. **Leave**; protect the account. Removal: theirs leave the skills, as ours; Hub leaves its task behind.

## 9. Talking to a person

skillhub: a system notification only if something was updated or failed (`main.c:981`). agent-sync: a warning becomes a failure at the third in a row (`streaks.py`), windows that wait 12 h. sxx: one line in the terminal, "needs you" after 3 days of failures (`state.rs:31`); each error is one sentence and the command that mends it (`why.rs`).
The change is shown by SkUpd (`diff`, dated log) and sxx (`show`). Ours is silent, `status` tells. **Leave** the silence. **Take** a link to the change in `status`: `https://github.com/{repo}/compare/{old}...{new}`, one line, as skills does in `check` (≈`update.ts:1945`).

## 10. A skill that renews itself

gstack: a SessionStart hook, forked, always exit 0, once an hour, failures after 1, 6, 24 h, snooze 24 h, 48 h, 7 days, "never ask again" (`gstack-session-update:43,97,642`, `gstack-update-check:308-350`). SkUpd `remind`: reads the last check, one line, a new check in the background every 7 days. Both only in one harness and only while it runs.
Ours needs no session and asks nothing. **Leave.**

## Not checked

- What number of questions brings GitHub's 401, and whether 60 at once from one machine already count: tried once, unintentionally. Whether skills.sh drops repeated installs. What exactly the auditors read.
- clawhub's rules for leaving files out (absent from the part taken); ASU's code search (needs a login). Codeberg and GitLab were not in the set. Harnesses' folders were taken from the rivals' lists, not tried.
- Line numbers were taken by helpers; read again by me: ASU, tide, SkUpd search and risks, gh's swap, skills' wait, install count and audit, skillhub's schedule and variables.
