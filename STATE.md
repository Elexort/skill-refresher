# State

**In progress:** the design of `second-version` is being agreed with the user; no code before that. It is in
`work/second-version/design.md`, with README's text in `readme-draft-ru.md` beside it.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**Waiting for the user's answer** (asked on 2026-12-27, all four recommended):

1. Подтверждённые источники: предлагать только их, а если таких нет, остальные под словом «похожие» с
   предупреждением. Копию с тем же именем, но не из выбранного источника, не трогать.
2. Искать в каталоге skills.sh, а если он не помог, на GitHub и GitLab.
3. Сделать команду `uninstall`, которая убирает и саму программу.
4. `add-all`: где источник записал установщик, включать сразу, остальные показать списком и включить после одного
   «да». Если спросить некого, печатать готовые команды.

Settled by the user's last answers: the program may come inside a skill; turning on checks the age of the version
and updates at once or waits; `remove` keeps nothing; `remove-all` is `remove` for each; `install` is now `add`.

**After the answer:** bring the design in line with it; both scripts and the tests; a review by a separate agent;
a run on the three systems; README in English, `ARCHITECTURE.md`, `CHANGELOG.md`, `docs/testing.md`; show the user
README in Russian. Then `first-real-use`, on the user's word.
