# skilldir-refresh

What it is and how it behaves: `README.md`. The repository is private until the script is embedded in a
public project; a push publishes nothing. This file is all the documentation the project needs, by the
user's decision: no `ARCHITECTURE.md`, `ROADMAP.md` or `STATE.md`.

- The two scripts are twins. A change in one goes into the other; the tests compare the folder lists.
- No dependencies and no log: it is a background helper and must never bother anyone.
- `skilldir-refresh.ps1` stays ASCII: PowerShell 5.1 reads a file without a BOM in the local code page.
- The week is counted from when we first saw a version, by the git host's clock. Do not replace it with
  the commit's date: its author can forge it. Releases do not exist everywhere.
- A version under a week old must not be downloaded, not even to compare it.
- Linux is systemd only: cron does not make up for missed starts.
- A push runs the tests on all three systems (`.github/workflows`): look at the result.
- Do not start the tests in WSL from a folder on a Windows drive: WSL shows the user a warning.
