# View: the tests (letter H)

Lines are those of version 0.8.1 (`skill-refresher.sh`, `skill-refresher.ps1`, `tests/test.py`).

## In short

1. Put in, one at a time: 180 slips drawn at random into the sh script (137 functions, seed 20270101) and 66 into the .ps1 (63 functions, seed 20270102), and 15 chosen ones at places that looked unheld; each ran against the scenarios that go through its line, until one failed. Besides: coverage line by line on Linux and Windows, the 8000 lines of `test.py` read, logs of five earlier runs.
2. The suite is strong. Caught: 125 of 180 and 46 of 66. Of the 55 that lived in the sh script 28 change nothing that anybody could see, by my reading, of the 20 in the .ps1 7; none of the random slips that lived is one of which I could see that it deletes or overwrites a file of the person's (sh034 I did not follow to its end).
3. What it does not hold at all: **when** the daily task starts (10 of 10 slips there lived, on all three systems, the real scheduler included).
4. What it holds badly: a program that does its work and then hangs; the returns "no answer" deep inside; breaking off while lines are taken out of a shell's file; GitHub itself on macOS.
5. Nearly every line runs (all but some 50 of 3074 statements of the .ps1). In what never runs I found one small fault by hand (H-11).

The weight is that of the harm which would go unnoticed; in the program itself I found one fault (H-11), the rest are gaps of the tests.

## Findings

**H-1 (1) No test looks at when the daily task starts: if it never started again, the suite would be green.** *How*: taken out one at a time: `OnCalendar`, `Persistent`, `OnStartupSec` of the timer; `StartCalendarInterval`, `RunAtLoad` of the plist; on Windows the daily trigger, the one at login, `-StartWhenAvailable`, the setting for batteries; and the rewriting of an older task's form on macOS. Ran: `the_program_itself`, `the_first_update`, `turning_off` and others, and the real scheduler of each system (`the_scheduler` of `real.py`). *Came*: all 10 live. *Should*: "Checks once a day: at 12:00 or after login. Days that were missed are made up by one start" (README 223). *Both scripts?* Both. *Where*: `schedule` 2563 ff, its twin; the stand-in `Register-ScheduledTask` (test.py 57) keeps only the action, `real.py` starts the task by hand; test.py 6282 takes the number in the state for the renewed plist. *What to do*: in `real.py` ask the real scheduler after `enable`: `systemctl --user show -p TimersCalendar,Persistent,NextElapseUSecRealtime`, `launchctl print`, `(Get-ScheduledTask).Triggers` and `.Settings`; and let the stand-in write down triggers and settings. Some twenty lines.

**H-2 (2) A dialogue that does everything and then hangs passes almost everywhere.** *How*: an endless wait put at the end of the dialogue. *Came*: Windows: lives in all four scenarios tried, `dialogue` among them; Linux: noticed by 2 of 5. `terminal.play` kills the program after 170 s, writes `(it did not end)`, and `talk` (207-223) looks at neither this nor the code; on Windows the words go to an error stream that `console()` drops. The same for answers that were prepared but never asked for (terminal.py 159, 303): dropped without a word. *Should*: a window that hangs after "Done" is the first thing a person would meet. *What to do*: in `talk`, for every scenario: fail if it did not end, and if answers are left over, unless the call says that this is meant. A few lines.

**H-3 (2) "No answer is not a no" is not held in the depth.** *How*: random slips that turn "no answer" (2) into "no" or into success. *Came*: lived: `refs` 515, `current` 582, `author_ever` 1993, `survey` 3399, and `Step-Fork` 1452 in the .ps1. The worst is the line in `refs` which wants a commit in the answer: without it a network that answers everything with its login page (a hotel, a train) makes `status` say "the repository is no longer there" and `install` "this address is of another branch". *Should*: ARCHITECTURE, "No answer is not a no". The program does it right today (tried in WSL: login page for everything, and only for git's address: "did not answer", and the next day all is well). *Both scripts?* The login page was tried on sh only; the scenarios are the same for both. *What to do*: one scenario with `world.instead = lambda a: (200, b'<html>…')` for `daily`, `enable`, `install`; and one that lets the 1st, 2nd, 3rd … question of a start fail in turn, over `install` beside foreign copies and `enable` with an edited copy, which `a_question_without_an_answer` does not go through.

**H-4 (2) On macOS the real GitHub is often not tried, and the run is green.** *How*: logs of the last runs of `test.yml`. *Came*: 0.8.1 (run 53135344722): macOS 15 passed over 11 parts, the newest macOS 9 ("too many requests"): README's `install`, `enable` with an address, `install … --all`, and github.com in `the_hosts`, so on macOS 15 none of them ran; in the three green runs before it parts were passed over too, on one Mac or both. *Should*: `docs/testing.md` 94 says that it is printed as `skip` and that one is to look for the word; nothing makes anybody look. *What to do*: give the job's token to these questions where the machine is GitHub's, or repeat the passed-over parts alone an hour later; at least count them in the last line (`failures: 0, passed over: 11`).

**H-5 (2) "Not a line of the person's may be missing" is checked only where nothing has been touched yet.** *How*: `take_out` (sh 3003-3015) changed so that the shell's file is cut off before the lines below ours have moved up; broken off there, the end of `.zshrc` would be gone. *Came*: lives in `the_name_in_the_terminal`. "Whatever step it is" (test.py 5897) tries steps 1 and 2 of 3, and both end before a byte has changed. *Should*: the comment of `take_out`, and the scenario's own words. *Both scripts?* sh only. *What to do*: `for step in 1, 2, 3`, and prove for each that the file was in the state meant.

**H-6 (2) Checks that cannot fail, or pass if nothing was done.**
- 3513 `a and not b and c or 'removed it' in out`: the last words alone are enough. 4233: `re.search(the exact command) or 'The same without questions:' in out`: the heading is enough.
- 3048: `not h.state() or …`: `--safe-days 30` there fails unseen, see H-7. 2064: `… or h.code == 1`.
- 1639-1643: that nothing of a waiting version is downloaded is asked only if the answer says "waits until"; a program that installs it at once passes this part, in 12 variants.
- 1693 `'were replaced' not in`, 2066 `'count as your own' not in`: words that neither script has any more.
- 2151 `h.daily() or True`; 1953-1956 looks only at what the test has put there; 3109-3111 only at the code, not at the reason; 6327-6341 does not prove that the starter was at work.
- Faults of the stand-in itself (hosts.py 236-260) are printed but fail nothing.
*What to do*: brackets and the missing half, a line each. For words that must *not* come: a test that each of them stands in at least one script.

**H-7 (2) A promised value and an empty sentence that nobody would miss.** *How*: random slips. *Came*: `good_days` refusing 30: lives in 26 scenarios, though README promises 0 to 30 (`--safe-days` is tried with 31, never successfully with 30; in the dialogue it is). `enable_all` ending a full success with "Not enabled, for the reasons above: .": lives in 19 scenarios; the like in `superfluous` and for the sentence about copies found later. *What to do*: `--safe-days 0` and `30` once each with the state looked at; and in `quiet`, through which every answer goes already, refuse `: .`, `, .`, `()` and two blanks within a sentence: one line, and it covers every text with an empty list in it.

**H-8 (2) Windows behind a proxy: promised, tried by nobody, and not said to be untried.** *How*: README (about line 233) promises it; 5420, 5523, 5566 return at once on Windows. *Should*: the list "Not covered" in `docs/testing.md`. *What to do*: on GitHub's machine set the user's proxy to the stand-in and run one `enable`; or the line in that list.

**H-9 (3) Branches that no scenario goes through although people will.** Each lived with a slip in it or never ran. The first three I tried by hand, and they are right; the others are by reading and by the slip alone:
- an address of a folder *above* the only skill (`…/tree/main/skills`): `name_new` 3281;
- "Choose all" with a skill that is a link to where somebody develops it ("Left out: …", 4412-4417), promised in README 76;
- GitHub's limit in the middle of several skills ("Choose the rest again after …"; `Start-OneOfMany` 4662-4671);
- a repository's list in several pages (556, 549), so GitLab folders of over 100 files; exactly 20 questions at once (`Send-Once` 470: one too many would be sent);
- a path with `[` on Windows: with *every* `-LiteralPath` of the script made `-Path`, all 8 scenarios tried pass. The made-up home has `&`, `%`, `'`, blanks and Cyrillic; `[1]` in the name of one folder moved by a variable would hold all 43 places;
- two copies of which only the first is certainly from the source found (`Find-Source` 4001): that the second is another skill would go unsaid;
- a clone whose author has rewritten the history, known only by git's journal (`Get-Journal` 2625).

**H-10 (3) Checks that hang on the speed of the machine.** *Came*: `a_state_in_use`, test.py 7718, wants over 1000 looks at the file; with four scenarios at a time on GitHub's Windows it got 508 to 896 and failed in 7 of the 66 slips there, for a reason that had nothing to do with the slip; those seven were run again without this limit. *What to do*: `> 50`, or look until the daily start ends. Not seen failing, but of the same kind: 2371-2418, 4618, 5688 (around midnight), 2571, 2724 (one second), 6957, 6989 (Ctrl+C after 1.5 and 4 s), 476, 492 (under 60 s), 7745.

**H-11 (3) A fault of the program: `enable <name>` does not say what the dialogue knows about a source that is gone.** *How*: `.agents/.skill-lock.json` names `maker/skills`, which has no such skill any more; `h.do('enable', 'demo')`, then `h.talk('1')`. *Came*: the command: "not found where it is from. If you know it: …"; the dialogue: "GitHub: maker/skills had it, but has no such skill now." *Should*: the same words everywhere (ARCHITECTURE, "How a skill is named and how it stands"). *Both scripts?* Seen on both. *Where*: `unknown` 3706, `why_left` 3833; no scenario goes through `from_record` with a source that is gone or silent. *What to do*: one sentence, and a scenario.

**H-12 (3) A mistyped name passes.** `tests/test.py turning_of` or `--togther 4`: "failures: 0", code 0, nothing ran. Whoever writes a step of a workflow or an agent's command believes it. *What to do*: refuse what is no name of a scenario and no known flag; two lines.

**H-13 (4) Small ones.** That refusals go to the error stream is held by nothing (`misused` 4513, `Stop-NoneThere` 2987). `paths.py --lines` does not see what `find_sources` calls (sh 863-1349, 3737-3768): its trace uses descriptor 9, which `done 9< "$T/texts"` takes away; with another number it does. On Windows `icacls` is not looked at (2166-2170), and "another disk" falls back in silence where there is no `D:` (1099-1110).

On GitHub: the slips ran on GitHub's machines from the branches `try-critics-tests-cover`, `-again`, `-sh`, `-ps`, `-directed`, `-rerun`, `-last`, `-end`. Runs and branches are deleted.

## Held

- Random slips in what moves, replaces and deletes files, in the choice of the source, in the wait and in the hashes: the many that change behaviour were caught, mostly by a check that names the very thing, and often within seconds.
- Nearly every slip in a text or in who is told what is caught, many of them by the words of an answer held in full.
- `both_scripts` catches by itself a tenth of the slips in the sh script, without starting anything.
- Negative checks are mostly followed by a positive one; `patched` insists on exactly one hit; `meanwhile` proves that the disturbance took place; the static checks have trials that must fail; the hosts are real git repositories with a clock that moves.
- Tried by hand where no scenario goes, and right: a folder of skills that leads into a checkout, a list cut short at a pasted address, the limit within several skills and at `enable`, the help texts, a network's login page.
- Texts are held exactly, but by pieces and through `SHOWN`; I found none where a harmless change would break more than the scenario that is about it.

## Meant, and still odd

- `install … trae universal`, where Trae's folder leads into a checkout: code 0, the reason is given, but by the path and not by the name Trae.
- The defender jobs pass over two parts (in the run of 0.8.1); they say so, and are green.

## What each system leaves out

- Ubuntu: launchd, zsh's own file of macOS, tcsh, `D:`; once the limit. macOS: fish, systemd, usually much of the real GitHub (H-4). Windows: proxy, the shells' files, junctions inside clones and skills (2000-2007, 2805-2822, 2927-2935), a refusal without a date (6567). windows-2022 and windows-latest leave out the same.

## Never run, on no system

- sh: 938-941 (GitHub's search refused, 61 s), 2247-2248 (the exchange of a folder fails), 2982-2983 (half of our lines on a full disk), 3745, 3790, 3811-3814 (a recorded source gone or silent), 4138-4149 (three help texts), 4379, 4401, 4407, 4417, 4536 (the program could not be downloaded once more), 2646 (no systemd).
- ps1: 567, 897, 1066, 1185, 1231, 1288, 1505, 1761, 2035, 2255, 2314 (path too long), 2479, 2500-2503, 2561, 2911, 3050, 3201, 3283-3287, 3473, 3548, 3726, 3766, 3852, 3900, 3972-3973, 4036-4037, 4123, 4346-4347, 4404, 4410, 4415, 4494, 4642, 4662-4671, 4680-4681.
- The lines for macOS alone were not measured: my trace did not work with its shell.

## Not looked at

- Slips in the lines for macOS only, but for three chosen ones and one drawn. Slips in `hosts.py`, `terminal.py`, `paths.py`.
- Two faults at once; the chains of `paths.py` against the slips that lived (only `test.py` ran).
- Whether the scheduler really starts at noon: nobody waited for it.

## The slips that lived

"Near": scenarios that go through the line. Lines are those of the unchanged script. What would come of it was tried by hand for sh019, sh029, sh037 and sh120, the rest is by reading.

**Somebody could notice them**

| Slip | Where | What it was | Near | What would come of it |
|---|---|---|---|---|
| sh019 | `refs` 515 | the check for a commit in the answer left out | 120 | a login page passes for "the repository is no longer there" (H-3) |
| sh012 | `current` 582 | no answer about the repository's number: goes on | 119 | the name alone is believed for a day (H-3) |
| sh136 | `author_ever` 1993 | no answer → no | 8 | an author's old file counts as the person's (H-3) |
| sh139 | `survey` 3399 | no answer → no | 64 | `install` beside foreign copies goes on half informed (H-3) |
| ps016 | `Step-Fork` 1452 | no answer not looked at | 4 | a fork may stay the source though its parent is the author (H-3) |
| ps049 | `Update-Copies` 1962 | a refused version → no answer | 63 | status: "did not answer" in place of the reason |
| sh169 | `good_days` 4268 | 30 → 29 | 26 | `--safe-days 30` refused (H-7) |
| sh120 | `enable_all` 3882 | `-s` → `-e` | 19 | "Not enabled, for the reasons above: ." (H-7) |
| sh125 | `enable_all` 3887 | `-s` → `-e` | 19 | the sentence about later copies where nothing is enabled (H-7) |
| sh077 | `superfluous` 2849 | `-s` → `-e` | 23 | "but not in this version: ." (H-7) |
| sh066 | `disable_one` 3975 | `-s` → `-e` | 4 | `disable --all` with nothing enabled: no word of it |
| ps040 | `Get-StillThere` 3825 | sentence inside the loop | 117 | said once for each folder |
| sh037 | `name_new` 3281 | the folder above forgotten | 2 | the address above the only skill fails (H-9) |
| sh029 | `everyone` 4412 | `!` put in | 6 | "Choose all" takes links to where somebody develops; a second check still leaves them alone (H-9) |
| sh156 | `list` 549 | GitHub's case left out | 120 | up to 40 requests for a repository of over 1000 files (H-9) |
| ps045 | `Send-Once` 470 | `-lt` → `-le` | 120 | exactly 20 questions: one too many (H-9) |
| ps048 | `Find-Source` 4001 | `continue` → `break` | 55 | the second of two different copies unsaid (H-9, by reading) |
| ps059 | `Get-Journal` 2625 | `-match` → `-notmatch` | 4 | a clone with a rewritten history is not known (H-9, by reading) |
| ps065, ps025 | `Find-Moved` 1824, `Enable-Skill` | `-LiteralPath` → `-Path` | 1, 117 | folders with `[` (H-9) |
| ps029 | `Start-OneOfMany` 4665 | `$false` → `$true` | 8 | goes on asking after GitHub's limit (H-9; never run) |
| ps035 | `Get-Candidates` 1045 | `$i = 0` left out | 46 | GitLab's first five are not asked first |
| sh034 | `leads_out` 3447 | `&&` → `\|\|` | 6 | a link into a bigger checkout of the source may pass for a clone; not followed to its end |
| sh070 | `ours` 1586 | `$adding` → `$with` | 90 | a copy known to be another skill is looked at anew |
| sh117 | `understand` 833 | 1 → 0 | 104 | an address with `..` is refused in words, and then gone on with |
| sh087 | `into_wanted` 3694 | `-s` → `-e` | 2 | an empty reason in the dialogue, if a skill is everywhere already |
| sh137 | `make_known` 2976 | 1 → 0 | 1 | a shell's file that cannot be made passes for made |
| sh149 | `see_out` 2324 | `$d` → `$was` | 7 | the wrong folder in a message; never run |
| sh126 | `survey` 3417 | `continue` → `break` | 59 | after a place that cannot give way, those behind it in the list are not looked at |
| sh167 | `what_it_has` 1914 | a case left out | 5 | which old version a copy is, is known less exactly (by reading) |
| sh118 | `several_picked` 4438 | `continue` → `break` | 2 | Esc leads one step too far back |
| sh128 | `disable_one` 3974 | quotes left out | 32 | a name with a blank: a complaint of grep |
| sh018 | `in_place` 2925 | `-e` → `-f` | 118 | a folder of the program's name in `~/.local/bin` |
| sh022 | `go_to` 2484 | `git_says=` left out | 8 | git's words land elsewhere |
| sh031 | `heed_break` 4157 | `calm` left out | 28 | Ctrl+C leaves the moving sign on the screen |
| sh079 | `wait_ends` 1751 | `> 0` → `> 1` | 118 | three hours longer with `--safe-days 1` |
| ps033 | `Enable-One` 3360 | `Assert-NotBroken` left out | 102 | a Ctrl+C at the very end is not heeded |
| sh068, ps036 | `misused`, `Stop-NoneThere` | error stream → output | 3, 13 | H-13 |

**Nothing that anybody could see** (judged by reading, not by trial): sh001, 004, 006, 010, 011, 023, 026, 035, 038, 039, 057, 060, 061, 065, 081, 082, 085, 090, 108, 109, 112, 122, 129, 152, 154, 165, 168, 170; ps007, 008, 013, 042, 044, 055, 062.

sh179, for macOS only, lived on Linux and was caught on macOS.

**The chosen ones**: lived: the 10 of H-1; the file of the shell (H-5); the hanging dialogue on Windows (H-2); every `-LiteralPath` (H-9). Caught: the hanging dialogue on Linux by 2 of 5, `install` hanging at its end by 2 of 3.

**Held worst**, by what lived and what never runs: the scheduler's settings; "no answer" inside the search and the survey; several skills at once in the dialogue (`enable_all`, `everyone`, `several_picked`, `enable_many`); the source that was written down. Held best: what places, moves away and puts back files; the texts; the choice by the log.

