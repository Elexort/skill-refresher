---
name: skill-refresher
description: Enables and disables automatic updates of installed agent skills, shows what is updated, in which programs and from where, and installs a skill that is to update itself. Use only when the user asks for skills to update themselves, or about the program skill-refresher. Not for writing, editing or finding skills, nor for installing one without updates.
---

# skill-refresher

A program that keeps installed skills up to date in the background, in the folders of all agent programs. A new skill it installs
only by the command `install`. A new version waits 2 days before it is put in place.

## Commands

| Command | What it does |
|---|---|
| `skill-refresher status` | what is updated, in which programs and from where, whether a new version waits and until when, which files are not as the author has them, for GitHub a link to the last changes, the last error, whether the last check was more than a week ago, whether the task was disabled in the system's scheduler; the version of the program, whether a new one of it waits and until when, and a link to what has changed in it |
| `skill-refresher enable <skill>` | enables updates of an installed skill in all programs that have it, or changes the settings if they are enabled. It puts the skill into no other program and replaces nothing. With the address of its page in place of the name it is the skill from there that is meant: needed if different ones are installed under this name, for only one of them can be updated |
| `skill-refresher enable --all` | enables them for every skill found, and says why for those it leaves out |
| `skill-refresher install <address> --all` | installs a skill from the address of its page into every program that has a folder on this computer, and enables its updates. Into some only: their names in place of `--all`. Another skill that these programs have under that name is moved away without a question, with everything in its folder. If the skill was updated from elsewhere until now, it is updated from this address from then on: in programs that were not named the former one stays, but is not updated any more |
| `skill-refresher disable <skill>` | disables them for a skill; the skill stays |
| `skill-refresher disable --all` | disables them for all |
| `skill-refresher uninstall` | disables all and deletes the program; the skills stay |

`--safe-days N`, 0 to 30, goes with `enable` and `install`: how many days a new version waits.

The answers name a skill with the programs in whose folders it is updated: `exa-search (Universal, Claude Code) ENABLED`. What else lies under
its name, another skill for example, is not updated: the line "Left alone" says where it is.

If the terminal does not know the name yet, give the full path:

- macOS, Linux: `~/.local/bin/skill-refresher status`
- Windows, PowerShell: `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status`; Git Bash:
  `~/.skill-refresher/.bin/skill-refresher status`

If the program is not there at all, `enable` and `install` work from the web and bring it along: put the same words at the end. macOS and
Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
```

Windows, from any shell, Git Bash too:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```

## Rules

- Enable or disable updates only when the user asks for it, and only for the skill they name.
- The address is the page of the skill's folder on GitHub, GitLab or Codeberg, for example
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. If you do not know it, do not guess, many skills have
  the same name, and `install` with a wrong address puts a stranger's skill in place of the user's. For an installed skill give `enable` its name, and the
  program finds out where it is from.
- `install` always with `--all`, or with the names of programs if the user wants the skill only in some. To learn the names, run it
  with the address alone: it changes nothing and answers with the programs that have a folder on this computer. A folder does not prove that the program is still in use. If
  "will replace …" stands beside one, the user has something else there under this name, which would be moved away. Show them all this, let them choose,
  then run it with the names as they stand there, without quotes: `Universal Antigravity LM Studio`. In a real terminal it asks
  instead of ending: the list is there too, and `-1` leaves. `Universal` is the folder that most programs read; Claude Code does not.
- After `enable` and `disable`, `--all` means all skills: run these, and `uninstall`, only when the user has said that they want all of them.
- Always give a command. Without one the program asks questions, which only a person can answer in a terminal.
- `enable` names the programs that have a folder here but not the skill, with a command that would put it there. That is for the user's information, not something still to
  be done: tell them, and run it only if they want the skill there too. A copy that somebody puts into another program's folder is found at
  the next daily check, and updated from then on.
- Every command ends with what it has changed, what it has not and why, or that nothing was changed. Tell the user: from where the skill is updated, what waits
  until when, what was there before and where it lies now, and after the first `enable` or `install` that this program is installed now. If the address was a
  mistake and the answer has a command "To take that back", use it; otherwise disable the skill's updates and put the former folder back in its place.
- In a folder that is updated a file that the user has edited stays until the author changes that file; then the author's takes its
  place, and the user's is moved to the folder for temporary files, which the system clears some day. `WHERE_ARE_MY_OLD_FILES.txt` in the
  skill's folder, `status` and the answers say where it is. If the user wants to keep an edit for good, it belongs in a file of another name. To repair a skill, or to undo edits, run
  `install` with its address and the program: the author's files come back, edited ones are moved away, files that the skill does not have stay. Run it only
  if the user wants their edits out of there.
- Another skill that `install` replaces is moved to that folder too, as a whole. If one of this name may be the user's own work, tell them
  before you run it: the system may clear that folder.
- When `enable` or `install` refuses, tell the user why. Do not look for a way around it. "Changes that are not pushed" are the user's
  own work in a git folder, and so may be "commits that are not in main": do not push, commit, merge or throw them away unasked, and do not use
  `install` to get past them. If the answer names files that are "not in this version", leave them: settings and logins may be among them. If `enable` says that the skill is not installed and shows
  an `install` command, ask into which programs it is to go. If it names several repositories that have
  published the skill, or says that different skills lie under this name, show them to the user, with the programs that have each, and let them choose: neither
  stars nor installs tell who the author is.
