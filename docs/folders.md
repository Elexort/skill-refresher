# What the program does to a skill's folder

For whoever changes anything that writes, replaces or deletes there. What users are promised: README, "What it updates" and "Where it
installs a new skill, and what an address replaces". Here: how it is done, why so, and where it is easy to go wrong. After a change run
`tests/paths.py` too (`testing.md`): nearly every fault of this part was found by chains of events, not by single cases. The names are
those of the sh script; the twin has the same parts, and a change goes into both.

Above all else:

- Nothing of the person's is lost without their word: an address, in a command or pasted, or a yes to a question. The two exceptions stand in README: an edited
  file of an ordinary folder whose author changes it, and a copy of which nobody can tell the version. What gives way is not kept aside, by the developer's
  decision (old copies would pile up), so it must be certain before it is deleted.
- **No answer is not a no.** Where a host or git does not tell, nothing is replaced or deleted in that folder that day; the others go on.
- What waits is not downloaded, not even to see whether a file comes from it.
- Every folder has a copy of its own, and none is the main one: each is held against the source's list of files, so what is damaged in one does not spread. No hard links between
  them: a file is replaced as a whole, by agents' tools too, and that breaks the link, so the folders would drift apart unseen. No links to folders either: some programs do not see a skill behind one.

## Is it this skill?

- **`ours`**, at every look over the folders. Yes, if SKILL.md is that of a version the source ever had, or `gh skill` has noted the source in it (it writes lines of its own into the file, so
  its hash is in no history). A folder that is kept up to date already stays ours while more than half of the last SKILL.md is in it, or while its SKILL.md is empty or all zeros.
  Anything else is left alone.
- **`edited`**, before something would give way to an address. More is at stake there, so SKILL.md is held against **all** versions (`like_what`, `older_ones`): authors rewrite most of the text
  from one version to the next, and an old copy with one line added would pass for another skill, be replaced as a whole and lose the login that lies beside it. An empty or zero-filled one
  says nothing of whose it is: repaired, not replaced. One with less than half of every version is another skill.
- If the skill is on already and a version waits, `edited` reads only the older ones. What is like none of them may be a changed copy of the one that waits: it is put off (`put_off`), not replaced.
- A folder without a SKILL.md of its own is not touched, for other skills may lie in it. It drops out of the list of those kept up to date: whoever has deleted SKILL.md has deleted the skill.
- Behind a link into a checkout (`by_link`) somebody develops skills. A skill's own link goes when an address is given; if the whole folder of skills leads into one, it is left alone then too.

## What is the person's in it: the base

The base is what this very folder had before (`based`, `set_base`; in the state `base`, `base_files`, `own`). Three checksums, of the base, of what lies there and of the
new version, tell an edit of the person's from a change of the author's. `plan` alone says what is done with each file ("another text" is one that the author never had there):

| The new version | The base | In the folder | What is done |
|---|---|---|---|
| has the file | | nothing; or it is empty or zeros and the author's is not | it is brought |
| the same as the base | has it | another text | stays, an edit |
| another one than the base | has it | another text | the author's takes its place: in an ordinary folder updates never stop |
| has it | has it not | another text | stays for good, a file of the person's own; `own` remembers it |
| has it not | has it | as in the base or in an older version | goes |
| has it not | | anything else | stays |

Each base carries a word: `edits` is this table; with `all` the author's files take the place of edits too, and only the person's own stay. `all` comes from `install`, or from an address pasted for a copy that is not
from there. It holds for that one start, and while a version waits or was refused; after a break it is `edits` again (`wish_over`), for the person may have edited something since.

- **Without a base `plan` writes over edits.** Whoever calls it asks `based` first, as `ready` does.
- The base belongs to **one folder**. `old` mixes the files of several versions: one folder may have version 1, another version 2.
- Of a folder that is up to date it is the installed version (`has_version`). **Of a copy from elsewhere it is found out once, before anything is replaced** (`first_look`, `what_it_has`), and
  this is the easiest place to go wrong. What has to hold: an unedited copy of any version ever published becomes exactly the new one, and an edit made before the
  skill was turned on stays.
  - SKILL.md alone does not tell the version: authors change scripts without touching it. So of the versions with this text the one is taken that has most files in
    common with the folder; of equals the installed one, then the newest. Every file that does not fit is looked up in its own history (`author_ever`): whatever the author ever had there
    is an old version, the rest an edit.
  - Where SKILL.md is only like that of a version, or damaged, the version counts as found if at least half of the other files fit; files of less than 20 bytes do
    not count (`half_fits`). An empty file fits every version, a licence too, and between two versions of a skill nothing but them may be the same (`research.md`). If it is not
    found, the base is `-`: the author's files go in, and a command names them.
  - A file that the author never had like that, under a name that came in after this text of SKILL.md, may be an edit or a file of the person's own: it counts as their own
    (`perhaps_own`), for that way nothing is written over.
  - A file that fits no older version while a newer one waits may be from that one: the base stays unknown, and the folder is left until the wait is over.
  - Of a file at GitHub the size is asked for before it is downloaded (`by_size`): only a version of the same size can be the one.
- Of a file that the author keeps by Git LFS the source's list and `raw` have only the pointer. One that the folder's version had already is left out of the plan (`no_pointer`): the real file lies there, or the person has deleted it. A new one refuses the version for that folder.
- Compare with the source's hashes by `hashes` or `same`, not `blob`: a clone made on Windows has other line ends.
- `old`, the base and `own` say in three ways what a folder may have, which is debt (`ROADMAP.md`): a new question of this kind goes to the base.
- `status` names what is not as the author has it, without asking anybody; whether it was edited or damaged nobody can tell. Zero-filled files come again with the next
  version or `add`, missing and empty ones at the next check: to look into every file every day costs more than it gives.

## What gives way

- The state's `way` holds it, with what lay there when it was agreed, because **the agreement is for that alone, and for the source it was given for** (`gives_way`, `begun_only`).
- `survey` decides about every folder before the first one is changed, by one way for `install` and `add` with an address. Without an address another skill never gives way.
  Where the dialogue proposes a source and a person says yes (`agree`, the state's `yes`), the skill's files go in, and whatever else lies there stays.
- `swap`: the folder is renamed to `.skill-refresher.<skill>` beside it, which Windows refuses at once if a program stands in it, and then nothing has changed; ours is put in
  place; then the former one is deleted (`let_go`). Before a clone goes three things are asked, `unpushed`, `tied` and `crowded`; its new files come over first, for they are nowhere else.
- Of a link only the link goes, also when the source changes (`lets_go`).
- With another source (`change_source`) what this program has put there goes by its list, file by file; only a folder of which nothing is known, and a clone, goes as a whole. So
  a wrong address and then the right one cost no login.
- The answer says what was there (`what_was_there`) by what is written down on the computer, with the command that takes it back; no host is asked for it.
- The lists of folders hold real paths, but for a link that gives way: that one stands there by its own path.

## What was broken off

Killed at any place, the next command or run has to leave each folder with one skill whole, or with what was there before; and what the person has done meanwhile is theirs.

- The order of an update (`settle`): each folder gets its base; the new version goes into the state, and the folders are marked `new`; the state is saved. Then, folder by folder, all files into the
  working folder `<skill>/.skill-refresher/`, and from there one by one into their places, SKILL.md last (`place`); then the folder counts as `ok` (`arrived`). `place` first sees whether every
  file can be replaced, or touches nothing there. Before the first file is moved all of them are in the working folder, by their hashes: `finish` relies on that.
- The daily run, `add` with a name and the dialogue finish it with the host, even if a newer version has come out meanwhile. `remove`, and `install` and `add` with an address, first
  finish it without one or put back what was there: the last word of the person holds (`put_back`, `finish`, `aside_again`).
- Before going on look at what stands there **now**: a person may have put another skill in the place (`only_ours`, `overtaken`), files into the half empty folder (`bring_back`), or edited something.
- `remove` first renames `state` to `leaving` and deletes that last; whoever finds it goes on from there (`go_on_leaving`). Else nobody would know of the task and of what was put aside.

## Folders under git

Git updates them (`pull`), never `place`: it fetches the very commit, and only if the commit's list of files is that of the version.

- Two different questions. Before an **update**: is there a commit that the source's main branch never had (`unpublished … source`)? Then the folder is left as it is, wherever else the commit has been
  pushed, as `git pull --ff-only` would do; only an address lets it go over to the author's. Before the folder is **replaced**: is there anything that is nowhere else (`unpushed`): an edit, a commit, a stash, a tag made here, in
  submodules too? Both are asked anew each time.
- New files, those in `.gitignore` too, count in neither and stay: skills keep settings and logins there. A version that would write over one is refused.
- What this program has brought last counts as published, and so does what the remote branches once had, by their journals (`were_there`): after a rewritten history no branch has it any more. Git
  drops such entries after 30 days; what the journal no longer has counts as not published, the safe side.
- After an update the clone's own remote branch goes along (`take_along`), or its git says "1 commit not pushed" of what we have brought.
- The clone itself remembers what it was being brought to (`refs/skill-refresher/…`, `begun_at`): or files of a broken off checkout would pass for edits.
- It never goes back: the person may have pulled a later version (`ahead`).
- Git is called through `clone_git` only, which writes nothing into the index while it only looks, and for the network through `from_remote`: no question, no window for a login.
- Git says that all went well even where it could not replace a file: look at the files afterwards (`go_to`).
