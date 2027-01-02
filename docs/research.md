# Research

What was found out by trying, all on 2026-12-27 unless said otherwise. "The three hosts" are github.com,
gitlab.com and codeberg.org, asked without a login.

## What the hosts answer

**The latest commit**, 54 bytes, not counted in the 60, but see "Git's questions have a limit too" below. The same for the three hosts; the plain
`info/refs` gives the same in 5 to 918 KB.

```
printf '0014command=ls-refs\n00010009peel\n0014ref-prefix HEAD\n0000' |
curl -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' \
     --data-binary @- "$REPO.git/git-upload-pack"
```

With `000csymrefs\n` after the second line the answer names the main branch as well. The time is in the `Date` header.

**The list of a folder's files with git's hash of each**, so that a folder can be compared without downloading
it (488 bytes for a skill of one file). The hash is sha1 of `blob <size>\0<content>`. One request for each:

- `https://api.github.com/repos/{owner}/{repo}/git/trees/{commit}:{path}?recursive=1`; 60 requests an hour.
- `https://gitlab.com/api/v4/projects/{owner%2Frepo}/repository/tree?path={path}&ref={commit}&recursive=true&per_page=100`
- `https://codeberg.org/api/v1/repos/{owner}/{repo}/git/trees/{commit}:{path}?recursive=true&per_page=1000`

In place of the commit all three take `HEAD`, and `HEAD^` or `{commit}^` for the one before. GitLab answers 404 for a
folder that is not there, an empty list never. GitHub cuts a very large list and says `"truncated": true`; the list of one
folder in it (`{commit}:{path}`) comes whole. Codeberg takes `{commit}:{path}` only with the slashes of the path escaped (`%2F`; with
them as they are 404 "page not found"), and answers 400 "sha not found" for a folder that is not there; its page beyond the last one is
`"tree": null`, and of a path that has no commits its list of commits is 404 (1 January 2027).

**A repository that keeps its files under SHA-256** (there are some on GitHub and Codeberg) answers `ls-refs` and `fetch` with 200 and
nothing; `info/refs` says `object-format=sha256` (1 January 2027).

**No host gives a file or an answer of its API as a web page**: a `.html` file in a repository comes as `text/plain` from all three
(1 January 2027). So a 200 with `text/html` is not from the host. GitLab's 404 for a missing file is a web page.

**By number.** `api.github.com/repositories/{id}/…` and `gitlab.com/api/v4/projects/{id}/…` go on after the repository is
renamed. Ask by number with `HEAD:{path}`, not with a commit found by name: GitHub shows commits of a fork under the
original too. The API answers 301 to the old name; git, raw addresses and the Atom feed serve the renamed repository
under its old name with 200, until somebody takes the name. Git answers 401, not 404, where there is no public repository.

**A single file of a commit**. Not counted in GitHub's 60 (72 downloads in a row left the counter where it was); a
limit was announced in May 2025 without a number and has not been met:

- `https://raw.githubusercontent.com/{owner}/{repo}/{commit}/{path}`
- `https://gitlab.com/{owner}/{repo}/-/raw/{commit}/{path}`
- `https://codeberg.org/{owner}/{repo}/raw/commit/{commit}/{path}`

GitHub's answers a HEAD with the true size of the file if no compression is asked for (curl and `HttpWebRequest`, a text of 8 KB and a font of
166 KB, 29 December 2026): so a version of another size can be ruled out without a download.

**The changes of a folder or a file, with their dates**: `commits?path=…`, as `history` in the script does. On GitHub also
`https://github.com/{owner}/{repo}/commits/{commit}/{path}.atom`, not counted: the 20 latest changes and no further
pages, but it can be asked again from the last commit in it, and takes `HEAD%40%7B2.days.ago%7D` for the commit. `<updated>`
in it is the committer's date. That is the whole history for 82% of popular skills; 99% have at most 100 changes.
Of a folder, the newest entry at a commit is the commit that gave the folder what it has now: it differs whenever the folder's list
does, and stays when only the rest of the repository changes. Checked on 28 December 2026 on neighbouring states of the main branch of
microsoft/skills, github/awesome-copilot (more than half of its pushes are merges), sickn33/antigravity-awesome-skills,
wshobson/agents and anthropics/skills: some 280 changed folders and 110 unchanged ones, no exception; each time the entry was that
of `git log -1 {commit} -- {folder}`. A folder that is gone answers with its removal, one that never was with 404, a renamed
repository with 301.

**GitHub's limits without a login** belong to the internet address, not to the repository: 60 API requests an hour
and, apart from them, 10 searches a minute. For git requests it advises at most 15 a second to one repository.

**"Do you have exactly this file, now or ever?"**, 0.4 s, not counted either:

```
printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$hash" | curl … as above
```

`PACK` in the answer is yes, `not our ref` is no. The no is certain. **The yes is not a proof**: GitHub keeps the
files of a repository together with those of all its forks, so Anthropic's repository "has" OpenAI's `pdf` skill.
Proof is the history of that very file on the main branch: its changes, then each version's hash. The question never
lost the right repository: 72 old versions of 72.

**What was there N days ago, by the host's own clock?** GitHub and Codeberg understand `HEAD@{3.days.ago}` in place of a
commit, both for the list of files and for the commits, and answer by their log of pushes. On GitHub it agreed with the
official log (`/activity?ref=refs/heads/main`) in 224 comparisons of 224, 53 repositories, 1 to 30 days; a commit with a
forged date did not deceive it. It is not in their documentation. A branch or a repository younger than the time asked for
answers with its oldest known state, so what was made anew an hour ago looks old: the repository's birthday is the limit. For
the branch: if `HEAD@{9999.days.ago}` is the same commit, ask
`/repositories/{id}/activity?ref=refs/heads/{branch}&activity_type=branch_creation` for the day it was made (counted in the
60). That log begins on 7 March 2023, older branches are not in it, nor those that a fork was made with: an empty answer for 5
forks of 5 and 7 repositories of 7 from before. Of a version that has been replaced since, ask for a time between its commit
and the next one. The Atom feed takes it too, uncounted:
`https://github.com/{owner}/{repo}/commits/HEAD%40%7B3.days.ago%7D.atom`, the first commit in it. An exact moment, in seconds
since 1970, works as well. The log is HEAD's own, not that of the branch that is the main one now: for the time before a switch
GitHub tells of the former main branch. symfony/console went from 8.2 to 8.3 in November 2026 (8.3 was made on 24 November):
38 to 90 days ago HEAD names the commits of 8.2, `8.3@{…}` its oldest state; so with doctrine/orm, 3.7.x to 3.8.x, 90 days
ago. Codeberg should do the same, by the way git works; not tried. GitLab answers 404, but gives its list of pushes without a
login, `/projects/…/events?action=pushed&per_page=100&before={YYYY-MM-DD}`: `created_at`, `push_data.ref`,
`push_data.commit_to`, the pushes to other branches among them (tried on 4 projects): it goes by the name of the branch, and
does not tell of a switch: a main branch that is switched away and back between two checks, or switched right before a
skill's updates are enabled, is not noticed there.

The same for a single file, not counted in the 60: `https://raw.githubusercontent.com/{owner}/{repo}/HEAD@%7B30.days.ago%7D/{path}`,
200 or 404. Minutes work too, `HEAD%40%7B43200.minutes.ago%7D`, and Codeberg takes both in its raw addresses. 371 such questions in ten seconds brought one 429, which is no answer, not a "no".

**The stars and the birthday of many repositories at once**, one of the 10 searches a minute (40 asked, 40 answered):
`https://api.github.com/search/repositories?q=repo:{a}/{b}+repo:{c}/{d}+fork:true&per_page=100`; `created_at` is GitHub's own.

**Git's questions have a limit too.** After some 4,000 "do you have this file?" in three minutes GitHub answered 401
"Repository not found" to every `POST …/git-upload-pack` for about nine minutes, for repositories that are there too, and the
same to the question for the latest commit. `GET {repo}.git/info/refs?service=git-upload-pack` (191 bytes with `Git-Protocol:
version=2`), raw addresses, Atom and the API went on. So a 401 to a POST means "no such repository" only if this GET says 401
or 404 too (Codeberg says 404). Which number brings it is not known.

GitLab and Codeberg give a file's git hash without the file, in the headers of a HEAD request: `x-gitlab-blob-id`
at `/projects/…/repository/files/{path}?ref=`, `etag` at the raw address. GitHub's `etag` is something else.

GitLab counts what it is asked without a login by the internet address too, 500 a minute, but refused one address, the way out of a
VPN, everything with 429 and `Retry-After: 3600` for as long as it was tried. Another address it refused only the search, `/projects?search=`, and
now and then the files of a project, for an hour or so, while git and the rest went on (28 December 2026).

Searching by a file's content needs a login on all three.

## Where an installed skill came from

- `npx skills` writes the origin into `~/.agents/.skill-lock.json` (`sourceUrl`, `skillPath`; `sourceType` `well-known`
  is an ordinary website); `gh skill` into the head of SKILL.md, under `metadata:`: `github-repo`, `github-path`,
  `github-ref`, `github-tree-sha`, the last one being the exact list of files that was installed, and with `--pin` `github-pinned`; it makes the whole head anew: keys sorted, other
  quotes, a list on lines of its own, no comments, no blank line after it (gh 2.102.0, 2 January 2027). A clone has its remote.
- A clone is no sign that somebody works on the skill: in GitHub's code search 71,552 READMEs have "git clone" together with
  ".claude/skills", 63,360 have "npx skills add" (28 December 2026).
- One search request, `q=repo:a/b+repo:c/d+fork:true`, gives the stars and `created_at` of many repositories at once and
  is counted among the 10 searches a minute, not the 60 requests.
- Installs on skills.sh can be faked and were (JFrog, December 2026: copies of popular skills from repositories made the
  same day, pushed up by false installs).
- Otherwise the catalogue skills.sh, run by Vercel: `https://skills.sh/api/search?q={name}&limit=100` gives name,
  owner/repo and installs, but no path. It goes by `name:` in SKILL.md. The address is the one its own installer
  uses, without a key 30 requests a minute (then 429), and is not described: the described API, `/api/v1/`, wants a
  key that only programs running on Vercel get. So it may close one day.
- The hosts' own search, `https://api.github.com/search/repositories?q={name}+in:name` and
  `https://gitlab.com/api/v4/projects?search={name}`, knows the names of repositories, not the skills inside. A 403
  is no answer, not "no repository". Codeberg's search answered 429 to everything.
- On 64 skills taken from GitHub, 40 of big collections and 24 that are a repository of their own, the catalogue
  found the source of 30 + 19, GitHub's search of 0 + 21, both together of 30 + 24. GitLab's search found 5 skills
  of 5 on GitLab, the catalogue one of them. Seven other catalogues that answer without a key added one skill of 30.
- GitHub alone will not do: its 366 most starred repositories by the words "skill", "agent-skills", "claude-skills"
  and the like have 60% of the 600 most installed skills.
- Which of several proved sources is the author's: `choice.md`.
- Installs are faked. On 21 to 23 December 2026 about 10,000 skills with a thief of passwords inside, most under
  the names of popular ones, were brought to the top of skills.sh, from websites and some 500 GitHub repositories
  made for it; one of these was clean for its first two hours
  (https://research.jfrog.com/post/leaderboardcoup-skills-sh-campaign-windows-infostealer/).
- Of the 600 most installed skills 95 are no longer in their repository, removed or renamed by the author; 15 are in a
  folder of another name (`vercel-react-best-practices` in `react-best-practices`).
- A name says little: `exa-search` is in 75 repositories, a stranger's first and the official one third; `pdf` of
  Anthropic and `pdf` of OpenAI are different skills. Asked for the very file, 75 come down to 1, 26 of
  `browser-use` to 3, and the history leaves 2 of these: the official one and somebody's backup.
- An outdated copy is recognised as well. Of all 3,109 versions that 650 skills of 12 collections ever had, the
  history of the present path proves 78.5%, and 99.5% if the folder is followed where it moved (104 of the 650 did):
  at the oldest change of the path look into the commit before it for `*/<name>/SKILL.md` and go on from there.
- A file's whole history is quick when asked for all at once: 79 versions in 1.3 s by `curl -Z`, 0.4 s by .NET's
  HttpClient in PowerShell 5.1.
- Windows clones have CRLF: hash the file both as it is and with LF.
- A skill may be installed by a program that carries it inside, as `unity-cli` is by Unity's tool. Its file is
  then not in the history of the main branch.

## How long to wait

Of ten attacks on packages (blog.yossarian.net/2025/11/21/We-should-all-be-using-dependency-cooldowns) seven were
found within 12 hours, one within a week, one within two. So a wait of 1, 2 or 3 days stops the same seven, 7 days
eight. There are no such data on skills, which fewer people watch; the false copies of December 2026 left the
catalogue within half a day, their repositories on GitHub later. Defaults of others: VS Code 12 hours for
extensions, mise and pnpm 11 one day, tackroom and Dependabot three.

What the wait costs, with one check a day: how long the installed version was not the latest, at the worst, over
half a year of 371 popular skills; in brackets the 75 of them that were changed 20 times or more.

| Wait | Longest time behind, median | Over a week | Over two weeks |
|---|---|---|---|
| 1 day | 1.8 days (3.5) | 2% (9%) | 0% (0%) |
| 2 days | 2.9 days (6.9) | 10% (48%) | 1% (7%) |
| 3 days | 4.2 days (10.5) | 22% (79%) | 6% (31%) |
| 7 days | 11 days (31) | 89% (100%) | 36% (93%) |

Another version starts the wait anew, so a skill that is changed every day gets nothing until its author makes a
pause. Weekends are such pauses (17% of the changes fall on them): two days fit into them, three do not. The other
way, taken by `dotagents` and `mise`, is the newest version older than the limit. It never lags, but it also puts a
version that its author has already withdrawn.

A wait of N whole days with one check a day at the same hour ends a day late as often as not, for the lack of a few
seconds: count a little less than N days.

## What is inside skills

2,252 skills of 15 well-known collections: the median is one file of 12 KB, the largest 5.6 MB, the most files
148. Seven ship a settings file that a person might edit. None has a link inside.

What a skill keeps in its own folder is not in its repository: `config.json` (Anthropic advises it), a login, a
library of data, `.venv`. `npx skills update` deletes all that.

How much stays the same from one version to another (30 December 2026, file lists of 169 repositories, some of them at several moments): of 18,827 skills that have
more than a SKILL.md 1% have a file of less than 20 bytes, mostly an empty one (`__init__.py`, `.gitkeep`, `VERSION`), and 18% a licence. Between two versions of a skill whose
SKILL.md differs (7,796 pairs from 71 repositories, each repository counting alike) all the other files are the same in 18%, none in 48%, some but less than half in 15%.
So a single file that fits does not tell which version a copy is.

## Clones

- Of 110 fresh clones of real repositories with skills on Windows with `core.autocrlf=true` git called none changed or not pushed (29 December 2026): the sign can be trusted.
- `git fetch ADDRESS COMMIT` and a fast-forward leave the clone's `origin/main` behind: git then says "ahead 1". `git status` writes into the index
  unless it is told `--no-optional-locks`. `git ls-remote --tags` tells the tags of a remote and is not counted among GitHub's 60.
- After a rewritten history `reset --keep` and `checkout -B` carry an edit that the version does not touch; `merge --ff-only` refuses any commit that is not in the source.

## Schedulers and systems

- Clock moved ten years ahead, Linux: one start, not 3,652. Windows and macOS: once, by their documentation.
- macOS shows a background item in System Settings under the file name of its first argument: `sh`, if it is
  started through `/bin/sh`. A link counts under its own name, so a link for each skill to one script gives each
  its own line and switch, and "exa-search updates" for a name. Seen on macOS 15 and 26.
- macOS 15.8 and 26.7 show a message of their own for each new launch agent ("Background Items Added", "App Background Activity"): 20 agents, 20 messages, however fast they come, still on the screen 8 to 11 minutes later (2 January 2027, GitHub's machines, whose Notification Centre has to be switched on first).
  A plist written anew, even with the same text, brings another one, and so does `disable` with `enable`, at most three for one agent; loading it without writing, and replacing the program behind the links, bring none.
- How long the system leaves files in its folders for temporary ones (30 December 2026). Linux with systemd: `/tmp` 10 days, and on new systems (Debian 13, Fedora) it lies in memory and is empty after a restart; `/var/tmp` 30 days by its defaults, by the latest of a file's times, so one that has only been moved there has to be touched. macOS 15.8, read on the machine: `$TMPDIR` 3 days without being opened
  (`dirhelper`), `/tmp` 3 days (`tmp_cleaner`); `/var/tmp` is cleaned by nobody and "kept between system reboots" (`hier(7)`). Windows: hardly ever; on a computer with Storage Sense on, files two years old lay in `%TEMP%`.
- Windows PowerShell costs about a second of processor time and 110 MB at each start; 20 at once took 2 s of all
  20 cores and 1.8 GB. Spread the starts.
- Windows by default refuses a `.ps1` started by its path, but not text handed to `iex`, nor `-ExecutionPolicy
  Bypass -File`, nor a `.cmd` that does so. An administrator's policy refuses the last two as well.
- Windows does not move a folder in which a terminal stands, but replaces a file in it.
- PowerShell prefers a `.ps1` to a `.cmd` of the same name in PATH, and by default refuses to run it.
- A `.cmd` survives its own deletion if it leaves the file first: `@(goto) 2>nul & program …`, all on one line. The exit
  code still comes through. `& exit /b` at the end does not help.
- A `.ps1` text started by `irm | iex` or `[scriptblock]::Create` has an empty `ScriptBlock.File`: so a script can tell that
  there is no file to copy.
- `/usr/bin/git` on a Mac without the developer tools is a stub that opens a window; `xcode-select -p` tells.
- **Asking the person's shell for a variable** (1 January 2027; read in the sources of each). A start by launchd or systemd has `SHELL`, but nothing that the shell's own files set. VS Code, Zed, JetBrains, shell-env and
  GitHub Desktop start `$SHELL` as an interactive login shell for that (`-ilc` or the same apart; csh and tcsh `-ic`), with the answer between marks or in a file, and mostly with a limit of 10 to 20 s.
  - What goes wrong there: files that ask something (oh-my-zsh about its update) or start tmux or zellij, daemons that keep the output open, seconds of waiting, `noclobber`, a shell that takes the terminal; on macOS a question of the system
    about access to other programs' data. What only the terminal sets, as GNOME's does from the settings of the desktop, no shell knows when it is asked.
  - bash, asked so, reads the first it finds of `~/.bash_profile`, `~/.bash_login` and `~/.profile`, and `~/.bashrc` only if that one calls it: on GitHub's Ubuntu it does not. What stands in `~/.bashrc` alone is then
    not named, though a terminal on Linux knows it. VS Code and the others have the same gap; here the noted address serves, but for one with a password.
  - systemd sets no limit of time to a `Type=oneshot` service. When a task ends, it kills all that the task has started, daemons too; launchd kills only the task's own process group.
  - No public rule of Sigma, Elastic or Jamf matches `sh` starting `zsh -ilc`. One of Sigma looks for `bash` with ` -i ` standing alone. What CrowdStrike, SentinelOne and other closed ones make of it is not known.
  - A proxy in the settings of macOS, GNOME or KDE is not looked at by curl. fish, zsh, bash, dash, ksh, mksh and tcsh were tried: each answers so without a terminal.
- Codeberg is often slow (12 s for the latest commit) or answers 504: no answer from it is an everyday thing.

## Guards

What antiviruses, and the rules that companies have besides, make of the program (1 January 2027, 0.7.0 and 0.8.0). How to measure again: `testing.md`, "Guards".

- **Windows Defender** has nothing against the command from the web in six ways, the installation, the starters, the task, the renewal, the removal: signatures 1.469.66, Windows 11 ARM, Server 2022 and 2025, 7 machines, at each level of the cloud up
  to "Zero tolerance", with all 19 rules for attack surface reduction set to block, network protection and controlled folders on; a test virus was found on each.
- **Defender and a command from the web.** It guesses by the words of a command line, by the program that starts it and by how well it knows the address, calls the command
  `Trojan:Win32/Commando.B!ml` and refuses to start it: "Access is denied". The verdict comes from Microsoft's cloud: with the same signatures it differs from machine to machine and from day to day, so a spelling is good only if many clean machines
  have let it pass. With our address on `raw.githubusercontent.com`:
  - 30 December 2026, some forty machines. `powershell -c "irm … | iex"`: refused when typed into cmd, by `cmd /c` and from Git Bash; from PowerShell it passes. The same with `-ExecutionPolicy Bypass -c`, with `Invoke-RestMethod … | Invoke-Expression`,
    and with `& ([scriptblock]::Create((irm …)))` without arguments. `powershell -NoProfile -c` is refused by `cmd /c` only, and so is `-c` with a command of ours behind it.
  - 1 January 2027, 80 machines, each start tried in five ways: typed into cmd, by `cmd /c`, by `cmd /d /s /c "…"` as Node does it, from Git Bash, and without a shell. **`powershell -NoProfile -Command "& ([scriptblock]::Create((irm …)))"` passed every
    time** (15 machines, 75 starts). `powershell -NoProfile -Command "irm … | iex"`, which had passed for two days, was refused by `cmd /c` on 9 machines of 15 and passed in the other ways; with the long names of the two words on 8 of 15, as
    `iex (irm …)` on 3 of 5, with `-ExecutionPolicy Bypass` on 1 of 5 and the way Node does it on 3 of 5. With the address `https://github.com/…/raw/main/…` both forms fare worse.
  - These pass too: a file that is downloaded first and started from there (15 machines), and `irm … | iex` typed into an open PowerShell.
  - Others fare alike: Bun's `powershell -c "irm bun.sh/install.ps1 | iex"` is refused by `cmd /c`; those of uv and Scoop pass, their addresses are known better.
- On GitHub's machines the whole disks are exceptions of Defender; on x64 its real-time protection is off besides, on Windows 11 ARM it is on, tamper protection too. `Set-MpPreference` and `Remove-MpPreference` switch it on and take the exceptions off
  (`.github/workflows/test.yml`). `Update-MpSignature` takes its service away for a moment, and rules set meanwhile are lost without an error.
- **A job of GitHub that falls silent once Defender is on** (no log, cancelled by its limit; 1 January 2027, signatures 1.465.81 and 1.469.74, on Windows 11 ARM). GitHub's own agent on the machine, `%TEMP%\provjobd.exe<number>`, is `Trojan:Win32/Gracing.I`
  to Defender (`MpCmdRun -Scan -ScanType 3 -File … -DisableRemediation` says so on Server x64 too), and only the exceptions hide it.
  - Without them, whoever reads the file gets a detection and a quarantine that waits for a restart, and the job goes on. When Defender finds the running *process* (event 1116 with `process:_pid`, source "System"), it kills it, the runner goes with it, and nothing more comes from the machine.
  - Seen twice, each about a minute after Defender had renewed itself (platform, engine and signatures at once; which of them sets it off is not known): once asked for by the job (`Update-MpSignature`), once on its own. The 3 ARM machines where nothing was renewed during the job passed. Hence "by chance" without the update, and mostly silent with it.
  - One exception is enough, `C:\Users\*\AppData\Local\Temp\provjobd.exe*`: a pattern, for the running process is looked at under its short path (`RUNNER~1`), a file that is read under the long one. With an exception for the long path alone, which `MpCmdRun -CheckExclusion` calls good, 6 of 8 machines fell silent. With the pattern the whole job passed on 8 of 8 side by side, 6 of which Defender renewed itself while it ran, and on Server x64.
    Others met the same: `actions/runner-images` 15272 (GitHub: a false positive of the `garble` build; closed).
- **VirusTotal** (0.8.1, 1 January 2027): none of the 51 engines there that read such files has anything against either script. A description made by an AI, which reads PowerShell files only, calls the `.ps1` suspicious for what it does: tasks in the background, renewing itself, files from the net. That
  is no antivirus and stops nothing. Its terms forbid to publish which engine said what.
- **Others.** ClamAV 1.4.6, Apple's XProtect (v5377), YARA-Forge core and extended, signature-base and Elastic's YARA rules have nothing against our files. Of the antiviruses for people at home Huorong 6.0.13 (resident; Windows 11 on ARM, at its strictest too), ESET Online Scanner 10.68 and Emsisoft's scanner, which has
  Bitdefender's signatures too, have nothing against our files, with `Bypass` and with `RemoteSigned`; Huorong lets README's command, the starters and the task through. Its scan of scripts, off as installed, sometimes crashes PowerShell in its own `hramsi.dll`
  ("AccessViolationException") when a script of some 300 000 letters or more begins, harmless ones too (15 of 160 starts; ours 3 of 120): if somebody reports that, it is not us. Not tried: Avast and AVG (their terms forbid tests without written consent), Malwarebytes (forbids
  automated use), Kaspersky (wants an account, or does not serve GitHub's machines, which are in the US), Bitdefender, Norton, McAfee, Sophos (an account).
- **Rules of companies** (Sigma by Hayabusa 4.7.0, Elastic; December 2026). None for README's command, while those of uv, Deno, pnpm and Scoop get a "high". The task, `conhost --headless` with PowerShell, gets a "high" of each and four "medium". Without conhost these
  go, a window flashes, and Elastic has another for PowerShell started by the scheduler with a file under `C:\Users`. `-WindowStyle Hidden` and a `.vbs` have rules of their own; a task "whether the user is logged on or not" is refused to an ordinary user. Elastic's guard on the computer exempts `--headless` with `-File`.
- **`-ExecutionPolicy RemoteSigned` is enough** for a file that the program has written itself, also on a fresh Windows 11: .NET sets no mark of the web. Not for a home folder on a share whose name has a dot, nor under a drive letter for such a share: there only `Bypass` works. With `Bypass` Sigma has one "medium" more.
- **Smart App Control** (Windows 11 25H2, on) lets all of ours pass, in PowerShell's full language. It blocks Git's own `bash.exe`.
- **App Control and AppLocker for scripts** put PowerShell into the Constrained Language: `[scriptblock]::Create` and every call of .NET fail. A session put into it by `$ExecutionContext.SessionState.LanguageMode = 'ConstrainedLanguage'` refuses the same in the same words, and so does a file that it starts,
  in 5.1 and in 7. Where App Control only watches, PowerShell 7 gives the same name for its language and refuses nothing, and 5.1 has the full one: so ask for a call of .NET and not for the name. AppLocker also refuses the `.cmd` starters, with a sentence of its own.
- **The policy `AllSigned`**, set after the program was installed: PowerShell says "not digitally signed" to every command, `uninstall` included, and the task fails in silence. `RemoteSigned` by policy changes nothing.
- **PowerShell marks our text as suspicious** by a list of words inside it (they are named in `program.md`) and then writes the whole text into its log at every start, 1.3 MB of the 15 that the log holds, also with logging off. Nobody is told; without `Bypass` alone the mark stays.
- **`conhost --headless` hands no exit code on**: the scheduler shows 0 even if PowerShell has refused the script.
- On macOS eslogger passes over its own group of processes: `set -m` before it in a script.

## Terminals

- **Esc in sh.** With `stty eol <Esc>` the terminal's own line editing goes on, and Esc ends the line as Enter does; an arrow begins with
  the same character, so what follows within a tenth of a second tells them apart. `read` of dash and bash does not give such a line
  back, `dd bs=4096 count=1` does. Tried in dash and bash on Linux.
- **Esc in PowerShell.** `Read-Host` and `[Console]::ReadLine` clear the line at Esc and tell nobody. `[Console]::ReadKey` tells, but
  then the program does the editing. A Ctrl+C does not break off a `ReadKey` that waits: ask `KeyAvailable` every 20 ms.
- **Going back to erase.** `ESC[nA` stops at the top of the window, `ESC[J` clears from there; what has scrolled out cannot be reached. A line that fills
  the window to its edge begins a new one at once in the console of Windows, elsewhere only with the next letter. The buffer of Windows Terminal is no longer than its
  window, that of the old console thousands of lines, and `CursorTop` counts from the top of the buffer in both. When the width changes, most terminals break the lines anew, so
  a count of them is wrong from then on.
- **A screen of its own**, as `less` has it, cannot be scrolled back, so a long list could not be seen whole.
- **Ctrl+C on Windows** goes to every program of the console at once, the PowerShell above included.
- **Where installers put a command** (read in the installers themselves, 29 December 2026). Claude Code, Codex, Cursor and uv: `~/.local/bin`, Claude Code and uv on Windows too. uv, Bun, OpenCode and Codex edit the shell's profile, Claude Code and Cursor print the
  line to be typed. Codex takes: macOS zsh `~/.zprofile`, macOS bash `~/.bash_profile`, Linux zsh `~/.zshrc`, Linux bash `~/.bashrc`, else `~/.profile`, with its lines between two marks. Debian's `~/.profile` takes `~/.local/bin` in at login if the folder is there. Bun and Deno on Windows also
  change `$env:Path` of the PowerShell they run in, which helps only where `irm | iex` is typed into PowerShell itself.

## Other tools

Some 60 were looked through, by their code or description; none was run. Most of what this program does somebody else
does too; nobody does it all together.

- `npx skills` by Vercel (4 million downloads a week) and `gh skill` update by command, and only what they have put
  themselves. Since 1.13.0 (29 December 2026) `npx skills` has a wait, `git.minimumAge`, off by default.
  It goes by the age of the repository's latest commit, so that any commit there starts it anew, and refuses
  unsigned commits. Nothing in it starts by itself, and no schedule is planned in the open. Its update deletes the files that are not the
  skill's.
- What people have lost with these two, by their issues (29 December 2026): edits and added files at an update (vercel-labs/skills 455, cli/cli 14647); another skill of
  the same name, or the link to one's own, replaced by `add` without a word (vercel-labs/skills 1906); a folder with many skills replaced by one of its name (1723); skills
  that it had not installed deleted by `remove --all` (604). Few votes each: 455 has five after ten months.
- Skills Hub and Skills Manager, desktop applications: each updates the library it keeps, without a wait; the first
  by the system's scheduler, the second while it runs.
- `agent-sync` runs `npx skills update` by the scheduler; it needs Python, Node and git.
- `agent-skills-updater` by choonhows is the nearest in idea: it looks for the source of any skill and has a timer
  for systemd. One day of work in November 2026, no users seen.
- `dotagents` and `mise` have a wait, `mise` of 24 hours by default; both by command and for what is declared in
  their settings.
- The harnesses renew by themselves only their own plugins, while they run.
- Seen nowhere: a schedule and a wait together with nothing to set up; one script without Node, Python and git; a
  piece that an author can put into a skill, so that it renews itself.
- Few ask for skills that renew themselves: such requests have 0 to 7 votes, those about versions of skills up to
  32.
