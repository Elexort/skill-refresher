# State

**In progress:** the design of `second-version` is being agreed with the user; no code before that. It is in
`work/second-version/design.md`, with README's text in `readme-draft-ru.md` beside it.

**Done:** the first version (`cbc6cef`), reviewed three times, its tests pass on the three systems. It is not
installed anywhere.

**Waiting for the user's answer** (asked on 2026-12-27, all six recommended):

1. Включение сразу обновляет скилл, отдельного флага нет. Одно исключение: если последней версии меньше трёх
   дней, она подождёт, как обычно. Иначе включение в день взлома поставит взломанную версию.
2. Предлагать только подтверждённые источники. Если таких нет, показывать остальные под словом «похожие». Копию
   с тем же именем, но из другого источника, не трогать.
3. Скрипт не встраивать в чужие репозитории.
4. `remove-all` отключает все обновления и убирает их настройки, программа остаётся. Её удаляет отдельная команда
   `uninstall`.
5. `install` переименовать в `add`: скиллы мы больше не ставим, и старое слово обманывает.
6. Разрешить ответ «все» в режиме с вопросами: включаются все скиллы с подтверждённым источником.

**After the answer:** bring the design in line with it; both scripts and the tests; a review by a separate agent;
a run on the three systems; README in English, `ARCHITECTURE.md`, `CHANGELOG.md`, `docs/testing.md`; show the user
README in Russian. Then `first-real-use`, on the user's word.
