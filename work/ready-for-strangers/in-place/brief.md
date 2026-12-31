# Brief: the dialogue keeps to one place

You are in charge of this piece from beginning to end: both scripts, tests, documents, a review by an agent that you start, and one report. Whoever gives you
the task: the lead of the project.

## What and what for

Today the interactive mode runs on like a log: each question stands under the last one, and whoever goes back and forth has the same list on the screen again
and again. The developer has tried version 0.7.0 and wants the text of our program replaced in place, without touching what others have printed. It has been
tried on a copy of both scripts (`notes.md`, `trial.patch`, `look.py` in this folder), the developer has been told how it looks, and has agreed.

It is the first piece of version 0.8.0, on the branch `ready-for-strangers`, where this checkout stands. 0.7.0 is finished; it goes into `main` from the branch
`dialogue` tonight, without you. Read before you begin: `notes.md` and `trial.patch` here, `docs/dialogue.md`, `docs/testing.md`, "Terminals" in
`docs/research.md`, and in `ARCHITECTURE.md` "Talking to a person". The trial shows that it works and what it costs; it is no draft that has to be kept: build
it as it is best built.

## What a person is to see (decided)

1. **The next question takes the place of the last one.** An answered question stays, with the answer, while the program works, the moving line under it; what
   comes next takes its place.
2. **Three kinds of text**, and every text of the dialogue is one of them:
   - *a result* stays for good: it tells the outcome of what the person asked for, done or not done and why. "Done. …", "Nothing was changed.", "pdf: left out,
     …", a refusal that ends the program, what had been broken off before and is finished now (`told_then`), the text about the installed program. Where a
     result comes, the answered question before it goes. The heading with the version stays too.
   - *a question* goes when it has been answered and the next thing comes, with all that belongs to it: what was typed, remarks on wrong answers, the help
     after `?`, the question inside the help.
   - *a notice* only helps with the question that follows it: "pdf will be updated from …", "It fits: …", "Left out: …" before a question about the rest, why
     an address is no good, why a program cannot be chosen. It is seen together with the question that follows, and goes with it. It is not to be erased
     before anybody could read it.
3. **Leaving.** Exit or Esc at the first list: the list goes too, so that the results are the last thing on the screen. Ctrl+C at a question: the question stays,
   the prompt stands in a line of its own, as today.
4. **Nothing of anybody else's is ever erased**: not what stood in the terminal before, not a line that our program did not write. Where the count could be
   wrong, erase less rather than more.
5. **As today, one under the other**, wherever erasing cannot be done or could go wrong: `TERM` is `dumb` (on macOS and Linux also if it is empty); the width of
   the window is unknown or so small that `show` does not break lines; the width has changed since the question was shown (that one question stays, the next
   ones go on as usual). No option and no variable of our own for it.
6. A question longer than the window: what has scrolled out of it stays above, the rest goes. That is known to the developer.
7. **The row "Nowhere else"** in the question about programs stands there only where choosing it leads on to something. While updates are being enabled it does
   (the days, then enabling). For a skill that is enabled already, chosen from its menu, or for several that are all enabled, it does the same as "Back", so
   there it goes. For `install` with the question look what it does for an enabled skill, and decide by the same rule. Its text stays "Nowhere else", by the
   developer's word.

Texts, order of questions, colours and keys stay as they are otherwise. Commands without questions do not change at all.

## Yours to decide

How it is built: names, where the lines are counted, how a kind of text is told from another. Both scripts by the same parts, as everywhere here. It would be good if

- nobody who later adds a text to the dialogue could get it wrong without noticing: few and plainly named ways to write, and a cheap check in the tests that
  nothing in the dialogue writes past them;
- the special case "ask again without showing the question" (`reply again`, `-Again`) could go: the reason as a notice, and the question under it once more.

## Where it is easy to go wrong

- **The help** (`help_out`, `Show-Help`): a question inside a question. The trial erases the help before it is read and loses count of the question around it.
- In sh `show` is a process of its own, so a count has to go through a file; `inner` processes write nothing to the screen themselves. In PowerShell every
  text goes through `Write-Out`, results and remarks alike.
- What is typed can be longer than a line, a pasted address is. In a window without a width `$((… / width))` ends the script.
- The Windows console wraps a full line at once, other terminals only at the next letter: count a line that ends exactly at the edge as the lower number.
- On Windows the dialogue may run in a process started by another one of ours (`Start-Copy`); what the first one has written is not counted, and stays.
- The buffer of Windows Terminal is no longer than its window, that of the old console thousands of lines: `CursorTop` counts from the top of the buffer in both.
- Several skills at once: their rows are results and come one after another; a question about one of them may come in between and goes again.
- `tests/terminal.py` for Windows takes a question that stands in the same line as the last one for one it has answered already (corrected in the patch).
- The awk of macOS and its bash 3.2: `docs/testing.md`. `local/original-awk` and `local/bash-3.2` are there; `CLAUDE.local.md` has the commands.

## Tests

- The checks that read the texts of whole dialogues should go on reading all of them. On macOS and Linux the raw stream of the pseudo terminal has everything: the
  log for these checks, and with a small stand-in for a terminal (`look.py`) the screen itself, so every dialogue of the suite can also be held against the
  rules above at no cost: foreign lines above are whole, at most one question is to be seen. On Windows only the end can be read, so there the checks of texts may run
  with `TERM=dumb`, and what is replaced gets scenarios of its own. If you see a better way, take it.
- To be covered on both systems: foreign lines above; going back and forth several times leaves the screen as it was; wrong answers, `?`, the question inside the
  help, a wrong and then a right address; a list longer than the window; several skills with a question in between; disabling; `install` with the question;
  exit; Ctrl+C; a window whose width changes while a question waits; `TERM=dumb`.
- Try what you build as a person would, with `tests/demo.py`'s world or your own, and look at whole screens, not only at checks.
- At the end the whole suite once: Windows (`python -X utf8 local/fast.py python -X utf8 tests/test.py --together 4`), WSL, and WSL with macOS's shell and awk. Before
  that only the scenarios concerned.

## Bounds

- The developer works on this computer: no windows, not even hidden ones that take the focus; do not start the program with the real home folder; no `--real` or
  `--only-real` on Windows. Nothing here needs a request to a real host.
- Work in this checkout, on `ready-for-strangers`. Commit your own files by name; do not push, do not switch branches. `STATE.md`, `ROADMAP.md` and `CLAUDE.md` are the
  lead's.
- The repository is public: no personal data, no paths with a user's name.
- `VERSION` becomes 0.8.0 in both scripts; `CHANGELOG.md` gets its heading with one line about this, short and for users.
- Documents change with the code: `docs/dialogue.md` (what kinds of text there are and how one writes them), `ARCHITECTURE.md` (a line or two; it is too long already),
  `docs/testing.md`. What is known about terminals for good goes to "Terminals" in `docs/research.md`. README does not speak of this.

## The review

By a separate agent on Opus, with this brief and the change. Beside correctness let it go through every text that the dialogue can write and say of which kind it is
and whether it is treated so, in both scripts; and look for any way in which more lines could be erased than our program has written since the last result.

## The report

Short, in English, as the last message. The screens word for word into `screens.md` here: what is on the screen at each step when one skill is enabled, when
somebody goes back and forth, after a wrong and a right address, for several skills, for `install` with the question, and what is left at the end. The lead shows some of
them to the developer. Then delete `look.py` and `trial.patch`, and `notes.md` if nothing in it is needed any more.
