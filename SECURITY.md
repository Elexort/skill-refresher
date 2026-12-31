# Security

**Found a weakness?** Please report it [in private](https://github.com/Elexort/skill-refresher/security/advisories/new), not in an open issue. Only the latest version is
mended.

## What the program does on your computer

- It runs under your own account, without administrator rights, and opens no ports.
- It asks only GitHub, GitLab, Codeberg and the catalogue skills.sh, always over an encrypted connection. They learn the names and checksums of the skills
  that are looked for, and nothing else about you or your files.
- It puts the files of a skill in place and never starts them. Whether a skill does what it says, you and your agent have to judge.
- What it writes, where, and how to take all of it back: "What stays on the computer" in the [README](README.md).

## How updates are guarded

- A new version of a skill is not installed on the day it comes out, but when it has lain on the site unchanged for some days: 2 unless you choose otherwise. If
  somebody hacks a skill and that is noticed in this time, the hacked version never reaches you.
- The program renews itself in the same way, from this repository, always after 2 days. `skill-refresher status` says which version you have and, while a
  new one waits, until when, with a link to what has changed.
- The days are counted by the site's own log, which an author cannot forge, and every file is checked against the site's checksums.

## What this does not guard against

- A first installation comes at once: look at whose skill you install.
- A hacked version that nobody notices in time is installed like any other.
- Whoever gets into the account of an author, or into the account that this repository belongs to, can publish in their name.
