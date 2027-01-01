# Brief: a wave of critics over the whole program

You are in charge of this piece: you start the critics, check what they find, and report once. Nothing of the program is changed. Keep `state.md` in this folder from the first minute on: which critic has which task, which are done, where their results lie.

## What for

The developer, 1 January 2027: «Предлагаю для 0.8.1 запустить целую волну критиков, архитектурного, вычитывальщика текст ответов на консистентность, проверки на странное поведение, на заявленный функционал, и еще разных. Хочу сейчас найти все проблемы, все начинать уже отполировывать прежде чем другой проект начнет использовать этот проект. В рамках 0.8.x
починим проблемы, добавим недостающие фичи, отполируем базово насколько возможно из тестов и тепличных условий, и 0.9 уже пойдет собирать случаи реального использования».

So: as whole a picture as can be had without real users of what is wrong, rough, unclear, untrue, superfluous or missing, each thing with its proof, so that it can be mended and added in 0.8.x.

## What is looked at

Version 0.8.1 as it is about to be: the worktree `~/source/repos/skr-critics`, branch `critics` (`next` with the branches `proxy` and `after-antiviruses` merged as they were at 13:50). On the second one an agent still changes how PowerShell is started (`RemoteSigned` in place of `Bypass`: the task, the starters): do not judge that place. When the two are finished the lead tells you, and you take them in by a merge.
Run the whole suites once before you begin (`CLAUDE.local.md` of the main checkout says how), so that the critics stand on firm ground.

## The critics

Fifteen views. Merge, split or sharpen them as you see fit, but leave none out without saying so. Independent of each other: none is told what another has found. Word each task neutrally ("what does it do when …, and is that what a person would expect?", not "find the faults in …"); one who finds nothing says so, and nobody is asked for a number.

*Who read*
1. **Architecture.** Both scripts and the tests whole. How well does the structure carry what the program does; which mechanisms of `ARCHITECTURE.md` are followed, passed by, doubled; what is more complicated than the task needs, and what would a simpler form lose; where is a change risky, and why; dead code; what makes the tests slow or brittle. What would the three things that come next touch: back to the version before, choosing from a collection, offering the
   skill for agents once a month?
2. **Security and privacy.** What can each of these do: the author of a skill that is enabled; the owner of a repository that turns up in the search; another user of the computer; whoever puts odd files or links into a skill's folder; whoever can answer in a host's place; whoever gets at our own repository? What leaves the computer, and to whom, names of private skills too? Everything tried, not only thought.
3. **Documents for models.** `CLAUDE.md`, `ARCHITECTURE.md`, `docs/`: what is untrue, superfluous, missing for somebody who begins a change tomorrow? Tried out too: one who has seen nothing plans two or three real changes by the documents alone; do they find the right places?
4. **Completeness.** For a person after a month, for the author of a skill, for an agent: what is missing, what is superfluous? What have comparable updaters (of systems, editors, browsers, packages, other tools for skills) that is not here, and does anybody really miss it there (issues, questions)? Each with its use and its cost. `work/release/competitors/competitors.md` is the state of 31 December. Planned already: `ROADMAP.md`.

*Who use it*
5. **The claims.** Every sentence of README, `skills/skill-refresher/SKILL.md`, the usage text, `CHANGELOG.md`: is it true as a reader understands it? A table: the sentence, how it was tried, true / not quite / false / cannot be tried here.
6. **The texts.** All that the program can say, gathered from runs: every command in as many states as can be made, every refusal and error, every screen of the dialogue, both systems. Read once as a person who does not know the program and once as an agent that has to decide what to do next. One thing by one word; what has happened, what has not, why, what now; nothing twice, nothing missing; length, order, grammar; the same voice as README and SKILL.md. The
   result: text as it is, text as it should be, the reason.
7. **Odd behaviour.** What does it do when it is used otherwise than meant, or when the world is not as it should be: orders and repetitions of commands, flags in odd places, mistyped names, two starts at once, Ctrl+C and a closed window at each stage, no network or half an answer, a full disk, folders that cannot be written to, clocks set forward and back, files that are open, folders renamed or gone in between, damaged files of its own, one folder by two ways, very many
   or very large skills? `docs/testing.md` says what is covered: begin with what is not.
8. **A person for the first time.** Only README's page and a terminal, with goals: have my skills kept up to date; not this one any more; the new version now; into Cursor too; what has changed; take it all off. Each walk played in the real dialogue: where does one hesitate or guess wrong, what comes unexpected, what is not found at all.
9. **Agents as users.** Several on Haiku, Sonnet and Opus (type `reader`: they run nothing) get what a user has said ("keep my exa-search up to date", "why has it not been updated", "only for Claude Code", …) and README, or SKILL.md, or nothing but the program's last answer; they write down what they would type and tell the user; you or the critic play it in a made-up home and hand the answer back, for a few turns. Counted: who reached the goal,
   in how many turns, what misled them.

*Who measure*
10. **The twins.** The same commands in the same states, both scripts: where do answers, files, states, exit codes, questions differ, and which difference has a reason that is written down? (`tests/paths.py --compare` does it for the chains on a folder.)
11. **Real skills.** Some 150, drawn at random from the catalogue and from all three hosts, not picked, of every layout that turns up. From nothing: is it what `git` has? An older version of it, by its name alone: is the right source found, or is it said why not? What is said where it refuses; seconds; traffic. `local/measure/` has data and scripts from the study of the search.
12. **Neighbours.** Who else touches these folders: `npx skills` and other installers, Claude Code's plugins, dotfiles kept in git (chezmoi, stow, a bare repository), folders synchronised between two computers that both have the program, several users, one home on several computers, WSL beside Windows, containers. Each played as far as it can be: what becomes of the skill, and what is said?
13. **Environments.** Languages and regions of Windows (Turkish letters, Thai, Arabic and Persian calendars, code pages), locales of Linux, PowerShell 5.1 and 7, dash, bash 3.2, busybox, zsh, fish, tcsh as login shells, the large distributions in containers, those without systemd too, NixOS, no `git`, an old `curl`, summer time, homes with odd letters, a long path, on another drive.
14. **Long life and load.** A year of daily starts in an hour: new versions, broken connections, weeks switched off, moved clocks: is each version put in when README says so, does it ever stop by itself, what grows, what is left lying? And what do 1, 10 and 50 enabled skills cost at noon and at login: processes at once, seconds of the processor, memory, questions to the hosts (GitHub allows 60 an hour for an address)?
15. **The tests.** Which faults would they not notice? Typical slips put into the scripts at random places (a condition turned round, a line left out, a wrong variable), parts of the suite run on GitHub's machines: which live on, and which behaviour is therefore not held by any test? Is there a test that cannot fail, or one that is passed over without a word?

The model: Opus (`high`, the first two `xhigh`) where judgement decides: 1, 2, 4, 6, 7, 9, 12, 14, 15; Sonnet (`high`) for what goes by a plan: 3, 5, 8, 10, 11, 13. At most five at once, so that the computer, and the limits of the developer's subscription, are not used up in a burst. If a limit stops them, go on with the same ones by a message.
Each writes its findings into `work/critics/<view>.md` in the main checkout and answers with the path and the three most serious points. **What could be used against somebody goes into `local/critics/security.md` there, not into git**, until it is mended: the repository is public.

## What a critic has to be told

- **This computer has the developer's own copy of the program, in PATH and in the scheduler.** Never run `skill-refresher`, a command of README, or a script of the checkout with the real home folder; never `--real` or `--only-real` on Windows here. Every start goes through the made-up homes of the tests, WSL with a made-up `HOME`, or a machine of GitHub's. By hand:

  ```python
  import sys; sys.argv = sys.argv[:1]; sys.path.insert(0, 'tests')
  import test as t                       # brings the stand-in for the hosts up; t.world.repo(…) makes a repository
  h = t.Home()                           # a made-up home with a stand-in for the scheduler
  h.put('.claude/skills', {'SKILL.md': t.md('demo', 'x')}, 'demo')
  print(h.do('enable', 'demo')); print(h.code, h.state('demo'))
  # with the real hosts: p = t.WORK / 'real' / t.SCRIPT.name; p.parent.mkdir(); p.write_text(t.patched(web='https://', stubs=True), encoding='utf-8', newline='\n'); h.do(…, script=p)
  ```
  The dialogue: `tests/demo.py` (`--answers`, `--columns`, `--shell`), `h.talk(…)`; chains on a folder: `tests/paths.py`. On Windows by `local/fast.py` of the main checkout.
- The real hosts from this computer: a few questions only. GitHub's 60 an hour without a login belong to the developer (look at https://api.github.com/rate_limit first, leave 30; one run of a skill takes about 8). Whatever needs more runs on GitHub's machines.
- No windows on the screen, nothing installed here, nothing deleted that the critic has not made, no more than 4 processes of its own at a time.
- Not to be reopened, unless a critic shows a consequence that nobody seems to have seen: the rules in `CLAUDE.md`; what `docs/` gives a reason for; systemd only on Linux; no log and no notifications; two days' wait, counted by the host's log; `install` replaces what has the name, `enable` replaces nothing; no lists for particular skills; the name; README's style (it is written anew before 1.0).

## What counts as a finding

Seen, not supposed: a run that can be repeated, with what was typed, what came, what should have come and by which promise; for structure and texts the place. Its weight: **1** harm (a person's files or skills, a wrong source, the safety of the computer, updates that stop in silence); **2** a promise that is not kept, or an answer that is not true; **3** unclear or clumsy; **4** polish.
You repeat every finding of weight 1 and 2 yourself, or have one repeat it who has not seen the critic's conclusion, and of the rest a sample; look whether each holds for both scripts; put together what is one thing seen by several. What the documents or the tests explain as meant is not a fault, but say so if several critics stumbled over it.

## Frame

Machines of GitHub: temporary branches `try-critics-…` with only your workflow on them (delete `test.yml` there), at most 4 jobs at once until 16:30 and 12 afterwards, at most 2 of macOS; branches and runs are deleted when they are done. Temporary files in a folder of your own in the temporary folder, deleted at the end by their exact paths. In the main checkout change nothing but `work/critics/` and `local/critics/`; commit there by name on `next`
(`[skip ci]`), do not push. Ask the lead (end your turn with the questions) only if something in this brief stops you.

## The report

`work/critics/report.md`, in English, and a message with the path, the numbers and the worst points. In it:
1. *In short*: how the program stands, in ten lines; how many of each weight.
2. *Faults to mend*, the heaviest first: what, where in both scripts, the proof, what to do, how large that is, and which part it belongs to, so that the mending can be handed out without two people in the same functions.
3. *For the developer to decide*: what changes what the program does or promises. Each in plain words, without names from the code: what the matter is, the ways, what each gives and costs, which one you would take.
4. *What is missing*, and what is superfluous: the use and the cost of each.
5. *What held*: what was looked at hard and is well as it is, a line each.
6. *Not taken over*: findings that did not hold or were decided before, with the reason.
7. *Not looked at*, and how it could be.
8. A plan: into which pieces the mending is best cut, in which order, who should look at each afterwards (the critic who found it can be woken by a message).
