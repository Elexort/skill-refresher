# State of the rework (worker's notes)

Name: `skill-refresher` (was `skilldir-refresh`); repository `Elexort/skill-refresher`, number 1513520631.

Done: both scripts, tests (stand-in, `--real`), the skill, workflow, documents. GitHub's runs used: 5 of 10 (macOS 15 is the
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

**The lead's second message (after the study, `work/second-version/mechanisms/mechanisms.md`): all six done in both scripts, with tests:**
1. a 401 to a POST of git counts as "no" only if `GET {repo}.git/info/refs?service=git-upload-pack` says 401 or 404 too, else it is
   "no answer", like 429 (search and the daily question);
2. candidates: the five most installed and the first five by name first, the rest only if none of these is proved;
3. in `add-all` a repository already read for another skill, whose list has the very SKILL.md, is one more candidate;
4. eight more folders: `forge`, `.rovo`, `.devin`, `AppData/Roaming/reasonix` into ALSO (their kin is there); `.studio`,
   `.tirion/user`, `.openclaw-autoclaw`, `.workbuddy-ai` into OWN (not known to read the shared folder);
5. folders moved by a variable are noted at `add` and `add-all` (`.program/folders`) and looked into from then on;
6. `status`: for GitHub a link to what the last update changed.
Also correct "no limit" of the quick question in `docs/research.md`.

**Waiting for the next message:** the rule in `rank` / `Get-Ranked`, and what happens to a file that the user has edited. Only
then the second review (same agent). If done before: end the turn with a few lines on what is ready.

To name in the report (differs from the design or was decided by me):
- the new version is written down as the target before the files are placed, not after: what was cut short is finished;
- `day` is not set after a network failure, so the next start tries again;
- a known folder whose SKILL.md is unknown is left alone if less than half of its lines are the last installed one's;
- Windows: only the `.cmd` is in the PATH folder, the `.ps1` in `.program\` (PowerShell prefers `.ps1`, the policy forbids it);
- the dialogue needs a terminal on output too; the first installation is undone if nothing was turned on;
- nothing is locked between the attempts of a run; a repository younger than the wait gets no update at once;
- `add-all` waits 61 s once if a search place refused; 12:00 plus a fixed minute 0-14 on macOS and Linux.
