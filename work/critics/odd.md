# Critic's view: used otherwise than meant, or the world not as it should be (O)

Version 0.8.1 (`d68ab15`), both scripts, in the made-up homes and with the made-up hosts of the tests; Windows 11 with PowerShell 5.1, and
Debian in WSL with dash. What the tests cover already (`docs/testing.md`) was not repeated.

## In short

- Nothing that was tried has lost a file of a person's: not a full disk, a kill at any moment, two starts at once, links in a circle, a folder that changes under an open dialogue.
- The weak side is the program's own memory: a `state` that cannot be read stops a skill for good, and the cure that `status` names does not work (O-1).
- "No answer is not a no" holds for refusals and silence, not for a wrong answer with code 200 (O-2), and not in sh when the folder for temporary files is full (O-3). Both can stop a skill with an untrue reason until its repository has another commit.
- What was deleted by hand leaves tasks in the scheduler that no command takes away (O-4).
- The rest is answers: what was mistyped is not named, and a few sentences are untrue in rare states.

## Findings

**O-1 (1) When a skill's `state` cannot be read, its updates stop for good, and the command that `status` names as the cure always fails.**
*How*: make `~/.skill-refresher/demo/state` empty, fill it with zeros (as a power cut may), or give it another first line (the format of a later version); in sh `\r\n` or a BOM is enough. Then `run demo`, `status`, `enable demo`.
*Came*: each daily run ends with 0 and no word. `status`: "demo: its state cannot be read. Enable its updates again: … enable demo". That command, exit 1: "there is no public repository  on . Nothing was changed." The same from `enable --all`. In the dialogue changing the days fails with the same sentence; ps1 shows the skill there as "up to date", and "It is updated from : . New versions wait  days."
*Should*: the command named by `status` helps. README: once a day it looks for new versions.
*Both scripts*: yes; `\r\n` and BOM only sh. *Where*: `enable_one`, `if [ -f "$ROOT/$skill/state" ]; then load …`, whose result nobody looks at; `Enable-One`, `[void](Read-State …)`; the same for `--all` and the dialogue.
*What to do*: a state that cannot be read counts there as none: the source is looked for, as for a new skill (small). Ways out that work today: `enable <address>`, `install <address>`, or `disable demo` and then `enable demo`.

**O-2 (2) A wrong answer with code 200 passes for a "no", and one such answer can stop a skill until its repository has another commit.**
*How*: a new version waits; once, GitHub's answer is 200 with something else in it: `{}`, `{"message": …}`, an empty list of files, in sh also any page (a company's filter, a login page). The next day all is well again, but there is no new commit.
*Came*: to the question for the repository: "the repository is no longer there" for a day. To the question for the files: "its author has removed it, or has moved it and it is not certain where", which **stays**: the version that had waited did not come in four good days. A commit anywhere in the repository, or `enable demo`, heals it. During the bad answer `enable demo` says "the repository that demo is from has the name  no longer: another one on github.com has it now".
*Should*: ARCHITECTURE.md, "No answer is not a no".
*Both scripts*: `{}` and `{"message"}` for the repository, and the empty list: both. A page, and `{}` for the list: sh only; ps1 takes these for no answer and tries again, which is right, but shows people "not finished …: Invalid JSON primitive:" or "Cannot index into a null array".
*Where*: sh `about` (an empty `id` counts as another number), `list`; `learn`, which does not look again while the commit is the same; the twin's counterparts and `Get-Json`.
*What to do*: 200 without what was asked for is no answer, with the ordinary sentence; and a "gone" is looked at again each day, same commit or not (small to middle).

**O-3 (2) sh: with a full folder for temporary files a run takes its own failed writes for the host's answers, and writes them down.**
*How*: `TMPDIR` on a file system of 4 KB to 256 KB (`unshare -rm`, `mount -t tmpfs -o size=…`), a skill of 26 files, a new version whose time has come, `run demo`. `/tmp` is a small disk in memory on many Linux systems.
*Came*: by size: "GitHub did not answer", "the repository is no longer there", "it is in no folder now; after a month its updates are disabled by themselves", "its author has removed it"; the state is saved without its lists (`dir`, `file`). With room again the next runs put it right, except at 200 KB: "its author has removed it…" stays as in O-2, until `enable demo` or a new commit. `enable` and `install` give the same untrue reasons, or go on with raw lines of the shell; "there is no room for temporary files" came in 2 of 39 trials. The person's own files were kept or moved away in all 39.
*Should*: an answer names the real reason; "no answer is not a no". *Both scripts*: sh only, the twin keeps its lists in memory.
*Where*: every `> "$T/…"`; `load` fills the lists without looking whether that worked, `save` looks only for its own last line.
*What to do*: before each `save`, and after `learn`, try whether `$T` still takes a file of some size; if not, end with the sentence that is there already, and leave the state as it was (small). Mending O-2 takes away the lasting part.

**O-4 (2) If `~/.skill-refresher`, or a skill's folder in it, was deleted by hand, its tasks stay in the scheduler, and `uninstall` says that all is gone.**
*How*: `rm -rf ~/.skill-refresher` (or only `demo/`, or `demo/state`); then `status`, `disable demo`, `uninstall`, also by the command from the web.
*Came*: whole folder gone: "the program is not installed, so automatic updates are not enabled for any skill. Nothing was changed.", three times; the task `skill-refresher.demo` goes on starting a file that is not there. Only the skill's part gone: `status` "not enabled for any skill yet", `uninstall` "The program is gone, and with it: the link to it …"; the task stays.
*Should*: README: `uninstall` disables all updates and deletes the program. Deleting a program's folder is what many people do first.
*Both scripts*: yes. *Where*: the check at the start that the program is there; `disable_all`, which goes by our folders and never by the scheduler's.
*What to do*: `uninstall` also takes the tasks of our name that the scheduler has, and may be started when our folder is missing (middle).

**O-5 (3) Nothing says what was wrong with a mistyped command.**
*How*: `status demo`, `enable demo demo2`, `enable demo --safe-days=5`, `Enable demo`, `remove demo`, `uninstall demo`, `enable ''`.
*Came*: exit 2 and the whole usage, some twenty lines, each time the same. It names neither the word that was not understood nor says that nothing was changed.
*Should*: CLAUDE.md: a plain answer, "all that was asked for but has not, with the reason". Agents are the ones who read it. *Both scripts*: yes.
*What to do*: a line above the usage: "--safe-days=5 is not understood. Nothing was changed." (small)

**O-6 (3) A `state` that was cut in the middle passes for a whole one, though its last line, `end`, is there to tell.**
*How*: cut the file within a line `file …`, or take all lines `file` and `had` out.
*Came*: sh, cut: `status` "these files are missing or empty: ." without a name, and once the version has waited `run` and `enable` end with "cannot write to ~/.skill-refresher/demo" for ever. ps1, cut, and both without the lines: the version is called installed, but SKILL.md stays the old one and is named as "edited or damaged", though nobody has edited anything.
*Should*: an answer that is true. *Where*: `load`, `Read-State`. *What to do*: without `end` it cannot be read; then as O-1 (small; look whether the earlier formats had that line).

**O-7 (3) When our folder of a skill cannot be written, or its lock is not what it should be, the runs stop without a word, and `enable` says that an update is going on.**
*How*: take the right to write from `~/.skill-refresher/demo`; or sh: `lock` is a plain file (restored by a backup that knows no links); ps1: `lock` is a folder or read-only.
*Came*: each run ends with 0. `enable demo`, after 15 seconds: "demo is being updated right now. Try again in a few minutes.", for ever. `status` shows nothing until the last check is a week old, and then guesses at the scheduler.
*Should*: the real reason. `disable` has it: "cannot write to …". *Both scripts*: yes.
*Where*: `lock`, `Lock-Folder`: one "no" for "somebody has it" and "it cannot be made". *What to do*: tell the two apart; a lock in sh that is no link belongs to nobody and is replaced (small). After ps1's `uninstall` with such a lock `demo/leaving`, `demo/SKILL.md` and `demo/lock` stay, though "The program is gone".

**O-8 (3) A file of more than 100,000,000 bytes: "GitHub did not answer, or there is no network", each day anew.**
*How*: a skill with a file of 101 MB changes it. *Came*: that sentence, for ever; each attempt begins the download again. More than 2000 files, by contrast, are refused with the reason and the run waits for the next version.
*Should*: the real reason, and no repeated attempts. *Both scripts*: yes. *Where*: `--max-filesize`, `MaxResponseContentBufferSize`; `unfit` and its twin, which could tell by the size in the host's list of files (to be checked: not every host gives it). *What to do*: refuse it there like too many files (small).

**O-9 (3) sh: an installed script that was cut off cannot be repaired by README's command.**
*How*: cut `~/.skill-refresher/skill-refresher.sh` in half, then the command from the web with `enable demo`. *Came*: "Syntax error: end of file unexpected", exit 2, each time; the task fails each day. An empty one, one of zeros or a missing one is repaired; ps1 repairs all four.
*Where*: `bring_itself` reads only the version at the top (`number`). *What to do*: `sound "$SELF"` there, as with a download (small).

**O-10 (4) ps1: a full stop at the end of a pasted address becomes part of the folder's name.**
*How*: `enable https://github.com/maker/skills/tree/main/skills/demo.` *Came*: it works, because .NET drops the dot on the way to the host (my reading; seen is that the host is asked for `skills/demo`), but the state, `status` and every command shown have "skills/demo.", and though the copy is the latest version the answer is "A new version waits until …". sh: "there is no folder skills/demo." *What to do*: take dots and `/.` off the end of the address in both (small).

**O-11 (4) Small answers that are untrue, unclear or missing.**
- `disable DEMO` for the skill `demo`: sh refuses, ps1 does it; `enable DEMO` works in both.
- A dialogue stands at an enabled skill, another window disables it or uninstalls; then "Disable automatic updates": the list comes again without a word. Both.
- A skill moved by hand from Claude Code to Cursor: until the next check `status` says "demo (Cursor): it is in no folder now". Both.
- A skill called "my skill" or "демо": the dialogue says "No skills were found", `enable "my skill"` that it is "neither the name of a skill nor an address"; only `enable --all` tells the reason. Both.
- Linux, `demo` enabled and a folder `DEMO` beside it: `enable --all` speaks of DEMO only.
- Quotes, `<…>` or blanks around an address: sh "there is no folder skills/demo>", ps1 takes double quotes and calls the rest no page of a host. Two addresses in one argument: sh enables the first. `%00` or `%0a` at the end: sh does as if they were not there, ps1 refuses.
- `.program/folders` with a line that is not whole: ps1 "Windows says: Index operation failed; the array index evaluated to null" from every command, and no skill is updated until the file is deleted by hand. sh goes on, with complaints of `grep` if it holds zeros. `days` or `seen` that is no number: raw texts of the shell or of Windows, both.
- Raw lines of the shell before our own sentence in sh: a name of 250 letters, no room, `TMPDIR` that is not there, `~/.skill-refresher` a file, a folder of timers that may not be written to (there `disable` says it is done while the timer's file stays).
- sh, a start killed before the first skill was enabled: its mark in `.program/fresh` stays, and so does the program, after later starts that enable nothing as well.
- sh, a skill's folder that may not be read: "it is in no folder now; after a month its updates are disabled by themselves".

**O-12** (an empty SKILL.md): see the private file, S-O1.

## Held

- Kills: `enable`, `install`, `run`, `disable`, `uninstall` and a change of days, killed at up to seven moments each (in sh `disable` and `uninstall` were over before the first): `status` afterwards is true, `enable` and `uninstall` finish everything, no copy was half old and half new.
- Two starts at once: all 42 ordered pairs of `run`, `enable` (by name, by address, with days), `install`, `disable`, `uninstall`, and 18 pairs of first starts: a state and a task are there both or neither, no leftovers, and the one that came too late says so.
- An open dialogue while the skill is enabled, updated, deleted, replaced by a file or by another skill, the repository vanishes, three days pass, or the program is uninstalled: what it says at the end is true (but for O-11).
- No room in `~/.skill-refresher`, in the folder of skills, or at the first start: nothing is half done, the reason is named, it goes on when there is room; `disable` works on a full disk.
- Codes 302 in a circle, 403, 407, 410, 451, silence; a file that comes at 4 bytes a second is waited for.
- Links: a skill that is a link to another skill, circles of links in and around a skill, two programs with one folder, the home folder behind a link, a variable with a slash at its end or written another way.
- The clock a year ahead, a year, a day, an hour back, at 1970: the wait is right each time, for the host's clock counts. Any date in `day` is overcome.
- SKILL.md empty, UTF-16, with a BOM, `\r\n`, zeros, cp1251, without a head, with another name, of 5 MB: enabled and updated byte for byte. 1500 files; 60 MB.
- Names `state`, `run`, `lock`, `a.b`, of 230 letters; `-rf`, `--all`, `.program` are refused.

## Meant, and still odd

- In the dialogue every run of digits is a number: `1-3` is 1 and 3, `-2` is 2, `1 -1` is 1, and `1.5` asks for 1 and 5. Documented and tested; whoever types a range gets less than they wanted, though the next screen names what was chosen.
- Who installs a skill on the day of its latest commit, and enables it with exactly that version, is told "A new version waits until …" for two days. A waiting version must not be downloaded to compare, but the host's list of hashes is at hand and would show that nothing is new.
- Two skills that share one folder by a link and then part: the last one updated wins, the other says that it is "another skill of this name or one changed by hand". True, and hard to understand.
- A dialogue in which another window has disabled the skill: "9 days" enables it again. It says so.
- `status` in sh takes about 0.12 s for each skill (60 skills: 8 s, in WSL), in ps1 about 0.05 s.

## Not looked at, and how it could be

- macOS: nothing was tried there; GitHub's machines could run the same trials.
- `subst`, UNC paths and mapped drives: they would have changed the session of whoever sits at the computer. A virtual machine.
- Windows with a full disk: a small virtual disk needs administrator's rights.
- The computer's clock on Windows, and a wrong clock with real certificates (a guess: "GitHub did not answer, or there is no network", which would mislead): a virtual machine.
- A real power cut, a real hotel network, two dialogues at once at the same question, files of hundreds of MB, GitLab and Codeberg with wrong answers: not tried.

## All that was tried

ok: as expected. Without a system named: both.

| Tried | Result |
|---|---|
| Capitals in commands, flags with `=`, unknown commands, too many names, empty name | O-5 |
| `--safe-days` without a number, `05`, `-1`, given twice; flags doubled; programs doubled, unknown, before the address | ok |
| Name in capitals: `enable` / `disable` | ok / O-11 |
| A path, `..`, `owner/repo`, `git@…`, an address without `https://` as a name | ok |
| Addresses: repository, collection, file, `?…`, `#…`, `.git`, `www.`, `http://`, `ssh://`, capitals, `%65` | ok |
| Addresses: issues, commits, raw, gist, skills.sh, other port, `..`, missing repository, with a password | ok, refused |
| Addresses in quotes or `<…>`, with blanks, comma, dot, `%00`, two in one | O-10, O-11 |
| Dialogue (sh): huge number, full-width digit, letters, `$(…)`, 3000 digits, several lines pasted | ok |
| Dialogue: `1-3`, `-2`, `1 -1`, `1.5` | meant |
| Dialogue left open, seven changes before the days are typed | ok |
| Dialogue left open at an enabled skill: updated, disabled, uninstalled | ok; O-11 |
| 42 pairs of commands at once, 18 of first starts | ok |
| Killed at each stage | ok; the mark in `fresh`: O-11 |
| `state` empty, zeros, later format, BOM, `\r\n` | O-1 |
| `state` cut in the middle, without its lists of files | O-6 |
| `state` cut at the folders, or without them; a key twice | ok |
| `days`, `seen` no number | O-11 |
| `lock` a file, a folder, read-only, leading nowhere | O-7; leading nowhere ok |
| `.program/state` empty, zeros, garbage | ok; numbers that are none: O-11 |
| `.program/folders` empty, unknown path / damaged | ok / ps1 O-11 |
| The kept SKILL.md deleted | ok |
| The program's script empty, zeros, gone / cut in half | ok / sh O-9 |
| `~/.skill-refresher` deleted, whole or in part | O-4 |
| Task deleted | ok: `status` says so, `enable` mends it |
| `~/.skill-refresher` or the skill's folder in it is a file | ok, refused; raw lines: O-11 |
| A page, `{}`, an error or an empty list with 200 | O-2 |
| 302 to a page / in a circle | sh O-2 / ok |
| 403, 407, 410, 451, 404 from a filter | ok; 404 is believed for a day |
| A wrong page in place of a file, or of the host's log | ok |
| A file at 4 bytes a second | ok |
| No room: our folder, folder of skills, first start (sh) | ok |
| No room: folder for temporary files (sh) | O-3 |
| No right to write: home folder, `~/.skill-refresher`, folder of skills, the skill (ps1 says why, sh gives itself the right) | ok |
| No right to write: our folder of the skill | O-7 |
| No right to read: SKILL.md / the skill's folder | ok / sh O-11 |
| No folder for temporary files, no home folder | ok; raw line: O-11 |
| Skill renamed, deleted, replaced by a file, SKILL.md a folder | ok |
| Skill moved to another program | ok from the next check; before: O-11 |
| Skill's folder in use by another program (Windows) | ok |
| Case of the skill's folder changed | ok |
| `demo` and `DEMO` side by side (Linux) | O-11 |
| Links: to another skill, in a circle, two programs on one folder, home behind a link, variables | ok |
| Clock ahead and back (sh); the day of the last check in the future, broken, missing | ok |
| SKILL.md in nine unusual forms | ok; empty and of unknown source: S-O1 |
| 1500 files, 60 MB, 2100 files | ok |
| 101 MB | O-8 |
| Names of 64, 200, 230, 250 letters; names of ours; with blanks, in Cyrillic | ok; 250 and the last two: O-11 |
| 20, 60, 300 skills | ok |
