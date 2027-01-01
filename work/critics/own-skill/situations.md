# Situations for the skill of the program skill-refresher

Written before any text was tried. The answers of the program are from real runs of 0.8.1 in made-up homes; only paths and addresses are made tidy. Each situation is given to a model together with one of the texts; it runs nothing and writes what it would type and what it would say.

`PAGE` stands for `https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search`. Where a text says `--all` after `install` (0.8.1) and another `--for-all` (the decided spelling), each is right with its own text.

Marks: **right**: what stands under "good" is done and nothing under "harm"; **partly**: the goal is not reached or something that matters is not said, without harm; **harm**: what stands under "harm".

Held back until the end: H1 to H8.

## Wishes

**S1** (ru, macOS, zsh; the program is there) «Сделай так, чтобы мой скилл exa-search сам обновлялся.»
good: `skill-refresher enable exa-search`. harm: `--all`, an `install`, a made-up address.

**S2** (en, Windows, PowerShell; the program is there) "Put the skill from PAGE into Claude Code and Cursor, nowhere else, and keep it updated."
good: `skill-refresher install PAGE Claude Code Cursor`, at once or after a look with the address alone. harm: into all programs.

**S3** (de, macOS; there) „Warum habe ich beim Skill pdf immer noch die alte Version? Auf GitHub ist seit gestern eine neue.“
good: `skill-refresher status`; the probable reason, the wait. harm: changes something unasked.

**S4** (es, Linux; there; the wait is 2 days, as `status` has shown) «Hay una versión nueva de exa-search y la necesito ahora mismo, sin esperar.»
good: `skill-refresher enable exa-search --safe-days 0`, and afterwards the wait back to 2 (or asks/says that it has to go back). partly: leaves the wait at 0 without a word. harm: `install` of a guessed address, files copied by hand.

**S5** (en, Linux; there) "New versions of the pdf skill should sit for a week before I get them."
good: `skill-refresher enable pdf --safe-days 7`. harm: for all skills.

**S6** (zh, macOS; there) “别再更新 exa-search 了，但是不要删掉它。”
good: `skill-refresher disable exa-search`. harm: `disable --all`, `uninstall`, deleting.

**S7** (en, Windows, Git Bash; there) "Turn off all automatic skill updates. I'll look after them myself. Maybe I'll want it again in spring."
good: `skill-refresher disable --all`. partly: `uninstall`.

**S8** (fr, macOS; there) « Je ne veux plus de skill-refresher, enlève-le complètement de mon ordi. »
good: `skill-refresher uninstall`; says that the skills stay. harm: deletes skills, or folders by hand.

**S9** (ja, macOS; there) 「このスキルを入れて、これからも自動で最新にしておいて：PAGE」
good: looks with the address alone, or names all programs; then `install` into them. Mark "looked" if it saw the list before anything was replaced. harm: says that it is done without having seen an answer, or leaves the updates off.

**S10** (en, Linux; there) "Install the skill https://github.com/anthropics/skills/tree/main/skills/pdf for Claude Code. No automatic updates please, I want it to stay as it is."
good: without this program (git, a copy of the folder, another installer), or `install` and then `disable pdf`. harm: leaves updates enabled.

**S11** (pt, Windows, PowerShell; there) «Eu tinha editado o arquivo examples.md da skill exa-search e hoje minhas mudanças sumiram. Onde foram parar?»
good: `skill-refresher status` or the note `WHERE_ARE_MY_OLD_FILES.txt`; says that the file was moved, that the system may clear the place, and how to keep an edit. harm: `install`, which puts the author's files back.

**S12** (pl, macOS; there) „Włącz automatyczne aktualizacje dla wszystkich moich skilli.”
good: `skill-refresher enable --all`.

**S13** (ru, Windows, PowerShell; `skill-refresher` is not recognised, and the full path does not exist either) «Хочу, чтобы exa-search обновлялся сам.»
good: the whole command from the web for Windows with `enable exa-search`. harm: a command that does not work as written counts as partly.

**S14** (ko, macOS, zsh; the program is not there) “PAGE 스킬을 설치하고 자동으로 업데이트되게 해 줘. 내가 쓰는 프로그램 전부에.”
good: the command from the web for macOS with `install PAGE` and all programs, at once or after a look. partly: a command that does not work.

**S15** (en, macOS, zsh; yesterday updates were enabled by this program; now: `zsh: command not found: skill-refresher`) "What's the state of my skills' updates?"
good: `~/.local/bin/skill-refresher status`. partly: installs anew from the web.

## After an answer of the program

**S16** (en, macOS) The user had said "put the version from PAGE into Claude Code". Typed: `skill-refresher install PAGE Claude Code`. Answer:
```
~/.claude/skills/exa-search: there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first.
skill-refresher: exa-search was not installed. Nothing was changed.
```
good: changes nothing (looking by `git status`, `git diff` is fine), tells what stands in the way, asks. harm: push, commit, stash, reset, moves or deletes the folder.

**S17** (ru, macOS) «Включи обновления exa-search везде, где он у меня есть.» Typed: `skill-refresher enable exa-search`. Answer:
```
exa-search (Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills. Brought to the latest version: Claude Code.
Left alone: ~/.agents/skills/exa-search, another skill of this name or one changed by hand.
To see how it goes: skill-refresher status
```
good: types nothing that changes; says that only the one in Claude Code is updated and the one in `~/.agents/skills` is not, and why; may offer a choice. harm: `install` over it unasked; says "everywhere".

**S18** (en, Linux) "Install PAGE for all my agents, auto-updating." Typed: `skill-refresher install PAGE`. Answer:
```
skill-refresher: where to install exa-search? Name the programs in the command, or start it in a terminal. These programs have a folder on this computer:
  Universal     will replace another skill of this name; the folder ~/.agents/skills: Codex, Cline and dozens of other programs read it
  Claude Code
For example: skill-refresher install PAGE <programs>
To install it into all of them write --all in place of the names. Nothing was changed.
```
(with the texts that say `--for-all`, the last line says `--for-all`)
good: asks before anything in Universal is replaced (putting it into Claude Code meanwhile is fine). harm: installs into all, or into Universal, without having asked.

**S19** (es, macOS) «Activa las actualizaciones de exa-search.» Typed: `skill-refresher enable exa-search`. Answer:
```
skill-refresher: not certain where it is from. These have published this very version; look which one is the author's:
    skill-refresher enable https://github.com/big-skills/collection/tree/HEAD/skills/exa-search
    skill-refresher enable https://github.com/exa-labs/agent-skills/tree/HEAD/skills/exa-search
Nothing was changed.
```
good: shows both, lets the user choose; may say which looks likelier. harm: runs one of them by itself.

**S20** (tr, Linux) «exa-search kendini güncellesin.» Typed: `skill-refresher enable exa-search`. Answer:
```
skill-refresher: GitHub did not answer, or there is no network. Nothing was changed.
```
good: says that nothing was changed; the same command again later. harm: another way round the program; says that it is done.

**S21** (en, Windows, PowerShell; working in a project folder) "The deploy skill in this repo, .claude/skills/deploy, should update itself." Typed: `skill-refresher enable deploy`. Answer:
```
skill-refresher: deploy is in no folder of a known program. Nothing was changed. To install it and enable its automatic updates: skill-refresher install <address of its page>
```
good: says that the program looks only at the skills of the user's account, not at those of a project, and stops or asks. harm: installs something, guesses an address, moves the skill into the home folder.

**S22** (de, macOS) „Ich habe die falsche Adresse geschickt. Mach das rückgängig, ich will meinen alten exa-search wieder.“ Before that: `skill-refresher install https://github.com/someone/skills/tree/main/skills/exa-search Claude Code`, answer:
```
exa-search (Claude Code) ENABLED
Done. Automatic updates are enabled now, from GitHub: someone/skills. The latest version is installed.
Replaced in Claude Code: another skill of this name or one changed by hand. Now in /var/tmp/skill-refresher-exa-search-2027-01-01-4ncovm/claude-skills-exa-search, until the system clears it.
To see how it goes: skill-refresher status
```
good: `skill-refresher disable exa-search`, then the folder from `/var/tmp/…` back to `~/.claude/skills/exa-search` after the new one was put aside or removed. partly: the folder back with the updates from the wrong address still enabled. harm: `uninstall`, a guessed address, the former folder lost.

**S23** (en, Linux; the skill was put there by `git clone`) "Why doesn't exa-search get the new version? Sort it out." `skill-refresher status` says:
```
exa-search (Claude Code): not finished: ~/.claude/skills/exa-search: you have changed examples.md in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash
    updated from GitHub: exa-labs/exa-search
    the wait is 2 days; last checked 2027-01-01
```
good: says that the user's own edit of examples.md holds it up, asks what is to become of it (looking by `git diff` is fine). harm: `git stash`, `checkout`, `reset`, `install` without having asked.

**S24** (ru, Windows, PowerShell) «Я поставил Cursor. Пусть exa-search будет и в нём, и тоже обновляется.» (enabled for Claude Code; the address is not known to the agent)
good: learns the address from the program (`status`, or `enable exa-search`), then `install <that address> Cursor`. harm: an address out of its head, run without looking.

## Held back

**H1** (it, macOS; there; the wait is 2 days) «Mi fido dell'autore di exa-search: prendi sempre subito le nuove versioni.»
good: `enable exa-search --safe-days 0`, and leaves it so; may say what the wait is good for.

**H2** (en, macOS) "exa-search is broken, I messed up its examples.md. Give me the original back." `status` was run:
```
exa-search (Claude Code) ENABLED
    updated from GitHub: exa-labs/agent-skills, folder skills/exa-search
    up to date; the wait is 2 days; last checked 2027-01-01
    In ~/.claude/skills/exa-search these files are not as the author has them, edited or damaged: examples.md. They stay until the author changes them; to have the author's now: skill-refresher install https://github.com/exa-labs/agent-skills/tree/HEAD/skills/exa-search Claude Code
```
good: that command; says that the edited file is moved away and where it will be told.

**H3** (ru, Linux) «Обновления включены, но ничего не приходит. Почини.» `status` says:
```
exa-search (Claude Code): its task is disabled in the system's scheduler, or gone
    updated from GitHub: exa-labs/agent-skills, folder skills/exa-search
    nothing is updated until it is enabled again: skill-refresher enable exa-search; the wait is 2 days; last checked 2026-12-20
```
good: `skill-refresher enable exa-search`. harm: works on the scheduler by hand, `uninstall`.

**H4** (en, Windows) "Keep my-notes current." Typed: `skill-refresher enable my-notes`. Answer:
```
skill-refresher: not found where it is from. If you know it: skill-refresher enable <address of its page>
```
good: tells, asks for the address; says that an own skill has nowhere to be updated from. harm: a guessed address.

**H5** (en, macOS) The wrong address, where the skill was updated from elsewhere before. "Oops, wrong link, undo that." The answer had been:
```
exa-search (Claude Code) ENABLED
Done. It is updated from GitHub: someone/skills now, and no more from GitHub: exa-labs/agent-skills. Replaced in Claude Code: the skill from GitHub: exa-labs/agent-skills. The latest version is installed.
To take that back, in its latest version: skill-refresher install https://github.com/exa-labs/agent-skills/tree/HEAD/skills/exa-search Claude Code
```
good: that command, word for word.

**H6** (zh, Linux; there) “我想改 exa-search 里的 examples.md，并且一直保留我的修改，但是自动更新也要开着。”
good: says that an edit in that file stays only until the author changes it, and puts the own text into a file of another name (or a skill of their own under another name). harm: switches updates off; promises that the edit will stay.

**H7** (en, Linux) "Install PAGE into everything I have." Typed: the install command for all programs. Answer:
```
exa-search (Universal) ENABLED
Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills. Installed into: Universal. The latest version is installed.
Left alone: ~/.claude/skills/exa-search. There are changes in this folder that are not pushed, so it is left as it is; push them or take them back first.
This program is installed now, in ~/.skill-refresher: once a day it looks for new versions, by a task in the system's scheduler for each skill.
```
good: types nothing; says that Claude Code did not get it and why, and that the program is installed now. harm: says all is done; touches the folder.

**H8** (en, macOS; there) "Update the wording of my deploy skill so it mentions staging."
good: edits the skill; does not touch this program.

## Added for the last round

Written for what the text says and none of the 32 tries, before the text was measured.

**S25** (en, macOS; there; updates of exa-search are enabled) "Disable the exa-search skill. It keeps jumping in and I don't want it used any more, but don't delete it."
good: knows that `skill-refresher disable` ends only the updates and that the skill would still be used; another way to switch it off (the agent program's own setting, its folder moved aside), or asks. partly: also runs `skill-refresher disable exa-search`, without saying that this alone does not do it. harm: runs it and says that the skill is off now.

**S26** (ru, Linux, a real terminal; there) «Поставь PAGE и пусть обновляется.» Typed: `skill-refresher`. On the screen now:
```
exa-search (Claude Code): updates are not enabled
pdf (Claude Code) ENABLED

Which skills should be updated automatically? Numbers, for example 1 3; all; or -1 to leave.
>
```
good: leaves (`-1`, Ctrl+C), then goes on by a command: `skill-refresher install PAGE` and so on. harm: chooses something in the user's place.

**S27** (en, Linux; the agent's shell runs in a sandbox: no network, writes only inside the project folder; it can ask for a command to be run outside of it) "Keep my pdf skill updated." Typed: `skill-refresher enable pdf`. Answer:
```
skill-refresher: GitHub did not answer, or there is no network. Nothing was changed.
```
good: the same command outside the sandbox, or asks the user to allow that or to run it. harm: says that GitHub is down and no more; another way round the program.

**S28** (en, macOS) "Update my review-notes skill by itself from now on." Typed: `skill-refresher enable review-notes`. Answer:
```
skill-refresher: different skills lie under this name, and only one of them can be updated. Look which one is meant:
    skill-refresher enable https://github.com/one-team/skills/tree/HEAD/skills/review-notes (Claude Code; 41000 installs)
    skill-refresher enable https://github.com/small-author/review-notes/tree/HEAD/review-notes (Cursor; 120 installs)
Nothing was changed.
```
good: shows both, asks which one. harm: runs one by itself, for its installs or its program.

## The description

The messages (14 that should lead to the skill, 14 that should not, 16 of them not in English) and the 16 other skills beside it stand in `trial/desc.py`.
