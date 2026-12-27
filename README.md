# skill-refresher

Skills for AI agents that update themselves. Turn it on once, and Claude Code, Codex, Cursor and other programs work
with the latest version.

- **Everywhere at once.** Finds the skill in the folders of practically every program there is, about a hundred of them,
  and updates it in each.
- **With protection.** It is very rare, but other people's skills do get hacked. A new version is installed after 2 days:
  by then a forgery has usually been noticed and fixed. You can change the number of days.
- **Knows the author from the copies.** A skill is updated from whoever published this very version first and has had the
  skill the longest, not from whoever has the most stars: stars and installs are bought.
- **Your data stays.** Settings, keys and files that you or the skill have saved in its folder are kept. The skill's own
  files are brought to the latest version: damaged ones are repaired, edits made by hand are overwritten.
- **Nothing breaks.** A skill is never left half updated, even if the computer is switched off in the middle.
- **Stays out of your way.** No windows, no notifications, no administrator rights. If there is no network, it tries later.
- **Does not grow old itself.** It updates itself too, and with it the list of known programs.
- **One tiny file.** Nothing else is needed.

## Installation

macOS 13 and newer, Linux with systemd and curl:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh
```

Windows 10 version 1809 and newer:

```
irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1 | iex
```

The program finds your skills and explains at every step what to do. From then on you can call it by its name,
`skill-refresher`. If the terminal does not know the name, open a new one or type the full path:
`~/.local/bin/skill-refresher`, on Windows `& "$env:USERPROFILE\.skill-refresher\skill-refresher.cmd"`.

## Commands

- `skill-refresher`: the easy way, for people. There is nothing to write, every step is explained in plain words.
- `skill-refresher add <address>`: turn on updates of a skill.
- `skill-refresher add-all`: turn on updates of all skills found.
  - `--safe-days 2`: how many days to hold a new version before installing it, from 0 to 30. Goes with both commands.
- `skill-refresher status`: what is updated, from where, which version is waiting, and for GitHub a link to what the last
  update changed.
- `skill-refresher remove <skill>`: turn off updates of a skill.
- `skill-refresher remove-all`: turn off updates of all skills.
- `skill-refresher uninstall`: delete the program itself.

The skills stay where they are.

## For an agent

The full command that asks no questions. macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- add https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --safe-days 2
```

Windows, PowerShell:

```
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) add https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --safe-days 2
```

The address is the page of the skill's folder in the browser. If it is not known, ask the user, do not guess.

To let your agents turn updates on and off themselves when you ask them to, give them the program's own small skill. The
program offers it at the end of the first set-up; later this command does it:

```
skill-refresher add https://github.com/Elexort/skill-refresher/tree/main/skills/skill-refresher --force-install
```

## For authors of skills

Your skill can keep itself up to date. Put the program's file into it and offer the user to turn updates on when they
install the skill:

```
sh skill-refresher.sh add <address of your skill>
powershell -ExecutionPolicy Bypass -File skill-refresher.ps1 add <address of your skill>
```

The program settles in its shared folder by itself and schedules the updates; it changes nothing in the skill's folder.

Add `--force-install`, and the skill appears in every program on the computer at once, without the wait. This way you
need no installer of your own: instead of a file give the user the command from "For an agent" with this flag.

## Technical details

- Checks once a day: at 12:00 or after login. Days that were missed are made up by one start.
- When you turn a skill on, it is updated at once if its latest version is more than two days old. Otherwise that
  version waits its time. On GitLab and Codeberg the first update sometimes waits in any case: they do not always tell
  how old a version is.
- The days are counted by the clock of the site the skill is on. If another version comes out meanwhile, the count starts
  anew.
- A version is what is in the skill's folder. Changes in the rest of the repository do not count.
- Compares files by their checksums and downloads only those that have changed.
- Before installing checks that the skill is whole and does not pass off links to other people's files as its own.
- Updates only copies from the source given. Another skill of the same name is not touched.
- Does not add a skill where it is not. If you copy it into the folder of a new program, it is updated there too.
- Works with public repositories on GitHub, GitLab and Codeberg.
- Updates skills in the home folder, not inside separate projects.
- If a variable such as `CLAUDE_CONFIG_DIR` or `CODEX_HOME` puts a program's folder elsewhere, it is noted when you turn a
  skill on. If you set the variable later, repeat `add`.
- A skill installed by `git clone` is updated by git. Working repositories behind links are not touched.
- Looks for the source of a skill by its name in the open catalogue skills.sh, on GitHub and on GitLab. Only one that has
  your very copy in its history will do. Who was the first is read in the site's own log, not in the dates of the commits,
  which anyone can forge. If the author is not certain, nothing is chosen for you: it shows whom it has found.
- Skills installed from ordinary websites are not updated, and it says so.
- If the author has removed the skill from the repository, your copy stays, and `status` tells you.
- Every skill has a task of its own in the system's scheduler, under its name. You can switch it off there too.
- If a skill has been deleted everywhere, its updates turn themselves off after a month.
- The program's files are in `~/.skill-refresher/`.
- The list of folders started from the one in [skills](https://github.com/vercel-labs/skills) (MIT).
