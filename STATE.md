# State

**In progress:** the item `ready-for-strangers` (0.8.0), on the branch of that name, in this checkout.

**0.7.0 is in `main`** since 1 January 2027, 00:38 (`9999de4`), by the developer's word («0.7.0 как пройдут тесты можно отправлять, да»). No release, no tag, no announcement. GitHub's run on `main`: 53034795417, under way at 00:45; README's commands run against the real `main` there for the first time. Its result is owed to the developer.
What had failed on macOS until then: first two lines of the sh script that the awk of macOS refuses (`003309d`), then one check of the tests, not the program (`be27552`): launchd lets go of the old task before it refuses the new one, and takes it again at the next login.

## With the developer

**Waiting for their answer, not urgent** (asked on 31 December, before midnight), both for 0.8.0; to be asked again in full, not by a reference:
1. The proxy on macOS and Linux. The scheduler's start does not know the shell's `https_proxy`. Proposed: enabling notes its address, as it notes the folders that a variable moves, and every start uses it; if the address holds a password it is not noted, and the program says what to do (a line in `~/.curlrc`). The other way: only the warning. The question: «Запоминать адрес прокси, если в нём нет пароля?»
2. The Russian texts of what goes into README, and of `SECURITY.md`: `work/ready-for-strangers/readme/draft-ru.md`. The question: «Напишите, что поправить, или что всё подходит». `SECURITY.md` is on the branch already, in English; README is not touched before their word. What they change goes into `README.md` and into the whole Russian text, `work/ready-for-strangers/readme/readme-ru.md`, part by part.

**Not told to them yet:** `ARCHITECTURE.md` has 196 lines and should have about 150. I shorten it at the end of 0.8.0, by moving details into `docs/`.

**`D:\sr-sbml8_o9`**, four empty folders left by a broken-off test: only a person may delete it (Claude Code's own safety check). The developer has been told twice and has the command.

## Who is working

- **The dialogue keeps to one place** (the first piece of 0.8.0): the agent `a5be8ca758be1c562` (Opus), in this checkout; `work/ready-for-strangers/in-place/brief.md`. It is in charge of the whole piece, its review too, and reports once. The scripts and `tests/` are its own meanwhile. Built and committed (`8a01bbe`, `6b85e45`); under way: the second look of its reviewer and the whole suites.

## 0.8.0: what is done and what is left

- Done on the branch: `SECURITY.md`, the form for reports, `windows-2022` in the tests (its trial has passed), the notice in `LICENSE`.
- When the agent has reported: accept the piece (the list of files, the key places, `screens.md`, a trial by hand); merge `main` into the branch, for the correction of the test (`be27552`); push, look at GitHub's run; show the developer some screens and how to try it from this checkout.
- Then the rest of the item in `ROADMAP.md`: the proxy (waits for the answer), `status` on a new version of the program and on a last check long ago, "No skills were found", `install` of a skill that its author has deleted, its own renewal from the real repository, README with a picture (waits for the answer).

## Owed

- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md` and `local/test-in-wsl.sh`.
