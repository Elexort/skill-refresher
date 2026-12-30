# Plan of the rework, on `7d1ce09`
Names are those of the sh script; the twin has the same parts. Marks: **[D n]** the behaviour changes for a person and the brief does not say so, a question for the developer (part 8); **[L n]** I propose
something else than the brief, for the lead (part 7). Counts of lines are estimates, function by function, good to some 15 %.

## 1. The moving
**A whole folder** (an address over another skill, a clone, an old edited copy; a second copy that goes). All of it happens in one hidden folder beside the place, `<folder of
skills>/.skill-refresher.<skill>/`. (0) The state is saved: what is to go, with the hash of its `SKILL.md`. (1) Ours is built whole in `part`, which is then renamed to `new`: the name says that it is
complete. (2) The place is renamed to `old`; Windows refuses if a program is at work in it, after some seconds of attempts. (3) The note is written into `new`; `old` goes to the folder for temporary files.
If it cannot, it is renamed back, what was half copied is deleted, nothing has been replaced, and it is said as an obstacle **[L 1]**. (4) `new` is renamed into the place. (5) The hidden folder goes. For
an empty place: without 2 and 3.

**After a kill** one function, `go_on FOLDER`, looks at what is there. It asks no host, may be broken off itself, and is called at the start of `run`, `turn_on`, `remove` and `uninstall`:

| found | what had happened | what it does |
|---|---|---|
| `part` | nothing | deletes it; the record in the state has the next run build it again |
| `new`, the place is as it was | nothing | deletes it; `run` builds again, after `remove` or another address the former skill simply stays |
| `new` and `old`, the place is empty | the old one is out | 3, 4, 5 |
| `old` is half there (killed while copying to another disk) | either the copy in Temp or `old` is whole | what is left goes to a second folder in Temp; the note names both |
| `new`, the place is empty | the old one is in Temp | 4, 5 |
| `old` or `new`, and somebody has filled the place | the person did it | theirs stays; `old` goes to Temp, the note into their folder; `new` is deleted; the state's hash does not fit, so it is left alone and named |

**Single files** (an update). As today the new files are prepared in `<skill>/.skill-refresher/`; new is that the list of what is to be done lies there too, written last. `finish FOLDER` then goes through
that list, at once or at the next start, without a host: (a) which files in the way are not the author's **now** (hash against `had` and `file` of the state, empty, zeros)? (b) the note, (c) all these are
moved, (d) the new ones are put in place, `SKILL.md` last. A failure in (c) moves back what (c) has moved, and takes the entry out of the note: nothing is replaced. Because (a) is asked at the moment of
replacing, an edit made during the download or after a break is moved too; today it is lost. No list means that nothing had begun.

**Tried.** I wrote these functions in sh (66 lines) and killed them before each command that changes the disk, then let follow: the same start again, `remove`, or a person who edits a file or fills the
empty place; Temp on the same disk and, imitated, on another; dash and bash: 408 kills. Each time every file of the person's was in the folder or in Temp, the skill was whole in one version (but for an
edit made after the break), the note named exactly what lay in Temp, and nothing of the work was left. The first form had two faults, mended above: the note was lost if somebody had filled the place, and a
second file that could not be moved left the first one moved. In PowerShell 5.1: a folder with a read-only file moves; one with an open file is refused at once. Not tried: a real second disk, a power cut,
Windows without long paths (the setting is on here), the twin.

**Where to.** `mktemp -d "/var/tmp/skill-refresher <skill> <date> XXXXXX"`, one constant that the tests replace. Windows: `%LOCALAPPDATA%\Temp` instead of `%TEMP%` **[L 2]**: it is the same folder unless
somebody has moved it, but always by its long name, on the disk of the home folder, and the same for the scheduler, an agent's sandbox and a remote session. Inside, one folder for each place, its path from
the home folder with `-` and without leading dots (`claude-skills-demo`, with a number if it is taken): a dot would hide it from whoever looks. systemd clears by the times of each file, and a rename leaves them old, so files unused for
a month would go the next day: they are touched (`touch -a`) after the move. That macOS clears `/var/tmp` I found nowhere, and Windows does it only by Storage Sense: so "may clear".

**The note**, whole; each later move adds its two lines, and an entry whose things are not there any more is taken out then. The daily check deletes a note without entries:

> Written by skill-refresher, for the person whose computer this is. Nothing has to be done.
> What stood in the way of the author's files was moved out of this folder, not deleted. It is in the computer's folder for temporary files, which the system may clear at any time: what
> is not there any more is gone. This note may be deleted.
> 2026-12-30 12:00: cfg.json, tool.sh
> is now in /var/tmp/skill-refresher demo 2026-12-30 x7Kq2p/claude-skills-demo

It is addressed to a person and asks nothing, so that an agent has nothing to follow. `empty`, `superfluous` and `status` pass over it; `status` names the place while it exists (3 lines).

## 2. The state
Format 2. Nine lists become four; a folder has one record, `dir WORD WITH FOLDER`:
- `ok -`; `new BASE` (to be updated; BASE is the version it has, `-` if not known); `all BASE` (edits go too: `install`, a pasted address); `add -` (the place is empty); `in HASH` and `out HASH` (gives way
  with ours in its place, or without; HASH is of its `SKILL.md`, or `link`). `yes`, `way`, `base` and `own` go.
- `other` and `file` as today; `had VERSION HASH FILE` is `base_files` and `old` in one: whatever the author is known to have had.
- Format 1 is read as `dir` (ok, new, add), `other`, `file`, `old`, which is all that 0.5.0 writes; what today's 0.6.0 has beside that is passed over. A `new` without a base is looked at anew.

## 3. What goes with the certainty
- **Whose skill is it?** The `SKILL.md` is that of some version, or `alike` with the text at hand; else it is another one. No reading of old versions, no "nobody can tell", nothing put off.
- **Which version is it?** By the exact text only. An edited or empty `SKILL.md`: version not known, the author's files come, what is not the author's moves **[D 2]**. `author_ever` stays: it tells an old
  file, which is replaced, from an edit, which stays.
- **Mine or an edit?** Not asked any more: a file under a name of the skill is the skill's **[D 1]**.
- **While a newer version waits:** what fits no version is an edit and stays, and the folder is brought to the installed version at once **[D 5]**. One line stays: a `SKILL.md` that is exactly that of the
  waiting version is left until then, else a newer copy would be put back by some days.
- **Git.** `unsent CLONE` (12 lines) for `unpushed`, `alone`, `tagged_here`, `tied`: git answers; `.git` is a folder; no edit of a tracked file; no stash; no commit of HEAD or a branch that no remote
  branch has; one worktree. A clone whose author has rewritten the history since counts as not sent, and is named. `mend CLONE` (14) for the four that sort out a broken checkout by who wrote what: of the
  files between HEAD and the version it was going to, whatever is neither's moves away, the rest goes back to HEAD, then the update begins anew **[D 7]**.
- **A clone of this very skill with commits of one's own, and its address:** moves away whole like any other, an ordinary folder comes **[D 3]**; `ahead`, `were_there`, the way `on` go.

## 4. Functions and lines

| part | sh | ps1 |
|---|---|---|
| gives way, after a kill | 178 → 55 | 198 → 53 |
| which version, whose skill | 162 → 56 | 161 → 52 |
| clones | 127 → 52 | 146 → 61 |
| what an address does, and what is said | 152 → 81 | 184 → 97 |
| base, plan, state, a run | 181 → 156 | 194 → 167 |
| one way to find a folder | 59 → 31 | 76 → 43 |
| new | 0 → 74 | 0 → 84 |
| **together** | **859 → 505: −354 of 3,420** | **959 → 557: −402 of 3,623** |

- **Go (32 | 31):** aside_of, aside_there, only_ours, overtaken, swap, crowded, let_go, bring_back, aside_again, begun_only, leaves, wish_over; older_ones, read_all, like_what, put_off, perhaps_own,
  half_fits; by_whom, cut_off, begun_here, were_there, alone, tagged_here, tied, ahead; ours_so_far, lets_go, what_was_there, still_there, what_was_replaced; where.
- **Change:** gives_way, see_out, put_back (into `go_on`), finish, place, can, edited, first_look, what_it_has, take_back (`mend`), unpushed (`unsent`), pull, survey, yields, change_source, tell_before,
  based, set_base, has_version, plan, settle, ready, look, ours, unlike, load, save, moved, find_given. `survey` gives one list of records instead of six; `turn_on` only merges it.
- **New:** beside, away_for, note_in, note_left, authors, keep_age, exchange, go_on, one ranking of the folders of a repository.
- **Long lines [L 4]:** 271 lines over 160 letters stay in sh, 352 in ps1. 36 and 42 are texts, which by a mechanism of ours are one line. Breaking the others adds some 245 and 320 lines, so by the count
  of lines most of the win is gone again (about −110 and −80 in the end); in bytes it stays: about −30 KB of 253 and −33 KB of 280.

## 5. README, word for word
Without a mark: follows from the brief, so the developer has agreed.
1. End of "How it works": "… schedules the updates; in a skill's folder it leaves nothing of its own but a note, if something of yours had to be moved out of there."
2. New, first under "What it updates": "**Nothing of yours is deleted.** In a skill's folder the program deletes or overwrites only files that are exactly as the author once had them, and empty or damaged
   ones. Whatever else is in the way is moved to the computer's folder for temporary files, and a note in the skill's folder, `WHERE_ARE_MY_OLD_FILES.txt`, says where to. The system may clear that folder,
   on Linux usually after 30 days, so take back in time what you need. If something cannot be moved, nothing is replaced in that folder, and you are told."
3. "A file of the skill that you have edited stays as long as the author does not change it. When they do, theirs takes its place, so updates never stop, and yours is moved away."
4. "Files that the skill does not have stay. If a later version brings a file or a folder under a name that yours has already, yours is moved away." [D 1]
5. "When you turn on a skill that something else has installed, the program finds out which version it is and what you have edited in it, by the history of each file that does not fit. If the site does not
   answer, nothing is replaced that day. If it cannot be found which version it is, because `SKILL.md` has been edited or is damaged, the author's files are put in, and those of yours that have the same
   names are moved away." [D 2, D 5]
6. "`install` with the address of the skill's page brings the author's in the programs that you name, and says which of yours it has moved away. Files that the skill does not have stay then as well."
7. On a clone, the last sentence: "With the address of the skill's page such a folder is moved away as a whole, if all of it is pushed somewhere, and an ordinary one comes in its place." [D 3]
8. "`install` replaces every file of the skill that is not as the author has it, moves yours away and names them, `add` leaves edited ones; …" (the rest as it is, without "Where it is not certain whether
   …").
9. "Another skill of the same name there is **replaced as a whole**: its folder is moved away with all that lies in it, also if it was installed by `git clone`. If there is only a link …" (as it is).
10. "Not touched, and you are told: a folder under git with changes, stashes or commits that are not pushed, or on which other folders depend; a folder without a `SKILL.md` …" (as it is).
11. "The answer says where to what was there has been moved. If the skill was kept up to date from another source, it says from which, with the command that takes it back." [D 4]
12. "A copy counts as this skill if its `SKILL.md` is that of any version, or if more than half of it is as in the version that is being installed or was installed last. Any other counts as another skill:
    an old version that somebody has edited, or one whose `SKILL.md` is empty, too." (In place of the whole paragraph.)
13. "If the skill is kept up to date already, the new program gets the version that the others have, and a newer one goes on waiting." (The next sentence goes.) [D 5]
14. Another source: "Only the files of the old skill go, those that you had edited are moved away; what you or the skill have saved beside them stays and is named."

The same in "For an agent", `SKILL.md` of our skill ("No copy is kept …" becomes where to look) and the heading 0.6.0 of `CHANGELOG.md`.

## 6. Tests, commits
**Expect something else** (scenarios of `tests/test.py`):
- moved instead of gone or kept: `edits_in_an_ordinary_folder`, `install`, `install_over_another_skill`, `install_from_another_source`, `install_over_clones_with_more` (new files of a clone go along;
  submodules and tags are not asked), `adding_again`, `dialogue_addresses` (no command that takes back), `files_in_the_way` (a folder in the way moves), `the_last_before_the_trial`;
- own files: `what_must_not_be_forgotten`, `files_that_an_older_version_had`, `clones_with_commits_of_the_person` (all with an address), `clones_and_files_of_the_person`;
- older and uncertain copies: `an_edited_copy_of_an_old_version` (the login goes along), `what_was_put_off` (goes but for the host that does not answer), `a_version_that_is_not_found`;
- after a break never back: `the_last_word`, `turned_off_after_a_break`, `a_break_and_what_the_person_does_then`, `clones_that_git_cannot_bring_on`.

New: my trial of part 1 as a scenario for both scripts (a kill at each step), a disk without room, the note (added to, cleared, not counted), the state of 0.5.0, the texts of both scripts compared.

**Order of the commits**, each in both scripts with its part of README and the tests: (1) `judging` goes, the texts are compared; (2) single files: moving, note, `finish`; (3) whole folders: `exchange`,
`go_on`, format 2, `survey`; (4) versions: part 3 without git; (5) git; (6) sh: "no answer" is 2 (17 functions), one helper for a row about a folder, codes for reasons; (7) one ranking; (8) long lines,
nothing else in it: checked by `declare -f` of bash and the syntax tree of PowerShell, which must be the same before and after.

## 7. Otherwise than the brief
- **[L 1]** The old folder goes to Temp before ours is in place, not after: else a full disk leaves it beside ours for good, though "nothing is replaced" if it cannot be moved. And one hidden folder
  instead of two names.
- **[L 2]** `%LOCALAPPDATA%\Temp`, for the reasons in part 1.
- **[L 3]** "Of equals none is taken" not in the search. Where a repository keeps the same file in two folders, as those do that are a plugin as well, the search takes the shorter path today; none would
  mean "no source found" for skills that are found now. In the data of the study 15 to 18 % of the repositories had the skill in more than one folder at some time. One ranking serves all; only what is done
  with a draw stays different.
- **[L 4]** Long lines: comments go above the line and code is broken, in the last commit; texts stay whole. If the diff is not worth it to you, only the functions that this rework touches.
- **Kept, though the moving would allow less:** a clone with work that was not sent would lose nothing either, for `.git` moves along. But Temp is cleared, and 12 lines are cheap for that.
- **Not worth it:** `turn_on` in more parts than `survey` takes from it: a list of steps that nobody else needs.

## 8. For the developer
"Moved" is always: to Temp, with the note. I would do each of them.
- **[D 1]** A file or folder of one's own under a name that a later version brings: stays today (a folder stops the update); then moved. About −20 lines in each script and a list of the state.
- **[D 2]** A copy that was not kept up to date yet and whose `SKILL.md` was edited: today that edit stays if half of the files fit; then the edited files are moved at once and the author's come.
- **[D 3]** A clone of the skill with commits of one's own that are pushed to a fork, and its address is given: today it stays a clone and changes over; then it is moved whole, and an ordinary folder
  comes.
- **[D 4]** The answer no longer says from where a replaced skill was, with the command that takes it back; it says where it lies. For a skill that was kept up to date from elsewhere the command stays.
- **[D 5]** What fits no version while a newer one waits: today the folder is left until then; then it is updated or moved at once.
- **[D 6]** Windows, a folder of skills on another disk than Temp: a whole folder cannot be renamed there, and copying it by hand is where links and 10 GB go wrong. So it is refused, with "move it away
  yourself"; single files do move.
- **[D 7]** A clone whose update was broken off, and a file in it was edited before the next start: today it is sorted out by who wrote it; then the edited file is moved.
