# Research

What was found out by trying, all on 2026-12-27 unless said otherwise. "The three hosts" are github.com,
gitlab.com and codeberg.org, asked without a login.

## What the hosts answer

**The latest commit**, 54 bytes, no limit on the number of requests. The same for the three hosts; the plain
`info/refs` gives the same in 5 to 918 KB.

```
printf '0014command=ls-refs\n00010009peel\n0014ref-prefix HEAD\n0000' |
curl -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' \
     --data-binary @- "$REPO.git/git-upload-pack"
```

**The list of a folder's files with git's hash of each**, so that a folder can be compared without downloading
it (488 bytes for a skill of one file). The hash is sha1 of `blob <size>\0<content>`. One request for each:

- `https://api.github.com/repos/{owner}/{repo}/git/trees/{commit}:{path}?recursive=1`; 60 requests an hour.
- `https://gitlab.com/api/v4/projects/{owner%2Frepo}/repository/tree?path={path}&ref={commit}&recursive=true&per_page=100`
- `https://codeberg.org/api/v1/repos/{owner}/{repo}/git/trees/{commit}?recursive=true&per_page=1000`: the whole
  repository.

**A single file of a commit**, no limit met:

- `https://raw.githubusercontent.com/{owner}/{repo}/{commit}/{path}`
- `https://gitlab.com/{owner}/{repo}/-/raw/{commit}/{path}`
- `https://codeberg.org/{owner}/{repo}/raw/commit/{commit}/{path}`

**The changes of a folder or a file, with their dates**: `commits?path=…`, as `ask` in the script does.

**"Do you have exactly this file, now or ever?"**, 0.4 s, no limit:

```
printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$hash" | curl … as above
```

`PACK` in the answer is yes, `not our ref` is no. The no is certain. **The yes is not a proof**: GitHub keeps the
files of a repository together with those of all its forks, so Anthropic's repository "has" OpenAI's `pdf` skill.
Proof is the history of that very file on the main branch: its changes, then each version's hash.

Searching by a file's content needs a login on all three.

## Where an installed skill came from

- `npx skills` writes the origin into `~/.agents/.skill-lock.json`; `gh skill` into the head of SKILL.md; a clone
  has its remote.
- Otherwise the catalogue skills.sh: `https://skills.sh/api/search?q={name}&limit=100` gives name, owner/repo and
  installs, but no path. Nearly all of it is on GitHub.
- A name says little: `exa-search` is in 75 repositories, a stranger's first and the official one third; `pdf` of
  Anthropic and `pdf` of OpenAI are different skills. Asked for the very file, 75 come down to 1, 26 of
  `browser-use` to 3, and the history leaves 2 of these: the official one and somebody's backup.
- Windows clones have CRLF: hash the file both as it is and with LF.
- A skill may be installed by a program that carries it inside, as `unity-cli` is by Unity's tool. Its file is
  then not in the history of the main branch.

## How long to wait

Of ten attacks on packages (blog.yossarian.net/2025/11/21/We-should-all-be-using-dependency-cooldowns) seven were
found within 12 hours, one within a week, one within two. So 3 days stop seven for sure, 7 days eight. There are
no such data on skills, which fewer people watch.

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

## Other tools

`gh skill` (GitHub only) and `npx skills` update by command; `agent-skills-updater` can be put into a scheduler by
hand. None has both a schedule and a wait.
