# The computer under the program: scheduler, shells, name, taking it all off

Read `../common.md` first. Documents of this part: `docs/program.md`, whole; for N-5 `docs/folders.md`, "Folders under git" and what it says of links. Given by the lead on 2 January 2027.

What it is for: the program works unseen for months. What is wrong with its task, its name or its removal is noticed by nobody until it is too late, and it differs from computer to computer: another language, another time zone, another shell.

## Yours

O-4, O-9, N-5, N-7, N-8, E-1, E-3, E-4, E-5, E-6, E-7, C-10, C-11, L-3, F-9, H-1, D-7.

## Decided

- **A task of its own for each skill stays.** The developer has looked at one start for all and said no on 2 January (M-15). With it stay, as known: 55 MB for each skill on Windows while no host answers (L-2), the entries in PowerShell's log (L-1), questions asked again for skills of one collection (L-4). A sentence on each in `docs/program.md`, if it is not there, so that nobody finds them out anew.
- **macOS tells the person of each new launch agent, and again whenever its plist is written, even with the same text** (`docs/research.md`, "Background Items Added"). The developer accepts the message when a skill is enabled, and no other. So `schedule` leaves a plist alone that says what it should and is loaded: another wait, another `enable` or `install` of an enabled skill, and a renewal of the program bring no message. For the same reason `TASK` in the sh script is not raised.
- **O-4, N-7**: `uninstall` takes what the scheduler has under our name, with our folder or without it, and may be started when only that, the link or the lines in a shell's file are left. On Windows only this user's tasks.
- **O-9**: an installed script that is cut off is made good like an empty one (`sound`).
- **N-8**: the link in `~/.local/bin` leads to us wherever the home folder is called; a dead one of ours is ours.
- **E-1**: nothing in the twin depends on the language of Windows: go through every comparison, replacement and change of case, not only the places named. A check in `tests/names.py` if one can be read off the script.
- **E-3, E-7**: the user's own systemd is asked where it is and where its units lie, whatever this shell says.
- **E-4**: noon is noon wherever the computer is and in summer too. **E-6**: the starter works with its name in quotes. Both change the form of the task on Windows: `$Task` is raised once for both, and the tasks made by 0.8.1 are made anew by the next start.
- **E-5, C-10**: a command that we show runs where it is pasted: in PowerShell and in the command prompt, with a blank in the path too. One form that both take is better than two.
- **C-11**: if the name starts somebody else's program, Windows says so as the sh script does.
- **L-3**: the starts after login are spread by the place of a skill among the enabled ones, with a limit of some minutes.
- **F-9**: `uninstall` takes our own skill away too, where it is as we have put it there; where it was edited, it names the folder. Every other skill stays. After "Disable" for all, one sentence says that the program is still there and how to delete it.
- **H-1**: the real scheduler is asked after `enable` when it will start the task, at login and at noon, and whether it makes up for a missed start, on all three systems (`tests/real.py`); the stand-in writes triggers and settings down. Seen failing for each one taken out.
- **D-7**: no code: the sentence in `docs/program.md` is made true.
- **N-5, the developer's word of 2 January**: a folder of skills that is, as a whole or with the folder above it (`~/.claude`), a link into a git repository of the person's is a folder like any other: its skills are enabled, updated and installed there, as they are today where the folder lies in such a repository without a link. Only where that repository is the skill's own source (it is developed or cloned there) is it left alone, with this reason. Git will show the files as changed in that repository: the answer of `enable` says so once, in a sentence. A single skill that is a link stays what it is today.
- **N-10, C-4, the developer's word of 2 January**: nothing is searched in the subfolders of a program's folder. But when `install`, or the dialogue where it installs into more programs, has put a skill into a folder in which a folder of this name with a SKILL.md lies one folder deeper (`~/.hermes/skills/mlops/demo`), the answer says where it lies, and that the program may show the skill twice or refuse both. One rule for all programs; it tells and decides nothing.

## Where it is easy to go wrong

- The real scheduler, the real registry and the real shell files of this computer are the developer's: nothing of yours touches them. Tests take the stand-in, and on GitHub's machines the real one (`--only-real`, a short job of its own since today).
- A task that somebody has switched off in the system's settings stays off: `schedule` must not wake it by itself.
- `uninstall` without our folder runs from the web too, from a pipe: nothing of the script lies on the disk then.
- What 0.8.0 and 0.8.1 have made has to be taken over and taken off: tasks, links, lines, starters. Try it with what those versions write, not with what yours does.
- At the same time others mend the choice of the source, broken-off moves, and (from today on) all texts of answers: where you need a new sentence, write it plainly and list it; its wording is gone over once more in `answers`.
- Linux without systemd is refused, as today (M-10 is two sentences for README: put them into your report).
