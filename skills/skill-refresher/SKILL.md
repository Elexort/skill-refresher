---
name: skill-refresher
description: Turns automatic updates of installed agent skills on and off, and shows what is updated and from where. Use only when the user asks for skills to update themselves, or about the program skill-refresher. Not for writing, editing, finding or installing skills.
---

# skill-refresher

A program that keeps installed skills up to date in the background, in the folders of all agent programs. It updates what
is installed and installs nothing by itself. A new version waits 2 days before it is put in place.

## Commands

| Command | What it does |
|---|---|
| `skill-refresher status` | what is updated and from where, whether a new version waits and until when, for GitHub a link to the last changes, the last error, whether the task was switched off in the system's scheduler |
| `skill-refresher add <skill>` | turns updates of an installed skill on, or changes the settings if they are on; the address of its page may stand in place of the name |
| `skill-refresher add-all` | turns them on for every skill found, and says why for those it leaves out |
| `skill-refresher remove <skill>` | turns them off for a skill; the skill stays |
| `skill-refresher remove-all` | turns them off for all |
| `skill-refresher uninstall` | turns all off and deletes the program; the skills stay |

`--safe-days N`, 0 to 30, goes with `add` and `add-all`: how many days a new version waits.

If the terminal does not know the name yet, give the full path:

- macOS, Linux: `~/.local/bin/skill-refresher status`
- Windows, PowerShell: `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status`; Git Bash:
  `~/.skill-refresher/.bin/skill-refresher status`

If the program is not there at all, this gets it and turns a skill on. macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- add <skill>
```

Windows, from any shell, Git Bash too:

```
powershell -c "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) add <skill>"
```

## Rules

- Turn updates on or off only when the user asks for it, and only for the skill they name.
- The address is the page of the skill's folder on GitHub, GitLab or Codeberg, for example
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. If you do not know it, do not guess, many skills have
  the same name: give the skill's name, and the program finds out where the installed copy is from.
- `add-all`, `remove-all` and `uninstall` only when the user has said that they want all of them.
- Always give a command. Without one the program asks questions, which only a person can answer in a terminal.
- After `add` tell the user what the program answered: from where the skill is updated, and what waits until when.
- When `add` refuses, tell the user why. Do not look for a way around it. If it names several repositories that have
  published the skill, show them to the user and let them choose: neither stars nor installs tell who the author is.
