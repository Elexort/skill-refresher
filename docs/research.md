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
folder that is not there, an empty list never. GitHub cuts a very large list and says `"truncated": true`.

**By number.** `api.github.com/repositories/{id}/…` and `gitlab.com/api/v4/projects/{id}/…` go on after the repository is
renamed. Ask by number with `HEAD:{path}`, not with a commit found by name: GitHub shows commits of a fork under the
original too. The API answers 301 to the old name; git, raw addresses and the Atom feed serve the renamed repository
under its old name with 200, until somebody takes the name. Git answers 401, not 404, where there is no public repository.

**A single file of a commit**. Not counted in GitHub's 60 (72 downloads in a row left the counter where it was); a
limit was announced in May 2025 without a number and has not been met:

- `https://raw.githubusercontent.com/{owner}/{repo}/{commit}/{path}`
- `https://gitlab.com/{owner}/{repo}/-/raw/{commit}/{path}`
- `https://codeberg.org/{owner}/{repo}/raw/commit/{commit}/{path}`

**The changes of a folder or a file, with their dates**: `commits?path=…`, as `history` in the script does. On GitHub also
`https://github.com/{owner}/{repo}/commits/{commit}/{path}.atom`, not counted: the 20 latest changes and no further
pages. That is the whole history for 82% of popular skills; 99% have at most 100 changes.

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

**What was there N days ago, by the host's own clock?** GitHub and Codeberg understand `HEAD@{3.days.ago}` in place of
a commit, both for the list of files and for the commits, and answer by their log of pushes. On GitHub it agreed with
the official log (`/activity?ref=refs/heads/main`) in 224 comparisons of 224, 53 repositories, 1 to 30 days; a commit
with a forged date did not deceive it. It is not in their documentation. The Atom feed takes it too, uncounted:
`https://github.com/{owner}/{repo}/commits/HEAD%40%7B3.days.ago%7D.atom`, the first commit in it. A branch or a repository younger than the
time asked for answers with its oldest known state, so what was made anew an hour ago looks old: if `HEAD@{9999.days.ago}`
is the same commit, ask `/repositories/{id}/activity?ref=refs/heads/{branch}&activity_type=branch_creation` for the day the
branch was made (counted in the 60; five repositories tried). GitLab answers 404;
it has only the list of pushes, `/projects/…/events?action=pushed`.

The same for a single file, not counted in the 60: `https://raw.githubusercontent.com/{owner}/{repo}/HEAD@%7B30.days.ago%7D/{path}`,
200 or 404. 371 such questions in ten seconds brought one 429, which is no answer, not a "no".

**The stars and the birthday of many repositories at once**, one of the 10 searches a minute (40 asked, 40 answered):
`https://api.github.com/search/repositories?q=repo:{a}/{b}+repo:{c}/{d}+fork:true&per_page=100`; `created_at` is GitHub's own.

**Git's questions have a limit too.** After some 4,000 "do you have this file?" in three minutes GitHub answered 401
"Repository not found" to every `POST …/git-upload-pack` for about nine minutes, for repositories that are there too, and the
same to the question for the latest commit. `GET {repo}.git/info/refs?service=git-upload-pack` (191 bytes with `Git-Protocol:
version=2`), raw addresses, Atom and the API went on. So a 401 to a POST means "no such repository" only if this GET says 401
or 404 too (Codeberg says 404). Which number brings it is not known.

GitLab and Codeberg give a file's git hash without the file, in the headers of a HEAD request: `x-gitlab-blob-id`
at `/projects/…/repository/files/{path}?ref=`, `etag` at the raw address. GitHub's `etag` is something else.

Searching by a file's content needs a login on all three.

## Where an installed skill came from

- `npx skills` writes the origin into `~/.agents/.skill-lock.json` (`sourceUrl`, `skillPath`; `sourceType` `well-known`
  is an ordinary website); `gh skill` into the head of SKILL.md, under `metadata:`: `github-repo`, `github-path`,
  `github-ref`, `github-tree-sha`, the last one being the exact list of files that was installed; a clone has its remote.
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
- Which of several proved sources is the author's? No single number tells. Installs, then stars: of 60 skills (30
  popular, 30 from collections) it took two from a stranger's copy, one with 1 install and no stars instead of
  `heygen-com/hyperframes` with 115,000 stars, because the catalogue knew of no installs from the author. Stars
  alone, or the sum of the two, prefer a big collection (`arize-experiment`, `resemble-detect`): installs are
  counted for the skill, stars for the whole repository. "Who had it first" errs most, because the dates start anew
  when a folder moves. Two conditions together, that the skill has been there for 30 days and that one owner leads
  both by installs and by stars, made no mistake on the 60 and left 8 for a person to choose: 3 too new, 5 with two
  leaders. Of 371 popular skills all had been in their repository for 30 days.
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
found within 12 hours, one within a week, one within two. So 3 days stop seven for sure, 7 days eight. There are
no such data on skills, which fewer people watch.

A skill that is changed more often than the wait lasts gets nothing until its author makes a pause. Of 371 popular
skills over half a year: with 3 days the longest time behind is 3 days in the median, more than two weeks for 2%,
35 days at the worst; with 7 days it is 10 days in the median and more than a month for 9%. The other way, taken by
`dotagents` and `mise`, is the newest version older than the limit. It never lags, but it also puts a version that
its author has already withdrawn.

## What is inside skills

2,252 skills of 15 well-known collections: the median is one file of 12 KB, the largest 5.6 MB, the most files
148. Seven ship a settings file that a person might edit. None has a link inside.

What a skill keeps in its own folder is not in its repository: `config.json` (Anthropic advises it), a login, a
library of data, `.venv`. `npx skills update` deletes all that.

## Schedulers and systems

- Clock moved ten years ahead, Linux: one start, not 3,652. Windows and macOS: once, by their documentation.
- macOS shows a background item in System Settings under the file name of its first argument: `sh`, if it is
  started through `/bin/sh`. A link counts under its own name, so a link for each skill to one script gives each
  its own line and switch, and "exa-search updates" for a name. Seen on macOS 15 and 26.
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
- Codeberg is often slow (12 s for the latest commit) or answers 504: no answer from it is an everyday thing.

## Other tools

Some 60 were looked through, by their code or description; none was run. Most of what this program does somebody else
does too; nobody does it all together.

- `npx skills` by Vercel (4 million downloads a week) and `gh skill` update by command, and only what they have put
  themselves. On 2026-12-23 `npx skills` got a wait, `git.minimumAge`; it is off by default and not released yet.
  It goes by the age of the repository's latest commit, so that any commit there starts it anew, and refuses
  unsigned commits. No schedule is planned in the open. Its update deletes the files that are not the skill's.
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
