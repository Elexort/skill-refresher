---
name: skill-refresher
description: Turns automatic updates of installed agent skills on and off, shows what is updated and from where, and installs a skill that is to keep itself up to date. Use only when the user asks for skills to update themselves, or about the program skill-refresher. Not for writing, editing or finding skills, nor for installing one without updates.
---

# skill-refresher

A program that keeps installed skills up to date in the background, in the folders of all agent programs. A new skill it installs
only by the command `install`. A new version waits 2 days before it is put in place.

## Commands

| Command | What it does |
|---|---|
| `skill-refresher status` | what is updated and from where, whether a new version waits and until when, which files are not as the author has them, for GitHub a link to the last changes, the last error, whether the task was switched off in the system's scheduler; the version of the program |
| `skill-refresher add <skill>` | turns updates of an installed skill on in all programs that have it, or changes the settings if they are on. With the address of its page in place of the name that address counts: whatever is installed under the skill's name and is not from there is replaced by the skill from there, without a question |
| `skill-refresher add --all` | turns them on for every skill found, and says why for those it leaves out |
| `skill-refresher install <address> --all` | installs a skill from the address of its page into every program found, and turns its updates on. Into some only: their names in place of `--all`. Another skill that they have under that name is moved away without a question, with everything in its folder, and if the skill was updated from elsewhere, this address takes over in every program that has it |
| `skill-refresher remove <skill>` | turns them off for a skill; the skill stays |
| `skill-refresher remove --all` | turns them off for all |
| `skill-refresher uninstall` | turns all off and deletes the program; the skills stay |

`--safe-days N`, 0 to 30, goes with `add` and `install`: how many days a new version waits.

If the terminal does not know the name yet, give the full path:

- macOS, Linux: `~/.local/bin/skill-refresher status`
- Windows, PowerShell: `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status`; Git Bash:
  `~/.skill-refresher/.bin/skill-refresher status`

If the program is not there at all, `add` and `install` work from the web and bring it along: put the same words at the end. macOS and
Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- add exa-search
```

Windows, from any shell, Git Bash too:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) add exa-search"
```

## Rules

- Turn updates on or off only when the user asks for it, and only for the skill they name.
- The address is the page of the skill's folder on GitHub, GitLab or Codeberg, for example
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. If you do not know it, do not guess, many skills have
  the same name, and `add` with a wrong address puts a stranger's skill in place of the user's: give the skill's name, and the program finds out where the installed copy is from.
- `install` always with `--all`, or with the names of programs if the user wants the skill only in some. To learn the names, run it
  with the address alone: it changes nothing and answers with the programs of this computer. Show them to the user, let them choose,
  then run it with the names as they stand there, without quotes: `Universal Antigravity LM Studio`. In a real terminal it asks
  instead of ending: the list is there too, and `-1` leaves. `Universal` is the folder that most programs read; Claude Code does not.
- After `add` and `remove`, `--all` means all skills: run these, and `uninstall`, only when the user has said that they want all of them.
- Always give a command. Without one the program asks questions, which only a person can answer in a terminal.
- After `add` and `install` tell the user what the program answered: from where the skill is updated, what waits until when, what was
  there before and where it lies now. If the address was a mistake, turn the skill off with `remove` and put the former folder back in its place.
- In a folder kept up to date a file that the user has edited stays until the author changes that file; then the author's takes its
  place, and the user's is moved to the folder for temporary files, which the system clears some day. `WHERE_ARE_MY_OLD_FILES.txt` in the
  skill's folder, `status` and the answers say where it is. If the user wants to keep an edit for good, it belongs in a file of another name. To repair a skill, or to undo edits, run
  `install` with its address and the program: the author's files come back, edited ones are moved away, files that the skill does not have stay. Run it only
  if the user wants their edits out of there.
- Another skill that an address replaces is moved to that folder too, as a whole. If one of this name may be the user's own work, tell them
  before you run `install`, or `add` with an address: the system may clear that folder.
- When `add` or `install` refuses, tell the user why. Do not look for a way around it. "Changes that are not pushed" are the user's
  own work in a git folder, and so may be "commits that are not in main": do not push, commit, merge or throw them away unasked, and do not give an
  address to get past them. If the answer names files that are "not in this version", leave them: settings and logins may be among them. If `add` says that the skill is not installed and shows
  an `install` command, ask into which programs it is to go. If it names several repositories that have
  published the skill, show them to the user and let them choose: neither stars nor installs tell who the author is.
