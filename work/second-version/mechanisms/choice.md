# Which source to take: can a rule err less and ask less than N?

**Yes.** Among the proved sources that are not forks and have been in GitHub's log for 30 days, take the two most installed and the most starred; of these the one whose **folder** is the oldest by the log, moves followed; if several are within 10% of the oldest, the most installed. A link inside the skill still goes first. On the 120 skills it makes no error and leaves a person only the 4 that no search names (N: 8).
It is not perfect: 1 error in 82 older versions, a copy prepared for 2 months or more begins to get in, and the log has a hole (below).

Same 120 present and 82 older versions as before, gathered again on 27 December 2026. The rules of `mechanisms.md` gave the same figures on the new data (N 112/0/8 and 77/1/4). `measure/choose.py`, data in `local/measure/`.
Copy: how many of the 202 fall for a bought copy with the most installs. A fresh one is 1 day in the log with 3 stars; a prepared one 31 days with 100 stars; "top" is 31 days with the most stars too. Its commit dates say 5000 days.

| Rule (forks left out, link inside first) | present: right/wrong/person | older | copy: fresh / prepared / top |
|---|---|---|---|
| installs, then stars | 116/0/4 | 78/3/1 | 187 / 187 / 187 |
| N without the official list | 112/0/8 | 77/1/4 | 0 / 21 / 187 |
| oldest version, commit dates, present path | 110/6/4 | 73/6/3 | 187 / 187 / 187 |
| the same, moves followed | 115/1/4 | 79/2/1 | 187 / 187 / 187 |
| oldest folder, commit dates, present path | 110/6/4 | 74/7/1 | 187 / 187 / 187 |
| the same, moves followed | 116/0/4 | 79/2/1 | 187 / 187 / 187 |
| oldest by the log (version or folder), among all | 116/0/4 | 79/2/1 | 5 / 5 / 5 |
| leaders by installs and stars differ: the older; also two of three | 116/0/4 | 80/1/1 | 0 / 21 / 187 |
| the oldest only if it leads by installs or stars | 115/0/5 | 79/1/2 | 0 / 5 / 5 |
| short list, simply the oldest | 116/0/4 | 79/2/1 | 0 / 5 / 5 |
| **short list, within 10% the most installed (proposed)** | **116/0/4** | **80/1/1** | **0 / 5 / 5** |
| proposed, and at least 100 installs or stars | 115/0/5 | 80/0/2 | 0 / 5 / 5 |
| proposed, moves not followed | 113/3/4 | 76/5/1 | 0 / 5 / 5 |

- **The 5 copies that get in** are the skills whose author no search names: the copy is then the only source. No rule of choice can help there.
- **Simplest nearly as good:** "short list, simply the oldest": one step less, one more error among the older versions (academic-cv-builder, where a copy is some hours older).
- "The older of the two leaders" is simpler still and errs as little, but a prepared copy that leads by both wins everywhere. The second most installed is on the list for that reason.

## What the best rule leaves or gets wrong
- To a person, present: `difftorule` (sickn33), `phantombuster-automation` (ComposioHQ), `posthog`, `supabase-best-practices` (both openai/plugins). No search names a repository with this very file. Older: `difftorule`, the same.
- Wrong, older: `supabase-best-practices` goes to Aston1690/supabase-postgres-best-practices (0 installs, 1 star), the only proved source found. The floor of 100 leaves it to a person, and with it `temporal-serverless` (18 installs, 33 stars), which was right. With the floor there is no error on all 202, for one question more in each set. This is a choice for the user.

## The ages
- **"Who had it first": the 8 and 13 errors.** Following moves alone mends 13 of the 21; leaving out forks and looking at their parent 5. The other three: modern-web-guidance (the folder's age mends it, the version's does not), academic-cv-builder (some hours), supabase-best-practices (author not found).
- **Confirmed by the log** (there within 3 days of the first commit): folders 142 of 153 of the right owners, versions 229 of 241. Of all 1449 proved sources only 763: copies carry the author's commits. 670 have commits older than their repository, and 116 of those are not marked as forks. So never go by commit dates.
- 36 of the 153 right folders had moved; 28 look younger by more than 3 days at their present path.

## What a stranger can still do
| the most installs and stars, in the log for | 31 days | 60 | 90 | 180 | 270 |
|---|---|---|---|---|---|
| proposed: of 197 with an honest source | 0 | 4 | 7 | 41 | 106 |
| simply the oldest | 0 | 4 | 6 | 36 | 79 |

The copy wins once it is older than the author's own folder, or within the 10%: at 60 days `ask-emil` and `embedded-agents-messages-api`. This assumes that he copied the folder early, with any version, and this version after its author.
- **The log can be deceived in one way.** For a time before the branch existed, `HEAD@{…}` answers with its oldest state. A new branch in an old repository therefore looks as old as the repository. Not in the figures above. Remedy: if the file is in the oldest state (`HEAD@{9999.days.ago}`), count from the day the branch was made (`/repos/{r}/activity?activity_type=branch_creation&ref=…`, one request). I used it with a login; whether it answers without one is not checked.
- An old repository with the skill in it can be bought; nothing here notices that.

## Requests a skill, without a login (calculated from the data, not run)
- Counted: histories 1.45 against 1.04 with N, and 0.24 to follow moves (the tree before the first commit; 17 skills of 120): **+0.65**. With the remedy for new branches 29 more requests in 27 skills: **+0.89** in all.
- Not counted: ages are compared for 57 of 120 skills. Ask all on the list for the file at the same moment, halve until one is left or 10% is reached: 5.2 questions on `raw.githubusercontent.com` for such a skill, 14 at most, **2.5 a skill** on average; more where a folder has several paths. The birthday from the search is the limit.

## Doubtful
- The list of two and the 10% were chosen on these same skills. 5% gives the same; 20% lets 2 prepared copies in; from 30% there are 2 more errors. The gain over N is 4 + 3 skills.
- Whose skill it is was decided by owner (`measure/truth.json`).
- Moves were followed for all, but the final repeat covered only the sources that can decide (owners, leaders, the oldest); among the rest some ages may be too low.
- An idea not tested: a source that got this version later than the file appeared on this machine cannot be where it came from. It would stop copies made after the installation, also for the 5.
