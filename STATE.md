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

**Waiting for the user's answer**, shown with the comparison: «Берём все три, как предложил?»

1. The choice of the source, in this order: «в самом скилле есть ссылка на репозиторий, и там действительно лежал
   этот файл: берём его; форки пропускаем и смотрим оригинал; дальше берём владельца, у которого скилл лежит не
   меньше 30 дней и который первый и по установкам, и по звёздам; если такого нет, показываем варианты, и выбираете
   вы». On 120 skills 112 right, 0 wrong, 8 left to a person; a fork's parent costs one counted request and is
   asked only when the fork would lead.
2. «Перед заменой сохранять копию изменённого вами файла в папке программы и показывать в `status`, где она.
   Хранить только последнюю копию каждого файла.»
3. «Оценки безопасности пока не брать, вернуться перед публикацией и сначала две недели понаблюдать, как часто они
   портятся у хороших скиллов.» On yes: an item in `ROADMAP.md` with section 4 of the study, new scripts and hooks
   in an update included.

On the answer: write it into the design and send it to the agent; it waits with the next review for this.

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
