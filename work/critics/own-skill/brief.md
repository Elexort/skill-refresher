# Brief: the critic of our own skill for agents

One critic for one file: `skills/skill-refresher/SKILL.md`, the skill that tells agents how to use the program. You judge it in every respect, try it on weak models, and propose a better text. You change nothing in the program and not the file itself. Keep `state.md` in this folder.

## What for

The developer, 1 January 2027: «Отдельного критика заведи который проверит целиком и на все аспекты наш собственный скилл для агентов, текст, формулировки, размер текста, все ли описано, корректные ли примеры, ничего не вводит в заблуждение слабые модели итд».

Agents are the main users of the program's commands, many of them on small models. Soon the program will offer this skill to everybody once a month. Its description is read in every session of every program that has it, its text whenever the description fits.

## What is looked at

The worktree `~/source/repos/skr-critics`, branch `critics`: version 0.8.1 as it is about to be. There the skill (about 1,300 words), the two scripts, `README.md` (the exact description of behaviour), `docs/commands.md`. Decided already, and to be in your text: `--all` will mean "all skills" in every command, "into all programs" becomes `--for-all` (`ROADMAP.md` of the main checkout, `for-all`). Still to come, not in your text, but it has
to find its place later: `rollback NAME`, and `install` from a collection with `--skills` (`work/way-back-and-collections/design.md`).

## The questions

1. **Is it true?** Each sentence against what 0.8.1 does, in runs.
2. **Is all there that an agent needs, and only that?** An agent reads the program's answer right after its command: what that says by itself need not stand in the skill; nor what any model does right anyway. What is missing: a wish of a user, an answer of the program, a trouble for which the text has no word?
3. **The examples and commands**: each copied as it stands into each shell it is meant for. Is every command whole, so that it works when it is copied without reading the sentence around it?
4. **The description**: with the descriptions of some fifteen other skills beside it, for which sentences of a user is it chosen, and for which not, as it should be? In several languages. Is it as short as it can be?
5. **Weak models**: below.
6. **The size**: how many tokens the description and the text are; what a text of half the length, or a third, does to the results of point 5; whether rare cases are better in a file of their own that is read only then.
7. **The form**: the rules of the format (agentskills.io, Anthropic's guide to writing skills; the skill `anthropic-skills:skill-creator` on this computer has a way of measuring a description); headings, tables, order; one thing by one word, the same words as in the program's answers and in README.
8. **What it may lead to**: an agent that does more than it was asked, guesses an address, takes a stranger's skill, throws the user's work away, says "done" when the answer said otherwise, or tells the user nothing of what was moved.
9. **Every program**: does it lean on something that only one of the agent programs has?

## Trying it on models

- At least twenty situations in the words that users use, half of them not in English: enable one; only for two programs; why is it not updated; the new version now; change the wait; stop one; stop all; take the program off; install a skill from an address; install one without updates (not our business); an edit that has vanished; a wrong address that has to be taken back; the program is not there yet, on Windows and on macOS; the terminal does not know the name. And situations that begin with an
  answer of the program, taken from real runs: a refusal because of work that is not pushed, "Left alone", "will replace", several possible authors, no answer from the host.
- Write down beforehand for each what a good agent types, asks and says, and what would be harm.
- The same situations with the present text, with yours, and with nothing but the program's usage text. Models: Haiku and Sonnet at `low`, a few on Opus for comparison. Agents of the type `reader`, told to answer from the prompt alone: what they would type, word for word, and what they would say to the user. Up to five situations to an agent, some dozens of agents in all, not hundreds; each situation at least three times for each text.
- Judge the answers without knowing which text an agent had: mix them, and look it up afterwards.
- What they would type is tried, where the result is not plain, in a made-up home; never as they wrote it on this computer.

## Mind

- **The developer's own copy of the program is installed on this computer, in PATH and in the scheduler.** Never run `skill-refresher`, a command of README or of the skill, or a script of the checkout with the real home folder. Made-up homes only:

  ```python
  import sys; sys.argv = sys.argv[:1]; sys.path.insert(0, 'tests')     # in the worktree
  import test as t; h = t.Home()                                       # the stand-in for the hosts is up; t.world.repo(…) makes a repository
  h.put('.claude/skills', {'SKILL.md': t.md('demo', 'x')}, 'demo'); print(h.do('enable', 'demo')); print(h.code)
  ```
  On Windows by `python -X utf8 local/fast.py …` of the main checkout; in WSL as `local/test-in-wsl.sh` does it. No windows on the screen, nothing installed, no more than 4 processes at a time: others are working too.
- A wave of fifteen other critics is at work (`../brief.md`); the skill is yours alone, README and the program's answers are theirs. Your findings on those go into a list of their own at the end.
- The text stays in English, and says nothing of itself being for Claude only.
- Do not fit the text to your twenty situations: keep a few back that you try only at the end.

## The result

`report.md` here: how good the present text is, in ten lines; a table of findings (the sentence, what is wrong with it, how it was seen, the weight: 1 harm, 2 untrue or leads astray, 3 unclear or needless, 4 polish); the measurements (situations, models, texts; right, asked where it should, harm); the sizes; what you propose and why; what is for the developer to decide, in plain words; what was not tried. Beside it `SKILL.md`, the text that you propose, and `situations.md`, the situations with the expected
answers, so that the next change can be measured in the same way. Commit this folder by name on `next` in the main checkout (`[skip ci]`), do not push. Your last message: the path, the main numbers, the worst findings, the questions.
