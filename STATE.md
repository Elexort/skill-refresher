# State

**In progress:** the item `ready-for-strangers` (0.8.0), on the branch of that name, in this checkout.

**0.7.0 is in `main`** since 1 January 2027, 00:38 (`9999de4`), by the developer's word («0.7.0 как пройдут тесты можно отправлять, да»). No release, no tag, no announcement. GitHub's run on `main` (53034795417) has passed on all systems, README's commands against the real `main` too; the developer has been told.
What had failed on macOS until then: first two lines of the sh script that the awk of macOS refuses (`003309d`), then one check of the tests, not the program (`be27552`): launchd lets go of the old task before it refuses the new one, and takes it again at the next login.

## With the developer

**Waiting for their answer** (asked on 31 December, before midnight, and again in full on 1 January, 7:25), both for 0.8.0:
1. The proxy on macOS and Linux. The scheduler's start does not know the shell's `https_proxy`. Proposed: enabling notes its address, as it notes the folders that a variable moves, and every start uses it; if the address holds a password it is not noted, and the program says what to do (a line in `~/.curlrc`). The other way: only the warning. The question: «Запоминать адрес прокси, если в нём нет пароля?»
2. The Russian texts of what goes into README, and of `SECURITY.md`: `work/ready-for-strangers/readme/draft-ru.md`. The question: «Напишите, что поправить, или что всё подходит». `SECURITY.md` is on the branch already, in English; README is not touched before their word. What they change goes into `README.md` and into the whole Russian text, `work/ready-for-strangers/readme/readme-ru.md`, part by part. Since 1 January it has a point 8, the command for Windows: to be told of in words.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who is working

Nobody but the lead, and nothing runs in the background.

## 0.8.0: what is done and what is left

- Done, accepted and pushed (`efc02f4`): `SECURITY.md`, the form for reports, `windows-2022` in the tests, the notice in `LICENSE`, what to do about a bad version (`docs/program.md`), the dialogue in one place, the picture for README, the small things (`status` on a new version of the
  program, on a last check long ago and on a skill that has been taken away; `install` of a deleted skill; "No skills were found"; the program's own renewal tried from the real repository), a Ctrl+Z on macOS that passed for "Exit", `ARCHITECTURE.md` shortened to 134 lines with `docs/hosts.md` and `docs/commands.md` beside it.
- **The last piece, `6aee2bf`** (ARCHITECTURE.md, "What somebody has open" and "Lock"; docs/folders.md, "What was broken off"; docs/program.md, "Easy to break"), begun because a test at GitHub got "Permission denied" from a state that was just being
  written: a file is replaced in one step and whoever holds it is waited for; whoever ends his work on a skill finishes what a `disable` has left to him, so that a skill that is enabled and disabled by two starts at once is in the end either
  enabled, with its task, or gone without a trace; on macOS a run takes its own task off as the last thing of all; where the state cannot be taken away `disable` says so. On Windows, with a home folder given by its short name (`NAME~1`), the program
  started itself without end (older than all this; found by the reviewer, who has looked three times and has nothing of weight left).
  Checked at that commit: the whole suites in WSL with macOS's shell and awk (1993) and on Windows (1988), no failure; the program ended at every step, 64 chains in WSL and 60 on Windows, none odd; 94 rounds of several commands at once at one skill;
  each new scenario against scripts with the fault put in. GitHub's run 53072657915: all systems passed, the scheduler's part too: both macOS (2046), ubuntu (2038), windows-latest (2041), windows-2022 (2038); only `defender` failed, by README's command alone (next point).
  Before that, at `efc02f4`: 186 chains (`author`, `silent`, `refused`, `log`) held against the version before, no difference but the new sentence of `status`.
- **README's command for a person on Windows has to be spelled otherwise**, on the developer's word (point 8 of `readme/draft-ru.md`). In that run's job `defender` it was refused as a trojan, `cmd /c powershell -NoProfile -Command "irm … | iex"`; everything
  else of the job passed, the scheduler's part too. Measured at once on 80 clean machines (`docs/research.md`; to repeat it: `work/release/antivirus/spellings.yml`): refused by `cmd /c` on 9 of 15, while the form of the commands for agents,
  `powershell -NoProfile -Command "& ([scriptblock]::Create((irm …)))"`, passed all 75 starts. Until it is changed the job `defender` fails now and then by this alone. To be changed together, for a test compares them: README, `Get-How` in the .ps1 and
  the answer of the sh script in Git Bash (both lose a branch), and in `docs/program.md` the first point of "Easy to break".
- GitHub shows the picture, and it moves there (looked at in a browser without a window). Its line in README, with the texts that wait for the developer's word:
  `<p align="center"><img src=".github/interactive-mode.svg" width="731" alt="skill-refresher in a terminal: it lists the installed skills; numbers choose pdf, two more programs to install it into and a wait of 2 days; pdf is then shown as ENABLED, updated automatically."></p>`
- Shown to the developer on 1 January, about 2:00: some screens, and one thing they had not decided: in the question of `install` for a skill that is enabled already "Nowhere else" stays, for there it is not the same as "back": missing files are put
  back, and copies that have come since are taken up.
- **Their trial.** They still have 0.7.0. The command given to them at 2:00 (`irm …/ready-for-strangers/… | iex`) was wrong: it puts in what is on `main`. The right one starts the file of this checkout (`docs/testing.md`). Once they have 0.8.0, a later
  build of the same number does not take its place by a start: raise `VERSION` before another trial. Two days after the last 0.8.0 is on `main` it comes by itself.
- **Left:** the proxy and README (both wait for the answers above), then 0.8.0 into `main` on the developer's word.

## Owed

- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
