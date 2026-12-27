# State

**In progress:** the design of `second-version` is being agreed with the user; no code before that. It is in
`work/second-version/design.md`, with README's text in `readme-draft-ru.md` beside it.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**Waiting for the user's answer** (asked on 2026-12-27, all three recommended):

1. Спрашивать skills.sh, GitHub и GitLab одновременно, а не по очереди.
2. Если подтвердилось несколько источников, брать тот, где больше установок, а звёзды сравнивать, только когда
   установок поровну или нет. (The user's own rule is the sum of installs and stars.)
3. `--force-install` срабатывает один раз: удалённую пользователем копию не возвращает, в программу, поставленную позже,
   скилл попадает через общую папку или повтором команды.

Settled by the user's answers: only proved sources are offered, a copy of another source is left alone; `uninstall`
is made; `add-all` turns everything on without questions; `--force-install` comes back for skills that bring the
program along: everywhere and without the wait; the rest is in the design.

**After the answer:** bring the design in line with it; both scripts and the tests; a review by a separate agent;
a run on the three systems; README in English, `ARCHITECTURE.md`, `CHANGELOG.md`, `docs/testing.md`; show the user
README in Russian. Then `first-real-use`, on the user's word.
