# ARCHITECTURE.md: only what everybody needs

`ARCHITECTURE.md` comes with `CLAUDE.md` to every session and every general-purpose agent and is paid for at each of their steps. It has grown to some 200 lines.
It is to hold what everybody who works on this program needs, in about 150 lines of the present width, rather fewer; what only those need who change one part goes
into `docs/`, where they read it before they begin.

## What to do

1. Write two new documents out of what is in `ARCHITECTURE.md` now:
   - `docs/hosts.md`: how the hosts are asked, what is new there and since when. From "The hosts" and "The source and its versions": the requests and their
     refusals, one moment for the commit and the list, the feed of a folder, a list cut short, a skill that has moved, since when a version has been there, how
     long the wait is.
   - `docs/commands.md`: what `enable`, `install`, `status` and the others do beyond what README says, the question about programs, how a skill is named, whether it is
     enabled from this very source, how the end of a command is told, texts and commands to be copied, Ctrl+C.
   Another division is yours to choose if it serves the reader better; one document, one subject. What belongs to a document that is there already (`docs/choice.md`, `folders.md`, `dialogue.md`,
   `program.md`, `testing.md`) goes there, if it is not there yet. No fact stands in two places.
2. Of each mechanism `ARCHITECTURE.md` keeps what somebody needs who is working on something else, so that they neither bypass it nor build a second one: what it is for, its
   name, the one or two rules that everybody could break, and "read docs/… before you change it". "Where things are on the user's machine", "A run" and "Easy to
   break" stay, as short as they can be.
3. Hold every statement that you move or keep against both scripts. Every name in backquotes has to exist (a small script can check that; do not leave it in the repository).
   Where a text only describes the code and is wrong, correct it. Where it says how things should be and the code does otherwise, change neither: report it.
4. Work in what the last pieces of work have proposed for it, in the place where it belongs:
   - Where a skill is now, or why it is nowhere, is asked by `find_now` alone, for the daily check and for `install` (`deleted`); it goes by the repository's number, which `moment` by itself does not.
   - `aside` is how a process of its own looks at the state of the skill in hand without touching what is in hand; what was asked is handed over both ways (`pass_on`).
   - `what_waits` has the words for a version that waits, for a skill and for the program itself (`own_news`).
   - `is_a_copy` and `none_left`: a copy that somebody has taken away since the last check is not spoken of as damaged; `status` says at once what it would say after the next check.
5. Lines of the map in `CLAUDE.md` for the new documents, in the style of those that are there ("Read it before changing …"): write them in yourself. Nothing else in `CLAUDE.md` is yours.
6. References: comments in the scripts, tests, skills and documents name sections and files; look for them (`grep -rn "ARCHITECTURE\|docs/"`) and tell me those in the scripts and tests that have become
   wrong, do not edit them.

## Constraints

- Only documents are yours: `ARCHITECTURE.md`, `docs/`, the map. The scripts and `tests/` are being changed by the lead at this moment in this very checkout: read them, do not touch them, and
  commit only your own files by name (`git commit -- <paths>`; new ones need `git add` first). Do not push.
- `docs/choice.md`, `folders.md`, `dialogue.md`, `program.md` and `testing.md` are not to be rewritten; add to them only what moves there.
- The language of these documents: plain English, short sentences, one thing by one word throughout, no words that somebody who has seen neither the code nor the work would not
  understand. They are written for models, not for people: no introductions, no reasons that everybody would guess. The reason stays where without it somebody would "fix" the thing.
- What is true only now (numbers of tests, dates, versions) stays out, but for the line on when a critic last looked at the architecture.

## How to be sure of it

- Go through the old text sentence by sentence (`git show HEAD:ARCHITECTURE.md`): each one is in the new one, or in a document, or left out on purpose. Left out on purpose: name it in the report with the reason in a few words.
- Then give the new `ARCHITECTURE.md` and the two new documents to an agent of type `reader` (Opus, `high`) that has seen neither the old text nor this brief: it is to say what in them is superfluous for somebody who
  comes to change the program, what is missing, what cannot be understood and what contradicts itself. It is given no `CLAUDE.md`, so tell it in two sentences what the program is.
- The report: the lines before and after for each document, what was left out and why, where the text and the code were at odds, the wrong references, what the reader said and what you did not accept.
