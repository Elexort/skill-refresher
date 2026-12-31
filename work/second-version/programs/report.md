# Report: one question about programs, `enable` and `disable`, programs by their folders, 0.7.0

Branch `dialogue`, commits `017a299` … `9156cd7`, not pushed. The brief is built whole, with everything that was added to it (different skills
under one name, what the commands do with an address, the end says outright what happened, the number). The format of the state is unchanged, no
command asks that did not before.

## For the lead to decide

1. **May a copy that nobody named skip the wait when the source changes?** (Older than this work; found by the reviewer.) A skill is enabled and lies in Universal.
   `install <address of another source> claude-code`: Claude Code gets the latest at once, that is the rule. If the new source had the version of the copy in
   Universal too (a fork; a second folder in the same repository; a move that the program does not know for one, as always where GitHub cuts the list of files
   short), that copy counts as one of the new source and is brought to the same version, however young. Where the author has only moved the
   folder, and the program sees it, the wait holds now, with the old address and with the new one.
   My advice: leave it. It is the rule for a skill that is not enabled yet, and one state cannot have two versions. The other way: with a change of source and
   copies from there that are not named, install the version that has waited.
2. **README, "In programs that you have not chosen, another skill of the name is left alone"** has an exception now: whoever chooses a program that reads the shared
   folder (Codex) has it replaced in Universal too, for that is where such a program gets the skill. The row and the answer say so. README does not. Nothing else in it is untrue.

## What was done

- `enable`/`disable` in place of `add`/`remove`, and this pair of words everywhere; a check in `tests/test.py` keeps the old words out of the scripts, README and the skill for agents.
- A program counts by the folder that holds its `skills`; the reason stands in `ARCHITECTURE.md`, "The programs".
- One row for a skill everywhere, one question about programs for the dialogue and for `install`, one place that makes the answer of every command (`what_happened`, `tell_it`).
- Several different skills under one name: the source of each is looked for, a person says which one is meant, `enable <skill>` refuses with the ready commands.
- `enable` replaces nothing, with an address either; `install` replaces only where it was told to. What served only the replacing by `enable` is gone from both scripts.
- `tests/demo.py` has all that the brief asks for; `docs/dialogue.md`, `docs/choice.md`, `docs/folders.md`, `docs/program.md`, `docs/testing.md`, `ARCHITECTURE.md` and the skill for agents say the new rules.

## How it was checked

| | on | result |
|---|---|---|
| The whole suite, Windows, PowerShell 5.1, `--together 4` | `9156cd7` | 1838 ok, 0 failed |
| The whole suite, WSL (dash) | `9156cd7` | 1847 ok, 0 failed |
| The whole suite, WSL, the sh of macOS (bash 3.2) | `9156cd7` | 1847 ok, 0 failed (no zsh and no fish there: skipped) |
| Chains `several`, `sources`, `lies`, `moved`, `broken-off` | `3d73be1` | 314, none odd |
| Chains `broken-off`, `broken-twice`, a random hundred (seed 31122200) | `9156cd7` | 120, 2 odd, known |
| Chains `broken-own`, `broken-person`, `person`, `hindered`, `lies-git`, `config` | `1bf33c5` | 862, 2 odd, known |
| Random hundreds, seeds 31121950 and 31122030 | `7c9b854`, `3d73be1` | 3 odd each, known |

Not run: a real macOS, `--real` on Windows (the developer's own installation), GitLab and Codeberg in the chains.

Chains that are odd, all of them so with the scripts of `788a138` too, from before this work: `clone: on, edit, new version, comes, withdrawn, comes`;
`clone: on, new version, comes, another branch, comes, withdrawn, comes`; an old edited copy beside a clone or a worktree of the skill (`its worktree, claude far behind edited:
on, install`), which goes file by file where the check expects it to go as a whole; `… install broken at N, other by address`: a refusal while another
source's skill is half installed ("in no folder", and the next daily run finishes it); an empty folder of the skill that is gone after a killed `install` and a `disable`; two
starts killed in a row, the second with another source: the exchange of the first is finished, then its files are replaced one by one, and the next start finishes that too; a refused `install`
after which the daily run puts in place what had been agreed to before.
In all of them nothing of the person's is lost.

## The review

By a separate agent, Opus, `high`, with the brief and the change alone; four looks, each over what the one before had led to. The first found 12 things, the
second 7, the third 6, the fourth 2. All were mended by their cause, each with a scenario that fails without it, except:

- `find_sources` / `Find-Source` too long: left as debt, see below; the reviewer agrees.
- Third look, 2: its false sentence is mended, the rest is question 1 above.
- Third look, 6: `install <address>` without programs for a skill that its author has deleted for good lists the programs first and refuses only afterwards. Small and rare; left.
- The fourth look asked for no further review of its two mends: each is one condition. After it I mended one more thing, found by a chain: "What had been broken off is finished" was said
  where the killed start had not changed anything yet.

Worth knowing of what it found: `install` passed the wait if the author had moved the folder since the last check; `enable` put another skill of the name that came
later into the same repository over the copy of the first; both were older than this work.

## Decided by me

- `status`, and `install` with programs named, are coloured in a terminal too.
- Universal is always offered by the question and by `install`; `enable` names it as lacking only if `~/.agents` is there.
- Several skills that are not enabled: "Enabling automatic updates: a, b." stands before the first question; there is no menu, as with one.
- A pasted address: one sentence, "It fits: …"; what is lost say the rows.
- The row of a program that reads the shared folder names what is lost there too: "will replace another skill of this name, in Universal too".
- A source that an installer has written down and that no copy is from is taken; "Where to install … ?" follows, and whoever goes back is asked for another source. With several different
  copies it is taken only if none of the others has a source.
- One of several skills whose source a person was asked for, and no copy is from there: its own question "Where to install … ?".
- A git folder with pushed commits of the person's own can be chosen: "will replace a git folder with commits of your own".
- `install` in a terminal, address of another source than the enabled one: "Until now … is updated from …. It can have one source only: where you do not replace it, it is not updated any more."
- `install` without programs and without a terminal, where every program has the skill: "There is no other program into which it could go. Nothing was changed. To enable its automatic updates: …".
- A copy whose source is only likely counts as a source of its own beside a certain one, unless it is a version of that one.
- `enable <address>` reads the name inside SKILL.md from the version of before the wait, no more from the latest.
- For one skill `enable` says the sentences of what happened; "Done. Automatic updates are enabled: a (…), b (…)." is the closing of many. "Enabled before" stands last.
- "Replaced in P" if ours came there, "Taken out of P" if nothing did.
- The command for the way back is left out where it would lead to somebody else, who has the repository's former name now.
- Another folder of the same repository is another source, unless the author has moved the skill to it.

**Known small limits.** A replacement that was agreed to and still waits is not in the row of `status`. A folder without `SKILL.md` is named by the question only. The order of the
copies decides which source covers another. A former copy in the second own folder of a program that reads the shared one is still updated there. "Left alone: ~/…" and "In ~/… these files …"
name folders, not programs. Folders of one skill that differ only in the case of a letter are shown apart on macOS. If the author moves and changes a skill in one commit and leaves
a SKILL.md in the old folder that only says so, older copies are not known as this one's (`docs/choice.md`).

## The tricky places

- `survey` and the agreement: `agree` is gone, so there is no second place that writes into `gives`. The rows are made by what `install` itself would do in all programs
  (`targets`, `survey`); after the choice the same runs once more for the chosen ones only (`into_wanted`), and that is what `enable_it` gets. If something else lies there by the
  time it is done, the state's records catch it, as with `install`.
- `fresh`: a chosen program gets the latest at once only if the skill was not enabled; "Nowhere else" and `enable` wait; an enabled skill never gets it (but see question 1).
- Enabled, every copy a clone, its first version still waiting, another program chosen: it is said that the skill comes there as soon as its version has waited.
- Edited copies, links, clones, folders without `SKILL.md` or that cannot be written to: as `install` does it, with scenarios for the dialogue.
- Ctrl+C and "back" in the new question leave nothing, nor does a break in the search or the download after it (scenarios).
- A name that stands for two folders is one row.

## What my text for `CHANGELOG.md` said and nothing else does

- `enable --all` ends as failed if one of the skills could not be enabled.
- "Last checked" is the day of the last check, even if nothing could be put in place that day.
- Windows: large files are compared fast and in little memory.
- If the updates of a git clone are disabled after an update of it was broken off, one is told that its files may be of two versions (`docs/folders.md` has a part of it).
- That `enable` names the programs without the skill stands in the skill for agents, not in README.

## Debt and what I came across

- `find_sources` (sh, 73 lines) and `Find-Source` (ps1, 60) gather the candidates and decide in one function; it hampers checking the rule of `docs/choice.md` by itself. Splitting off "one
  copy" and "the verdict" would do.
- `what_it_has`: if a file of an old version is known from the former source, or the latest version is younger than the wait, it may take the latest for the version that the folder has. Only the words of the
  answer went by it, and they do no longer; what is written over or moved away is asked file by file. Whoever builds on its answer should know.
- `docs/` and `ARCHITECTURE.md` are up to date; no further lines are proposed. `ARCHITECTURE.md` has some 196 lines, over the 150 of the common rules.
- Leftovers of killed test runs, not certainly mine and not touched: `D:\sr-sbml8_o9` (only a person may delete it); two keys `HKCU\Software\sr-test-*`; in Windows' Temp the folders
  `sr-bwq_pa39`, `sr-e7m7xr6l`, `sr-hajtg8t4`, `sr-sa779qzf`.
- What a killed start leaves in the folder for temporary files (its own `mktemp -d`) nobody clears but the system; the chains with breaks left some sixty such folders in WSL, now deleted.

## The screens

From `tests/demo.py` on Windows, word for word, but for the user's name in the paths of the temporary folder.

The list (without `--first`: one skill enabled, one whose task is disabled); ENABLED is green:

```
Installed skills found:
  -1) Exit (or Esc)
   1) exa-search (Universal, Claude Code, LM Studio, Cursor)
   2) frontend-design (Universal, Claude Code) ENABLED
   3) my-notes (Universal)
   4) pdf (Universal): its task is disabled in the system's scheduler, or gone
   5) Choose all
Choose skills. If you need several, type the number of each.
> 2
```

The question for one skill:

```
Updates of exa-search will be enabled where it is installed: Universal, Claude Code, Cursor.
Where else to install it and enable updates?
  -1) Back (or Esc)
   1) Antigravity
   2) Kode
   3) LM Studio   will replace another skill of this name
   4) OpenClaw
   5) Choose all
   6) Nowhere else
Type the number of each program to install it into.
> 3
```

The question for several:

```
Enabling automatic updates: exa-search, my-notes.
Updates will be enabled wherever these skills are installed.
Where else to install them and enable updates?
  -1) Back (or Esc)
   1) Claude Code   has 1 of 2
   2) Antigravity
   3) Kode
   4) LM Studio     has 1 of 2
   5) OpenClaw
   6) Choose all
   7) Nowhere else
Type the number of each program to install them into.
>
```

The menu of an enabled skill:

```
frontend-design (Universal, Claude Code) ENABLED
It is updated from GitHub: anthropics/skills. The latest version is installed. New versions wait 2 days.
  -1) Back (or Esc)
   1) Install into other programs
   2) Change how long they wait
   3) Disable automatic updates
>
```

The end (LM Studio was chosen, 2 days, at the very first start):

```
exa-search (Universal, Claude Code, LM Studio, Cursor) ENABLED
Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills. Brought to the latest version: Universal,
Claude Code, Cursor.
Replaced in LM Studio: another skill of this name or one changed by hand. Now in
%LOCALAPPDATA%\Temp\sr-1zhnu2nh\away1\skill-refresher-exa-search-2026-12-31-t4zfo2\lmstudio-skills-exa-search,
until the system clears it.
This program is installed now, in ~\.skill-refresher: once a day it looks for new versions, by a task in the system's
scheduler for each skill. In a new terminal window it is called by its name, skill-refresher: for that the folder
~\.skill-refresher\.bin was added to the PATH variable of your account.
```

`status`:

```
frontend-design (Universal, Claude Code) ENABLED
    updated from GitHub: anthropics/skills, folder skills/frontend-design
    up to date; the wait is 2 days; last checked 2026-12-31
    Left alone: ~\.lmstudio\skills\frontend-design, another skill of this name or one changed by hand.
pdf (Universal): its task is disabled in the system's scheduler, or gone
    updated from GitHub: anthropics/skills, folder skills/pdf
    nothing is updated until it is enabled again: '%LOCALAPPDATA%/Temp/sr-65si7tl1/home 1 & 50% it'\''s Дом/.skill-refresher/.bin/skill-refresher' enable pdf; the wait is 2 days; last checked 2026-12-31

skill-refresher 0.7.0
```

`enable exa-search` without a terminal:

```
exa-search (Universal, Claude Code, Cursor) ENABLED
Done. Automatic updates are enabled now, from GitHub: exa-labs/agent-skills. Brought to the latest version: Universal, Claude Code, Cursor.
Left alone: ~\.lmstudio\skills\exa-search, another skill of this name or one changed by hand.
These have a folder here, but not this skill: Antigravity, Kode, OpenClaw. Only if it is wanted there too: '%LOCALAPPDATA%/Temp/sr-iladm_il/home 1 & 50% it'\''s Дом/.skill-refresher/.bin/skill-refresher' install https://github.com/exa-labs/agent-skills/tree/HEAD/skills/exa-search Antigravity Kode OpenClaw
A copy that somebody puts into another program's folder is found at the next daily check, and updated from then on.
To see how it goes: '%LOCALAPPDATA%/Temp/sr-iladm_il/home 1 & 50% it'\''s Дом/.skill-refresher/.bin/skill-refresher' status
```
