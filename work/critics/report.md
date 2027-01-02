# Report: the wave of critics over skill-refresher 0.8.1

Looked at: the worktree `skr-critics`, branch `critics` at `44e652a` (the same script as `next` before `for-all`: `install ADDRESS --all` for all programs, and the old `SKILL.md`). Findings that `for-all` has since overtaken need no mending: the two meanings of `--all` (now `--all` = all skills, `--for-all` = all programs), the text of `skills/skill-refresher/SKILL.md` (a critic of its own reworked it), and `paths-ignore` letting a push over README/SKILL.md pass the tests — all three are already mended on `next`.

**What can be used against somebody is named here only by its number, until it is mended: the whole report, with these places in full, is `local/critics/report.md` (not in git). Keep the two apart.**

Fifteen views, each with a file `work/critics/<view>.md`; what could be used against somebody is in `local/critics/security.md` (not in git; the S-n findings below are named there, not here). The tasks given are in `work/critics/tasks/`.

## 1. In short

The program is sound at its core and does the hard things well: one version is never half installed under a normal run, the wait by the host's log holds through moved clocks and weeks off, the author is told from the copies, nothing of a person's is lost, the two scripts really do the same, and against 165 real skills every folder it installed was byte-for-byte what git had. The weak places are three: **its own memory** (a `state` it cannot read stops a skill for ever and can delete the skill's files); **what it trusts without asking** (private file); and **what it does not notice has changed underneath it** (an older version put back by git, a copy brought by another tool, a second computer on the same folder). Most answers are true and clear; the untrue ones cluster where a host gives a wrong "200", where the state is damaged, and where something outside the program touched the folder.

Counts (merging what several saw as one): **weight 1: 12**; **weight 2: 58**; as the critics wrote them, before merging, 86 of weight 3 and 43 of weight 4. Verification: the heaviest cluster (the state, the private ones, the dialogue loop, `install`/`enable` answers) I reproduced myself in made-up homes on Windows and WSL (`local/critics/checks/`); the rest of weight 1 and 2 that can be made here followed in the night of 2 January (`wave23.py`, logs `check23-*.log`): **every one of them came again**, and where the critic had tried one script only, mostly in the other too. the real-host findings (R-*, S-R1) the critic ran on GitHub's throw-away machines with the logs since deleted.

## 2. Faults to mend, by the part of the program

Grouped so the mending can be handed out without two people in the same functions. sh name first, `.ps1` name second. "[✓]" reproduced by me, "[GH]" by the critic on GitHub's machines, "[read]" by reading the other script.

### State — `load` / `Read-State`, `save`, `outcome` (the worst cluster; one hand)
- **(1) A `state` that cannot be read stops the skill for ever, and the cure `status` names always fails.** Empty, zeros, a later format, in sh `\r\n` or a BOM: every daily run ends silently with 0; `status` → "its state cannot be read. Enable its updates again: … enable demo"; that command → "there is no public repository  on ." (T-1/O-1/T-5/W-3/C-via-state). [✓] *Where*: `enable_one`/`Enable-One` ignore the failure of `load`; `status`. *Do*: an unreadable state counts as none — look for the source as for a new skill. Ways out today: `disable` then `enable <address>`. (small)
- **(1) A `state` that lost its closing `end` (cut off, disk full) makes the next run delete every file that is exactly the author's, silently.** `save` checks for `end`, `load` does not (T-1/O-6). [✓] *Do*: `load` refuses form 2 without `end`. (a line)
- **(2) Skill back in its folder said to be in none; (3) a truncated-mid-line state called whole.** T-6 [✓], O-6. Same function.
- Also lands here: O-3 (sh, full temp folder → failed writes read as host answers; **2**) [✓ sh; of eight sizes the lasting "its author has removed it" came at one, 200 KB, the others healed the next day], and the privacy/answer finding S-T1 (see private file).

### Staging and folders — `finish`/`Complete-Broken`, `go_on_all`/`Resume-All`, `plan`, `place`/`Set-Files` (one hand)
- **(1) S-1**: private file. [✓ both]
- **(2 with the critic; 3 as I saw it) S-2** (Windows only): private file. [✓]
- **(2; 3 with the critic, but updates stop in silence) O-7** — our own skill folder unwritable, or a `lock` that is a plain file / wrong type: runs stop silently, `enable` says "being updated right now" for ever. [✓ both, for a lock that is something else; a folder that cannot be written to was not tried again] *Where*: `lock`/`Lock-Folder` gives one "no" for "held" and "cannot be made".

### Clones — `clone_git`/`Invoke-Git`, `pull`, `mend` (one hand)
- **(1) S-5 / S-C1**: private file. [✓ both]
- **(2) D-2** — `ARCHITECTURE.md` "never taken back" is false for a clone (`mend` does); doc + the one exception.

### Source search and choice — `find_sources`, `candidates`/`Get-Candidates`, `proved`, `choose`/`by_log`, `ranked`/`Get-Ranked`, `recorded`/`from_record`/`by_gh`, `locate` (the second-worst cluster; one hand, it is large)
- **(1) S-4**: private file. [✓ both]
- **(1) S-O1 / O-12**: private file. [✓ both]
- **(1) S-R1 / R-2**: private file. [GH on 2 real skills; ✓ both] **R-7 / H-11**: `enable <name>` often says "not found where it is from" with no reason, while the dialogue knows it. *Do*: call `why_left` from the `enable <name>` branch.
- **(2) A-1** — of several "only similar" sources only the one asked last can be taken; the rest answer "GitHub did not answer" (untrue). [✓ both] *Where*: `take`/`Use-Source` leave the commit set; `texts_of_it`/`Test-Targets` then ask the new repo at the other's commit → 404. (2 lines each + a scenario)
- **(2) A-3** (sh) — with a written-down source that never had the text plus two differing copies, the dialogue loops for ever and writes a file `1.not` in the current folder (name clash: `found`). [✓; the twin keeps it by name] *Do*: rename in `sift`/`follow`; needs A-1.
- **(2) C-3** — "only a repository that has your very copy in its history": only SKILL.md is compared, so a fork that changed only scripts is switched to the author, and the fork's files are then called "edited or damaged". [✓ both] *Do*: "has your SKILL.md in its history"; perhaps leave it to the person when other files match another proved source better.
- **(2) C-6** — "the skill links to somebody else → nothing chosen" is not so (`choose`). [✓ both]
- **(2) C-7** — "different skills under one name → enables nothing" is not so. [✓ both]
- **(2) R-8** — a root skill is not found if the repository has another folder of the skill's name (`locate`/`ranked` before `proved`). [GH]
- **(2) N-6** — a version pinned in another installer (`gh --pin`, `npx …#tag`) is updated without a word; `enable --all` would lift all pins at once. [✓ both] *Where*: `recorded`, `by_gh`.

### Hosts and the questions — `web`/`Send-One`, `many`/`Send-Many`, `refs`, `list`/`Get-List`, `current`/`moment`, `learn`/`about` (one hand)
- **(2) O-2 / H-3** — a wrong answer with code 200 (a `{}`, a login page, an empty file list) passes for "no"; one such answer to the file-list question stops a skill with "its author has removed it" until the repository has a new commit. [✓ both for the empty list, still so after four good days; `{}` for the list lasts in sh only, the twin heals but shows people "Cannot index into a null array"; `{}` for the repository: "no longer there" for a day, both; H confirmed the gap by mutation] *Do*: 200 without what was asked for is no answer; a "gone" skill is re-checked each day, same commit or not.
- **(2) R-3** (Codeberg) — no sub-folder found at an address; needs `%2F` not `/` in the tree question. [GH]
- **(2) R-4** — a SHA-256 repository cannot be installed/enabled and the answer blames the network (`refs` wants 40 hex). [GH]
- **(2) R-5 / R-6** — a GitLab 429, or a mirror it refuses, becomes "did not answer, or there is no network", with no source shown and no command; `many` leaves `limit` for callers to clear. [GH] *Do*: one place sets `limit` from a 429; when a silent host keeps the choice, show the proved ones with their commands and say who refused.
- **(2) E-2** — with curl < 7.66 (RHEL 8 family) one silent address voids the whole batch and blames skills.sh. [GH container] *Do*: on such curl ask one at a time; put an old curl in `test.yml`.
- **(2) C-14** — a file whose checksum did not match → "GitHub did not answer" (a proxy/guard that rewrites a download is looked for in the wrong place). [✓ both]
- **(3) R-10** [GH] — finding one source fetched >100 MB (a collection's recursive list, fetched twice); `--compressed`/decompression and keeping a list once fetched would cut it.

### "What lies there" vs. what the state says — `look`, `first_look`, `settle`, `unlike`, `authors` (one hand; it underlies several weight-1 reports)
- **(1) N-1 / N-4** — an older version put back by anything outside the program (git checkout, `chezmoi apply`, a restored backup, `git submodule update`, or another installer bringing a *newer* one early) is never corrected: `status` says "up to date"/"edited or damaged", the next version makes a lasting mixture, and for a clone nothing at all is said (`status` "up to date", `enable` "The latest version is installed"; it lasts until the next version). [✓ both, folder and clone; N-4 both] *Do*: in `look`, an `ok` folder whose SKILL.md is not the recorded version (and not already noted edited) becomes `new ?`; for a clone, HEAD behind `version_at` → `new -`; and before installing, ask `author_ever` for each differing file so a published file is no "edit". (a function each)
- **(2) F-3** — the dialogue says "The latest version is installed" of a skill whose file the person has edited, while `status` names the file. [✓ both] *Do*: compare before showing. **(3) N-9** — "edited or damaged" said of what `gh skill` itself writes into SKILL.md; compare without those head lines.

### Lock and two computers — `lock`/`Lock-Folder`, `schedule` (one hand)
- **(1, rare) N-2** — the sh lock is only a PID, so one home on two computers (or two programs on one shared skills folder) can leave a skill half-updated or stale with state `ok`, silently. [✓ sh, one home: of 24 rounds 4 ended wrong for good, `status` says "up to date" and names 40 files as edited; 13 were late by a day. Two programs on one folder of skills: by the critic only. Windows file-lock holds] *Do*: put the machine name in the lock, respect a foreign lock unless older than ~an hour, add `RandomizedDelaySec`.
- **(2) N-3** — the note `WHERE_ARE_MY_OLD_FILES.txt` is deleted by the other computer's check ("place not there" taken for "system cleared it"). [✓ both] *Do*: write the machine name in the note; another machine neither deletes nor shortens it.

### Scheduler and program install — `schedule`/`Register-Task`, `in_place`/`Set-InPlace`, `bring_itself`, `uninstall` (one hand)
- **(2) O-4 / N-7** — a deleted `~/.skill-refresher` (by hand or a cleaner) leaves its scheduler tasks for ever; `uninstall` says "not installed, nothing changed". [✓ both] *Do*: `uninstall` also removes `skill-refresher.*` tasks and runs when only tasks/links/shell-lines remain.
- **(2) E-3** (Linux) — from a shell without `XDG_RUNTIME_DIR` (`su -`, cron) `enable` wrongly says systemd is not running; `disable` leaves the timer. [GH container] *Do*: set it from `/run/user/$(id -u)/bus` when empty.
- **(3) E-4** the Windows daily task is bound to a UTC offset, not local noon (drifts after DST / a time-zone change); **E-6** the quoted name fails in cmd; **E-7** a shell-only `XDG_CONFIG_HOME` breaks enabling; **N-8** (sh) a copied home keeps an absolute-path link.
- **(2) C-10 / E-5** (Windows) — the command that the program shows is a syntax error in the command prompt, which README invites to. [✓; in PowerShell it runs] **(2, rare) C-11** (Windows) — it says that a new window knows the name, while something else runs under it. [✓ what is said and the order in PATH]

### Name reading and parsing — `inner_name`/`Get-InnerName`, `name_new`/`Set-NewName`, `parse`/`Read-Address` (one hand)
- **(1) R-1** — a `name:` with a blank is cut at the blank, so `install` uses the first word as the skill's name and moves away another skill already called that. [GH on 2 real skills; ✓ both: on Linux only if the first word is spelled in the same case as the other skill, `code review` and `code`; with `Code Review` the two lie side by side there. On Windows the case does not matter] *Do*: read the whole line; refuse it, use the folder's name. (2 lines)
- **(2) W-1** — a moved skill whose `name:` differs in letter case from the folder is followed on Windows, reported "removed" on sh. [✓ both] *Do*: compare without case in sh.
- **(2) W-2** — a skill-lock entry without `skillPath` is believed on Windows, skipped on sh. [✓ both]
- **(2) E-1** (Turkish/Azerbaijani Windows) — capital `I` refused in addresses and shown as `?` in names (`-match`/`-replace` fold case by locale). [✓ Windows, the address; culture set in the copy] *Do*: `-cmatch`/`-creplace`.
- **(2 with the texts' critic, 3 with two others) T-4 / O-5 / G-5** [✓ both] — a mistyped command (`enable demo Claude Code`, `update`, `install`) gets 20 lines of help, no word of what was wrong; **(4) W-6** capitals in addresses/flags taken on Windows, refused by sh.

### The dialogue — `talk`, `help_out`/`give_skill`, `one_enabled`, `several_picked`, `tell_it` (one hand)
- **(1) F-1** — typing `1` on a question's *help* screen installs the program and its own skill into every program, though the help just said numbers choose skills and nothing changes yet. [✓ both] *Do*: a yes/no naming the programs, or a row that no list numbers. (F-11 is the same root.)
- **(2) F-2** — choosing several skills silently leaves out a different skill of one name; afterwards it shows only under "install into other programs". [✓ both] *Do*: say it in the dialogue and on the skill's screen.
- **(2) F-4** — the "how many days" help says 0 = next check; it is at once. [✓ both] **(3) F-5** — "I want it now" has no row of its own.

### Answers / texts — `what_happened`/`tell_it`, `outcome`/`standing`, `say`, `misused`, `how` (one hand; ~30 wordings)
- **(2) A-2** (both) — of several folders that could not be put right only the last is named, and what only the person can put right may never be said. [✓ both] *Where*: `went_wrong`/`Set-Wrong` keep one sentence. *Do*: keep one for each folder.
- **(2) T-3** — `enable --all`: a skill refused midway is unnamed and "Nothing was changed" is said though others were enabled. [✓ both, on Windows too, where the critic had seen the right answer: it depends on which question the limit falls. The line "Not enabled, for the reasons above: s1, …" names s1 without a reason]
- **(2) S-3** (both): private file. [✓ both]
- **(2) N-5** — a skills folder that is a link into a dotfiles repo gets an untrue reason ("is a link to where somebody develops it", "none is from …") and a dead `install` command. [✓ both]
- **(2, privacy) C-8** — more than names+checksums leaves the computer: repositories linked inside any SKILL.md (hand-written ones too) are searched (SECURITY.md/README say otherwise). [✓ both] See also the privacy inventory in `security.md`.
- **(3, one 4) From the critic of our own skill** (`own-skill/report.md`, "For the others"): `enable` of a skill that lies only in a project lacks the sentence `enable --all` has; `status` names repository and folder but no address to copy; "take your change back first, for example with git stash" is followed by agents; `--safe-days 0` in the usage text does not say "at once", nor that it stays; the line on copies in other folders comes with every `enable`; README's "For an agent" begins with `install … --all` (G-7).
- **(4)** The `.ps1` says "a policy forbids scripts on this machine", every other text says "computer".
- The ~30 weight-3/4 wordings are in `texts.md` §"as it is → as it should be" and its word-list; T-7 ("not finished" for what waits the person), T-8 (copyable command mid-line), T-2=S-T1.

### Texts/claims that are only documentation (README / SECURITY.md / CHANGELOG — one hand, text only)
- **(2) C-1** — SECURITY.md "not installed on the day it comes out / the hacked version never reaches you" is false for `install` over a skill you already have: today's version goes in at once. [✓ both] Say it in SECURITY.md and README.
- **(2) C-2** — "an edited file stays until the author changes it" / "safe to repeat" is false for `install` (it moves your edits away). [✓ both]
- **(2) C-4 / N-10** — "updates a skill wherever you have it / every copy" fails for programs that nest skills in category folders (Hermes), and `install` makes a second copy. [✓ both] Either look one folder deeper for such programs (a narrow sign — agree first), or take the claim back.
- **(2) C-5** — "the program waits as long before it updates itself": self-update ignores `--safe-days`, and any README command from the web replaces it at once. [✓ both]
- **(2) C-9** — "for any skill, whatever installed it" holds only for the three hosts. [✓ both] **(3) C-15** "a forgery has usually been noticed and fixed by then" is not supported for skills.
- The full claim table (every README/SECURITY/CHANGELOG sentence, verdict, how tried) is in `claims.md`.

### The tests — `tests/` (one hand; see `tests.md`)
- **(1) H-1** — no test checks when the daily task starts; all 10 mutations of the triggers/persistence passed on all three systems, real scheduler included. Updates could stop with a green suite. *Do*: have `real.py` read the real scheduler after `enable`, and the stand-in record triggers/settings.
- **(2) H-2** a dialogue that hangs after its work passes (talk never checks the program ended, nor leftover answers); **H-3** "no answer is not a no" not held deep (a login page → "repository is no longer there"); **H-4** macOS often skips the real-GitHub parts and the run is still green; **H-5** "not a line lost" checked only before any byte moves; **H-6/H-7** checks that cannot fail or that pass if nothing was done (incl. `--safe-days 30` refused unseen, 19–26 scenarios each); **H-8** Windows-proxy promised, tried by nobody; **H-12** a mistyped scenario/flag name → "failures: 0", nothing ran.

### Documents for models — `CLAUDE.md`, `ARCHITECTURE.md`, `docs/` (one hand; see `documents.md`)
- **(2) D-1** the main-branch test rule lives only in `program.md`, not `CLAUDE.md`; **D-2** the clone exception; **D-3** `hosts.md` says no question is repeated, but the search retries on 403/429. Plus ~12 smaller (D-5 undocumented state keys, D-6 self-disable, D-9 no test-writing recipe, D-11 the `codeberg.org` default-branch trap, D-14 `SECURITY.md` off the map).

## 3. For the developer to decide (changes to what the program does or promises)

1. **The rule of S-R1 (private file), and a copy brought early by another tool (N-1/N-4).**
2. **Private / company-server skills (M-6).** The most-wanted thing elsewhere. Never hold a token; but clones fetched by the person's own git, with the wait counted from first sight (as where a host has no log), would cover most of it without touching a secret. Worth a design before 0.9; say "public repositories" in README meanwhile.
3. **Taking a skill out of programs again (M-7).** One command puts it into ten folders; none takes it out. The mechanism exists (a folder that gives way with nothing in its place). A third verb beside `disable`/`uninstall`, or at least the answer of `disable` naming the folders. 
4. **One scheduler task for all skills, vs. one per skill (M-15, L-1/L-2/L-3).** One-per-skill gives a switch in the system's settings that probably nobody uses, and costs, on Windows, a linear pile of PowerShells (552 MB for ten with no network), a log the daily starts push out, and — to be checked on macOS — one "Background Items Added" message per skill. A single start for all would cost little more than one skill does now. Largest architectural call here; measure macOS first.
5. **Offering the skill for agents once a month (planned).** Given "must never bother anyone" and that an agent passes the line to its user mid-task, one line after the first `enable`/`install`, no month, looks safer. The developer's wish, named here with that in view.
6. **The wait counted in whole days before the first look (meant).** Makes "installed at the first check" come 2.6–3.0 days after a version, not 2, for people who start the computer at odd times. `status` names the true day, so nobody is misled; leave it, or count in hours.

## 4. What is missing, and what is superfluous (detail in `completeness.md`)

Of weight 2 with the critic: M-1 to M-7 (M-1 to M-4 and M-9 [✓ both]; M-5, a way back to the version before, is decided and planned; M-6 and M-7 stand in §3).

Missing, almost all about *being told* (the program knows; the person does not): **M-1** `disable` forgets the source and the wait and may make re-enabling by name impossible; **M-2** the dialogue's first list shows green ENABLED for a dead or long-unchecked skill; **M-3** taking a waiting version at once leaves the wait at 0 with no reminder; **M-4** nothing records when a skill was last updated, so "what changed this week?" cannot be answered; **M-8** a daily-published skill never arrives and nobody says since when; **M-9** a first install does not say how young the repository/version is; **M-11** "no skills yet" sends the person away though `install` exists; **M-12** `update`/`list`/`remove` get only the help. Most are a line or a few.

Superfluous / should not grow: the monthly offer (above); the per-skill task (above); README's dozen near-identical web commands; the "copy found at the next daily check" line under every `enable`; `status` listing every moved file for ever (L-5).

## 5. What held (looked at hard, sound)

- One version is never half installed under a normal run; killed at every step, the next start finishes it (O, L, paths suite).
- The wait by the host's log: no version early across 1,376 of them, through moved clocks (−400…+4000 days), weeks off, rewritten history (L).
- Nothing of a person's lost: edits kept or moved-and-noted, own files kept, across a year and a full disk (O, L, claims).
- The author told from copies; stars/installs/commit-dates decide nothing; 30-day-oldest-folder rule (choice, claims).
- Real skills: every installed folder byte-for-byte git's, 149 on Ubuntu + 52 on Windows, every layout (real-skills).
- The twins: 434≈423 functions, same order, 575 comment lines and ~354 texts identical; behaviour alike but for W-1/W-2/W-4/W-5 (twins, architecture).
- One ranking, one `enable_it`, one `what_happened`, forward-only, no dead code (architecture).
- The documents' names all resolve; three fresh planners reached the right code in one pass (documents).
- Download hash-checked; redirects kept to https; no secret written to a file; proxy password reduced to `-` (security "Held").

## 6. Not taken over

- Of the findings of weight 1 and 2 that were repeated none failed to come again. Not repeated by anybody else than their critic: R-3 to R-8, R-10, E-2, E-3 (by reading it holds: the sh script never looks at `XDG_RUNTIME_DIR`), H-1 to H-8, and what was found by reading: D-1 to D-3, M-5 to M-7.
- The two meanings of `--all`, the own-skill text, the workflow's `paths-ignore` — overtaken by `for-all` (already mended).
- Findings about how PowerShell is started (`Bypass`/`RemoteSigned`) — excluded by the brief; being changed elsewhere.
- "Meant, and still odd" items that the docs/tests explain (e.g. clones never go back by design; the dialogue reading every digit-run as a number; a same-day install showing "waits until …"): left as meant, but listed because several critics stumbled.

## 7. Not looked at, and how

- **macOS**, but for two machines of GitHub's in the tests' view: launchd, bash 3.2, its awk, the "Background Items" message (M-15/claims), and S-2 there. → GitHub's macOS machines, which `real-skills`/`environments` reached only in part.
- **The real hosts from here** (allowance is the developer's): the "~13 skills an hour" figure, skills.sh counts, the private-advisory link.
- **The real schedulers** waking from sleep / flashing a window; a real power cut; a real month; Windows 10 1809; OneDrive placeholder files; real `chezmoi`/`stow`/`npx skills` (played by hand).
- **Git LFS, submodules, empty files** on real skills (none in the sample).
- Agents were single `reader` turns, not whole conversations with real tools.
- The changes merged after 13:50 on 1 January (the proxy, how PowerShell is started, the starters, the job `defender`, `tests/guards/`) have had no critic of their own; the third wave only worked on a version that has them.

## 8. A plan for the mending

Cut by the parts of §2 so no two people share functions. Order by how much each buys and what it unblocks:

1. **State** (load/save): the unreadable-state stop + the silent delete + the dead cure. Small, self-contained, highest harm-per-line. → review by the **texts** and **odd** critics.
2. **Staging & clones** (S-1 and S-5 of weight 1, S-2): one hand, one review. → **security** critic, same model as the mender.
3. **Source & choice** (S-4, S-O1, S-R1, A-1, A-3, C-3/6/7, R-7/R-8, N-6): the largest piece; do `for-all` first (done), then the trust rules, then the "only similar"/loop fixes, then the messages. → **security** + **claims** + **architecture**.
4. **"What lies there" vs state** (N-1/N-4, F-3/N-9): a function in `look`/`settle`; unblocks the neighbours and several "edited or damaged" lies. → **neighbours** + **architecture**.
5. **Hosts** (O-2, R-3/4/5/6, E-2, C-14): answers that blame the network; `%2F`, hash length, 429→limit, old curl. → **odd** + **real-skills** + **environments**.
6. **Scheduler/install & lock** (O-4/N-7, E-3/4/6/7, N-2/N-3, N-8): → **environments** + **neighbours** + **long-life**.
7. **Dialogue** (F-1, F-2, F-4/5) and **name/parse** (R-1, W-1/2, E-1, O-5). → **first-time** + **twins** + **environments**.
8. **Texts** (A-2 and S-3 first, they change behaviour; T-3…T-37, C-8 message) and **documentation-only claims** (C-1/2/4/5/9/15, D-1…): two text passes, last, after behaviour settles so wordings are not redone. → **texts** + **claims** + **documents**.
9. **Tests** (H-1…H-13): alongside each piece above — the mender adds the missing scenario — plus H-1/H-2/H-4/H-12 as a pass of their own. → **tests** critic.

Each weight-1/2 fix that changes behaviour is reviewed once by the critic who found it (woken by a message), on the mender's model.
