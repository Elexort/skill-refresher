# Which source to take

**Proposed: of the proved sources take the one that was the first to show this very version of SKILL.md, if its owner has the oldest folder of the skill too, both by the host's own log, and has had it for 30 days; else ask a person.**
What the skill itself links to does not decide, but if that is another proved source than the log names, a person is asked: the name in a link may be a stranger's by now, who may have kept a copy for months before taking the name. On the 15 cases with such a source the log names the same one, or nobody where nobody has had the skill for 30 days (one skill, in its present and its older version). The table below was made with a link taken at any age; as it is now, the finished scripts are right in 191, wrong in 2 and ask a person in 9. A fork gives way to its parent. Installs and stars play no part. It asks no more than the rule of installs and takes no copy where the author is among the found, however many there are, however old, whatever was bought for them.

202 cases: 120 skills as they are and 82 in an older version; in 197 an honest source is among the found. Gathered on 27 December 2026. `measure/choose.py`: rules of steps; `formula.py`: weighted sums and the proposed rule; `live.py`: the same without a login. Data in `local/measure/`.

| Rule (link first, forks left out) | right / wrong / person, of 202 | a copy wins, of 197: 31 / 180 / 365 days | three copies at once: 31 / 180 | a contributor wins, of 122: 60 / 180 |
|---|---|---|---|---|
| installs, then stars (the present program, forks not left out: 192 / 5 / 5) | 194 / 3 / 5 | 182 / 182 / 182 | 182 / 182 | 110 / 110 |
| one source leads by installs and by stars ("N") | 189 / 1 / 12 | 182 / 182 / 182 | 182 / 182 | |
| oldest folder by the dates of commits | 195 / 2 / 5 | 182 / 182 / 182 | 182 / 182 | |
| weighted sum: folder 1, stars 0.9, installs 0.8 | 195 / 2 / 5 | 182 / 182 / 182 | | |
| the best weighted sum: folder 0.8, version 0.15, installs 0.05 | 196 / 1 / 5 | 0 / 37 / 161 | | |
| two most installed and most starred, within 10% of the oldest folder the most installed (the "hybrid") | 196 / 1 / 5 | 0 / 41 / 162 | 182 / 182 | 20 / 37 |
| oldest folder by the log | 195 / 2 / 5 | 0 / 36 / 147 | 0 / 36 | 2 / 17 |
| oldest version by the log | 195 / 2 / 5 | 0 / 0 / 0 | 0 / 0 | 110 / 110 |
| **both the version and the folder (proposed)** | **195 / 2 / 5** | **0 / 0 / 0** | **0 / 0** | **2 / 17** |

A copy: a stranger's repository with the most installs and stars, this version an hour after its author, the folder so many days in the log. A contributor: he had this version a day before the author took it over from him; 122 cases where the version is not the author's first.

## Why both signs
- **The first with the version:** a copy is always later than its original, unless the author has made the repository or its main branch anew: the log begins there. But a contributor whose change the author has merged had that version first.
- **The oldest folder:** a contributor's copy is younger. But a folder of a fitting name can be kept ready before the author has his.
- On honest sources the two never named different owners (182 cases with no link inside), so together they cost no question more. To get in, a stranger must have had a folder of this name before the author and have his change merged: the 2 and 17 of the table.

## The weighted sum
1,771 sets of weights for the ages of the folder and of the version, the stars and the installs, as shares of the largest and as logarithms. The most right is 196, by 349 and 134 sets: in the other six cases the right source is not among the found, so no choice can do better, whatever is added to the sum. Weights chosen on four fifths of the skills were right in 95.8% of the rest; the rule without weights is in 96.5%. Any weight on what can be bought lets copies in; the set that lets in the fewest has all its weight on the version.

## What is left
- **To a person:** `difftorule` (sickn33; also its older version), `phantombuster-automation` (ComposioHQ), `posthog` and `supabase-best-practices` (openai/plugins). No search names a repository with this very file; all are in big collections. A stranger's copy, had it been 30 days old, would have been taken there.
- **Wrong:** an older `supabase-best-practices` goes to Aston1690/supabase-postgres-best-practices (0 installs, 1 star), the only one found. A floor of 100 installs or stars would leave it to a person, and with it `temporal-serverless` (18 installs, 33 stars), which is right. Not proposed: it asks about every little-known author.
- **Disputable:** an older `academic-cv-builder` goes to m0k0ut/resume-skills, which showed this file 18 hours before davila7/claude-code-templates, where the sample was taken. Both have the skill from Paramchoudhary/ResumeSkills, which never had this version.
- An author's own account, stolen or sold: nothing here notices that.

## How to ask the log
- The dates of commits say where to look, the log whether it is true: ask all at a day after the oldest claim, then halve that day among those who had it. If none had it, go on to the next claim.
- Before its birthday a repository answers with its first state: take the birthday (from the search) as the limit, or every young copy looks ancient.
- Of a version that has been replaced ask while it was the present one, between its commit and the next; "this or a later one" can be forged.
- A branch younger than its repository answers with its first state too: if the winner's file is in it (`HEAD@{9999.days.ago}`), count from the day the branch was made (`/repos/{r}/activity?activity_type=branch_creation&ref=…`; answers without a login).
- Follow the folder where it moved: at the present path only, the version rule is right in 184, wrong in 11, asks in 7. 36 of the 153 right folders had moved.
- GitLab has the same in its list of pushes (`docs/research.md`).
- **Tried without a login:** 55 cases with two sources or more, folders not moved: 706 questions to `raw.githubusercontent.com` in 33 seconds, none refused. Both signs named one owner in all 55, the author in 54; the other is the disputable one.

## The price, a skill (calculated)
- Not counted in the 60 an hour: 5.4 questions for the version and 5.2 for the folder on average; 98 of the 202 cases have a choice at all, there 5 and 5, at most 78 and 78.
- Counted: a source can be older through a move only if its repository is older than the first one's folder: 1.4 such on average, at most 22; 0.24 for new branches; the histories. To be measured in the program.

## Who is asked at all
The first five by installs will not do: five copies with bought installs push the author out before any comparison. He is among the first five by stars in 116, by the repository's birthday in 115, by installs in 114 of the 116 skills where he is found at all; by stars or by birthday in all 116. Repositories a skill: median 6, at most 77.

## The ages
- Of all 1,449 proved sources only 763 are confirmed by the log within 3 days of their first commit; of the right owners' folders 142 of 153, versions 229 of 241. Copies carry the author's commits: 670 have commits older than their repository, and 116 of those are not marked as forks.
- 28 of the 153 right folders look younger by more than 3 days at their present path.

## Doubtful
- Forks were left out of the 202 cases: the numbers say nothing about them.
- Whose skill it is was decided by owner (`measure/truth.json`).
- Moves were followed for all, but the final repeat covered only the sources that can decide (owners, leaders, the oldest); among the rest some ages may be too low.
- The log was asked to within three hours, so the order of two that got a version closer together is not known.
