# What the program does to a skill's folder

For whoever changes anything that writes, replaces or deletes there. What users are promised: README, "What it updates" and "Where it
installs a new skill, and what an address replaces". Here: how it is done, why so, and where it is easy to go wrong. After a change run
`tests/paths.py` too (`testing.md`): nearly every fault of this part was found by chains of events, not by single cases. The names are
those of the sh script; the twin has the same parts.

Above all else:

- Nothing of the person's is lost without their word: an address, in a command or pasted, or a yes to a question. What gives way is not kept
  aside, by the developer's decision (old copies would pile up), so it must be certain before it is deleted.
- **No answer is not a no.** Where a host, git or a file does not tell, nothing is replaced or deleted that day.
- What waits is not downloaded, not even to see whether a file comes from it.
- Every folder has a copy of its own, and none is the main one: each is held against the source's list of files, so what is damaged in one does not spread. No hard links between
  them: a file is replaced as a whole, by agents' tools too, and that breaks the link, so the folders would drift apart unseen. No links to folders either: some programs do not see a skill behind one.

## Is it this skill?

`ours`, at every look over the folders; `edited`, before another skill gives way.

- Yes, if SKILL.md is that of a version the source ever had, or if more than half of the lines of some version are in it (`like_what`). It is held
  against **all** versions (`older_ones`), not the newest alone: authors rewrite most of the text from one version to the next, and an old copy with one
  line added would pass for another skill, be replaced as a whole and lose the login that lies beside it.
- While a version waits only the older ones are read. What is like none of them may be a changed copy of the one that waits, so it is put off
  (`put_off`), not replaced.
- `gh skill` writes lines of its own into SKILL.md, so its hash is in no history; these lines tell the source (`by_gh`).
- Of a folder that is left alone the state keeps the hash of its SKILL.md (`other`), or its history would be gone through every day.
- A SKILL.md that is empty or nothing but zero bytes says nothing of whose it is: such a folder is repaired, not replaced. One cut to less than half of every
  version counts as another skill.
- A folder without a SKILL.md of its own is not touched: other skills may lie in it.
- Behind a link into a checkout (`by_link`) somebody develops skills: left alone without an address.

## What is the person's in it: the base

The base is what this very folder had before (`based`, `set_base`; in the state `base`, `base_files`, `own`). Three checksums, of the base, of what lies there and of the
new version, tell an edit of the person's from a change of the author's. `plan` alone says what is done with each file:

| The new version | The base | In the folder | What is done |
|---|---|---|---|
| has the file | | nothing; or it is empty or zeros and the author's is not | it is brought |
| the same as the base | has it | another text | stays, an edit |
| another one than the base | has it | another text | the author's takes its place: in an ordinary folder updates never stop |
| has it | has it not | another text | stays for good, a file of the person's own; `own` remembers it |
| has it not | has it | as in the base or in an older version | goes |
| has it not | | anything else | stays |

So it is with `edits`. With `all` (`install`; an address pasted for a copy that is not from there) the author's take the place of edits too; the person's own files
stay then as well.

- The base belongs to **one folder**. `old` mixes the files of several versions: one folder may have version 1, another version 2.
- It stands in the state before the first file is replaced and goes when the folder is up to date: so it survives a break.
- Of a folder that is up to date it is the installed version. **Of a copy from elsewhere it is found out once, before anything is replaced** (`what_it_has`), and
  this is the easiest place to go wrong. What has to hold: an unedited copy of any version ever published becomes exactly the new one, and an edit made before the
  skill was turned on stays.
  - SKILL.md alone does not tell the version: authors change scripts without touching it. So of the versions with this text the one is taken that has most files in
    common with the folder, the latest of equals. Every file that does not fit is looked up in its own history (`author_ever`): whatever the author ever had there
    is an old version, the rest an edit.
  - Where SKILL.md is only like that of a version, or damaged, the version counts as found if at least half of the other files fit; files of less than 20 bytes do
    not count. An empty file fits every version, a licence too, and between two versions of a skill nothing but them may be the same (`research.md`). If it is not
    found, the base is `-`: the author's files go in and are named.
  - A file that the author never had like that, under a name that came in after this text of SKILL.md, may be an edit or a file of the person's own: it counts as their own
    (`perhaps_own`), for that way nothing is written over.
  - A file that fits no older version while a newer one waits may be from that one: the base stays unknown, and the folder is left until the wait is over.
  - Of a large file the size is asked for before it is downloaded (`by_size`): only a version of the same size can be the one.
- Debt: `old`, the base and `own` say in three ways what a folder may have. What is new goes to the base; do not add a fourth.
- `status` names what is not as the author has it, without asking anybody; whether it was edited or damaged nobody can tell. Zero-filled files come again with the next
  version or `add`, missing and empty ones at the next check: to look into every file every day costs more than it gives.

## What gives way

- The state's `way` holds what is to give way: `in`, this skill comes in its place; `out`, nothing does (a program reads the shared folder and has another skill of the
  name in a folder of its own); `on`, a clone may leave commits that are pushed elsewhere. With each stands what lay there when it was agreed, the hash of SKILL.md, the
  clone's commit or "link", because **the agreement is for that alone, and for the source it was given for** (`gives_way`, `begun_only`).
- `survey` decides about every folder before the first one is changed, by one way for `install` and `add` with an address. Without an address another skill never gives way.
  Where the dialogue proposes a source and a person says yes (`agree`, the state's `yes`), the skill's files go in, and whatever else lies there stays.
- `swap`: the folder is renamed to `.skill-refresher.<skill>` beside it, which Windows refuses at once if a program stands in it, and then nothing has changed; ours is put in
  place; then the former one is deleted (`let_go`). New files of a clone come over first: they are nowhere else.
- Of a link only the link goes, also when the source changes (`lets_go`).
- With another source (`change_source`) what this program has put there goes by its list, file by file, and only a folder of which nothing is known goes as a whole: so
  a wrong address and then the right one cost no login.
- The answer says what was there (`what_was_there`) by what is written down on the computer, with the command that takes it back; no host is asked for it.

## What was broken off

Killed at any place, the next command or run has to leave each folder with one skill whole, or with what was there before; and what the person has done meanwhile is theirs.

- The order: the version and the bases into the state; all files into the working folder `<skill>/.skill-refresher/`; from there one by one into their places, SKILL.md last;
  then the folder counts as `ok` (`place`, `arrived`).
- The daily run finishes it with the host, even if a newer version has come out meanwhile. `remove`, `add` and `install` finish it or put back what was there without one, before they do what is asked: the
  last word of the person holds (`finish`, `put_back`, `aside_again`).
- Before going on look at what stands there **now**: a person may have put another skill in the place (`only_ours`, `overtaken`), files into the half empty folder (`bring_back`), or edited
  something: "the author's files in place of edits" holds only for the start it was said to (`wish_over`).
- `remove` first renames `state` to `leaving` and deletes that last; whoever finds it goes on from there (`go_on_leaving`). Else nobody would know of the task and of what was put aside.

## Folders under git

Git updates them (`pull`), never the program's own way of placing: it fetches the very commit, and only if the commit's list of files is that of the version.

- Two different questions. Before an **update**: is there a commit that the source's main branch never had (`unpublished … source`)? Git refuses there, wherever else the commit has been
  pushed, and so does the program without an address. Before the folder is **replaced**: is there anything that is nowhere else (`unpushed`): an edit, a commit, a stash, a tag made here, in submodules and
  other worktrees too? Both are asked anew each time.
- New files, those in `.gitignore` too, count in neither and stay: skills keep settings and logins there. A version that would write over one is refused.
- What this program has brought counts as published, and what the remote branches once had, by their journals (`were_there`): after a rewritten history no branch has it any more. A
  journal expires after 90 days; what it no longer has counts as not published, the safe side.
- After an update the clone's own remote branch goes along (`take_along`), or its git says "1 commit not pushed" of what we have brought.
- The clone itself remembers what it was being brought to (`refs/skill-refresher/…`, `begun_at`): or files of a broken off checkout would pass for edits.
- It never goes back: the person may have pulled a later version (`ahead`).
- Git is called through `clone_git` only, which leaves the index to the person's own git, and for the network through `from_remote`: no question, no window for a login.
- Git says that all went well even where it could not replace a file: look at the files afterwards (`go_to`).
