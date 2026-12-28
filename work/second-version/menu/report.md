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

- The whole suite on the final scripts (37afb45), no failure: Windows here 637 checks, WSL 609. On GitHub's machines (run 52395445431) ubuntu and windows are green; the two
  macOS jobs had no machine yet when this was written. The scripts before the last changes (d932dcf, run 52386080963) were green on all four.
- Each guard of the choice with silent sources was taken out by turns, and a check failed, but for `now_holds`: see below.

- By hand, in the first round, in a console without a window, through the starter: interactive cmd, PowerShell 5.1 and pwsh; Ctrl+C at a question
  and while it searches. `irm | iex` in 5.1 and pwsh, Ctrl+C while something is downloaded, put in place, turned off and while git fetches are in the suite.
- Not tried: a window that a person looks at (Windows Terminal, JetBrains, iTerm), the window of Git Bash, bash 3.2 by hand; the real hosts with
  section C (only the stand-in); letters that take two columns (Chinese, Japanese): they are counted as one, so the terminal may cut a word.
- `real.py` asks README's commands of `main`, where 0.5.0 is: the one with `install` is skipped until 0.6.0 is there.

**Review**: `general-purpose`, Opus, `high`. First round: three times by one reviewer, all faults fixed. Second round: another one, `review-2.md` (8 faults), `review-3.md`
(the fixes: one narrow gap in the choice, proved, and a comment) and `review-4.md` (their fixes: right), `review-5.md` (sources younger than 30 days: no faults).
All that they found is fixed. No test holds `now_holds`: it would need this machine's clock moved. Left as it is, by the reviewer's advice and mine: if one source alone is proved and the log
never showed its version by itself, a silent one of under 30 days still leads to a person; rare and safe.

## The last changes

- A silent source younger than 30 days is passed over, unless it is linked or a fork, its birthday is not known, or nobody would be chosen anyway: one condition in `in_the_way`, `Test-InTheWay`.
- "The skill itself stays in its place." for a single one; "1 install", "1 star"; "the universal folder" in running text.
- The example of a command ends with the last program found whose name has a space: `Universal Antigravity LM Studio` where Claude Code is there too.

GitLab does not tell without a login that a repository is a fork, so a silent one there is judged by its birthday alone, a young one too. No worse than when it answers.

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
