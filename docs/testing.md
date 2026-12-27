# Testing

The tests run the real scripts against real public repositories, in a made-up home folder.

```
sh tests/test.sh
powershell -NoProfile -ExecutionPolicy Bypass -File tests/test.ps1
```

With `schedule` (`-Schedule`) they also try the real scheduler in the real home, under the name `test-skill`,
and clean up after themselves. A push runs everything on GitHub on the three systems
(`.github/workflows/test.yml`); macOS can be tried only there.

## Traps

- GitHub allows 60 lookups of a folder an hour without a login. Most scenarios use a repository that is
  itself a skill, which needs none; do not run the suite over and over.
- What a host cannot be asked for (links, a broken version) is served by a stand-in: `fixture` in the sh
  tests, `Setup-Fixture` in the others.
- In WSL copy the repository into Linux's own temporary folder and start with `wsl --cd '~'`. Run from a
  folder on a Windows drive, WSL shows the user a pop-up.
- For a question about a clean machine, push a temporary branch that holds only a workflow of its own, and
  delete the branch and its run afterwards. On the macOS machines `sudo sfltool dumpbtm` lists the background
  items, and `screencapture` works, System Settings included.
- In PowerShell compare with `-cmatch` when looking for `PACK` in a host's answer: a refusal holds the words
  `upload-pack`.

## Not covered

- The script's own renewal: tried by hand on Windows and Linux.
- A real wait of days, Windows 10, macOS before 26, folders kept in OneDrive, an active antivirus.
