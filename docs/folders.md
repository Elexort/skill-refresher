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

## The programs' folders

The lists are in the script, each with what belongs there above it (`SHARED`, `OWN`, `ALSO`). People type the names without quotes: nothing but letters, digits, blanks, dots and hyphens.

- `OWN` is not known to read the shared folder, so `install` offers it by its own name. `ALSO` reads it, or is an older place of a program, so a second copy there would show twice: such a program is given the shared folder. The shared
  folder itself counts as a program, `UNIVERSAL`.
- A program is here if the folder that holds its `skills` exists (`is_here`). Do not look for the program itself: one that was never started has left nothing yet, of a deleted one the settings stay, and each has another installer on
  every system.

## Is it this skill?

- **`ours`**, at every look over the folders (`look`). Yes, if SKILL.md is that of a version the source ever had, or `gh skill`
  has noted the source in it (it writes lines of its own into the file, so its hash is in no history). A folder that is updated
  already stays ours while more than half of the last SKILL.md is in it (`alike`), or while its SKILL.md is empty or all
  zeros. Anything else is left alone, and with its hash noted it is not asked about again until it changes.
- **`edited`**, before something would give way (`install`, and the question about programs): is more than half of the SKILL.md that is to come, of the one
  installed last, or of any copy from there that lies unedited in another folder, in it (`texts_of_it`)? With such a copy
  the one to come is not read, for the latest version may still have to wait. The one installed last is the text in our own folder; where only clones have been
  updated, or a start was killed at its very end, it is that of a version before, and an edited copy of that one is known by it too. As long as there is none,
  since the skill could be put nowhere yet, the host is asked for that of the version that is to come. `enable` does not ask this: such a copy is left alone. It is not held against other older
  versions, by the developer's word: an old copy that somebody has edited is moved as a whole then, a login beside it too; so
  is one with an empty SKILL.md, if the folder is not updated already.
- A clone, while git is missing: nobody can tell. One that is updated stays in the list if its SKILL.md is there; another is written down without a hash (`-`),
  so that it is asked about again and does not pass for another skill for good.
- A folder without a SKILL.md of its own is not touched, for other skills may lie in it. One that is updated drops out of the list then, whatever else
  is left there: somebody may have deleted the skill, or switched it off by renaming its SKILL.md. When that is there again, the next check finds the
  copy, unless that SKILL.md was edited: without a record nobody knows it then (`ours`). An empty SKILL.md is mended, and one that a broken-off update
  of ours has still to bring comes (`is_a_copy`, `add`).
- **Links into a git checkout** (`lies_apart`). Two things that look alike are told apart:
  - A link of the skill's own, out of the folders of skills into a checkout: somebody develops the skill there, and it is left alone. Only the link goes, when `install` is to put the skill
    there (`leads_out`).
  - A folder of skills that is a link into a repository, as a whole or with the folder above it: many people keep their settings in a repository of their own ("dotfiles"). It is a folder like any other. Git shows there what an update changes, and the answer
    says so once (`git_shows`), for the person may wonder where the changes come from. By the developer's word (January 2027) only one thing makes a difference: if one of the remotes of that repository is the skill's own source, the
    skill is developed or cloned there, and is left alone, as `git pull` is what updates it (`of_the_source`). The addresses of the remotes are compared by owner and name alone, whatever the host, for people give it other names in the settings of ssh, and with the repository's former names too, as far as we have seen it renamed (`renamed_from`). A checkout of a fork whose remotes name only the fork is not known as one of the source. Where git gives no answer a folder that is new is left alone, with that
    reason; one that is updated already stays so, for the scheduler may not find a git that the terminal has. Where no link leads there nobody asks: then it is a folder within a repository, and has always been updated.
  - Where the remote of a clone is to say which source a skill has, the host counts too (`recorded`, `remotes_there`): to leave a folder alone by mistake costs less than to take a stranger for the source.
  - The same folder may be reached in both ways, from one program by a link of the skill's own and from another by its folder of skills: then the second counts.
  - The reason stands in the record of the folder, in place of a hash: `other link|source|unsure FOLDER`.
- One folder deeper, in `skills/group/demo`, nothing is searched, updated or listed, though some programs (Hermes) find skills there. Only where `install` has just put a skill does it look whether one of the name lies there already, and says so (`tell_deeper`).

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
  - `gh skill` writes its lines into SKILL.md, and not only these: it makes the whole head anew, sorted and with other quotes. So the text is in no history.
    What it has noted tells the version, and both heads are brought into a form of our own (`from_gh`, `plain_head`): if nothing but gh's work is
    different, the text counts as the author's. It leaves the author's comments out, so a comment in its text is the person's. A head written in a way that `plain_head` does not know differs, and then it is an edit, the safe side.
- Of a file that the author keeps by Git LFS the source's list and `raw` have only the pointer. One that the folder's version had
  already is left out of the plan (`no_pointer`): the real file lies there, or the person has deleted it. If it is new in any of
  the folders, the version is refused.
- Compare with the source's hashes by `hashes` or `same`, not `blob`: a clone made on Windows has other line ends.

## When something else has worked on the folder

Git, a tool for dotfiles, a backup, another installer, a second computer work on the same folders. So the folder tells what lies there, and the
state only what was put there: a folder that is `ok` is held at every check against all versions that are known here (`strayed`), with what is on
the disk alone. Files over 1 MB are not read for that, only by `enable` and `status`. `what_lies` finds the version that the folder fits best, and that is its
base from then on. Only names that the installed version has too are counted, and of equals it is the installed one, unless another is there exactly: neither a file
that is missing nor one that the author has dropped and somebody has put back is a sign of another version, and with a wrong base an edit of the person's would give
way. But while a version waits, a file that only a later one has is a sign of that one, if it has been read: an edit beside it counts as made on the later version, and
stays when that is installed.

| The folder fits best | What is done |
|---|---|
| the installed version, and all is as in it, or edited | nothing |
| the installed version, but a file is missing, empty or full of zeros, or as in an earlier one | that file is brought at this check |
| an earlier version | it is brought up at this check, as at an update: what was edited stays by the table above, what only the earlier one had goes |
| the version that waits, or while one waits another that came after the installed one | it is ahead, and left alone until the next version is installed. Then it is the base |
| a later version, and none waits any more: the author has taken that version back, not the skill | it is brought to the installed version at this check, as at an update: what only the later one had goes |
| the installed version, but a file is as in a later one | while a version waits it stays, else it goes, or the installed one's takes its place |

- A text that is not known here is asked about (`whose`), and only such a text: as long as nothing differs the check costs no question. What the author never had is
  an edit, and stands in the state (`edit`), so that an edited file costs one question for each version that is installed and not one a day. Why asked again with the
  next one: where a later version waits the host's history has it too, and nobody can tell then.
- Without an answer nothing is taken down of what was half told, the check does not count as made, and what is as in another version stays too: both may be of the
  same one, and a new SKILL.md beside old scripts is worse than an old skill for some hours more. What is missing is brought if nothing there
  is known to be of another version. A version that is due is installed.
- `had` keeps the version before the installed one for good (`former`), or what a copy had when the skill was enabled: it is what is put back most often, and then
  nobody has to be asked. Of any other the host tells, in the folder where the skill is now and in the one where it was before its author moved it (`moved_from`).
- Whatever the person has agreed to, and a folder on its way to the version, is not looked at: that goes on as it was begun.
- Nobody can tell whether the one who put an older version back wanted it so. A person who wants to stay with a version disables the updates.
- `status` and the answers name what is not as in the installed version, without asking anybody (`unlike`): what is missing, what the host has called an
  edit, what is of a later version, and what the next check will see to. Of a clone git itself is asked (`diff` against the version, or against HEAD where that is
  ahead): a file may lie there in another form than in the list, by Git LFS for example. What the person has added is not named. Only where git is missing, gives no answer or may not be asked the list has to do.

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
  hard link tells for certain (`far`): `df` does not know the subvolumes of btrfs. A folder that goes as a whole is renamed from `old` to `gone` between the
  two: whatever is left of it under this name is only to be deleted. Under the former one the half that a killed start had left would come back to its place,
  if the rest could not be moved then, and a clone would look edited for good. If it cannot be deleted, ours comes all the
  same; `left_over` tries it again at each check and names the folder until it is gone.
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
- Something may be in the way when the next start goes on with such a list: then the list is given up, and made anew when the folder is brought to the version. If an
  edited SKILL.md had been moved away by then, it is `add` too, with the version from before, so that other edited files still give way by it.
- A file may also go from the working folder while we are at it: a program against viruses takes it away. Then the rest comes all the same, the reason names the
  file, and the next check tries it again. Where a folder gives way as a whole, the former one stays until ours is whole.
- `disable` asks no host, so there a folder may stay with files of two versions in these two cases (`mixed`): it says so, and how to have it whole.
- After a state was lost nobody has looked yet which version a folder has: the record says `?BASE`, by the state of before. Where SKILL.md is edited, all the
  files tell (`what_lies`): the version of then, unless the folder fits another one better that is known here. What waited then is among those (`had +…`), for
  the state of before is mostly that of just before an update. Nothing of what is known is dropped until each folder has been looked at (`some_unlooked`).
  What was noted of the folders' own files (`edit`, `former`) is not taken over. A version that nobody remembers can still be the one that lies there; then
  the next one may move a file away that nobody has edited.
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
  so that it can begin anew; where git may not be asked (below) this one question is asked all the same, and `mend` says why it
  leaves the update as it is. Git deletes without a word what stands where it puts a file back, a folder with all that is in it too.
  So whatever stands there and is of neither version is moved away first, like anything else in the way: a folder in the place of a
  file, a file in the place of a folder (`in_way`, `of_either`). What is in the way of the new version only stays: `git checkout`
  refuses to touch it, and says what it is.
- It never goes back: the person may have pulled a later version. Where the one does not stand on the other, after a rewritten history, the dates tell
  (`is_later`).
- At every check it is asked whether the clone still has the version (`has_version`), of `HEAD` alone and without the network: a tool may have put it back. Then it is
  brought on as at an update, and by the same rules: one that the person has put on an older commit, or on a branch without commits of
  their own, too. What is only in the files and not in `HEAD` is git's and the person's business; `status` names it. Where git gives no answer or may not be asked (below) the clone stays as it stands in the state.
- Git is called through `clone_git` only, but for the few questions that are asked before the clone's settings are known, or where nothing else
  may be asked (`just_git`); what holds for every call stands in `its_own_git`. `clone_git` writes nothing into the index while it only looks, and for the network it is called through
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
- **A later version that another computer has put there, while on this one it was never seen waiting** (the wait there is shorter, and two versions have come
  between two checks) counts as edited until the next version is installed here, now and then until the day after. Nothing in it is touched until then.
- **Another skill put by hand into a folder that is updated** is noticed at the next daily check. Until then `status` calls the skill enabled.
- **After a start that was killed the answer may say less than usual.** If the same command with the address of another source is given again, not where the skill was
  updated from until then, for the state has the new source already; and `disable` and `uninstall` do not name a former skill that was moved away before the
  break. The note in the skill's folder names all of it.
- **Killed right after the skill was written down, then another copy put into the folder, then the address of another source:** the files of the former skill that
  nobody has looked at stay beside the new one, and are named.
- **A clone that its owner has left in the middle of a merge or a rebase** is called up to date while its commit is the latest one. Nothing in it is touched.
- **An unedited old copy that a program has only through a link into a checkout** does not vouch for an edited copy of the same old version in another folder:
  `install` moves that one as a whole.
- **The host has dropped the commit of the installed version, and another one waits.** Nothing can be asked about its files then: a file of an earlier version that lies beside an edit stays old,
  and `status` says that the host did not answer, until the next version is installed.
- **A file of the version that waits lies there beside an edit, and the next version takes that change back before the first one was due.** The edit is moved away: by the text nobody can tell on which
  version it was made.
- **The power goes right after an update that has changed `SKILL.md` alone, the state is lost, and the person has edited that file meanwhile.** The version before passes for the base.
- **Two homes on one computer with one folder of skills.** The note names the computer, not the home, so the check of the one takes out what the other has written.
- **Two worktrees of one repository, both with the skill,** share the mark of an update that git has begun (`refs/skill-refresher/…`). If git's lock was left in the one, the other may be mended at the wrong moment.
  `refs/worktree/…` would part them.
