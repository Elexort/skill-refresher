# What the commands do and say

For whoever changes a command, its answer, or any text for a person. What users are promised: README, "Commands" and "Technical details".
What is done to the folders: `folders.md`. How the questions look and go: `dialogue.md`. The names are those of the sh script; the twin has
the same parts.

## The commands

- **A new command or option** goes into `parse`, `usage`, README and `skills/skill-refresher/SKILL.md`.
- **`--all` means all skills, in every command; into all programs is `--for-all`**, which goes with `install` only. `install` with `--all` is
  no error: it is all the skills at the address, today the one that is there, so it names no program and goes as without it (with programs
  named, into these). Texts of 0.8.0, our former skill among them, still say it, and a mere usage would help nobody. No text of ours tells of
  it until `install` takes a collection.
- **The exit code** is 2 if the command was written wrongly, and 1 if it was refused. After `enable` it is 1 too if there was an error and
  no copy has the version; after `install` if the skill is in none of the programs named and will not come there by waiting; after `enable
  --all` if one of these holds for any skill, if it was stopped, or if nothing is enabled. Where PowerShell is restricted it is 1 from a file, and none from `irm … | iex`,
  a command that we show nowhere.
- **Several skills at once** go one way, by `enable --all` (`enable_all`) and in the dialogue (`enable_many`). `everyone` says who is meant by all: links to where
  somebody develops them, pinned ones and those with an odd name are left out. `enable_picked` enables whatever needs nobody: one that was not found is looked
  for once more at the end, for it may lie in a repository that was read for another (`look_again`), and when GitHub's limit has come, only those go on that are
  enabled already; the same command goes on from there. Those that it gives back without a certain source (`$T/no_source`) the command tells of, the dialogue asks about. The command says first who was left
  out, then how it went with each, then why the rest was not enabled.
- **A skill that the person has pinned to a version in another installer** (`pinned`) is left out where all are meant, by `enable --all` and by "Choose
  all": the answer says to which version, and how to enable it after all. Named in a command, or chosen by its number, it is enabled, and the answer says
  once that it was pinned. A pin is what `gh skill install --pin` writes (`github-pinned`), or the `ref` that `npx skills add owner/repo#v1.0.0` writes down.
  But that one writes the branch too that stands in the address of a page, and a branch is no pin: git is asked which it is (`branch_or_tag`), which is
  not counted. If it is neither any more it "may have been pinned", and is left out as well; so it is, with the reason, where the host gave no answer, for which
  it is asked only once, or where the repository is not there or cannot be read: who wanted a version would lose it, who wanted none loses nothing. Of a skill that is enabled already none of this is looked at.
  The record of npx goes by the skill's name alone and outlives its folder. So whoever enables a skill is told of a pin only if the record is of the repository that
  it is updated from now; `enable --all` has to believe it, for there the source is not known yet, and after `disable --all` it leaves such a skill out again.
- **`status`, `disable`, `uninstall`** ask no host. How `disable` goes on after a break: `folders.md`, "What was broken off"; what
  `uninstall` takes out: `program.md`.

## Enabling and installing

- **`enable`** (`enable_one`): an address given to it says no more than which source is meant. **`install`** goes into the programs named,
  with `--for-all` into every one that has a folder here, or into those that a person has chosen, and does not ask whether something there may
  give way. What gives way, also when the skill was updated from another source until now: `folders.md`, "What gives way as a whole".
- **The way**: `name_new` finds the skill at an address, for both commands. For `install` `targets` then says into which folders it goes,
  and `survey` what lies there and what has to be done. `enable_it` does it, for every command and for the dialogue.
- **`enable_it` never asks.** What a person has agreed to is in `$T/gives` before it is called, as records of the state: `add` for a new
  place, the others for what gives way or is put right. The state keeps the agreement, with the hash of what was there, until it is done:
  the version may have to wait.
- **The latest version comes at once** (`fresh`) only to a skill that is not enabled from this very source yet and is put into a program
  now. Of one that is, a new folder gets the version that the others have, and nothing of the version that waits is looked at.
- **Is it enabled from this very source?** (`enabled_from_here`). The repository, its number and the folder have to be the same. Another
  folder there is another source, unless the author has moved the skill to it since the last check (`moved_here` asks the host). Ask here
  before anything follows a move by itself (`moved`, `find_now`): afterwards the skill would look like one from another source, and its
  version would not wait.
- **The skill is enabled from the address, but none is there any more**: `install` says so before it asks for programs, in the words of the
  daily check (`deleted`).
- **To look at the state of the skill in hand without touching what is in hand**: a process of its own that begins with `aside`. Lists of
  files and what is known of repositories are handed over both ways (`pass_on`), so they are not asked for twice. In the twin, which has no
  such processes, `Invoke-Aside` lets a block work on copies of `$X` and `$W`: what comes of it the block has to return. For one value of a state `noted` is
  enough (`Get-Noted`).

## How a skill is named and how it stands

- `exa-search (Universal, Claude Code) ENABLED`: so everywhere, by `where_they_lie` and `rows_of` or `row_of`. There is one switch for a
  skill: enabled, it is updated wherever it lies, and the brackets name all these places. `where_they_lie` goes over all folders: ask it
  once for a whole list.
- What else lies under its name is spoken of once: by a command in the line of `left_alone`, to a person in the question about programs.
- `outcome` says how it stands with a skill, `standing` the same as a sentence. `what_waits` has the words for a version that waits, for a
  skill and for the program itself (`own_news`). `asleep` tells whose task the scheduler will not start.
- A copy that somebody has taken away since the last check is not spoken of as damaged (`is_a_copy`), and if none is left (`none_left`)
  `status` says at once what it would say after the next check.

## The question about programs

`ask_where` asks it, for the dialogue and for `install`; how it goes: `dialogue.md`. `to_choose_from` makes its rows, and the list that
`install` gives to an agent.

- `to_choose_from` lets `targets` and `survey` find out all that `install` would do. So what a row says is what will be.
- A place with something else of the name counts as an empty one with a note. For a program that reads the shared folder the note names what
  gives way there too.

## The answer

- `what_happened` and `tell_it` make it, for one skill and for many; `closing` only sums it up. That nothing was changed is said too.
- What stands below the answer of `enable` and `install` comes from `ending` alone: what was finished of other skills, after a single one where to see how it
  goes, the program's name. So they return whether it went well. Only a refusal leaves at once (`die`, `unchanged`).
- `what_happened` goes by what `enable_it` has noted: what was to be done with each folder (`$T/to_do`), and where files have changed (`$T/did`).
- What had been broken off before is said too, by whatever command has finished it, a refusal included: with its own skill (`tell_moved`),
  or apart if it was another one (`done_before`, in `ending` and `die`).
- What was done for the program's own name is said once, when the first skill is enabled (`new_name`).
- With it, at the very end and once for each repository, goes that git will show what an update changes (`git_shows`).
- After the last skill was disabled the answer says that the program itself is still there, and how to delete it (`still_here`).
- Where `install` has put a skill, one of its name a folder deeper is named (`tell_deeper`; `folders.md`).
- **When no source was chosen** `unknown` tells an agent what the dialogue tells a person (`offers`): why not, and for each that comes into question what
  speaks for it or against it. The sentences that both need have one place each: `speaks_for`, `had_it_once`, `not_then`, `without_text`, `unlike_it`, `ONLY_SIMILAR`, and `doubt`, which the
  choice has set (`choice.md`). Every row of a proved one ends with its command; those that are only similar have their address alone,
  for only `install` takes such a one, and that replaces the copy. Before it comes `why_left`: what keeps the skill from being updated whatever one types.

## Texts

- Only `show` breaks a paragraph, on a screen, between words, where the window ends. In a pipe it stays one line.
- `say` turns the marks that keep a command or a path in one piece into blanks. So a text that is still to be told, in a file or a variable,
  is written by `note`.
- A command or a path goes through `how`, `short`, `shown` or `whole` (`Get-How`, `Get-Short`, `Get-Shown`, `Get-Unbroken`), which set these
  marks.
- **A name that somebody else has chosen**, of a file, a folder or a branch in a repository, goes through `shown`: one line of a sensible length, without
  colours or the like, and in quotes unless it is one plain word, for it could read like a sentence of ours. Behind a reason it stands after a comma: `it has a
  link in it, more`.
- Where a skill is updated is told by programs, not by folders (`programs_with`). A folder is named where somebody has to look or to do something there: files that are
  missing or differ, a copy that was left alone, the place to which something was moved.
- What the system itself says never stands alone: in the ps1 `Get-Refusal` says what ended a command, `Get-Said` a reason inside a sentence.
- **Why an address is no good** (`wrong` with `kind`): a sentence for people, and beside it a code by which the program knows what helps:
  `later` (no answer), `look` (at the address), `folder` (the address of the skill's own folder is needed), `other`. Whoever needs to know a
  reason adds a code: the program reads no sentence but those of its own note (`folders.md`) and the `up to date` of `outcome`.

## Commands to be copied

- Every text that shows one asks `how`. It is the command from the web while the program is not in its folder, or will leave it at the end
  because nothing is enabled yet. Do not change its spelling: `program.md`, "Easy to break".
- One that takes the place of the command just given is `how_again`: it keeps the `--safe-days` that was asked for.
- No command shown to an agent may replace anything that the text beside it does not name.

## Ctrl+C

- All that needs the network is downloaded before the skill is written down, so until then a break leaves nothing.
- From there until the files are in place, and while updates are being disabled, it is held (`hold`, `release`), and what was begun is
  finished.
- Only git's download (`from_remote`) may be broken off there: it changes no file of the clone, and `outcome` says "not finished" until the
  next start.
- The dialogue only notes the key: `dialogue.md`.
