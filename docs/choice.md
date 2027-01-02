# How the source of an installed skill is found and chosen

For whoever changes the search, the choice or anything that they call. The names are those of the sh script; the twin has the same
parts. What the hosts can be asked and how they answer: `research.md`; how the program asks them: `hosts.md`.

The aim: where nothing written down says where a copy came from, name its author's repository by itself, or nobody. A stranger's
copy must never win: it would then replace the user's skill in silence. So whatever is in doubt goes to a person.

## Which copy

A skill may lie in several programs, and different ones under one name (`find_sources`). So the way below is gone for every copy that is no
version of a source found already, in the order of the folders, each text once. Before that, those that say by themselves where they are from (a
clone, a file with gh's lines) are asked whether that is so: a repository that one of them calls another one is chosen for none (`$T/others_known`).

- A source that is found is held against all copies (`judge`): what is from there needs no search of its own.
- What has no source cannot be updated anyway. So if all copies are from one source, or only one of them has any, nobody is asked, and
  another skill in the first folder does not hide the author's own in the second.
- Two sources or more: only one can be updated, and which is meant only a person can say (`conflict`). They are shown with the programs in
  which the copies of each lie (`lies_in`), not sorted by worth: here nobody is looking for the author of one skill. A source that is not
  certain counts as one too, for the same reason.
- What an installer has written down but never had this text is believed only if no other copy has a source.
- A SKILL.md without a text of its own (`textless`: empty, blanks, zero bytes, a head in which nothing but the name has a value) tells nothing, for
  many a repository has had such a one. It is not looked for, is no version of anything, and what is written down of it is said but not believed;
  the address is given only if the repository had the skill then.
  The answer names `install`. Of a clone git knows the text, so there that one counts. A skill made from a template has a text, and is looked for like any other.
- No answer about one of the copies is not a no: then nothing is chosen without a person.
- What the searches by name have said of the skill is asked for once for all its copies.
- `find_sources` is long on purpose: one thing from top to bottom. Split it when the search itself has to change, not before.

## The way

1. **What is written down** (`from_record`): the record of `npx skills` or `gh skill`, a clone's remote. The rest is `from_search`. What is written
   down is a name, and a name may have gone over to somebody else. So two things are asked:
   - **Had the repository of this name the skill then?** (`held_then`) It may not be younger than what is written down, and by its host's log the
     skill stood there when the copy was last fetched. The times (`noted_when`) are those of the installer's record, else of the copy's
     SKILL.md; for gh, which writes no date, of the earliest of the files that it has put there, for a person may have changed one since; for a clone
     that of the first line in its journal, or, where git has cleared that, of a file that git writes at the beginning only. An hour is left for this
     computer's clock. If not, the answer says so (`other_one`), and the search goes on as if nothing were written down, but this very repository
     is not chosen by it, nor for another copy: it has not become the author by standing there for long. What nobody can tell is no reason against it: a log that
     is silent about that time, a clone to which the person has given another remote since.
   - **Has it ever had this text?** (`proved`, and `other_folders`, for the skill may lie in several) gh changes the file, so its text is that
     of the tree that it has noted; that of a clone is what it has from its remote (`texts_noted`). If the author has rewritten the history since, the
     text that was cloned is not in it; then the log proves it, if the repository had just this text when it was cloned (`had_this`). If not, the copy
     was changed by hand or has got another name: it is only said where it is from, or asked about in the dialogue (result 5).
   - **For a clone nobody else is searched for** (`by_remote`): it can only be updated from its remote.
   - **Of a clone that git could not be kept from starting something in** nothing is asked (`may_ask`; `docs/folders.md`). Then what lies there counts:
     its SKILL.md as it is, and the files that git wrote when it was cloned. If that was from the main branch and nothing was pulled since, the log is asked
     about that day too; else the age of the repository alone decides. If all that fits, the skill is enabled from there, and the folder is left as it is.

   What this refuses though it is honest: a repository that was deleted and made anew, or whose main branch was, after the skill was installed.
   So is one that was begun on this computer and published later, once git has cleared the clone's journal.
   A person is asked then, once: `enable <address>` takes it. A clone whose remote is not
   public goes on to `enable_it`, which says so.
2. **Candidates** (`candidates`): the first five of the catalogue by installs, by stars and by the repository's birthday, the first
   five of GitHub's search and of GitLab's (that of Codeberg never answered), the links in SKILL.md, the repositories already read for another skill. By installs alone, five
   copies with bought installs would push the author out before any comparison; by stars or by birthday he was among the first five
   for all of 116 skills. The rest are asked only if none of these is proved, because the quick question has a limit too; of those
   that have the file, again the first five by each sign.
3. **The quick question** (`had_it`): "do you have this file?" The no is certain, the yes is not: GitHub answers yes for forks as
   well. So it only drops candidates.
4. **Reading ahead** (`read_ahead`): the first part of the history of all candidates at GitHub that are older than the wait, at once and from addresses
   that are not counted among its 60 requests an hour. It only fills what `locate` and `proved` would read one by one; without it the result is the
   same, but slower and dearer. A repository may keep the skill in several folders, each with its own text: all folders of its
   name are looked at (`other_folders` does it for the unusual ones).
5. **Proof** (`sift`, `proved`): is this SKILL.md a version that the source ever had? A repository younger than 30 days that SKILL.md links to, or that has the
   file now, stays among the proved ones without that question, for it cannot be chosen anyway. Which SKILL.md of a repository is meant is said
   by `ranked` (`hosts.md`). What was read of a history stays (`$T/past.*`)
   and is read on from there (`further`). Before its first change in this folder the skill may have been in another one; that is followed only to a
   folder that had the same text, or that has no skill now (`given_up`). One that lives on beside it with another text is another skill,
   whatever its name: followed too, its copies would count as this one's, and `enable` would put this one over them. The price: if the author moves
   the skill and changes it in one commit, and leaves a SKILL.md in the old folder that only says so, the older copies are not known as this one's.
6. **The choice** (`choose`, `by_log`) among the proved ones.

## The rule

Chosen is the source that by the host's own log was the first to show this very version of SKILL.md, if its owner has the oldest folder
of the skill too, and has had it for 30 days, and if nobody else speaks against it by the signs below. Else a person chooses, and is told why: each
place that gives up sets `doubt`, a whole sentence, for the dialogue and for the answer of a command alike.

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
  present name as well.
- **A fork on GitHub gives way to its parent** (`give_way`), and to nobody else: an author may publish in a fork of somebody's collection. It costs
  a counted request, so only those forks are asked that would be chosen, that claim to be earlier than all others, or, when nobody would be chosen,
  that may be the reason.
- **Who had this version before the winner and has no such skill any more** (`gone_before`) may be the author, who has removed it or moved it to
  another repository. Whether the winner is that author nobody can tell, so nobody is chosen, nor if the log does not say which of the two was
  first. Those that had the file by the quick question and are not proved are looked at, also if they have another skill of this name now: in the usual
  folders and those of the proved ones, which at GitHub is not counted, else by the list of files of the time when the winner got the version
  (`unusual_places`: three counted requests at most, forks last). A parent that has removed the skill is one of them. Whoever was made after the winner
  had this version is not asked. If more than three are left, nobody is chosen, unless the rest are forks: the quick question says yes for a fork if
  a relative has the file. It says so for a collection whose fork has it as well, but that cannot be told apart from one that had it; of 202 cases
  none was refused for this. Where nobody would be chosen anyway, whoever had it before all the proved ones is looked for too (`had_first`), only to be
  named, so without a counted question. The honest case it refuses: an author who has moved the skill to another owner's repository. Within one owner's
  it does not count.
- **The other files** (`other_files`): the rule goes by SKILL.md alone. So if the copy has another file that the winner has never had so (`what_it_has`
  finds that out), and that one of the other proved ones has just so, now or when it had this text, the copy is from there, and nobody is chosen. A file that none
  of them has is the person's own. Only then the lists of the others are asked for, of five at most. The honest case it refuses: somebody who has put one
  file of a fork into the author's copy.
- **No answer is not a no.** The author's bad minute would be a copy's chance. So whoever has the file, by the quick question, leaves the
  search only as `proved`, `similar`, `lost`, `unseen` (nobody can look into it) or silent (`hush` for one candidate, `mute` for a whole search,
  after which nobody can be chosen); what the log does not tell is `untold`. Dropping a candidate in any other way lets a copy win.
- **Nobody can look into it** (`unseen`): a repository with too many files, or one that keeps its files under SHA-256, which cannot be asked for a hash of
  ours, so not even whether it has the file is known. If it is 30 days old, its birthday is not known, or SKILL.md links to it, it may be the
  author's: nobody is chosen, and the answer names it with the reason. The honest cases it refuses: a repository under SHA-256 that only has a like
  name, or that SKILL.md links to for another reason, a tool for example.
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

- The finished scripts, with all the rules above, on the same cases (2 January 2027): 188 right, 2 wrong, 12 to a person; 5.2 counted questions for a
  skill. In three of the twelve the author would be right, but the copy has a file of another one of the proved.
- 196 is the most that any choice can reach: in the other six the right source is not among the found. Any weight on what can be bought lets
  copies in.
- On honest sources the two signs never named different owners (182 cases), so the second one costs no question more.
- Links add nothing: of 15 cases where one is a proved source, the log names the same one in 13, and in 2 nobody has had the skill for 30 days.
- Where the folder moved it has to be followed: at the present path only, the rule is wrong in 11.
- Forks were left out of the 202 cases: the numbers say nothing about them.

**What is left.** An author's own account, stolen or sold, is not noticed. The two wrong ones: a little-known repository that is the only
one found, and a collection that showed the file 18 hours before the one that the sample was taken from. A floor of installs or stars
against the first is not worth it: it would put every little-known author before a person.
