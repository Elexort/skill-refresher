# The program's own memory, and what it finishes of a start that was broken off

Read `../common.md` first. Document of this part: `docs/folders.md`; the comment above `load` in both scripts.

What it is for: this is a silent helper. If its own memory is damaged nobody sees it, so it must neither stop for good nor delete anything, and it acts only on what it has written itself.

## Yours

- **The state**: T-1 and O-6 (one cause); O-1, T-5, W-3 (one cause); T-6; O-3; A-9 (D-5 is the same).
- **One reason for each folder**: A-2.
- **The lock**: O-7, N-2, N-3.
- **Private file**: S-1, S-2, S-3, S-T1, S-5, S-C1. What is decided about them: `local/critics/mending-security.md` in the main checkout, "memory". D-2 is the sentence in `ARCHITECTURE.md` that goes with it.
- **Small**: A-12, T-10, L-5, L-6, and `work/critics/security.md`, "Readable on the machine by other local users".

## Decided

- A state that is not whole (no last line, empty, zeros, another form) is one case, and one place decides it. It must not stop a skill for good: the program helps itself where it can, nobody is asked and nothing is lost. One way that suggests itself is the state before the last one, kept
  beside it: whatever followed is then met by the rules for a folder that is not as the state says. Look whether that is enough, or whether something simpler is. Where it cannot help itself, `status` says what is wrong, and the command that it names works.
- Nobody has a state of the first form any more: what reads it goes, in both scripts and in the tests. The number of the form stays, and so does the rule that later forms are read and turned into the present one.
- N-2: the computer's name in the lock as the entry says. Its "related, milder" case, two programs with a state each on one folder of skills: the working folder in the skill's folder is made in one step and could serve as the lock there. Weigh it; if it costs more than some dozen lines, leave it and say so.
- The folder `~/.skill-refresher` is readable for its owner alone, if nothing speaks against it.

## Where it is easy to go wrong

- The developer's computer comes from 0.7.0 or 0.8.0 to this version by itself, perhaps in the middle of an update: what those versions have left in the working folder of a skill has to end well. Nothing of the person's may be lost by it, and the skill must be whole in the end; that it is downloaded once more does no harm.
- `finish`/`Complete-Broken` and `go_on_all`/`Resume-All` ask no host, and run before anything else.
- `disable` at any moment; Windows, where a reader or a scanner holds a file (`Invoke-Patiently`, `Move-Over`, `Read-Lines`).
- Another mender (`drift`) changes `look`, `first_look`, `settle`, `unlike`, `authors` and `what_it_has` at the same time, for what lies in a folder against what the state says. A-2 takes you into the loop of `settle`: keep that change small.
