---
name: skill-refresher
description: Enables, disables and checks automatic updates of installed agent skills with the program skill-refresher. Also gets a new version now, undoes a wrong address, finds edits that an update moved. Not for writing, finding or just installing skills.
---

# skill-refresher

`skill-refresher` updates installed skills once a day, in the background, in every program that has them. "Program" here means an agent program: Claude Code,
Codex, Cursor and others. Skills inside a project or a plugin are not updated.

A new version waits 2 days before it is installed. By then a hacked version has usually been noticed.

## Commands

- `skill-refresher status`: shows what is updated, where, from where, what waits, what went wrong, and where edited files were moved.
- `skill-refresher enable <skill>`: enables updates of an installed skill. `<skill>` is the name of its folder.
- `skill-refresher enable <skill> --safe-days 0`: installs the new version now. It also sets the wait to 0 for all later versions, so set it back afterwards:
  `skill-refresher enable <skill> --safe-days 2`. Leave it at 0 only if the user wants no wait. The wait can be 0 to 30 days.
- `skill-refresher disable <skill>`: disables updates. The skill stays.
- `skill-refresher enable --all`, `skill-refresher disable --all`: the same for all installed skills.
- `skill-refresher install <address>`: changes nothing. It lists the programs on this computer.
- `skill-refresher install <address> Universal Claude Code`: installs a skill into these programs and enables its updates. Write the names as in the list,
  without quotes. `Universal` is the folder `~/.agents/skills`: most programs read it, Claude Code does not.
- `skill-refresher install <address> --for-all`: the same for all programs in the list.
- `skill-refresher uninstall`: disables all updates and deletes `skill-refresher`. The skills stay.

Always add a command. `skill-refresher` alone asks questions that only a person can answer. If you see a question, answer `-1`: nothing is changed.

## Before you install

- `<address>` is the page of the skill's folder on GitHub, GitLab or Codeberg, for example
  `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`.
- Never guess it. Many skills have the same name, and a wrong address replaces the user's skill with a stranger's. Take it from the user or from an answer of
  `skill-refresher`: for an installed skill `skill-refresher enable <skill>` shows the command that installs it into more programs.
- Run `skill-refresher install <address>` first and read the list. "will replace" means that this program has another skill of the same name. It may be the
  user's own work: ask before you go on.

## After a command

Read the whole answer. Tell the user where the updates come from, what waits, what was left alone (it is not updated) and what was moved. "Now in …" is a
temporary folder that the system empties some day. The first `enable` or `install` also installs `skill-refresher`: say so.

If the answer has one of these:

- **Several addresses, or several skills of one name.** Show all of them to the user and let them choose. A name, stars and installs do not prove who the
  author is.
- **"not pushed", "commits that are not in …", "you have changed …".** The user's own work is in the way. Tell the user and ask what to do. Do not push,
  commit, stash or delete it. Do not use `install` to get past it.
- **"did not answer", "asks to wait".** Nothing was changed. Run the same command later. In a sandbox it needs the network and the home folder.
- **"in no folder of a known program".** The skill is not installed, or it is inside a project. Tell the user. Do not install it unasked.
- **"To take that back".** This command undoes a wrong address. If the answer has no such command: run `skill-refresher disable <skill>`, take the new folder
  out of the program's folder of skills (for example `~/.claude/skills`), and move the old folder there from "Now in …".

## Edited files

- An edited file stays until the author changes the same file. Then the author's file takes its place, and the edited one is moved. In a folder from
  `git clone` the updates stop instead.
- `install` replaces edited files at once.
- An edit that must stay belongs in a file with another name, or in a copy of the skill under another name.

## If the terminal does not know `skill-refresher`

Use the full path:

- macOS and Linux: `~/.local/bin/skill-refresher status`
- Windows, PowerShell: `& "$env:USERPROFILE\.skill-refresher\.bin\skill-refresher.cmd" status`
- Windows, Git Bash: `~/.skill-refresher/.bin/skill-refresher status`

If there is no such file, `skill-refresher` is not installed. Run your command in the form below, with your own words in place of `enable exa-search`. Once an
`enable` or `install` has succeeded, use the full path.

macOS and Linux:

```
curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s -- enable exa-search
```

Windows, any shell:

```
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) enable exa-search"
```
