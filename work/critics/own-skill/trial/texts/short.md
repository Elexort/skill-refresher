---
name: skill-refresher
description: Keeps installed agent skills up to date by themselves, with the program skill-refresher. Use when the user wants skills to update automatically, asks why a skill is old or whether it is updated, wants its new version now, wants to change, stop or take back its updates, or misses an edit in an updated skill. Not for writing, editing or finding skills, nor for installing one without updates.
---

# skill-refresher

Updates the skills in the user's home folder once a day, in all agent programs; not those of single projects. A new version waits 2 days.

- `skill-refresher status`: what is updated, from where, what waits, where edited files were moved
- `skill-refresher enable <skill>`: updates for an installed skill; `--all` for every one
- `skill-refresher enable <skill> --safe-days 0`: the new version now; afterwards `--safe-days 2` again. 0 to 30: another wait
- `skill-refresher install <address>`: changes nothing, lists the programs here
- `skill-refresher install <address> Universal Claude Code`: installs a skill into these programs and updates it; `--for-all`: into every one
- `skill-refresher disable <skill>`, `skill-refresher disable --all`: no more updates; the skills stay
- `skill-refresher uninstall`: deletes the program; the skills stay

Rules:

- Do only what was asked, for the skill that was named. Never type `skill-refresher` alone: it asks questions.
- The address is the page of the skill's folder on GitHub, GitLab or Codeberg. Never guess it; `status` shows it for an installed skill.
- If the list of programs says "will replace", the user has another skill there. Ask before you go on.
- If the program refuses, or names several sources, tell the user and let them decide. Do not push, commit, stash or delete their work.
- Tell the user what the answer says was left alone, moved ("Now in …", until the system clears it) or is waiting. If "To take that back" stands there, that command undoes a wrong address.

Name not known: `~/.local/bin/skill-refresher`, in PowerShell `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd"`. Not there either: these bring the
program along, with what is to be done at the end.

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```
