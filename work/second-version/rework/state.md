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

**The lead's third message (the user has decided), being done now.** Read: `design.md` ("Turning on" 3 and 5, "The daily run" 3),
`mechanisms/choice.md`, `docs/research.md`.
1. Source: installs and stars decide nothing. Of the proved: one that SKILL.md links to; else the first to show this very version,
   if the same owner has the oldest folder of the skill, both by the host's log, for 30 days; else nobody, a person chooses. Of
   two repositories of one owner the one that showed this version first.
2. Asked: first five of the catalogue by installs, by stars, by birthday; first five of each host's search; links in SKILL.md;
   repositories at hand. Stars and birthdays of up to 40 with one search request.
3. A fork gives way to its parent. The parent is looked up only if, by dates of commits, a fork had this version earlier than every
   proved source that is no fork.
4. Wait: 2 days by default everywhere, counted three hours short (`due`, and the date in `status`); 0 stays 0.
5. Edited files are overwritten as now, no copy; no outside auditors.
6. Texts: README and draft a sentence or two (whoever published this very version first and has had the skill the longest; stars
   and installs are bought); ARCHITECTURE the reason for both signs.
Mine to decide: how to ask with the fewest requests; one function given the proved sources that names one or nobody, in place of
`rank`. GitLab: its pushes as the log for the choice and the first update; if over some 15 lines a script, leave GitLab to a
person unless linked, and tell. ASK BEFORE: changing the rule; a login; over two counted requests a skill on top of today's
average; `add` noticeably over 10 s.
Tricky: birthday of repository and of branch as the limit; a replaced version: ask between its commit and the next, never "this or a
later one"; 401/403/429/none is never a no: then nobody is chosen, say when to go on; follow the folder where it moved, needed only
for a repository older than the first one's folder; `HEAD@{N.minutes.ago}` works at raw. `measure/live.py`: idea only.
Fake-host tests, at least: three copies with most installs and stars; a copy older than half a year; a contributor with the
version before the author and a younger folder (nobody); a source under 30 days (nobody); a fork whose parent no search names; a
link in SKILL.md; an older version replaced the same day; a moved folder; young repository and young branch answering with the
first state; a refusal in the middle; the wait with a check a few minutes before two whole days.
Real data, both scripts: the 202 cases (`measure/choose.py`, `formula.py`, data `local/measure/` of the main checkout; `agree` is
the rule, `choose.run` the link). Expected 195 / 2 / 5 and the same case by case; explain every difference. A local pass-through
adds the login for api.github.com only and keeps answers; token from `gh auth token` in memory only, never in a file, log or
output; at most 1,500 counted an hour, 5 a second.
Count the requests a skill (counted and not, average and most) and skills an hour without a login: promised to the user.
Then the systems' tests (up to 5 more GitHub runs), the second review by the same reviewer (everything since the first; briefs: this
message, `design.md`, `choice.md`), fixes, full report by `brief.md` with the four dialogues; clean up.

**Where it stands.** Built into both scripts, tests and texts. The real-data check: `real/cases.py`, `real/run.py` (its head says how;
`cases.json`, the kept answers and results in the scratch folder `sr2`). Both scripts: 202 cases, 193-194 as expected; differences from
the expected: page-speed-score-simulator, an older version (no search names its repository, the study had it at hand); PowerShell also
security-audit, older (gitlab.com answered 429 for a candidate: nobody). Counted requests a skill: 4.4 on average, 13 at most; the version
before (`cbb7fd9`) 3.7 and 110. Tried and dropped: proving the one-by-one candidates only when they can still matter: no fewer requests,
no faster. `add` of one skill, without a pass-through: on
GitHub's machines 4-7 s (Linux, Windows), 6-13 s (macOS); here, behind a slow VPN, 16-23 s against 7-13 s of the version before: so not
asked, only to be told. GitHub's runs used in this part: 3 of 5 (the first found that macOS's curl hangs over HTTP/2; the third measured
it: 28 rounds of 28, none over HTTP/1.1). Left: the second review; push (two runs left; not pushed since the look at curl); clean up;
report. Mention: GitHub's Windows machine was twice as slow once and hit the 20 minutes, now 30.

**The second review is done** (12 findings; its text is in the scratch folder, `sr2/review2.txt`), being built in now, sh then PowerShell:
1 a fork goes only if its own parent is proved, looked up also when a fork wins by the log; 2 `cut_short` reset in `moment`;
3 half an answer is no answer (`web`, `many` with one list of codes for all callers); 4 an author with a remade main branch and older
commits than the winner's log: nobody; 5 numbers from 100000; 7 too many files: count how often it would ask before deciding;
8 403 is "no" only if the body says disabled; 9 GitHub's log of activity begins on 2023-03-07 and does not name a fork's branches: empty
for others is untold; 10 a silent linked source; 11 three full pages of pushes: untold; 12 the choice asks nothing younger than the wait
unless the copy itself is; links in the order of the file; missing tests. Not taken: 12a (texts of a young branch are read, hashed,
thrown away). To ask the lead: 6, a linked repository of any age wins (a freed name taken by a stranger): propose 30 days.
Then the same reviewer looks at the fixes once more.

Decided by me in this part, to name in the report:
- several linked sources: the same rule among them; a source younger than 30 days is left out before comparing, as `agree` does;
- Codeberg, first state has the file already: nobody (it does not say when a branch was made); GitLab without a list of pushes: nobody;
- no answer from skills.sh or GitHub's search: nobody is chosen; GitLab's search is left out then (design: "a place that does not
  answer is left out"): it refused a VPN's address everything for an hour;
- if nobody of the first is proved, of the others that have the file again the first five by each sign, not all: one case took 159
  counted requests;
- the skill in several folders of one repository, each with its own text: all are looked at;
- a repository with more files than GitHub names: the part shown is searched, else it is left out;
- a version replaced soon after: seven points between the two commits are asked, for the log and the dates may differ by minutes.

To name in the report (differs from the design or was decided by me):
- the new version is written down as the target before the files are placed, not after: what was cut short is finished;
- `day` is not set after a network failure, so the next start tries again;
- a known folder whose SKILL.md is unknown is left alone if less than half of its lines are the last installed one's;
- Windows: only the `.cmd` is in the PATH folder, the `.ps1` in `.program\` (PowerShell prefers `.ps1`, the policy forbids it);
- the dialogue needs a terminal on output too; the first installation is undone if nothing was turned on;
- nothing is locked between the attempts of a run; a repository younger than the wait gets no update at once;
- `add-all` waits 61 s once if a search place refused; 12:00 plus a fixed minute 0-14 on macOS and Linux.
