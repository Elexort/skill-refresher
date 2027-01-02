# How the hosts are asked

For whoever changes a question to GitHub, GitLab or Codeberg, the way a skill is found in its repository, or the wait. What the hosts
answer, what they count and where their limits are: `research.md`. How the source of an installed skill is found: `choice.md`. The names are
those of the sh script; the twin has the same parts. *Counted* are the questions to GitHub's API, 60 an hour for an internet address; git,
single files and feeds are not, but have limits of their own.

After a change run the parts of `tests/paths.py` on the wait and on hosts that do not answer (`testing.md`); they all use GitHub.

## A question

- **What differs between the three.** `api` and `raw` make the addresses, `understand` reads one that a person gives, `address` writes one
  for a person. The rest is in the functions that ask: `ask_git` with `refs` and `branch_or_tag`, `about`, `list`, `history`, `versions`, `logged`, `pushed`, `branch_born`,
  `touch_of`, `lain`, and in the search and the choice. Look for `$host` (`$X.host`) before you add a host: what names no host there is
  taken for Codeberg's kind (`api`, `raw`, the page sizes in `list` and `history`), and `address` for GitHub's. The links that a SKILL.md
  has (`candidates`) and the addresses that the dialogue takes name the three hosts themselves, and `shaped` the form of each answer. Every
  address begins with `WEB`, which the tests replace.
- **By number.** Once the repository's number is known, the API of GitHub and of GitLab is asked by it; Codeberg cannot be, so there the
  number is compared (`about`). So a renamed repository goes on, and one made anew under the old name is not taken for it. Git, single files
  and GitHub's feeds are asked by name everywhere: `about` has to come first, or the answer may be a stranger's. Only `learn` and `renew`
  begin without it: if the commit is the same as last time, or the folder's last one, there is nothing that a stranger could have changed.
- **One question or many** (`web`, `many`; `Send-One`, `Send-Many`). Half an answer counts as none: `many` deletes what broke off, and
  `unanswered` names whatever got neither 200 nor 404. Whoever calls `many` looks there. What got no answer, or 500 and more, is asked once
  more after two seconds, and then perhaps by a proxy (below). A refusal (403, 429) is not repeated. Only `run` begins the whole check anew,
  and only the search repeats a question by itself: where a person has asked for many skills (`patient`), it waits 61 seconds after a
  search has been refused, that of GitLab apart, and asks once more.
- **An answer with another thing than was asked for is no answer** (`shaped`; `Test-Shape`). A network that wants a login answers everything
  with its page, and code 200. So no 200 that is a web page counts, and each answer but a file has a form that is looked for in it: also where
  there is nothing to tell, for an empty list is a "no" only in the host's form. The code of such an answer is 001 (1 in the twin). A new
  kind of question gets its form there.
- **Why it did not do** (`why_not`). `web` and `many` set `limit`, until when a host refuses for too many questions, by `Retry-After` or
  `x-ratelimit-reset`, and clear `cannot`, a sentence for an answer that came and is of no use: a repository that keeps its files under SHA-256
  (`refs`), a file that is not what its checksum says (`ready`). Of many questions `limit` is that of the first refused one: if they went to several
  hosts, `first_bad` says which answer, and so which host, is to be told of. Whoever asks something between a failure and the sentence about it has
  to keep both (`prepare`). A file of more than 100 MB is no fault of the network: the version is refused (`ready`).
- **Compression.** What is asked for comes compressed where the host and curl can (`fetch`, `Send-Once`), but not a file that is to be
  installed, for the size of one that is too large is known before it comes only so, nor headers alone (`-I`): the size and the hash that
  they tell are of the file as it lies there.
- **A curl that cannot tell which of many broke off** (before 7.75) gets them one after another (`asked_for`), and a host that has let three in a
  row go unmet is not waited for with the rest of them. Before 7.83 it does not tell the headers of many either: then how long a host that
  refuses among many wants to be left alone is not known.
- **Where nothing comes directly** (`once_more`, `take_proxy`, `ask_shell`; the sh script only, for .NET goes by the settings of Windows). The daily start does
  not have the variables of the person's shell, so a proxy that only these name is unknown to it. Every command, but not `run`, notes in `.program/proxy` that the
  environment names one: the address, or `-` if it holds a name or a password, which is never written down there.
  - Only with such a note, and only if a question has twice got no answer at all, the person's shell is asked for the address of today, once in a start. If it
    names none, the noted one is taken. The question is then asked a third time, by the proxy, and if anything comes, all goes by it from there on, git too.
    If nothing comes, all goes directly again, until the next skill (`take_up`). Each attempt of `run` and each round of the dialogue begins anew with the direct way.
  - `fetch` and `from_remote` look at `$TOP/way.now` by themselves (`by_proxy`), so a new question to a host needs nothing for this. They give the address to curl
    and git as `all_proxy`, in the environment and not as an argument, for everybody can read those. Until the start ends it lies in `$TOP/proxy`, with its password if it has one, through the pauses of `run` too: in a folder that only the person can read,
    and the files of their shell have it too. `$TOP` is `$T` even where a part of the start has a `$T` of its own, as `aside`.
  - Where the environment itself names a proxy, curl goes by that one from the beginning, and nobody is asked. A proxy in `~/.curlrc` or in git's settings goes before ours.
  - The files that a shell begins with are anybody's code. So it runs in a session of its own, without a terminal and without our output, for at most `SHELL_TIME`
    seconds; then it ends, with all that it has started but for daemons that have made themselves independent. `SKILL_REFRESHER_ASKS` is set meanwhile: by it such
    a file can tell what is going on. Keep `-ilc` in one piece: a guard of computers looks for ` -i ` (`research.md`).
  - Each skill has a start of its own, so where nothing comes, as many shells as skills may begin at once at login.
- **Is there no such repository?** (`no_repository`). After too many questions GitHub answers 401 to every POST of git, for repositories
  that are there too. So a 401 or 404 to a POST counts only if a GET says the same; else it is a refusal, like 429.
- **One moment** (`moment`). The latest commit and the list of files come from different requests, and the author may push between them.
  Asked for one by one, a version could pass for as old as the commit before it. `moment` goes by the repository's name; `current` asks for
  the number first, and says if the repository is gone. `name_new` alone asks for the two one by one: `enable_it` asks anew for whatever it then goes by.
- **A list cut short** (`cut_short`). GitHub does not name all files of a very large repository. What it names is searched, the recorded
  folder is asked for by itself. That a file is missing from such a list does not mean that it is gone.
- **A folder that is not there.** GitHub and GitLab say 404, Codeberg 400. So a list of a folder with nothing in it is no answer. Codeberg takes a folder below the first level only with its
  slashes escaped (`%2F`). Of a file that has no commits its list of commits is no empty list but a 404 that names `FileCommitsCount`
  (`history`).
- Answers are kept in `$T` for the whole start, so that nothing is asked twice: a list of files may have tens of megabytes. Those of `HEAD`
  only while it is the same commit (`list`). A new kind of answer has to be added to what `run` throws away before each attempt.

## Is there anything new?

- **Has the folder changed?** (`touch_of`, the state's `touched`). In a busy collection there is a new commit every day, and to ask for the
  number and the list of each skill every time would cost two counted requests. So GitHub's feed is asked first, which is not counted: the
  last commit that touched the folder. Only the same entry as last time ends the check; anything else, no answer too, goes the long way. The
  feed is asked at the commit, not at the branch, so it cannot lag behind.
- **A skill that is gone** (`back`). The state's `gone` may be wrong, by a fault of the host's for a moment, and nothing would be looked at
  until the next push. So each day its SKILL.md is asked for, by its headers, which is not counted; no answer to that is no answer of the
  day. A repository that is gone costs one counted question a day (`about`).
- **Where is the skill now?** (`find_now`). For the daily check and for `install` (`deleted`) it alone says where the skill of a state is
  now, or why it is nowhere (`gone`). It asks by `current`, not by `moment`: the name may be somebody else's by now.
- **Which folder of a repository is the skill's?** (`ranked`). One ranking of all SKILL.md of a list answers it everywhere: the folder that
  is known already, the same file in a folder of the skill's name, the same file, a folder of its name, any other. For the root the
  repository's name counts. Of several that fit equally well
  - the search takes the one with the shorter path (`likeliest`);
  - an address given in the dialogue (`find_given`) does so too if the file is the same; else the folder at the address is taken, or the one
    that ever had this text, and if none did, a person has to give the address of one;
  - `moved` takes none.

  A folder of its name need not be the skill: many a repository keeps its skill at the root and in `.claude/skills/<skill>` how to work on it. So where
  the history of that folder lacks the copy's text, the others of the name and the root are asked for theirs (`other_folders`; `find_given`).
- **A skill that has moved** (`moved`). It is looked for in its repository, once for each new commit, by that ranking. If nothing fits, the
  name inside each SKILL.md is looked at (`inner_name`), in texts older than the wait only (`by_name`). Names are compared without regard to case.
  - In doubt it counts as removed: a wrong guess would put somebody else's skill over the user's copy. That it is the only skill there is
    never enough. One with another text that was there already beside ours is another skill: `newcomers` looks at the commit at which ours
    was last seen in its place, so every check moves `version_at` or `waiting_at` on.
  - For a skill that is not enabled yet the list before the commit that took it away is asked for. So the address of an old folder works
    too.
  - In the state's `path` and `there` empty means the root, never "not known".
  - What has only been moved has the same version, for the version is the hash of the list inside the folder. It does not wait.

## Since when has a version been there?

`lain` says it in whole days, for a new version, for enabling and for the program itself alike, and the state's `seen` is set back by so
many days. It goes by the host's own log only, day by day backwards (`before`, `was_there`). A day that the log does not tell ends the
count.

- One question for the whole wait would not do: a version that was withdrawn in between would pass.
- The log does not count when another branch has become the main one since the last look (the state's `main`): that branch may have had the
  version for long, and GitLab's log goes by the name of the branch.
- At GitHub the feed of the folder tells the days, uncounted. A merge brings in commits of any date, so for the earliest day the files
  themselves are looked at.
- A branch younger than the time asked for answers with its oldest state, so its age is asked too (`branch_born`). Codeberg does not tell
  the age: there a version that the branch has had since its oldest state has to wait in full.
- GitLab's log is its list of pushes (`pushed`).

## How long does it wait?

`WAIT` is the default, the state's `days` that of the skill. `wait_ends` is three hours short of whole days: with one check a day, a few
minutes earlier than the day before, a version would come a day late. What comes without a wait: `commands.md`, "The latest version comes at
once".
