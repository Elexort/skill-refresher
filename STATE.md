# State

**In progress:** `second-version`, accepted and merged into `main` on 28 December 2026; the repository is public since that day, by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Done on the developer's answers of 28 December:** "the developer" in `CLAUDE.md`; the program starts by its bare name in cmd, both
PowerShells and Git Bash (tested). While rehearsing the first use on a copy of the skills of the developer's computer: a refusal of
GitLab no longer stops everything, the dialogue ends at once at GitHub's limit, a refusal has an exit code when the program is
started from the web on Windows.

**Decided by the lead beyond what was agreed, to be told to the developer:** they agreed that a source which the skill links to needs
the 30 days too. The review found that this does not keep out somebody who has had a copy for longer and then takes a freed account
name. So a link no longer chooses anything (`c8795b2`): the log does, and if the skill links to another owner who has published it
too, a person chooses. On the 15 real cases with a link nothing changes. It can be turned back on their word.

**Under way: the second review's findings** (on `c8795b2`; the same code is in the pushed `ac788d5`, so the first one is urgent). To fix in
both scripts, each with a test:
1. `.sh`: `branch_born` overwrites `k` of `before`: a stranger with a main branch made anew and an unusual folder is chosen; "github.com
   did not answer" for the second skill of one repository. Look for the same kind of fault elsewhere; the tests should fail on any
   error message of the shell itself.
2. Both: `settled` / `Get-Settled` lose the link when the linked repository is also found under its present name.
3. `.sh`: a fork on Codeberg makes the choice go round without end (`forked` only for github.com).
4. Both: the dialogue ends also at GitHub's limit of ten searches a minute, and says "in an hour".
5. `.ps1`: a refusal closes a session fed through `-Command -`.
6. Tests for: a linked fork under a new name, a refusing GitLab repository known from another skill's search, the linked owners read
   before a fork gives way.
7. `ARCHITECTURE.md`: a refusal of GitLab is the exception to "dropping a candidate in any other way lets a copy win".
Then the same reviewer again, both suites, a push, the three systems. Suites on `c8795b2`: Windows 451 ok, WSL 430 ok, no failures. In
GitHub's run on `4adbdfb` all passed but the newest macOS, for which there was no free machine: it has to be seen to pass once.

**Owed to the developer in the next answer** («Покажи и спроси все заново»):
- README in Russian and the dialogue sent once more, with the questions about them asked anew.
- «как будет работать add exa-search если самого скилла на машине не было бы? Он поставит?»: no, it refuses: "exa-search is in no
  folder of a known harness: install it first. Nothing was changed." Only an address with `--force-install` puts it in, everywhere.
- «в таком интерактивном режиме для человека у нас есть выбор харнессов, например не для всех разом поставить, а шаг который
  спрашивает "доустановить ли скилл для других харнессов, перечисли номера в одну строчку или ничего" или типа того? Скорее всего в
  интерактивном режиме это хороший шаг.»: there is none now; the lead is for it and shows how it would look: after the question
  about days; only programs that are on the computer and do not see the skill yet, by their names; several numbers in one line, "all",
  Enter alone for none; not asked for "all" skills nor by commands; later the program adds no folder by itself.
- «Режим с вопросами буду тестировать на настоящей программе»: the command from README; with "all" their own `read-page`, a git clone,
  is left out; for `unity-cli` no source is found.

**Then:** the new step, on the developer's word; move what is lasting out of `work/second-version`, delete the folder and the item. Next
is `first-real-use`, on the developer's word.

**Owed:**
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md`
  and `local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
