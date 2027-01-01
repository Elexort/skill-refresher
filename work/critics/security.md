# Security and privacy (S)

Defensive review of the developer's own program, before others use it. What an attacker could use is in the private
file `local/critics/security.md` (not in git; shared with the other critics — add, do not overwrite); here: its weight
and a pointer, plus what held, matters of taste, hardening that gives nothing away, and what leaves the computer.
Everything was tried in made-up homes on Windows (PowerShell 5.1) and in WSL (POSIX sh); nothing was run against the
real home, real hosts, or real accounts.

Weights: 1 harm; 2 broken promise / untrue answer; 3 unclear/clumsy; 4 polish.

## In short

- Five things found that somebody could use, three of weight 1 and two of weight 2; what they are stands in the private file only, until they are mended.
- Privacy: enabling a skill *by name* sends that name (which may be confidential) to skills.sh, GitHub and GitLab; the program's state, readable by
  other users of the computer by default, lists every enabled skill. The daily start itself is quiet. Details below.

## Findings

See the private file: S-1 (1, both scripts), S-4 (1, both), S-5 (1, both), S-2 (2, maybe 1, one script), S-3 (2, both).

## What leaves the computer

Measured by logging the stand-in's request list for a skill with a confidential-sounding name.

- **Enabling a skill by name** sends that name, in cleartext, to three third parties at once: skills.sh (the catalogue,
  hosted on Vercel) `GET /api/search?q=<name>`, GitHub `search/repositories?q=<name>+in:name`, and GitLab
  `projects?search=<name>`. Then `raw.githubusercontent.com` (and the host's raw/commits endpoints) are asked for
  `SKILL.md` at a dozen candidate paths, carrying the name and the guessed folder layout. So a private/internal skill
  name typed to `enable <name>` is disclosed to skills.sh even when the skill lives on GitHub. SECURITY.md does say
  "They learn the names and checksums … and nothing else"; the breadth (skills.sh always queried; three hosts) is worth
  stating plainly for anyone who enables confidentially named skills. Enabling by URL skips skills.sh and the searches
  but still asks the named host.
- **The daily poll is quiet.** Only two repos are contacted: the skill's known source (`<host>/<repo>.git`
  git-upload-pack) and the program's own repo for self-update (`github.com/Elexort/skill-refresher.git`). No search, no
  skills.sh, no skill name in the path. Good — the recurring background traffic discloses nothing new.
- **User-Agent** is the generic `skill-refresher`; no user name, machine name, or other personal data in headers or URLs
  (checked in `fetch`/`Send-One`). Good.
- **Readable on the machine by other local users:** `~/.skill-refresher/` is `0755` and each `<skill>/state` is `0644`
  under the default umask, and the directory names under it are the skill names — so any co-user can read the full list
  of enabled skills (confidential names included) and their sources. The program never tightens these to `0700/0600`.
  Skill names also appear in process arguments during a run (`run <skill>`, and in sh the per-URL `curl` command lines)
  and in the scheduler task/unit names (systemd `skill-refresher.<skill>.timer`, launchd label, Windows task), all
  visible to other users. On a single-user machine none of this matters; on a shared one it leaks which tools the person
  uses. Not an attack, but undocumented disclosure — consider `chmod 700` on `~/.skill-refresher` and passing URL lists
  to curl/git by file rather than on the command line.
- **Proxy:** only a credential-free address, or a bare `-`, is written to `~/.skill-refresher/.program/proxy`; a
  password in the proxy URL is reduced to `-` and never stored (held). That file is world-readable like the rest.

## Held (checked, and sound)

- A *version's* file names are well guarded: `unfit`/`Get-Reason` refuse links (`120000`), submodules (`160000`),
  `..`, `//`, `.git/`, control chars, backslash, the note name, any `.skill-refresher/` prefix (case-blind), reserved
  DOS names, leading/trailing space, and >2000 files; the sh check lowercases first, so case-insensitive filesystems are
  covered. For Windows see the private file, S-2.
- Every installed file is verified against the host's blob hash; a half-finished download counts as nothing (the script
  is one block).
- Literal control bytes and ANSI escapes in names are scrubbed to `?` before display (`tr -cs ' -~\n' '?'` /
  `-replace`). What is left: the private file, S-3 and S-T1.
- The move-aside folder uses `mktemp -d … -XXXXXX` (0700), so its name is unpredictable and its contents are private.
  The only symlink-reachable primitive, `rm -f "$left_empty/note"` in the leftover-cleanup glob, is blocked cross-uid by
  Linux `fs.protected_symlinks` (default on); macOS not tested. No predictable-name file is created in a shared temp
  area that another user could pre-place.
- No proxy password, token, or secret is written to any file.
- For an *already enabled* skill the source is pinned by the repository id, so a same-name re-registration does not
  silently switch an enabled skill.
- `from_remote` sets `GIT_TERMINAL_PROMPT=0`, `GIT_ASKPASS=false`, a BatchMode `GIT_SSH_COMMAND` (which overrides a
  clone's `core.sshCommand`), and `credential.helper=`, so a clone cannot prompt for or steal credentials (and see S-5).
- sh `fetch` uses `curl -sL --proto =https --proto-redir =https` (the scheme is the configured one, https in
  production), so a redirect is followed only to https, never downgraded to http; a redirect to another https host would
  still be followed, but installed content is hash-checked against the host's stated blob, so substituted content fails.
  (The ps1 twin uses .NET HttpClient; whether it would follow a change from https to http was not tried.)

## Meant, and still odd

- See the private file, S-1, on finishing what was broken off.
- Download size has a per-file ceiling (`--max-filesize 100000000`, 100 MB) but no total ceiling, and up to 2000 files
  are allowed, 20 fetched at a time into temp — so a source that the person trusts could fill the disk;
  a total-size cap would close it. Observed by reading, not run (it would mean downloading that much).

## Not looked at

- macOS at all (no host at hand): the questions left open there are in the private file.
- The real hosts and the real scheduler: out of scope by the brief; the stand-in was used throughout.
