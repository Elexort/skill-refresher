# skill-refresher

*Not released yet: it is being tried out, and things may still change.*

Skills for AI agents that update themselves. Turn it on once, and Claude Code, Codex, Cursor and other programs work
with the latest version.

- **Everywhere at once.** Finds the skill in the folders of practically every AI agent there is, about a hundred of them,
  and updates it in each.
- **Does not go out of date itself.** It updates itself too, and with it the list of known agents.
- **With protection.** It is very rare, but other people's skills do get hacked. A new version is installed after 2 days:
  by then a forgery has usually been noticed and fixed. You can change the number of days. The program waits as long
  before it updates itself.
- **Tells the author from the copies.** Finds whoever published the skill first, not whoever has the most stars: stars and
  installs are bought.
- **Your data stays.** Settings, keys and files that you or the skill have saved in its folder are kept. An update brings
  the skill's own files to the new version. One that you have edited stays until its author changes that very file; then yours
  is moved to the folder for temporary files, and a note says where to.
- **Nothing breaks.** A skill is never left half updated, even if the computer is switched off in the middle.
- **Stays out of your way.** Checks for updates once a day, in the background: no windows, no notifications, no
  administrator rights. If there is no network, it tries later.
- **One tiny file.** There is nothing else to install.

## Installation

macOS 13 and newer, Linux with systemd and curl. Open a terminal and paste:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh
```

Windows 10 version 1809 and newer. Open PowerShell or the command prompt and paste:

```
powershell -NoProfile -Command "irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1 | iex"
```

The program finds your skills and explains at every step what to do. Until you turn something on, nothing on the computer
changes. From then on you can call it by its name, `skill-refresher`; if that works only in a new terminal window, the program
says so. The full path always works: `~/.local/bin/skill-refresher`, on Windows
`& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd"`.

## Commands

- `skill-refresher`: the easy way, for people. Shows your skills and turns updates on and off, changes the wait. You choose by
  numbers, `?` explains every question, Esc or -1 leads back.
- `skill-refresher install <address of the skill's page>`: install a new skill and keep it up to date. It asks into which programs.
  To do without the question, name them in the command, as they stand in the list and without quotes, for example
  `Universal Antigravity LM Studio`, or write `--all`: every program found. What the programs you choose have under the skill's
  name is replaced without a question; nothing of it is deleted, it is moved away.
- `skill-refresher add <skill>`: turn on updates of a skill that you have already. Instead of its name you can give the
  address of its page: what you have under the skill's name is then replaced by the skill from there, unless it is from there
  already. The program says what was there before and where it has been moved.
- `skill-refresher add-all`: turn on updates of all skills found. If one cannot be turned on, it says why. One that is
  only a link to a folder where somebody develops it, it leaves out.
- `skill-refresher status`: what is updated and from where, whether a new version is waiting and until what day, whether all
  is well: it notices, for example, that updates were switched off in the system's scheduler. For GitHub also a link to
  what the last update changed.
- `skill-refresher remove <skill>`: turn off updates of a skill.
- `skill-refresher remove-all`: turn off updates of all skills.
- `skill-refresher --version`: which version of the program you have. `--help` lists the commands.
- `skill-refresher uninstall`: delete the program itself.

`--safe-days 5` goes with `install`, `add` and `add-all`: how many days to hold a new version before installing it, from 0 to 30.
Without it, 2.

`Universal` is the folder of skills that programs share, `~/.agents/skills`: Codex, Cline and dozens of others read it. Claude
Code and some others do not, and need the skill in a folder of their own.

Turning updates off and deleting the program leave the skills themselves alone.

## For an agent

The full command that asks no questions. macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- add exa-search --safe-days 2
```

Windows, from any terminal:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) add exa-search --safe-days 2"
```

`exa-search` stands for the name of an installed skill. The program finds out by itself where it is from and turns its updates
on. If the author is not certain, it turns nothing on and shows a ready command for each one it has found: let the user
choose. If the address of the skill's page is known for certain, it can be given instead of the name: the address counts, and
a copy from elsewhere is replaced without a question. The answer says what was there before and where it has been moved. It is
safe to repeat the command.

A new skill is installed by the same command with `install` in place of `add`:

```
install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search Universal Antigravity LM Studio
```

It never asks when the programs are named. A copy of the skill that is there already is brought to the latest version, and
another skill of the same name is moved away as a whole; the answer says where to. Without them, if there is no terminal, it
changes nothing and answers with the programs found on this computer, by the names that the command takes, and with a command
ready to be copied: let the user choose. `--all` means all of them.

To let your agents turn updates on and off themselves when you ask them to, give them the program's own small skill. The
program offers it in the first set-up with questions; later this command puts it into all programs at once:

```
skill-refresher install https://github.com/Elexort/skill-refresher/tree/main/skills/skill-refresher --all
```

## For authors of skills

You need no installer of your own. Give people this command with the address of your skill: it asks into which of their programs
to put it, puts it there and keeps it up to date from then on. macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search
```

Windows:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search"
```

The latest version is installed at once, only the later ones wait. If a program can already read the universal folder, no
needless copy is made in its own. A copy that people have already, from elsewhere too, gives way to yours. Agents get on with
the same command: see "For an agent".

If people get your skill in another way, it can still keep itself up to date. Put the program's file into it and offer the
user to turn updates on:

```
sh skill-refresher.sh add <address of your skill>
powershell -ExecutionPolicy Bypass -File skill-refresher.ps1 add <address of your skill>
```

The program settles in its own folder, `~/.skill-refresher`, by itself and schedules the updates; in a skill's folder it leaves
nothing of its own but a note, if something of yours had to be moved out of there.

## Technical details

**When it updates**

- Checks once a day: at 12:00 or after login. Days that were missed are made up by one start.
- When you turn a skill on, it is updated at once if its latest version is older than the wait. Otherwise that version waits
  the days that are left. What `install` brings, and what comes by an address in the place of another skill or of a copy whose
  `SKILL.md` has been edited, is the latest version, at once; only those after it wait.
- The days are counted by the site's own log, which an author cannot forge: a version that has been there unchanged for so
  long is put in at the first check, also after the computer has been off for a while. If the site has no such log or does not
  answer, or if another branch has become the main one since the last check, they are counted from the check that first saw
  the version, by the clock of the site: this is more common on GitLab and Codeberg. If another version comes out meanwhile,
  the count starts anew.

**What it updates**

- **Nothing of yours is deleted.** In a skill's folder the program deletes or overwrites only files that are exactly as the
  author once had them, and empty or damaged ones. Whatever else is in the way is moved to the computer's folder for temporary
  files, and a note in the skill's folder, `WHERE_ARE_MY_OLD_FILES.txt`, says where to. The system may clear that folder, on
  Linux usually after 30 days, so take back in time what you need. If something cannot be moved, nothing is replaced in that
  folder, and you are told.
- A version is what is in the skill's folder. Changes in the rest of the repository do not count.
- Updates skills, not the programs that they teach to use. If a new version speaks of commands that such a program on your
  computer does not have, update that program too.
- Compares files by their checksums and downloads only those that have changed.
- Before installing checks that the skill is whole and does not pass off links to other people's files as its own.
- A file of the skill that you have edited stays as long as the author does not change it. When they do, theirs takes its
  place, so updates never stop, and yours is moved away. A file that is missing or empty is brought again at the next check,
  one full of zeros, as a sudden power-off leaves it, with the next version; both at once if you repeat `add`.
- Files that the skill does not have stay. If a later version brings a file under a name that yours has already, yours stays
  too, and from then on counts as one that you have edited. Only a folder in the place of a file, or a file in that of a
  folder, is moved away at once.
- When you turn on a skill that something else has installed, the program finds out which version it is and what you have
  edited in it, by the history of each file that does not fit. If the site does not answer, nothing is replaced that day. If
  it cannot be found which version it is, because `SKILL.md` has been edited or is damaged, the author's files are put in, and
  those of yours that have the same names are moved away.
- A file that the author keeps by Git LFS cannot be downloaded: yours stays while the author does not change it. A version
  that changes it is not installed, and `status` says so.
- `status` names the files that are not as the author has them, whether edited, damaged or missing. `install` with the address
  of the skill's page brings the author's in the programs that you name, and says which of yours it has moved away. Files that
  the skill does not have stay then as well.
- Updates only copies from the source given. Another skill of the same name is not touched, unless you put this one in its
  place yourself: with the address of its page, in a command or pasted, or by a yes to the question. If that is broken off and
  you put another skill there meanwhile, that one is not touched either.
- Except by `install`, does not add a skill where it is not. If you copy it into the folder of a new program, it is updated
  there too.
- Updates skills in the home folder, not inside separate projects or plugins.
- If a variable such as `CLAUDE_CONFIG_DIR` or `CODEX_HOME` puts a program's folder elsewhere, the new place is noted when
  you turn a skill on. If you set the variable later, repeat `add`.
- A skill installed by `git clone` is updated by git. A file that you have edited, a settings file for example, stays as it
  is, and the others are updated, also if the author has rewritten the history. If the new version changes the very same file,
  if you have not finished a merge, or if there are commits that the main branch of the skill's repository never had, yours or
  of another branch, the folder is left as it is, and `status` says so and what helps. New files of yours stay. With the
  address of the skill's page a folder with such commits is moved away as a whole, if they are pushed somewhere, to a fork for
  example, and an ordinary one comes in its place.
- A skill behind a link that lies inside another repository is not updated: somebody probably develops it there. If you give the
  address of the skill's page, the link is replaced by a folder that can be updated; what it leads to is not touched.

**Where it takes updates from**

- Works with public repositories on GitHub, GitLab and Codeberg. Skills installed from ordinary websites are not updated,
  and it says so.
- Where a skill is from has often been written down when it was installed. If not, the program looks for its name in the
  open catalogue skills.sh, on GitHub and on GitLab. Only a repository that has your very copy in its history will do.
- Of these it takes the one that was the first to publish this very version and has had the skill the longest, for at least 30
  days. This is read in the site's own log, not in the dates of the commits, which anyone can forge.
- If one of those that have the skill does not answer, somebody is still chosen only if that one cannot be the author: its
  repository was made after this version had been published elsewhere.
- If the author is not certain, or the skill itself links to somebody else, nothing is chosen for you: it shows whom it has
  found.
- The skills themselves are not sent anywhere: the search needs only their names and checksums.
- GitHub answers a limited number of questions an hour, enough to find the sources of some 13 skills. If you have more, the
  program says when to come again, and goes on from there.
- If the author has moved the skill to another folder of the repository, it is usually found there, also by the address of its
  old folder. If it is not certain where it is now, or the author has removed it, your copy stays, and `status` tells you.

**Where it installs a new skill, and what an address replaces**

`install` puts the skill into the programs that you choose. `add` with an address goes by the same rules, but only where
something of the skill's name lies already.

- A program counts as found if its folder has anything besides skills in it. You may name one that was not found: the skill is
  put into its folder all the same, and you are told.
- The latest version is put into the programs that you choose. A copy of this very skill, older or changed by hand, is
  updated: `install` replaces every file of the skill that is not as the author has it, moves yours away and names them, `add`
  leaves edited ones. What an older version had and this one has not is deleted if you have not changed it; anything else that
  the version does not have stays. Where it is not certain whether it is your own or left over from an older version, the
  answer names it once.
- Another skill of the same name there is **replaced as a whole**: its folder is moved away with all that lies in it, also if
  it was installed by `git clone`. If there is only a link to a folder elsewhere, the link goes, and what it leads to is not
  touched; a link to a clone of the very repository of the skill stays, and git updates that clone. Some programs read the
  universal folder and one of their own too, as Codex does: another skill of the name goes from there too, and the new one is
  in the universal folder only.
- Not touched, and you are told: a folder under git with changes, stashes or commits that are not pushed, or that shares its
  repository with other folders (`git worktree`, a submodule); and a folder without a `SKILL.md` of its own, because other
  skills may lie in it. This is about a skill's folder that is a repository itself. If the whole folder of skills or your home
  folder lies in a repository of yours, the skills in it are ordinary folders, and changes in them that you have not committed
  are not noticed.
- The answer says where to what was there has been moved, and from where it was, if that is written down on this computer;
  else that it was another skill of the name, or one changed by hand. If it still has to wait for the new version, the answer
  says so. If the skill was kept up to date from another source, it says from which, with the command that goes back to it.
- In programs that you have not chosen, another skill of the name is left alone, and you are told.
- A copy counts as this skill if its `SKILL.md` is that of any version, or if more than half of it is as in the version that
  is being installed, was installed last, or lies unedited in another of your programs. Any other counts as another skill: an
  old version that somebody has edited, or one whose `SKILL.md` is empty, too.
- If the skill is kept up to date already, the new program gets the version that the others have, and a newer one goes on waiting.
- If it is kept up to date from another source, the address you give takes its place: the latest version from there goes into
  all the programs that had the skill from the old one, and the wait stays as you have set it. Only the files of the old skill
  go, those that you had edited are moved away; what you or the skill have saved beside them stays and is named. If it cannot
  be downloaded, all stays as it was.

**What stays on the computer**

- The program's files are in `~/.skill-refresher/`. Outside it there are only the tasks in the system's scheduler and the
  name of the command. If your terminal knows the folder `~/.local/bin`, the name is put there and works at once. If not, on
  Windows the program's own folder is added to your PATH variable, and on macOS and Linux a few marked lines are added to the
  end of your shell's file, such as `~/.zprofile` or `~/.bashrc`. `uninstall` removes all of it.
- Every skill has a task of its own in the scheduler, under its name. You can switch it off there too.
- If a skill has been deleted everywhere, its updates turn themselves off after a month.

The list of folders started from the one in [skills](https://github.com/vercel-labs/skills) (MIT).

## Who makes it

skill-refresher is made by [Elexort](https://github.com/Elexort). If something does not work or is missing, [tell about
it](https://github.com/Elexort/skill-refresher/issues).
