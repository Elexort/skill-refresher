# Review of parts 1, 2 and 4 of the third round (c9f49aa..48bceee)

By a separate agent on Opus. Tried on Windows 11 and in WSL (dash, bash, zsh, fish) in made-up home folders, with the suite's stand-ins. "Reproduced" means: seen
in a run of the script itself, or, where it says "functions", in a run of the functions cut out of it unchanged. sh/ps1: which twin.

## Must fix

**1. `uninstall` can lose what the person has written below our lines** (sh, `make_unknown`). It first ends the file where our block begins and only then appends the rest
from `$T/rest`. If the second step does not happen, everything below the block is gone, and `leave` deletes `$T/rest` too. `uninstall` is not under `hold`.
Reproduced (functions), both ways: a Ctrl+C between the two steps (`cat` slowed down): `export LATER=1` gone; the append refused (a limit on the size of a
file, in place of a quota or a full disk): 300 lines gone, and the message then says that the lines "do no harm".
Fix: move the rest up inside the file first and shorten it last, all under `hold`: `dd if="$T/rest" of="$file" bs=1 seek=$start conv=notrunc && cut_at "$file" $((start + size of rest))`.
It needs no room, and at no moment is a byte of the person's missing. Tried in place of the present line with the 150 random files of below: they come out as before (the break itself was not tried again).

**2. `uninstall` deletes a `~\.local\bin` that is a link** (ps1, `Uninstall-Program`). `[IO.Directory]::Delete($HomeBin)` is meant for an empty folder, but of a junction it removes the junction,
whatever is behind it. This happens to everybody with such a link, also if our starters never went there. Reproduced: a junction to a folder with `tool.cmd`, PATH without
`~\.local\bin`, `add`, `uninstall`: the junction is gone, the files behind it stay, all tools in it are no longer found. The twin is in order (`rmdir` refuses a link).
Fix: delete it only if it is no link (`Test-LinkAt`), and best only if starters of ours were taken out of it.

**3. A copy in the own folder of a program that also reads the shared one is not replaced, and `add` recommends a command that does not do what it says** (both; `targets`, `programs_with`; `Set-Targets`,
`Get-ProgramsWith`). Codex, Cursor, Gemini CLI and all others of `ALSO`. Reproduced on both systems: another skill `demo` in `~/.codex/skills`. `add ADDRESS` refuses and ends with "To put the one from there in
its place: … install ADDRESS Codex". That command installs into `~/.agents/skills`, says "Left alone: ~/.codex/skills/demo", exit code 0: the old copy is still there, and Codex now has the
skill twice. The same for `install ADDRESS Codex` typed by a person. This is against the brief ("in the folder of a program named: replaced") and README ("What the programs you choose have under the skill's name is replaced").
Fix: if a program of `ALSO` is named and its own folder has something under the name, that folder belongs to the places too (then `strange`, then `agreed`), beside the shared one or
instead of it. Which of the two is for the lead to say; until then `programs_with` must not name such programs.

## Should fix

**4. A starter of the person's own is taken for ours and deleted** (ps1, `Test-Starter`). Any file under 2000 bytes that contains `.program/skill-refresher.ps1` counts. Reproduced: a hand-written `~\.local\bin\skill-refresher.cmd`
that sets a variable and calls the program is deleted by `uninstall`. Fix: compare with the exact text that `Write-Starters` would write (one function that gives the text, used by both).

**5. In Git Bash the name does not work if `~\.local\bin` is a link** (ps1, `Write-Starters`). The starter goes `$(dirname "$0")/../../.skill-refresher`, and Git Bash follows the link before it goes up.
Reproduced: exit code 127, "does not exist"; cmd and both PowerShells are in order. Fix: in this folder start from `$USERPROFILE` instead of from the starter's place.

**6. A repository made anew under the same name: `install` refuses, with an untrue reason** (both; `on_from`, `turn_on`; `Get-OnFrom`, `Enable-Skill`). The skill is on from `maker/skills`; that repository is deleted
and another one made under the name (another number). `install ADDRESS` takes it for "on from the same source" by the name alone, asks by the old number and says "there is no public
repository maker/skills on github.com". Reproduced on both. The address is right and public, and by the brief it is the truth. Fix: where `replacing` is set, compare the number too; another number is another source.

**7. A copy that was said to be left alone is replaced the next day** (both, `turn_on`/`Enable-Skill`). It takes a takeover that did not finish in one folder (or was killed), and a copy of the old source in a folder that is
neither named nor kept yet (copied there since the last run). `old` keeps the old source's SKILL.md until all is finished, and `look` of the next run takes it for a sign of "ours". Reproduced on both: "Left alone: ~/.lmstudio/skills/demo", next
day it has the new source's files. Nothing unique is lost, it is the old source's published text, but what was said is not true. Fix: decide it once. Either take such copies over at once (the old source's
next run would have kept them), or keep the old source's SKILL.md out of `old`.

**8. `add` recommends `install` where that puts the skill beside, not in place** (both). `add` goes by the name of the folder at the address, `install` by the name inside SKILL.md. Reproduced with a folder `demo`
whose SKILL.md says `demo-tool`: the command recommended makes `demo-tool` beside the untouched `demo`. Fix: give the command only if both names are the same.

**9. The block is there, but nobody has noted it: `uninstall` leaves it in silence** (sh, `make_known`). If the mark is found, it returns before `profile` is written. Cases: an `uninstall` that could not take the lines out (a read-only file), then
a new installation; a shell's file shared between computers. Also, `profile` holds one file only: with another shell and a deleted link the first file is forgotten. Reproduced (functions): `make_unknown` answers 0, the lines stay.
Fix: write `kept FILE` in this case too; `make_unknown` goes over all lines of `profile`.

**10. Lines of the person's between our marks are deleted with ours** (sh, `make_unknown`). Reproduced (functions). Fix: take out only what is equal to `block "$file"`, otherwise leave it and say so, as for a missing end mark.

## Remarks

11. sh, `make_unknown`: if an editor has turned the file into CRLF, the marks are not found: `uninstall` leaves the lines and says nothing, and a new installation adds a second block. Reproduced (functions).
    Compare without a `\r` at the end, or at least say it.
12. sh, `block`: a file that ends with a backslash and no end of line. The empty line is used up by the backslash, and `# >>>` becomes a part of that line: a syntax error in bash. Reproduced. Rare; write nothing into such a file.
13. ps1, `Set-InPlace`: an entry in PATH that the person has taken out comes back at every `add`; on macOS and Linux it does not. Where `~\.local\bin` is known, "In a new terminal window …" is said after each `add` until the
    window is opened anew; the twin says it once. Both reproduced. The brief says "whoever takes it out does not get it back" of the block only: ask whether it holds for Windows.
14. ps1, `Write-Starters`: if the first file is written and the second fails, `.cmd` stays in `~\.local\bin` though `.bin` went into PATH (reproduced with a folder in place of the second; `uninstall` takes it out). A `.cmd`
    left empty by a full disk would count as somebody else's for ever and win over ours (only read). Take back what was written when it fails.
15. A kill right after the first `save` of a takeover: `status` says "a new version waits until 1970-01-03 01:00" until the next run, which finishes it. Reproduced on both. It could be so before for a first `add`; now it happens to a
    skill that was in order. `outcome`: if it is due, say "not finished".
16. The first installation was broken off before SKILL.md was in place, and now another address is given for the same program: "is there, but has no SKILL.md: left alone", exit 1. Reproduced on both. The folder is in the state as
    `add`, so it is ours; `survey` does not see that, because it drops the state of another source.
17. A clone that was kept and is now left alone at a takeover is called "another skill of the same name or one changed by hand", and it is not said that it is no longer updated: the line for that was switched off with `replacing`. Reproduced. Belongs to what is on hold.
18. macOS, `schedule` refused at a takeover: the state is put back, but `bootout` has already ended the old task, so "stays as it was" is true only after the next login. Only read.
    The state is put back by a plain copy; `save`'s way (a new file, then a move) would be safer.
19. No scenario for: a refused scheduler at a takeover, a kill or Ctrl+C at a takeover, a program of `ALSO` with a copy of its own, a `~\.local\bin` that is a link.
20. `ARCHITECTURE.md` (the lead's): "Installing" still says "From another source than now it is refused"; missing are the block in the shell's file with `profile`, `~\.local\bin` on Windows, `look_again`.

## In order

- The block itself: bash, dash, zsh, fish; HOME with blanks, quotes, `$`, backquotes, `*`, Cyrillic; PATH empty, with an empty part, with the folder already, with a slash at its end, with a similar name; under `set -eu`, another `IFS`,
  zsh's `ksh_arrays`, `no_unset`, `err_exit`, `glob_subst`. PATH came out right each time.
- Byte for byte: 150 random files (CRLF, no last line end, invalid UTF-8, backslashes, empty), each with and without lines added below, in dash and bash. Same inode. The only difference: a file whose last byte is a NUL, with lines added below, loses one line end.
- A refused write in `make_known` leaves the file as it was. A read-only file, a dangling link, a foreign file of our name in `~/.local/bin`: untouched. A file made by us goes only if it is empty.
- Windows: PATH with variables, quotes, other slashes; the machine's PATH; foreign `.exe`, `.ps1`, `.cmd` and the bare name: neither overwritten nor deleted.
- A takeover: Ctrl+C during the download (sh), a refused download, a refused scheduler: the old source, its files and its task stay. A kill after the first `save`, a kill among 300 files, a full disk (sh): the next run finishes it from the new
  source, and with the version chosen, not with a newer one. A run at the same moment: the lock holds. The days stay.
- Another skill in a kept folder that is not named, and in a folder neither named nor kept: left alone and said (but see 7).
- The same source with a version that waits: a strange copy is noted and replaced when the wait is over. Another folder of the same repository counts as another source.
- The twins gave the same answers and states in all cases compared (12 of `install` and `add`), apart from the stand-in's own behaviour.
- Part 2, by reading and by its scenarios: nothing found. Existing scenarios run: `the_name_in_the_terminal` (in WSL with zsh and fish too), `install*`, `dialogue_and_all_of_them`, `add_all`, `names`: no failures.

## Not checked

macOS (BSD `dd`, `head`, `grep -f` with an empty file, launchd); a disk that is really full; Ctrl+C at a takeover in a Windows console; fish before version 3; a network drive as home folder.

# Second look (f1e1464)

By the same reviewer, under the same conditions. The numbers go on from the first part.

## Must fix

**21. After a renaming, `install` with the old address installs a version that should still wait, in all folders** (sh, `on_from`; came in with this commit). For a skill whose repository has the name
of the address, `about known` is asked now, and it puts the present name into `repo`. If the author has renamed the repository, `skill` comes back with the new name; `turn_on` compares it with the old one in the
state, takes it for another source and installs the latest version at once: "Until now it was kept up to date from GitHub: maker/skills". Reproduced in WSL: a version seen a day ago and still waiting; the
repository renamed; `install OLD_ADDRESS trae`: the version is in `~/.agents` and `~/.claude` too. With the new address, and on Windows with either, it goes on waiting: the twin puts `$s.Repo` back.
Fix, as in the branch for renamed ones below it: `[ "$(noted "$n" id)" != "$id" ] || { skill=$n repo=$(noted "$n" repo); return 0; }`. Tried on a copy: it waits. It needs a scenario.

## Should fix

**22. What is left of 7: the same with `add ADDRESS`** (both, `turn_on`/`Enable-Skill`). SKILL.md is kept out of `old` only where `replacing` is set. With `add` it matters more, because there all copies of the old source are left
alone. Reproduced on both: on from A; one folder has B's skill, with something in the way; `add B` says "Left alone: ~/.agents/skills/demo … what is from there is not updated any more"; the next day B's files are in it.
Fix: leave SKILL.md out in both cases, that is, before the `if`. Tried on a copy of the sh script: the copy stays.

**23. What is left of 3: a program that has a folder in `OWN` and another one in `ALSO`** (both, `targets`/`Set-Targets`): Antigravity and OpenClaw. The new rule asks only where a program has no folder of `OWN`. Reproduced on both:
another skill in `~/.gemini/antigravity/skills`; `add ADDRESS` recommends `install ADDRESS Antigravity`; that puts the skill into `~/.gemini/config/skills` and leaves the old copy alone.
Fix: look for copies in all folders of the program named, whatever their kind, and add them to where it would go anyway.

## Remarks

24. sh, `take_out`: after a `kill -9` between the two steps the file has all of the person's lines, and after them the last 255 bytes once more, which may begin in the middle of a line. A second `uninstall` finds no marks and says
    nothing. Reproduced (functions). Far better than a loss; nothing need be done.
25. sh, `take_out`: an editor that takes away the last end of line of the file makes our block "changed": it is left, and that is said. Reproduced (functions). The comparison could pass over a missing last end of line.
26. sh and ps1: `block` and `Get-Starter` are now compared letter for letter with what lies on the disk. Whoever changes these texts later makes everything written before into somebody else's: `uninstall` leaves it, and on Windows
    our own starters count as foreign. The program renews itself, so that will happen. Say so in a comment at both, or keep the earlier texts to compare with.
27. `--all` and "Choose all" of `install` do not name Codex and the like, so another skill's copy in `~/.codex/skills` is left alone there, and said. Reproduced on both. It is in keeping with the list shown; the lead may want to know.
28. sh, `note_profile`: `made FILE` now stays noted when the lines could not be written. If the person later makes an empty file of that name, `uninstall` deletes it. Only read; an empty file, so nothing is lost.

## The old findings

- Settled: 1, 2, 4, 5, 6 (but see 21), 9, 10, 11, 12, 14, 15, 16, 18 (the way the state is put back), and of 13 the repeated line. 3 except for 23. 7 except for 22. 19 except for the kill and Ctrl+C, as said.
- 8 remains: the reason given is right for `add` itself. The refusal could still say it without a promise: "To install the one from there: …" instead of "To put the one from there in its place: …".
- 17, 20 and the rest of 13 are open by decision or not the worker's.

## In order

- `take_out`, `make_known`: the 150 random files, each with and without lines below, in dash and bash: byte for byte, same inode; files that end with a backslash are not touched. 120 kills with `kill -9` at random moments (18 of them between the steps): nothing of the
  person's missing. 120 Ctrl+C: either untouched or finished, never half way.
- Repository numbers: one made anew under the old name is another source for `install`; its state then has the new number, and `status` is right. One that is on from the same number stays the same source (sh: except 21). It costs one more
  request for each `install` over a skill that is on.
- `targets`: a copy that is a link to the one in the shared folder (as other installers make it) is replaced once and named once; own copy beside a kept shared one; a takeover with both; a clone in `~/.codex/skills`: refused, exit 1.
- `old` without SKILL.md: after a takeover broken off by a kill, all kept folders are finished, the old source's other files are deleted, and a copy put elsewhere meanwhile stays. Nothing of the old source was wrongly kept.
- `outcome` with `seen` 0: only `turn_on` sets it, and with it the wait is always over, so the new text cannot hide a real wait.
- Windows: the starter in a linked `~\.local\bin` works in Git Bash, cmd and both PowerShells.
- Scenarios `the_name_in_the_terminal` (in WSL with zsh and fish) and `install_from_another_source` on both systems, and `names.py`: no failures.

Not checked: as in the first part.
