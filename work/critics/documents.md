# Critic D: the documents for models

## In short

Looked at `CLAUDE.md`, `ARCHITECTURE.md` and `docs/*.md` of 0.8.1 against both scripts and the tests, had three fresh Sonnet agents plan a change each, and measured what is too much or missing.
Means: reading (sh whole, ps1 in the places concerned), two small runs in made-up homes (Windows, WSL).
The documents hold well: no name of a function, constant, key, option or test in them is stale, and all three planners found the right places.
The faults are sentences that say more than the code does ("always", "every", "never"), one vital rule in the wrong document, and a few things that stand nowhere.
No finding of weight 1.

## Findings

**D-1 (2) The rule that keeps a broken version from reaching everybody stands only in the document about installation.**
*How*: `docs/program.md`, "When a bad version is in `main`", last words: "no script goes into `main` before `the_program_itself` in tests/test.py has passed on all three systems". `CLAUDE.md` says only "After a push look at the result of the tests on the three systems". *Came*: whoever changes the search, a host or the folders is not sent to `program.md` (the map sends there for "how the program itself is installed, called by its name, started and scheduled"), and what they read lets them push to `main` first and look afterwards. *Should*: the rule is where every session reads it; `.github/workflows/test.yml` runs on a push to any branch, so it can be kept. *Both scripts?* Yes. *What to do*: one line in `CLAUDE.md` (the developer's word is needed for a rule there): a script goes into `main` after the tests have passed on the three systems on a branch. A line.

**D-2 (2) "What was broken off is finished, never taken back" is not so for a clone.**
*How*: `ARCHITECTURE.md`, "What is done to a skill's folder"; sh `go_on_all` calls `mend` for a folder with `.git`, and `mend` puts the files of a broken-off update back to `HEAD`. *Came*: `docs/folders.md` says both: "It never goes back, but for a folder that cannot be moved: what was begun is finished", and under "Clones": "`mend` takes such an update back". *Should*: one true sentence in each place. *Both scripts?* By reading, both. *Where*: sh `go_on_all`, `mend`; their twins. *What to do*: "… finished; only a clone's broken-off update is taken back by git and made anew", and the same exception in `folders.md`. Two lines.

**D-3 (2) `hosts.md` says that no caller repeats a question and that a refusal is not repeated; the search does both.**
*How*: `docs/hosts.md`, "One question or many"; sh `candidates`: on 403/429 with `patient` (`enable --all`, several skills in the dialogue) it sleeps 61 s and asks the searches again, and later the question about stars. *Should*: the sentence names the exception. *Both scripts?* By reading, both (`Get-Candidates`, `$G.Patient`). *What to do*: half a line.

**D-4 (3) `ARCHITECTURE.md` says one place makes the closing sentences "for every command and for the dialogue"; `disable`, `uninstall`, `status` and the ends of `enable --all` make their own.**
*How*: sh `disable_one`, `disable_all`, `disable_many`, `uninstall`, `status`, `enable_all`: each has its own `say`; `what_happened`/`tell_it` serve enabling and installing (`commands.md`, "The answer", says so rightly: "for one skill and for many"). No document says where the other sentences are. The planner of "hold" stumbled on it. *Both scripts?* Yes. *What to do*: "… of enabling and installing; `disable`, `uninstall` and `status` say their own". A line.

**D-5 (3) `ARCHITECTURE.md` says the comment above `load` says what each key of a state means; eleven keys are not in it.**
*How*: sh, the comment above `load`, against `KEYS`: nothing on `host`, `repo`, `id`, `days`, `task`, `head`, `refused`, `gone`, `missing`, `error`, `checked` (and `changed` is a pair of commits, which its name hides). Two planners stumbled. *Both scripts?* Yes, the same gap. *What to do*: a line in the comment for each. A few lines.

**D-6 (3) That a run disables a skill's updates by itself stands in no document for models.**
*How*: sh `run`: after `MONTH` with the skill in no folder, `state` becomes `leaving` and the task goes. README promises it ("after a month"); `ARCHITECTURE.md` "A run", `folders.md` and `program.md` are silent, and "A run" also leaves out that it makes the task anew when `TASK` has changed (that one is in `program.md`). *Should*: whoever changes `run`, `look` or `missing` learns it without reading the code. *Both scripts?* Yes (`Invoke-Run`). *What to do*: a step in "A run". Two lines.

**D-7 (3) "Whoever takes it out does not get it back" is half true: starters and PATH entry that were removed come back with the next `enable`.**
*How*: `docs/program.md`, "Called by its name": "set up once, when the first skill is enabled, so that …". In a made-up home: `enable` one skill; delete `.bin\skill-refresher` and `.cmd` and the PATH value (the tests' key); `enable` another skill. *Came*: both starters and `%USERPROFILE%\.skill-refresher\.bin` in PATH again; the answer says "that folder … was added to the PATH variable". (With only the PATH entry removed, by reading, it stays out.) *Should*: what the document says, and what the comments of `Set-InPlace` and `Update-Starters` say; or the document says what happens. *Both scripts?* Tried on Windows; sh `in_place` makes a missing link anew at every `enable` too, by reading. *Where*: `in_place` / `Set-InPlace`, called from `enable_it` every time. *What to do*: either call it for the first skill only (a line in each script) or change the sentence.

**D-8 (3) One global, `held`, is both the Ctrl+C counter and a result of the search, and "Easy to break" does not speak of such names.**
*How*: sh `hold`/`release` count in `held`; `first_of` sets `held` to the number of a candidate. In a copy, with `echo "$held"` added to `release`, `enable` of a skill that two repositories have: *Came*: `release` printed `held=3` and later `held=2`; it restores `trap 'exit 1'` only at 0. *Should*: 0. *Effect, small*: that process keeps HUP, INT and TERM ignored from there on; `enable_it` runs in a process of its own with little left to do, and Ctrl+C during `enable --all`'s search for the next skill did end it (tried). In the dialogue, `disable` after a search calls `hold` in the same process (by reading, not tried). *Both scripts?* sh only; the twin's counter is `$G.Held`. *Where*: `hold`, `release`, `first_of`. Also: `load` makes every state key a global by `eval`, so a new key must not have the name of any global; and `tests/names.py` looks only at one-letter names, though the rule says "a longer one". *What to do*: rename the counter (two lines); one sentence in "Easy to break".

**D-9 (3) No document says how to write a test scenario.**
*How*: `docs/testing.md` details `h.talk`, names `h.daily` in passing, and nothing of `@scenario`, `Home`, `h.put/do/state/edit/code`, `world.repo`, `md`, `under`, `check`, nor that `h.daily` moves the stand-in's clock and not the machine's. The critics' common brief had to give the recipe, and the planner of "status" read `test.py` for it. *What to do*: the recipe of some ten lines in `testing.md`, and one line on the tables a new host needs (`LABEL`, `TREE`, `PLACES`).

**D-10 (3) "A new command or option goes into `parse`, `usage`, README and SKILL.md" leaves out places, and the twin has no `parse` or `usage`.**
*How*: `docs/commands.md`. In sh also: the `case` at the end that calls it, and `starts`. In the ps1 there is a `$usage` variable, an inline loop over the arguments with the `$form` pattern, and a `switch`, although `ARCHITECTURE.md` says the twin has the same parts under Verb-Noun names. *What to do*: name them. Two lines.

**D-11 (3) `hosts.md`, "What differs between the three", would lead whoever adds a host into sending its questions to Codeberg.**
*How*: it names `api`, `raw`, `understand`, `address` and "look for `$host`". Not said: the `*)` branches of `api` and `raw` write `codeberg.org` out, so a new host that `understand` accepts asks Codeberg for the repository of the same name, which may be a stranger's; `address`/`Get-Page` fall back to GitHub's form; `list` and `history` take a page of fewer than 1000 or 50 entries for the last one; the link pattern in `candidates` and the address patterns of the dialogue have no `$host`. (The planner of "fourth host" found all this in the code.) *Both scripts?* Yes. *What to do*: say it in that paragraph; four lines. Better: let the default branches use `$host`.

**D-12 (3) `dialogue.md` does not name the functions where its screens are.**
*How*: `talk`, `one_enabled`, `several_picked`, `offer_skill` stand in no document; whoever adds something to the menu of an enabled skill searches the script. *What to do*: a short list "screen — function". Four lines.

**D-13 (4) Smaller half-truths.**
- `choice.md`, "Candidates": "the first five of each host's search": Codeberg's search is not asked (`candidates`, `Get-Candidates`).
- `choice.md`, step 1: "a clone's remote, if the copy is from there": for a clone `from_record` takes the remote without looking.
- `choice.md`, step 4: "the history of all candidates": `read_ahead` reads only GitHub's that are older than the wait.
- `ARCHITECTURE.md`, "proved by its history": a repository younger than 30 days goes among the proved ones if SKILL.md links to it or it has the file now, without its history (`sift`; such a one cannot be chosen).
- `ARCHITECTURE.md`, "never `refs` and `list` by themselves": `name_new` uses `reach` (`refs`) and then `list` itself.
- `ARCHITECTURE.md`, the list of `tests/`: `paths_folders.py` is missing (2,298 lines of chains and their steps).
- `ARCHITECTURE.md`, the list of sections: the ps1 has one more, "Several at once, and where a skill is from"; the base ("What a folder had before") is not named.
- `program.md`, "started from anywhere, the script puts itself into the program's folder": only for `enable`, `install` and the dialogue (`starts`).

**D-14 (4) The map of `CLAUDE.md` leaves out `SECURITY.md`, which promises things that a change can make untrue** ("It asks only GitHub, GitLab, Codeberg and the catalogue skills.sh", "always after 2 days"). The planner of "fourth host" found it by listing the folder. A line.

**D-15 (4) Two rules of the changelog pull apart.** `CLAUDE.md`: "the few points of a version that make one want it; no fixes"; `both_scripts` wants a heading for the present version, and 0.8.x are to be versions of mending (`ROADMAP.md`). A version of fixes only has nothing it may say. One sentence in the rule (the developer's).

## Held

- Every name in backticks in `CLAUDE.md`, `ARCHITECTURE.md` and `docs/` (without `research.md`) exists in the scripts or the tests; checked by a script.
- `ARCHITECTURE.md`: "A run" steps 1–7 (but D-6); state, lock, "what somebody has open", programs and folder lists, the order note–move–ours, "where things are", `ONLY_SH`/`ONLY_PS`, what `names.py` looks for.
- `choice.md`: the rule (first with this version, oldest folder, same owner, 30 days), the silent ones, half an hour and the hour between, fork and parent.
- `hosts.md`: by number, half an answer, the proxy section step by step, `no_repository`, `moment`, `lain` with `before` and `branch_born`, `ranked`'s order, three hours short.
- `folders.md`: the table of the base against `plan`; moving away all or nothing; `exchange` with `part`, `old`, `new`; clones (`unsent`, `mend`, `begun_at`, `take_along`, `source_has`).
- `commands.md`: exit codes, who may ask, Ctrl+C, the ways to print a command and a path. `dialogue.md`: when nothing is erased, what `say`, `notice` and the question keep or drop.
- `program.md`: the .NET call at the top of the ps1, `(goto)`, the six words (all in the ps1), `RemoteSigned`/`Bypass` aside (not judged).
- `testing.md`: every option, variable and helper it names is there; the job `defender` and the files of `tests/guards/` are as said.
- The planners: all three went from the map to the right documents and from there to the right functions, in one pass, without a wrong mechanism.

## Meant, and still odd

- `docs/choice.md` and `folders.md` are read "before" a change and are dense with words of their own (`hush`, `mute`, `untold`, `lost`, `unseen`; `add`, `yes`, `in`, `out`): right for whoever changes them, slow for a newcomer.
- "A start" (one process of the program, as in "the temporary files of one start") is used everywhere and said nowhere.

## Not looked at

- `docs/research.md`: the findings themselves; no host was asked.
- The ps1 was not read whole; statements about "the twin" were checked where a finding or a doubt pointed to it.
- macOS: nothing tried.
- The tests' claims of time and behaviour on GitHub's machines (`testing.md`): no run.

## Behind: the three planners

| Change | Found | Missed or left open | The documents' fault |
|---|---|---|---|
| (a) `status` says when a skill was last changed | new key, `settle`, `go_on_all`, `Show-Status`, which paths change files, tests | nothing of weight (a new source begins a new state by `new_skill`, so the date goes with it) | D-5; `commands.md` does not say what `status` prints; D-9; whether something new before 0.9 is 0.9.0 (`ARCHITECTURE.md`) or 0.8.x (`ROADMAP.md`) |
| (b) a Gitea of one's own | every switch on the host, the `codeberg.org` trap, page limits, clone remotes, SECURITY.md, that the choice must not trust such a log | nothing seen | D-11, D-14, D-9, D-5 |
| (c) hold a version | `due` as the one gate, its callers, the texts that would turn false, D-8's name | `pull` of a clone is not spoken of (it is behind the same gate) | D-4, D-8, D-10, D-12; `due`'s callers are named nowhere |

Each read 165–220 thousand tokens in about two minutes. None asked for something the documents forbid.

## Behind: the measure

Size: `ARCHITECTURE.md` 140 lines and `CLAUDE.md` 48, together some 2,800 words in every session; `docs/` without `research.md` 13,500 words, `research.md` 4,800.

**Missing**: D-6, D-9, D-11, D-12, the name trap of D-8, what "a start" is.

**In the wrong place**: D-1.

**Could go without loss** (some 60–80 lines):
- `ARCHITECTURE.md`: "A critic read both on 30 December 2026, at `feb0b1b`, and then reworked them" is history. It is at 140 of about 150 lines.
- `choice.md`, "Why this rule" (25 lines): the table and what was measured once; what keeps somebody from trying again is three lines (anything bought lets copies in; dates of commits can be written; one of the two signs alone lets a copy or a contributor win). The numbers are in the study's own folder.
- `testing.md`: how long the suite takes on each system changes by itself.
- `folders.md`: "Found when every chain of events was tried" (the list under it is worth keeping).

**`research.md`: what looks as if it no longer matters**:
- "Other tools" (25 lines): competitors, their download numbers and issues, as of late December. Wanted for an announcement, not for the code.
- "How long to wait": the table of costs; the default is decided. A line keeps the conclusion.
- "Where an installed skill came from": the JFrog campaign is told twice in the section, the one search for stars and birthdays also under "What the hosts answer"; which catalogue found how many of 64 is settled by `choice.md`.
- "Guards": the round of 30 December about the command from the web is overtaken by that of 1 January; one sentence of it (which forms are refused) is enough.
- The rest (what the hosts answer, clones, schedulers, terminals, guards otherwise) explains why the code is as it is and should stay.
