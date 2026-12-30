# What the chains found for the rework

## A host that is silent at one question (part 2), on the scripts of 7d1ce09

Nothing was found: no folder was replaced, moved or changed because of a silence, no skill passed for gone, no file of the author's for an edit, and in the end each folder and `status` were those of the same chain with all answers. What was run, in Linux: the groups `silent` and `silent-git` (61 chains, no connection at each of 1,040 questions) and `refused` and `refused-git` (61 chains, a 429 at each of 1,040). Windows: 6 of these chains, 113 questions, with the same result.

The step does find such faults. Two were put into copies of the sh script:

- The one that `dc5cf62` has mended (`all_read` is not cleared between two attempts): `old: changes tool, changes tool, days pass, on by address, moves, comes, puts former in claude, day silent anywhere`. At most of the 24 questions an old `tool.sh` passes for an edit of the person's, and the copy stays at the former version, "up to date".
- No answer about a file counts as "there is no such file" (`unanswered` made empty): `far behind edited with own: on by address refused anywhere, again`. The folder of the person's is taken for another skill and replaced, `login.txt` is lost.

**Limits of the step, for whoever relies on it:**

1. *One silent question is often got round:* where the feed of GitHub does not answer, the script asks the counted lookup instead, and learns the same. So a fault behind both is reached only by a neighbouring question. A host that falls silent at the Nth question **and stays so** until the program pauses (the network goes in the middle of a start) would reach it, and is the commoner case in life. Not built: it was not asked for; it is a few lines in `Silence`.
2. Questions that are sent together come in another order each time, so of these now and then one is never silent in a run; it is then named under the chain, "always answered".
3. GitHub alone: the chains have no skill from GitLab or Codeberg.
4. The program's own renewal is asked for in these starts too, but the stand-in has no such repository, so only "there is none" and silence are seen there.

## The checks for the new promises (part 1)

They were tried on `7d1ce09`, which does not know of moving yet, and on `1c07032`, where single files are moved but not whole folders. What is odd there and belongs to steps still to come (whole folders, versions, clones) is not listed.

**For the builder, on `1c07032`:**

1. A start that is killed after it has made the folder for temporary files and before it has moved anything leaves that folder there, empty; the next start makes another. `old: on, edits, new version, comes broken at 14, day` (the same at 15 to 17). Nothing of the person's is touched.

**Seen on `7d1ce09`, to be looked at again once clones are done:**

2. `other clone new file: install`: "What lies there now stays until the new version can be put in its place" is said although ours has been put there in the same start.
3. In a folder that cannot be written to the shell's own complaint ("mv: cannot move …", "rm: cannot remove …: Permission denied") stands in the answer, besides the program's sentence; seen on both commits: `its clone with own, claude link to other clone: in use, install other`.

**The wait by the site's own log** (`BY_LOG` in `tests/paths.py`; None: a version may come by either count, True: by the log alone). With True today's version is odd in 10 of the 22 chains, as it should be: a version that has lain there for days waits once more, and one that was up two days ago, withdrawn, and published again an hour ago passes for old when the skill is turned on: `plain: new version, days pass, withdrawn, one day, published again, half a day, on, comes`.

**What the promises leave open, and how the checks take it:**

- A file of the person's own where the author brings a folder of that name: moved, for there is no other way. (The lead's answer to [D 1] speaks of a file under the name of a file, and of a folder in the way.)
- `install` with the address, and a file of the person's own under a name that the version has too: moved, by "every file of the skill that is not as the author has it".
- A clone with git's own lock left in it, or with a commit that only a tag has: may stay or be moved away as a whole.
- An old copy that is exactly the author's and goes from a second folder (Codex): may be deleted instead of moved.
- An edit in a clone after a kill in the middle of git's update: git may refuse because of it, as ever, or it is moved away.
- After a kill the answer of the next command need not say where the former skill lies, if the note does.
