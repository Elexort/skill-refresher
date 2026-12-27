# State

**In progress:** `second-version`. The design is agreed with the user in full. An agent (Opus) rewrites both scripts,
the tests and the documents by `work/second-version/rework/brief.md`, in its own worktree
`../skilldir-refresh-second-version` on the branch `second-version`; its notes are in `state.md` beside the brief. It
also starts the review. While it works, the scripts, tests, README, ARCHITECTURE, CHANGELOG and `docs/` are its own.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**The study of competitors is done:** `work/publication/competitors/competitors.md`, told to the user; the lasting
conclusions are in `docs/research.md` on `main` (written while the agent works on its branch: mind them when merging).

**In progress for the user's decisions:** «Давай разберем как этот и другие механизмы сделаны у конкурентов, тогда
и решим в том числе как искать скиллы имея на руках данные». An agent (Opus, helpers on Sonnet) reads the rivals'
code by `work/second-version/mechanisms/brief.md`; the result is `mechanisms.md` beside it. When it comes: check
the key places myself, show the user the comparison by mechanisms in plain words and put all the decisions before
them in one batch; then write them into the design and send them to the agent that rewrites the scripts. That one
has been told to put no more work into the search of the source and not to start its review before it hears from
me.

**My proposal on the choice of the source, not answered yet:** «Предлагаю подключать источник автоматически, только
если выполнены оба условия: скилл лежит там не меньше 30 дней; его владелец первый и по установкам, и по звёздам.
Иначе программа не угадывает, а показывает варианты и просит выбрать.» To be repeated or changed by what the study
shows. How to do it: the stars and the day of birth of all candidates come in one search (`docs/research.md`); the
first proved one by installs is taken, unless one of another owner with more stars is proved too; the skill's path
30 days ago is asked at raw.githubusercontent.com, not counted; in the dialogue those younger than 30 days stand
last, with a note. On GitLab only the age of the repository can be asked.

**Settled on 2026-12-27:** the program is now `skill-refresher` (the repository on GitHub is renamed; the folder of this
checkout and `CLAUDE.local.md`, `local/` keep the old name until both agents have finished); it gets a skill of its own
and one question about it at the end of the first set-up (the design, "The program as a skill"). Both are handed to the
agent that rewrites the scripts; it renames everything on its branch.

**Hard links:** the user agreed to copies in every folder.

**Decided without them, to be told with the result:** `add <name>` without a terminal chooses the source by itself, as
`add-all` does; GitHub and GitLab are asked by the repository's number, so a stranger who takes over an old name
gives us nothing.

**After the agent's report:** accept the work (the list of changed files, how files are replaced and deleted, the
state's format, what was not accepted from the review, the tests on GitHub), merge into `main`, push, delete the
worktree and the branch; show the user README in Russian and the dialogue. Then `first-real-use`, on the user's word.
