# Brief: what has to go is moved away, not deleted; and both scripts get simpler

Decided by the developer on 30 December 2026, after the critique (`../critique/critique.md`). Their words: «если приходится удалять что-то в чем не уверены …, то перемещаем эти файлы в Temp, и оставляем в папке файл с каким то громким названием … где мы просто пишем путь в который файлы уехали и что если их там уже нет значит
поздно спохватились и ос их снесла сама … Тогда можно упростить проверки …, привести код после критика к более лаконичному виду и не бояться перемещать лишнее».

## What it is for

1. A mistake of the program must not cost a person their files. Today whatever gives way is deleted, so the program has to be certain, and a large part of the hardest code exists only for that certainty: 30 of the 47 faults that the chains of events found lay in clones and in what a kill leaves.
2. Less code that is easier to change. Nothing new is added besides the moving away.

## The order

1. The plan is written and accepted: `plan.md`. Where the lead's answers at the end of this brief say otherwise, they count.
2. **Build it now**, on `dialogue`, in this checkout (the developer, 30 December: the rework and all that is planned for this version; they look only at the dialogue, when the version is finished). First the second question to a silent host, then (1) to (7) of the plan's order: both scripts in every commit, with its part of README and `CHANGELOG.md`; each commit passes the tests that concern it.
3. **After (3)**, when the moving is in: write to `main` with SendMessage what is in, what the tests showed and what has come out otherwise than planned, name the commit, and go on with (4) without waiting. The reviewer of the third round and some hundred random orders of the chains look at that commit meanwhile; what they find comes to you in one batch.
4. What `work/loose-ends/list.md` still has after (7) belongs to this version too: mend it. What would cost more than it is worth stays there, with the reason.
5. Then report. The review, the whole table of the chains and your mends follow, and only then (8), the long lines, as the very last commit.

You may start workers of your own, for example to carry a finished step over into the other script or to run a suite. Another agent works in this checkout at the same time: `tests/hosts.py`, `tests/paths*.py` and `chains/` here are theirs (a host that is silent at one question; the checks for the new promises, which are taken from README and not from the code). If you need something in `tests/hosts.py`, add it in a few lines and
commit it at once. They take the scripts from a commit, never from the working files.

## The rule

**In a skill's folder the program deletes or overwrites only a file that is exactly as the author once had it there, one that is empty or full of zeros, and its own. Whatever else has to go is moved away, and a note in the folder says where to. Only what is in the way moves; everything else of the person's stays where it is.**

What follows from it:

- **An ordinary update:** an edited file whose author changes it is moved away, then the author's comes in its place. (Today it is overwritten without a word.) An edited file that the author does not change stays, as today. So do files that the skill does not have.
- **A copy whose version is not found** (`half_fits`): the author's files go in; what was there under their names and is not the author's moves away. `install` over an edited copy: the same.
- **An address over another skill of the name:** its folder moves away as a whole, ours comes in its place. The same for a clone, `.git` and new files included: nothing is carried over from it any more.
- **An address over an old copy of this skill:** if its SKILL.md is exactly that of some version, or like the text at hand (`alike` with the version that is to be installed or was last installed, which asks nobody), it is this skill, and it is updated as today. Is it an older one that somebody has edited, or empty, and the folder is not kept up to date already, then it moves away as a whole, with a login that lies in it. The developer has been told this price and has agreed. It is no longer held against all old versions, and nothing is put off for that.
- **Another source for a skill that is on:** as today, only the former skill's files go, by the list; edited ones among them move away; the rest stays.
- **A link:** only the link goes, as today. Nothing moves.
- **A clone that git updates:** as today. An edited file that the version changes is refused by git, and the folder is left alone.
- **Still not replaced, and named:** a folder under git in which something is not sent anywhere. But ask it simply: an edit of a tracked file, a commit that no remote branch has, a stash; a repository that other folders hang on, or that is itself only a worktree or a submodule. If git is missing or does not answer: left alone. The finer questions of today (tags, submodules inside,
  journals, files that git was told to pass over) go: a mistake there costs nothing any more, for the folder moves with everything in it.

## Where to, and the note

- Windows: the user's `%TEMP%`, by its long name. macOS and Linux: `/var/tmp`, never `$TMPDIR` or `/tmp`: those are emptied after three days or at a restart, `/var/tmp` is kept over a restart and, with systemd, for 30 days. Other users can look into `/var/tmp`, so the folder is made with `mktemp -d`, for this user alone.
- One folder for each start and skill, with the skill's name and the date in it. Inside, whoever looks must see at once from which program's folder each thing came.
- The note: `WHERE_ARE_MY_OLD_FILES.txt` in the skill's folder. In plain English: when, what (the first ten names), the full path; that it is the computer's folder for temporary files, which the system clears; that it is too late if they are gone; that the note may be deleted. A later move adds to it. Where a second copy goes with nothing in its place, the note beside ours names it too.
- It is the program's own: never counted as a file of the person's, never named by `status` as one that the author does not have, and a folder with nothing else in it is empty. Once nothing that it names is there any more, the next daily check deletes it.
- The answers of the commands say where to instead of "no copy is kept". `status` names the place while it exists, if that is cheap: the daily run is silent.
- If something cannot be moved (no room, no right, a program at work in it), nothing is replaced in that folder, and it is said, as for any other obstacle today.

## After a kill

Never back, always on: nothing is put back any more. Replace a folder by building ours whole beside its place, the note already in it; then the old one is renamed to a hidden name beside it, which Windows refuses at once if a program is at work there; then ours is renamed into the place; then the old one goes from the hidden name to the folder for temporary files. So there are three states, each
of which tells the next start what is left to do, and the person's last word holds: `remove` between them ends it as well. For single files: the note, then the move, then the new file; SKILL.md last, as today.

The state is saved before the first of these, as today. The last critique's step 5 says what this makes needless.

## What else goes in

From the critique, part 5: the rest of step 2 (the variable `judging`; a test that takes the texts out of both scripts and compares them), steps 3 (in sh "no answer" is 2 everywhere, "no" is 1; one helper for a row about a folder; reasons with a code beside the text, so that no text is read by the program; no line longer than some 160 letters, one statement each where there is an `if`), 4 (one way to
find a folder in a repository; of several that fit equally well none is taken) and 6 (one record for each folder in the state; `turn_on` and `survey` split if that makes them clearer). Not step 7, the sources in parts.

Where a step would cost more than it wins, say so in the plan and leave it out.

## What has to hold

- Every other promise of README, `CLAUDE.md`'s rules, and the mechanisms of `ARCHITECTURE.md` that are not named here. No answer is not a no. What waits is not downloaded.
- A state written by 0.5.0, the version in `main`, is read and goes on: that version renews itself to this one on people's computers. Of the state of today's 0.6.0, which only the developer has, only what is finished has to be read.
- `VERSION` stays 0.6.0, for `main` has not had it.
- No new capability, no setting for it, no list of what was moved, no command to bring it back: the note is all.

## Tricky places

- **Another disk.** `%TEMP%`, `/var/tmp` or a folder of skills behind a link may lie on another one than the skill: `[IO.Directory]::Move` refuses (then copy, compare, delete: [D 6] at the end), `mv` copies and then deletes. Killed in the middle, both must still be there. Hence the hidden name first.
- **Large files:** a skill may bring 10 GB of weights. A rename is nothing, a copy may fill the disk or the time. `Complete-Broken` reads whole files into memory today and cannot finish with one over 2 GB: hash them in pieces (`Get-BlobOf`).
- **Windows:** paths longer than 260 letters in `%TEMP%`; read-only files in `.git`; a folder that a scanner holds for a moment (try again for some seconds); the short name of a user's folder (`USERNA~1`) in `%TEMP%`, which nobody finds again.
- **The note must never be missing where something has moved,** and must not tell of a move that did not happen.
- **A start by the scheduler** has another environment than a terminal.
- **A folder that a person has put into the empty place** between two starts: never written over, moved away like any other thing that is in the way only if that start was told an address.
- **Whoever reads the skill's folder:** agents list files; the note must not look like an instruction to them.

## What should be gone afterwards

`work/loose-ends/list.md`: small faults of today, most of them of putting back and of what is said after a break. Do not mend them before (7); say in the report of each whether it is gone with the rework, mended afterwards, or left.

And the item `one-way-to-find` of `ROADMAP.md`, with step (7). Its last paragraph is a small new thing: a skill that its author has moved is to be found also when it is turned on for the first time, by name or by the address of its old folder. See first which of these cases work already (`moved_and_added` and the scenarios before it); if the one way
does not bring the others nearly for nothing, say what they would cost instead of building them.

## The wait, by the site's own log

The item `seldom-on` of `ROADMAP.md`; the developer has agreed on 30 December, and the rule in `CLAUDE.md` says it already. A commit of its own, when (7) is through.

- When a check sees a version for the first time, it asks the host's log for how many whole days this version has lain there **without a break**: a day ago, two days ago, and so on, until the wait is reached or a day comes on which it was not there. By so many days the count is set back (`seen`); with as many as the wait it is due at once. From then on it goes on as today, and the log is not asked again. So
  nothing waits longer than it has to. Where the log gives no answer, or a host has none, the wait runs from when the version was first seen, as today: that count stays, by the developer's word, for sites may come that have no log. When a skill is turned on it is the same question, in place of `old_enough`.
- **It must not be weaker than the count of today.** `old_enough` compares two moments only. A hacked version that was up two days ago, was withdrawn yesterday and is up again now passes for old there, just while somebody fights over the repository; day by day it does not, withdrawn by a commit or by force. What tells a day: the last commit that touched the folder is the same then and now. At GitHub that is one
  uncounted question for each day, `commits/HEAD%40%7B2.days.ago%7D/{folder}.atom` (tried on three repositories on 30 December), and `touch_of` asks the present one anyway. But a merge brings in commits with any date: so for the earliest of these days the list of files has to be the same too, one counted question for each version.
- No answer is not a yes: then it waits.
- Scenarios: a computer that was off while a version came and lay there for more than the wait: in at the first check; one that came yesterday: waits for the day that is left; a version every week and a start every week: comes; withdrawn by a commit and by force, and published again: waits; the log silent, or refusing: waits from now; the same when a skill is turned on, and for the program's own renewal.
- README, "When it updates", in place of "The days are counted from the check that first saw the version …": "The days are counted by the site's own log, which an author cannot forge: a version that has been there unchanged for so long is put in at the first check, also after the computer has been off for a while. If the site has no such log or does not answer, they are counted from the check that
  first saw the version, by the clock of the site. If another version comes out meanwhile, the count starts anew."

## Constraints

- The computer is the developer's, and they work at it, with Unity open: on 30 December 2 of 32 GB were free. One suite at a time, `--together 4`, 2 while less than 1 GB is free; WSL is faster than Windows. No windows, not even hidden ones. Nothing of the program is started in the real home folder.
- GitHub's 60 requests an hour from this address belong to the developer. The stand-in needs none.
- Commit by name on `dialogue`, push with `[skip ci]` while it is unfinished. `ARCHITECTURE.md`, `docs/`, `ROADMAP.md` and `STATE.md` are the lead's: give the lines in the report.
- The order of the checks, learnt from the last round: your own tests; then some hundred random orders; only then the whole table; findings come to you in one batch; the whole suite once at the end.

## The lead's answers to the plan of 30 December

The plan is accepted, with [L 1] to [L 4] as proposed there, and with this:

- **[D 1], otherwise:** a file of the person's own under a name that the author brings for the first time stays, as today: it may be the skill's settings, and an update that nobody watches must not take them out of use. From then on it is a file of the skill that they have edited: it moves when the author changes theirs. So the version that is installed is its base, and no list `own` is needed. A folder in the way moves.
- **[D 4], otherwise:** the answer says where what was there lies now, and from where it was if that is written down on the computer (this was the developer's wish: whoever gave a wrong address has to notice it). Without the command that takes it back: the folder itself is the better way.
- No blanks in the names that we give in the folder for temporary files, so that the path can be typed.
- [L 4]: with it a check in the tests that no line of code grows past the limit again.
- **A question that gets no answer is asked a second time**, after some two seconds, where questions are sent (`web`, `many`; `Send-Many`) and nowhere else: when there was no answer or a code of 500 and more, never after a refusal (403, 429). On 30 December at 13:51 an `install` failed with "GitHub did not answer", though GitHub was only slow for a minute (a feed took 10 to over 20 seconds, usually 0.5); such a command asks some 22 questions one after the other, and today a single
  one without an answer ends it. curl's own `--retry` also repeats after 429, and waits as long as it is told to. In a commit of its own, before step (1) of the plan's order. The chains' step "silent at N" is silent the second time as well.
- [D 2], [D 3], [D 5], [D 7] as proposed: the developer has agreed.
- **[D 6], otherwise, by the developer's word** («Мы же можем копировать в нужное место и если все после этого совпадает то удалять в изначальном?»): where the folder for temporary files lies on another disk, a whole folder is copied there, the copy is held against the original (the same files and folders, each file with the same size and hash), and only then the original is deleted. So all systems do the
  same, and nobody has to move anything by hand. In sh `mv` does so itself, but for the comparing: it keeps the original if it could not copy all of it, and that is enough. What cannot be copied (no room, a link that Windows does not let us make) is an obstacle like any other: the half copy is deleted, nothing is replaced, and the reason is said. After a kill: as the plan has it for an `old` that
  is half there. Tried on 30 December in PowerShell 5.1: `[IO.Directory]::Move` takes `\\?\C:\…` for another disk than `C:\…` and refuses, so no second disk is needed for a test; a copied file keeps its read-only sign; a junction can be made anew by everybody, a symbolic link only with a privilege.

## What the developer remarks

They look at the dialogue when the version is finished. What comes of it is added here then.
