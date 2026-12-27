# State

**In progress:** `second-version`. The design is agreed with the user in full. An agent (Opus) rewrites both scripts,
the tests and the documents by `work/second-version/rework/brief.md`, in its own worktree
`../skilldir-refresh-second-version` on the branch `second-version`; its notes are in `state.md` beside the brief. It
also starts the review. While it works, the scripts, tests, README, ARCHITECTURE, CHANGELOG and `docs/` are its own.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**Also in progress:** a study of competitors (an agent on Sonnet, `work/publication/competitors/brief.md`, result in
`competitors.md` beside it). When it comes: tell the user what we compete with and how closely, put the lasting
conclusions into "Other tools" of `docs/research.md`, commit the file.

**Waiting for the user's answer** (asked on 2026-12-27, both recommended):

1. Назвать программу `skill-refresher` (свободно везде; `skill-updater` занято). Запасной вариант `skill-autoupdater`.
2. Положить в репозиторий SKILL.md, чтобы программа сама была обычным скиллом. Молча её агентам не ставить; в конце
   первой настройки с вопросами один раз спросить, научить ли агентов ею пользоваться, по умолчанию «нет».

On the answer about the name: send it to the agent that rewrites the scripts (it knows that a rename is coming), rename the
repository on GitHub (`gh repo rename`), the checkout's remote, the documents and the roadmap. On the answer about the skill:
add it to the design and to the same agent's task, or do it after its report.

**Hard links:** the user agreed to copies in every folder.

**Decided without them, to be told with the result:** `add <name>` without a terminal chooses the source by itself, as
`add-all` does; GitHub and GitLab are asked by the repository's number, so a stranger who takes over an old name
gives us nothing.

**After the agent's report:** accept the work (the list of changed files, how files are replaced and deleted, the
state's format, what was not accepted from the review, the tests on GitHub), merge into `main`, push, delete the
worktree and the branch; show the user README in Russian and the dialogue. Then `first-real-use`, on the user's word.
