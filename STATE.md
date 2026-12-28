# State

**In progress:** `second-version`, accepted and merged into `main` on 28 December 2026. The developer answered the three questions the
same day:

1. «Ок»: a repository that the skill itself links to is taken only if it has had the skill for 30 days; else a person is asked. To do in
   both scripts, with a scenario in `tests/test.py`; the rule in `work/second-version/design.md`, `mechanisms/choice.md`,
   `docs/research.md`, `ARCHITECTURE.md`, README and its Russian draft ("If the skill itself links to such a repository").
2. «Да»: in `CLAUDE.md` "the user" who decides becomes "the developer".
3. «Покажи и спроси все заново»: send README (`work/second-version/readme-draft-ru.md`) and the dialogue
   (`work/second-version/dialogue-ru.md`) once more and ask about the texts anew.

And new, in their words: «как будет работать add exa-search если самого скилла на машине не было бы? Он поставит? Кстати, в таком
интерактивном режиме для человека у нас есть выбор харнессов, например не для всех разом поставить, а шаг который спрашивает
"доустановить ли скилл для других харнессов, перечисли номера в одну строчку или ничего" или типа того? Скорее всего в интерактивном
режиме это хороший шаг.» «Режим с вопросами буду тестировать на настоящей программе, она сейчас вызывается по имени и в cmd и в pwsh и
в git bash?» «Для прогонов можем сделать репозиторий публичным, но не релиз.»

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item. Next is `first-real-use`, on the
developer's word.

**Owed:**
- A full run on GitHub when the month's free minutes are renewed, at the beginning of January:
  `gh workflow run test.yml -R Elexort/skill-refresher`. By the lead's count December's are used up, so the merge was pushed with
  `[skip ci]`; the account's own figure cannot be seen with this login. The last run, on `9b780dc`: Linux passed; the two macOS
  jobs passed but for two checks of `tests/real.py` that were wrong themselves; Windows was stopped after 30 minutes, 87 checks
  passed and none failed. Those checks are corrected and pass in WSL, scenarios no longer run twice, Windows has 45 minutes. Still to
  be seen there: these checks on macOS, and `.bin` in the real PATH of a Windows user.
- `local/demo`, a copy of the scripts for the developer to try the dialogue by hand: delete it when they have.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct `CLAUDE.local.md` and
  `local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**

**Told to the developer on 28 December:** 193 right, 2 wrong, 7 to a person of 202 on the finished scripts (the study: 195, 2, 5);
some 13 skills an hour without a login, not 20; `add` takes 5 to 16 seconds, on their computer behind a VPN 16 to 23; what was decided
without them; what is not verified.

**Words:** "the developer" is the person who runs the project, "users" are the people who run the tool. `CLAUDE.md` still says "user"
for both (question 2).
