# Brief: the third round of 0.6.0: the name at once, "all" without needless questions, what `install` replaces

The developer has seen the finished 0.6.0 and answered: the fifth to the seventh answer at the end of `work/second-version/menu/developer.md`. They try
the version only when this is in. You built the first two rounds; the branch is `dialogue`, `VERSION` stays 0.6.0 (it is not in `main` yet).
Keep your state in `state.md` and your report in `report.md` in this folder; `menu/screens.md` stays the place of the screens.

**As it stands since the developer's eleventh and twelfth answer (29 December).** Parts 1 and 2 are built and accepted; of part 4 what concerns ordinary folders. Parts 3 and 4 below are written anew and say what holds now:
part 3 is to be built, part 4 to be brought in line. Nothing is open any more.

## 1. The program is called by its name at once, wherever that can be had

One rule on all systems:

- **The terminal knows `~/.local/bin` already** (it is in PATH): the starter goes there, on Windows too. The name works at once, in windows that are open too.
- **It does not:** we make a folder known ourselves, and the name works in new windows. Windows: `.bin` in the user's PATH, as now. macOS and Linux:
  the link in `~/.local/bin`, as now, and a block in the shell's profile that puts this folder into PATH.

What has to hold:

- The full path that README and the skill for agents give stays right in every case. So on Windows `.bin` with its two starters is always made; only the entry in PATH is spared.
- A file of our name in `~/.local/bin` that is not ours is neither overwritten nor deleted: then it goes on as if the folder was not known, on macOS and Linux as today.
- On Windows the PATH that counts is the one in the registry, the user's and the machine's: a new window gets that. One that only this process has may come from a
  PowerShell profile, which cmd does not read. Mind variables in it, the case, a trailing backslash.
- On macOS and Linux it is the `$PATH` of this start. A program started from the desktop may have a shorter one than the terminal, so the block itself looks first
  whether the folder is in PATH, and does nothing then.
- The folder goes to the end of PATH, not to the front: an older copy of somebody else's tool in it must not begin to win over the one in use.
- Which file, by `$SHELL`: macOS zsh `${ZDOTDIR:-$HOME}/.zprofile`; Linux zsh `.zshrc` there; Linux bash `~/.bashrc`; macOS bash the first of `.bash_profile`, `.bash_login`, `.profile` that
  is there, else a new `.bash_profile` (made beside a `.profile` it would hide that one from bash); fish a file of our own, `conf.d/skill-refresher.fish` in its
  configuration folder; any other shell: nothing is edited, the full path is shown as today.
- The block stands between two marks, as Codex's installer does it (`# >>> Codex installer >>>`). The file may be a link into somebody's dotfiles, or read-only (Nix):
  write through the link, keep its mode; if it cannot be written, leave it. The last line may have no end of line.
- It is written only when the link is made for the first time, not at every `add`: whoever takes it out does not get it back.
- `uninstall` takes out exactly our block and leaves the rest byte for byte; a file that we made and that is empty then goes too; so do the starters in both places, if they are ours.
  `remove` and `remove-all` touch none of it.
- When the first skill has been turned on and this very window does not know the name, one line says so, in the dialogue and after `add`, `add-all`, `install`: "In a new terminal window
  this program is called by its name: skill-refresher". `how` goes on as it is: the name if this window knows it, else the full path.

Try it for real where the tests can: on macOS `zsh -lc 'command -v skill-refresher'`, on Linux `bash -ic`, on Windows through the registry's PATH. On this computer
nothing outside a made-up home and the tests' own registry key is touched: `~/.local/bin` is in the developer's real PATH.

## 2. "Choose all" does not ask about skills whose source is not known

For "Choose all" and for "turn on for all" of the long list:

- No question about one whose source was not found, or for which there are only similar ones. One line names them before the closing line, for instance: "It was not found where these come
  from, so they were left out: my-notes, unity-cli. To turn one on, choose it by its number." Those that cannot be kept up to date for another reason (installed from an ordinary
  website, gone from the repository) are said as `add-all` says it, without a question too.
- Still asked at the end: those that somebody has proved to have published while the author is not certain.
- Whoever has typed the numbers is asked as now.
- Before one is called not found, it is looked for once more in the repositories that were read after it: today it depends on the order (`tests/demo.py --first`,
  "Choose all": `frontend-design` lies in the repository of `pdf`). It costs no request. In `add-all` too, and for typed numbers before the question.

## 3. One rule for a folder under git, whatever command it is

The developer: «Установка или обновление работают одинаково: где откажет одна команда там откажет и другая и наоборот. … если есть собственные коммиты но незапушенных изменений нет то можно обновлять. Это единственное
ограничение». So for the daily run, `add`, "Choose all" and `install` alike:

- **A folder with `.git` in it is not touched while something in it is not pushed. Otherwise it is updated, or replaced, like any other.** The guess by the e-mail address (`own_work`, `Test-OwnWork`) goes with all its
  texts; "Choose all" and `add-all` take every clone. The question is asked anew at each update: what is not pushed today may be tomorrow.
- **Not pushed** is: an edit of a file that git knows; a commit that HEAD or a local branch has, but no remote branch and no tag; a stash. If git cannot be asked (it is not installed, or refuses the folder), it counts as not pushed.
  **New files do not count, those in `.gitignore` neither:** skills keep settings, logins and `.venv` there (`docs/research.md`), and updates would stop for just these. They stay where they are, and the version must not be written over one: then it is refused, as git does it today.
- `status`, `add` and `install` give the reason in plain words: there are changes in this folder that are not pushed, so it is left as it is.
- If nothing is unpushed, the update has to succeed, also when the author has rewritten the history. Tried: today such a clone stays behind for ever, and `status` says "there are changes of your own in it", which is not true.
- I asked git about 110 fresh clones of real repositories with skills on Windows, with `core.autocrlf=true`: none was called changed or not pushed. So the sign can be trusted, but for this:
  - **After an update by this program the clone counts as "1 commit not pushed"** (tried): `pull` fetches by address and commit, and the clone's own `origin/main` stays behind; the person's `git status` says "ahead 1" too. Bring the
    remote branch along, as `git pull` would. The commit in the state (`version_at`) counts as pushed in any case: an earlier version may have updated the clone.
  - A person may have pulled a newer version than the one that has waited. The clone never goes back, not after a rewritten history either.
  - `git status` writes into the index: `--no-optional-locks`, or it gets in the way of the person's own git.
  - A person's own `git fetch` after a rewritten history (you named it in `state.md`): what a remote branch has had before, by its own journal in the clone, counts as pushed too, if that takes a line or two.

**A file that comes with the skill and that the person has changed,** because the skill says so: a shipped `config.json` (7 of 2,252 skills have one). The developer: «давай обновлять только нужные файлы». So an *update* lets git try even if
something is not pushed (`merge --ff-only`): it brings the rest, leaves the person's file as it is, and is refused only where git refuses, that is, if the author has changed the same file. To *replace* the folder stays refused.

## 4. `install`: the address is the truth, it replaces without a question

«Предлагаю заменять без каких либо вопросов. Указана конкретная ссылка значит это источник истины»; «свои скиллы без гита не определить, их заменит, деваться некуда»; nothing is kept aside, no `.bak`: «это любой старый мусор
бы копило». In a terminal or not, with programs named or chosen from the list:

- **The skill is on from another source:** as built.
- **Another skill of the name in the folder of a program named:**
  - an ordinary folder is **replaced whole**: nothing of the former skill stays, nor what lay beside it. Tried: today a script of a fake stays in the folder, and an agent that looks through it may read or start it;
  - a clone in which all is pushed: what git knows goes, and `.git`; new files stay, they are nowhere else;
  - a link into a repository elsewhere: only the link goes and a folder comes in its place; what it led to is not touched. The link is no second restriction: who has linked a fake must get rid of it too.
- **A copy of this very skill,** older or edited, also one from the same source: as at an update, files that the skill does not know stay.
- **Left alone, and said:** a folder under git with something not pushed; one without a SKILL.md at its top (it may hold ten other skills: [so somebody lost them with `npx skills`](https://github.com/vercel-labs/skills/issues/1723)).
  The other programs named get the skill; only if it could be put nowhere, the exit code is 1.
- The former folder must not be half gone when the new one cannot come: rename it first, which on Windows fails at once if a program stands in it (tried; then nothing is changed there, and it is said), then place, then delete.
- **A program that reads the shared folder and has another skill of the name in a folder of its own** (`~/.codex/skills`), named or meant by `--all` and "Choose all": that copy gives way too, and the new skill comes into the shared folder
  only. No program chosen shows the former one, or the new one twice.
- **`add ADDRESS`: the address is the truth there too.** The developer: «предлагаю считать ссылку абсолютным источником истины. Если агент дал ссылку значит знает что делает, предлагаю только вернуть ответ что мол вот, кажется
  раньше был скилл из другого источника. Если агент все же ошибся заменит другим источником точно так же обратно».
  - It is `install ADDRESS` into the places where something of the name lies already, all of them; it makes no new ones. What is from there is kept up to date as now, the rest gives way by the very rules of `install`: git, links, new files, no SKILL.md, when
    the new one comes. One way through the code for both, and for the name they go by (finding 8 of the review), as far as nothing that has to wait is downloaded for it.
  - The refusal "none of the copies is from there" goes with its hint. In no folder at all: as now, `install` it.
  - **The answer says what was there before,** with `install` as well: from where, if that can be told without asking a host (the state, the record of `npx skills` or `gh skill`, the clone's remote), and the ready command that takes it back,
    `add` with the former address; else that it was another skill of the name, or one changed by hand.
  - **An address pasted in the dialogue** is the same: it is not asked about any more, and the result says what was there. A source that the program itself proposes and that is not proved is asked about as now.
  - `add NAME`, `add-all`, "Choose all" and the daily run have been given no address: another skill of the name is left alone and said, as now.
- **A link, with an address given:** a link that leads out of the known folders goes, and a folder comes in its place, also if it leads to the same skill in a bigger checkout: only so can it be kept up to date. If it leads to the root of a clone of the
  very repository, it stays, and git updates that clone. Without an address links into a checkout are left alone as now: people develop skills in this way and see their edits at once.

## 5. Small things from your report

- Windows: an entry of ours in PATH that the person has taken out does not come back with the next `add`, as on macOS and Linux.
- `add-all` names a folder that is left alone because another skill of the name lies there, as `add`, `install`, `status` and the dialogue do (tried with two skills called `demo`).
- `many_on` / `Enable-Many`, and `turn_on` / `Enable-Skill` if you pass through it: split them where it is cheap, in a commit of its own.

## Tricky places

- Part 4 changes the source of a skill that is on: a run by the scheduler may be going on at that moment (the lock), and what was cut short must be finished from the new source, not from the old one.
- Part 1 edits a file of the user's. A mistake there breaks their terminal: have the reviewer look at exactly this, and try the block in every shell that can be had.
- Both scripts are twins; `tests/names.py` watches names in both.
- The rule that is new in `CLAUDE.md`: no narrow sign by which the program decides something by itself without the developer's word. If you need one, ask.

## Checks and documents

- While you work, only the scenarios concerned. The whole suite here, in WSL and on GitHub once, when all is in; a macOS 15 job without a machine: `gh run rerun <run> --failed`.
- A reviewer of its own (Opus) for parts 1, 3 and 4, as in the earlier rounds. For 3 and 4: is there a way in which something that is not pushed gets lost, or a way in which a folder with nothing unpushed is refused?
- Yours: README, the skill for agents, `CHANGELOG.md`, `docs/testing.md`, `design.md` where it says otherwise now. Mine: `ARCHITECTURE.md`, `docs/choice.md`, `ROADMAP.md`, `STATE.md`,
  `CLAUDE.md`, the Russian texts: give me lines for them in the report.
- Commit by name, push `dialogue`, nothing into `main`.

## 6. What follows from the chains of events

The numbers are those of `../paths/findings.md`. Decided by the lead, 29 December, but for the last point, which the developer is asked about.

- **9, and what is left of 4: commits of the person's that the source does not have.** An update is refused where git refuses, and `merge --ff-only` refuses here, wherever else the commit has been pushed. Whoever keeps a variant of their own in a fork would else find it gone from the folder, and again after
  every checkout. So without an address (the daily run, `add NAME`, `add-all`, "Choose all") such a clone is left alone and said, never "up to date": there are commits of yours in it that GitHub: maker/demo does not have. With an address, and all of it pushed somewhere, git brings the folder to
  the author's version: it stays a clone. A clone one of whose remotes is the source is the source's clone, whatever is committed on top: not "another skill of the same name", and `.git` does not go.
- **11: after a rewritten history** only such a commit stops an update. An edit that the version does not touch, a stash, another branch do not: git carries them or does not touch them (tried with git 2.47: `reset --keep` and `checkout -B` alike). The sentence in README on this goes.
- **12: say what helps.** "It will be tried again by itself" only where trying again can help: the network, a file in use. Where only the person can do something (an edited file that the version changes too, commits of their own, an unfinished merge, a lock, a file in the way) say what, in half a sentence.
- **13, the rest:** where you do not know what was in git's way, give git's own words, do not guess.
- **14:** no date that has passed in `status`; "last checked" also after an `add` that was refused; the same exit code from `add` and `install` for the same refusal.
- **5: superfluous files.** What an older version had and the newest has not goes also if the version of the copy is not known, because SKILL.md was edited or the history rewritten: take the version whose SKILL.md is most like it (the texts come from `raw`, which is not counted), and its list. What still
  cannot be told from a file of the person's own is named once, in the answer to `add` or `install`: not in this version, delete it if you have not put it there. If this takes more than some thirty lines in a script, tell me first.
- **16:** if it takes a line or two, else leave it and say so.
- **15:** stays as it is: a clone may stand on another branch of the author's on purpose. `review-2.md` 8: a commit that only a local tag has does not count as pushed when a folder is *replaced*, as you recommend. `review-2.md` 12, `review-3.md` 6 and 9: as you recommend.

**Added after your report of fae21c7,** which is accepted but for these:
- **A key is lost with an edited copy of an old version.** Seen by the lead on 351294e: versions 1 to 3, eight of twelve lines of SKILL.md differ from one to the next; in an ordinary folder lies version 1 with one line of the person's in SKILL.md and a `.env` beside it. `add ADDRESS` and `install ADDRESS universal`: "another skill of the
  same name, or one changed by hand", the folder is replaced as a whole and `.env` is gone; without the added line it stays. The folder is held against the newest SKILL.md alone (`alike`). README: "A copy of this very skill, older or changed by hand, is updated: files that the skill does not have stay." So before a
  folder gives way as another skill, hold it against the older versions too, as `likely_files` does by now: if it is more than half like one of them, it is an edited copy and goes on as at an update. If the host gives no answer there, nothing gives way ("no answer is not a no").
- **`review-4.md` 3: yes, as you and the reviewer recommend.** The source's is what its main branch has or had, and what this program has brought. All else is left alone without an address and said; the words must fit the author's own `beta` branch too, not only "commits of yours". Where the main branch had another name when the clone was made
  (`refs/remotes/R/HEAD`), that one counts as well. Make the four questions of `review-4.md` 13 one function while you are there.
- `status` shows "the last update: …compare…" for a version that no folder has got yet: say there that it is the new one, or leave the line out.

**1, 6, 7, 10, an ordinary folder: what is to happen is agreed with the developer (their fourteenth answer, «Да, на счет обновления файлов»). The mechanism is approved too, three checksums: what was installed, what lies there, what the author has now («Да, ок»).** The same rule as under git, file by file, held against the version that this very folder had before, its base:

| The new version | The base | In the folder | What is done |
|---|---|---|---|
| has the file | | it is missing | it is brought |
| has it, unchanged | had it | edited | the edit stays; also where nothing new has come: `add` once more, off and on, a copied folder, the daily run |
| has it, changed | had it | edited | the author's takes its place: updates never stop in an ordinary folder |
| has it | did not have it | the person's own file of that name | theirs stays, whatever the author does with it later; the state remembers it until it is gone or the same as the author's; the rest of the version comes |
| does not have it | had it | untouched, or edited | it goes, or it stays |
| does not have it | did not have it | anything | stays |

- If the base is not known (no version of the history, and none that is like it), the files of the version go in as now, and nothing is taken for the person's.
- `install ADDRESS`, in the places named, brings all files of the skill to what the author has and names those it has replaced; files of the person's own stay. This is how to repair one.
- `status` names, without asking a host, the files that differ from the version in a folder kept up to date, edited or the person's own, and says that `install` with the address brings the author's: whether a file was edited or damaged nobody can tell.
- Easy to get wrong: the base belongs to one folder. `old` mixes the files of several versions: one folder has version 1, another version 2, and the file was changed between the two. And it has to survive a break: the new version stands in the state before the first file is replaced; SKILL.md comes last, but it may be edited
  itself. After a break the author's file must not pass for the person's, nor theirs for the author's.
- Easy to get wrong, and the worst of all: **the first time the base is only guessed.** Where the state has the version of a folder, its list is exact. A copy that somebody else has installed is known by its SKILL.md alone, and the history found for it holds only the commits that changed SKILL.md: so `hit` is the first of all versions with this text.
  Authors change scripts without touching SKILL.md. Say version 2 adds `x.sh`, version 3 changes it together with SKILL.md; a copy of version 2, never edited, is turned on: held against version 1 its `x.sh` would pass for a file of the person's own and stay old for ever, beside the new SKILL.md. Today everything is written over, so this fault would be new.
  What has to hold: **a copy of any version that the author ever had, unedited, becomes exactly the new version; an edit made before the first `add` stays.** So before a file in such a folder counts as edited or as the person's own, see whether the author ever had it like that: among the versions with this SKILL.md take the one that has the most files in
  common with the folder, or go through the history of that very file (GitHub's feed and `raw` are not counted; the machinery of `proved` does it for SKILL.md). What still waits is not downloaded for this either. No answer from the host: nothing is replaced there today. Mind the 60 requests an hour, and tell me what it costs.
- README ("damaged ones are repaired, edits made by hand are overwritten", "A file that comes with the skill is replaced by the new one even if you have edited it"), the skill for agents, CHANGELOG.

**Big files.** The developer's example: weights of 10 GB that the author has not changed must not be downloaded again. File by file it is so already. But:
- `Get-Blob` in the .ps1 joins two arrays with `+`: 50 MB take 10 s and 2.3 GB of memory (measured by the lead), and from 2 GB on `ReadAllBytes` fails. Read in pieces instead (`TransformBlock`: 50 MB in 0.13 s, the same hash), `Get-Hashes` too. The sh is fast enough: 1 GB in 0.8 s.
- A file kept by Git LFS: the list has the small pointer, the folder may have the real file. Today such a version is refused as a whole, because the file differs. By the table it counts as edited: as long as the pointer stays the same, the version comes and the file stays. If the pointer changes, refused as now, with the reason. A scenario for each.

**An empty file, or one of nothing but zero bytes, where the author's is not such,** counts as missing and is brought again (the developer: «считать испорченным только если он при этом на сервере не такой. Согласен»): this is what a sudden power-off leaves. "The author's" is the one of the base and of the new version alike: a file that the author
ships empty is no damage.

**17 and 18, from the second part of the chains** (`../paths/findings.md`), after everything above:
- **17:** `remove`, `remove-all` and `uninstall` first finish what was broken off, without asking a host: before the first file is moved all of them lie in the working folder, and their hashes say where each belongs. If it was broken off before that, the old version is still whole: only the working folder goes. Where the skill was only being
  installed and cannot be finished, what the program has put there goes again, and nothing of the person's. The answer is true in each case. If this takes more than some thirty lines in a script, tell me first.
- **18:** whatever moment `remove` is killed at, the next command still knows of the task and of a folder put aside. If another order of the steps does it (the task before the state), do it; if there is a reason against, leave it and write the reason beside the code.

**20, 21 and 22, from the second part of the chains:**
- **20, a loss:** before a clone is replaced, tags made here count as branches do. A tag of the author's may stand on a commit that no remote branch has (a release branch that is gone), so only for such tags ask the clone's own remote (`git ls-remote --tags`), without a prompt or a window for a login; no answer counts as not pushed.
- **22:** an agreement that a folder may give way holds for the source it was given for: with another source it is gone. A clone goes back to its own source as a clone.
- **21:** the answer says what is there: only the person's files, not the former skill, and nothing about a version that will not come there.

**Decided on 30 December, on your two questions and findings 23 to 34:**
- **32, `review-6.md` 9: your b).** A version is found only if something fits: if SKILL.md is only like it, and the folder has other files of the skill, and none of them is as any version ever had it, the version counts as unknown, the author's files go in and are named. A skill of SKILL.md alone, and a copy with one file that fits, stay as in your a).
  The answer must not say "was another skill" of a copy that stays, nor "the latest version is installed" where files are not the author's.
- **`review-6.md` 5: no limit, ask for the size first.** GitHub's `raw` answers a HEAD with the true size, uncounted, if no compression is asked for (tried with curl and with `HttpWebRequest`, a text and a font). Only a version of the same size as the file here, as it lies or without its CRs, can be the one. Whether it is, its hash says: download it if it is small, else ask for the list of that one
  commit, one counted request. The other two hosts tell the hash in the header already.
- **25:** where the folder was kept up to date by this program from the former source, its list is known: only the files of that version go, the person's own stay and are named, as in a clone. So going back and forth between two sources costs no login. A folder of which nothing is known is replaced as a whole, as decided.
- **28:** whatever is going to give way later is named at once, in the words `add ADDRESS` has for it: what lies there stays until then, and can be moved away.
- **31:** the last word of the person holds. `add` and `install` too finish or put back what was broken off before they do what is asked, as `remove` does by 17.
- **33:** the mark "the person's own" goes with the file; the daily run brings the author's then.
- **29, 30, 34:** as the findings say. **23:** leave the command out where it would lead to the address just given. **24:** if it takes a line or two.
- **26, 27:** stay as they are.

**35 and 37, both to be mended before the trial:**
- **35, a loss:** an agreement is for what lay there when it was given. After a break look before going on: if SKILL.md is there and is none of the versions that this program was putting there, somebody has put another skill in that place since. It is left alone and named, by the next run, by `install` and by `add`; what was put aside goes as agreed, but for new files of a
  clone, which are named.
- **37, half one skill and half the other:** what the finishing has just put there belongs to the former source, SKILL.md too, and goes with it when the person goes back. In the end each folder holds one skill whole, or what was there before, whatever the place of the break and whichever way the person goes afterwards.

From here on only a loss, a folder left half done or a promise of README that is broken is mended before the developer's trial; whatever else is found is named, for `ROADMAP.md`.

**Decided on 30 December, on `paths/second-look.md`** (a reader who had not seen the program held all 643 rows of `table.md` against README). None of these needs a break; they come in before your last whole suite:
1. **`install --all` and "Choose all" mean every program, also one that reads the shared folder and has the skill in a folder of its own** (`~/.codex/skills`). There the outcome and the words are those of the same program named by itself. Today (tried on 37f2bc6): a copy of this very skill with a line added in SKILL.md stays old and is called "another skill of the same name or one changed by hand"
   (row 75), though a wholly different skill in the same place goes; a clone of a fork stays with its commit, and nothing is said (201); a link is followed and what lies behind it is changed, instead of the link giving way (79); the answer does not name the program whose own copy was updated (73, 74, 197, 199, 202). It is `[ $has = all ] ||` in `survey`, as far as I see.
   A folder without SKILL.md, a file or a dead link there is named as "left alone", as it is anywhere else (47, 51, 77, 78).
2. **Of what was only a link the answer says just that**, not also "What was there before was another skill of the same name, or one changed by hand" (53, 54, 96, 98, 112, 113, 122).
3. **Why a folder under git is left alone:** first whose it is. Without an address another skill's clone or the person's own repository would never give way, so "push them or take them back" helps nothing (177, 178, 180): the plain sentence. And "…, and the version comes" is untrue where a command was refused (241, 276): say what to do "first", which is true in both cases.
4. **Another repository under the same name** (367 to 377): the number tells. `add NAME`, instead of "there is no public repository X": the one that the skill is from is gone, and one that has the name now is another. `add ADDRESS`, where the former source had the same name and another number: the answer says that this is another repository than until now and that the former one is gone. Words only; the
   address goes on being the truth.
5. **README.** "anything else that the version does not have stays, and is named once in the answer": the program names it only where it is not certain whether it is the person's or left over from an older version; that is better, so mend the sentence. "When it updates": the days are counted from the check that first saw the version.

If one of 1 to 4 turns out to need more than some twenty lines a script, leave it out and tell me. The rest of that list goes to `ROADMAP.md`; I write it there.

**Findings 43 to 47, from random orders of commands** (`tests/paths.py --random`; I ran 43, 44 and 46 again on c261585, they hold). **The last batch: after it the scripts are frozen for the developer's trial;** only a loss that needs no break would still open them.
- **43, to be mended:** no break is needed. A skill kept up to date through a link (`~/.agents/skills/demo` leads to a folder outside) gets another source by `install … claude-code`: the files behind the link are deleted and the other skill's written there. README: "If there is only a link to a folder elsewhere, the link goes, and what it leads to is not touched". `add` with an address does it so; `install`
  has to come out the same in every folder that the skill was in, whichever programs are named.
- **46, if it is a few lines:** the first `install` is killed in the middle, then `add NAME`: "is in no folder of a known program. Nothing was changed", and `status`: "it is in no folder now; after a month this turns itself off", though the folder is half done. By 31 it finishes, or puts back, first. The next day's run does put it right, so it is not worth more than that.
- **44, if it is a few lines:** an edit made after `install` was killed is written over the next day and nobody says so. The safe side is enough: what the next run finds edited stays and `status` names it with the command for the author's; whoever wanted the author's repeats `install`. If the wish has to hold for a copy that waits for its version, leave that as it is.
- **45 and 47:** `ROADMAP.md`.

**Decided on 30 December: when a version counts as found. The last change before the trial** (the developer: «Берём правило», to «версия найдена, если подошла хотя бы половина файлов, а файлы меньше 20 байт не считаем?»). It takes the place of "one file that fits" in 32 above:
- Where SKILL.md does not tell it by itself (it is only like that of a version, or it is damaged and the other files have to tell), the version is found if **at least half** of the other files are as some version ever had them. Else it is unknown: the author's files go in and are named, as now.
- Counted is each file once, not each of its hashes, that the folder has under a name of the skill. Not counted: SKILL.md, the person's own files, a damaged file, and a file of **less than 20 bytes** as it lies here: an empty one or a flag is the same in every version and proves nothing. (A licence proves nothing either, but no list of names is made for that; it is one of several, hence "half".)
- If nothing is left to count, a SKILL.md that is like one decides by itself, as for a skill of SKILL.md alone; a damaged one cannot, so the version is unknown.
- The number is one constant in each script, with the reason beside it.
- README, "Where it installs a new skill, and what an address replaces": the sentence "If then none of the files in your copy is as in any version …".
- Most contents in `tests/test.py` are shorter than 20 bytes: with them nothing would be counted. `a_version_that_is_not_found` gets longer ones and these cases: a licence and an empty file fit and two scripts do not (the author's come, all are named); the licence and one script fit (the other script stays as an edit); nothing but tiny files beside SKILL.md (the edits stay).
- Your reviewer looks at this one change. Then the scenarios concerned on both systems here and the whole suite on GitHub's four machines, and the report. No round after that: what else turns up is named.
