# skill-refresher

*Not released yet: it is being tried out, and things may still change.*

A small program that keeps the skills of your AI agents up to date by itself. Enable it once, and Claude Code, Codex, Cursor
and other programs work with the latest versions.

<p align="center"><img src=".github/interactive-mode.svg" width="731" alt="skill-refresher in a terminal: it lists the installed skills; numbers choose pdf, two more programs to install it into and a wait of 2 days; pdf is then shown as ENABLED, updated automatically."></p>

- **In all programs at once.** Knows the folders of practically every AI agent there is, about a hundred of them, and
  updates a skill wherever you have it. A new skill goes into all your programs or only into those that you choose.
- **Does not go out of date itself.** It updates itself too, and with it the list of known agents.
- **With protection.** It is very rare, but other people's skills do get hacked. A new version is installed after 2 days:
  by then a forgery has usually been noticed and fixed. You can change the number of days. The program waits as long
  before it updates itself. A first installation comes at once: look at whose skill you install.
- **Tells the author from the copies.** Finds whoever published the skill first, not whoever has the most stars: stars and
  installs are bought.
- **Your data stays.** Settings, keys and files that you or the skill have saved in its folder are kept. A file of the skill
  that you have edited stays too, until its author changes that very file. Then yours is moved to the folder for temporary
  files, and a note says where to.
- **Nothing breaks.** A skill is never left half updated, even if the computer is switched off in the middle.
- **Stays out of your way.** Checks for updates once a day, in the background: no windows, no notifications, no
  administrator rights. If there is no network, it tries later.
- **One file.** There is nothing else to install.

**Already using `npx skills`?** It updates when you tell it to, and only what it has installed itself. skill-refresher does it
without you and for any skill, whatever has installed it, and leaves the files that you have added to the skill's folder in place.

## Installation

macOS 15 and newer (13 and 14 have not been tested, but it should work there), Linux with systemd and curl. Open a terminal
and paste:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh
```

Windows 10 version 1809 and newer. Open PowerShell or the command prompt and paste:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1)))"
```

This opens the interactive mode: the program finds your skills and explains at every step what to do. Until you enable
something, nothing on the computer changes.

Once something is enabled, you can call the program by its name, `skill-refresher`. If that works only in a new terminal
window, the program says so. The full path always works: `~/.local/bin/skill-refresher`, in PowerShell on Windows
`& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd"`.

## Commands

**For people there is the interactive mode.** Type `skill-refresher`: it shows your skills, in which programs each of them is,
and asks what to do with them. There you can enable and disable their updates, put a skill into more of your programs and
change the wait, without knowing any command. You choose by numbers, `?` explains every question, Esc or -1 leads back.

Copy a new skill once into the skills folder of any program, and the interactive mode puts it into the others. Or give the
address of its page: `skill-refresher install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. The program
asks where to put it.

**The commands in this list ask nothing.** They are for agents, for authors whose skill is installed through this program, and
for whoever wants it done by one line.

- `skill-refresher install <address of the skill's page> --for-all`: install a skill into every program found on the computer and
  keep it up to date. If one of them has another skill under this name, that one gives way without a question: its folder is not
  deleted, it is moved away.
- `skill-refresher install <address of the skill's page> Universal Antigravity LM Studio`: the same, but only into the programs
  that you name, without quotes. `Universal` is the folder of skills that programs share, `~/.agents/skills`: Codex, Cline and
  dozens of others read it. Claude Code and some others do not, and need the skill in a folder of their own. If you name none, the
  command only shows which programs there are; in a terminal it asks where to put the skill.
- `skill-refresher enable <skill>`: enable updates of a skill that you have already, in all programs that have it. It is not put
  into any other program, but if you copy it there yourself, it is updated there too. In place of the name you can give the
  address of the skill's page. It is needed if your programs have different skills under one name, for only one of them can be
  updated. `enable` replaces nothing: the other one stays as it is.
- `skill-refresher enable --all`: the same for all skills found. If the updates of one cannot be enabled, the program says why. A
  skill that is only a link to a folder where somebody develops it is left out.
- `skill-refresher status`: which skills are updated, in which programs and from where, whether a new version is waiting and
  until what day, whether all is well. It notices, for example, that updates were disabled in the system's scheduler. For GitHub
  it also gives a link to what the last update changed. The last line is the version of the program itself. If a newer one is
  waiting already, it also says until what day, and where to see what has changed. If the skills have not been checked for more
  than a week, `status` says that too, and what to do.
- `skill-refresher disable <skill>`: disable updates of a skill. The skill itself stays.
- `skill-refresher disable --all`: disable updates of all skills.
- `skill-refresher uninstall`: disable all updates and delete the program.
- `skill-refresher --help`: the list of commands.

Add `--safe-days 5` to `install` or `enable`, and a new version waits for 5 days before it is installed. It can be from 0 to 30
days; without this it is 2.

Need a new version right now, before its days are over? `skill-refresher enable <skill> --safe-days 0` installs it at once. Then
put the wait back: `skill-refresher enable <skill> --safe-days 2`. The interactive mode can do the same.

When you disable updates or delete the program, the skills stay where they are and work as before.

## For an agent

One command does everything and asks nothing. It installs this program, puts the skill from the address into every AI program
found on the computer and keeps it up to date from then on.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all
```

Windows, from any terminal:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all"
```

Put the address of the skill you need in place of the one of `exa-search`: the page of its folder on GitHub, GitLab or
Codeberg. Do not guess it: many skills have the same name, and the skill from the address takes the place of another that the user
has under that name. If this very skill is there already, it is updated, and those of its files that the user has edited are moved
away. The answer says what was moved, where it lies now, and what was left alone and why: tell the user about it. Nothing of
theirs is deleted, so it is safe to repeat the command.

From then on the program is called by its name, `skill-refresher`. If the terminal does not know the name yet, the answer shows
the full path before the word `status`: write it in place of the name.

So that agents know next time how to use the program, it has a small skill of its own. If the user agrees, install it too:

```
skill-refresher install https://github.com/Elexort/skill-refresher/tree/main/skills/skill-refresher --for-all
```

**If you do not know the address** and the skill is installed already, its name is enough. The program finds out by itself where
the skill is from and enables its updates in all programs that have it. Put the skill's name in place of `exa-search`.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
```

Windows, from any terminal:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```

If it is not certain who the author is, or if the user has different skills under this name, the program enables nothing and
shows a ready command for each repository it has found: let the user choose.

`enable` puts the skill into no other program. If the user wants it in more of them, use `install`. A copy that you put into
another program's folder by hand is found too, at the next daily check, and updated from then on.

**What else can be chosen.** These commands are for when the program is on the computer already. If it is not, take a command from
above and put what stands here after `skill-refresher` in place of what follows `sh -s --` there; on Windows in place of what
follows `)))`, inside the quotes.

- Only some programs:
  `skill-refresher install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search Universal Claude Code`. To learn the
  names, run the command without them and without `--for-all`: it changes nothing and answers with the programs of this computer and
  a ready command. Let the user choose. In a real terminal it asks instead.
- Another wait. A new version is held for 2 days before it is installed, here for 5:
  `skill-refresher install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all --safe-days 5`.
- Only the updates of an installed skill, without putting it into other programs:
  `skill-refresher enable https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. The files that the user has edited
  stay until the author changes them, while `install` puts the author's back at once and moves the edited ones away. Another skill
  of that name is left alone, and so is a copy whose `SKILL.md` has been edited. If the skill from the address is nowhere on the
  computer, nothing is enabled, and the answer has the command that installs it.

## For authors of skills

You need no installer of your own. One command puts your skill into people's programs and keeps it up to date from then on. The
current version is installed at once, only the next ones wait. If a program can already read the shared folder of skills, no
needless copy is made in its own. A copy that people have already, from elsewhere too, gives way to yours.

In every command below put the address of your skill in place of the one of `exa-search`.

**With a question, for people only.** The command asks into which programs to put the skill. An agent that sets your skill up
cannot answer: it gets only a list of the programs, or gets stuck at the question.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search
```

Windows:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search"
```

**Without questions, for agents and scripts.** The command puts the skill into every program found, at once.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all
```

Windows:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all"
```

**If people get your skill in another way**, it can still keep itself up to date. Have this command run when the skill is set up.
It asks nothing and enables updates in all programs that have the skill already, so ask the user first.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search
```

Windows:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search"
```

The program settles in its own folder, `~/.skill-refresher`, and schedules the updates. In the skill's folder it leaves nothing
of its own, except a note if something of the user's had to be moved out of there.

## Technical details

**When it updates**

- Checks once a day: at 12:00 or after login. Days that were missed are made up by one start.
- When you enable updates of an installed skill, by `enable` or in the interactive mode, its latest version comes at once if it is
  older than the wait. If not, it comes when the rest of the days is over.
- If the skill goes into another program at the same time, by `install` or in the interactive mode, its current version comes at
  once into all programs that have it, and only the next ones wait.
- The days are counted by the log of the site where the skill lies, which an author cannot forge. A version that has lain there
  unchanged for long enough is installed at the first check, also after the computer has been off for long. If a newer one comes
  out before that, the count starts anew.
- If the site has no such log or does not answer, the days are counted from the check that first saw the version, by the clock of
  the site. This is more common on GitLab and Codeberg.
- Works through a proxy too. On Windows the system's settings are used. On macOS and Linux it is enough to use any command of the
  program once in a terminal that knows the proxy (`https_proxy` and the like): from then on, when nothing comes directly, the
  program asks your terminal for the address. A password in it is not kept.
- If your company restricts PowerShell (App Control, AppLocker), the program cannot work there.

**What it updates**

- A version is what is in the skill's folder. Changes in the rest of the repository do not count.
- Compares files by their checksums and downloads only those that have changed.
- Before installing checks that the skill is whole and does not pass off links to other people's files as its own.
- Updates every copy of the skill, wherever it lies, and nothing else. Another skill of the same name, or a copy whose `SKILL.md`
  was edited before, is left alone, unless you put this one in its place yourself, by `install` or in the interactive mode.
- One name has one source. If your programs have different skills under one name, only one of them can be updated. In the
  interactive mode you choose which; `enable` with the name shows their addresses, and you repeat it with the right one.
- Goes by folders alone. A skill is shown and updated in every program in whose folder it lies. A program is offered for a skill
  if its folder is there, `~/.claude` for example. Whether the program itself is still installed is not checked, for that cannot
  be told for certain.
- Puts a skill into another program only if you want it, by `install` or in the interactive mode, and updates it there from then
  on. If you copy it there yourself, the next daily check finds it and updates it there too.
- Updates skills in the home folder, not inside separate projects or plugins.
- Updates skills, not the programs that they teach to use. If a new version speaks of commands that such a program on your
  computer does not have, update that program too.
- If a variable such as `CLAUDE_CONFIG_DIR` or `CODEX_HOME` puts a program's folder elsewhere, the new place is noted when
  you enable updates of a skill. If you set the variable later, repeat `enable`.

**Your own files and edits**

This is about ordinary folders. For those that git has installed see the next section.

- **Nothing of yours is deleted.** In a skill's folder the program deletes or overwrites only files that are exactly as the
  author once had them, and those that are empty or full of zeros, as a sudden power-off may leave them. Whatever else is in the
  way is moved to the computer's folder for temporary files. A note in the skill's folder, `WHERE_ARE_MY_OLD_FILES.txt`, says
  where to.
- The system may clear the folder for temporary files, on Linux usually after 30 days, so take back in time what you need. If
  something cannot be moved, nothing is replaced in that skill's folder, and the answer or `status` says so.
- A file of the skill that you have edited stays as long as the author does not change it. When they do, theirs takes its place
  and yours is moved away: an edit never holds updates up.
- Files that the skill does not have stay. If a later version brings a file of the same name, yours stays too and from then on
  counts as one that you have edited.
- A missing or empty file is brought again at the next check, one full of zeros with the next version. `enable` brings them at
  once.
- `status` names the files that are not as the author has them: edited, damaged or missing. To have the author's again, give
  `install` the address of the skill's page and the programs. Yours are moved away, and the answer names them. Files that the
  skill does not have stay.
- When you enable updates of a skill that something else has installed, the program finds out which version it is and what you
  have edited in it. If the site does not answer, nothing is replaced that day.
- A file that the author keeps by Git LFS cannot be downloaded. Yours stays as long as the author does not change it. A version
  that changes or adds such a file is not installed, and `status` says so.

**Skills that git has installed**

- A skill installed by `git clone` is updated by git, also if the author has rewritten the history. New files of yours stay, and
  so does a file that you have edited, such as a settings file. The rest is updated.
- The folder is left as it is if the new version changes a file that you have edited, if you have not finished a merge, or if
  there are commits that the main branch of the skill's repository never had, yours or of another branch. `status` says why and
  what helps.
- If you put the skill there by `install` or in the interactive mode, a folder with such commits is moved away as a whole, but only
  if all your commits and edits in it are pushed somewhere, to a fork for example. An ordinary folder comes in its place.
- If a skill's folder is only a link into another repository, it is not updated: somebody probably develops the skill there. If you
  put the skill there in the same way, the link is replaced by a folder that can be updated. What it leads to is not touched.

**Where it takes updates from**

- Works with public repositories on GitHub, GitLab and Codeberg. Skills installed from ordinary websites are not updated, and the
  program says so.
- Where a skill is from has often been written down when it was installed. If not, the program looks for its name in the open
  catalogue skills.sh, on GitHub and on GitLab. Only a repository that has your very copy in its history will do.
- Of these it takes the one that was the first to publish this very version and has had the skill the longest, for at least 30
  days. This is read in the site's own log, not in the dates of the commits, which anyone can forge.
- If one of them does not answer, nobody is chosen, unless that one could not be taken anyway: it is younger than 30 days, or was
  made after this version had been published elsewhere.
- If it is not certain who the author is, or the skill itself links to somebody else, nothing is chosen for you: the program shows
  whom it has found.
- The skills themselves are not sent anywhere: the search needs only their names and checksums.
- GitHub answers a limited number of questions an hour, enough to find the sources of some 13 skills. If you have more, the
  program says when to come again, and goes on from there.
- If the author has moved the skill to another folder of the repository, the program usually finds it there, even if you give the
  address of the old folder. If it is not certain where the skill is now, or the author has removed it, your copy stays, and
  `status` tells you.

**What happens to what is there already**

`install` and the interactive mode put the skill into the programs that you choose, and replace what has its name only there. With
`--for-all` that is every program found. `enable` replaces nothing, with an address either.

- You may name a program that has no folder on this computer yet: the skill is put there all the same, and you are told.
- A copy of this very skill, older or edited, is updated. The author's files are put in the place of edited ones, yours are moved
  away and named.
- What an older version had and this one has not is deleted if you have not changed it. Anything else that the skill does not
  have stays. Where it is not certain whether a file is yours or left over from an older version, the answer names it once.
- Another skill of the same name is **replaced as a whole**: its folder is moved away with all that lies in it, also if it was
  installed by `git clone`.
- If there is only a link to a folder elsewhere, the link goes, and what it leads to is not touched. A link to a clone of the
  skill's own repository stays, and git updates that clone.
- Some programs, Codex for example, read the shared folder and one of their own. If you choose such a program, the skill is put
  into the shared folder. Another skill of the name is then moved away from there and from the program's own folder, even if you
  have not chosen `Universal`.
- Left alone, and you are told: a folder under git with changes, stashes or commits that are not pushed; one that shares its
  repository with other folders (`git worktree`, a submodule); a folder without a `SKILL.md` of its own, because other skills may
  lie in it.
- What is said about git holds for a skill's folder that is a repository itself. If the whole folder of skills or your home
  folder lies in a repository of yours, the skills in it are ordinary folders, and changes that you have not committed are not
  noticed.
- The answer says what was there and where it has been moved. It names the source of the old copy if that is written down on this
  computer; otherwise it says that this was another skill of the same name, or one changed by hand. If the new version still has
  to wait and the old copy stays until then, the answer says that too.
- In all other programs that you have not chosen, another skill of the name is left alone.
- A copy counts as this skill if its `SKILL.md` is that of any version of it, or has been edited and is still more than half like
  the present one. An older version that somebody has edited may count as another skill, and so may one whose `SKILL.md` is empty.
  It is then moved away as a whole.

If the updates of the skill are enabled already:

- A program that gets it now gets the version that the others have, and a newer one goes on waiting.
- With the address of another source the skill is updated from there from then on. In the programs that you have not named the
  former one stays, but is not updated any more. The answer says so and gives the command that goes back. The wait stays as you
  have set it.
- Where the former skill is replaced, only its files go. Those that you had edited are moved away. What you or the skill have saved
  beside them stays and is named. A folder installed by `git clone` is moved away as a whole. If the new skill cannot be
  downloaded, all stays as it was.

**What stays on the computer**

- The program's files are in `~/.skill-refresher/`. Outside it there are only the tasks in the system's scheduler and what
  makes the name of the command work.
- If your terminal knows the folder `~/.local/bin`, the name is put there and works at once. If not, on Windows the program's own
  folder is added to your PATH variable, and on macOS and Linux a few marked lines are added to the end of your shell's file,
  such as `~/.zprofile` or `~/.bashrc`. `uninstall` removes all of it.
- Every skill has a task of its own in the scheduler, under its name. You can disable it there too.
- If a skill has been deleted everywhere, its updates are disabled by themselves after a month.

The list of folders started from the one in [skills](https://github.com/vercel-labs/skills) (MIT).

## Who makes it

skill-refresher is made by [Elexort](https://github.com/Elexort). If something does not work or is missing, [tell about
it](https://github.com/Elexort/skill-refresher/issues).
