# Changelog

What changes for those who use it. Nothing has been released yet: the versions before 1.0 are for trying out.

## 0.6.0

- A new dialogue: you choose by numbers, several skills at once if you like; Esc or -1 leads back from every question; ? helps
  with each of them. Updates can be changed and turned off there too. While the program is busy, it says with what.
- `add --all` and `remove --all` take the place of `add-all` and `remove-all`. `--version` is gone: `status` tells the version.
- `install`: puts a new skill into the programs that you name, or into all with `--all`, and keeps it up to date. In a terminal it
  asks where to. It takes the place of `--force-install`, which is gone. The programs are named as the list shows them, without
  quotes: `Universal Antigravity LM Studio`. The address you give counts: another skill that those programs have under the
  name is replaced as a whole, and a skill kept up to date from elsewhere is taken from there from now on.
- The name `skill-refresher` works at once where the terminal knows `~/.local/bin`, and otherwise in every new terminal window, on
  macOS and Linux too. `uninstall` takes out again what was added for that.
- "Choose all" asks nothing about skills whose source was not found: it names them. A skill is also found if it lies in a repository
  that was read for another one.
- The address of a skill's page counts everywhere, in `add` and pasted in the dialogue too: a copy that is not from there is
  replaced without a question. The answer says what was there before and where it lies now. `add` with the name alone replaces
  nothing, as before.
- An address that you paste is checked at once: only this very skill is looked for there.
- The address of a skill's old folder works too after its author has moved it, in `install` and in the dialogue, even if it
  has been changed since.
- If a site does not answer, the question is asked a second time before the program gives up.
- The days of the wait are counted by the site's own log: a version that has been there unchanged for so long comes at the
  first check, also after the computer has been off for a while. One that was taken back meanwhile and has come again waits
  anew, and so does one that comes because another branch is the main one now.
- A skill that its author moves into the root of the repository, and changes, is no longer given up.
- Ctrl+C at any moment leaves the terminal as it was and nothing half done.
- `add --all` and "choose all" take skills installed with `git clone` too. In a folder under git a file that you have edited
  stays, and the others are updated; it is left as it is if the new version changes the same file, or if there are commits
  that the main branch of the skill's repository never had. With the address of the skill such a folder is moved away as a
  whole, if they are pushed somewhere, and an ordinary one comes in its place. It is updated also when the author has
  rewritten the history.
- Nothing of yours is deleted in a skill's folder any more: a file that has to give way to one of the author's, or a whole
  folder that has to give way to another skill, is moved to the computer's folder for temporary files, and a note in the
  skill's folder, `WHERE_ARE_MY_OLD_FILES.txt`, says where to. So do the answer and `status`.
- In an ordinary folder too a file of the skill that you have edited now stays until its author changes that very file; then
  theirs takes its place. This holds for edits made before the skill was turned on as well. A file of your own stays even if a
  later version brings one of the same name, until the author changes theirs. What is missing, empty or full of zeros is
  brought again. `status` names the files that are not as the author has them, and `install` with the address brings the
  author's.
- `install --all` and "choose all" bring a copy that a program has beside the shared folder up to date as well, or remove it
  if it is another skill.
- If another repository has the name of the former one now, the answers say so.
- If a skill goes over to another source, and back, your own files in its folder stay.
- `remove` and `uninstall` first finish an update that was broken off, without the network; if they are broken
  off themselves, the next command finishes them. `add` and `install` finish first what was broken off.
- If an update of a `git clone` was broken off, what you have put in the place of its files since is moved away like anything else,
  not deleted. If you turn the updates off then, you are told that its files may be of two versions.
- A `git clone` with edits, commits or stashes that are nowhere else, or one that shares its repository with other folders, is
  never replaced.
- Windows: the commands from the web are spelled otherwise, for Windows Defender took the old ones for a trojan.
- Windows: large files are compared fast and in little memory.
- Files of an older version are deleted also from a copy that something else has installed, if you have not changed them.
  Anything else that the version does not have stays; where it may be left over from an older one, it is named once in the
  answer.
- `status` says what you can do if a folder cannot be updated, and promises another attempt only where that can help. "Last
  checked" is the day of the last check, even if nothing could be put in place.
- If a program has only a link to a folder where somebody develops the skill, `add` or `install` with the address puts a
  folder that can be updated in its place.
- `add --all` names the folders that it leaves alone, and ends as failed if one of the skills could not be turned on, as `add` does.
- A `git clone` is not taken for another skill, and does not drop out of the list, because git is missing for a while.
- Windows: if you take the program's folder out of your PATH variable, it does not come back.
- `--help` explains the commands. `add` with the name of a skill that you do not have says how to install it.
- Long lines end between words, where the window ends.
- A copy on GitLab that does not answer no longer keeps the author from being chosen, if it was made after the author had published.
- Sources are written as `GitHub: owner/repository`.

## 0.5.0

- One program with commands and a dialogue instead of a script for each skill: `add`, `add-all`, `status`, `remove`,
  `remove-all`, `uninstall`.
- Finds out where an installed skill is from: only from sources that have published that very copy, and of these the one
  that was the first and has had the skill the longest. Stars and installs do not count.
- Asks once a day. A new version is installed when it has waited 2 days, or 0 to 30 of your choice.
- Follows a skill that its author has moved to another folder of the repository.
- `status` says so if a skill's task was switched off in the system's scheduler.
- Compares files and replaces only those that have changed. Files of your own in the skill's folder stay.
- Updates only copies from the source given; another skill of the same name is left alone.
- `--force-install` for authors: puts the skill into every program on the computer at once.
- Renews itself. `--version` and `status` tell which version it is.
- A small skill tells agents how to use the program.
- Works on Windows 10 1809 and newer, macOS, and Linux with systemd, with public repositories on GitHub, GitLab and
  Codeberg.
