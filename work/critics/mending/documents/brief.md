# The documents: true, complete, short

Read `../common.md` first. Given by the lead on 2 January 2027.

What it is for: README is the face of the project and the exact promise to its users; SECURITY.md is what careful people read before they let a program install things in silence; `ARCHITECTURE.md` and `docs/` are read again and again by agents that know nothing else. In two days the mending has changed the behaviour in some hundred places, and nobody has looked at the documents as a whole since.

## Yours

C-1, C-2, C-5, C-9, C-13, C-15, C-17 to C-23; D-1, D-6, D-8, D-10, D-12 to D-15; A-13; G-7, G-10; N-11; `work/critics/own-skill/report.md`, "For the others: README and the program's answers", as far as it speaks of README; every line of `../plan.md`, "Left over from the finished pieces", that begins with `documents`; and what the menders propose in their reports for README, SECURITY.md, `ARCHITECTURE.md` and `docs/`: `work/critics/mending/{memory,drift,source,computer}/report.md` of the main checkout (not in git).

## Two steps

1. **While `answers` is at work** (texts of the commands, the dialogue, the structure behind them): README, SECURITY.md, CHANGELOG, their Russian text, and every document but `docs/commands.md` and `docs/dialogue.md`. Where a sentence hangs on what `answers` is still to build, take it from its brief (`../answers/brief.md`) and mark it in your state file.
2. **When `answers` is merged** (the lead writes): hold all sentences against what the program does then; `docs/commands.md` and `docs/dialogue.md` (D-10, D-12); our own skill, `skills/skill-refresher/SKILL.md` (a new version at once is had by `install`; what else has changed), measured as `docs/testing.md` says, on a few tasks only; README's picture, made anew if the dialogue looks different (`tests/picture.py`).

## Decided

- **README keeps its build and its tone**; it is written anew before 1.0 in a session of its own. Until then every sentence has to be true, and it does not grow: 437 lines now. For what comes in, something goes: what is said twice, what nobody would miss, what the answer of the program says by itself at the right moment. First what the program does for the reader, then the exceptions; plain words, no names from the code, nothing that frightens people off skills, nothing that only soothes.
- **The rule for the wait** (the developer's word of 2 January): `enable` always waits, `install` never does. So "Need a new version right now" names `install` with the address, which leaves the wait as it is; `--safe-days 0` and back is no longer advised anywhere; "If the updates of the skill are enabled already" loses its first point. Only "Install into other programs" in the interactive mode gives a new place the version that the others have.
- C-1, C-2: said where the promise stands, in README and SECURITY.md: `install` brings today's version, and puts the author's files back.
- C-5: the program itself waits 2 days whatever number is set for the skills; a command from the web brings the present one at once.
- C-15: no more than is known: a forgery is often noticed by then.
- G-7: the chapter for agents begins with the choice: the skill is there already: `enable NAME`; it is new: `install ADDRESS` with the programs or `--for-all`. Each command whole, as it can be copied.
- N-10: the program does not look into subfolders of a program's folder of skills, where some (Hermes Agent) keep their own, which they renew themselves. In one sentence, without praise or blame.
- **`ARCHITECTURE.md` under 150 lines**, this being what everybody is given at every start: what only one part needs goes to its document in `docs/`; nothing that is needed is lost. The same look at `CLAUDE.md`: `SECURITY.md` into the map (D-14). Its rules are changed only on the developer's word: D-1 and D-15 stay proposals in your report, worded so that they can be taken over.
- **CHANGELOG, 0.8.1**: a few loud points that make one want the version, no fixes, no details (the developer: «нужны только громкие и продающие пункты»). To be weighed: updates through a proxy; skills in a folder that is a link into one's own repository are updated too; a new version at once by `install`; what else is worth it. C-23 is a word.
- The public text says what holds, never how somebody could be attacked; what is known and left open stays in `local/critics/left-open.md`.

## Where it is easy to go wrong

- Hold each sentence against the program, not against the report that proposes it: try it in a made-up home where you can (`../common.md`).
- A sentence about `install` is mostly true of the interactive mode only in part, and the other way round; macOS, Linux and Windows differ; a clone differs from an ordinary folder.
- One thing by one word, in README, in SECURITY.md, in our skill and in the program's answers: the words are in `docs/commands.md`.
- README's commands are run by the tests and copied by weak agents: no command changes its form.

## Result

- On your branch: everything above, in commits that can be read. README.md and `work/release/readme/readme-ru.md` change together: the developer reads the Russian one, so it has to be good Russian, not a translation word for word.
- `work/critics/mending/documents/for-the-developer.md` of the main checkout, in Russian: every passage of README, SECURITY.md and CHANGELOG whose meaning has changed, «было» and «стало» in short, by chapters, with the reason in a few words; what is only worded better is not listed. Nothing of README goes out before the developer has agreed.
- At the end `ARCHITECTURE.md`, and each document of `docs/` that you have changed much, is read by an agent that has seen neither the old text nor this brief: what is superfluous, what is missing, what is not true.
- The report as `../common.md` says.
