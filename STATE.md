# State

**In progress:** `second-version`. An agent (Opus) has rewritten both scripts, the tests and the documents by
`work/second-version/rework/brief.md`, in its own worktree `../skilldir-refresh-second-version` on the branch
`second-version`; its notes are in `state.md` beside the brief. Ready and reviewed once at `cbb7fd9`, its tests
pass on the three systems. It has stopped and waits for the two decisions below (the choice of the source, files
edited by the user); then come the second review and its full report with the dialogues. Until the merge the
scripts, tests, README, ARCHITECTURE, CHANGELOG and `docs/` are its own.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**The study of competitors is done:** `work/publication/competitors/competitors.md`, told to the user; the lasting
conclusions are in `docs/research.md` on `main` (written while the agent works on its branch: mind them when merging).

**The study of the rivals' mechanisms is done:** `work/second-version/mechanisms/mechanisms.md`, the numbers in
`measure/` beside it. What needs no decision (GitHub's 401, a short list of candidates, more folders, folders moved
by variables, a link to the change in `status`) is sent to the agent that rewrites the scripts.

**Answered by the user on 2026-12-27:** no copies of files that the user has edited (few complain:
vercel-labs/skills#455 with 5 votes in ten months, openclaw/openclaw#149834 with 2); no marks of outside auditors,
nor watching them.

**Waiting for the user's answer:** «Ставим 2 дня по умолчанию?», instead of 3. The numbers are in
`docs/research.md`, "How long to wait". On yes: the design, README, the draft; and the days are counted a little
short (`--safe-days` times 24 hours less two or three), because with one check a day a whole number of days ends a
day late as often as not.

**Being measured:** the user asks for a hybrid rule of choosing the source that errs less and asks less than the
new one (112 right, 0 wrong, 8 to a person of 120): «Может нужно искать репозиторий где папка скилла самая старая,
причем проверить разные способы». The agent of the study writes `work/second-version/mechanisms/choice.md`; the
data is in `local/measure/`. Then: tell the user, get the word, write the rule into the design, send all three
decisions to the agent that rewrites the scripts; it waits with the second review for this.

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
