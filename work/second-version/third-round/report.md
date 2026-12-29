# Report of the third round, as far as it could be built: parts 1, 2 and 4 without what is on hold

Stopped by the lead's word: the rest waits for the developer's answers. Branch `dialogue`; commits 857f2c0, 48bceee, f1e1464 and the last one, pushed with `[skip ci]`.

## Done

- **Part 1, the name.** As in the brief. Windows: starters in `~\.local\bin` if the registry's PATH (the user's or the machine's) has it and nobody else's file of our name is there, else `.bin` into the user's PATH.
  macOS and Linux: the link, and where `$PATH` of this start lacks the folder, a marked block in `.zprofile` / `.zshrc` / `.bash_profile` (or the one bash reads) / `.bashrc` / `fish/conf.d/skill-refresher.fish`. Another shell: nothing is written, the full path is shown.
- **Part 2, "Choose all".** As in the brief, in `add-all` and for typed numbers too. The second look asks the searches by name nothing again; if there is something new at hand, the candidates are proved as always.
- **Part 4, `install`.** As in the brief. The refusal of `add ADDRESS` ends with the ready `install` command.
- Documents: README, the skill for agents, CHANGELOG, `docs/testing.md`, `design.md`.

## Not done, and why

- Part 3; what `install` says and does about a folder with `.git` or a link into a repository (as before: left alone and said, without naming git); `SKILL.md.bak`. The one place for the last: `place` / `Set-Files`, before a file is put over another.
- `add-all` does not yet name a folder left alone because another skill of the name lies there (seen in `STATE.md`).
- The whole suite here, in WSL and on GitHub, and `menu/screens.md`: with the last parts, by the lead's word. So **`tests/real.py` and the new step of the workflow (zsh and fish on Ubuntu) have not run yet**, and nothing of this round has run on macOS.

## Checked

- The scenarios concerned, on Windows and in WSL, no failures: `the_name_in_the_terminal` (WSL with real bash, zsh 5.9, fish 4.10), `turning_off`, `install*` with the new `install_from_another_source`, `dialogue_answers`, `_addresses`, `_several`,
  `dialogue_and_all_of_them` (new), `dialogue_with_very_many_skills`, `add_all`, `a_yes_is_kept`, `two_starts_at_once`, `names_of_programs`. After the last fixes run again: the name, all of `install*`, `dialogue_addresses`, `dialogue_several`, `a_yes_is_kept`, `add_all`, `the_choice`, `names_of_programs`.
- Review by an agent on Opus, two looks: `review.md`. First 3 must-fix, 7 should-fix, 10 remarks; then 1, 2 and 5. The fixes for the second look (21 to 23) are its own proposals; they have scenarios but were not looked at a third time.
  Not accepted: 8 in full (the name inside SKILL.md of a version that may have to wait must not be downloaded by `add`; the text now says "To install the one from there"); 24, 25, 27, 28: left, harmless. Open by decision: 13 and 17, see below.

## Decided beyond the brief

- A program that reads the shared folder but has a copy of its own (another skill in `~/.codex/skills`): `install ADDRESS Codex` replaces that copy and puts none into the shared folder, or Codex would show the skill twice. If the shared folder has one too, both are brought to the same.
- `install` compares the repository's number also when the name is the same: one deleted and made anew is another source. One more counted request for each `install` over a skill that is on.
- After a change of source the old one's SKILL.md is not kept among the known versions: otherwise the next run took a copy it had said to leave alone.
- `status` says "not finished" instead of a wait until 1970 when a start was broken off right after it was written down.

## For the lead to answer

1. Windows, PATH: an entry of ours that the person has taken out comes back with the next `add`, as it always has; the block on macOS and Linux does not. Same rule for both? I recommend yes: write the entry only when `.bin` gets its starters.
2. `install` with `--all` or "Choose all" goes by the list shown, so a foreign copy in `~/.codex/skills` is left alone there, and said. I recommend leaving it.

## Lines for the lead's documents (`ARCHITECTURE.md`)

- Where things are: `~/.skill-refresher/.program/profile`: the files of the shell that have our lines, "made|kept FILE". On Windows the starters may lie in `~\.local\bin` too.
- **The name in the terminal** (`in_place`, `make_known`, `take_out`; `Set-InPlace`, `Write-Starters`, `Test-Starter`): where the terminal knows `~/.local/bin`, the link or the starters there; else a marked block at the end of the shell's file, on Windows
  `.bin` in the user's PATH. Only what is letter for letter ours is ever taken out, so whoever changes `block` or `Get-Starter` keeps the earlier text to compare with. The file is a person's: what is below moves up first, then it is made shorter.
- **A second look** (`look_again`; `Search-Again`): one that was not found is looked for once more in the repositories read after it; what the searches by name have said is kept in `$T/asked.<skill>` (`$G.Asked`).
- **Installing** (replaces "From another source than now it is refused"): the address is the truth (`replacing`; `$G.Replacing`): what the programs named have under the name gives way (`strange` goes into `agreed`), and with another source all folders kept go over
  (`ours_so_far`), the days stay. Nothing is written down before all is downloaded.
- "Easy to break", on Windows only the starters may lie in the PATH folder: this holds for `~\.local\bin` too.
- `docs/choice.md`: a repository read for another skill is asked also after the search of its own has ended without a result.

## Seen along the way

- Debt: `many_on`/`Enable-Many` has grown by one more loop and now holds four steps; it could be split when part 3 touches it.
- systemd's timer that is there already counts as a success even if `enable` is refused: harmless, the old timer starts the new source.
