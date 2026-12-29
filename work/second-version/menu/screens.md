# The screens of 0.6.0

Printed by `python -X utf8 tests/test.py --show dialogu instal` on Windows, in a window of 300 columns; whatever was not answered got Esc. In a narrower
one the lines end between words. Addresses of the stand-in and paths of the made-up home are put right. While it is busy, a moving line such as
`/ demo: looking for where to update it from` stands where the next lines come.

## one skill, for the first time

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 1

Where to update demo from?
  -1) Back (or Esc)
   1) GitHub: maker/skills   102,078 installs, 5 stars, since 2026-Sep: the first to publish this version, and has had the skill the longest
   2) GitHub: copy/cat       43 installs, 70,000 stars, since 2026-Sep
Or paste the address of the skill's page.
> 1

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 2
Done. Automatic updates are on: demo. The latest version is installed.
In a new terminal window this program is called by its name: skill-refresher

Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?
   1) Yes
   2) No
> 2

Installed skills found:
  -1) Exit (or Esc)
   1) demo   kept up to date from GitHub: maker/skills
   2) noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## a recorded source

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo   kept up to date from GitHub: maker/skills
   2) noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 2

noted will be kept up to date from GitHub: maker/noted

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 5
Done. Automatic updates are on: noted. The latest version is installed.

Installed skills found:
  -1) Exit (or Esc)
   1) demo    kept up to date from GitHub: maker/skills
   2) noted   kept up to date from GitHub: maker/noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## one that is on

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo    kept up to date from GitHub: maker/skills
   2) noted   kept up to date from GitHub: maker/noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 1

demo is kept up to date from GitHub: maker/skills
The latest version is installed. New versions wait 2 days.
  -1) Back (or Esc)
   1) Change how long they wait
   2) Turn automatic updates off
> 1

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 7
Done. New versions now wait 7 days: demo.

Installed skills found:
  -1) Exit (or Esc)
   1) demo    kept up to date from GitHub: maker/skills
   2) noted   kept up to date from GitHub: maker/noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 1

demo is kept up to date from GitHub: maker/skills
The latest version is installed. New versions wait 7 days.
  -1) Back (or Esc)
   1) Change how long they wait
   2) Turn automatic updates off
> 2

Done. Automatic updates are off: demo. The skill itself stays in its place.

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) noted   kept up to date from GitHub: maker/noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## GitHub asks to wait

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 1
GitHub asks to wait until 01:31: too many requests from this internet address.
Nothing was changed.

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) noted
   3) own
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## only similar

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) Choose all
Choose skills. If you need several, type the number of each.
> 1

These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one.
Where to update demo from?
  -1) Back (or Esc)
   1) GitHub: maker/skills   7 installs, 5 stars, since 2026-Sep
Or paste the address of the skill's page.
> 1

The copy in ~\.agents\skills\demo matches no version that GitHub: maker/skills has ever published.
Perhaps it is another skill of the same name, somebody has changed it by hand, or its author has uploaded the skill anew.
  -1) Back, change nothing (or Esc)
   1) Replace it with the published one and keep it up to date. Files of your own in the folder stay
> 

These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one.
Where to update demo from?
  -1) Back (or Esc)
   1) GitHub: maker/skills   7 installs, 5 stars, since 2026-Sep
Or paste the address of the skill's page.
> 

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## answers of every kind

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
> 
> demo
Type the numbers from the list.
> 3 5
There is no 5 in the list, so nothing was chosen. Type the numbers from the list.
> 0
There is no 0 in the list, so nothing was chosen. Type the numbers from the list.
> 1) and 03).

Turning automatic updates on: a1, demo.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> -1

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> 1-3

Turning automatic updates on: a1, demo.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> 2,2;1

Turning automatic updates on: a1, b2.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> -1
```

## help

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> ?

These are the skills that lie in the folders of your agent programs. Type the numbers of those that are to be kept up to date by themselves, or of those whose updates you want to change or turn off: for example 1 3.
Nothing changes on this computer until you have answered the questions that follow.

It is easier to leave this to an agent: install this program for it as a skill and say "turn on automatic updates of browser-use with skill-refresher". It will do everything for you.
  -1) Back to the question (or Esc)
   1) Install the program as a skill for agents
> 

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> 3

Where to update demo from?
  -1) Back (or Esc)
   1) GitHub: maker/skills   7 installs, 5 stars, since 2026-Sep: the first to publish this version, and has had the skill the longest
Or paste the address of the skill's page.
> ?

Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search

It is easier to leave this to an agent: install this program for it as a skill and say "turn on automatic updates of demo with skill-refresher". It will do everything for you.
  -1) Back to the question (or Esc)
   1) Install the program as a skill for agents
> 

Where to update demo from?
  -1) Back (or Esc)
   1) GitHub: maker/skills   7 installs, 5 stars, since 2026-Sep: the first to publish this version, and has had the skill the longest
Or paste the address of the skill's page.
> 

Installed skills found:
  -1) Exit (or Esc)
   1) a1
   2) b2
   3) demo
   4) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## no source, and wrong addresses

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) own
   3) Choose all
Choose skills. If you need several, type the number of each.
> 2

Where to update own from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
> ?

Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search

It is easier to leave this to an agent: install this program for it as a skill and say "turn on automatic updates of own with skill-refresher". It will do everything for you.
  -1) Back to the question (or Esc)
   1) Install the program as a skill for agents
> 

Where to update own from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
> https://github.com/no/such
The repository GitHub: no/such was not found, or it is closed. Check the address and paste it again. If you do not know it, type ?
> github.com/maker/skills
GitHub: maker/skills has no skill own. Paste another address. If you do not know it, type ?
> https://github.com/maker/skills/tree/main/skills
GitHub: maker/skills, folder skills, has no skill own. Paste another address. If you do not know it, type ?
> https://github.com/maker/skills/tree/main/skills/demo
GitHub: maker/skills, folder skills/demo, has no skill own. Paste another address. If you do not know it, type ?
> https://github.com/maker/skills/tree/dev/own
This address is of another branch or of one commit, and only the main branch, main, is followed. Paste another address. If you do not know it, type ?
> https://example.com/a/b
The address must be a page on github.com, gitlab.com or codeberg.org: https://example.com/a/b. If you do not know it, type ?
> own
Paste an address that begins with https://.
> 

Installed skills found:
  -1) Exit (or Esc)
   1) demo
   2) own
   3) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## a copy that is not like it

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) own
   2) Choose all
Choose skills. If you need several, type the number of each.
> 1

Where to update own from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
> https://github.com/maker/skills
Your copy is not from there, it will be replaced: GitHub: maker/skills, folder x/own

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 

Where to update own from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
> https://github.com/maker/skills
Your copy is not from there, it will be replaced: GitHub: maker/skills, folder x/own

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 

Where to update own from? It was not found.
  -1) Back (or Esc)
Paste the address of the skill's page. If you do not know it, type ?
> 

Installed skills found:
  -1) Exit (or Esc)
   1) own
   2) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## several at once

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) cloned
   2) demo
   3) lost
   4) own
   5) second   kept up to date from GitHub: maker/skills
   6) zz
   7) Choose all
Choose skills. If you need several, type the number of each.
> 2 5 3 4

Chosen skills: demo, lost, own, second. What to do with them?
  -1) Back (or Esc)
   1) Turn automatic updates on
   2) Turn automatic updates off
> 1

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 4

demo     kept up to date from GitHub: maker/skills

Where to update lost from? It was not found.
  -1) Back to the list of skills (or Esc)
   1) Skip this skill
Or paste the address of the skill's page. If you do not know it, type ?
> 1

Where to update own from? It was not found.
  -1) Back to the list of skills (or Esc)
   1) Skip this skill
Or paste the address of the skill's page. If you do not know it, type ?
> https://github.com/maker/skills
GitHub: maker/skills has no skill own. Paste another address. If you do not know it, type ?
> 1
Done. Automatic updates are on: demo, second.

Installed skills found:
  -1) Exit (or Esc)
   1) cloned
   2) demo     kept up to date from GitHub: maker/skills
   3) lost
   4) own
   5) second   kept up to date from GitHub: maker/skills
   6) zz
   7) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## choose all

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) cloned
   2) demo
   3) lost
   4) own
   5) second
   6) zz
   7) Choose all
Choose skills. If you need several, type the number of each.
> 7

Turning automatic updates on: cloned, demo, lost, own, second, zz.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 2

demo     kept up to date from GitHub: maker/skills
second   kept up to date from GitHub: maker/skills
It was not found where these come from, so they were left out: cloned, lost, own, zz. To turn one on, choose it by its number.
Done. Automatic updates are on: demo, second.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?
   1) Yes
   2) No
> 

Installed skills found:
  -1) Exit (or Esc)
   1) cloned
   2) demo     kept up to date from GitHub: maker/skills
   3) lost
   4) own
   5) second   kept up to date from GitHub: maker/skills
   6) zz
   7) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## the limit of GitHub in the middle

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) s0
   2) s1
   3) s2
   4) s3
   5) s4
   6) s5
   7) Choose all
Choose skills. If you need several, type the number of each.
> 7

Turning automatic updates on: s0, s1, s2, s3, s4, s5.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 2

s0   kept up to date from GitHub: maker/s0
s1   kept up to date from GitHub: maker/s1
s2   kept up to date from GitHub: maker/s2
s3   kept up to date from GitHub: maker/s3
GitHub asks to wait until 01:38: too many requests from this internet address.
Automatic updates are on: s0, s1, s2, s3. Choose the rest again after 01:38: the program will go on from the same place.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?
   1) Yes
   2) No
> 

Installed skills found:
  -1) Exit (or Esc)
   1) s0   kept up to date from GitHub: maker/s0
   2) s1   kept up to date from GitHub: maker/s1
   3) s2   kept up to date from GitHub: maker/s2
   4) s3   kept up to date from GitHub: maker/s3
   5) s4
   6) s5
   7) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## choose all, with sources of every kind

```
skill-refresher 0.6.0

Installed skills found:
  -1) Exit (or Esc)
   1) alpha
   2) beta
   3) gone
   4) mine
   5) site
   6) unsure
   7) Choose all
Choose skills. If you need several, type the number of each.
> 7

Turning automatic updates on: alpha, beta, gone, mine, site, unsure.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 2

beta     kept up to date from GitHub: maker/both
alpha    kept up to date from GitHub: maker/both
gone: GitHub: maker/gone had it, but has no such skill now. Your copy stays as it is.
site: it was installed from https://x.dev/docs, which is not on GitHub, GitLab or Codeberg, so it cannot be kept up to date.

All of these have published this very version, but it is not certain which of them is the author.
Where to update unsure from?
  -1) Back to the list of skills (or Esc)
   1) GitHub: twin0/skills   9 installs, 5 stars, since 2026-Sep
   2) GitHub: twin1/skills   9 installs, 5 stars, since 2026-Sep
   3) Skip this skill
Or paste the address of the skill's page.
> 1
unsure   kept up to date from GitHub: twin0/skills
It was not found where this one comes from, so it was left out: mine. To turn it on, choose it by its number.
Done. Automatic updates are on: beta, alpha, unsure.

Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?
   1) Yes
   2) No
> 

Installed skills found:
  -1) Exit (or Esc)
   1) alpha    kept up to date from GitHub: maker/both
   2) beta     kept up to date from GitHub: maker/both
   3) gone
   4) mine
   5) site
   6) unsure   kept up to date from GitHub: twin0/skills
   7) Choose all
Choose skills. If you need several, type the number of each.
> 
```

## more than twenty

```
skill-refresher 0.6.0

Installed skills: 21, of them kept up to date: 0.
  -1) Exit (or Esc)
   1) Show all skills, to choose among them
   2) Turn automatic updates on for all skills
> 1

Installed skills found:
  -1) Back (or Esc)
   1) demo
   2) s01
   3) s02
   4) s03
   5) s04
   6) s05
   7) s06
   8) s07
   9) s08
  10) s09
  11) s10
  12) s11
  13) s12
  14) s13
  15) s14
  16) s15
  17) s16
  18) s17
  19) s18
  20) s19
  21) s20
  22) Choose all
Choose skills. If you need several, type the number of each.
> 

Installed skills: 21, of them kept up to date: 0.
  -1) Exit (or Esc)
   1) Show all skills, to choose among them
   2) Turn automatic updates on for all skills
> 3
There is no 3 in the list, so nothing was chosen. Type a number from the list.
> 1

Installed skills found:
  -1) Back (or Esc)
   1) demo
   2) s01
   3) s02
   4) s03
   5) s04
   6) s05
   7) s06
   8) s07
   9) s08
  10) s09
  11) s10
  12) s11
  13) s12
  14) s13
  15) s14
  16) s15
  17) s16
  18) s17
  19) s18
  20) s19
  21) s20
  22) Choose all
Choose skills. If you need several, type the number of each.
> 22

Turning automatic updates on: demo, s01, s02, s03, s04, s05, s06, s07, s08, s09, s10, s11, s12, s13, s14, s15, s16, s17, s18, s19, s20.
New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> 

Installed skills found:
  -1) Back (or Esc)
   1) demo
   2) s01
   3) s02
   4) s03
   5) s04
   6) s05
   7) s06
   8) s07
   9) s08
  10) s09
  11) s10
  12) s11
  13) s12
  14) s13
  15) s14
  16) s15
  17) s16
  18) s17
  19) s18
  20) s19
  21) s20
  22) Choose all
Choose skills. If you need several, type the number of each.
> -1

Installed skills: 21, of them kept up to date: 0.
  -1) Exit (or Esc)
   1) Show all skills, to choose among them
   2) Turn automatic updates on for all skills
> 2

New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.
  -1) Back (or Esc)
We recommend 2 days. How many days to wait? From 0 to 30
> -1

Installed skills: 21, of them kept up to date: 0.
  -1) Exit (or Esc)
   1) Show all skills, to choose among them
   2) Turn automatic updates on for all skills
> 
```

## install without a terminal

```
skill-refresher: where to install demo? Name the programs in the command, or start it in a terminal. On this computer there are:
  Universal     the folder ~\.agents\skills: Codex, Cline and dozens of other programs read it
  Claude Code
  Antigravity
  LM Studio
  Trae
For example: powershell -c "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/maker/skills/tree/main/skills/demo Universal Antigravity LM Studio"
To install it into all of them write --all in place of the names. Nothing was changed.
```

## install from another source

```
Done. demo is installed: Trae, Universal, Claude Code. It will update itself from now on.
Until now it was kept up to date from GitHub: maker/skills. To take that back, in its latest version: skill-refresher add https://github.com/maker/skills/tree/HEAD/skills/demo
In ~\.claude\skills\demo, but not in this version: mine.txt. Perhaps left over from an older one, perhaps something that you or the skill have saved there: delete only what you know to be left over.
Left alone: ~\.lmstudio\skills\demo, another skill of the same name or one changed by hand.
To see how it goes: skill-refresher status
```

## install

```
Where to install demo?
  -1) Exit (or Esc)
   1) Universal   the folder ~\.agents\skills: Codex, Cline and dozens of other programs read it
   2) Claude Code
   3) LM Studio
   4) Choose all
Type the number of each program to install it into.
The same without questions: powershell -c "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1))) install https://github.com/maker/skills/tree/main/skills/demo Universal LM Studio --safe-days 4"
> 1, 2
Done. demo is installed: Universal, Claude Code. It will update itself from now on.
In a new terminal window this program is called by its name: skill-refresher
```

## install over another skill

```
Where to install demo?
  -1) Exit (or Esc)
   1) Universal   the folder ~\.agents\skills: Codex, Cline and dozens of other programs read it
   2) Claude Code
   3) LM Studio
   4) Choose all
Type the number of each program to install it into.
The same without questions: skill-refresher install https://github.com/maker/skills/tree/main/skills/demo Universal LM Studio
> 3
Done. demo is installed: LM Studio. It will update itself from now on.
What was there before was another skill of the same name, or one changed by hand: ~\.lmstudio\skills\demo.
```

## --help

```
skill-refresher 0.6.0 keeps the skills of AI agents up to date, in the background.

  skill-refresher                                asks what to do: for people, in a terminal
  skill-refresher add <skill>                    keeps an installed skill up to date from now on
  skill-refresher add-all                        the same for every installed skill
  skill-refresher install <address> <programs>   installs a new skill into these programs, keeps it up to date
  skill-refresher status                         what is kept up to date and from where, what waits or failed
  skill-refresher remove <skill>                 turns the updates of a skill off; the skill stays
  skill-refresher remove-all                     the same for all skills; this program stays
  skill-refresher uninstall                      turns all updates off and deletes this program
  skill-refresher --version                      the version of this program

  <skill>                                        the name of its folder; with add its address will do too
  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg
  <programs>                                     their names, for example Universal Antigravity LM Studio;
                                                 Universal is the folder that most programs read. Without any,
                                                 install asks, or lists those found here
  --all                                          with install: all programs found here
  --safe-days N                                  with install, add, add-all: how many days a new version waits,
                                                 from 0 to 30; without it 2
```
