# Brief: a fresh look at the code of skill-refresher

You are the architecture critic. You have not seen the work on this code, and that is the point: say what you see, not what you think is wanted. "This is right as it is" is as good an answer as any other.

## What it is for

With version 0.6.0 both scripts have doubled: `skill-refresher.sh` from 1,759 lines to 3,410, `skill-refresher.ps1` from 1,894 to 3,612. The developer has agreed to have the code looked at from outside. From your critique they and the lead decide
what is reworked before the first release, and which rare cases are given up. Nothing is changed by you.

## What to read

- `README.md`: the promises. `ARCHITECTURE.md` and `CLAUDE.md` you have been given. `docs/folders.md`, `docs/choice.md`: why the two hardest parts are as they are. `docs/research.md`: what is known of how often something happens. `docs/testing.md`. `ROADMAP.md`: `one-way-to-find`, `less-code`, `loose-ends`.
- The scripts of commit `feb0b1b` (`git show feb0b1b:skill-refresher.sh`): give line numbers of that commit, for the checkout is being worked in. Read the sh script whole, the twin where it matters or differs. One rule is being changed at this moment, `none_fits` (when a version counts as found): pass over it.
- For how rare a case is: `work/second-version/paths/findings.md` and `config.md` (chains of events that were tried), `git log main..dialogue` (what came in with 0.6.0 and why).

## What is settled

- Two scripts in two languages, each native to its systems: people have to install nothing. The two are not to become one.
- Each is one file that can be started straight from the web (`curl … | sh`, `irm … | iex`), and that renews itself. No dependencies.
- What the program is for, the wait of two days, one task of the scheduler for each skill, no log and no notifications.
Whatever else you think wrong, say so, a promise of README too: name the sentence.

## What to answer

1. **The structure.** Does it suit what the program does? Where is the same job done in several ways; where does one change force others; where does a function do several jobs or know too much; what is hard to understand without having been there? What is well made and should be left alone?
2. **What each capability costs.** A table: the capability or rare case; the lines that are there only because of it, in each script, counted and not guessed (say how you have counted); how often a user will meet it, with the source of that or "not known"; what happens to that user without it, at the worst; the sentence of README that would go. Take those
   that cost more than some 40 lines a script. Do not say which are to go: that is for the developer; say which you would look at first and why, and which look dear but are worth it.
3. **The form.** One file of 3,400 lines, some of them 400 characters long, read and changed by models. Does that hamper them, and in what? Would sources in parts, which one step puts together into the two files, be better, and what would that cost (the start from the web, the renewal, the tests, the reviews)?
4. **The two languages.** How far have the twins drifted apart? Is there double work that can be taken away without giving up either language?
5. **What to do, in which order.** At most seven steps, each with what it gains (lines, places to change, risk), what it costs, what may break and what would show that (`tests/test.py`, 1,138 checks; `tests/paths.py`, whole chains of events), and which steps make others needless.

## Constraints

- Change nothing in the checkout but this folder. Others work in it.
- The computer is busy with the last run of the tests: no suites, no more than one process of yours at a time. If you want to measure a start of the program, do it in a made-up home as `tests/test.py` does (`Home`), never in the user's own: nothing of the program is installed on this computer, and it has to stay so.
- No questions to the hosts: the 60 requests an hour are used up.
- Numbers: measured or counted, with the way you got them; else say "estimate".

## The result

`work/less-code/critique/critique.md`, in English, at most 220 lines: first ten lines that say it all, then the five answers. Commit it by name (`git commit … -- work/less-code/critique`, `[skip ci]` in the message), do not push. Your last message: the path, and the five most important sentences.
