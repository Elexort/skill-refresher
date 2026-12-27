# State of the rework (worker's notes)

Name: `skill-refresher` (was `skilldir-refresh`); repository `Elexort/skill-refresher`, number 1513520631.

Done: `skill-refresher.sh`, `skill-refresher.ps1`, `tests/hosts.py`, `tests/test.py` (one suite for both scripts).

Left, in this order:
1. `tests/real.py`: a few cases on the real hosts, the real scheduler under `test-skill`; the real PATH only on GitHub's machines.
2. `skills/skill-refresher/SKILL.md`; `.github/workflows/test.yml`.
3. `README.md`, `readme-draft-ru.md`, `ARCHITECTURE.md`, `CHANGELOG.md`, `docs/testing.md`, `docs/research.md`; no old name left.
4. Push, GitHub's runs (at most 10; used: 0), review by a separate agent (Opus, high), fixes to the same reviewer.
5. Delete the scratch folder, see that nothing of ours is left on the machine, report.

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
