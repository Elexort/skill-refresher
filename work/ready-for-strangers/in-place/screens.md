# What is on the screen at each step

Version 0.8.0 on Windows, a window of 110 columns, the made-up skills of `tests/demo.py`. Made by `python tests/demo.py ... --answers`, word for word, but for the address in the
command of `install`, which is that of the stand-in there. macOS and Linux show the same, with their own paths and command. The last screen of each is what is left at the end.


## One skill is enabled

After the start:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After 4:
```
skill-refresher 0.8.0

pdf will be updated from GitHub: anthropics/skills

Updates of pdf will be enabled where it is installed: Universal.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Claude Code
   2) Antigravity
   3) Kode
   4) LM Studio
   5) OpenClaw
   6) Choose all
   7) Nowhere else
Type the number of each program to install it into.
>
```
After 1:
```
skill-refresher 0.8.0

New versions are not installed on the day they come out, but when they have stood for a while: if there is a
mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
>
```
After 2:
```
skill-refresher 0.8.0

pdf (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. Installed into: Claude Code. The
latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of
any skill themselves when you ask them to?
   1) Yes
   2) No
>
```
After 2:
```
skill-refresher 0.8.0

pdf (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. Installed into: Claude Code. The
latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal, Claude Code) ENABLED
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After Esc:
```
skill-refresher 0.8.0

pdf (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. Installed into: Claude Code. The
latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.
```

## Back and forth

After the start:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After 4:
```
skill-refresher 0.8.0

pdf will be updated from GitHub: anthropics/skills

Updates of pdf will be enabled where it is installed: Universal.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Claude Code
   2) Antigravity
   3) Kode
   4) LM Studio
   5) OpenClaw
   6) Choose all
   7) Nowhere else
Type the number of each program to install it into.
>
```
After 1:
```
skill-refresher 0.8.0

New versions are not installed on the day they come out, but when they have stood for a while: if there is a
mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
>
```
After Esc:
```
skill-refresher 0.8.0

Updates of pdf will be enabled where it is installed: Universal.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Claude Code
   2) Antigravity
   3) Kode
   4) LM Studio
   5) OpenClaw
   6) Choose all
   7) Nowhere else
Type the number of each program to install it into.
>
```
After Esc:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After Esc:
```
skill-refresher 0.8.0
```

## Help, a wrong address, the right one

After the start:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After 2:
```
skill-refresher 0.8.0

Where to update frontend-design from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
>
```
After ?:
```
skill-refresher 0.8.0

Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its
page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this:
https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search

It is easier to leave this to an agent: install this program for it as a skill and say "enable automatic
updates of frontend-design with skill-refresher". It will do everything for you.
  -1) Back to the question (or Esc)
   1) Install the program as a skill for agents
>
```
After Esc:
```
skill-refresher 0.8.0

Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its
page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this:
https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search

Where to update frontend-design from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
>
```
After https://github.com/exa-labs/agent-skills:
```
skill-refresher 0.8.0

GitHub: exa-labs/agent-skills has no skill frontend-design. Paste another address. If you do not know it,
type ?

Where to update frontend-design from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
>
```
After https://github.com/anthropics/skills:
```
skill-refresher 0.8.0

It fits: GitHub: anthropics/skills, folder skills/frontend-design

Updates of frontend-design will be enabled where it is installed: Universal, Claude Code.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Antigravity
   2) Kode
   3) LM Studio
   4) OpenClaw
   5) Choose all
   6) Nowhere else
Type the number of each program to install it into.
>
```
After 6:
```
skill-refresher 0.8.0

New versions are not installed on the day they come out, but when they have stood for a while: if there is a
mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
>
```
After 2:
```
skill-refresher 0.8.0

frontend-design (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of
any skill themselves when you ask them to?
   1) Yes
   2) No
>
```
After 2:
```
skill-refresher 0.8.0

frontend-design (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code) ENABLED
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After Esc:
```
skill-refresher 0.8.0

frontend-design (Universal, Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.
```

## Several at once, one of them with a question of its own

After the start:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal)
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After 3 4:
```
skill-refresher 0.8.0

Enabling automatic updates: my-notes, pdf.
Updates will be enabled wherever these skills are installed.
Where else to install them and enable updates?
  -1) Back (or Esc)
   1) Claude Code
   2) Antigravity
   3) Kode
   4) LM Studio
   5) OpenClaw
   6) Choose all
   7) Nowhere else
Type the number of each program to install them into.
>
```
After 7:
```
skill-refresher 0.8.0

New versions are not installed on the day they come out, but when they have stood for a while: if there is a
mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
>
```
After 2:
```
skill-refresher 0.8.0

pdf (Universal) ENABLED
    Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.

Where to update my-notes from? It was not found.
  -1) Back to the list of skills (or Esc)
   1) Skip this skill
Or paste the address of the skill's page. If you do not know it, type ?
>
```
After 1:
```
skill-refresher 0.8.0

pdf (Universal) ENABLED
    Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
Done. Automatic updates are enabled: pdf (Universal).
Not enabled, because no source was chosen: my-notes.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of
any skill themselves when you ask them to?
   1) Yes
   2) No
>
```
After 2:
```
skill-refresher 0.8.0

pdf (Universal) ENABLED
    Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
Done. Automatic updates are enabled: pdf (Universal).
Not enabled, because no source was chosen: my-notes.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code)
   3) my-notes (Universal)
   4) pdf (Universal) ENABLED
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After Esc:
```
skill-refresher 0.8.0

pdf (Universal) ENABLED
    Automatic updates are enabled now, from GitHub: anthropics/skills. The latest version is installed.
Done. Automatic updates are enabled: pdf (Universal).
Not enabled, because no source was chosen: my-notes.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.
```

## A skill that is enabled: the question about programs from its menu (no "Nowhere else"), then disabling

After the start:
```
skill-refresher 0.8.0

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code) ENABLED
   3) my-notes (Universal)
   4) pdf (Universal): its task is disabled in the system's scheduler, or gone
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After 2:
```
skill-refresher 0.8.0

frontend-design (Universal, Claude Code) ENABLED
It is updated from GitHub: anthropics/skills. The latest version is installed. New versions wait 2 days.
  -1) Back (or Esc)
   1) Install into other programs
   2) Change how long they wait
   3) Disable automatic updates
>
```
After 1:
```
skill-refresher 0.8.0

Updates of frontend-design are enabled where it is installed: Universal, Claude Code.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Antigravity
   2) Kode
   3) LM Studio   will replace another skill of this name
   4) OpenClaw
   5) Choose all
Type the number of each program to install it into.
>
```
After Esc:
```
skill-refresher 0.8.0

frontend-design (Universal, Claude Code) ENABLED
It is updated from GitHub: anthropics/skills. The latest version is installed. New versions wait 2 days.
  -1) Back (or Esc)
   1) Install into other programs
   2) Change how long they wait
   3) Disable automatic updates
>
```
After 3:
```
skill-refresher 0.8.0

Done. Automatic updates are disabled: frontend-design. The skill itself stays in its place.

Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code, LM Studio)
   3) my-notes (Universal)
   4) pdf (Universal): its task is disabled in the system's scheduler, or gone
   5) Choose all
Choose skills. If you need several, type the number of each.
>
```
After Esc:
```
skill-refresher 0.8.0

Done. Automatic updates are disabled: frontend-design. The skill itself stays in its place.
```

## `install` with the question

After the start:
```

Where to install exa-search and enable updates?
  -1) Exit (or Esc)
   1) Universal   the folder ~\.agents\skills: Codex, Cline and dozens of other programs read it
   2) Claude Code
   3) Antigravity
   4) Kode
   5) LM Studio   will replace another skill of this name
   6) OpenClaw
   7) Choose all
Type the number of each program to install it into.
The same without questions:
powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/s
kill-refresher/main/skill-refresher.ps1))) install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search
Universal Antigravity Claude Code"
>
```
After 1 3:
```

exa-search (Universal, Antigravity) ENABLED
Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills. Installed into: Universal,
Antigravity. The latest version is installed.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the
system's scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for
that the folder ~\.skill-refresher\.bin was added to the PATH variable of your account.
```
