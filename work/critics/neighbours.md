# Neighbours (N)

## In short

- Looked at: who else writes into the folders of skills or into `~/.skill-refresher`: `npx skills` 1.13.1 (the real program, in WSL, against the stand-in for the hosts), `gh skill`, managers that link, Claude Code, dotfiles in git (links, `~/.claude` as a repository, submodules), folders synchronised or shared between computers, a network home, a moved and a restored home, a cleaner, a container, a developer's own copy.
- By: made-up homes of the tests, on version 0.8.1, in WSL; the findings on Windows too, but where one says otherwise. Nearly everything was played over several days, in both orders.
- Well: everything that another program does as a whole (add, remove, links, copies of any published version). First theirs or first ours makes no difference, and nothing of a person's was deleted in any of it.
- Not well: one assumption runs through most of what was found. A folder that is once `ok` is taken to have that version until the next one. Whoever changes it in between, to an older or a newer version, is called "the person who edits". Then old files stay for good, and `status` says "up to date".
- Second: what belongs to one computer (the lock's process number, the note's path, the link to the program) is read on another one as if it were at home there.

## Findings

What all trials begin with (`t` and `h.daily` as in `common.md`):

```python
S = '.claude/skills'; A = {'SKILL.md': '---\nname: demo\ndescription: d\n---\none\ntwo\nthree\n', 'a.py': 'a1\n', 'b.py': 'b1\n', 'c.py': 'c1\n'}
def on():   # version 1, installed and enabled
    h = t.Home(); r = t.world.repo('maker/skills', t.under('skills/demo', A), age=100); h.put(S, A); h.do('enable', t.PAGE); return h, r
def v2(r): r.push(t.under('skills/demo', {'SKILL.md': A['SKILL.md'] + 'v2\n', 'a.py': 'a2\n'}))
```

**N-1 (1) An older version that something puts back after our update stays for good, and the next version makes a mixture of it.**
*How*: `h, r = on(); v2(r); h.daily(0.1); h.daily(2.1)`, then `h.put(S, A)`: this is what `git checkout`, `git pull` or `chezmoi apply` does in a repository of dotfiles that still has version 1, and a backup from which only the skills are restored. Then `h.daily(1); h.do('status'); h.do('enable', 'demo')`; then `r.push({'skills/demo/b.py': 'b3\n'}); h.daily(0.1); h.daily(2.1)`.
*Came*: the daily check does nothing. `status`: "ENABLED … up to date", and below it "these files are not as the author has them, edited or damaged: SKILL.md, a.py. They stay until the author changes them". `enable demo`: "Nothing was changed". After version 3: `b.py` of version 3 with `SKILL.md` and `a.py` of version 1, and so it stays. Files that are new in version 2 come back alone, the next day, beside the old `SKILL.md`.
A clone is worse, for nothing at all is said. A skill that is a submodule of `~/.claude`, after `git submodule update`: `status` "up to date", `enable demo` "The latest version is installed", with version 1 in the folder. The same after `git reset --hard HEAD~1`. It lasts until the next version comes.
*Should*: "Updates every copy of the skill"; "A skill is never left half updated". These are no edits: every file is one that the author published.
*Both scripts?* Tried on both, the ordinary folder and the clone.
*Where*: `look` keeps `ok -` without looking which version lies there; `first_look` looks only at `?`; `plan`/`authors` know only the present version, for `settle` throws `had` away when a folder is `ok`. For clones: `settle` calls `pull` only for folders that are not `ok`.
*What to do*: two places. In `look`: if SKILL.md of an `ok` folder is not the version's and is not noted as edited already, write `new ?`, so that `first_look` finds its real base (no question more while nothing differs); for a clone: if HEAD is not at or after `version_at`, write `new -`. And before a new version is put in: ask `author_ever` about each file that differs, as is done for a copy from elsewhere, so that one of an older version is no edit. A function in each script, and chains in `paths.py` ("on, new version, comes, the old one is put back, …").

**N-2 (1, rare) One home folder on two computers: the lock does not hold, and a skill may stay old for good while it counts as updated.** The sh script only.
*How*: a network home as at universities: both computers have the same timer, with the same minute, so they start together. Two starts of `run demo` in one home, each in its own space of process numbers: `unshare --user --map-current-user --pid --fork --mount-proc sh …/skill-refresher.sh run demo`, 0 to 0.4 s apart, a skill of 44 files of which 42 change.
*Came*: of 24 rounds 5 ended wrong for good: state `ok` with the new version, in the folder 42 old files (4 times) or 1 new and 41 old (once); two days later the same. In 11 more nothing was updated until the next day; 8 were right at once. Nobody is told; `status` has the line "edited or damaged" then, as in N-1.
*Should*: "A skill is never left half updated"; `ARCHITECTURE.md`: "one for each skill … Whoever writes a state holds it".
*Both scripts?* The sh only. Windows locks by an open file, which holds on a share too (by reading).
*Where*: `lock`: a number that `kill -0` does not find counts as dead, but it may be alive on the other computer, or in a container. `schedule`: the minute is written into the file that both share.
*What to do*: put the computer's name (`uname -n`) into the lock beside the number. A lock of another name is respected, unless it is older than an hour or so. Besides, `RandomizedDelaySec=` in the timer. Some lines.
*Related, milder, both scripts*: two programs with a state each on one folder of skills (Windows and WSL, two homes with a linked folder) have no common lock at all. Started at the same moment, in WSL nothing was updated that evening in 5 of 10 rounds; on Windows the folder was **half updated** in 7 of 10 (4 to 30 of 42 files new) until the next day. By then it was whole every time. Two starts at the same login or in the same minute of noon are enough. A lock in the folder of skills itself, by the computer's name and with an age, would serve both cases.

**N-3 (2) The note that says where a person's files are is deleted by the other computer.**
*How*: two homes, `b`'s `.claude/skills` a link to `a`'s (so it is for WSL beside Windows; a synchronised folder comes to the same). Both enabled; `a.put(S, {'a.py': 'my edit\n'}); v2(r)`; `a` updates and moves the edit away. Then `a.away` is renamed, for the other computer does not have that folder; `b.daily(0)`; it is renamed back; `a.do('status')`.
*Came*: after `b`'s check the note is gone, although the file still lies on `a`. `status` on `a` does not say a word of it any more. The file is then deleted by the system without the person ever having been told.
*Should*: "A note in the skill's folder, `WHERE_ARE_MY_OLD_FILES.txt`, says where to."
*Both scripts?* Tried on both.
*Where*: `note_over` at the top of `settle`, `still_away` (`Clear-Note`, `Get-StillAway`): "the place is not there" is taken for "the system has cleared it", on whatever computer.
*What to do*: write the computer's name into the note, and let another computer neither delete nor shorten it. A function; the words of notes that lie there already have to be read on.

**N-4 (2) When something else brings the new version before our wait is over, `status` calls it damage, files of the old one come back into it, and the command that it names goes back to the old one.**
*How*: `npx skills update` takes the newest at once. `h, r = on()`; version 2 changes `SKILL.md` and `a.py`, takes `b.py` away and brings `new.py`; `h.daily(0.1)`; put exactly these files into the folder; `h.do('status')`; `h.daily(1)`.
*Came*: a) `status`: "missing or empty: b.py", "edited or damaged: SKILL.md, a.py … to have the author's now: … install …". Everything there is the author's latest. b) The next day `b.py` of version 1 lies in version 2, until the wait is over. With two synchronised computers that have waits of 1 and of 5 days this goes on for four days, each putting back what the other has deleted. c) That `install` command brings version **1**, and says of the author's version 2 "Moved out of the skill's folder: SKILL.md, a.py", as if it were the person's. d) If version 2 was a bad one that the author takes back in version 3 (`a.py` as in version 1 again), the bad `a.py` stays for good beside the new `SKILL.md`, as "an edit". It is what the wait is there for, only that `npx skills` had let it in.
*Should*: an answer that is true; "never left half updated".
*Both scripts?* Tried on both.
*Where*: as N-1: the state says what was installed, not what lies there. `unlike`, `first_look` (`lacks`), `plan`.
*What to do*: what N-1 needs helps here too. The list of the version that waits is known (`$T/now` at the check): a folder that fits it is "ahead", and is left alone until the wait is over; `status` says "has the version that waits already, something else has put it there". For d) `author_ever`, as in N-1.

**N-5 (2) Whoever keeps `~/.claude` or `~/.claude/skills` as a link into a repository of dotfiles gets no updates, a wrong reason, and a command that leads nowhere.**
*How common*: it is what most guides to "the same skills on all my computers" recommend, [for the whole folder](https://jotura.io/guides/sync-claude-md-between-machines/) or [for each skill](https://aiagentlbs.com/blog/sync-your-ai-workspace).
*How*: `h.put('dotfiles/claude/skills', A)`, `git init` in `dotfiles`, `.claude/skills` a link to it, `t.world.catalogue = [('demo', 'maker/skills', 300)]`; then `h.do('enable', 'demo')`, and the command that it names.
*Came*: "…/demo is a link to where somebody develops the skill. None of the copies of demo is from GitHub: maker/skills. Nothing was changed. To put the one from there in their place: … install … Claude Code." That command: "~/.claude/skills leads into a git checkout: left alone. demo was not installed." Neither sentence of the first answer is true: the skill is no link, nobody develops it there, and the source was found by this very copy. `install … --all` ends with "Done", but puts a second copy into `~/.agents/skills`, which Claude Code does not read, while its own stays old.
*Should*: that such a copy is not updated is promised and has a reason. But an answer has to be true, and a command that is shown has to help (`CLAUDE.md`: "a plain answer: … all that was asked for but has not, with the reason").
*Both scripts?* Tried on both.
*Where*: `by_link`, `none_from_there`, `DEVELOPED`; `room` and `yields` know the right reason.
*What to do*: small: where the *folder of skills* is the link, say so ("your folder of skills is a link into the repository ~/dotfiles, and this program does not change what is in there"), and show no `install`. Larger, for the developer to decide: a folder of skills that leads into a repository as a whole is different from a skill that is a link. In `~/.claude` that is a repository itself the same files *are* updated (README says so); the link alone makes the difference, and nobody expects that.

**N-6 (2) A version that the person has pinned in another installer is updated without a word.**
*How*: a copy with `github-pinned: v1.0.0` in its head (`gh skill install --pin`), or `"ref": "v1.0.0"` in `.skill-lock.json` (`npx skills add owner/repo#v1.0.0`). Then `enable demo`.
*Came*: "Brought to the latest version". Neither word occurs in the scripts or in `docs/`. (A copy from a branch with a text of its own is left alone: "not found where it is from".)
*Should*: `gh skill update` leaves pinned ones out. Nothing is promised here, but `enable --all` would lift all of them at once (by reading: it goes the same way).
*Both scripts?* Tried on both.
*Where*: `recorded`, `by_gh`.
*What to do*: `enable --all` leaves it out and says why; `enable NAME` and the dialogue do it and say "was pinned to v1.0.0". A few lines.

**N-7 (2) If `~/.skill-refresher` is deleted by hand or by a cleaner, its tasks stay for good, and `uninstall` cannot take them away.**
*How*: two skills enabled, `shutil.rmtree(h.root)`, `h.do('uninstall')`; then `enable` one of them, `uninstall`, `h.tasks()`.
*Came*: `uninstall`, the command from the web too: "the program is not installed … Nothing was changed", while two tasks and the link in `~/.local/bin` are there (and the lines in the shell's file, or the folder in PATH: by reading). After one skill was enabled anew: "The program is gone, and with it: its tasks in the system's scheduler", but the task of the other one is still there, and starts something that does not exist every day.
*Should*: "`uninstall` removes all of it".
*Both scripts?* Tried on both.
*Where*: `uninstall` goes by the folders in `$ROOT`; the start refuses before it if `$SELF` is missing.
*What to do*: let `uninstall` also take what the scheduler has under `skill-refresher.*` (on Windows with this user's name behind), and run if only these, the link or the lines are left. A function.

**N-8 (3) After a move to another computer under another user name the program's name leads to the old home, for good.** sh only.
*How*: copy the home folder whole under another name, then `status`, `enable`, `uninstall` there.
*Came*: updates go on, the folders are found anew. But `~/.local/bin/skill-refresher` is a link with the old absolute path. Nothing mends it, `in_place` leaves whatever is there alone, and `uninstall` leaves it behind. On Windows all is right: `status` says that the task is gone, and `enable` mends it.
*What to do*: a relative link (`../../.skill-refresher/skill-refresher.sh`), or treat a dead link that ends in our own path as ours. A line or two.

**N-9 (3) What `gh skill` itself writes into SKILL.md is called an edit of the person's.**
*How*: a copy with gh's lines in its head, `enable demo`, then a new version.
*Came*: at once "not all its files are the author's … edited or damaged: SKILL.md", and at the next version the old SKILL.md is moved away, with a note in the folder. The program knows these lines (`by_gh`) and has taken them as proof a moment before. Every skill installed by `gh skill` gets this.
*Should*: "only files that are exactly as the author once had them" are replaced, so strictly it is as promised; but the sentence frightens, and the note is for nothing.
*What to do*: compare SKILL.md without gh's own lines, in `unlike` and `authors`. A function. *Both scripts?* Tried on both.

**N-10 (3) A program that keeps its skills in folders of folders has "no skills".**
*How*: `h.put('.hermes/skills/mlops', A)`: [Hermes](https://hermesagent.com/docs/user-guide/features/skills) sorts them by category. `enable --all`; `install … --all`.
*Came*: "no skills were found in the folders of known programs"; `install` puts a second copy into `~/.hermes/skills/demo`, beside `mlops/demo`, and says nothing of the one that is there (tried on both). The folder `~/.claude/skills/synced`, where Claude Code puts the skills of the claude.ai account, is not seen either. That is right: Claude Code renews them itself.
*What to do*: at least a sentence in README, and at `install` a look one folder deeper for a program that is known to sort. Whether Hermes shows such a skill twice: not tried.

**N-11 (3) README says nothing to those who have these folders in git, and there this program is in their way every time.**
*How*: `~/.claude` a repository on two computers, both with the program; a new version comes; the first commits and pushes, the second does `git pull`.
*Came*: after each update `git status` shows the skill's files as changed, and `git pull` on the second refuses: "Your local changes to the following files would be overwritten by merge", and the same for new files, although they are identical. With N-1, whoever solves it by `git checkout .` gets the old version for good.
*What to do*: three sentences in README: keep the skills that are updated here out of such a repository (`.gitignore`, `.chezmoiignore`) and enable them on each computer; the same for a folder that is synchronised. No code.

**N-12 (4) A skill that `npx skills add --rename` has renamed cannot be enabled**: "not found where it is from", although its record names the source and the former name (`skillName`): its SKILL.md has another `name:` and so is no published version. `enable` with the address says that `demo` "is in no folder". Seldom. A word in the answer would do.

## Held

- `npx skills` as it is: its links and copies, its lock file as the source; `update` after ours and before ours; `add` over ours, `remove`, and back again with `--copy`: every time the state was right after the next check. Its `update` deletes a login beside the skill, as README says of it; ours did not.
- Managers that link each skill from a folder of their own without git (skillshare and its like): `enable` updates the one real folder behind all links, `install` replaces the links and says so.
- A home restored as a whole from a month ago: the next check brings it up to the present. A home under another user name: the folders are found anew (but N-8).
- `~/.skill-refresher` synchronised without the skills, with another user name in its paths: the folders are looked at anew and updated. With the same user name it is N-1.
- Conflict copies of Syncthing, Dropbox and iCloud, files and whole folders (`demo 2`, `demo (1)`): stay, do no harm, are not taken for the skill.
- The working folder `.skill-refresher` of another computer, arrived in part: finished or thrown away, nothing broken.
- `git status` after an update in `~/.claude` as a repository: only the files of the version, nothing of ours left behind.
- `sudo`: `enable` refuses with the right sentence. A container without systemd: `enable` refuses, `status` claims nothing of the scheduler.
- The command that `status` names after N-1 does repair the folder.

## Meant, and still odd

- A developer who has pushed version 2 and works on version 3 in his installed copy: when the wait of version 2 is over, his newer SKILL.md is moved away and the older one comes, while his `a.py` stays, for version 2 did not change it. As promised ("an edit never holds updates up"), and the note is there. But he gets his own older text back.
- `status` says "up to date" in the same answer in which it names files that are not of this version.

## Not looked at, and how it could be

- Real OneDrive, Dropbox, iCloud and Syncthing, with files that are only placeholders: a machine with an account. By reading, `Test-Link` goes by the kind of the link and does not take such a file for one.
- The real `chezmoi` and `stow`, and `gh skill` itself: played by hand from what their documents say. On GitHub's machines all three could be run.
- The real scheduler in a copied home (links in `timers.target.wants`, LaunchAgents with the old path), and a task made by an elevated PowerShell that the same user then wants to delete: GitHub's machines.
- Real Windows and real WSL on one folder: played as two homes on one system. macOS: nothing. N-2 on a real NFS.

## Table

| Neighbour | How common | The skill | The person's files | What is said |
|---|---|---|---|---|
| `npx skills`, in turn | 4 million downloads a week (`docs/research.md`) | right after the wait; before it a mixture is possible (N-4) | kept by us | wrong while it is ahead (N-4) |
| `npx skills … #ref`, `gh skill --pin` | not known | lifted to the latest (N-6) | kept | nothing of the pin |
| `gh skill` | not known | right | its own lines count as an edit (N-9) | frightens |
| managers with links, no git | several such programs | right | kept | right |
| Claude Code: `synced`, plugins | everybody with an account | not touched | – | right |
| Hermes, by category | – | not seen, a second copy beside (N-10) | kept | "no skills were found" |
| dotfiles: the folder is a link into the repository | in most guides | never updated (N-5) | not touched | wrong reason, a command for nothing |
| dotfiles: `~/.claude` is the repository, chezmoi copies | in many guides | old for good after a checkout (N-1) | kept | "up to date", "edited" |
| a submodule or clone put back | – | old until the next version (N-1) | kept | "up to date", nothing else |
| skills folder shared or synchronised | in many guides | right, with equal waits | kept, but the note goes (N-3) | nothing after that |
| one home on two computers | universities, clusters | may stay old for good (N-2, sh) | kept | "up to date", "edited" |
| home restored whole | – | right | kept | right |
| only the skills restored | – | N-1 | kept | N-1 |
| home moved, another user name | – | right | kept | right; the name is dead (N-8, sh) |
| cleaner deletes `~/.skill-refresher` | – | not updated any more | kept | `uninstall` leaves tasks (N-7) |
| container with the home mounted | – | as on the host | kept | right |
| developed and used here | authors | the older one comes (meant) | moved, with a note | right |
