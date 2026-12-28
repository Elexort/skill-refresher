# State

**In progress:** `second-version`: accepted and merged into `main` on 28 December 2026. No worker is busy. The item stays open for
the developer's answers:

1. «Ссылка внутри скилла. Если скилл сам ссылается на репозиторий, программа берёт его сразу, даже если тот появился вчера. Риск в
   том, что автор сменил имя на GitHub, старое имя занял чужой человек, и ссылка теперь ведёт к нему. Предлагаю брать такой
   репозиторий, только если скилл лежит там хотя бы 30 дней, а иначе спрашивать человека. Это 2 лишних вопроса на 202 случая. Советую
   так и сделать.» On a yes: both scripts and a scenario in `tests/test.py`; the rule in `work/second-version/design.md`,
   `mechanisms/choice.md`, `docs/research.md`, `ARCHITECTURE.md`, README and its draft ("If the skill itself links to such a repository").
2. «Слово в правилах проекта. Там словом user названы и вы, и будущие пользователи программы. В общих правилах вас теперь называют
   developer. Предлагаю поправить так же и здесь, смысл правил не изменится.» On a yes: `CLAUDE.md`, "once the user says so".
3. «Тексты. Посмотрите README и вопросы программы: что поменять?» README: `work/second-version/readme-draft-ru.md` is its Russian
   text; the dialogue: `work/second-version/dialogue-ru.md`. Since they were sent to the developer, README says that a moved skill
   is "usually" found and that `status` notices a task switched off, and the full path on Windows has `.bin` in it.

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
