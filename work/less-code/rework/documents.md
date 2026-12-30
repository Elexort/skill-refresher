# What the rework changes in the lead's documents

Ready text, by document. Names are those of the sh script. What is not named here still holds.

## ARCHITECTURE.md

**Where things are on the user's machine**, in place of "In a folder of skills, only while something is done there: …":

- In a folder of skills, only while something is done there: `<skill>/.skill-refresher/`, the files to be put in place, and `.skill-refresher.<skill>/`, a folder that gives way: `new` is ours, `old` the former one, on its way to the folder for temporary files.
- In the computer's folder for temporary files (`%TEMP%`; `/var/tmp`, for `/tmp` is emptied at a restart): `skill-refresher-<skill>-<date>-XXXXXX/`, what had to give way, one folder for each start; the system clears it. In the skill's folder `WHERE_ARE_MY_OLD_FILES.txt` says so, until nothing of it is there any more.

**A run**: 3. ends with "A new one is only written down, with the time since when it has been there (`lain`)."

**State**, in place of the paragraph:

- **State** (`load`, `save`; `Read-State`, `Save-State`): lines "key value" after the number of the format, 2; the comment above them says what each key means. A folder has one record, `dir WORD WITH FOLDER`: the word says what is still to be done with it, and with which text there it was agreed; whoever changes one uses `put_down`. `had` is all that is known of what the author has had. The state of 0.5.0 (format 1) is read and turned into this one. `save` writes nothing once the skill has been removed, even if it was turned on anew: this is how `remove` stops a run that is going on.

**Is there no such repository?**, **Many files at once**: add to the second: "A question without an answer, or with 500 and more, is asked once more after two seconds, here and in `web` and nowhere else; a refusal (403, 429) never."

**A skill that has moved**, in place of "looked for in its repository, once for each new commit: the same file, a folder of its name, its name inside. Of several …":

- looked for in its repository, once for each new commit, by the one ranking of all SKILL.md of a list (`ranked`: the same file in a folder of its name, the same file, a folder of its name, any other; `Get-Ranked`), which the search, `find_given` and `name_new` use too. Of several that fit equally well none is taken here (`equals`); the search takes the shorter path (`likeliest`), the dialogue asks. "The only skill there" is never enough, and one with another text that was already there beside ours is another skill (`newcomers`; …as before…). Of one that is not on yet the list before the commit that took it away is asked for: so the address of an old folder works too.

**Who asks**: in place of "what a person has agreed to replace is in `$T/agreed` …": "what a person has agreed to is in `$T/gives` before it is called, as records of the state, and what is to be installed anew in `$T/into`. The state keeps the agreement with the hash of what was there (`yes`, `in`, `out`) until it is done: the version may have to wait."

**How old is it**, in place of the paragraph:

- **Since when has it been there** (`lain`, `before`, `logged`; `Get-Lain`, `Get-Before`): by the host's own log only, day by day backwards, for a new version, for turning on and for the program itself alike; `seen` is set back by so many days. One question for all days would not do: a version that was withdrawn in between would pass. At GitHub the feed of the folder tells the days, uncounted; a merge brings in commits of any date, so for the earliest day the files themselves are looked at. `before` answers with the oldest state for a branch younger than the time asked for, so the age of the branch is asked too; Codeberg does not tell it, so there a branch that has had one state only waits.

**What is done to a skill's folder**, in place of the paragraph:

- **What is done to a skill's folder**: read `docs/folders.md` before any change there. Only a file that is exactly as the author once had it there, an empty one and our own are deleted or written over; whatever else has to go is moved away, first the note, then the move, then ours (`plan` says it for each file, `place` does it, `move_out` moves). A folder that gives way goes as a whole (`exchange`, `go_on`: three renames, each of which tells the next start what is left). Never back: what was broken off is finished (`go_on_all`). Whether a copy is this very skill: `ours`, `edited`. Clones, which git updates: `pull`, `mend`; whether one may be moved: `unsent`. No answer is not a no.

**Reasons** (new):

- **Why an address is no good** (`wrong` with `kind`; `$G.Wrong` with `$G.Kind`, set by `Set-Wrongness`): a sentence for people, and beside it a code by which the dialogue knows what helps: `later` (no answer), `look` (the address), `folder` (that of the skill's own folder is needed), `other`. No sentence is ever read by the program; whoever needs to know a reason adds a code.

**Easy to break**: take out "In the sh script "no answer" is 1 in some functions and 2 in others …" and "Some texts are read by the program itself …". In their place:

- In the sh script 1 is "no" and 2 is "no answer" in every function; 3 and more are said in the comment above it. Under `||` and `if` the two are one: ask `$?` where no answer must not pass for a no.
- A test takes the texts out of both scripts and compares them; `ONLY_SH` and `ONLY_PS` in `tests/test.py` name those that only one has.

## docs/folders.md

**Above all else**, in place of the first point:

- Nothing of the person's is deleted. Only a file that is exactly as the author once had it there, one that is empty or full of zeros, and our own are deleted or written over. Whatever else has to go is moved to the folder for temporary files, and a note in the skill's folder says where to. Only what is in the way moves.

**Is it this skill?**, in place of `edited`, and of the point after it:

- A clone, while git is missing: nobody can tell. One that is on stays in the list; another is written down without a hash (`-`), so that it is asked about again, and not taken for another skill for good.
- **`edited`**, before something would give way to an address: is more than half of the SKILL.md that is to come, or of the one installed last, in it? It is not held against older versions, by the developer's word: an old copy that somebody has edited is moved as a whole then, a login beside it too. An empty one as well, if the folder is not kept up to date already.

**What is the person's in it: the base**: the base is in the folder's record (`new BASE`), what that version had in `had`. In the table the fourth and fifth row, and the text of `own` and `wish_over`, become:

| The new version | The base | In the folder | What is done |
|---|---|---|---|
| another one than the base | has it | another text | it is moved away, and the author's takes its place |
| has it | has it not | another text | stays; from now on it counts as an edit, for the installed version is the next base |
| has it, where the person has a folder of that name, or the other way round | | | what is in the way is moved away |

- `all` in place of `new`: every file of the author's that is not so is moved away and brought. It holds until the folder is `ok`, over a break and a wait too, for nothing is lost by it.
- "Without a base `plan` writes over edits": it moves them away and names them; so `first_look` still comes first, or much is moved for nothing.
- The version of an edited SKILL.md is not looked for in the texts: the base is `-`, and files that only an older version had stay and are named.
- Take out: "`old`, the base and `own` say in three ways what a folder may have, which is debt": `had` alone says it now.

**What gives way**, in place of the whole part:

- The state's records `yes`, `in` and `out` hold it, with what lay there when it was agreed, because **the agreement is for that alone, and for the source it was given for** (`gives_way`; `goes_over` leaves them out).
- `survey` decides about every folder before the first one is changed, by one way for `install` and `add` with an address. Without an address another skill never gives way.
- `exchange`: ours is built whole in `.skill-refresher.<skill>/new`, the note in it. The folder is renamed to `old` beside it, which Windows refuses at once if a program is at work in it, and then nothing has changed; `new` is renamed into the place; `old` goes to the folder for temporary files. `go_on` does whatever of this is left: a start that was killed is taken on from what lies there, also by `remove`.
- On another disk `mv` copies and then deletes, on Windows we do so ourselves (`Move-Folder`: copy, compare the hashes, delete). Half a copy is deleted; hence `old` first.
- What was put into the empty place between two starts is never written over: it is moved away if an address was given, else it is named.
- A clone goes with `.git` and all new files. Only `unsent` is asked before: an edit of a tracked file, a commit or a stash that no remote branch has, a repository that other folders hang on. Tags, commits in submodules, and files that git was told to pass over are not asked about: they move along.
- Of a link only the link goes, also when the source changes (`lets_go`).
- With another source (`change_source`, `goes_over`) what this program has put there goes by its list, file by file; only a folder of which nothing is known, and a clone, goes as a whole. So a wrong address and then the right one cost no login.
- The answer says where what was there lies and whose it was, as far as that is written down (`what_was_there`, `tell_moved`).
- `.git` holds read-only files, and paths in the folder for temporary files may get longer than 260 letters: on Windows go through `Move-Folder` and `Remove-Folder`.

**What was broken off**: in place of the second and third point:

- The daily run, `add` with a name and the dialogue finish it with the host. `remove`, and `install` and `add` with an address, first finish it without one (`go_on_all`), or, if not all files had come, leave the folder as it was. Nothing is put back.
- Before going on look at what stands there **now**: files that somebody has edited since are moved away like any other.

**Folders under git**: `begun_at`, `mend` before anything else is asked of the clone; take out what is said of `unpushed`, `tied`, `crowded`, `were_there` (journals) and of tags.

## docs/choice.md

- "The way", 5: which SKILL.md of a repository is meant is said by `ranked` (ARCHITECTURE.md, "A skill that has moved").

## docs/testing.md

- Chains: an edited copy "far behind" beside a clean one, and `add` with an address: it is held against that clean copy, for the latest version may still have to wait.
- `without_git(h)`: from then on this home has every program but git; it returns how to give it back.
- `BY_LOG` in `tests/paths.py` is to be True now: the wait is counted by the log alone.
- `the_wait_by_the_log`: `world.instead` with a function that knows the questions to the log. A version that is pushed and first seen a day later has lain there for a day: write `h.daily(0.1)` where a count is to begin at the first look.

## ROADMAP.md

- `loose-ends`, `one-way-to-find`, `seldom-on`: done, out.
