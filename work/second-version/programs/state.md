# State of the builder

Brief: `brief.md` beside this file: reread sections 3, 4 (with "Different skills under one name" and "What the commands do with an
address") and 5 (with "The end says outright what happened"). Nothing is held any more. The number is 0.7.0. `CHANGELOG.md` is the lead's now: do not touch it; name in the report
what my former text said that stands nowhere else. The developer's words: `../menu/developer.md`, answers 26 on.
Report to write: `report.md` here.

## Decided (mine, for the report)

- `status` is coloured in a terminal too; so is `install` with programs named.
- Universal is always offered by the question and by `install`, as before; `enable` names it as lacking only if `~/.agents` is there.
- The task of launchd is asked for each skill by itself (its list in one answer has no fixed form); systemd and the twin once for all.
- Several skills that are not enabled: "Enabling automatic updates: a, b." stands before the first question; there is no menu, as with one.
- A pasted address, with or without a copy from there: one sentence, "It fits: …"; what is lost say the rows.
- A source written down by an installer that no copy is from: it is taken, "Where to install … ?" follows; whoever goes back from it is asked for another source.
  With several different copies it is taken only if no other has a source.
- One of several whose source a person is asked for, and no copy is from there: its own question "Where to install … ?" follows its source.
- A git folder with pushed commits of the person's own: a row, "will replace a git folder with commits of your own".
- `install` in a terminal with an address of another source than the enabled one: "Until now … is updated from …. It can have one source only: where you do not
  replace it, it is not updated any more."; only the rows chosen go over.
- `install` without programs and without a terminal, and every program has the skill: "There is no other program into which it could go. Nothing was changed. To enable its automatic updates: …".
- The task disabled or gone: the brackets name the copies that would be updated, then the words.
- Folders of one skill that differ only in letter case are shown apart on macOS (known, small).
- A copy whose source is only not certain counts as a source too: beside a certain one it is a conflict (rows of both). If it is a version of the certain one, it is not asked about.
- What the searches by name have said of a skill is asked once, for all its copies.
- `enable <address>` reads the name inside SKILL.md from the version of before the wait, no more from the latest.

- `enable <skill>` for one: row, then the sentences of what happened; the line of section 4 ("Done. Automatic updates are enabled: exa-search (Universal, …).") is only the
  closing of many. "Enabled before" stands last, after what was done.
- `Replaced in P` if ours came there, `Taken out of P` if nothing did (a second folder of a program that reads the shared one).
- Another source by `install`: every file as its author has it (like any `install`), edited ones moved away.

Known small limits: a replacement that was agreed to and waits is not in the row of `status`; a folder without SKILL.md is named by the question only; the order of the
copies matters for which source covers another; a former copy in the second own folder of a program that reads the shared one is still updated there; "Left alone: ~/…" and
"In ~/… these files …" still name folders.

## Where it stands

Both scripts have all of the brief, committed. WSL whole suite: 1773 ok, 0 failed. Windows whole suite: 1759 ok, 5 failed, all in the tests' own expectations and mended since.

## Steps

1. [x] sh, ps1, the scenario `the_end_says_what_happened`; the whole suites; the documents.
2. [x] `tests/paths.py`, `tests/paths_folders.py`, `tests/real.py` know the new rule and words (not run yet).
3. [ ] Chains `several`, `sources`, `lies`, a hundred at random with a new seed: before the review; compare what is odd with a run of `788a138`'s scripts.
4. [ ] Reviewer (Opus, high), mends, whole suites once more: Windows `--together 4`, WSL, WSL with bash 3.2.
5. [ ] `report.md` with the screens; own leftovers away (scratch folder, `/tmp` in Git Bash and WSL).
