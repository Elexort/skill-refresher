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
3. [x] Chains `several`, `sources`, `lies`, a hundred at random with a new seed: before the review; compare what is odd with a run of `788a138`'s scripts.
4. [ ] Reviewer (Opus, high), mends, whole suites once more: Windows `--together 4`, WSL, WSL with bash 3.2.
5. [ ] `report.md` with the screens; own leftovers away (scratch folder, `/tmp` in Git Bash and WSL).

## The review (its text: the scratch folder's `../review.md`), to be mended in both scripts, each with a scenario

1. [x] The row of a program that reads the shared folder names what gives way in Universal too ("will replace X, in Universal too" / ", and in Universal Y"): my decision,
   for "every row can be chosen, and says what is lost"; README's "In programs that you have not chosen …" needs the exception: tell the lead. A link's row says "a link" if only the link goes.
2. [x] The way back counts a program where only a link gave way.
3. [x] "Enabled from here" is one function: repository, number and folder.
4. [x] A scheduler that refuses: `state.was` back whenever there was a state.
5. [x] An exchange finished by `go_on` is said, by `disable` too.
6. [x] `did` is emptied for each enabling in one dialogue.
7. [x] `enable --all`, an enabled skill: `unlike` without a host; 8. nothing left from the skill before it.
9. [x] `enable <address>` with another folder name, and a pasted address: over all copies.
10. [x] `--safe-days` in the ready commands. 11. [x] Several: one without a source is named at the end.
12. [x] A copy just taken in is said; the comment "turned off"; `$T/before` with two meanings; `find_sources` too long: left, named in the report as debt.
Then the same reviewer once more over the mends (agent `a56ed58d5074488b0`), then the whole suites.

All of it is written in both scripts, with scenarios (`a_row_says_all_that_is_lost` … `several_and_one_without_a_source`). Beyond the findings:
- `done_before`: whatever ends a command, a refusal too, says which skills' broken off work it has finished; `tell_later`: what was moved is told with the programs of the skill it belongs to.
- "Replaced in" also while the folder is still marked `new`.

## The second review (the scratch folder's `../review-2.md`), over `1bf33c5`

1. [x] `install` skipped the wait for a skill whose author had moved its folder since the last check (older). `enabled_from_here` asks the host now (`moved_here`), and
   `name_new` asks it before it follows a move (`enabled_there`, `moved_to_it`).
2. [x] The question said that updates end where they do not: the same function.
3. [x] What was finished for one skill stood in the answer about another: kept by skill (`told_then`), told by `tell_moved` or `done_before`.
4. [x] `enable` put another skill of the name that came later over the copy (older): `given_up` and `has_gone` in `further`.
5. [x] A broken off update names the file that had been moved. 6. [x] A link's row that leads into the shared folder. 7. [x] `finish_leaving` says so.
Scenarios: `moved_since_the_last_check`, and more checks in `two_skills_of_a_name_in_one_repository`, `a_row_says_all_that_is_lost`, `what_was_broken_off_is_told`.

## The third look (`../review-3.md`), over `7c9b854`

1. [x] Each skill enabled from the same repository made a command with an address there dearer: one list for all of them (`moved_to_it`); scenario `many_from_one_repository`.
2. The false sentence "put back": [x], mended only what was written down as up to date. **For the lead to decide** (older): `install <address of another source> <program>`
   brings the latest at once to a copy in a program that is not named too, if that copy is of a version which the new source had as well (a fork, a copy of the folder, a move not
   known as one). My advice: leave it, the rule is the one for a skill that is not enabled yet; else two versions would stand side by side under one state.
3. [x] A stranger's repository under the old name with another folder: the number is asked first. 4. [x] `status` while another command disables: says nothing.
5. [x] A sentence in `docs/choice.md`. 6. Not mended, small: `install <address>` without programs for a skill that is gone for good lists the programs first and refuses afterwards.
Beyond: `given_up` took no answer for a list (`$?` was spoilt), and is asked only if there was a candidate, so the search costs what it did.
Odd in random chains, and in `788a138` too: `other clone detached, claude unknown: …`, `skills inside, claude empty: install broken at 27, …`, `its worktree, claude far behind edited: on, install`.

## The fourth look (`../review-4.md`), over `3d73be1`: two conditions, no further review needed

1. [x] "Put back" also after a change of source, if SKILL.md is the same in both. 2. [x] "To take that back" led to a stranger who has the former name.
Mine, from a chain: "What had been broken off is finished" was said when a killed start had not changed anything yet. [x]
For the lead, one more case of the open question: a move in a repository whose list GitHub cuts short is not seen, so its new address counts as another source.
Left: the whole suites on Windows, in WSL and with bash 3.2; the chains `broken-off`, `broken-twice` and a random hundred; the report.
