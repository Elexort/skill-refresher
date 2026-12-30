# What is odd

Found by `tests/paths.py`. An entry tells what was seen on the commit it was found on, and "repaired" or "open" in it is of that time. **How each stands now is said only here**, tried on feb0b1b and 6fe3301, the last commits before the developer's trial. 1 to 16 are about the case of `config.md`: a file that comes with the skill and that the
person has edited ("the config"); the rest about whatever else can lie there (`table.md`). "A clone" is a skill's folder with `.git` in it. Where nothing else is said, both scripts did and said the same.

- **Mended:** 1 to 8, 11, 13, 14, 16 to 20, 22 to 25, 28 to 31, 33 to 35, 37, 39 to 44, 46, and 32 since 6fe3301. 35, 37, 43, 44 and 46 were tried at every place of the break.
- **Open, small, in `ROADMAP.md`:** 36, 38, 45, 47, and what is left of 21: the answer says that the former skill is still there, and a complaint of `mv` is on the screen, where a folder may not be written to (macOS and Linux). 45 (two places of 51 in Linux, eight of 38 on Windows, where the old files are deleted one by one) is the only one that leaves files of two skills in one folder.
  Of 46 this is left: `install` killed before it has made its first folder, then `add NAME`: "is in no folder of a known program", though `status` says that it will be tried again; the next day's run installs it (`nothing, claude notes: install broken at 19, on`; not in `ROADMAP.md`).
- **Open, not in `ROADMAP.md`:** 27 (after a break the answer does not say what was replaced; words), 15 and 26.
- **As decided:** 9 and 10 (a commit of the person's in a clone now stays, pushed or not, until they give the address), 12 (the answer now says what helps), and **48: with an unknown version a file of the person's own is written over, and named.**

## Faults

**1. A new file of the person's is overwritten without a word if the next version brings one of that name** (ordinary folder; also without any edit).
- The chain: the skill is on; the person, or the skill itself, saves a file of its own in the folder; the author publishes a version that has a file of this name. The version comes, the person's file is replaced by the author's, `status` says "up to date". The first `add` and `install` do the same with a version that is
  old enough. No copy is kept.
- Expected: README, "Your data stays. Settings, keys and files that you or the skill have saved in its folder are kept." It is not a file that came with the skill and was edited: the version before did not have it, and the program knows that from its list. The newest decisions say that "files that the skill does not know stay"; this one it knows only since the new version, so they can be read either way.
- In a clone the same version is refused, "a new file of yours is in its way", and comes when the file is gone; in an ordinary folder a *folder* of the person's in the place of a file is refused too.
- The likeliest case is just the one that this table is about: a skill says "save your key in config.json", and later the author ships a `config.json` with examples. Rare, but it is the only thing in all runs by which something that is nowhere else is lost.

**2. An update of a clone that is broken off leaves a file missing, and the clone is then dead for good** (clone; also without any edit).
- The chain: a version is due, git puts its files in place, and at that moment the power goes, or the program and git are killed. The next day: "not finished, it will be tried again by itself: you have changed tool.sh in this folder and the new version changes it too, so it is left as it is", and so every day.
  The person has changed nothing. `tool.sh` is not there at all, `SKILL.md` is already the new one: half an update stays.
- If the author comes out with another version meanwhile, the files that were brought are taken back, but the missing one stays missing. If that version is the old state again (an undoing), `status` even says "up to date" while `tool.sh` is missing.
- Why, as far as seen: git deletes a file before it writes the new one, so whoever is killed in between leaves it missing, or cut short. Then it is neither the old one nor the new one, and passes for an edit of the person's.
- This is the usual case, not a rare one among the breaks: I killed plain git 60 times at random moments of a checkout of 300 files; of the 42 kills that fell into the middle 40 left a file missing or cut short. (In the chains a filter makes git wait at `tool.sh`, so that the kill always falls there; the kill is real.)
- Expected: README, "Nothing breaks. A skill is never left half updated, even if the computer is switched off in the middle." An ordinary folder keeps this in the same chains. Until 1daf174 the scenarios only laid finished files there, which is why they pass.
- What the person can do: `git checkout tool.sh`, if they understand that they have to; the reason given leads away from it.
- **On 5b3762f:** repaired. The next run finishes the update in all these chains, also with an edit, a later version or a rewritten history in between; with git's lock left it says so and goes on once the lock is gone.

**3. "Up to date" while the folder stays at the old version** (clone). A version is out and waits; the person commits their config and pushes it to a repository of their own; the days are over.
- What happens: nothing is brought, and `status` says "up to date", day after day, until the author publishes another version. The same after a refusal: `status` says "you have changed config.json …" or "there are changes in this folder that are not pushed", the
  person does what that suggests, commits and pushes, and from then on it says "up to date" at the old version.
- Expected: README, a folder is left as it is "if there are commits of yours that are not pushed": these are pushed, so the version should come. In any case "up to date" is not true.
- Why, as far as seen: the person's commit is younger than the version, and of two histories that part the younger one is kept. That was made for a person who has pulled a later version of the author's; here it meets a commit of the person's own. If the commit is older than the version, the version comes.
- Bad: silent, and the message leads there.
- **On 5b3762f:** repaired. The version comes, and the config is then the author's (number 9).

**4. A clone made before the author rewrote the history is taken for a stranger's skill when it is turned on** (clone; also without any edit).
- `add NAME` and `add-all` refuse: "is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there … none of the copies of demo is from GitHub: maker/demo". Nobody has changed anything, and its remote is that very repository.
- `add ADDRESS` and `install` replace it: the clone becomes an ordinary folder, `.git` is gone, and the answer is not that it was this skill. With an edited config they refuse, "there are changes in this folder that are not pushed".
- Expected: CHANGELOG, a clone "is updated also when the author has rewritten the history". If it was on before the rewriting, it is.
- Rare, but a clone is destroyed as a clone, and what is said is not true. Nothing that was not pushed got lost.
- **On 5b3762f:** repaired for a clone in which nothing is committed: it is turned on by name and by address and stays a clone. **Not repaired** if the person has committed the config and pushed it to a repository of their own: `add NAME` still says "another skill of the same name", and `add ADDRESS` still turns the clone into an ordinary folder and `.git` goes, with the local commit; it is only in their other repository then. With a commit that is not pushed both refuse, by name with the same untrue reason.

**5. Files of the old version stay for ever** (ordinary folder). An older copy is turned on, and its SKILL.md has a line of the person's in it, or the author has rewritten the history since (then also without any edit).
- What happens: the latest version is put there, "The latest version is installed", but a file that the old version had and the new one has not (`lib/part1.txt`) stays, and no later update deletes it. If the new version has a folder where the old one had a
  file, the update is refused, "there is a file in the place of the folder config.json", though nobody has touched that file, and it stays refused after SKILL.md has been put right.
- Expected: README, an update "brings the skill's own files to the new version". This is what the developer asked about: superfluous files. A skill that was on before the edit has none: there the list of the old version is known.
- Middling: an agent that looks through the folder may read or start an outdated script. No rule covers it: the program cannot tell such a file from one of the person's, but it does not say so either.

**6. `add` again, with nothing new, throws away the edited config without a word** (ordinary folder).
- The skill is on and up to date; the person has edited the config, as the skill says. `add` once more (or off and on, or `install`): the config is as it came. The answer is "The latest version is installed." The daily run leaves the edit until the next version. The first `add` does the same to a config that was
  edited before.
- README covers the overwriting at an update ("edits made by hand are overwritten"), but it also says "It is safe to repeat the command", and an agent will repeat it. Nothing says that settings are gone.
- The other way round, a line added to SKILL.md survives a repeated `add`, by name and by address, and the answer is the same "The latest version is installed", which is not quite so. The first `add` and `install` do put it right.
- Middling: the person's settings are gone without need.

**7. A copied folder loses its config on the next day** (ordinary folder). The skill is on; the person copies the folder with their config into another program.
- What happens: the next daily run puts the config of the copy back to how it came, although there is no new version; the original keeps the edit until the next version. Two programs then have different settings, and nothing is said. In a clone both keep it.
- README says only that the copy "is updated there too". Small to middling.

**8. `install` says two things that do not fit** (clone that is on, config edited): "Done. demo is installed: Universal. It will update itself from now on." and below "there are changes in this folder that are not pushed, so it is left as it is".
- The second is not true any more: the next version is brought all the same, and the config stays (tried). The first `install` of the same folder, when the skill is not on yet, does not say it. Small.
- **On 5b3762f:** repaired.

**16. A deleted config where the author now has a folder: a day late, and with a wrong reason** (clone; new in 5b3762f). The person has deleted `config.json`, the next version has a folder `config.json/`.
- What happens: the version does not come, but the deleted old file is back, and it says "some of its files could not be replaced: another program is using them, or they may not be changed". Nobody uses them. The next day the version comes by itself. Before 5b3762f it was refused as edited. Small and very rare.

## Faults from the second part (whatever else can lie there and happen)

Seen on 351294e, on both systems; the list is `tests/paths_folders.py`.

**17. Turned off in the middle of an update that was broken off, a skill stays half done for good, and nobody says so** (ordinary folder).
- The chain: the power goes, or the program is killed, while it puts files in place; before the next daily run the person says `remove`, `remove-all` or `uninstall`. The answer: "demo is no longer kept up to date. The skill itself stays where it is."
- What is left, by the place where it was broken off: files of both versions, the old SKILL.md beside new scripts; or, where the skill was only being installed, a folder without SKILL.md. In both the program's own working folder `.skill-refresher/` stays inside, with copies of the new files.
- If it was being installed, the way back is barred too: `add` does not see it, and `install` once more says "~/.agents/skills/demo is there, but has no SKILL.md: left alone", so the shared folder gets no skill until the person deletes that folder. A half updated one is put right by `add` or `install`.
- Where another skill was being replaced, `remove` does put that one back, or finishes: the person's files are all there. Only what comes to an empty place, and an update of the skill itself, stay half done.
- Expected: README, "Nothing breaks. A skill is never left half updated, even if the computer is switched off in the middle."
- Rare, for it takes two things on one day; but it is silent and lasts, and turning off is what a person does who has seen that something went wrong.

**18. `remove` that is killed leaves the task in the scheduler, and no command takes it away.** The state goes first, the task last. After a kill between them `remove` says "no skill is kept up to date", `uninstall` "The program is gone", and the task starts something every day that does nothing or is not there any more.
- With `remove-all` and `uninstall` the same for the skill at hand. Turning the same skill on again and off takes it away.
- Killed at this moment and also earlier in the middle of replacing another skill (two kills), the folder of the person's stays under the hidden name `.agents/skills/.skill-refresher.demo`, and no later command looks there. It is not lost, but nobody tells of it.
- Expected: `remove` says of itself in the code "to its end: without the state nobody would know of the task"; that holds against Ctrl+C, not against a kill or the power. Harmless, but it breaks "leaves nothing behind".

**19. A key is lost beside an edited copy of a version long past** (found by the lead, the same here). `add ADDRESS` or `install` on an old copy with a line of the person's in SKILL.md, of which less than half is still in the newest version: it is taken for another skill, and the folder is replaced with `login.txt` and `notes/mine.txt` in it.
The answer says only "another skill of the same name, or one changed by hand". Being repaired.

**20. A commit that only a tag made here has is lost when the clone is replaced** (a clone of another repository, the folder stands on `main`, the commit lies under a tag beside it).
- The chain: in a clone of other/demo the person commits something on no branch, `git tag mine`, `git checkout main`; then `add ADDRESS` or `install` of another skill of the name. The clone is replaced, `.git` is gone with the tag and the commit, and nothing is said of it.
- If the folder stands on the tagged commit itself, it is left alone, as decided. What is asked about are the folder's own commit and the branches (`alone`), not the tags.
- Expected: part 6 of `third-round/brief.md`, "a commit that only a local tag has does not count as pushed when a folder is *replaced*". Rare, but it is lost for good.

**21. "Still has the skill from GitHub: other/demo, until the new version can be put there", and it has not** (a clone of another repository in Codex's own folder, with new files of the person's in it; `install … codex`).
- The clone goes, the new files stay, as promised. But the answer says the former skill was still there and how to keep it, and that something was to be put there. In truth there is a folder without SKILL.md with the person's files, and nothing will come: Codex reads the shared folder. `status` does not mention it. Small.
- The same sentence is said where files of the person's could not be moved (macOS and Linux: the folder may not be written to): the new skill is in place already, and only their files still lie in `.agents/skills/.skill-refresher.demo`. There a complaint of `mv` itself appears on the screen too. When the folder may be written to again, the next day puts all in order.

**23. The command that takes it back leads to the wrong place, if the repository was renamed and somebody else has taken the old name.**
- The chain: the skill is on, maker renames the repository, a stranger makes one of the old name, and the person gives the old address once more (`add ADDRESS`). The stranger's skill takes the place, as that address says. The answer: "Until now it was kept up to date from GitHub: maker/demo. To take that back: … add https://github.com/maker/demo", which is the stranger's too, the very address just given.
- Expected: README, "the command that takes it back". The program knows the former repository by its number, and so its new name. Very rare; but it is the one case in which somebody would need this command.

**24. "Up to date" right after an `add` that found nothing to keep up to date.** The skill is on; the person deletes its folder, or puts another skill there; `add NAME` says rightly "is in no folder of a known program" or "none of the copies of demo is from GitHub: maker/skills", and `status` still says "up to date" with the date of today, until the next daily run. Then it is right. Small, like number 14.

**22. A clone that was refused becomes an ordinary folder when one goes back** (a clone of other/demo, kept up to date from there, with a new file of the person's where the other source has one).
- The chain: `install` of maker's skill of the name: "not finished: … there is a new file of yours in the place of lib/table.txt", the clone stays. Then `install` of other/demo again: nothing would have to change, but the clone is swapped for an ordinary folder with the same files, `.git` is gone, and nothing is said.
- The same after a break at the right moment: `install` of another skill killed before anything was moved, then back to the clone's own source.
- Everything in it was pushed and the new files stay, so nothing is lost but the clone. Small.

**35. LOSS: a skill that the person puts into the folder after a break is written over the next day** (6983f46, both twins).
- The chain: `install` with the address (or `add` with that of another source) is to replace what lies in `~/.agents/skills/demo`, and is killed after the old folder has been put aside and before all of the new one is there. The person finds the folder missing or without SKILL.md, deletes what is there and puts in a skill of the name that they have written themselves
  (SKILL.md, `my.sh`, `key.txt`). The next day's run goes on where it was broken off: their SKILL.md is replaced by that of the version, and so would be every other file of theirs with the name of one in the version; the rest stays beside it. "Up to date"; nobody says a word. `install` once more does the same, "Done".
- When it happens: at every break between putting the old folder aside and the end of the installation: places 25 to 45 of 72 in Linux (`other with own: install broken anywhere, puts mine there, day`), the same in Windows.
- **The same with a clone put there, with a commit that is not pushed** (row 604; the check let it pass at first, a reader of the table saw it): the next day's run writes our files and SKILL.md into it, beside those of the other skill. The commit itself stays. Right at all 72 places on 37f2bc6.
- What holds: their skill is left alone after a break in the middle of an ordinary update ("Left alone: …"), and a file that they only add to the half-done folder.
- Expected: nobody has agreed that this skill may go; the agreement was for what lay there before, and it is written down by the hash of that. Before going on in a folder that was put aside, look whether SKILL.md there is missing or one of the version: if it is neither, somebody has put something there since, and it is another skill, left alone and named.

**37. Half one skill, half the other, for good: going back after a change of source that was broken off** (12a103c, both twins; new with "the last word of the person holds" and "only the former version's files go").
- The chain: the skill is on from maker; `add` with the address of other/demo is killed while its files are put in place; the person runs `add` with maker's address again. What was broken off is finished first, then maker's files come back, but not SKILL.md: in the end the SKILL.md of *other/demo* lies over the scripts and tables of maker.
- What it says: "The latest version is installed, but not all its files are the author's … edited or damaged: SKILL.md. They stay until the author changes them", exit code 0. The next day: "none of its copies can be updated now … Left alone: ~/.agents/skills/demo, another skill of the same name or one changed by hand". Nobody has changed anything, and nothing repairs it but `install` with the address.
- The other way round it is the same: the skill is on from maker, `install` is putting it into Claude Code in place of other/demo and is killed; `add` with the address of other/demo: maker's SKILL.md over the files of other/demo, "these files are your own … SKILL.md".
- `install` is no better, and nothing need have been there: on an empty computer `install` from maker is killed, then `install` with the address of other/demo: "Done", and in both programs maker's SKILL.md over the files of other/demo. The same `install` a second time puts it right.
- When: at every break from the first file put in place to the end of the step (places 26 to 46 of 46 in Linux, 9 to 18 of 20 in Windows). Without a break between, going to and fro is right. Going to *another* source after an ordinary update that was broken off is right too.
- Expected: what the finishing has just put there is the former skill's and goes with it. The chains: `old: on, other by address broken anywhere, on by address`, `old, claude other with own: on, install broken anywhere, other by address`.

**43. Another skill is written into a folder outside that a link leads to.** No break is needed.
- The chain: `~/.agents/skills/demo` is a link to `~/Documents/demo`, where the skill of other/demo is; it is turned on from there (`install` with that address for Claude Code). Then `install` with maker's address for Claude Code. "Done. demo is installed: Claude Code, Universal": the link stays, and in `~/Documents/demo` the files of other/demo are deleted and those of maker written.
- Expected: README says of a link to another skill that what it leads to is not touched, and `add` with another address does it so: the link gives way to a folder, "which stays as it is". A link to a clone gives way here too. A file that the person has edited there stays. Chain: `link to other: install other claude, install claude`.

**44. An edit is lost that was made after `install` was broken off.** `install` with the address is killed before the first file is replaced; the person then edits a file of the skill; the next day's run puts the author's in its place and says nothing (`status`: "up to date"). `add NAME` does the same, but names the files.
- When: at the places from 13 on, of 65. Expected: by the decision on 35 an agreement is for what lay there when it was given; and the daily run leaves an edited file. Chains: `old: install broken anywhere, edits, day`, `… , edits, on`.

**45. Half one skill, half the other, for good, if the person puts the former skill back by hand after a break.** `add ADDRESS` replaces the skill of other/demo and is killed at the very end (places 44 and 45 of 51); the person puts the skill of other/demo there again; `add NAME`: maker's files that other/demo does not have are written beside it.
- What it says: "The latest version is installed", "these files count as your own, though the skill has some of the same name: SKILL.md, tool.sh". It looks as if their SKILL.md is taken for the one that was put aside. Expected by 35: left alone and named. Chain: `other: on by address broken anywhere, puts other there, on`.

**46. `add NAME` does not finish what a broken-off `install` has begun.** The skill was not on yet; `install` with the address of other/demo is killed in the middle of the replacement; `add NAME`: "demo is in no folder of a known program. Nothing was changed", exit code 1. The folder stays half done until the next day's run, which puts it right.
- When: from place 26 of 68 on. Expected by the decision on 31. Chain: `old: install other broken anywhere, on`.

**47. A file of the skill that has given way stays beside the new one** (small). `add` with maker's address replaces a skill that the person has written, killed half way; `add` with the address of other/demo: SKILL.md is replaced and named, their `my.sh` stays and is named as perhaps left over. Without the break the whole folder goes. Chain: `unknown: on by address broken anywhere, other by address`.

**39. `install --all` leaves out programs that have the skill in a folder of their own** (`~/.codex/skills`; 12a103c and 37f2bc6). The same place named by itself comes out differently.
- A copy of this very skill with a line added in SKILL.md stays old and is called "another skill of the same name or one changed by hand", though a wholly different skill there gives way. A clone of a fork stays, and nothing is said. A link is followed and what lies behind it is changed, where it should give way.
- An own copy that was updated is not named in the answer ("Done. demo is installed: Universal, Claude Code"). A folder without SKILL.md, a file or a dead link there is not named as left alone; this last one is so with `install … codex` too.
- Expected: "`--all`: every program found". Chains: `old, codex … : install all`.

**40. What was only a link is called another skill** (words). "~/.claude/skills/demo was only a link to …, which stays as it is", and then "What was there before was another skill of the same name, or one changed by hand: ~/.claude/skills/demo". Nothing was replaced. Chain: `old, claude link to old: on, other by address`.

**41. A folder under git that is another skill's is told what to do, and it would not help** (words). `add NAME` and `status` say of a clone of another repository "finish it or break it off, and the version comes", or "push them or take them back": it would still not give way. And "… and the version comes" is untrue where the command ends with "Nothing was changed".
Chains: `old, claude other clone merging: on, new version, comes`, `… : on, install claude`.

**42. Another repository under the same name** (words). The author's repository is gone or renamed and a stranger has the name. `add NAME`: "there is no public repository maker/skills", though there is one. `add ADDRESS`: the stranger's version comes, as decided, but the answer says "Until now it was kept up to date from" the same name, and nobody can see that this is another repository.
Chains: `old: on, made anew the same, on`, `old: on, renamed and taken, on by address`.

**38. An empty folder of the skill is left behind** (small; 12a103c, Linux). `install` is killed right after it has made the folder `demo` in a program that had none, before the first file is in it; then `remove` or `uninstall`: "It had not been installed yet", and the empty folder stays. A person would expect it gone, as the program made it. Nothing is lost.

**32. An unedited copy of an old version stays a mixture for good if the author has rewritten the history** (an ordinary folder that something else installed; a6d346c, both twins; new with the rule for edited files: until c04a037 everything was written over).
- The chain: version 1 lies there, nobody has edited it; the author replaces the history, version 2 is the only one now, with another SKILL.md, script and table and one file more; two days pass; `add demo`.
- What happens: only the new file comes. SKILL.md, `tool.sh` and `lib/table.txt` stay those of version 1 until the author changes each of them: a new part beside an old SKILL.md. The answer says "The latest version is installed", and "What was there before was another skill of the same name, or one changed by hand", as if it had been replaced;
  then "these files are not as the author has them, changed or damaged: SKILL.md, lib/table.txt, tool.sh".
- Expected, by part 6: "a copy of any version that the author ever had, unedited, becomes exactly the new version", and "if the base is not known …, the files of the version go in as now, and nothing is taken for the person's". Here the base is not known, but the newest version passes for it, because more than half of its SKILL.md is the same.
  Nobody can tell this copy from an edited one; but where SKILL.md is only *like* a version's and the other files fit no version either, the version is a guess. README names the case only for a copy that was "changed by hand since".
- Whoever follows the answer (`install` with the address) gets the whole version. The first two sentences of the answer are wrong whatever is decided.

**48. A new file of the person's own is written over at the first turning on, if the version of the copy is not found** (an ordinary folder; 6fe3301; on feb0b1b it stayed). No break is needed; it is by the rule "at least half of the other files fit, or the author's files go in and are named", and README says so.
- The chain: an old copy lies there that is not on yet; the person has saved a file of their own in it, `lib/part2.txt`; the author has rewritten the history, and the version of now has a file of that name; `add demo`. The author's takes its place; no copy is kept.
- What it says: "In ~/.agents/skills/demo files that somebody had changed were replaced by the author's: SKILL.md, lib/part2.txt, …". The name is there, but not that this one was the person's: without a known version the program cannot tell the two apart.
- Rare: a rewritten history, the first turning on and the same name have to come together. The chains: `plain: own file, rewrites, days pass, on`, `plain: edit, own file, rewrites, days pass, on`.

**33. The author's file does not come after the person has deleted their own of that name** (small; ordinary folder, a6d346c, .sh). A version brings `lib/part2.txt`, where the person has a file of their own: theirs stays, and `status` says so, as decided. They delete it. The daily run does not bring the author's, today or later, and `status` still says
"these files are your own …: lib/part2.txt": the skill lacks a file. `add demo` (which `status` names) or the next version bring it. Expected, by part 6: what is missing is brought; the state remembers the person's file "until it is gone".

**34. README and `install`** (a sentence). "Every file of the skill that is not as the author has it is replaced and named": a file of the person's own of the name of one that the skill has stays, and is named, with the way to get the author's. That is right by part 6; the sentence does not say it.

**28. A folder with files of the person's goes the next day without a word, if `install` could not finish** (another skill of the name with a `login.txt` of theirs in the shared folder; there is no room on the disk).
- The chain: `install ADDRESS` for two programs. The answer has one line, exit code 1: "demo: not finished, it will be tried again by itself: ~/.claude/skills/demo: cannot write there." Of the shared folder it says nothing, though the agreement to replace it is written down. There is room again; the next day the other skill is gone,
  and `login.txt` with it. Neither the answer nor `status` had ever named that folder.
- Expected: what an `install` that succeeds says ("What was there before was another skill …: ~/.agents/skills/demo"), or what `add ADDRESS` says in the same place: "What lies there now stays until the new version can be put in its place: … Until then you can move away what you want to keep."
- The same with a clone of another repository (its new files stay in the folder then). Seen in the .sh, 034b8b9; the stand-in cannot fill the disk under Windows, the .ps1 was not tried.

**31. Whoever wants to go back after a break is refused, and the next day the other skill comes all the same** (the skill is on; `add` with the address of another source is killed while the folders change places).
- The chain: at that moment the old folder has been put aside and the new one is not there yet, or has no SKILL.md yet. The person runs `add` with the address they had before: "demo is in no folder of a known program. Nothing was changed. To install it …: install …", exit code 1. The next day the skill of the *other* source is in the folder.
- Expected: the last word of the person holds, and the old folder is still there whole, put aside. Or at least the answer says that a change was broken off and will be finished. Decision 17 (finish or put back first, then do what was asked) would do for `add` and `install` too. Seen in the .sh; the .ps1 was not tried.

**27. After a break the answer no longer says what was replaced** (small). `install` or `add ADDRESS` is killed while it puts files in place; the same command once more finishes it and says "Done", but not that another skill was there, nor the command that takes it back: by then its folder is gone.

**30. `add-all` says "is on already" of a skill that is half done, and does not finish it** (small). `add-all` is killed while it puts the files of the first skill in place; `add-all` once more: "demo: is on already, from GitHub: maker/skills", exit code 0. Its folder has files of both versions until the next start by the scheduler finishes it;
only `status` says so ("not finished … it was broken off"). `add NAME` and `install` in the same place finish it at once. Expected: the same of `add-all`, or its answer says what `status` says. Seen in the .sh; the .ps1 was not tried.

**36. A folder that is left alone is not named, if another skill has come into it after the agreement** (small). The person has agreed that a folder may give way (`install` or `add` with the address), but it could not be done yet: broken off before the first folder is touched, or no room on the disk. They put a skill of their own there meanwhile. It is left alone,
rightly, but `status` says only "none of its copies can be updated now", without the line "Left alone: …" that it has in every other such case.

**29. "lib/part2.txt is behind a link" does not say what to do** (small). One of the skill's folders, `lib`, is a link of the person's to a folder outside. The version is refused as a whole and the folder stays as it was, which is right, every day anew. By point 12 of part 6 the reason should say what helps: put a folder in the place of the link.

## Right by the rules, and still a surprise

**9. Whoever pushes their config loses it from the folder, whoever leaves it lying keeps it** (clone). Config edited, committed and pushed to a repository of their own; the next version comes: the folder gets the author's config. The person's is only in their own repository. If the config is
edited and not committed, it stays. By the rule ("if all is pushed it is updated like any other") this is right; the person has taken more care and has the worse result, and nothing is said.

**10. The same edit, two fates.** In an ordinary folder the next version overwrites the config, in a clone it stays; with a clone in one program and an ordinary folder in another both happen at once, and `status` says "up to date". README says both, in two places. If the author
changes the config, the ordinary folder goes on and the clone stops. If the author renames or deletes the config, the ordinary folder keeps the person's old file beside the new ones: under a new name the skill then reads the author's defaults, and the person's settings lie there unused.

**11. After a rewritten history an edited config stops the updates, though the author has not touched it** (clone). README says so now. But the reason in `status` is "there are changes in this folder that are not pushed": it names no file and does not say why the same edit was no obstacle until yesterday.
A stash and a commit on another branch stop it then too; README does not name these. Taking the edit back helps the next day.

**12. When the author changes the config too, the clone stays at the old version until the person acts, and only `status` tells it.** This is as decided. But the text is "not finished, it will be tried again by itself: … you have changed config.json …": trying again never helps here,
and nothing says what does (take the edit back, or `git stash`, `git pull`, `git stash pop`: tried, the next day all is well). The skill can stay behind for months without anybody noticing.

**13. A config that was deleted counts as edited** (clone). The author changes it: refused, "you have changed config.json". git itself would go through and bring the file back (tried with `merge --ff-only`), and nothing would be lost. By "refused only where git refuses" it should be updated.
- **On 5b3762f:** repaired: the version comes and brings the file back. If the author has not changed the file, it stays deleted. A deletion that has gone through `git add` (or `git rm`) is still refused, as git itself refuses there; but the reason given is "a new file of yours is in its way, or something is at work in this folder", and neither is so. The person can find out only from `git status`.

**14. Small untruths of `status`.**
- "a new version waits until 2027-01-01" on 4 January: after SKILL.md was rewritten (ordinary folder), while git is missing (clone), both with "Left alone: …" below; and with nothing below after the folder was deleted.
- "last checked never" right after an `add` or `install` that was refused because of the config.
- The same refusal gives the exit code 0 from `add` and 1 from `install`.

**15. A version that the author has withdrawn by force stays in a clone, "up to date"**; an ordinary folder goes back. Known: finding 11 of `third-round/review-2.md`.

**25. "To take that back" deletes what the change had saved** (a clone of the skill with a key of the person's in it).
- The chain: the clone is kept up to date; `add` or `install` of another source: the clone goes, `login.txt` stays in the folder, as promised for new files in a clone. The answer shows the command that takes it back. Whoever uses it gets the first skill back without `login.txt`: now it lay in an ordinary folder, and that is replaced as a whole.
- By the rule it is right both times. But a person who has been told how to go back does not expect that the way back costs the key. In an ordinary folder it goes at the first change already.
- What would help: say in the answer that files of the person's own go too, or keep them if they are not of the former skill's version; the program knows its list.

**26. A skill that has moved is not followed if the author puts another one into its old folder.** The recorded folder has a SKILL.md, so what lies there is the next version, although the same text as before stands in another folder of the repository. It is the author's own repository, and it waits as any version does. Not a fault, but the skill turns into another one, "up to date".

## Put right before 35a62c3

- The wrong reason when the author gives the edited config another name ("a new file of yours is in its way"): seen on 1daf174, gone since f3656a6.
- An update broken off beside an edited config, with whole files left: "you have changed lib/table.txt" for ever on 7d30a8f, finished by itself since 1daf174. What is left of it is number 2.
- An edit hidden from git (`--assume-unchanged`) was overwritten by a draft that was never committed; every commit since holds.

## What did not happen

But for number 1, in none of the runs on either commit: an edit, a new file, a commit or a stash of the person's lost against a promise; an older version put over a newer one by the program's own doing; a version that waits downloaded; a lock, a temporary file, an empty folder, a hidden folder or a ref left behind;
a neighbouring skill or file touched.
