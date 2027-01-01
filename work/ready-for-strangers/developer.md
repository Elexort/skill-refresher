# The developer's words on 0.8.0, word for word

What they decided before stands in `CLAUDE.md`, `ARCHITECTURE.md` and `docs/`; their forty answers on 0.6.0 and 0.7.0 are in git's history
(`work/second-version/menu/developer.md` at `2491b9e`).

## After trying 0.7.0: it is fine; three questions (31 December 2026, after 23:10)

After they had tried 0.7.0 themselves. It does not say yet that 0.7.0 goes into `main`.

> А мы можем заменять текст который выдает наша программа в терминале, чтобы он не шел как лог, но при этом не трогать чужой? Или это не для всех терминалов доступно и лучше не плодить ветки кода?
> А что на вопрос where else делает ответ 3 nowhere else по сравнению с -1 назад (Esc) ?
> В остальном пока что интерактивный режим ок
> Дает ли что-то разделение функции, целесообразно ли ее разделять?

## 0.7.0 may go into `main`; the text is replaced in place (31 December 2026, about 23:40)

It answers the three proposals: the next question takes the place of the last one; "Nowhere else" is not shown where updates are enabled already, and is called
"Nowhere else, just enable updates" elsewhere; the long function is not split for its own sake.

> 1 Ок
> 2 Ок, но текст предлагаю оставить Nowhere else без хвоста
> 3 Только если это реальный техдолг, и сочтешь нужным. На твое усмотрение

And a little later:

> 0.7.0 как пройдут тесты можно отправлять, да

## The texts for README are fine; 0.8 is tried for longer before 0.9 (1 January 2027, about 10:45)

It answers the two questions of 7:25: whether the program is to note the address of a proxy when updates are enabled, and whether the texts in `readme/draft-ru.md` are fine.

> 1 Если запоминать адрес при включении то что будет если он сменится или часто меняется?
> Что вошло в 0.8.0? Пока меня не было готово все что туда было запланировано? До 0.9 пока не поднимаем, будем докидывать исправления и обкатывать 0.8 дольше
> Тексты README ок
