# What the program does to a skill's folder

For whoever changes anything that writes, moves or deletes there. What users are promised: README, "Your own files and edits",
"Skills that git has installed" and "What happens to what is there already". Here: how it is done, why so, and where it is easy to go wrong. After a
change run `tests/paths.py` too (`testing.md`): nearly every fault of this part was found by chains of events, not by single
cases. The names are those of the sh script; the twin has the same parts, and a change goes into both.

Above all else:

- **Nothing of the person's is deleted.** Only a file that is exactly as the author once had it there, one that is empty or full
  of zeros, and our own are deleted or written over (`authors`). Whatever else has to go is moved to the folder for temporary
  files, and a note in the skill's folder says where to. Only what is in the way moves. So nobody has to guess whose a file is: it
  stays, or it moves.
- **No answer is not a no.** Where a host or git does not tell, nothing is replaced or moved in that folder that day; the others
  go on.
- **Only what the program itself has written in its own folder is believed** (`~/.skill-refresher`). What lies in a skill's folder is
  material, ours too: the folder may have come from elsewhere, or be another computer's as well.
- What waits is not downloaded, not even to see whether a file comes from it.
- Every folder has a copy of its own, and none is the main one: each is held against the source's list of files, so what is
  damaged in one does not spread. No hard links between them: a file is replaced as a whole, by agents' tools too, and that breaks
  the link, so the folders would drift apart unseen. No links to folders either: some programs do not see a skill behind one.

## Is it this skill?

- **`ours`**, at every look over the folders (`look`). Yes, if SKILL.md is that of a version the source ever had, or `gh skill`
  has noted the source in it (it writes lines of its own into the file, so its hash is in no history). A folder that is updated
  already stays ours while more than half of the last SKILL.md is in it (`alike`), or while its SKILL.md is empty or all
  zeros. Anything else is left alone, and with its hash noted it is not asked about again until it changes.
- **`edited`**, before something would give way (`install`, and the question about programs): is more than half of the SKILL.md that is to come, of the one
  installed last, or of any copy from there that lies unedited in another folder, in it (`texts_of_it`)? With such a copy
  the one to come is not read, for the latest version may still have to wait. `enable` does not ask this: such a copy is left alone. It is not held against other older
  versions, by the developer's word: an old copy that somebody has edited is moved as a whole then, a login beside it too; so
  is one with an empty SKILL.md, if the folder is not updated already.
- A clone, while git is missing: nobody can tell. One that is updated stays in the list; another is written down without a hash (`-`),
  so that it is asked about again and does not pass for another skill for good.
- A folder without a SKILL.md of its own is not touched, for other skills may lie in it. It drops out of the list of those that are
  updated: whoever has deleted SKILL.md has deleted the skill.
- Behind a link into a checkout (`by_link`) somebody develops skills. A skill's own link goes when `install` is to put the skill
  there (`leads_out`); if the whole folder of skills leads into a checkout, it is left alone then too.

## What is the person's in it: the base

The base is the version that this very folder has: it stands in the folder's record (`new BASE`; `-` if it was not found, `?` if
nobody has looked yet), and what that version had in `had`. Three checksums, of the base, of what lies there and of the new
version, tell an edit of the person's from a change of the author's. `plan` alone says what is done with each file ("another text"
is one that the author never had there):

| The new version | The base | In the folder | What is done |
|---|---|---|---|
| has the file | | nothing; or it is empty or zeros and the author's is not | it is brought |
| the same as the base | has it | another text | stays, an edit |
| another one than the base | has it | another text | it is moved away, and the author's takes its place: in an ordinary folder updates never stop |
| has it | has it not | another text | stays; from now on it counts as an edit, for the installed version is the next base |
| has it, where the person has a folder of that name, or the other way round | | | what is in the way is moved away |
| has it not | has it | as in the base or in an older version | goes |
| has it not | | anything else | stays |

- `all` in place of `new` in the record: every file of the author's that is not so is moved away and brought. It comes from
  `install`, and holds until the folder is `ok`, over a break and a wait too, for nothing is lost by it.
- Without a base (`-`) the author's files take the place of all that has their names, so edits move: hence `first_look` comes
  first, or much would be moved for nothing.
- The base belongs to **one folder**: one may have version 1, another version 2. `had` holds the files of all of them, with `-`
  before what is only known to be the author's, and `~` before what is of the source that the skill had before.
- **Of a copy from elsewhere the base is found out once, before anything is replaced** (`first_look`, `what_it_has`), and this is
  the easiest place to go wrong. What has to hold: an unedited copy of any version ever published becomes exactly the new one, and
  an edit made before the updates were enabled stays.
  - SKILL.md alone does not tell the version: authors change scripts without touching it. So of the versions with this text the
    one is taken that has most files in common with the folder; of equals the installed one, then the newest. Every file that does not fit is looked up in
    its own history (`author_ever`): whatever the author ever had there is an old version, the rest an edit.
  - An edited or damaged SKILL.md: the version is not looked for, the base is `-`. Files that only an older version had stay then,
    and are named.
  - A copy with the text of the version that waits is left until the wait is over: to look at its files would mean to download
    what waits.
  - Of a file at GitHub the size is asked for before it is downloaded (`by_size`): only a version of the same size can be the one.
- Of a file that the author keeps by Git LFS the source's list and `raw` have only the pointer. One that the folder's version had
  already is left out of the plan (`no_pointer`): the real file lies there, or the person has deleted it. If it is new in any of
  the folders, the version is refused.
- Compare with the source's hashes by `hashes` or `same`, not `blob`: a clone made on Windows has other line ends.
- `status` names what is not as the author has it, without asking anybody; whether it was edited or damaged nobody can tell.
  Zero-filled files come again with the next version or `enable`, missing and empty ones at the next check: to look into every file
  every day costs more than it gives.

## What is moved away

- First the note, then the move, then ours, so that nothing is ever moved without a note (`move_away`, for single things and for
  a whole folder). All or nothing: if one thing cannot be moved, the rest is put back, nothing is replaced in that folder, and
  the reason is said. What cannot be read counts as the person's, and cannot be moved by itself; with a whole folder that is
  only renamed it goes along.
- What lies in a folder that goes itself goes with it and is not named once more (`what_goes`): it would be looked for after its
  folder had gone, that would count as a failure, and all would be put back, every day anew.
- The program reads its note again (`still_away`): what is not there any more is left out when it writes the next one, `status`
  tells the last of the rest, and when nothing is left the note goes (`note_over`). So its words `AT_NOW`, `ALL_THERE`, `ALL_IN`, `ON` have to be
  understood by later versions too. What is there is told of, whatever computer the entry names: this one may have had another name then. What is not
  there may be on the other computer that has this folder of skills too: an entry that names another one (`HERE`) stays for a year, or until that one takes
  it out.
- One folder for each start, `skill-refresher-<skill>-<date>-XXXXXX/` in `AWAY`: `%TEMP%`, or `/var/tmp`, for `/tmp` is emptied at
  a restart. In it the names of the places, without blanks and without the dots that would hide them. What was moved is touched:
  the system clears by the last use, and what is old already would be gone tomorrow.
- To another disk it is copied, the copy is held against what is there, and only then that is deleted (`copy_away`, `copied`;
  `Copy-Folder`, `Test-Copied`); a copy that is not whole is deleted. Never by `mv` alone: after a failure nobody can tell whether
  it had begun to delete, and a file that is missing by then may just as well have gone by itself. Whether it is another disk only a
  hard link tells for certain (`far`): `df` does not know the subvolumes of btrfs.
- `.git` holds read-only files, and paths in the folder for temporary files may get longer than 260 letters: on Windows go through
  `Move-Folder` and `Remove-Folder`.

## What gives way as a whole

- The state's records `yes`, `in` and `out` hold it, with the hash of what lay there when it was agreed, because **the agreement
  is for that alone, and for the source it was given for** (`gives_way`; `goes_over` leaves them out).
- `survey` decides about every folder before the first one is changed, by one way for `install` and the question about programs. Only what lies
  in the programs that were named or chosen gives way. `enable` never replaces anything, with an address either (`none_from_there`): an
  address that is wrong must cost nothing.
- `exchange`: ours is built whole in `.skill-refresher.<skill>/new` beside the place, the note in it. The folder is renamed to
  `old` there, which Windows refuses at once if a program is at work in it, and then nothing has changed; `old` goes to the
  folder for temporary files; `new` is renamed into the place. That place is looked at once, before the move, which may take
  minutes: if somebody fills it meanwhile, ours waits beside it with the note in it, and the folder does not count as `ok`.
  What gives way with nothing in its place (`out`) goes last, when ours is everywhere (`see_out`).
- A start that is killed while `old` is on its way may have moved a part of it, and only the note in `new` says to where. So before
  `new` goes for another reason than that it is in its place, that note goes over to the folder that comes back or is there now
  (`clear_beside`). Where no note can be written, `new` stays, and the answer says where the note is.
- What was put into the empty place between two starts is never written over: it is moved away if `install` is to put the skill there, else
  it is left and named.
- A clone goes with `.git` and all new files, if `unsent` finds nothing in it that is nowhere else (see below).
- Of a link only the link goes, also when the source changes (`lets_go`). One to a clone of the very repository stays, and git
  updates that clone.
- With another source (`change_source`, `goes_over`) what this program has put there goes by its list, file by file; only a folder
  of which nothing is known, and a clone, goes as a whole. So a wrong address and then the right one cost no login. Only the folders that
  `install` was told to put the new one into go over; the former one stays in the others and is not updated any more, for a skill has
  one source. `enable` changes the source without touching any file.
- The answer says whose what was there was, as far as that is written down on the computer (`what_was_there`), and where it lies
  now (`tell_moved`); no host is asked for it. A command that takes back is given only for a source that the skill was updated
  from (`tell_change`): `install` with the programs where it gave way, a mere link to the former one included, or `enable` if it did
  nowhere. If that very start was killed,
  nobody says it any more: the state has the new source already.
- The lists of folders hold real paths, but for a link that gives way: that one stands there by its own path.

## What was broken off

Killed at any place, the next command or run has to leave each folder with one skill whole, or with what was there before; and
what the person has done meanwhile is theirs. It never goes back, but for a folder that cannot be moved and for a clone, whose broken-off
update git takes back, to be made anew (`mend`, below): what was begun is finished.

- The order of an update (`settle`): the new version goes into the state, the folders are marked `new` with their bases, and the
  state is saved. Then, folder by folder (`place`), a list begins in our own folder of the skill, `plan.NUMBER`, with the folder's path
  as its first line; all files go into the working folder `<skill>/.skill-refresher/NUMBER/`, each under the number of its line; and the
  list gets its lines and its `end`. From there on `carry_out` does it, now or at the next start (`finish`); without the `end` nothing had begun, and
  both are thrown away. SKILL.md comes last, then the folder counts as `ok`. First it is seen whether every file can
  be replaced (`can`), or nothing is touched there. Right before a file is written over it is looked at once more (`theirs`): it may
  have been edited while others were being moved. Then it stops there, and the next start moves that one too.
- A file in a working folder counts only if it is what the list says, by its hash (`only_ours`). If one is lacking and is not in its place either, the
  list is dropped as long as nothing of it is done; else the rest is done (`incomplete`), the folder stays one that is not finished, and nobody is told that it
  is. A working folder that no list of ours names is never acted on: one with a number may be that of another computer at work, or ours from before the state was
  lost, and goes after a day; what lies there without a number 0.8.1 or an earlier version has left, and goes at once (`clear_stages`).
  The state says that the folder is not finished, so its version is downloaded anew; if SKILL.md was on its way just then, the folder becomes one where
  the skill is still to be put (`add`), or it would pass for one whose owner has deleted the skill.
- A file may also go from the working folder while we are at it: a program against viruses takes it away. Then the rest comes all the same, the reason names the
  file, and the next check tries it again. Where a folder gives way as a whole, the former one stays until ours is whole.
- After a state was lost a folder with an edited SKILL.md has as its base the version of then (`?BASE`). If that is an older one than the folder's, the next version
  may move a file away that nobody has edited: it is the author's, of a version that nobody remembers.
- `disable` asks no host, so there a folder may stay with files of two versions in these two cases (`mixed`): it says so, and how to have it whole.
- **Whether a name may be used is said by `odd_names` alone** (`Test-OddName`), for a version's list and for whatever is read back from the
  disk: it leads out of the folder, or means our working folder, our note or `.git`, in whatever spelling the system takes for the same. Which spellings
  those are a list cannot tell for macOS (`ſ` is an `s` there): a name with other than plain letters is tried on the disk (`means_ours`).
- Of an exchange what lies beside the place tells what is left to do (`go_on`): `part` is thrown away, `old` goes, `new` comes.
- The daily run, `enable` with a name and the dialogue finish it with the host, even if a newer version has come out meanwhile.
  `disable`, and `install` and `enable` with an address, first finish it without one (`go_on_all`), or, if not all files had come,
  leave the folder as it was. Whichever of them it is says so in its answer, with where the former files are (`moved_before`, by the
  note in the folder): whoever sees an unexpected change has no other hint. The text is made while its skill is loaded, and kept under
  its name (`tell_later`): it must not stand in the answer about another one.
- What stands there is looked at **now**, not remembered: files that somebody has edited since are moved away like any other
  (`what_goes`), and another skill that somebody has put there is another skill.
- `disable` first renames `state` to `leaving` and deletes that last; whoever finds it goes on from there (`finish_leaving`). Else
  nobody would know of the task and of what was begun. The command that has gone on says so, whichever it is.
- For a start that is at work on the skill `disable` waits 15 seconds, and then leaves the rest to it: whoever ends his work on a skill looks
  for `leaving` and does what is left to do (`let_go`). A run stops as soon as it sees that the skill was disabled. An `enable` that has not
  written the skill down yet refuses; after that it goes on to its end, for what it says has to be whole.
- Our own folder of a skill is cleared away while it is locked, `leaving` last and then the lock: else a start that has just enabled the skill
  anew could lose its state.

## Folders under git

Git updates them (`pull`), never `place`: it fetches the very commit, and only if the commit's list of files is that of the
version.

- Two different questions. Before an **update**: is there a commit that the source never had for everybody (`own_commits`)? Then
  the folder is left as it is, wherever else the commit has been pushed, as `git pull --ff-only` would do. Before the folder is
  **moved away** by `install`: is there anything in it that is nowhere else (`unsent`): an edit of a file that git knows, a
  commit or a stash that no remote branch has, or a repository that other folders live from? Both are asked anew each time, and
  what git cannot tell counts as a yes.
- Tags and files that git was told to pass over are not asked about, nor are the commits of submodules: they move along with the
  folder. Edits in a submodule count; each is asked as a clone of its own (`edits_in`), for it has settings of its own.
- New files, those in `.gitignore` too, count in neither and stay: skills keep settings and logins there. A version that would
  write over one is refused.
- What this program has brought last counts as published, and so does what the source's main branch once had, by the clone's
  journal (`source_has`): after a rewritten history no branch has it any more. Git drops such entries after 30 days; what the
  journal no longer has counts as not published, the safe side.
- After an update the clone's own remote branch goes along (`take_along`), or its git says "1 commit not pushed" of what we have
  brought.
- The clone itself remembers what it was being brought to (`refs/skill-refresher/…`, `begun_at`), or files of a broken off
  checkout would pass for edits. `mend` takes such an update back by git's own means before anything else is asked of the clone,
  so that it can begin anew. Git deletes without a word what stands where it puts a file back, a folder with all that is in it too.
  So whatever stands there and is of neither version is moved away first, like anything else in the way: a folder in the place of a
  file, a file in the place of a folder (`in_way`, `of_either`). What is in the way of the new version only stays: `git checkout`
  refuses to touch it, and says what it is.
- It never goes back: the person may have pulled a later version.
- Git is called through `clone_git` only, which writes nothing into the index while it only looks, and for the network through
  `from_remote`: no question, no window for a login.
- **Git starts nothing there that the clone or a version of it names**, for a folder of skills may have come from anywhere, with its
  `.git`: no hook, no monitor, no filter, no tidying up, no program for the network other than https and ssh, and it goes into no submodule by itself. Nor does
  it write where the clone says. Most of it is turned off by name in `clone_git`; filters, hooks and settings for one address have names of their own, so
  `what_it_starts` asks which the clone's settings have. What the person has in their own settings for all repositories, Git LFS above all, goes on. A new call
  of git: see whether the command can start anything else (`diff` without `--name-only` starts `textconv` and `diff.external`; a merge its driver).
- Some of it cannot be turned off: a name with a `=`; what the clone tells the person's Git LFS to start; a file of the skill that is among the clone's
  settings (`include.path`, which counts from the file that says it), for what a version brings there holds in the middle of the checkout already; and a link within `.git`, for git writes through
  it. Then nothing is asked of that clone but its addresses, it is left as it is, and the reason says what it is (`starts.why`).
- So a clone with a filter of its own, such as git-crypt, looks edited to the program wherever git has to compare: it is left as it is, and the reason
  names the filter (`by_filter`).
- Git says that all went well even where it could not replace a file: look at the files afterwards (`go_to`).

## Known, and left as it is

Found when every chain of events was tried. Nothing is lost in any of them.

- **A pull request that the author has squashed.** The person's own commits stay in their clone and are nowhere in the source, so the clone is left alone until
  they give the address to `install`. To tell such a commit from any other, its changes would have to be compared with the author's: a guess where today none
  is needed.
- **A clone whose skill is the whole repository** is not led on when the author moves the skill into a folder of it: `status` says that the latest version has no
  `SKILL.md`, and the one that is there stays.
- **Another skill put by hand into a folder that is updated** is noticed at the next daily check. Until then `status` calls the skill enabled.
- **After a start that was killed the answer may say less than usual.** If the same command with the address of another source is given again, not where the skill was
  updated from until then, for the state has the new source already; and `disable` and `uninstall` do not name a former skill that was moved away before the
  break. The note in the skill's folder names all of it.
- **Killed right after the skill was written down, then another copy put into the folder, then the address of another source:** the files of the former skill that
  nobody has looked at stay beside the new one, and are named.
- **A clone that its owner has left in the middle of a merge or a rebase** is called up to date while its commit is the latest one. Nothing in it is touched.
- **An unedited old copy that a program has only through a link into a checkout** does not vouch for an edited copy of the same old version in another folder:
  `install` moves that one as a whole.
