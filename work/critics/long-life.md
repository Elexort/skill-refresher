# Long life and load (L)

## In short

Looked at: 0.8.1 of the branch `critics`, over seven made-up lives with a model of README's promises beside them (sh: six of 365 days, seeds 11 to 16, 14,456 starts, 1,289 versions put in, 152 starts killed; Windows: 75 and 70 days, seeds 21 and 22, 969 starts, 87 versions, 25 killed), by measurements of load, and by the setting up of the tasks.
The long life is sound: no version came early, none was forgotten, no skill stopped by itself, no edit was lost, a state stays near 1 KB.
The load on Linux is next to nothing even with 50 skills. On Windows it is linear and noticeable from some ten skills on, and three things there make it larger than it has to be (L-1 to L-3).
GitHub's 60 questions an hour are enough on an ordinary day for any number of skills; only a day on which more than 30 skills change at once is too much, and then everyone gets their turn within days.
No finding of weight 1 or 2.

## Findings

**L-1 (3) Windows: our daily starts push everything else out of PowerShell's log of the computer.** *How*: one skill in a made-up home, the daily start and a second one on the same day; then the events of `Microsoft-Windows-PowerShell/Operational` with the number of each process. *Came*: 54 and 52 records, 1,406 and 1,394 KB, nearly all of level "Warning". The log is a ring of 15 MB (its usual size), so eleven starts fill it. Each skill starts twice on a day with a login, and the second start, which has nothing to do, writes as much as the first: with six skills the log reaches back one day, with 20 some hours. It is where an administrator, or whoever clears up after a break-in, looks for what PowerShell did. *Should*: "Stays out of your way" (README). `docs/research.md` ("Guards") knows the 1.3 MB for each start and `docs/program.md` says why the words that cause it stay; what it comes to with several skills is said nowhere. *Both scripts?* Windows only. *Where*: the task's command (`Register-Task`), `Invoke-Run`. *What to do*: let the task start a small script that looks at the day in the state and only then loads the large one: this halves it, and saves the 0.7 s of processor of the second start too. One start for all skills would end it. Some dozen lines and a new form of the task; the second is a change of the architecture.

**L-2 (3) Windows: where no host answers, every skill keeps a PowerShell in memory for eleven minutes.** *How*: ten skills enabled, `world.instead = lambda a: 'silent'`, the ten daily starts at once, with the real pauses (the tests' own `Start-Sleep` taken out). *Came*: after 25, 75 and 95 s all ten are alive and only wait: 552 MB of private memory in use, 886 MB committed, so 55 and 89 MB for each skill. By reading it is the same when GitHub refuses. By the tasks' spacing (20 s after login, 15 minutes at noon) some 35 of 50 would wait at the same time: 1.9 GB in use (reckoned, not tried). sh: ten starts, 29 MB in all. *Should*: "Stays out of your way"; a laptop without a network is an everyday thing. *Where*: `Invoke-Run`, `$Pauses`. *What to do*: only one start waits, whoever gets the program's lock, and then does the check for all skills that have not had theirs today; the others end. A function.

**L-3 (3) Windows: the starts after login are no longer spread once the tasks have been made anew.** *How*: five skills enabled one after another, the stand-in for the scheduler (`TASKS` in `tests/test.py`, `Register-ScheduledTask`) made to write down `$($Trigger[0].Delay)`. *Came*: 0, 20, 40, 60, 80 s. Then the wait of each changed by `enable sN --safe-days 3`: 80 s for all five. The same when the state's `task` is set back to 1 and the daily start runs: every copy that is installed today gets there by itself with 0.8.1, for `$Task` is 2 now. *Should*: the comment there: "not all at once: each start costs a second of the processor". With ten skills 15 s of processor and 1.3 GB come at one moment, 180 s after login. And from 31 skills on all of them start later than ten minutes after login: a computer that is on for ten minutes a day then updates none (by Microsoft's documentation a missed noon is made up only after ten minutes too); `status` does say so after a week. *Both scripts?* sh has no spacing and needs none (see the table). *Where*: `Register-Task`: 20 s times the number of all *other* enabled skills. *What to do*: the place of the skill in the sorted list of the enabled ones in place of their number, and a limit of some minutes. One line.

**L-4 (4) Skills of one collection ask for the same list again and again.** *How*: 30, 50 and 100 skills of one repository, one push changes them all; 60 counted questions an hour; a start for each skill a day. *Came*: each asks two counted questions when it sees the version and two when it puts it in, all of them for the same repository. 30 skills: exactly 60, all in time. 50: 20 are refused on the first day, 30 are put in on day 3 and the rest on day 4. 100: day 3 to day 6. Nobody is left out, and `status` says "GitHub asks to wait until …". For that hour nothing is left for the person's own `enable` and `install`, nor for other tools at the same address. *Should*: no promise is broken but the day. *Both scripts?* tried in sh; the twin asks the same by reading. *Where*: `moment`, `current`; the third attempt comes after eleven minutes, though the host has said when it will answer again (`limit`). *What to do*: a refused start could wait until that time (on Windows only together with L-2). Keeping the list for the other starts of the hour would need two questions in place of 200. A function; not urgent, 30 skills that change on one day are rare.

**L-5 (4) What was moved away is listed for ever where nobody clears the folder for temporary files.** *How*: a year in which the person edits a file of one skill some ten times. *Came*: seven to nine lines "Moved out of the skill's folder in …: ref.txt. Now in …" for this one skill at every `status`, and as many in the note, the oldest eleven months old. On Linux the system clears them after 30 days; `/var/tmp` of macOS and `%TEMP%` of Windows are hardly ever cleared (`docs/research.md`). *Where*: `status`, `still_away` and their twins. *What to do*: `status` names only the last one of a folder and refers to the note for the others. A few lines.

**L-6 (4) macOS and Linux: a start that is killed leaves its folder `tmp.XXXXXXXXXX` behind, and nobody can tell whose it is.** *How*: starts killed by signal 9 at random moments. *Came*: one folder for most of them (37 after 43 kills), never cleared by a later start. Windows leaves nothing. Only a power cut does this, and the system clears `/tmp`. *Where*: `T=$(mktemp -d)`. *What to do*: a name with the program's in it. One line.

## Held

- **The wait.** None of 1,376 versions came before its two days were over (less the three hours that `docs/hosts.md` explains), by the log of GitHub, GitLab and Codeberg, through withdrawn versions, rewritten histories, moved folders, broken connections, refusals, weeks switched off, and a clock of the computer that was wrong by -400 to +4000 days.
- **Nothing is forgotten.** With a check at noon (seeds 11, 13, 15, 22: 742 versions) all but five were there at the first good check after two whole days, and those five at the next; I put them down to the counting in whole days (below) and to bad days before, and did not look at each. After bad days or weeks off the next good check put things right, with no help.
- **`status` was true** at each monthly look (seeds 13 to 16, 21, 22): never "up to date" for a skill that was behind, and an author's removal was named.
- **Killed halfway** (177 times): the next start finished it; no `.skill-refresher` left in a skill's folder, no lock in the way.
- **The person's files** (the same seeds): each edit was still in place or had been moved away; the file of theirs in the clone stayed.
- **A skill deleted everywhere** was disabled 31 days after the first check that missed it, task and folder gone.
- **A skill that its author removes and brings back** went on by itself each time.
- **The program's own renewal**: 47 times in sh and twice on Windows, never early, the states untouched; of many starts at once one asks and renews.
- **Nothing grows**: a state has 0.8 to 1.4 KB after a year as after a month, the program's folder 24 to 30 entries.
- **Linux, 50 skills at once**: two to four seconds and all is quiet.
- **Ordinary days and GitHub**: no counted question at all, for 1 or 100 skills: only the latest commit, and its feed if that is new.

## Meant, and still odd

- The days before the first look are counted in whole ones (`docs/hosts.md`). Whoever starts the computer at odd times therefore waits longer than README's "installed at the first check": seen 0.9 days after it came, a version is due 2.8 days after it came, not 2. In the lives with odd times the middle was 2.9 to 3.0 days, and in one of them (seed 16) 83 of 212 versions came after three or more, bad days and days off among the reasons. With a check at noon: 2.6 to 2.7. `status` names the later time, so nobody is misled.
- A second start on the same day costs half of a full one on Windows, for PowerShell has to read the whole script before it can look at the date.

## Not looked at

- 10 and 50 starts at once on Windows: the computer was in use, so one and two were measured and the rest reckoned; the cost was linear. `load.py 10,50` on a free computer would show it.
- The real schedulers: a laptop asleep at noon, made-up starts after waking, whether the 15 minutes at random hold for a missed noon. What stands below is by their documentation. macOS at all.
- A fan, a flash of a window: nothing was seen of a window, but the real task was not started.
- How many questions to git GitHub bears from one address: the real hosts were not asked.

## Load

One start for each skill, all at once, each skill from a repository of its own with nine small files in two programs, each answer of a host 0.2 s late. Linux: WSL, nobody else at work, held to 8 processor threads, one round; "nothing new" there has the program's own first look at its repository in it, four questions, two of them counted, which fall away on the next days. Windows: the computer was busy (50 to 75 %), below normal priority; each value is the middle of three rounds. Memory on Linux is what is really in use, on Windows what is committed.

| | processor | until quiet | processes at most | memory | questions, of them counted |
|---|---|---|---|---|---|
| **Linux**, 1 skill, nothing new | 0.4 s | 1.6 s | 7 | 11 MB | 6, 2 |
| 10, nothing new | 2.1 s | 1.5 s | 33 | 53 MB | 15, 2 |
| 50, nothing new | 11 s | 1.8 s | 147 | 226 MB | 55, 2 |
| 50, second start of the day | 1.5 s | 0.2 s | 63 | 77 MB | none |
| 50, all see a new version | 18 s | 3.3 s | 176 | 234 MB | 451, 100 |
| 50, all put it in | 29 s | 4.2 s | 210 | 229 MB | 301, 100; 366 KB |
| 50, the program renews itself | 11 s | 2.2 s | 158 | 223 MB | 56, 2; 307 KB |
| **Windows**, 1 skill, nothing new | 1.5 s | 1.9 s | 2 | 131 MB | 2, 0 |
| 1, second start of the day | 0.7 s | 0.7 s | 2 | 104 MB | none |
| 1, sees a new version | 1.8 s | 3.6 s | 2 | 133 MB | 10, 2 |
| 1, puts it in | 2.0 s | 3.5 s | 2 | 137 MB | 7, 2 |
| 1, the program renews itself | 1.9 s | 3.4 s | 2 | 164 MB | 7, 2; 325 KB |
| 2, nothing new | 3.0 s | 1.9 s | 4 | 261 MB | 3, 0 |
| *10, reckoned, a whole day* | *22 s* | *spread* | | *1.3 GB if at once* | |
| *50, reckoned, a whole day* | *110 s* | *spread* | | *6.5 GB if at once* | |

On an overloaded computer the same 50 starts in WSL took 20 to 48 s and up to 690 s of processor. That was not the program: 50 shells that only start small programs did the same, nine tenths of it inside the system.

**Which computer gets its updates?** By the documentation of the schedulers:

- Asleep at noon: after waking, on all three systems; on Windows after another ten minutes.
- On for ten minutes a day: Linux and macOS at login. Windows at login too, with up to 30 skills (L-3). If it only wakes and nobody logs in, a missed noon on Windows comes too late for it.
- Never logged out: at noon. If that one fails, for eleven minutes, the next is a day later.

**What a person would mind**, and what makes it smaller: on Windows the memory while there is no network (L-2), the log (L-1) and ten PowerShells at one moment after login (L-3). All three, and the questions of L-4, come from one start for each skill; a single start for all would cost little more than one skill does now, in place of 22 s of processor a day for ten (reckoned, not tried), but would give up the switch for each skill in the system's scheduler.

How the lives were made: a program of 200 lines on the recipe of the tests, with a `date` of its own in PATH for the clock of the computer (sh), 9 % of a new version a day for each skill, 3 % withdrawn, 1 % rewritten, 4 % that bad days begin, 1 % that weeks off begin, in some 5 % of the starts killed. It is not kept in the repository; if it is wanted for the time after the mending, it is among the temporary files of this critic (`year.py`, and `load.py`, `measure.py`, `limit.py`, `offline.py`, `delays.py`, `pslog.py`).
