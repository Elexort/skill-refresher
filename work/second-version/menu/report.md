# Report on 0.6.0 as a whole: the new dialogue, `install`, `--help`, the choice with silent sources

Branch `dialogue`. Both rounds of the brief are built in both scripts. The screens as printed: `screens.md`. To try by hand:
`python tests/demo.py`, with `--first`, `--many` or `--install` for the other screens.

## The second round

- **A, B**: as in the brief. Lines are broken in one place of each script (`show`, `Get-Broken`), only on a screen of more than 20 columns.
- **C**: every rule of the brief. The rule for a silence that comes later (list of pushes or files of a proved one on GitLab or Codeberg)
  came out simple and is applied. The log tells the winner's moment only to within a day; if a silent one was made within that day, the
  log is asked once more, about the birthday of the oldest silent one (`was_before`, `Test-Before`), with an hour to spare.
- **D**: `hidden` in `tests/names.py`. It found five names, none of them harmful at the moment; they have other names now. The suite also looks for a
  function that is there twice: that bit during this work.

## How it was checked

- The whole suite on the final scripts (d932dcf), no failure anywhere: Windows here 631 checks, WSL 601; GitHub's machines (run 52386080963) ubuntu 622, macos-15 623,
  macos-latest 628, windows 656. Skipped there: README's `install` command (see below), and on macos-15 one real request that GitHub's limit refused.
- After that only a test was added (80d1198): its scenario passes here on Windows and in WSL, 22 checks each. Without the hour's margin in `was_before` its first world fails (tried in the ps1).

- By hand, in the first round, in a console without a window, through the starter: interactive cmd, PowerShell 5.1 and pwsh; Ctrl+C at a question
  and while it searches. `irm | iex` in 5.1 and pwsh, Ctrl+C while something is downloaded, put in place, turned off and while git fetches are in the suite.
- Not tried: a window that a person looks at (Windows Terminal, JetBrains, iTerm), the window of Git Bash, bash 3.2 by hand; the real hosts with
  section C (only the stand-in); letters that take two columns (Chinese, Japanese): they are counted as one, so the terminal may cut a word.
- `real.py` asks README's commands of `main`, where 0.5.0 is: the one with `install` is skipped until 0.6.0 is there.

**Review**: `general-purpose`, Opus, `high`. First round: three times by one reviewer, all faults fixed. Second round: another one, `review-2.md` (8 faults), `review-3.md`
(the fixes: one narrow gap in the choice, proved, and a comment) and `review-4.md` (their fixes: right). All of it is fixed but for a line in `docs/choice.md`, which is
yours: below. No test holds `now_holds`: it would need this machine's clock moved. Only a test was added after the last look.

## For you to decide

1. **A silent source younger than 30 days still keeps the author from being chosen if this version is younger still.** So says the brief ("later than both
   moments"), but such a source could never be chosen itself, and one that answers is not even compared. Skills that change every few weeks are hit. The
   reviewer and I think it safe to pass it over, unless it is linked or a fork: one condition in `in_the_way` / `Test-InTheWay`. I recommend it.
2. GitLab does not tell without a login that a repository is a fork, so a silent one there is judged by its birthday alone. No worse than when it answers.

## Lines for the documents that are yours

`docs/choice.md`, "No answer is not a no": "… or silent (`hush` for one candidate, `mute` for a whole search)". To "A silent one counts only …": "(`in_the_way`; the log tells
the winner's moment only to within a day, so before giving up it is asked at the birthday of the oldest silent one, `was_before`). An hour is left between the two, because the
log counts back from the moment it is asked; and once half an hour has gone by this machine's clock since the hosts' time was read (it may have slept), any silent one counts. GitLab does not
say that a repository is a fork: there the birthday alone decides."

`ARCHITECTURE.md`:
- "The programs": "harnesses" → "programs"; `UNIVERSAL` is the shared folder as if it was a program. "No name may hold anything but letters, digits, blanks, dots and hyphens: people type it
  without quotes, as it is shown. `example` makes the example of a command out of those that are here."
- New, "**What is told** (`say`, `note`, `show`, `whole`; `Write-Out`, `Get-Broken`, `Get-Unbroken`): a paragraph is one line in the code and in a pipe; only `show` breaks it, on a screen, between
  words. Never break a text by hand. A command or a path goes through `how`, `short`, `shown` or `whole`, which mark its blanks (character 31), so that it stays in one piece. In sh a
  text for a file or a variable is written by `note`, or the marks are lost."
- New, "**How it went** (`closing`; `Get-Closing`): the one line that begins with 'Done.', the same for one skill and for many."
- "Easy to break", on PowerShell: "`tests/names.py` looks for it."

`CLAUDE.md`, the map: nothing. "The tests compare only the folder lists" is no longer all: also the version, and names in both scripts.

## What users get that the text did not say, decided here

- `install` asks only when no program is named; with names it never does, in a terminal neither: another skill of the name is then left alone and said.
- `install` of a skill that is on: from the same source the new folder gets the version that the others have, and a newer one goes on waiting. From
  another source it is refused, with the command that turns the old one off.
- "Replace it" is kept in the state until the version has waited, for that very text only (`yes HASH FOLDER`).
- After a Ctrl+C while something is being put in place or turned off, that is finished, said, and the dialogue ends. git alone is broken off there:
  "not finished, it will be tried again by itself".
- A command shown to be copied is the one from the web as long as nothing is on.
- Of several folders with the same skill at a pasted address it asks for the address of one of them.
- A link into a checkout is left out of "all"; "choose its number" is advised for clones alone.
- In a group a skill that was on gets no row of its own unless something is wrong with it. In the closing line of a mixed group all are named.
- `remove`, `remove-all` and `add-all` keep a line for each skill: A3 was taken to be about the dialogue.

## What of the text is not built as it stands

- "Skipping …: you develop it yourself" stands in the question what to do, if some of the chosen ones are on.
- A Ctrl+C within a few milliseconds of a question's appearing (macOS, Linux) is heard only at the next key.

## Debt

- Which SKILL.md of a repository is meant is decided in three places by nearly the same ranking: `where`, `moved`, `find_given`.
- `name_it` and `name_new` overlap, and so do the loops of `add_all` and `many_on`.

## Doubtful

- Names of programs that I could find only one source for: Baidu Comate, PureCode AI, Verdent, Moxby, and LM Studio's folder. Windsurf calls itself
  "Devin Desktop" by now; it stands as Windsurf, as people know it.
- The suite leaves a key `HKCU\Software\sr-test-<number>` behind on this machine, though it deletes it: Python and PowerShell seem to see
  different copies of the registry when started from the Claude app. I deleted mine; some from before this task are still there, harmless.
- A macOS job of GitHub's that gets no machine ends as a failure without a log: `gh run rerun <run> --failed`.
