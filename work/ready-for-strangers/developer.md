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
