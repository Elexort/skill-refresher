# Brief: every chain of events, tried

**What for.** A skill's folder under git, in which the person has edited a file that comes with the skill (a config, because the skill says so), is updated all the same: git brings the other files and leaves theirs. The developer agreed
and asked: «надо проверить что это не будет странным кейсом или проблемой: не остаются ли лишние файлы, нет ли странного или неожиданного поведения, для этого составить таблицу всех уникальных вариантов путей событий. Например
сначала установили, потом поменялся конфиг, уже был с измененным конфигом, итд, все варианты которые дают уникальную цепочку работы программы. Вообще так лучше проверять не только данный кейс а все кейсы, если есть время».
You have not written this program. Judge it as somebody who knows only what it promises.

## What comes out, in this folder

1. **`config.md`, first.** The table for the case above: every order of events in which a file that comes with the skill has been edited by the person, in a folder under git and in an ordinary one. When it is ready, stop and report; you go on with the rest when I write.
2. **`table.md`:** the same for everything else that can happen to a folder of a skill.
3. **`findings.md`:** what is odd, one entry each: the chain, what happens, what a person would expect and which promise or rule says so (or that none does), how bad it is, which twin. Not only faults: also what is right by the rules and would still surprise somebody.
4. **`tests/paths.py`:** what makes the chains, runs them and checks them. It stays in the repository, so that every later change can be tried on all chains; a line on it in `docs/testing.md`.

A row of a table: what happened, in order | what the program did | what is in the folder afterwards | what it said | as promised? In plain words, a chain in one line; the developer will read `config.md` in translation.

## What is right

README (the promises), parts 3 and 4 of `work/second-version/third-round/brief.md` (the newest decisions; where they differ from README, they hold), `ARCHITECTURE.md`. Not the code. Where they are silent, say so and judge what a person would expect.

## The chains

Start from these and add what is missing:

- **What lies there** (in one program's folder, in several, of different kinds): nothing; this skill, newest, older, with SKILL.md edited, with another shipped file edited or deleted, with files of the person's own, one of them named like a file that the next version adds;
  another skill of the name; a folder without SKILL.md (empty, with a file, with skills inside); a file in place of the folder; a link (to the shared folder, into a bigger checkout, to the root of a clone elsewhere, to an ordinary folder outside, to nothing).
- **Under git** (a clone of the source, of another repository, of a fork, one's own without an address): newest, behind, ahead (a version pulled by hand that has not waited), an edited file, a staged one, a new one, an ignored one, a commit on top,
  a commit on another branch, a stash, a detached HEAD, a tag, a shallow clone, in the middle of a merge or a rebase, with a lock left behind.
- **The program:** off; on; on with a version that waits; on from another source; broken off half way.
- **The author:** nothing; a version that does not touch the file in question, changes it, deletes it, renames it, adds one that the person has; two versions one after the other; a version taken back; the history rewritten; the skill moved, removed;
  the repository renamed, deleted, made anew.
- **The person:** edits, takes the edit back, commits, pushes, pulls by hand, deletes the folder, copies it into another program, puts another skill there.
- **Commands:** `add NAME`, `add ADDRESS` (the same source, another), `add-all`, `install ADDRESS` (the same source, another; one program, several, `--all`), `remove`, `remove-all`, `uninstall`, the daily run; twice in a row; the next day.
- **Failures:** no network, a kill between two steps, a folder that cannot be written, a file in use (Windows), no git.

For the case of `config.md` take all orders; for the rest all pairs across these lists and longer chains where one step prepares another.

**Unique** is a chain in which the program goes another way or ends with another result. Do not guess it, measure it: in WSL the sh script runs under bash too, and `set -x` with `PS4='+$LINENO '` shows the lines that a chain goes through. Chains with
the same lines and the same result are one row. The same measurement shows what the table lacks: for each part of the script that no chain reaches, either a chain is missing or say why it is out of scope.

**Out of scope,** they have scenarios of their own: the search for a source and the choice of the author, the screens of the dialogue, the name in the terminal, the scheduler itself.

## What is checked after every step

- Nothing that is only here gets lost, unless a promise says so.
- When it says that all is up to date, every folder kept holds exactly the version's files, byte for byte, and besides them only what the person has put there or edited: nothing left of an earlier version or of another skill.
- Nothing is left behind anywhere: temporary folders, renamed ones, locks, refs, empty folders; what the program has written down fits what lies there. Whatever is not concerned is untouched.
- What is said is true: the closing line, `status`, the exit code; every folder left alone is named, with the right reason.
- The same command once more, and the next day, change nothing and do not say anything else.
- Never back to an older version. A version that waits is neither installed nor downloaded (the stand-in for the hosts sees every request).
- When the obstacle is gone (taken back, pushed, deleted), the next day brings the version without a word from the person.
- Both twins do and say the same.

## How

- `docs/testing.md`, then `tests/test.py` (`Home`, `world.repo(...).push(...)`, `h.do`, `h.daily`, `h.state`) and `tests/hosts.py`. Import them, do not copy. Windows here, sh in WSL (`local/test-in-wsl.sh` shows how the checkout gets there).
- Another agent works on both scripts, `tests/test.py` and `tests/hosts.py` in this very checkout: do not touch these, and run on a copy of a commit (`git archive <commit> | tar -x -C <empty folder in %TEMP%>`), not on the working tree. If the stand-in lacks something, add it in
  `tests/paths.py`. Name the commit in every table.
- For `config.md` you need the commit that lets git try although something is not pushed; it is being built now and will be on `dialogue` soon (`git log`). Until then write the chains and the checks, and try them on 68ab297. `add ADDRESS` with another source is being changed too.
- At most 4 runs at once: the other agent uses this computer as well. A run of all chains should take no more than some ten minutes on each system; parts that can be started by name.
- No real hosts, no windows, nothing outside made-up home folders; PATH, `~/.local/bin` and the scheduler of this computer stay untouched.
- Commit your own files by name on `dialogue`, `[skip ci]` in the last line of the subject, and push.

What the findings mean for the program is decided by me; you repair nothing in the scripts.
