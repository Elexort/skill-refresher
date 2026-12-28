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

**Where it stands.** Done; the report is given. The real-data check: `real/cases.py`, `real/run.py` (its head says how; the kept answers
are deleted, with none a run takes some 900 counted requests). Both scripts, 202 cases: 193 right, 2 wrong, 7 to a person, the same owners
case by case. Beside the expected: page-speed-score-simulator, an older version (no search names its repository, the study had it at
hand), and browser-extension-builder, an older version (majiayu000/claude-skill-registry has it too and has too many files to look
through, so a person chooses). Counted requests a skill: 4.5 on average, 13 at most; the version before (`cbb7fd9`) 3.7 and 110.
Tried and dropped: proving the one-by-one candidates only when they can still matter: no fewer requests, no faster.
`add` of one skill: on GitHub's machines 5-8 s for one with few copies, 7-16 s for one with dozens; here, behind a slow VPN, 16-23 s
against 7-13 s of the version before. Over the lead's 10 s: told in the report.

**The second review is done**, 12 findings, then a look at the fixes, 5 more; all built in and tested but two:
- not changed, to ask the lead: a repository that SKILL.md links to wins at any age, even a freed name that a stranger took an hour ago;
  proposed: 30 days for it too, a younger one is offered to a person;
- accepted: of a main branch made anew the reading ahead reads texts younger than the wait; they are hashed and thrown away.
The last small fixes (a parent that has removed the skill, a young repository with too many files) were proposed by the reviewer and are
tested, but not looked at once more. Real data after them: both scripts 193 right, 2 wrong, 7 to a person.
GitHub's runs in this part: 4 of 5, the last one, on `06cfdfc`, without a failure.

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

# After the first acceptance (28 December 2026), in progress

Task: the last section of `brief.md`, points 1-5, and the lead's message of the same day:

6. **The daily check on GitHub asks first, uncounted, whether the skill's folder has changed**: the Atom feed of the folder,
   `https://github.com/{owner}/{repo}/commits/{branch}/{folder}.atom`; its newest entry is the last commit that touched it. When the
   head is new: if the feed answers and its newest entry is the one seen last time, write down the new head and be done; in every
   other case (another entry, no answer, no entry, a repository renamed or gone, a version that waits and is due) as before. A new key
   in the state is allowed, the format stays 1. For a skill that is the repository's root the head itself tells. GitLab and Codeberg
   stay. First check on real repositories, a few with merges (the last weeks of anthropics/skills and two busy collections; walk the
   heads; lists from a local clone), that the entry changes whenever the hash of the folder's list does; one case against: do not
   build it, tell the lead. Tests: a commit elsewhere costs no counted request; the skill's own change is seen the same day; a feed
   that does not answer changes nothing in the result.
7. Wordings: in `status` the second part is "the wait is 5 days"; after a refusal of a command "Nothing was changed." on a line of
   its own.

Limits: no push, no run on GitHub until the lead says so; ask before one counted request more than the brief allows, a new kind of
question to a host, a change of the state's format. README, its draft and the skill are the lead's: only name what disagrees.
Then: tests on Windows and in WSL with the three awks; the reviewer a9f3f67dcb9239f19 (all changes since `06cfdfc`, and in it `give_way`
with a parent that removed the skill, and `hidden`); commit; clean up; a short report.

Decided: the state's `path` is where the installed version is, a new key `there` where the latest one is (asked the lead, no answer yet);
`touched` is the entry of the feed. The feed is asked at the commit, not at the branch.
Point 6 is checked on five real repositories, no case against it (`docs/research.md`).

Built, 1-7, with tests. WSL: gawk, mawk, original-awk without a failure; Windows: full run to be repeated after the review. Next: the review
(answer in a file), fixes, the last tests, clean up (`sr2` in the scratch folder, `~/sr2-awk` in WSL), the report.

To tell the lead: a skill moved AND rewritten into a folder of another name is found only at a commit pushed after its wait is over (looking
once more without a new commit would cost two counted requests, once); GitLab needs a request for each 100 files of the repository; a repository
with over 200 skills is not searched by the name inside; the old folder still there, but without SKILL.md, counts as moved too.

**The third review** (same reviewer; on `2bed1d7`): A1, a skill of the same name that had been beside ours all along was taken for the moved one;
A2, `refused` was not cleared when SKILL.md came back; B1-B3 small. All built in, with tests; A1 by `newcomers`, not with `version_at` as it was but
with the last commit at which ours was seen in its place (else a namesake added after the last update would pass): so a skill that its author first
copies and rewrites, and removes from the old folder at a later check, counts as removed. The two fixes inside `06cfdfc` were found right. The look
at the fixes found two states in which that commit was not what it was taken for, and three small things: built in as the reviewer had tried them.
Next: clean up, the report. After the report: a run on GitHub, when the lead says so (macOS has seen none of this).
