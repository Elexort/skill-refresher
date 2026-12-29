# The second version: design

Agreed with the developer on 2026-12-27. Facts and exact requests are in `docs/research.md`. Nobody uses the first version, so nothing has to stay
compatible with it.

## What it is

- One program in `~/.skill-refresher/`, called by name. Windows: `.bin` in it is in the user's PATH and holds a
  `.cmd` starter, and one without an extension for Git Bash. macOS and Linux: a link in `~/.local/bin`. Since the third round of
  0.6.0: where the terminal knows `~/.local/bin`, the starters or the link there make the name work at once; elsewhere a marked
  block in the shell's file (Windows: the user's PATH) makes it work in new windows. Where the name is not found, messages give the full path.
- It comes from the web, or inside a skill whose author wants it to renew itself: the skill's setup runs the file
  it brought with `add <address of the skill>`. Started from anywhere, the program puts itself into the shared
  folder if there is none there or an older one (by `VERSION`, a number at the top), and passes the command on
  to the copy there. It does not change the folder it came in and never deletes itself.
- It updates what is installed and adds nothing; the one exception is `--force-install`. Gone: `INSTALL_ALL`, the
  settings at the top. Not to be made: `--force`, `--all`, `--now`, following version tags.
- Which harness has which skill is the user's business. Where the skill is not, it is not put; where the user has
  copied it, it is kept up to date from the next daily run; where they have deleted it, it does not come back.
- Every folder has a copy of its own and none is the main one: each is compared with the repository's list of files,
  so what is damaged in one does not spread. No hard links between them: a file is replaced as a whole, and that
  breaks such a link; so do an agent's edit tool, `git checkout` and `sed -i`, and the folders drift apart unseen.
  Nor are links to folders made: some programs do not see a skill behind one. Those that are there are respected,
  the real folder is updated once.

## Commands

| Command | What it does |
|---|---|
| none | the dialogue |
| `add <address> [--safe-days N] [--force-install]` | turn on, or change the settings, and check at once; an argument without `://` is a name, and the source is found by the rule of `add-all` |
| `add-all [--safe-days N]` | the same for every skill found, without questions |
| `status` | what is updated, from where, which version waits and until when, the last error |
| `remove <skill>` | turn off and delete all that is kept about it; without a name an error with the list |
| `remove-all` | `remove` for each |
| `uninstall` | `remove-all`, then the program itself and its name in PATH |
| `run <skill>` | for the scheduler; silent |

Only the dialogue asks. A command never does, not in a terminal either: some agents run their commands in a real one and would
hang on a question. If something has to be chosen, `add` names what it has found, with a ready command for each. In `curl … | sh` the answers are read
from `/dev/tty`, and the whole script is one function called on the last line, so that half a download does
nothing.

`--force-install` is for a skill that brings the program along. The latest version is put at once, without the
wait, into the shared folder and into every harness on the machine that does not read it (the list `OWN`), also
when the skill is nowhere yet. A folder of the same name from another source is left alone. From the next version on
the wait applies. It goes with an address only, not with `add-all`, and README names it only to authors, so that an
agent does not reach for it when `add` refuses. It acts once: a harness installed later sees the shared folder, or
gets the skill when the command is repeated.

## Turning on

1. Find the copies of the skill in the known folders. None, and no `--force-install`: an error, "install it first".
2. The source: the address given; else what the installer wrote down, or the clone's remote; else the search.
3. The search. `find.sh` beside this file is a trial of it in plain sh: 5 to 7 seconds.
   - Candidates come from three places asked at once: skills.sh, a skill of exactly this name; GitHub's and
     GitLab's own search by the name of a repository, which need not be equal (`shorts` is in
     `claude-shorts`). If skills.sh or GitHub does not answer, nobody is chosen; GitLab's search is left out
     then, it refuses the address of a VPN for an hour. To these come the repositories that SKILL.md itself
     links to and those already read for other skills.
   - Asked are the first five of the catalogue by installs, the first five by stars and the first five by the
     repository's birthday, and the first five of each host's search; the others only if none of these is proved. By
     installs alone, five copies with bought installs would push the author out before any comparison.
   - The quick question about the very SKILL.md drops those that never had it.
   - In each, find the skill: the same file; a folder of its name; the same `name:` inside; the only SKILL.md. Then
     go through all versions of the file, the newest first, following the folder where it moved: a match makes the
     source proved.
   - A fork gives way to its parent, also to one that has removed the skill, and to nobody else. If by the
     dates of commits a fork had this version earlier than every proved source that is no fork, its parent is
     looked up and asked too: some authors are found only so.
   - **The choice** (the reasons, the numbers and how to ask the log: `mechanisms/choice.md`):
     1. the one that was the first to show this very version of SKILL.md, if its owner also has the oldest folder
        of the skill, both by the host's own log, and has had it for 30 days, and if SKILL.md does not link to
        somebody else who has published it as well;
     2. else nobody: a person chooses.
     Installs and stars play no part: they are bought. A host that gives no answer is no "no": then nobody is chosen.
   - `add-all` and `add <name>` take the chosen one; if there is none they leave the skill off,
     name the proved sources and print the command to complete. In the dialogue the question stays: the chosen one
     stands first, with the reason in plain words, the other proved ones after it with their owner and installs; if
     none is proved, those that passed the quick question are shown under the word "similar", with a warning. `?`
     explains how to find the address.
   - A version younger than the wait is not downloaded here either: its hash is in the list of files, and the walk
     starts from `HEAD@{N.days.ago}`.
   - GitHub's 60 requests an hour: ask for the list of a repository's files once for all its skills; take the
     history from the Atom feed, which is not counted, and from the API only beyond its 20 changes. When they run
     out, stop and say when to go on: `add-all` repeated takes up what is left.
4. A copy whose SKILL.md is not in the source's history is another skill of the same name or was changed by hand. If the source was
   given by its address, that copy gives way without a question, and the answer says what was there and how to take it back. If the
   program has found the source itself, the dialogue asks, and a command leaves the copy alone and says so. The state keeps the folders that were taken, and of those left
   alone the hash of SKILL.md, so as not to go through the history for them every day.
5. The first update. If by the host's own log the skill's files were the same N days ago, it comes at once,
   otherwise the wait starts. On GitLab the log is its list of pushes: the last one to the main branch before that
   day; if the list does not tell, it starts with the wait. The date in a commit is not used: its author writes it.

`add-all` prints each skill with its source, so that a wrong one can be removed, and those not found with the
command to complete. A repository that had the very file but has no such skill now is named so. For skills that are
on already it changes only the number of days, if one is given. It takes git clones too, for many skills are installed that way, and
leaves out only those that are nothing but a link into a checkout. `add <address>` puts a folder in the place of such a link; one to
a clone of the very repository stays.

Addresses to understand: the page of a folder or of its SKILL.md on the three hosts, a bare repository. Only the
main branch is followed.

## The daily run

1. Not today's turn by the state: exit. Look over the known folders: drop those that are gone, take a new one with
   the skill by the check of step 4 above. Ask for the latest commit; the same as last time and no new folder: done.
   Another one: on GitHub ask the feed of the skill's folder, which is not counted, for the last commit that touched it;
   the same as last time: done too.
   A new folder is brought to the version that is installed in the others.
2. Take the list of the skill's files with their hashes. The version is the hash of this list, so one request
   gives both the version and what to compare. GitHub and GitLab are asked by the repository's number, written down
   when the skill was turned on (`/repositories/{id}/git/trees/HEAD:{path}`): a renamed repository goes on, and one
   that a stranger has made anew under the old name gives nothing, because every file is checked against this list.
3. A new version: write down when we saw it first, by the host's clock. The wait is `--safe-days`, 0 to 30, 2 by
   default, so that it fits into a weekend, when authors rest (`docs/research.md`, "How long to wait"); three hours are
   taken off it, or with one check a day it would end a day late as often as not. Another version starts it anew. The host's log is not asked here: a repository that was deleted and
   made anew has no past, and its present version would pass for an old one.
4. Its time has come: refuse a version without SKILL.md, with links, with a Git LFS pointer in place of a file, or
   with a name that this system cannot have; compare with the files on disk; download the ones that differ into a
   temporary folder and check each by its hash.
5. In every folder first see that each file can be replaced, or touch nothing there today. Then put them in place
   one by one. Delete what was in the previous version's list, is not in the new one and has not been changed since.
   At the first update the previous version is the one that has most files in common with the folder, of those with its
   SKILL.md; a file that does not fit is looked up in its own history. Everything else is not ours and stays:
   settings, keys, data, `.venv`.
6. Write down the new version and its list last. Whatever was cut short is therefore finished at the next start.

A file of the skill that a person has edited, a shipped settings file too, stays until the author changes that file, then the
author's takes its place and no copy is kept: so updates never stop. Told by three checksums: what this folder had before, what lies
there, what the version has. A person's own file under a name that a later version brings stays for good. `install` with the
address brings all to the author's. Marks of outside auditors are not asked for. A clone goes by git: edited files stay, and it is refused where the version changes them too or where there are commits that the main branch of the source never had, for git refuses there
as well; that is asked anew at each update. An address lets it leave such commits if they are pushed somewhere. Attempts: three, after 1 and 10 minutes; a file that cannot be replaced is tried again the next day.

A skill whose folder is no longer there is looked for in the same repository: the same file, else the one folder of its name, else
the one SKILL.md with its name inside; authors move folders often (36 of 153). It goes on from the new place, and what has not changed
does not wait anew. Another skill of the same name that was already there while ours was still in its place is not taken for it. A skill that its author has removed from the repository is no error: the copies stay as they are, nothing is tried
again that day, `status` and the dialogue say so. This is common, one popular skill in six.

The program renews itself from its own repository by the same steps; the first run of the day does it.

A skill missing everywhere for a month: its updating turns itself off. This also covers a drive that is not
mounted, so the check for lost links goes away.

## Scheduler

A task for each skill, by the developer's decision: the user sees its name and can switch it off there. At login, at once,
and at 12:00.

- Windows: starts at login are spread by the trigger's delay, 20 seconds a skill.
- macOS: the first argument is a link `<skill>/<skill> updates` to the program, so that Settings show this name.
- The form of a task has a number; a newer program makes the tasks of an older form anew.

## The dialogue

- Up to ten skills: the whole list. More: type a part of the name, the five nearest are shown: first by whole
  words, then by beginnings and parts of words, then by shared pairs of neighbouring letters, which forgives
  typos. "exa" and "exa serach" both give `exa-search` first among 491 names. Some ten lines of awk, no library.
- There is one list. A line tells whether the skill is kept up to date; choosing one that is leads to its days and to
  turning it off.
- An answer is a number, a name, a whole line or "all", in any case.
- At the question of the source one may paste an address right away.
- At the end of the first set-up, when nothing had been turned on before it, one more question: shall your agents be
  able to turn updates on and off when you ask them; the default is no. On yes: the program's own skill, below. It is
  not asked again and the answer is not kept.
- Messages are in English, like README.

## The program as a skill

`skills/skill-refresher/SKILL.md` in the repository, one small file, tells an agent how to use the program: the commands,
the full path for a terminal that does not know the name yet, and how to get the program where it is missing. It is an
ordinary skill: `add https://github.com/Elexort/skill-refresher/tree/main/skills/skill-refresher --force-install` puts
it into every harness and keeps it up to date with the rest; `npx skills add` finds it too.

- It is never put silently: its description is read in every session of every harness.
- Its description fits requests about automatic updates of skills only, not about writing, editing or installing them.
- Its text: turn anything on or off only when the user asks for it; an address that is not known is asked for, not
  guessed; `add-all`, `remove-all` and `uninstall` only when the user has said all.

## README

`readme-draft-ru.md`: the text by the developer's edits, in Russian; the English one is made from it.
