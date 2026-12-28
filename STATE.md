# State

**In progress:** `second-version`. It is in `main` as version 0.5.0; the repository has been public since 28 December 2026 by the
developer's word («Для прогонов можем сделать репозиторий публичным, но не релиз»): no release, no tag, no announcement.

**Waits for the developer's word:** the new dialogue, version 0.6. `work/second-version/dialogue-ru.md` is the proposal, made of their
edits (their words: `work/second-version/menu/developer.md`). Asked: is it to be built so, with
- the step "where else to add the skill": the shared folder is one item, the other items are the programs on this computer that do not
  read it; a program counts as being here if its folder holds something besides `skills`; no other search for programs;
- `--manual-install`, which goes with an address, asks which programs, needs a terminal, installs at once like `--force-install`.

What the lead changed in their edits, as told to them: 0 is always "back" and "all" is the last item (they had 0 for both); in the
question about days 0 is "back" too, so not to wait at all is left to `--safe-days 0`; `2-5` means 2, 3, 4, 5; with several skills the days
and the programs are asked once, the unclear sources at the end; animation and colour only in the dialogue, not in commands, which
agents call; after "done" the list comes again.

**When they agree:** write `work/second-version/menu/brief.md` and give the work to an agent on Opus. For the brief:
- `vercel-labs/skills`, `src/agents/definitions.ts` (main of 23 December): 78 programs, 51 have `~/.agents/skills` as their global
  folder; it also has the names. Its own search for programs is only "does the folder exist".
- Measured on the developer's computer: of nine folders of programs four (Cursor, Copilot, OpenCode, OpenClaw) hold only `skills`, put
  there by an installer of a skill. The five others are installed; of the four only Copilot may be, inside Visual Studio, which leaves
  no trace in the home folder. Such a miss matters only for a program that does not read the shared folder. `claim` / `Add-Places`
  should ask in the same way.
- A fault to be fixed: for a skill without a source, an address of a whole repository that does not have it makes `name_it` /
  `Resolve-Name` take another skill of that repository which happens to be installed (or its only one), and the dialogue offers to
  replace the user's copy by it. And a folder without SKILL.md is noticed only after the question about days, the warning about
  another skill of the same name too: both belong right after the address.
- Ctrl+C is to be tried in a real Windows console: from the starter `.cmd` (does cmd ask "Terminate batch job"?), from `irm | iex`
  in the user's own session, while the animation runs, and while files are being put in place.
- A skill that lies only in the own folder of a program which reads the shared one too (`ALSO`) would show twice there once it is
  added to the shared folder: say so in the item.

**Decided by the developer on 28 December:** a link in the skill chooses nothing (the stricter rule stays); README says who makes the
program (done); versions, now about 0.5 (done: 0.5.0). README itself they will read when the version in progress is finished: ask then
whether its words about hacked skills ("С защитой") are to be softened too, as they wanted in the dialogue.

**Then:** move what is lasting out of `work/second-version`, delete the folder and the item. Next is `first-real-use`, on the developer's
word; they want to try the dialogue on the real program themselves.

**Owed:**
- GitHub's run 52293592320 (0.5.0) is to be looked at.
- Rename this checkout's folder to `skill-refresher` when no session works in it; correct the paths in `CLAUDE.local.md`
  and `local/test-in-wsl.sh`.

**Nothing is installed or scheduled on the developer's computer.**
