# State

**In progress:** `second-version`. An agent (Opus) has rewritten both scripts by `work/second-version/rework/brief.md`, in the
worktree `../skilldir-refresh-second-version` on the branch `second-version`; its notes are in `state.md` beside the brief. The lead
has read the code, had README checked against it and a newcomer's reading of it, and rewritten README, its Russian draft and the
program's own skill on that branch. The branch is accepted but for what is being built now:
- the last section of the brief: a command never asks, a skill moved within its repository goes on, `cmp`, `status` of a task
  that is switched off, two fixes nobody has reviewed;
- the daily check asks GitHub's uncounted feed of the folder first (now 2 of the 60 counted requests a skill on every day its
  repository has a commit, so some 30 skills a day); `status` and refusals reworded.

The branch has local commits since `2b794cc` that are not pushed: a push starts the tests on GitHub, some 150 of the month's
2,000 minutes, so one push at the end. The last run there, on `06cfdfc`, passed on the three systems.

**Asked of the developer on 28 December, waiting for the answer:**
1. «Ссылка внутри скилла. Если скилл сам ссылается на репозиторий, программа берёт его сразу, даже если тот появился вчера. Риск:
   автор сменил имя на GitHub, старое имя занял чужой человек, и ссылка теперь ведёт к нему. Предлагаю требовать, чтобы и там скилл
   лежал хотя бы 30 дней, а иначе спрашивать человека. Цена – 2 лишних вопроса на 202 случая. Советую так и сделать.»
   On a yes: tell the agent (it knows), correct the rule in `design.md`, `choice.md`, `docs/research.md` and README ("If the skill itself links").
2. «Слово в правилах проекта. В них словом user названы и вы, и будущие пользователи программы. В общих правилах вас теперь называют
   developer. Предлагаю так же поправить и здесь, смысл правил не изменится.» On a yes: `CLAUDE.md`, line 6.
3. What to correct in README (`readme-draft-ru.md` on the branch) and in the dialogue (`work/second-version/dialogue-ru.md`).

**After it:** look at the agent's report, one run on GitHub, merge into `main`, push, delete the worktree, the branch and
`local/demo` (a copy of the scripts for the developer to try the dialogue by hand); rename this checkout's folder to `skill-refresher`,
correct `CLAUDE.local.md` and `local/test-in-wsl.sh`. Then `first-real-use`, on the developer's word.

**Nothing is installed or scheduled on the developer's computer.**

**Told to the developer on 28 December:** 193 right, 2 wrong, 7 to a person of 202 on the finished scripts (the study: 195, 2, 5);
some 13 skills an hour without a login, not 20; `add` takes 5 to 16 seconds, on their computer behind a VPN 16 to 23; what was decided
without them; what is not verified.

**Words:** "the developer" is the person who runs the project, "users" are the people who run the tool. `CLAUDE.md` still says "user"
for both (question 2).
