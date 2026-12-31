# State of the builder

Brief: `brief.md` beside this file: reread sections 3, 4 (with "Different skills under one name" and "What the commands do with an
address") and 5 (with "The end says outright what happened"). Nothing is held any more. The number is 0.7.0. `CHANGELOG.md` is the lead's now: do not touch it; name in the report
what my former text said that stands nowhere else. The developer's words: `../menu/developer.md`, answers 26 on.
The report: `report.md` here.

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

Finished. Built, reviewed four times (Opus, `high`), checked on `9156cd7`: Windows 1838 ok, WSL 1847 ok, WSL with bash 3.2 1847 ok, none failed; the chains as in the report. All is in `report.md`,
with two points for the lead to decide at its beginning. Not pushed.
