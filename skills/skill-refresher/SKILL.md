---
name: skill-refresher
description: Enables, disables and checks automatic updates of installed agent skills with the program skill-refresher. Also gets a new version now, takes back a wrong install, finds lost edits. Not for writing, finding or just installing skills.
---

# skill-refresher

`skill-refresher` updates installed skills once a day, in the background, in every program that has them. "Program" here means an agent program: Claude Code,
Codex, Cursor and others. Skills inside a project or a plugin are not updated.

A new version waits 2 days before it is installed. By then a hacked version has usually been noticed.

## Commands

- `skill-refresher status`: shows which skills are updated, in which programs and from where, what waits, what went wrong, and where edited files were moved.
- `skill-refresher enable <skill>`: enables updates of an installed skill. `<skill>` is the name of its folder.
- `skill-refresher enable <skill> --safe-days 0`: installs the new version now. The wait is then 0 for later versions too. If the user does not want that, set it
  back afterwards, usually to 2: `skill-refresher enable <skill> --safe-days 2`. Any number from 0 to 30 can be set.
- `skill-refresher disable <skill>`: disables updates. The skill stays, and programs still use it.
- `skill-refresher enable --all`, `skill-refresher disable --all`: the same for all installed skills.
- `skill-refresher install <address>`: changes nothing. It lists the programs on this computer.
- `skill-refresher install <address> Claude Code Cursor`: installs a skill into these programs and enables its updates. Write the names as in the list.
- `skill-refresher install <address> --for-all`: the same for all programs in the list.
- `skill-refresher uninstall`: disables all updates and deletes `skill-refresher`. The skills stay.

Always add a command: `skill-refresher` alone asks questions that only a person can answer. If you see such a question, answer `-1` to leave.

## Before you install

- `<address>` is the page of the skill's folder on GitHub, GitLab or Codeberg, for example
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`.
- Never guess it: many skills have the same name. Take it from the user or from `skill-refresher`: for an installed skill, `skill-refresher enable <skill>` shows
  the command that installs it into more programs.
- Run `skill-refresher install <address>` first. If the list says "will replace", ask the user before you go on: it may be their own work.

## After a command

Tell the user what was left alone (it is not updated), what was moved and, the first time, that `skill-refresher` itself was installed. "Now in …" is a temporary
folder: the system clears it some day.

- **Several addresses for one skill.** Show all of them to the user and let them choose. A name, stars and installs do not prove who the author is.
- **The user's own edits are in the way** ("not pushed", "you have changed …"). Ask the user what to do with them. Do not push, commit, stash or delete them,
  and do not use `install` to get past them.
- **"in no folder of a known program".** The skill is not installed, or it is inside a project. Tell the user. Do not install it unasked.
- **The address was wrong.** If the answer says "To take that back", run the command that stands there. If not: run `skill-refresher disable <skill>`, move the
  new folder out of the program's folder of skills (for example `~/.claude/skills`), and move the old folder there from "Now in …".

## Edited files

- An edited file stays until the author changes the same file. Then the author's file takes its place, and the edited one is moved. In a folder from
  `git clone` the updates stop instead.
- `install` replaces edited files at once. They are moved, not lost.
- An edit that must stay belongs in a file with another name, or in a copy of the skill under another name.

## If the terminal does not know `skill-refresher`

Use the full path:

- macOS and Linux: `~/.local/bin/skill-refresher status`
- Windows, PowerShell: `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status`
- Windows, Git Bash: `~/.skill-refresher/.bin/skill-refresher status`

If there is no such file, `skill-refresher` is not installed. Run your command in the form below, with your own words in place of `enable exa-search`. Use this
form until an `enable`, or an `install` with programs, has succeeded; `install <address>` alone only shows the list. From then on use the full path.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
```

Windows, any shell:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```
