# Second look: the fixes in 1fdf04d (a066de6..1fdf04d)

Reviewer: Opus. "Run" means tried in a copy of the repository against the stand-in hosts, in made-up home folders; "read" means only read. Nothing was asked of the real hosts.

**In short.** All eight fixes do what they should, in both scripts. The new question (`was_before`, `Test-Before`) is sound in every case that was named, but for one narrow gap: its clock stands still
while the search goes on, so within a few minutes of the silent one's birthday a copy can pass. One fault, small in likelihood, and one trifle.

## Faults

### 1. The moment is counted from the beginning of the search, but GitHub counts it from the question: a copy that had the version minutes after the silent author can be chosen
- **Where:** `skill-refresher.sh`, `was_before` (`now` in `oldest`); `skill-refresher.ps1`, `Test-Before` (`$G.Now`). The question itself is `HEAD@{N.minutes.ago}` in `had_then`, `Get-Then`.
- **How:** `now` is taken from the answer to the last search. N is counted from it and rounded up by at most a minute. GitHub and Codeberg count N back from the moment they are asked. If the search has taken T since then, the answer is
  about a moment up to T later than meant, so it can lie after the silent one's birthday. GitLab is asked for an absolute time and is not hit. Nor is a repository that is itself younger than the silent one: `had_then` leaves it out by its birthday.
- **To the user:** a copy in place of the author, in silence. But three things have to meet: the author gives no answer; the copy's repository is older than the author's; it got this version within T of the author's birthday. A mirror that is
  renewed every few minutes could be such a one. T is usually well under a minute (17 s with six candidates when every answer took a second, run in WSL); repeated attempts make it longer, and a computer that was put to sleep in the middle of a search, much longer (read).
  Before this commit such a copy was not chosen where `first_of` stopped a day short, which it does when only one source holds the version; so there the gap is new.
- **Proof:** run on both systems. Silent `other/demo` on GitLab, 62 days old; `thief0/skills` on GitHub, 90 days old, with the skill since 3 minutes after that. With the clock standing: nobody. With the stand-in's clock moved on by 5 minutes
  at the first question of `minutes.ago`: "demo is kept up to date from GitHub: thief0/skills".
- **Do:** ask for an earlier moment: `+ 60` in place of `+ 1`, in both (tried on both systems: nobody is chosen then). The price is that a silent one made less than an hour after the author's version again leads to a person, which is rare. It does not cover a computer that slept for longer; for that, add
  what the machine's own clock says has passed since `now` was set. A check: the world above, with `world.shift` moved in `world.hook`.

### 2. The comment of `first_of` now stands over the new function
- **Where:** both scripts: the lines "The dates of commits say where to look, the log whether it is true…" stand above `was_before` / `Test-Before`, and `first_of` / `Find-First`, which they describe, comes after it (read).
- **To the user:** nothing; whoever changes the choice next reads them as the rule of the wrong function.
- **Do:** put the new function above that comment.

## Checked and right

- **Fault 4, the cases named**, run in both scripts, the answer as it should be in each:
  - three silent ones of different ages, the dangerous one in the middle or last: nobody; all younger than the version: the author;
  - the chosen one on GitLab, the silent one 5 hours after its version: the author; 5 hours before: nobody;
  - two repositories of one owner in the choice: right on both sides of the moment;
  - a silent fork, a silent one that SKILL.md links to, one whose birthday is not known, each made within the day after the version: nobody;
  - the host breaks off at this very question: nobody. (The message then names the host that was silent before, not this one. A trifle.)
  - the version was replaced since: chosen if the silent one was made while it still stood, else nobody. That is the safe side.
- **Random worlds**, births and versions from minutes to days apart on both sides, each asked with and without the silences: 210 in sh, 30 in ps1. No copy won; silence never led to anybody but the author; the author was still chosen in 16 of the 210.
  The twins gave the same answer in all 30. In the first 30 worlds, wherever the author answered and all silent ones were younger than the version, the author was chosen.
- **The tests fail without their line** (sh script, one line at a time): fault 1, the scenario passes and holds both the old and the new rule; fault 2, without the reset: "only the wait has changed" fails; fault 3, without the check in `give_way`: both new checks fail;
  fault 4, `was_before` always no: "made some hours after this version" fails; always yes: five checks fail; the youngest silent one in place of the oldest: one fails; "another version" taken for this one: two fail.
- **Fault 5:** run at 60 columns on Windows with three long folders with spaces: each path stands whole on its line. No check holds it.
- **Fault 6:** `hidden` finds a plain and a typed parameter in `param(...)` and in a nested function, also with an attribute or a default in brackets; it says nothing of the script as it is. The suite's check that "it finds one" tries a parameter of a plain function only.
- **Fault 7:** the same sentence in both, the old wording is left nowhere in the scripts, the README, `docs/` or the tests.
- **Fault 8:** read only: the first failure is now kept also when its code is 0.
- **The changed scenarios** pass as they are: `the_choice_and_links`, `the_choice_and_silent_candidates`, `dialogue_several`, `install`, `both_scripts`, in WSL and on Windows.

## Doubts

- `hidden` does not see a parameter in a `param(` that is spread over several lines, nor `Param` with a capital, nor one after a default with brackets two deep. The script is not written so today; `\s*` in place of ` *` and `(?i)` would cover the first two.
- No check notices if the `+ 1` in `was_before` is lost; the check proposed under 1 would.
- The whole suite was not run, only the scenarios named here.

END OF REVIEW
