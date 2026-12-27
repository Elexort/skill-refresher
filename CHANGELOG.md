# Changelog

What changes for those who use it. No version has been released yet.

## Unreleased

The first version: a script that a skill's author puts into the skill's repository and that, once installed,
keeps this skill up to date on Windows 10 1809 and newer, macOS, and Linux with systemd.

- Finds the skill in 96 folders of known harnesses and replaces it in each.
- Installs a version only after it has stayed the latest for a week.
- Works with public repositories on GitHub, GitLab and Codeberg.
- Updates a git clone by git and leaves links into checkouts alone.
- Removes itself when the skill has been deleted everywhere.
