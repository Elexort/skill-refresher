# State

**In progress:** the item `ready-for-strangers` (0.8.0), on the branch of that name, in this checkout.

**0.7.0 is in `main`** since 1 January 2027, 00:38 (`9999de4`), by the developer's word («0.7.0 как пройдут тесты можно отправлять, да»). No release, no tag, no announcement. GitHub's run on `main` (53034795417) has passed on all systems, README's commands against the real `main` too; the developer has been told.
What had failed on macOS until then: first two lines of the sh script that the awk of macOS refuses (`003309d`), then one check of the tests, not the program (`be27552`): launchd lets go of the old task before it refuses the new one, and takes it again at the next login.

## With the developer

**Their answer of 1 January, about 10:45** (word for word: `work/ready-for-strangers/developer.md`): the texts for README are fine; 0.9 is not begun before they say so, 0.8 is tried for longer, and what is mended meanwhile goes out as 0.8.1, 0.8.2 and so on
(`ROADMAP.md`); two questions, answered at once in the conversation: what happens if the address of the proxy changes, and what is in 0.8.0.

**Waiting for their answer** (asked on 1 January, about 11:00):
- The proxy on macOS and Linux, proposed anew after their question. The scheduler's start goes directly first, and by the noted address only if that fails; the address is noted anew at every start from a shell that has one, `status` too, and is not
  forgotten where the shell has none; one with a password is not noted, and the program says what to do (a line in `~/.curlrc`). If the address itself changes, updates stop until the next start from a shell, and `status` says that the last check was long ago.
- Whether 0.8.0 goes into `main` now, as soon as GitHub's tests have passed, and the proxy is made in 0.8.1. The question: «Отправить 0.8.0 в основную ветку, а прокси сделать в 0.8.1?»

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who is working

Nobody but the lead. In the background: the whole suites on Windows and in WSL, and GitHub's run of this push (53103209068).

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
- **README has the agreed texts** (1 January), its Russian text too, with the moving picture (GitHub shows it, and it moves there), and the command for a person on Windows is spelled as those for agents, in both scripts, README and `docs/program.md`:
  Windows Defender had refused the former one by `cmd /c` on 9 clean machines of 15, this one passed all 75 starts (`docs/research.md`). Tried: the dialogue opened by it in both PowerShells; README's advice for a fix at once, step by step; the scenarios that
  look at it, on Windows and in WSL with the shell and awk of macOS. The whole suites and GitHub's run: under way since 10:52.
- Shown to the developer on 1 January, about 2:00: some screens, and one thing they had not decided: in the question of `install` for a skill that is enabled already "Nowhere else" stays, for there it is not the same as "back": missing files are put
  back, and copies that have come since are taken up.
- **Their trial.** They still have 0.7.0. The command given to them at 2:00 (`irm …/ready-for-strangers/… | iex`) was wrong: it puts in what is on `main`. The right one starts the file of this checkout (`docs/testing.md`). Once they have 0.8.0, a later
  build of the same number does not take its place by a start: raise `VERSION` before another trial. Two days after the last 0.8.0 is on `main` it comes by itself.
- **Left:** 0.8.0 into `main` on the developer's word, then the item is closed and its folder with it; the proxy, if they agree, as 0.8.1.

## Owed

- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
