# The way back and the collections: how they are to look

Agreed with the developer on 1 January 2027. Begun when what the critics have found is mended.

## Back to the version before

`skill-refresher rollback NAME`, and a row in the skill's menu in the interactive mode.

- It puts the version back that was there before the last update, in every program where the skill is enabled. One step only; a second call says that there is nothing further back. No list of versions: a skill need not have a number, and dates do not help anybody to choose.
- The files come from the host's history: the state has the commit before the last update (`changed OLD...NEW`). No copies are kept on the disk. Files that the person has edited are treated as at an update.
- The version that was left is not installed again; the next one is, after its wait (snap does so). Updates stay enabled. `status` says so. Whoever wants to stay at the old version for good disables the updates.
- To be thought out: how one gets the newest version after all (a row in the menu, `install` or `enable` once more); what a clone by git does; what if the host has lost the old commit.

Why: `work/release/completeness/report.md`, 2. The developer's own case: `browser-use`, whose new skill does not fit the installed program.

## `install` with the address of a collection

Today it refuses and lists the skills that are there.

- In a terminal: a numbered list as in the interactive mode, "Choose all" last, then the usual question about the programs.
- Without one: `install ADDRESS --skills pdf docx --for-all`; the words after `--skills` up to the next flag are skills, those right after the address stay programs. All skills of the collection: `install ADDRESS --all`, with programs or `--for-all` (`docs/commands.md`, "The commands": `--all` means skills in every command, and `parse` takes it after `install` already). If skills or programs are not named, the answer lists them and shows such a command.
- A skill that the author adds later does not come by itself: only what was chosen is installed.
- `enable` with such an address goes on refusing: `enable --all` is there for everything that is installed.

Others: `npx skills add REPO --skill NAME… | --skill '*' | --list`, `--all` is all skills for all agents; `update --discover` brings new ones (its `docs/commands.md`, 1 January 2027). A star would need quotes in a shell, so there is none here.

Why: `work/release/completeness/report.md`, 8.
