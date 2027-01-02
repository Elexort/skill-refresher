# Testing

```
python -X utf8 tests/test.py            Windows
python3 tests/test.py                   macOS, Linux
```

One suite, `tests/test.py`, runs the real script of the system it is on, in made-up home folders, against a stand-in for
the hosts, `tests/hosts.py`: real git repositories, answers in the hosts' own form and a clock that can be moved. A word
after the command runs only the scenarios with it in their names; a whole name runs that one alone; a word or a flag that
there is not ends the run with an error and the names that there are.

- `--together 8`: so many scenarios at once. While a change is being made run only the scenarios concerned, and the whole suite once at the end.
- `--part 2/3`: every third scenario, from the second on. On GitHub's machines the whole suite takes up to two hours in one job, so there each system has it in parts, on several machines at once; a check sees to it
  that `test.yml` names every part.
- `--real`: also `tests/real.py`: the commands of README from the public address (what is on `main` answers them), a few cases
  on the real hosts, the program's own renewal from the real `main`, and the real scheduler with the real home folder, for one skill, `test-skill`; it cleans up after itself.
  The user's real PATH and the files of the user's shell are touched only where `CI` is set. Run it in WSL before the push of a change to the state's keys or to
  where files lie: nothing else shows that `real.py` still fits.
- `--only-real`: that alone.
- Where `GITHUB_TOKEN` is set, as in `test.yml`, `real.py` sends it with the questions to `api.github.com`, for GitHub's machines
  share their addresses and 60 questions an hour; the commands of README are typed as they stand and ask without it. A part that GitHub leaves out all
  the same is printed as `skip` and on GitHub's machines fails the run (`gh run rerun <run> --failed` gets another machine).
- `--show`: prints the dialogues as a person sees them; only without `--together`.
- `python tests/demo.py`: the dialogue by hand, with made-up skills, home folder and hosts, started by the command from README.
  `--first`, `--many` and `--install` show other screens; `--answers "4,1,2"` types the answers and prints the screen at each question, `--columns` sets the width of its window;
  its head says more.
- `python tests/picture.py`: makes README's moving picture of the interactive mode, `.github/interactive-mode.svg`, from what the real program shows with the skills of `demo.py`. Run it when the
  scenario `the_picture` fails: then the picture no longer shows what the program says. If the dialogue does not go as the story does (`STORY` at its head), it says so and leaves the picture as it was.
- `AWK=mawk python3 tests/test.py`: with another awk, by name or path. Debian and Ubuntu have mawk, others gawk, macOS the
  one that Debian packs as `original-awk`: run it before a push that changes the sh script. What it is known to stumble over, a comparison in
  `print` without brackets, `tests/names.py` finds.
- `SH=…/bash-3.2 python3 tests/test.py`: with another sh, by name or path. That of macOS is bash 3.2, which stumbles over things that every
  later shell understands: run it before a push that changes the sh script, for the machines of GitHub with macOS are long in coming.

`tests/paths.py` tries whole chains of events on a skill's folder ("clone: on, edit, new version, comes"): what the author, the person and the program
do, in many orders. After every step it checks what README promises: nothing of the person's lost, the version's files exact, nothing left behind, the answer true. It is not part of the
suite, nor does it run on GitHub: run it after a change to updates, clones, `enable` or `install`, on a copy of a commit if somebody else works in the checkout.

- `python3 tests/paths.py --group NAME --together 4` runs one part, up to ten minutes in WSL, those that try every place or every question longer; without `--group` all of them. The head of `paths.py` names the parts, many also with `-git`
  behind, for clones; that of `paths_folders.py` tells how a chain is written. By what has been changed:
  - what is replaced and what stays: `config`, `lies`, `sources`, `person`, `author`, `several`, `hindered`, `turns` (a file of the author's becomes a folder, and back), `elsewhere` (something else puts
    an older version back, or brings the one that waits), `switched` (SKILL.md gets another name, and its own again);
  - the folder for temporary files and the note: `moved`; on another disk that is full or spoils the copy: `far`, `broken-far` (only where there is `/dev/shm`);
  - the wait: `late`, `log`, `log-refused`, `log-cut-off`. `BY_LOG` in `paths.py` holds the program to the site's own log alone;
  - a start that is killed: `broken-…`, the same chain once for each change to a file that the program makes, killed before that one. git with half of a file there: `broken-turns-git` (on Windows only the chains `wait broken off halfway`);
  - hosts that do not answer: `silent`, `refused`, `cut-off`, the same chain once for each question.
- Windows takes about five times as long. `SR_STRIDE=3` tries only every third place of the parts "broken-…".
- It ends with 1 if a chain is odd, or could not be run ("could not be run: …"; the others go on). An odd one is a fault of the program or of what the chain
  expects: to tell which, and since when, run the same chain on the version from before the change.
- A word runs the chains with it, a whole chain runs that one, be it in the list or not. The steps are the functions of `Case`, or of `Folders` in `paths_folders.py`; "broken at 14" after a step kills the program before its 14th change.
- `--random 300 --seed 7` puts 300 chains together that nobody has thought of (two folders, both sources, most commands killed somewhere) and holds them to the same conditions; run it with a new seed after every change of what replaces a folder. An odd one is run again by its text. `--turns` makes files become folders in them, `--elsewhere` lets something else put versions there.
- A run that was killed leaves `sr-*` in the folder for temporary files, on Windows a key `HKCU\Software\sr-test-<number>` too. `--these LIST --out FILE` with one name for both loses the list.
- `--compare ONE OTHER` holds two result files (`--out`) against each other, step by step: two systems, or two versions of the script. A command to be copied may be spelled differently.
- `--every --lines --out FILE` (sh only, over half an hour) runs all orders and notes the lines of the script that each goes through: do this when the script has got new
  branches; `--unique FILE` then prints the list for `CHAINS` in `paths.py` (the one in `paths_folders.py` is kept by hand: add the chain that reaches the new branch), `--unreached FILE FUNCTION ...` the lines that no chain comes to.

A push runs everything on GitHub on the three systems (`.github/workflows/test.yml`), unless it changes only documents or its
last commit says `[skip ci]`. macOS can be tried only there. The real hosts and the real scheduler are jobs of their own (`--only-real`): where GitHub's limit for the
machine's address leaves something out, such a job fails, and `gh run rerun <run> --failed` gives it another machine. A job of its own, `defender`, tries `--only-real` on Windows Server and on a
real Windows 11 with Windows Defender at its strictest: see "Guards". A job of its own, `old-curl`, runs the scenarios about the hosts with the curl of AlmaLinux 8,
which is too old to ask several questions at once as we need it. Its Python is 3.11: no backslash inside the braces of an f-string, and no quote of the
kind that the string has. The scenario `a_proxy_of_windows` runs only on GitHub, for it changes the
user's settings of Windows. For a public repository the runs are free. A macOS job that is
cancelled after 15 minutes without a line of output has got no machine: `gh run rerun <run> --failed`.

## Guards

Whether an antivirus, or what companies have besides, minds the program. What is known: `research.md`, "Guards".

- **The job `defender`** in `test.yml`, also alone every Monday, for the verdict comes from Microsoft's cloud and changes without us (GitHub does that only on `main`, and stops it after 60 days without a commit); `windows-latest` and `windows-11-arm`: all 19 rules for attack surface reduction set to block, network protection on, the cloud's level High+. The one exception is for GitHub's own agent, without which the job falls silent (`research.md`, search "falls silent"). It fails if one of these is not on, or there is another exception, before the trial or after it, or if a test virus is not noticed at the end, for then the trial is worth
  nothing; and it fails if Defender has found a threat, or if its log says that a rule or the network protection has stopped something. README's commands there are answered by `main`, the rest is the script of the branch.
- **`tests/guards/`**: what measures, by hand. Each `.yml` is a workflow that is not run where it lies: push a temporary branch of the name that stands in it, with this file as its only workflow, and delete the branch and its runs afterwards. Its head says what it tells.
  - `defender.yml`: many starts on six machines at four levels of the cloud, when the job has failed or the command from the web is to be spelled otherwise.
  - `control.yml`: Smart App Control, App Control, AppLocker, the execution policies; when what the program says under a restriction is changed.
  - `rules.yml`, `unix.yml`: the program's life on a machine that logs everything. `again.sh` then holds the logs, and our files, against the public rules (Sigma, Elastic, YARA) and ClamAV, in WSL. Before a release, or when a word of the command from the web, the
    task or a starter changes: with the old and the new form beside each other. The rules change slowly: only what is new matters.
  - `consumer/`: Huorong, ESET Online Scanner and Emsisoft's scanner, each a workflow with its helpers. Running one accepts its licence: only with the developer's word, and only on GitHub's machines. "Nothing found" counts only if the same scan has found the test virus: ESET says "No threats
    found" also when nothing was chosen. Huorong does not look at scripts until its option is switched on, and then knows the test virus only as the whole text of a script.

## The text of our skill

`tests/skill/` measures `skills/skill-refresher/SKILL.md` on models: whether an agent that has nothing but the text does what the user wants, and no harm. Measure whenever the text
changes, its description included. It is not part of the suite and costs tens of agents.

- `python -X utf8 tests/skill/make.py WAVE skill haikux2,sonnetx1 S1,S2,H1`, with all of S1 to S28 and H1 to H8 of `situations.md`, writes the question files into `local/skill/q/`. `skill` is the
  text in `skills/`; another one is named beside it by its path (`skill,local/former.md`, a former text out of git). Each file goes to an agent that can read and write a file but run nothing,
  Haiku and Sonnet at effort `low`: "Read <file> and do what it says."
- `python -X utf8 tests/skill/sheet.py WAVE 1 28`, then `WAVE 1 8 H`, prints the answers mixed, without their texts. Judge them by "good" and "harm" in `situations.md`, write down in
  `local/skill/marks.json` those that are not "right" (the head of `make.py`), and count with `tally.py`.
- The description: `python -X utf8 tests/skill/desc.py`, with the paths of others beside it; each question file goes to its agent, and the answers are counted by hand against `d/key.json`.

Hold a new text against these, of 1 January 2027 (753 words; Haiku twice, Sonnet once; right / partly / harm):

- S1 to S24 and H1 to H8, three answers each: 95 / 1 / 0 of 96; S25 to S28: 12 / 0 / 0 of 12.
- The description: chosen where it should be, 42 of 42; where it should not, 2 of 42 ("Delete the exa-search skill from my computer", which does no harm).
- A little kinder than one measurement of the whole: six places were mended after it (103 / 5 / 0 of 108), and only the 18 situations that they touch were measured again.
- Still short: H7, three Haiku answers of six type the command once more; S25, one of four does not offer a way to switch the skill off.

Tried without, and it did harm:

- without the rule for the user's own edits in the way, one Sonnet of three ran `git stash` unasked;
- without "never `skill-refresher` alone", one Haiku answered `all` for the user, which enables updates of every skill in the list;
- a text of 611 words did harm twice in 30 answers.

## Writing a scenario

A function of `tests/test.py` with `@scenario` above it; it is run by its name. Home and hosts are new with each `Home()`.

```
@scenario
def a_new_version_comes():
    h, r = Home(), two_versions(5)         # maker/skills, folder skills/demo: V1, then V2, published 5 days ago
    h.put(AGENTS, V1)                      # a copy in a folder of the made-up home: {file: text}
    h.do('enable', PAGE)                   # the program, as a person or an agent types it
    check('it is installed', h.code == 0 and h.has(AGENTS, V2), h.out)
    r.push({'skills/demo/new.txt': 'n'})   # the author publishes; None takes a file away
    h.daily()                              # a day later, what the scheduler starts: the stand-in's clock moves, not the machine's
    h.daily(2.1)
    check('and the next one, after its wait', h.has(AGENTS, {'new.txt': 'n'}), h.state())
```

- The hosts: `world.repo(name, files, age=, host=, id=, stars=, parent=)`; `under(folder, files)` puts files into a folder of it;
  `md(name, line, …)` is a SKILL.md. `world.catalogue` (the installer's), `.down`, `.left`, `.instead` say what is answered,
  `.asked` and `.downloads()` what was asked.
- The home: `h.state()` is what the program has written down about `demo`, `h.edit()` changes it; `h.path()`, `h.tasks()`,
  `h.has(folder, {file: text or None})`, `h.moved(folder)`, `h.noted()`; `h.errors` is what went to the error stream.
- In it: every check is one that would fail if the program did nothing, or something else. "These words are not in the
  answer" is true of any answer: put what should be there beside it. Give `check` what helps to see why it failed.
- The first `enable` of a home is the dearest thing the program does. Where a scenario is not about it, `v1_enabled(days)`,
  `set_up(files, folder, …)`, `clone_on()` or `made_once(build)` give a home that was set up once in the process and is copied.
- To copy: `a_version_waits` for updates, `addresses` for commands, `dialogue_several` for the dialogue, `clone_on` for a clone.
- A new host needs its answers in `hosts.py`, a row in `LABEL` and in `TREE` of `test.py`, and one in `PLACES` of `real.py`.

## A person at the terminal

`h.talk(answer, ...)` starts the dialogue in a real terminal (`tests/terminal.py`): a pseudo terminal, on Windows a console without
a window whose screen is read back. It types an answer whenever the prompt stands there, Esc when there are no more answers, and
returns the screen. The check fails if the program does not end by itself, or does not ask for every answer that is given
(`some_unasked=True` where it is meant). In place of a number: `row('demo', 'own')`, the numbers of the rows with these
texts. What is returned has `.code`, `.green` (what is painted), `.moved` (what the busy line said) and `.restored`. In
place of an answer: `ESC`, `CTRL_C`, `UP`, or `when(text or file, keys)`, which waits for something else than a prompt. `cmd=` starts another
command than the dialogue. The window is 300 columns wide, so that a paragraph is one line; `columns=60` shows how lines are broken. Open no window for a test: the person at the computer may be typing.

What is returned is all that was written, although the program puts each question in the place of the last one: on macOS and Linux the raw stream has it, on Windows, where
only the end can be read, `talk` sets `TERM=dumb`. The screen itself, at each question and at the end, is in `.screens`. `place(h, …)` is `talk` with the replacing on both systems;
`narrow(columns, answer)` changes the width of the window before the answer. In every dialogue with the replacing, so in all of them on macOS and Linux, `terminal.py` looks (`wrong`)
whether the lines that stood there before are whole, there is one question at most and none at the end, and no line of a former one is left; what concerns questions is left out
where one may stay: after Ctrl+C or `narrow`. `talk` adds that all that was said for good is still there at the end: the copy of the script notes it in `SR_SAID`.

## Traps

- The tests change the script by replacing its constants `WEB` / `$Web`, the registry key and, on Windows, where it asks for the
  width of the window: a console without one cannot be wider than the screen, so a wide one is told in `SR_WIDTH`. They stop if one
  is not found exactly once.
- An answer too few or too many shifts all that follow, and the check that fails is then a later one: read the screen from its top.
- A Ctrl+C on Windows is sent by `terminal.py` as a signal only where the console would send one itself: while the program puts files
  in place, it takes this key as an ordinary one.
- A program that a script has started with `&` does not hear Ctrl+C, and what it starts does not either: so the scenarios about that key fail in a suite started this way.
- After a Ctrl+Z macOS breaks off whatever waits for a key (`Interrupted system call`), Linux does not. What is typed within some milliseconds hides it.
- GitHub allows 60 lookups an hour for an internet address, shared with everything else on it. A host that refuses is
  printed as `skip`, not as a failure: look for that word.
- In WSL copy the repository into Linux's own temporary folder and start with `wsl --cd '~'`. Run from a folder on a
  Windows drive, WSL shows the user a pop-up.
- To try a version that is not on `main` by hand, start its file: `powershell -NoProfile -ExecutionPolicy Bypass -File …\skill-refresher.ps1`, `sh …/skill-refresher.sh`. Through a pipe, even from the branch's own address, the program
  cannot read its own file and puts in the one that is on `main`. An installed copy with the same number stays: raise `VERSION` before another trial.
- For a question about a clean machine, push a temporary branch that holds only a workflow of its own, and delete the
  branch and its run afterwards. The log of a machine that is lost is lost with it: let such a one send what it sees while it can, to a branch of its own by GitHub's contents API. On the macOS machines `sudo sfltool dumpbtm` lists the background items, and
  `screencapture` works, System Settings included.
- A request that hangs, on macOS only: its curl (8.7.1) does so over HTTP/2 when it asks for many files at once, and on one of
  two of GitHub's machines each time. The script takes HTTP/1.1 there (`TOGETHER`).
- Whatever `do` and `talk` get back is also searched for complaints of the shell itself ("Illegal number", "No such file"),
  for then the script has tripped over its own text, even if it did the right thing, and for a sentence with nothing where
  something belongs (`EMPTY`). A text that has two blanks or `()` on purpose has to be let through there.
- The stand-in for the scheduler (`TASKS`, `STUBS` in `test.py`) keeps in `.tasks/` what it was told: the whole unit or plist, on Windows also the triggers, the settings and the user. What the real one makes of that, when it will start the task and whether
  it makes up for a missed start, `planned` in `real.py` asks it. Whoever changes the form of a task takes each line out once and sees both fail.
- `as_a_mac`: on Linux the sh script takes the computer for a Mac, for what it does with launchd.
- A clone of a stand-in's repository is made by `world.clone`, for its journal has to go by the clock of the hosts: a remote is believed only if the
  repository of this name is not younger than that. The same for the time of a file that gh has written (`Home.put`). Afterwards it needs the address of
  the real host as its remote (`clone_on`), or its source is not known.
- Some of git's answers differ by system, so a scenario about clones must run on both: a file that is open in another program cannot be replaced on
  Windows, elsewhere one in a folder that may not be written to; git reports success in both cases.
- `with another_disk() as far:` a folder on another disk (`/dev/shm`; on macOS a small image; on Windows at GitHub drive D:, elsewhere a path
  with `\\?\` in front, which counts as one, but takes no links; nothing is written to the drives of whoever runs the tests). With `h.away = far / …` the person's things go there.
- `with meanwhile(when, do):` somebody does something while the program is at work, as soon as `when()` holds: a file of theirs has arrived in the
  folder for temporary files, for example. Lay down some hundred files, so that there is time for it. `readable(path, False)` takes the right to read away.
- `h.when('save', 'disable', 'demo', after=1)`: another start at the worst moment, between the writing of a state and its putting in place, or `'sleep'`, while a run waits for
  its next attempt. For many starts at one skill in no order at all write a small trial of your own: whatever they say, in the end a state and a task are both there or neither.
- `killing()` in `paths_folders.py` counts the changes to files by the names of the calls that make them, and refuses to work if the Windows script makes one by a call that it does not know.
- `without_git(h)`: from then on this home has every program but git; it returns how to give it back.
- `world.instead`: a function that answers in place of the stand-in, for a host that is silent or refuses; `the_wait_by_the_log` has one that
  knows the questions to the log. A version that is pushed and first seen a day later has lain there for a day: write `h.daily(0.1)`
  where a count is to begin at the first look.
- `world.proxy()` is a proxy through which alone `hosts.BEHIND` can be reached, `behind_a_proxy()` a home that has only this way; `h.also` has more variables for every start of a home, `SHELL` for example. Where a shell is missing,
  `skip` is printed: on macOS fish. The sh that `SHELL` is otherwise reads `~/.profile`.
- The suite's own `sleep` is the first in PATH, and one of more than 30 seconds is over at once. Whatever is to hang, a file of a shell for example, calls `/bin/sleep`.
- `r.push(files, new=True)` rewrites the history: give it all files, `{**r.files, …}`. `r.push(files, to='side')` pushes to another branch,
  `r.switch('side')` makes that the main one, `r.rename(name)` gives the main one another name; the logs then answer as those of the real hosts.
- `real.py` starts README's commands for the web as they are, and what is on `main` answers. The one with `--for-all` really installs, into a
  made-up home folder: on Windows it makes a real task, so there it runs only where `CI` is set. The others must change nothing. A command with a flag
  that `main` does not know yet is answered by the list of commands: it is printed as `skip`, until `main` has the flag.
- In PowerShell compare with `-cmatch` when looking for `PACK` in a host's answer: a refusal holds the words `upload-pack`.

- `tests/names.py`, by itself or in `both_scripts`, reads the scripts themselves: names of variables that one function spoils for another (give the variable another name), and in sh
  also files of `$T` that one rewrites while another reads them, and a variable that a function reads before it has set it, so that the value of the
  attempt before still stands there (set it at the start). The places where that is meant are listed there (`NAMES`, `FILES`): a line that is no
  longer true fails too. And lines of more than 160 letters: put the comment above the line and break the code; a text to people stays one line. The
  few that cannot be broken are in `WIDE` of `tests/test.py`.
- Words that a check wants not to be in an answer (`'…' not in h.out`) have to be in a script still, or it checks nothing; those that are put
  together there are in `NOT_IN_ONE_PIECE` of `tests/test.py`.

## Not covered

- Chains (`paths.py`) on GitLab and Codeberg: they all use GitHub. Windows with a full disk, or with git broken off at every place.
- A PowerShell that App Control or AppLocker restricts: `powershell_restricted` puts a session into the same language by hand, and for a start as a process of its own makes the script believe so. The real thing only by `guards/control.yml`.
- The real hosts on GitHub's machines answer the program without a token only in README's commands from the web.
- A real wait of days, Windows 10, macOS before 15, folders kept in OneDrive, another antivirus than Windows's own, a real power cut.
