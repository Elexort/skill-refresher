# Rework both scripts into the second version

## What and what for

`skilldir-refresh` keeps the skills of AI agents up to date in the folders of all harnesses, in the background. The
first version (`skilldir-refresh.sh`, `skilldir-refresh.ps1`) works, but is a copy for each skill with settings at the
top. The second one is a single program with commands and a dialogue. Its design is agreed with the user in full:
`work/second-version/design.md`. Your work is to make it real on Windows, macOS and Linux, tested and reviewed.
You are in charge of the whole piece; start agents of your own where that is cheaper, and report once.

Nobody uses the first version: nothing has to stay compatible with it.

## Where

- Make a worktree of your own beside the main checkout, which belongs to the lead: in
  `~/source/repos/skilldir-refresh` run `git worktree add ../skilldir-refresh-second-version -b second-version`.
  Work only there. Keep your `state.md` in this task's folder.
- Read first: `CLAUDE.md`, `ARCHITECTURE.md` (of the first version, its end says what goes away), the design,
  `docs/research.md` (exact requests to the hosts; look there before asking a host anything), `docs/testing.md`,
  `work/second-version/find.sh` (a trial of the search, works), `snippets.md` beside this file (code that has been tried in
  both shells), `work/second-version/readme-draft-ru.md` (what users are promised, in Russian), then the scripts and
  their tests.

## What to hand over

1. Both scripts by the design.
2. Tests for each system, and `.github/workflows/test.yml` with an older macOS as well (the oldest that GitHub still
   offers from 14 on).
3. `README.md` in English, made from the Russian draft: the same sections and the same tone. Check every command in it
   by running it as far as a private repository allows. The Windows command for agents is missing in the draft: add
   it to both. If the behaviour came out otherwise than the draft says, correct the draft.
4. `ARCHITECTURE.md` anew for the second version, `CHANGELOG.md`, `docs/testing.md`; correct `docs/research.md` where a
   fact turns out otherwise. `ROADMAP.md`, `STATE.md` and the design are the lead's: only propose lines.
5. Everything committed on the branch `second-version` and pushed: pushing this branch is allowed to you. No merge,
   no tag, nothing on `main`.

## Decided, open, ask first

- Decided: the design, word for word. `VERSION` starts with 2.
- Open, decide yourself: the inner structure, the format of the state (it begins with the number of the format),
  the texts of messages (English, plain, no jargon), how the tests stand in for the hosts.
- Ask first: a command or a flag that is not in the design; leaving out or changing anything a user would notice; a
  new requirement to the machine. A detail of the design that turns out impossible or silly inside: choose, go on, and
  name it in the report.

## What matters, in this order

1. No file of the user is lost: only what is in a version's own list of files is overwritten or deleted.
2. Nothing is installed that has not waited, except by `--safe-days 0` and `--force-install`; and it is not downloaded
   either while it waits.
3. A skill is never left half updated for good: whatever is cut short is finished at the next start.
4. Nobody is bothered: a background run shows no window and says nothing; one that has nothing to do costs next to
   nothing.
5. The two scripts do the same.
6. Small and readable. The first ones have some 530 lines each. Take over what works there: real paths, checkouts
   left alone, clones by git, the lock, the schedulers, the refusal before anything is installed, the escaping in
   the scheduler's files.

## Tricky places

- **`curl | sh` and `irm | iex`.** There is no file to copy into the shared folder: download it again. In `iex` the
  script runs inside the user's own session: no `exit`, no variables, functions or preferences left behind. Arguments
  there go through `& ([scriptblock]::Create((irm …))) add …`. The installed copy is started by Windows PowerShell
  5.1; the first command may come from PowerShell 7.
- **PATH on Windows.** Read the user's PATH from the registry without expanding it and write it back as an
  expandable string, or `%…%` in other entries are lost; tell running programs about the change; take out exactly our
  entry on `uninstall`. The `.cmd` starter must bear being deleted while it runs: one line, parsed whole.
- **The home folder** may hold spaces, `&`, `%`, an apostrophe and Cyrillic letters. The `.ps1` stays ASCII.
- **File names in a skill**: spaces, `#`, `%`, non-ASCII letters, quotes escaped in JSON. Encode them in addresses; refuse
  absolute paths, `..`, control characters, a backslash, and on Windows what it cannot have; two names that differ
  only in case on a system that does not tell them apart.
- **The run bit** comes with the mode in GitHub's list (`100755`); `120000` is a link, `160000` a submodule.
- **JSON in sh**: GitHub answers curl with one value on a line, other clients may get it in one piece; GitLab never
  does the former. Test with names that hold the characters `,` `{` `"`.
- **Redirects**: the API answers 301 for a renamed repository; git and raw requests do not. By number the API needs none.
- **A copy put by `gh skill`** has lines of its own in SKILL.md, so its hash is in nobody's history: the record in it is
  the proof.
- **The same SKILL.md in several commits**, while other files changed: when unsure whether a file is a leftover of the
  old version, leave it.
- **Several runs at once**: at login all tasks start together, one of them renews the program, a person may run `add`
  meanwhile. A lock for each skill and one for the program; a run does not break when its own file is replaced.
- **A person waits for `add`**: one attempt with a clear message, not three over eleven minutes.
- **`remove` during a run**: the run stops and writes nothing back.
- **The clock** of the machine may be wrong or be moved: it only decides when to ask, never whether a version has
  waited.
- **Our own renewal** cannot be tried for real while the repository is private (its number is 1513520631): test it
  against the stand-in, its wait included.

## The dialogue

The user has seen and corrected this sample (translate it):

```
Found skills:
  1) browser-use
  2) exa-search   exa-labs/agent-skills, GitHub
  3) unity-cli
Which one to keep up to date? > 1

Where is browser-use from?
  1) browser-use/browser-use   GitHub, 102 078 installs
  2) davidondrej/skills        GitHub, 43 installs
  or paste an address; ? if you are not sure
> 1

How many days to wait before a new version is installed? [3] >
Done.
```

Their wishes: every step explains in plain words what to do; an answer is taken as a number, as a name or as the whole line,
in any case; with many skills a part of the name is asked for and the five nearest are shown; only sources that are
proved are offered, others only as "similar" with a warning; whoever is not sure is told how to find the skill's page and
copy its address.

## On this machine

It is the user's working computer.

- Nothing of ours may stay on it: no tasks, no entry in PATH, no `~/.skilldir-refresh`, no skill named `test-skill`.
  Tests of the real scheduler go under the name `test-skill` and clean up after themselves; whatever touches the
  user's real PATH is tried only on GitHub's machines.
- Never touch the skills that are there; `~/.agents/skills/read-page` is somebody's working clone.
- Every `rm -rf` names its variable as `"${VAR:?}"`. Delete what a test made by its exact path.
- WSL: copy the files into Linux and start with `wsl -d Ubuntu --cd '~'`; `local/test-in-wsl.sh` in the main checkout
  (outside git) shows how. From a folder on a Windows drive WSL shows the user a pop-up.
- GitHub's 60 requests an hour are shared by everything on this internet address, skills.sh allows 30 searches a
  minute, Codeberg refuses quickly. So nearly all scenarios run against a stand-in for the hosts, a few against the
  real ones.
- Nothing about the user goes into a request; as User-Agent take curl's own or `skilldir-refresh`.

## Tests that must be there

A version is noted, waits by the host's clock and is installed; another one starts the wait anew; the first update comes
at once if the version has stood long enough, and on GitLab waits. The user's own files stay, leftovers of the old
version go, an edited leftover stays. A run killed in the middle is finished by the next one. A file in use on Windows.
Linked folders, a link into a checkout, a clone. A version without SKILL.md, with a link, with an LFS pointer, with a bad
name. The skill is gone from the repository. A foreign skill of the same name; the skill copied into a new harness; a
harness without it; a copy deleted by the user. `--force-install` from nothing, and with a foreign copy in one
harness. `add` twice, with other days, with another address, with a wrong one, of a skill that is not installed, of a
branch that is not the main one. `add` by name and `add-all`, with a recorded source and with a found one, and when
GitHub's requests have run out. The program brought inside a skill, older and newer than the shared one. Its renewal.
A renamed repository and one made anew under the old name. `remove`, `remove-all`, `uninstall` leave nothing. The dialogue from
beginning to end, with more than ten skills too. The scheduler's own start on the three systems.

## Checks and review

1. Locally: sh in WSL, PowerShell 5.1 on Windows, and the first command also from PowerShell 7.
2. Then on GitHub. A run costs about 40 of the 2,000 free minutes a month, because macOS counts tenfold: ten
   runs at most, each only after the local tests pass.
3. Then a review by a separate `general-purpose` agent on Opus, effort `high`: give it this brief, the design and the
   change, not your conclusions. Ask it above all where a user's file can be lost, where something can be installed
   without its wait or from a wrong place, what stays after `uninstall`, and where the two scripts differ. The fixes go to
   the same reviewer once more.

## Report

By the common rules, and also: the whole dialogue as it looks on the screen in four cases (a recorded source, several proved
ones, none proved, more than ten skills), so that the user can be shown it; the size of both scripts; the format of the
state; what is not verified.

## After the first acceptance, 28 December 2026

The lead has read the code and had README checked against it. What is still to be done, in both scripts, with tests:

1. **A command never asks; only the dialogue does.** `add <name>` and `add <address>` do in a terminal exactly what they do
   without one: the source chosen by the rule, else the list of the proved ones with a ready command for each and exit code 1;
   copies that are not from the source are left alone and named. Why: some agents run commands in a real terminal and would hang
   on a question, and the developer's own picture is that a command is carried out at once and the mode without a command asks.
   So the special case goes away. The answer of a command always names the source, with `--force-install` too ("Done. …" is for
   the dialogue).
2. **A skill moved to another folder of its repository goes on from there.** Today it counts as removed, and updating stops
   without a word; 36 of the 153 right folders of the study had moved at some time. When the repository is there but the folder is
   not: the same file as the last SKILL.md installed; else the one folder of the skill's name; else the one SKILL.md with its
   `name:` (as `locate` looks, never into what is younger than the wait). Never "the only SKILL.md there": it may be another
   skill. If several fit equally well, none is taken: `gone`, as now. The version is the hash of the list, so what has only been
   moved does not wait anew, and what has changed as well waits as always. At most one counted request more, and only when there is a new commit.
3. **`cmp`** is used in the sh script but not among the tools `able` looks for.
4. **A task switched off or missing in the scheduler**: `status` says so in place of what waits, because README sends people there
   to switch a skill off. If this takes more than some ten lines a script or makes `status` noticeably slower, leave it and say so.
5. The two small fixes made after the last review (a parent that has removed the skill; a young repository with too many files)
   have not been looked at: the reviewer looks at them together with these changes.

Perhaps one more, on the developer's word, not before: a repository that SKILL.md links to must have had the skill for 30 days too,
a younger one is only offered to a person.

The lead has changed on the branch: the wording of the questions (what Enter and y mean), `Write-Out` (letters outside the console's
code page), a hint in Git Bash which command Windows needs, `tests/demo.py` (the dialogue by hand), README and its Russian draft, the
program's own skill. These texts are written for the behaviour above and stay the lead's: say what in them does not agree with the
code, do not edit them.

Order: the changes, the tests on Windows and in WSL with the awks, the same reviewer, a short report. The run on GitHub comes last,
when the lead says that nothing more is to be added: a run costs some 150 of the month's 2,000 minutes.
