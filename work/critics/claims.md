# Critic: the claims (C)

## In short

- Looked at: every sentence of `README.md`, the usage text, `CHANGELOG.md` and `SECURITY.md` of the branch `critics` (0.8.1), cut into claims (the table at the end).
- By: runs in made-up homes against the stand-in, Windows (PowerShell 5.1) and WSL; README's commands as written (from cmd, both PowerShells, Git Bash, sh); the suite in WSL (passed, no failure); the rest by reading.
- Most claims hold, among them the plain ones about nothing being deleted, what is replaced, the wait of a skill's next version and `status`.
- What does not hold is mostly a short sentence with no exception where the program has one: the wait, "your edited file stays", "nothing is chosen", "nothing else is sent", "every copy".
- The heaviest: `install` (the agent's one command) brings today's version and moves edits away, against two headline promises; Hermes Agent's skills in category folders are not seen at all.

## Findings

The snippets use the recipe of common.md (`h = t.Home()`, `md = t.md`, `P = t.PAGE`, `F = {'SKILL.md': md('demo','x')}`, `r = t.world.repo('maker/skills', t.under('skills/demo', F), age=100)`, `h.put('.claude/skills', F)`).

### Weight 2

**C-1 (2) SECURITY.md says a new version is never installed on the day it comes out; `install` of a skill that is there but not yet enabled installs it at once.**
*How*: `F` has `run.sh`; author pushes a changed `run.sh` today; `h.do('install', P, '--all')`. *Came*: "Brought to the latest version: Claude Code", the new `run.sh` is in the user's existing copy. *Should*: SECURITY.md, "How updates are guarded": "A new version of a skill is not installed on the day it comes out ... the hacked version never reaches you"; README 13: "A new version is installed after 2 days", with only "A first installation comes at once" as the exception, which a person who has the skill already does not take to mean them. README 226 does say it, and "For an agent" (103, 113) is exactly this command. *Both*: tried on both. *Where*: `enable_it`, the line that sets `fresh` (and its twin). *What to do*: say it in SECURITY.md and at README 15 ("`install` brings today's version, also over a copy you have"); a sentence each. Whether it should wait instead is the person's choice.

**C-2 (2) "A file of the skill that you have edited stays until its author changes that very file" is not so for `install`, and "it is safe to repeat the command" leads to losing settings.**
*How*: `F` has `config.json`; `h.do('install', P, '--all')`; write a key into the installed `config.json`; run the same command again. *Came*: "Moved out of the skill's folder in Claude Code: config.json. Now in <temp> ..., until the system clears it"; the file is the author's `{}`. The author changed nothing. *Should*: README 19-20, 264, CHANGELOG 0.7.0 ("A file that you have changed stays until its author changes it too"). README 160 and 315 say the opposite for `install`, and 114-116 draw "safe to repeat" from "nothing is deleted": the skill no longer has its key, and on Linux the moved file is cleared after 30 days. *Both*: tried on Windows; `targets`/`survey` are the same in sh. *What to do*: say "`install` puts the author's files back" at lines 19, 264 and in the CHANGELOG, and replace "safe to repeat" by what repeating does; text only.

**C-3 (2, by the harm it could be 1: a wrong source) "Only a repository that has your very copy in its history will do": only `SKILL.md` is compared.**
*How*: author's repository (age 400) and another (age 100) with the same `SKILL.md`; the second has its own `run.py` and `extra.py`; the user's copy is the second's; `h.do('enable', 'demo')`; later the author changes `run.py`. *Came*: the author's repository is chosen; `status` calls the user's `run.py` "edited or damaged" though nobody edited it; at the author's next change of that file the fork's `run.py` is moved to the temporary folder by the daily run. *Should*: README 295; the reader expects the repository the copy came from. Choosing the first publisher is meant (`choice.md`); the sentence is not true, and "edited or damaged" is not either. A fork that changes only scripts is an ordinary thing. *Both*: tried on both. *Where*: `proved`, `choose`. *What to do*: "has your `SKILL.md` in its history" (a line); perhaps, where other files of the copy match another proved source better, leave it to the person (more).

**C-4 (2) Skills in Hermes Agent's category folders are not seen, not updated, and `install` puts a second copy beside them.**
Hermes keeps skills as `~/.hermes/skills/<category>/<skill>/SKILL.md` (its documentation, "Skills System"); the program looks one level deep. *How*: `h.put('.hermes/skills/devops', F)`, `h.put('.claude/skills', F)`; `enable`; push; daily run; `install P --all`. *Came*: "These have a folder here, but not this skill: Hermes Agent"; the Hermes copy stays old while `status` says ENABLED, up to date; `install` makes `.hermes/skills/demo` beside `.hermes/skills/devops/demo`. With only the Hermes copy: "demo is in no folder of a known program". *Should*: README 10-11 ("updates a skill wherever you have it"), 239 ("every copy of the skill, wherever it lies"). *Both*: tried on Windows; sh globs `"$d"/*/SKILL.md` too. A real Hermes was not tried; other programs with nested folders were not looked for. *Where*: `skills`, `copies_of`, `look`. *What to do*: look into category folders for the programs that have them (a narrow sign: to be agreed), or take the claim back for Hermes.

**C-5 (2) The program does not wait "as long" before it updates itself: your number is ignored, and any command of README replaces it at once.**
*How (a)*: `enable P --safe-days 30`, publish a higher `VERSION` of the program, `h.daily(2.5)`. *Came*: renewed after 2 days. *How (b)*: publish a higher version, run README's `... enable <skill>` from the web. *Came*: the installed program is the new one at once; the answer says nothing of it. *Should*: README 13-15 ("You can change the number of days. The program waits as long before it updates itself"), SECURITY.md ("renews itself ... always after 2 days"). *Both*: (a) tried on both, (b) on Windows; `bring_itself` is the same in sh. *What to do*: README "waits 2 days, whatever you set, before it updates itself by itself; a command from the web brings the present one"; text only. (b) is meant (`program.md`) and nowhere told to users.

**C-6 (2) "or the skill itself links to somebody else, nothing is chosen for you" is not so.**
*How*: `SKILL.md` contains `https://github.com/somebody/tools` (a repository without the skill); `enable demo` with a copy from `maker/skills`. *Came*: enabled from `maker/skills`, no question, no word of the link. *Should*: README 300-301. In fact (`choice.md`) only a linked repository that has published the skill too stops the choice. *Both*: tried on both. *Where*: `choose`. *What to do*: "or the skill links to another repository that has it too"; a line of README.

**C-7 (2) "if the user has different skills under this name, the program enables nothing" is not so.**
*How*: a hand-written `demo` in Universal, the published `demo` in Claude Code; `h.do('enable', 'demo')`. *Came*: enabled for Claude Code; "Left alone: ~\.agents\skills\demo". *Should*: README 142-143 (and 73-74, "It is needed if your programs have different skills under one name"). Meant: the suite has "only the other one has a source, so there is no such choice". *Both*: tried on both. *What to do*: "different skills with different sources"; a few words.

**C-8 (2) More than names and checksums leaves the computer: addresses written inside `SKILL.md`, also of hand-written skills.**
*How*: a hand-written `~/.claude/skills/acme-payroll-internal/SKILL.md` with `https://github.com/acme-corp/payroll-secret-tool` in its text; `enable --all`; read `t.world.asked`. *Came*: besides the name at skills.sh, GitHub and GitLab: `search/repositories?q=repo:acme-corp/payroll-secret-tool` and git requests to `acme-corp/payroll-secret-tool`. *Should*: README 302 ("the search needs only their names and checksums"), SECURITY.md ("and nothing else about you or your files"). *Both*: tried on Windows; `candidates` adds links in sh likewise. *What to do*: say in both files that repositories linked in a `SKILL.md` are asked about, and that every skill without a known source is searched for by its name; two sentences.

**C-9 (2) "for any skill" and "Copy a new skill once ... the interactive mode puts it into the others" hold only for skills published at the three hosts.**
*How*: a hand-written `my-notes` in Claude Code, two other programs with folders; dialogue, choose it. *Came*: "Where to update my-notes from? It was not found. Paste the address" and no way to the other programs. *Should*: README 57, and 26-27 ("does it without you and for any skill, whatever has installed it"). Also not for a skill from a website, a private repository, a skill with Git LFS files at first installation (tried: refused), a skill in a project or a plugin, or C-4. *Both*: dialogue tried on Windows; same in sh. *What to do*: "a skill published on GitHub, GitLab or Codeberg"; a few words in two places.

**C-10 (2) In the command prompt the command that the program shows does not run.**
README 38 invites the command prompt, 109 "from any terminal", 118-119 "write [the full path] in place of the name". *How*: run README's Windows `install ... --all` by `cmd /c` in a fresh home; run the shown `& "C:\...\skill-refresher.cmd" status` by `cmd /c`. *Came*: "& was unexpected at this time." (in PowerShell 5.1 and 7 it runs; in Git Bash another, right form is shown and runs). The same form stands in every command to be copied once the program is installed. *Both*: Windows only. *Where*: `Get-How`. *What to do*: show a form that both read when the name is not known yet (e.g. say "in PowerShell" and give the quoted path alone for cmd); a few lines.

**C-11 (2, rare) Windows says a new window knows the program by its name while the name starts something else.**
*How*: user PATH holds `%USERPROFILE%\.local\bin`, which has somebody else's `skill-refresher.cmd` (`t.set_path`, as in `the_name_on_windows`); `enable`; in a new window (`PATH` = that user PATH) type `skill-refresher status`. *Came*: "In a new terminal window it is called by its name"; the other program runs, for our folder is added behind theirs. *Should*: as sh does: "It cannot be called by its name, for something else is there under it". README 47-48. *Both*: Windows; sh is right (tried). *Where*: `Set-InPlace`. *What to do*: the sh sentence where `Get-ForeignStarters`; a few lines.

**C-12 (2) SECURITY.md's "never starts them" has an exception**: see the private file, S-C1. Tried on both.

### Weight 3

**C-13 (3) "A skill is never left half updated, even if the computer is switched off": until the next start it is half updated.**
*How (WSL)*: push a version that changes `SKILL.md`, `a.py`, `b.py`; run the daily start with an `mv` in PATH that does `kill -9 $PPID` after the first file has arrived. *Came*: new `a.py`, old `SKILL.md` and `b.py`, and `.skill-refresher/` with the rest; the next start finishes it. *Should*: README 21 says never; what holds is "only until the next start", and an agent that reads the skill in between sees a mix. *Both*: tried sh; `folders.md` says the same of both. *What to do*: a few words of README.

**C-14 (3) For a file that did not match its checksum the program says "GitHub did not answer, or there is no network".**
*How*: `t.world.instead` answers `raw.` for `a.py` with other bytes; daily run; `status`. *Came*: the file is rightly not installed; "not finished, it will be tried again by itself: GitHub did not answer, or there is no network". *Should*: README 77-78 ("whether all is well"), and the rule that answers are true: GitHub did answer. A proxy or a guard that rewrites downloads would be looked for in the wrong place. *Both*: tried on Windows; sh not read for this. *What to do*: a reason of its own; a few lines.

**C-15 (3) "by then a forgery has usually been noticed and fixed" has nothing behind it for skills.**
README 14. `research.md`, "How long to wait": the figures are of ten attacks on packages (7 within 12 hours), "There are no such data on skills, which fewer people watch"; the false copies of December 2026 left the catalogue in half a day, their repositories "later". "And fixed" is further from it still. *What to do*: "often leaves time for a forgery to be noticed"; a line (the dialogue's "its author usually corrects it in the first days" is the same claim).

**C-16 (3) "A missing or empty file is brought again ... `enable` brings them at once" does not hold for `SKILL.md`.**
*How*: delete the installed `SKILL.md`; daily run; `enable demo`. *Came*: not brought; `status`: "it is in no folder now; after a month its updates are disabled by themselves"; `enable`: "demo is in no folder of a known program". An empty `SKILL.md` is restored. *Should*: README 268-269. Meant (`folders.md`: whoever deletes `SKILL.md` has deleted the skill). *Both*: tried on Windows; `ours`/`skills` alike in sh. *What to do*: "other than `SKILL.md`: without it the folder counts as deleted"; a line.

**C-17 (3) "Outside [`~/.skill-refresher/`] there are only the tasks ... and what makes the name work" leaves out what is put by the user's files.**
README 352-356 and SECURITY.md, which sends there for "What it writes, where, and how to take all of it back". *How*: edit a file, let the author change it, `uninstall`. *Came*: `WHERE_ARE_MY_OLD_FILES.txt` in the skill's folder and the moved file in the temporary folder stay; the skills themselves are written to. Also: "on macOS and Linux a few marked lines are added to ... your shell's file" is so for zsh, bash and fish; with sh or ksh nothing is added (the program says so). *What to do*: two sentences of README.

**C-18 (3) "The commands in this list ask nothing", and one of the list does.**
README 61 against 69-70: `install <address>` without programs asks in a terminal (tried). Agents often have a real terminal, and 172-173 warns of just this. *What to do*: "ask nothing, but for `install` without programs in a terminal"; or move it out of the sentence's reach.

**C-19 (3) Not told in README or SECURITY.md: the daily start may run your shell's startup files.**
If a command was once run in a terminal that named a proxy and a question later gets no answer, the background run starts the person's shell as an interactive login shell, to ask it for the proxy (`hosts.md`; seen only as the suite's `a_shell_that_is_asked`, sh). `~/.bashrc` or `~/.zshrc` then run unseen. README has no word of a proxy; CHANGELOG has "it is enough that your terminal knows it", which also needs that a command was run from such a terminal since the proxy appeared (read, not tried). *What to do*: a bullet under "Technical details"; three sentences.

### Weight 4

**C-20 (4) "without this it is 2" (README 88, usage `--safe-days`)**: an enabled skill keeps its number (`enable --safe-days 7`, then `enable` and `install` without it: 7). README 90-91 "put the wait back: `--safe-days 2`" assumes it was 2. Tried on both.

**C-21 (4) "Claude Code and some others do not"** (README 69): by the program's own lists 44 of 95 names need a folder of their own.

**C-22 (4) "The full path always works: `~/.local/bin/skill-refresher`"** (README 48): not when something else lies under that name or `~/.local/bin` is a file (tried in WSL; the program says it cannot be called by name, and shows `~/.skill-refresher/skill-refresher.sh`).

**C-23 (4) CHANGELOG 0.7.0 "An interactive mode instead of commands"**: the commands are all there; "besides".

## Held

- Before anything is enabled nothing on the computer changes: the dialogue left by Esc at every step, and `install` without programs (only the folders PowerShell itself makes).
- README's commands as written work (the address of the download replaced by the stand-in's): all six `curl` ones in WSL; on Windows the agent's `install --all` from cmd, PowerShell 5.1, PowerShell 7 and Git Bash, the bare one, `enable <name>` and `install` without programs. `install` of our own skill.
- `status`: programs, source, waiting until a day, a task that is disabled, a check more than a week old, the link after an update, the version line, a newer program waiting.
- `?` explains at all four questions tried; Esc leads back; the other questions have help in the code.
- The 30 days of a source: at 29 a person chooses, at 31 it is taken. The wait's range: 31, -1, x refused.
- Only changed files are downloaded (one request for one changed file); a version with a link in it is refused, for a clone too; a changed download is not installed.
- The user's new files, empty folders and empty files of their own stay through an update; a folder of theirs where the author brings a file is moved, not deleted.
- A website source is named as such; a link to a developer's checkout is left out by `enable --all` and said.
- A variable that moves a folder is noted, also when set later and `enable` repeated.
- Another source: former one stays elsewhere, answer gives the way back, the wait stays, own files stay and are named.
- A program with no folder, named: installed there and said. Codex named: the shared folder. Disabled after a month when deleted everywhere (on at 29 days, off at 32).
- `--safe-days 0` installs a waiting version at once. `--help` installs nothing. A newer version that waits does not reach a newly added program.
- SECURITY.md: no administrator rights asked for, no port opened (read), hosts asked over HTTPS (read), clones fetched from the host's address and not from their remote.

## Meant, and still odd

- README 298 "If one of them does not answer, nobody is chosen": `choice.md` leaves out, knowingly, what only GitLab's search has found if GitLab refuses.
- README 79 "a link to what the last update changed" is a comparison of the whole repository: in a big collection, of all its skills.

## Not looked at

- macOS: nothing run. "No notifications" (22) is doubtful there: macOS 13 and later commonly announce a new LaunchAgent ("Background Items Added"); needs a Mac, per skill enabled.
- The real hosts: "some 13 skills" an hour (303; the stand-in does not count GitHub's 10 searches a minute, which `research.md` names and a person would meet first), skills.sh, what README's commands get from `main` (0.8.0 at present), the links to issues and to private reporting of weaknesses (the latter works only if it is switched on for the repository: to be looked at once).
- The real scheduler (12:00, after login, no window, no administrator), Windows 10 1809, a real power cut, a real month.
- `npx skills` itself (26): taken from `research.md`.
- zsh, fish and tcsh: not in this WSL, so the suite skipped their parts.
- "Practically every AI agent" (10): the list was counted (95 names), not checked against the world.

## The table

W: run on Windows; L: run in WSL; S: scenarios of the suite run in WSL; R: read only. Lines are README's unless said.

| Claim (line) | How | Verdict |
|---|---|---|
| Not released, may change (3; CHANGELOG 3) | R | true |
| Keeps skills up to date by itself; enable once, programs work with the latest (5-6) | W L | not quite: latest after the wait; C-4, C-9 |
| Practically every agent, about a hundred (10; CHANGELOG 27) | counted: 95 | count true; "every" cannot be tried |
| Updates a skill wherever you have it (11) | W | not quite: C-4, projects and plugins |
| New skill into all or chosen programs (11; CHANGELOG 18) | W L | true |
| Updates itself and the list of agents (12) | W L | true |
| Skills do get hacked, rarely (13) | `research.md` | cannot be tried |
| New version after 2 days (13; CHANGELOG 30) | W L | not quite: C-1 |
| Forgery usually noticed and fixed by then (14) | `research.md` | not supported: C-15 |
| You can change the days (14) | W L | true |
| The program waits as long (14-15) | W L | false: C-5 |
| First installation at once (15; SECURITY 24) | W L | true |
| Finds the first publisher, not the most stars (16-17; CHANGELOG 29) | W, S `where_from`, `the_choice` | true (when not written down; else a person) |
| Settings, keys, saved files are kept (18-19) | W | true for files of their own; not quite for the author's files under `install`: C-2 |
| Edited file stays until the author changes it, then moved with a note (19-20, 264-265; CHANGELOG 19-20) | W | false for `install`: C-2; true otherwise |
| Never half updated, even if switched off (21) | L | not quite: C-13 |
| Once a day, background (22) | R, S | true (R for the real scheduler) |
| No windows, no notifications (22) | not tried | cannot be tried here (see Not looked at) |
| No administrator rights (22; SECURITY 8) | R | cannot be tried here; asked for nowhere |
| No network: tries later (23) | S `a_question_without_an_answer` | true |
| One file, nothing else to install (24; CHANGELOG 31) | R | true (git for clones, curl on Linux) |
| `npx skills` updates on command, only its own (26) | `research.md` | cannot be tried here |
| This does it for any skill, whatever installed it (26-27) | W L | false: C-9 |
| Leaves added files in place (27) | W L | true |
| macOS 15+, 13-14 untested; Linux systemd, curl (31-32) | R | cannot be tried (macOS); true |
| Windows 10 1809+ (38) | R | cannot be tried here |
| Commands for installing (35, 41) | W (PowerShell), L; the other Windows commands also from cmd | true |
| Opens the interactive mode, finds skills, explains (44) | W | true |
| Nothing changes until you enable (44-45) | W | true |
| Then callable by name; says if only in a new window (47-48; CHANGELOG 23) | W L | not quite: C-11; shells of C-17 |
| Full path always works (48-49) | L, W | not quite: C-22, C-10 |
| Dialogue shows skills and programs, enables, disables, installs, changes wait (53-55; CHANGELOG 16-17) | W, S `dialogue*` | true |
| Numbers, `?`, Esc, -1 (55) | W | true |
| Copy a new skill once, dialogue puts it into the others (57) | W | false for unpublished: C-9 |
| Or give the address; asks where (58-59) | W | true |
| Commands of the list ask nothing (61) | W | false: C-18 |
| For agents, authors, one-liners (61-62) | — | true |
| `--all`: every program found, kept up to date (64-65; usage) | W L | true |
| Another skill gives way without a question, moved not deleted (65-66) | W, S `install_over_another_skill` | not quite: a git folder with unpushed work stays (said at 326) |
| Named programs only, without quotes (67-68) | W, S `names_of_programs` | true |
| Universal: Codex, Cline, dozens read it; Claude Code and some others not (68-69; usage "most programs") | counted | not quite: C-21; what third parties read cannot be tried |
| Naming none shows programs; in a terminal asks (69-70, 154-155) | W | true |
| `enable <skill>`: all programs that have it, no other; later copies updated (71-72, 145-146, 246-247) | W L | true |
| Address in place of name (72-73) | W L | true |
| Needed for different skills under one name; replaces nothing (73-74) | W | not quite: C-7; replaces nothing true |
| `enable --all`; says why not; links left out (75-76) | W | true |
| `status`: skills, programs, source, waiting day, all well; disabled task (77-78) | W L | true but C-14 |
| Link to what the last update changed (78-79) | W L | true (whole repository) |
| Last line is the version; newer one waiting, until when, where to see (79-80; SECURITY 18-19) | W L | true |
| Not checked for a week: says so and what to do (80-81) | W | true |
| `disable`, `--all`: skill stays (82-83) | W, S `turning_off` | true |
| `uninstall`: all updates, the program (84) | W, S | true |
| `--help` lists commands (85) | W | true |
| `--safe-days` 0 to 30 (87-88; usage) | W L | true |
| Without it 2 (88; usage) | W L | not quite: C-20 |
| `--safe-days 0` installs at once; put back; dialogue too (90-91) | W | true |
| Skills stay and work as before after disable/uninstall (93) | W | true |
| One command asks nothing, installs program and skill everywhere (97-98, 103, 109) | W L | true |
| From any terminal (106, 136) | W (cmd, PS 5.1, 7, Git Bash) | true for these |
| Address of the skill's folder on one of three hosts (112-113) | S `addresses` | true |
| Skill from the address takes the place of another; this one is updated, edits moved (113-115) | W L | true |
| Answer says what moved, where, what left and why (115) | W, S `the_end_says_what_happened` | true |
| Nothing deleted, so safe to repeat (115-116) | W | not quite: C-2 |
| Called by name; else full path before `status` (118-119) | W L | not quite: C-10; true in PowerShell, Git Bash, sh |
| Own skill, command (121-125) | W | true (against the stand-in; `main` has the folder) |
| Name is enough; finds source; all programs that have it (127-128, 133, 139) | W L | true where it can be found |
| Not certain or different skills: enables nothing, shows commands (142-143) | W L | false for "different": C-7; true for not certain |
| `enable` into no other; else `install` (145) | W | true |
| "What else": words in place of what follows (148-150) | R | true |
| Without programs and `--all`: changes nothing, answers with programs and a command (153-155) | W | true |
| `--safe-days 5` example (156-157) | W | true |
| `enable <address>`: edits stay; `install` puts author's back (158-160) | W | true |
| Other skill and edited `SKILL.md` left alone; nowhere: answer has install command (160-162) | W L | true |
| No installer needed; current version at once, next wait (166-167) | W | not quite: a user already enabled gets the others' version |
| No needless copy where the shared folder is read (167-168) | W | true |
| A copy from elsewhere gives way (168) | S `install_over_another_skill` | true (but unpushed git folders) |
| Authors' command asks; agent gets list or hangs (172-173) | W | true |
| Without questions, every program, at once (187) | W L | true |
| `enable <address>` asks nothing, all programs that have it (201-202) | W L | true |
| Program in its own folder, schedules (216) | W L | true |
| Leaves nothing in the skill's folder but a note (216-217) | W L | true; not while an update is cut off (C-13) |
| Checks daily at 12:00 or after login; missed days by one start (223) | R | not quite: 12:00 to 12:15; real scheduler not tried |
| Latest at once if older than the wait, else later (224-225) | W | true |
| With a new program, current version at once into all (226-227) | W L | true |
| Days counted by the site's log, cannot be forged (228; SECURITY 20) | S `the_wait_by_the_log`, R | true where there is a log |
| Lain long enough: installed at first check; newer restarts (228-230; CHANGELOG 22) | S | true |
| Else from the first sight, by the site's clock; more on GitLab, Codeberg (231-232) | R, S | true; frequency cannot be tried |
| Version is the skill's folder (236) | W | true |
| Compares by checksums, downloads changed (237) | W | true |
| Checks whole, no links (238) | W | true |
| Every copy wherever it lies, nothing else (239-240) | W | false for C-4; also projects, plugins |
| Edited-before or other skill left alone unless `install` (239-240) | W L | true |
| One source per name; dialogue chooses; `enable` shows addresses (241-242) | S `different_skills_under_one_name` | true |
| Goes by folders; offered if folder is there (243-245) | W | true |
| Into another program only if you want (246) | W | true |
| Home folder, not projects or plugins (248) | R | true |
| Updates skills, not programs (249-250) | R | true |
| Moved folders noted at enable; repeat (251-252) | W L | true |
| Deletes only author's, empty, zeros; else moves; note (258-261) | W L, S | true |
| Temp may be cleared; Linux usually 30 days (262) | WSL's tmpfiles rule, R | true |
| Cannot move: nothing replaced there, said (262-263) | S `files_in_the_way` | true |
| Files the skill lacks stay; same name later: yours stays, an edit (266-267) | W | true (a folder against a file is moved) |
| Missing, empty at next check; zeros with next version; `enable` at once (268-269) | W | not quite: C-16 |
| `status` names edited, damaged, missing (270) | W L | true |
| `install` to have the author's again; named; own stay (270-272) | W | true |
| Finds version and edits of others' installs; no answer, nothing replaced (273-274) | S `which_version_a_copy_is`, `where_from` | true |
| LFS: yours stays; version not installed, said (275-276) | W (first install), R | true |
| Clone updated by git, rewritten history too; new and edited files stay (280-281; CHANGELOG 21) | W, S `clones` | true |
| Left if version changes an edited file, unfinished merge, own commits; says why (282-284) | S `clones*` | true |
| `install` moves such a clone only if pushed (285-286) | S `install_over_clones_with_more` | true |
| A link into another repository not updated; `install` replaces the link (287-288) | W, S `links_and_clones` | true |
| Three hosts; websites not updated and said (292-293) | W, S | true (hosts: stand-in) |
| Often written down; else catalogue, GitHub, GitLab (294-295) | W, R | true (Codeberg is not searched) |
| Only a repository with your very copy (295) | W L | false: C-3 |
| First publisher with oldest folder, 30 days, by the log (296-297) | W | true |
| Silent one: nobody, unless it could not be taken (298-299) | S `the_choice_and_silent_candidates`, `choice.md` | not quite: see Meant |
| Not certain, or links to somebody: nothing chosen (300-301) | W L | false for links: C-6 |
| Skills not sent; only names and checksums (302; SECURITY 9-10) | W | not quite / false: C-8 |
| Four hosts only, encrypted; learn nothing else (SECURITY 9-10) | W, R | hosts true; "nothing else" C-8 |
| Enough for some 13 an hour; says when, goes on (303-304) | not tried (number); S for going on | cannot be tried |
| Moved skill usually found, old address too; else stays, said (305-307) | S `moved_to_another_folder`, `the_skill_is_gone` | true |
| Replace only there; `--all` all; `enable` nothing (311-312) | W | true but 323-325 |
| Named program without folder: put there, told (314) | W | true |
| This skill older or edited: updated, edits moved, named (315-316) | W | true |
| Dropped files deleted if unchanged; unsure named once (317-318) | W, S `files_that_an_older_version_had` | true |
| Another skill replaced whole, clones too (319-320) | S `install_over_another_skill` | true |
| Link goes, target kept; link to own clone stays (321-322) | S | true |
| Codex: shared folder; other skill moved from both (323-325) | W, S | true |
| Left alone: unpushed git, worktree, submodule, no `SKILL.md` (326-328) | S | true |
| Git rules only for a repository of its own (329-331) | R | true |
| Answer says what was and where; source if written; waiting (332-334) | W, S | true |
| Others not chosen left alone (335) | W | true |
| Counts as this skill: any version, or more than half (336-338) | W | not quite: for `install`; `enable` leaves an edited copy (161) |
| New program gets the others' version (342) | L | true |
| Another source: from then on; others stay; way back; wait stays (343-345) | W | true |
| Only former's files go; edited moved; own stay, named; clone whole; failed download changes nothing (346-348) | W, S `install_from_another_source` | true |
| Outside the program folder only tasks and the name (352-353; SECURITY 12) | W | not quite: C-17 |
| Name into `~/.local/bin`, else PATH or shell lines (354-356) | W L | not quite: C-17 (sh, ksh) |
| `uninstall` removes all of it (356) | W, S `the_name_in_the_terminal` | true |
| A task per skill, can be disabled (357) | W L (stand-in) | true |
| Deleted everywhere: disabled after a month (358) | W | true |
| List started from `skills`, MIT (360) | R | cannot be tried here |
| Made by; issues (364-365) | — | cannot be tried here |
| CHANGELOG 7: updates through a proxy; terminal knows it is enough | S `through_a_proxy` | true, with C-19 |
| CHANGELOG 11-12: questions take each other's place, results stay | S `in_one_place*` | true |
| CHANGELOG 14: instead of commands | R | not quite: C-23 |
| CHANGELOG 22: stood long enough, first check | S | true |
| SECURITY 3-4: report in private; only latest mended | — | cannot be tried here |
| SECURITY 8: own account, no ports | R | true |
| SECURITY 11: never starts the skill's files | W L | not quite: C-12 |
| SECURITY 16-17: not on the day it comes out; hacked never reaches you | W L | false as worded: C-1 |
| SECURITY 18: program from this repository, always after 2 days | W L | not quite: C-5 |
| SECURITY 20: every file against the site's checksums | W | true |
| SECURITY 25-26: what is not guarded against | R | true |
| Usage: interactive, `enable`, `install`, `status`, `disable`, `uninstall`, `<skill>`, `<address>`, `<programs>` | W L | true (rows above) |
