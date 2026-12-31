# How the source of an installed skill is found and chosen

For whoever changes the search, the choice or anything that they call. The names are those of the sh script; the twin has the same
parts. What the hosts can be asked and how they answer: `research.md`; how the program asks them: `hosts.md`.

The aim: where nothing written down says where a copy came from, name its author's repository by itself, or nobody. A stranger's
copy must never win: it would then replace the user's skill in silence. So whatever is in doubt goes to a person.

## Which copy

A skill may lie in several programs, and different ones under one name (`find_sources`). So the way below is gone for every copy that is no
version of a source found already, in the order of the folders, each text once.

- A source that is found is held against all copies (`judge`): what is from there needs no search of its own.
- What has no source cannot be updated anyway. So if all copies are from one source, or only one of them has any, nobody is asked, and
  another skill in the first folder does not hide the author's own in the second.
- Two sources or more: only one can be updated, and which is meant only a person can say (`conflict`). They are shown with the programs in
  which the copies of each lie (`lies_in`), not sorted by worth: here nobody is looking for the author of one skill. A source that is not
  certain counts as one too, for the same reason.
- What an installer has written down but never had this text is believed only if no other copy has a source.
- No answer about one of the copies is not a no: then nothing is chosen without a person.
- What the searches by name have said of the skill is asked for once for all its copies.
- `find_sources` is long on purpose: one thing from top to bottom. Split it when the search itself has to change, not before.

## The way

1. **What is written down** (`from_record`): the record of `npx skills` or `gh skill`, a clone's remote, if the copy is from there. The rest is
   `from_search`.
2. **Candidates** (`candidates`): the first five of the catalogue by installs, by stars and by the repository's birthday, the first
   five of each host's search, the links in SKILL.md, the repositories already read for another skill. By installs alone, five
   copies with bought installs would push the author out before any comparison; by stars or by birthday he was among the first five
   for all of 116 skills. The rest are asked only if none of these is proved, because the quick question has a limit too; of those
   that have the file, again the first five by each sign.
3. **The quick question** (`had_it`): "do you have this file?" The no is certain, the yes is not: GitHub answers yes for forks as
   well. So it only drops candidates.
4. **Reading ahead** (`read_ahead`): the first part of the history of all candidates at once, from addresses that are not counted
   among GitHub's 60 requests an hour. It only fills what `locate` and `proved` would read one by one; without it the result is the
   same, but slower and dearer. A repository may keep the skill in several folders, each with its own text: all folders of its
   name are looked at (`other_folders` does it for the unusual ones).
5. **Proof** (`sift`, `proved`): is this SKILL.md a version that the source ever had? Which SKILL.md of a repository is meant is said
   by `ranked` (`hosts.md`). What was read of a history stays (`$T/past.*`)
   and is read on from there (`further`). Before its first change in this folder the skill may have been in another one; that is followed only to a
   folder that had the same text, or that has no skill now (`given_up`). One that lives on beside it with another text is another skill,
   whatever its name: followed too, its copies would count as this one's, and `enable` would put this one over them. The price: if the author moves
   the skill and changes it in one commit, and leaves a SKILL.md in the old folder that only says so, the older copies are not known as this one's.
6. **The choice** (`choose`, `by_log`) among the proved ones.

## The rule

Chosen is the source that by the host's own log was the first to show this very version of SKILL.md, if its owner has the oldest folder
of the skill too, and has had it for 30 days. Else a person chooses.

- **Both signs are needed.** The first with this version may be a contributor whose change the author has merged later: the younger
  folder gives them away. The oldest folder may be one kept ready under a fitting name: it did not have this version first.
- **No copy can be earlier than the original in the host's log**, unless the author has made the repository or its main branch anew:
  then the log begins there. A main branch made anew is noticed (`young_branch`), and with older commits in it than the
  winner's a person chooses; a repository made anew is not noticed.
- **Installs and stars decide nothing**, not even between equals: they are bought. **Nor do the dates of commits**, which anyone writes at
  will and which copies carry along: they only say at what time to ask the log (`claims`), and the log's answer counts (`had_then`).
- **Of a version that has been replaced since**, the log is asked for a time while it was the present one. "This version or a later
  one" is not enough: it can be forged.
- **What SKILL.md links to does not decide**: the author may have another name now, and the old one be a stranger's, who may have kept a
  copy for months before taking it. But if somebody that it links to has published the skill too and the log names another
  owner, nobody is chosen. For that such a source stays among the proved ones whatever comes: young, a fork, or found under its
  present name as well. A fork that stays so is not chosen itself if its parent had the version and has removed it: then there is
  nothing to compare it with.
- **A fork on GitHub gives way to its parent** (`give_way`), also to one that has removed the skill, and to nobody else: an author may
  publish in a fork of somebody's collection. It costs a counted request, so only those forks are asked that would be chosen, that
  claim to be earlier than all others, or, when nobody would be chosen, that may be the reason.
- **No answer is not a no.** The author's bad minute would be a copy's chance. So whoever has the file, by the quick question, leaves the
  search only as `proved`, `similar`, `lost`, `unseen` (too many files) or silent (`hush` for one candidate, `mute` for a whole search,
  after which nobody can be chosen); what the log does not tell is `untold`. Dropping a candidate in any other way lets a copy win.
- **A silent one counts only if it could change the outcome** (`in_the_way`). It is passed over if its repository is younger than 30 days, for then it
  could not be chosen even if it answered, or if it was made after the winner had both this version and the folder. Any other keeps
  everybody from being chosen, and so does one whose birthday is not known, that SKILL.md links to, or that is a fork, because its
  parent may be the author. (GitLab does not say without a login that a repository is a fork: there the birthday alone decides.) Where nobody
  would be chosen anyway, every silent one counts: it may be the author.
- **The guards of that comparison.** The log tells the winner's moment only to within a day, so before giving up it is asked at the birthday of the
  oldest silent one (`was_before`). An hour is left between the two, because the log counts back from the moment it is asked, and the search
  takes its time: without it a copy that had the version some minutes after a silent author's repository was made could win. Once half an hour
  has gone by this machine's clock since the hosts' time was read (it may have slept), every silent one counts (`now_holds`).
- **What only GitLab's search has found is left out if GitLab refuses the quick question.** Taken knowingly: it refuses whole networks for
  hours, and few skills are there.

## Why this rule

202 cases, 120 skills as they are and 82 of them in an older version, gathered on 27 December 2026; in 197 an honest source is among the
found. Attacks were made up on them: a copy with the most installs and stars that has this version an hour after its author and the folder
for 180 days; a contributor who had this version a day before the author merged it, with a folder of 180 days (122 cases).

| Rule | right / wrong / to a person | a copy wins, of 197 | a contributor wins, of 122 |
|---|---|---|---|
| installs, then stars | 194 / 3 / 5 | 182 | 110 |
| the oldest folder by the dates of commits | 195 / 2 / 5 | 182 | |
| the best weighted sum of ages, stars and installs, of 1,771 tried | 196 / 1 / 5 | 37 | |
| the oldest folder by the log | 195 / 2 / 5 | 36 | 17 |
| the oldest version by the log | 195 / 2 / 5 | 0 | 110 |
| both by the log | 195 / 2 / 5 | 0 | 17 |

- The finished scripts, with all the rules above, on the same cases: 191 right, 2 wrong, 9 to a person.
- 196 is the most that any choice can reach: in the other six the right source is not among the found. Any weight on what can be bought lets
  copies in.
- On honest sources the two signs never named different owners (182 cases), so the second one costs no question more.
- Links add nothing: of 15 cases where one is a proved source, the log names the same one in 13, and in 2 nobody has had the skill for 30 days.
- Where the folder moved it has to be followed: at the present path only, the rule is wrong in 11.
- Forks were left out of the 202 cases: the numbers say nothing about them.

**What is left.** An author's own account, stolen or sold, is not noticed. The two wrong ones: a little-known repository that is the only
one found, and a collection that showed the file 18 hours before the one that the sample was taken from. A floor of installs or stars
against the first is not worth it: it would put every little-known author before a person.
