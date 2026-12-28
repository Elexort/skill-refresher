# Review of the second round (2622cd0..a066de6)

Reviewer: Opus. "Run" means tried in a copy of the repository against the stand-in hosts, in made-up home folders; "read" means only read. Nothing was asked of the real hosts.

**In short.** The choice of the source (C) is sound: no order of silences was found in which a copy wins. The suite is red on this commit, though, because of an old check that contradicts
the new rule. One closing line is wrong in the sh script only. The guard that costs most if it is lost has no test. The rest is small.

## Faults

### 1. The suite fails on this commit: `the_choice_and_links`
- **Where:** `tests/test.py`, the check "the link does not make up for one that gives no answer". Fails in WSL and on Windows alike (run, twice on each; in WSL it is the only failure of the 91 checks whose scenario has `choice` in its name).
- **How:** `small/tools` is 100 days old, the silent `big/copy` 60. By the new rule the silent one was made after the author had both the version and the folder, so it is left out and `small/tools` is chosen. The check still
  expects nobody. The program does what the brief says; the check is of the old rule.
- **To the user:** nothing. But the brief wants the whole suite green, and a push would be red on all systems.
- **Do:** make the silent one older than the author (`copy(300)`), so that the check still says what its name says; and keep the present world as a second check that expects `small/tools`.

### 2. sh only: after several were turned on, a changed wait of one skill is reported as "Automatic updates are on"
- **Where:** `skill-refresher.sh`, `report_one` and `closing`. The twin is right: `Write-One` gives `-New` by `$X.WasOn` alone.
- **How:** `many_on` leaves `turned_new=1`. `report_one` sets it to 1 for a new skill but never empties it for one that was on. In the same dialogue: turn on several, one of them new; then choose one that is on, "Change how long they wait", 7.
- **To the user:** "Done. Automatic updates are on: second." in place of "Done. New versions now wait 7 days: second." The days are saved rightly, but the answer does not confirm what was asked for.
  A single new one turned on before leaves nothing behind: `report_one` runs in a process of its own (read).
- **Proof:** run on both systems: the check fails in WSL, passes on Windows.
- **Do:** `turned_new=; [ -n "$was_on" ] || turned_new=1` in `report_one`. A check in `dialogue_several`: a group with a new one, then the wait of a single one, in one `talk`.

### 3. No test holds the silent parent of a fork, and without that line a fork wins
- **Where:** `give_way`, `! in_the_way all || return 2`; `Step-Fork`, `(Test-InTheWay -All)`.
- **How:** the parent is asked with an empty list of silent ones, and the old list is put back afterwards. If the check between the two is lost, the parent's silence is forgotten and the fork is chosen.
- **To the user (if it ever breaks):** a stranger's fork over the author's skill, the gravest outcome there is.
- **Proof:** run. The code as it is answers "nobody" in both scripts for a parent whose files, whose quick question, or whose connections fail. With the line deleted from the sh script `fan/fork` is turned on in all three, and none of the 29
  checks of the scenarios on forks, silence and no answer fails.
- **Do:** add to `the_choice_and_silent_candidates`: `real/collection` (100 days, in no search), its fork `fan/fork` (60 days, in the catalogue), everything of the parent but the quick question 503: nobody, "GitHub did not answer". Once more with the quick question 503.

### 4. The moment of the chosen one is known only to within a day, so a copy made within that day still blocks
- **Where:** `first_of` / `Find-First` (`lo=$((t - 1440))`), used by `in_the_way $((since_a < since_b ? …))` / `Test-InTheWay ([Math]::Min(…))`.
- **How:** the log is asked at a day after the claim, and the day is narrowed down only while several hold it. With one holder `since` is up to 24 hours too young. A silent repository made in those hours counts as older.
- **To the user:** a person has to choose, though by the brief (birthday "later than both moments") the author is to be chosen. Never the other way round: the error is on the safe side. Copies made by robots come within hours, so it is not only theory.
- **Proof:** run, both systems: the author's version 62.0 days old, folder 87 days, a copy on GitLab made 61.8 days ago that refuses its list of pushes: nobody, "GitLab asks to wait".
- **Do:** before giving up, ask the log once whether the chosen one had version and folder at the birthday of the silent one that is in the way (`had_then` with that minute). If that is too much for this round, say it in `docs/choice.md`.

### 5. PowerShell only: a list of several folders is marked as one unbreakable piece
- **Where:** `Find-Given`: `$(Get-Shown ($both -join ', '))`. `Get-Shown` marks the blanks after the commas too. The sh script marks each folder and joins afterwards (`whole < "$T/both" | paste …`), and so does `Set-NewName` in the .ps1.
- **To the user:** in a window narrower than the list the terminal cuts a folder's name in two, which A5 is there to prevent.
- **Proof:** run at 60 columns with four folders: one line of 77 characters on Windows, broken after the commas in WSL.
- **Do:** `$(@($both | ForEach-Object { Get-Shown $_ }) -join ', ')`.

### 6. `hidden` in `tests/names.py` misses whole kinds
Run, by putting each into a copy of the script. Not seen:
- a parameter of a function inside a function. There is one such function, `Add($On, $Repo)` in `Get-Candidates`; `Add($Own, $Repo)` is not reported;
- parameters in a `param(…)` block, of a function or of a script block. There is one in `Find-First`, `$ask = { param($Of, $Points) … }`;
- whatever stands between an apostrophe in a double-quoted string and the next quote on the line (`"it's"; $Name = 1; 'x'`), and after ` #` inside a string;
- parameters after a default value with brackets two deep.

Seen rightly: plain and typed assignments, several at once, `foreach`, parameters over several lines, any case of the letters. Not blamed wrongly: `$Name.x =`, `$Name[1] =`, `-Name:`, keys of a table. On the script as it is nothing is reported.
- **Do:** look for `param\(` and for `function` at any indent too: a few lines. The strings are rarer; one sentence in the head of the file is enough. PowerShell's own parser would see everything but exists only on Windows.

### 7. "the universal folder" is still on the screen
- **Where:** `targets` and `Set-Targets`: "Codex reads the universal folder, so the skill has no copy of its own there."
- **To the user:** the list, the command and the line above it say `Universal`; the brief (A6) wants one name everywhere. Read only.
- **Do:** "Codex reads the folder of Universal, so …", as README has it.

### 8. The twins differ if GitLab and GitHub both break off while the log is asked
- **Where:** `had_then` takes the first line without an answer (`head -n 1`). `Get-Then` tests `if (-not $bad)`, and a broken connection has the code 0, which is false, so there the last one wins.
- **How:** both must fail twice in one round and GitHub be well again in the next. Then the sh script may pass GitLab's over and choose, where the .ps1 says "did not answer". No copy can win by it: whoever is passed over is still compared by birthday. Read only.
- **Do:** `if ($null -eq $bad)`.

## Checked and found right

**C.** Every rule of the brief is kept in both scripts.
- A made-up trial (run): 220 random worlds in the sh script, the first 40 of them in the .ps1 too. Each has an author on GitHub, GitLab or Codeberg and one to four others, with random ages of repository, folder and version, forks, links and forged
  dates, and random silences: the quick question, the files, the log only, the list of pushes only, broken connections. Each world was asked with the silences and without. **In none did the silence lead to somebody else than the full answers: always
  the same one or nobody.** In none was a copy chosen. The twins agreed in all 40. Of 184 worlds with a silence somebody was still chosen in 34. Every other lost choice was one that the brief demands, but for one, which is fault 4.
- Left out of that trial: GitLab refusing the quick question with 429 (the exception taken knowingly), limits of GitHub, silent searches.
- Read: a silent one that SKILL.md links to, a fork, one without a birthday; "nobody anyway"; a silent one from the first five while the second lot is asked; one that is passed over by its list of pushes and then found older; a second round after a fork has given
  way; `$T/muted.kept`; numbers of `$T/pool` after a row has gone (all is asked anew); the end of the loop although `tries` goes back. GitHub's limit still stops the search, that of the two others does not.
- Silence in `follow` (the history before a move) and in `settled` ends the choice as before: on the safe side.
- Changes to the sh script that the tests do notice: only one of the two moments compared, forks, links, "nobody anyway", the clock's order, the shortcut for a single one, a limit inside `sift`.

**A5.** Run on both systems at 60, 41, 23 and 18 columns (the sh script at 20 and 10 too) and with one of the two outputs in a file.
- One line for a paragraph in a pipe or a file; broken between words on a screen, also for errors while the output goes to a file, and the other way round. Rows go on under their text. At 20 columns and fewer it is left to the terminal.
- Paths, commands and addresses stay whole and their blanks are blanks again; letters of two bytes and colours are not counted as width.
- Character 31 reaches the state file (`error`, `refused`) in both scripts. That is meant and harmless: only `status` shows it, through `show` / `Write-Out`. No name, path or command that is used for anything but showing goes through `whole`, `short`, `shown` or `how`.
- After a Ctrl+C the text is still written: `show` passes the signals over (read).

**A1 to A4, A6, A7, B.** The words are the same in both scripts and as the screens ask for, but for faults 2 and 7. A mixed group asks once for the days, and a test holds it. A group all on, one with a skipped skill, GitHub's limit in the middle: right. `add <name>` says how to
get the skill. "Harness" is gone but for the program of that name. Months are English in both whatever the system's language.

**Mechanisms, debt.** One place in each script breaks lines, one says the closing line, one makes the example. Nothing that should have been asked was decided. No plainly better way was seen for C: silence kept as a list and judged at the end is the simplest form.

**Documents.** README, the skill, `CHANGELOG.md` and `docs/testing.md` agree with the code.

## Doubts, and for the lead

- **A silent copy younger than 30 days still blocks a version younger than itself.** Run, both systems: the author's version is 5 days old, the folder 300, a copy on GitLab 20 days: with answers the author is chosen, with GitLab silent nobody. It is the letter of
  the brief ("later than both moments"), but not its sense ("only if it could change the outcome"): a repository younger than 30 days cannot be chosen and is not even compared, unless linked or a fork. Skills that are changed every few weeks are hit by it. Passing over
  whoever is younger than `MONTH`, not linked and no fork, looks safe to me, and is one condition in `in_the_way`. The worker names it in `state.md` too.
- **Forks on GitLab.** GitLab does not say without a login that a repository is a fork, so a silent one is judged by its birthday alone. It is no worse than when it answers: its parent is not looked for then either. One sentence in `docs/choice.md` would keep the next reader from wondering.
- **An unsteady test.** "nobody would be chosen anyway: then it may be the author" failed twice in some 15 runs in WSL, both times while three suites ran at once on changed scripts whose change cannot matter there; 18 further runs passed. I did not see the output. I suppose that the two equal
  repositories are told apart when a minute ends between two requests.
- **Not covered by a test:** the width of letters of several bytes and of colours: with either taken out of `show` nothing fails. A mistake there would be cheap.
- **One skill that is on but not finished** says "Demo: not finished, it will be tried again by itself: …" without "Done", and with a capital letter in the skill's name; in a group the same state gets its row and then "Done. Automatic updates are on: demo." Both are true; the brief does not say.
- **`remove`, `remove-all`, `add-all`** keep their own words, a line for each skill. I took A3 to be about the dialogue only, as its heading says.
- **Not tried:** macOS (bash 3.2, BSD awk), a window that a person looks at, letters that take two columns (Chinese, Japanese): those would be counted as one, and the terminal would cut a word.

END OF REVIEW
