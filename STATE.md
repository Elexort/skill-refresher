# State

**In progress:** `second-version`. The design is agreed with the user in full. An agent (Opus) rewrites both scripts,
the tests and the documents by `work/second-version/rework/brief.md`, in its own worktree
`../skilldir-refresh-second-version` on the branch `second-version`; its notes are in `state.md` beside the brief. It
also starts the review. While it works, the scripts, tests, README, ARCHITECTURE, CHANGELOG and `docs/` are its own.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**Waiting for the user's word:** nothing blocks. They asked whether to deal out hard links from one main folder; the
answer was no, with the reasons (the design, "What it is"). If they insist, it changes how files are put in place.

**Decided without them, to be told with the result:** `add <name>` without a terminal chooses the source by itself, as
`add-all` does; GitHub and GitLab are asked by the repository's number, so a stranger who takes over an old name
gives us nothing.

**After the agent's report:** accept the work (the list of changed files, how files are replaced and deleted, the
state's format, what was not accepted from the review, the tests on GitHub), merge into `main`, push, delete the
worktree and the branch; show the user README in Russian and the dialogue. Then `first-real-use`, on the user's word.
