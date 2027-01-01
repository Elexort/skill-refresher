# State

**In progress:** the item `ready-for-strangers` (0.8.0), on the branch of that name, in this checkout.

**0.7.0 is in `main`** since 1 January 2027, 00:38 (`9999de4`), by the developer's word («0.7.0 как пройдут тесты можно отправлять, да»). No release, no tag, no announcement. GitHub's run on `main` (53034795417) has passed on all systems, README's commands against the real `main` too; the developer has been told.
What had failed on macOS until then: first two lines of the sh script that the awk of macOS refuses (`003309d`), then one check of the tests, not the program (`be27552`): launchd lets go of the old task before it refuses the new one, and takes it again at the next login.

## With the developer

**Waiting for their answer, not urgent** (asked on 31 December, before midnight), both for 0.8.0; to be asked again in full, not by a reference:
1. The proxy on macOS and Linux. The scheduler's start does not know the shell's `https_proxy`. Proposed: enabling notes its address, as it notes the folders that a variable moves, and every start uses it; if the address holds a password it is not noted, and the program says what to do (a line in `~/.curlrc`). The other way: only the warning. The question: «Запоминать адрес прокси, если в нём нет пароля?»
2. The Russian texts of what goes into README, and of `SECURITY.md`: `work/ready-for-strangers/readme/draft-ru.md`. The question: «Напишите, что поправить, или что всё подходит». `SECURITY.md` is on the branch already, in English; README is not touched before their word. What they change goes into `README.md` and into the whole Russian text, `work/ready-for-strangers/readme/readme-ru.md`, part by part. Since 1 January it has a point 8, the command for Windows: to be told of in words.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who is working

Nobody but the lead. Since 5:38 on 1 January the chains that end the program at every step (`broken-…`) run on copies, on Windows and in WSL.

## 0.8.0: what is done and what is left

- Done, accepted and pushed (`efc02f4`): `SECURITY.md`, the form for reports, `windows-2022` in the tests, the notice in `LICENSE`, what to do about a bad version (`docs/program.md`), the dialogue in one place, the picture for README, the small things (`status` on a new version of the
  program, on a last check long ago and on a skill that has been taken away; `install` of a deleted skill; "No skills were found"; the program's own renewal tried from the real repository), a Ctrl+Z on macOS that passed for "Exit", `ARCHITECTURE.md` shortened to 134 lines with `docs/hosts.md` and `docs/commands.md` beside it.
- Checked at `efc02f4` or just before its last small change: the whole suites on Windows (1950) and in WSL with macOS's shell and awk (1961), no failure; 186 chains (`author`, `silent`, `refused`, `log`) held against the version before: no difference but the new sentence of `status`.
- **GitHub's run on `efc02f4`, 53059864839:** all passed but the job `defender`: a test that read a state while the scheduler's run was writing it got "Permission denied". The cause is in the
  Windows script: `[IO.File]::Replace` leaves no file there for 2 to 3 ms (longer with an antivirus), and whoever has it open makes the writing fail.
- **Mended after that** (ARCHITECTURE.md, "What somebody has open" and "Lock"; docs/folders.md, "What was broken off"; docs/program.md, "Easy to break"): a file is replaced in one step and whoever holds it is waited for; whoever ends his work on
  a skill finishes what a `disable` has left to him (`let_go`), so that a skill that is enabled and disabled by two starts at once is in the end either enabled, with its task, or gone without a trace; on macOS a run takes its own task off as the last
  thing of all; where the state cannot be taken away `disable` says so. On Windows only: with a home folder given by its short name (`NAME~1`) the program started itself without end (older than all this; found by the reviewer).
  New scenarios `a_state_in_use`, `disabled_at_a_bad_moment`, `disabled_while_it_is_enabled`, `its_own_name`, one in `tests/real.py` with the real scheduler (passed in WSL), each tried against scripts with the fault put in; 94 rounds of several
  commands at once, none odd. The places to end the program at are complete again (`killing()` in `tests/paths_folders.py`). The reviewer looked three times and has nothing of weight left.
  Checked so far: the whole suite on an earlier form of it, in WSL with macOS's shell and awk (1978) and on Windows (1967), no failure.
  The whole suite in WSL with macOS's shell and awk on the final form: 1993, no failure. **Still to come:** the chains, the whole suite on Windows, GitHub's run 53072657915 on `6aee2bf`: on macOS the line "a disabling that was broken off is
  finished by the next start of the scheduler", which can be tried only there.
- **README's command for a person on Windows has to be spelled otherwise**, on the developer's word (point 8 of `readme/draft-ru.md`). In that run's job `defender` it was refused as a trojan, `cmd /c powershell -NoProfile -Command "irm … | iex"`; everything
  else of the job passed, the scheduler's part too. Measured at once on 80 clean machines (`docs/research.md`; to repeat it: `work/release/antivirus/spellings.yml`): refused by `cmd /c` on 9 of 15, while the form of the commands for agents,
  `powershell -NoProfile -Command "& ([scriptblock]::Create((irm …)))"`, passed all 75 starts. Until it is changed the job `defender` fails now and then by this alone. To be changed together, for a test compares them: README, `Get-How` in the .ps1 and
  the answer of the sh script in Git Bash (both lose a branch), and in `docs/program.md` the first point of "Easy to break".
- GitHub shows the picture, and it moves there (looked at in a browser without a window). Its line in README, with the texts that wait for the developer's word:
  `<p align="center"><img src=".github/interactive-mode.svg" width="731" alt="skill-refresher in a terminal: it lists the installed skills; numbers choose pdf, two more programs to install it into and a wait of 2 days; pdf is then shown as ENABLED, updated automatically."></p>`
- Shown to the developer on 1 January, about 2:00: some screens, the command for a trial from the branch's public address, and one thing they had not decided: in the question of `install` for a skill that is enabled already "Nowhere else" stays, for there it is not the same as "back": missing files are put back, and copies that have come since are taken up.
  They still have 0.7.0. Once they have started a 0.8.0 from the branch, a later build of the same number does not take its place when it is started from the web: raise `VERSION` before another trial.
- **Left:** the proxy and README (both wait for the answers above), then 0.8.0 into `main` on the developer's word.

## Owed

- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
