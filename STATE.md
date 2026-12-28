# State

**In progress:** `second-version`. Version 0.5.0 is in `main`; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Version 0.6.0, the new dialogue and the command `install`:** agreed with the developer on 28 December, being built on the branch
`dialogue` by one agent on Opus from `work/second-version/menu/brief.md`; this checkout stands on that branch. The text for the developer:
`work/second-version/dialogue-ru.md`; their words: `work/second-version/menu/developer.md`. `main` stays as it is until the work is accepted.
When the report comes: look at the key places (the address that a person pastes, another skill of the same name, the way back of the
terminal, the lists with names), at `screens.md`, at README and its Russian draft; then merge, push, look at GitHub's run, tell the
developer how to try it (the command from README; `python tests/demo.py` with made-up skills).

**Told to the agent while it works:** `--force-install` goes (the developer said yes); a group of skills none of which is on goes straight
to turning on, like a single one; "all" takes git clones too, except those with commits of the user's own (the developer asked why they
were left out: there was no good reason); a real `--help`.

**The developer wants to look once more** at the dialogue and at all commands and flags («мне надо будет взглянуть на режим с вопросами и
все флаги еще раз»): both are in `work/second-version/dialogue-ru.md`, sent to them on 28 December; do not merge into `main` before their word.

**Decided by the developer on 28 December:** `uninstall` stays beside `remove-all`; back is `-1`, and Esc if it can be caught (it can); `2-5` is 2 and 5; no
question into which other programs to put a skill that is being turned on; a command for installing, which takes the programs as
parameters and tells an agent without a terminal which there are; a link in the skill chooses nothing (the stricter rule stays);
README says who makes the program. README itself they will read when the version in progress is finished: ask then whether its words
about hacked skills ("With protection") are to be softened too, as they wanted in the dialogue.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item. Next is `first-real-use`, on the developer's
word; they want to try the dialogue on the real program themselves.

**Owed:**
- GitHub's run 52293592320 (0.5.0): Linux, Windows and the newest macOS passed; macOS 15 got no machine and was started once more.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md`
  and `local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
