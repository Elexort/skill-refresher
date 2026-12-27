# State of the rework (worker's notes)

Name: `skill-refresher` (was `skilldir-refresh`); repository `Elexort/skill-refresher`, number 1513520631.

Done: both scripts, tests (stand-in, `--real`), the skill, workflow, documents. GitHub's runs used: 4 of 10 (macOS 15 is the
oldest they offer).

First review (agent a9f3f67dcb9239f19, Opus, high) found 16 defects; all fixed in both scripts, with a test for each
that can be tested:
1/5/6/11 the head as one moment (`moment`, `current`): commit, list and the repository's number checked together;
2 a branch younger than the wait (`HEAD@{9999.days.ago}` equal to `HEAD@{N.days.ago}`, then `/activity`);
3 `save` only while the lock is ours; 4 `alike` without `---` and `name:`, more than half; 7 full disk; 8 two first starts
at once (`fresh/` with a mark for each start); 9 unreadable SKILL.md on Windows; 10 nested empty folder in a file's place;
12 one reset for each skill (`new_skill`); 13 uninstall during renewal; 14 gone repository also ends after a month;
15 a clone that refused is tried again; 16 a clone fetches the commit, not HEAD; and the smaller ones.
Then: the lead's decisions on the search; the same reviewer once more; push; clean up (scratch `sr2`, `~/sr2-awk` in WSL);
the full report, with the four dialogues (`tests/test.py dialogue --show`).

**The lead's word (after the first review):** the search of a source may change as a whole; put no more work into it than
the tests need; do not start another review before the lead writes; when all else is done, end the turn with a short
report on what is ready.

Waiting for a further message from the lead: a stricter rule by which `add-all` chooses among several proved sources
(installs on skills.sh are being faked; likely installs + stars + `created_at`). It is kept in one place in each script:
`rank` (sh), `Get-Ranked` (ps1). `details` / `Add-Details` already fetch stars and the month a repository was made.
A skill recorded as installed from a website (not one of the three hosts): said so, no other source is searched for.

To name in the report (differs from the design or was decided by me):
- the new version is written down as the target before the files are placed, not after: what was cut short is finished;
- `day` is not set after a network failure, so the next start tries again;
- a known folder whose SKILL.md is unknown is left alone if less than half of its lines are the last installed one's;
- Windows: only the `.cmd` is in the PATH folder, the `.ps1` in `.program\` (PowerShell prefers `.ps1`, the policy forbids it);
- the dialogue needs a terminal on output too; the first installation is undone if nothing was turned on;
- nothing is locked between the attempts of a run; a repository younger than the wait gets no update at once;
- `add-all` waits 61 s once if a search place refused; 12:00 plus a fixed minute 0-14 on macOS and Linux.
