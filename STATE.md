# State

**In progress:** the item `ready-for-strangers` (0.8.0), on the branch of that name, in this checkout.

**0.7.0 is in `main`** since 1 January 2027, 00:38 (`9999de4`), by the developer's word («0.7.0 как пройдут тесты можно отправлять, да»). No release, no tag, no announcement. GitHub's run on `main` (53034795417) has passed on all systems, README's commands against the real `main` too; the developer has been told.
What had failed on macOS until then: first two lines of the sh script that the awk of macOS refuses (`003309d`), then one check of the tests, not the program (`be27552`): launchd lets go of the old task before it refuses the new one, and takes it again at the next login.

## With the developer

**Waiting for their answer, not urgent** (asked on 31 December, before midnight), both for 0.8.0; to be asked again in full, not by a reference:
1. The proxy on macOS and Linux. The scheduler's start does not know the shell's `https_proxy`. Proposed: enabling notes its address, as it notes the folders that a variable moves, and every start uses it; if the address holds a password it is not noted, and the program says what to do (a line in `~/.curlrc`). The other way: only the warning. The question: «Запоминать адрес прокси, если в нём нет пароля?»
2. The Russian texts of what goes into README, and of `SECURITY.md`: `work/ready-for-strangers/readme/draft-ru.md`. The question: «Напишите, что поправить, или что всё подходит». `SECURITY.md` is on the branch already, in English; README is not touched before their word. What they change goes into `README.md` and into the whole Russian text, `work/ready-for-strangers/readme/readme-ru.md`, part by part.

**Not told to them yet:** `ARCHITECTURE.md` has 196 lines and should have about 150. I shorten it at the end of 0.8.0, by moving details into `docs/`.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who is working

On the branch `ready-for-strangers`, in this checkout; it reports once.
- **The small things of 0.8.0** (`status` on a new version of the program and on a last check long ago, `install` of a deleted skill, "No skills were found", the program's own renewal from the real repository): the agent `ae00eaa790081c9d6` (Opus), `work/ready-for-strangers/small/brief.md`. The scripts and `tests/` are its own meanwhile.

## 0.8.0: what is done and what is left

- Done on the branch: `SECURITY.md`, the form for reports, `windows-2022` in the tests, the notice in `LICENSE`, what to do about a bad version (`docs/program.md`), and **the dialogue in one place** (`8a01bbe` to `ce8acaf`; the agent's screens: `work/ready-for-strangers/in-place/screens.md`).
- The dialogue in one place is accepted: read, tried by me in the engine of Windows Terminal too (a pseudo console, low and narrow windows, long texts above: nothing of anybody else's goes). Changed by me after it: whoever leaves the question of `install` is told that nothing was changed (`7ce8580`).
- **GitHub's run on `186dfc3`: 53043798143**, begun at 01:49 on 1 January. If it finds something in the scripts, the agent on the small things mends it.
- **The moving picture for README** is made and accepted (`17d9f02`: `tests/picture.py`, `.github/interactive-mode.svg`), and sent to the developer. Left, when the scripts are free: make it anew; a scenario in `tests/test.py` that tells when it no longer shows what the program shows (`picture.py --check`, the number of the version left out);
  look how GitHub shows it after the push; its line in README, with the texts that wait for the developer's word:
  `<p align="center"><img src=".github/interactive-mode.svg" width="731" alt="skill-refresher in a terminal: it lists the installed skills; numbers choose pdf, two more programs to install it into and a wait of 2 days; pdf is then shown as ENABLED, updated automatically."></p>`
- Shown to the developer on 1 January, about 2:00: some screens, the command for a trial from the branch's public address (it serves `186dfc3` as long as nothing newer is pushed; it takes the place of their 0.7.0), and one thing they had not decided: in the question of `install` for a skill that is enabled already "Nowhere else" stays, for there it is not the same as "back": missing files are put back, and copies that have come since are taken up.
- Left after the two agents: the proxy and README (both wait for the answers above), `ARCHITECTURE.md` shorter, then 0.8.0 to the developer.

## Owed

- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
