---
name: skill-refresher
description: Turns automatic updates of installed agent skills on and off with the program skill-refresher, checks them, gets a new version now, undoes one, finds lost edits. Not for writing, finding or just installing skills.
---

# skill-refresher

Updates installed skills once a day, in the background, in all agent programs at once: those in the user's home folder, not those of a single
project or a plugin. A new version is put in when it has been out for 2 days, for by then a hacked one has usually been noticed.

## Commands

- `skill-refresher status`: what is updated, where and from where, what waits and until when, what went wrong, where edited files were moved to.
- `skill-refresher enable <skill>`: updates an installed skill from now on. `<skill>` is the name of its folder. All of them: `skill-refresher enable --all`.
- `skill-refresher enable <skill> --safe-days 0`: puts a new version in now, and all later ones without a wait. So give the wait back afterwards,
  unless the user wants none: `skill-refresher enable <skill> --safe-days 2`. Any other wait, up to 30 days, is set in the same way.
- `skill-refresher install <address>`: changes nothing, lists the programs on this computer.
- `skill-refresher install <address> Universal Claude Code`: puts a skill into these programs and updates it from then on. Names as in the list, without
  quotes; `--for-all` in their place means all of the list. `Universal` is `~/.agents/skills`, which most programs read; Claude Code does not.
  Where the skill is already, edited files give way to the author's. Without updates: `disable` it afterwards.
- `skill-refresher disable <skill>`, `skill-refresher disable --all`: no more updates; the skills stay.
- `skill-refresher uninstall`: deletes the program too; the skills stay.

## Rules

- Do only what the user asked for, for the skill they named. Never type `skill-refresher` alone: it asks questions that only a person can answer.
  If `install` asks one, `-1` leaves.
- `<address>` is the page of the skill's own folder on GitHub, GitLab or Codeberg, like
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. It comes from the user or from an answer of the program: `enable <skill>` shows, for an
  installed skill, the command that puts it into more programs. Never guess it: many skills have the same name, and a stranger's would take the place of the user's.
- Look at the list before you install. "will replace" beside a program: the user has another skill there, perhaps their own work. Ask them first.
- Several sources, or different skills under one name: show the user all of them and let them choose. Names, stars and installs do not prove who the author is.
- "not pushed", "commits that are not in …", "you have changed …": the user's own work is in the way. Tell them and ask. Do not push, commit, stash or delete it,
  and do not use `install` to get past it.
- "did not answer", "asks to wait": nothing was changed. The same command later. In a sandbox it needs the network and the home folder.
- "in no folder of a known program": not installed, or only in a project, which is not updated. Say so, and install nothing unasked.
- Read the answer to its end, after "Done" too. Tell the user from where the skill is updated, what waits, what was "Left alone" and so is not updated, what was moved
  ("Now in …" is a temporary folder that the system clears some day), and the first time that this program is installed now.
- The address was wrong: run the command after "To take that back". If there is none: `disable` the skill, move its folder out of the folder of skills, and move the
  former one from "Now in …" back.
- An edited file stays until the author changes the same file, then it is moved away; in a folder from `git clone` the update stops instead. An edit that is to stay belongs
  in a file of another name, or in a copy of the skill under another name.

## If the terminal does not know the name

The full path: `~/.local/bin/skill-refresher status` on macOS and Linux, `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status` in PowerShell,
`~/.skill-refresher/.bin/skill-refresher status` in Git Bash.

Not there either: the program is not installed. The first `enable` or `install` that succeeds installs it; the list alone does not. Until then type every command in this
form, with your own words in place of `enable exa-search`. macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
```

Windows, from any shell:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```
