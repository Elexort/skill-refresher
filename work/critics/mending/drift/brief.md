# What lies in a folder, when it is not what the state says

Read `../common.md` first. Document of this part: `docs/folders.md`; read it whole, above all "What is the person's in it: the base" and "Folders under git".

What it is for: other things work on the same folders: git, tools for dotfiles, backups, other installers, a second computer. The state says what this program has put there, and today it believes that this still lies there. So an old version stays for good, a new one is called damage, and answers are untrue.

## Yours

N-1, N-4, N-9, F-3, C-16, A-7; and N-11's part that is a fault of the program, if there is any.

## Decided

- The folder tells what lies there; the state tells only what was put there. The check of each day finds the difference with what is on the disk alone: while nothing differs no host is asked a question more than today, and no large file is read.
- A file that is exactly as the author once had it is nobody's edit, whichever version it is of. An older version that something has put back is brought up to the installed one at the next check; it does not wait for the next version. The table in `docs/folders.md` holds for everything else: what the person has edited stays.
- A folder that fits the version that waits is ahead: it is left alone until the wait is over, and `status` says that something else has put it there.
- A clone whose HEAD is behind the version, and in which nothing of the person's stands against it, is brought on as at an update. For one that the person has put on another branch or on a commit of their own choice go by what `docs/folders.md` and README say today; if they say nothing, ask.
- The lines that `gh skill` writes into SKILL.md are neither the person's nor damage.
- An answer never says "the latest version is installed" of a folder whose files are not so: it says which files are not, and that they stay.
- SKILL.md is missing, but other files of the author's are there: it comes again, as README promises of every missing file. If nothing of the author's is left, the person has deleted the skill, as today. (This changes a sentence in `docs/folders.md`; if you find a case in which it does harm, ask.)
- A-7: the four questions about a folder's record get names, in both scripts, and all places use them.

## Where it is easy to go wrong

- An edited file differs every day. What the host has answered about one text need not be asked again: 60 counted questions an hour at GitHub have to do for the person's own commands too.
- The next feature is the way back to the former version (`work/way-back-and-collections/design.md`): a person goes back on purpose, and that version is then not brought forward until the next one comes. Build it so that this is one more word in the state and not an exception to your rule; do not build the way back itself.
- Chains, chains: `tests/paths.py` has the groups; add the events "the old version is put back" and "the waiting version comes from elsewhere", for folders and for clones, and let them meet everything else. Run the groups that they touch, not only the new chains.
- Another mender (`memory`) changes `load`, `save`, `lock`, `finish`, `go_on_all`, `went_wrong` and the calls of git at the same time.
