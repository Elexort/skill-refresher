# Completeness (M): what is missing, what is superfluous

## In short

- Looked at: README, the skill for agents, `SECURITY.md`, `docs/`, the texts of both scripts; 0.8.1 of the branch `critics`.
- By what means: a month played through in made-up homes (30 situations, most of them on Windows and in WSL), `tests/demo.py`, some 45 questions to GitHub about comparable tools, a few web searches. My own list stood before I read `work/release/completeness/report.md`.
- How it stands: the core is complete. A new computer, a new program, a skill wanted in one program only, leaving: all of this works. What is missing is almost all about **being told**. The program knows that a skill is dead, that it has been held back for weeks, when it was last changed; the person does not learn it, or only by opening that very skill.
- Most of it is a line or a few lines. Only two things are larger: taking a skill out of programs again, and private repositories.
- Votes are those of 1 January 2027, "82r 32c" = 82 reactions, 32 comments. They come from other tools, mostly with other users: they show that something is wanted, not that it is wanted here.

## Findings

**M-1 (2) Disabling updates forgets where a skill is from and how long it waits, and does not say so; afterwards it may not be possible to enable it again by its name.**
- *Who, when*: whoever pauses a skill, by a command or in the dialogue. It hits those who installed by an author's address from a little-known repository: the very road README offers to authors.
- *Seen* (both scripts): `install <PAGE> --all --safe-days 7`, `disable demo`, `enable demo` → "not found where it is from. If you know it: … enable <address of its page>". The dialogue: "Where to update demo from? It was not found." With the address it comes back with a wait of 2 days, not 7. The stand-in's catalogue did not have the skill; with one that the catalogue or an installer's record knows, the name is enough. The answer to `disable` is one sentence: "Automatic updates of demo are disabled. The skill itself stays where it is."
- *Elsewhere*: a pause is a thing of its own in snap (`refresh --hold`) and winget (pin: [winget-cli 476](https://github.com/microsoft/winget-cli/issues/476), 477r 109c).
- *Cost*: small. The answer of `disable` gives the command that goes back, with the address and the wait (a line or two; `disable_one`, `Disable-One`, and the dialogue's). Better, in addition: the address and the days stay in a small file of the program's and are read like an installer's record, which has to be proved anyway (`from_record`; some ten lines each).
- *Without it*: who pauses, loses. **Now.**

**M-2 (2) The first list of the dialogue says `ENABLED`, in green, of skills that get no updates.**
- *Who, when*: people, for whom the dialogue is the way in. There are no notifications, so this list is the one place where they would notice.
- *Seen* (both): the author removes the skill, a day later the list says "1) demo (Claude Code) ENABLED". The same for one whose last check was two months ago, with an error. Only whoever opens the skill reads "Its author has removed it …". For the one not checked, the dialogue does not say that it has been two months, not even there; `status` does. A task disabled in the scheduler is shown in the list, so the place exists.
- *Elsewhere*: a removed or renamed skill that is skipped in silence: [vercel-labs/skills 415](https://github.com/vercel-labs/skills/issues/415) (8r 4c, open). By `docs/research.md` 95 of the 600 most installed skills are no longer in their repository, so this is no rare case. Background failures: [homebrew-autoupdate 43](https://github.com/DomT4/homebrew-autoupdate/issues/43) (5r 5c), [201](https://github.com/DomT4/homebrew-autoupdate/issues/201) (4r 6c: only errors, no successes).
- *Cost*: a function (`rows_of`, `Get-Rows`): a few words behind the name for "removed by its author", "cannot be installed", "not checked since …". No notification, no new rule.
- *Without it*: updates stop and the program says they are on. **Now.**

**M-3 (2) Whoever takes a waiting version at once is left without the wait, and nobody reminds them.**
- *Who, when*: "the fix is out, I need it today". README gives two commands, `--safe-days 0` and then `--safe-days 2`. Whoever forgets the second has no protection from then on.
- *Seen* (both commands and dialogue in WSL): the answer is "Done. Brought to the latest version: Claude Code. New versions wait 0 days now, until now it was 2." No command to put it back. In the dialogue it is hidden under "Change how long they wait", and while a version waits the menu has no row for installing it. The skill for agents does not mention this way at all, so an agent will find `--safe-days 0` and leave it there.
- *Elsewhere*: VS Code's delay leaves the button "Update" working and the delay as it is ([vscode 342090](https://github.com/microsoft/vscode/issues/342090)).
- *Cost*: least: one sentence with the command behind "New versions wait 0 days now", and one in `SKILL.md`. Better for people: a row "Install the version that waits now" in the menu, which leaves the wait as it is (a function). The earlier report says that a flag `--now` was turned down; the sentence and the row need none.
- **The sentence now, the row with `way-back-and-collections`.**

**M-4 (2) "What has changed this week?" cannot be answered: nothing says when a skill was last updated.**
- *Who, when*: whoever's agent behaves differently since some day; whoever looks in after a month; an agent that is asked.
- *Seen* (both): three days after an update `status` says "up to date; … last checked 2027-01-01" and "the last update: https://github.com/…/compare/…", without a date. On GitLab there is no link at all (seen on Windows; by reading, Codeberg neither). Of a version that waits there is no link, on GitHub either, though the state has its commit (`waiting_at`) and the program's own waiting version does get one.
- *By reading*: the link compares the whole repository. For a skill in a busy collection that is a long page about other skills; `commits/<commit>/<folder>` would show the skill's own.
- *Elsewhere*: [flatpak 3685](https://github.com/flatpak/flatpak/issues/3685) "update should show version numbers" (89r 11c, open), [vscode 21583](https://github.com/microsoft/vscode/issues/21583) offer the changelog after an update (15r 18c), [41404](https://github.com/microsoft/vscode/issues/41404) "Last Updated" in the list (6r 5c, not planned).
- *Cost*: small: one key with the date in the state, one line in `status` and the skill's screen; the address of the folder's history per host. An old state has no date: then none is shown.
- **Now.** Without a log this line is the only trace that an update leaves.

**M-5 (2) After a bad update there is nothing to go back to.** Planned (`way-back-and-collections`); from my view it stands in the right place, before new users.
- *Seen* (both): after V2 came, V1 is nowhere on the computer. By hand it does work already: V1's files copied into the folder stay, `status` calls them edited, and the author's next version replaces them, which is just what one wants.
- *Worth adding to the plan*: (a) the same for a version that still waits: "not this one, the next"; today one can only disable. (b) Until it is there, `status` could show the page of the former version beside the last update, for the state has its commit (`changed`): a line.
- *Elsewhere*: [vercel-labs/skills 11](https://github.com/vercel-labs/skills/issues/11) (32r 8c, open) is about versions in general; for going back alone I found few votes: [vscode 103585](https://github.com/microsoft/vscode/issues/103585) 1r 4c.

**M-6 (2) Skills from private repositories and from a company's own server are not updated.**
- *Who, when*: a skill from a colleague. Probably the first thing that people at work will ask for.
- *Seen*: a clone of a private repository: "there is no public repository acme/private on github.com. Nothing was changed."; of a company's server: "not on GitHub, GitLab or Codeberg, so it cannot be updated". Honest and clear; README says it too, far down.
- *Elsewhere, the most wanted thing of all I looked at*: [vercel-labs/skills 381](https://github.com/vercel-labs/skills/issues/381) (82r 32c, done since), [162](https://github.com/vercel-labs/skills/issues/162) (16r 7c, done), [cli/cli 13277](https://github.com/cli/cli/issues/13277) for GitHub's company server (22r 6c, open), [vercel-labs/skills 411](https://github.com/vercel-labs/skills/issues/411) (9r 5c, done).
- *Cost*: large if the program holds a token, and it costs trust. There may be a middle way, **not tried**: only folders that are git clones, fetched by the person's own git with its own login, the wait counted from the first look, as is done already where a host has no log. Then no token is ever touched.
- *Without it*: such people do not use it for these skills; nothing breaks. **When somebody asks**, by the middle way first. Now: say "public repositories" in README's first list, when it is written anew.

**M-7 (2) What one command has put into ten programs has to be taken out of ten folders by hand.**
- *Who, when*: whoever tried a skill and does not want it, or wants it out of one program.
- *Seen*: no command, no row. By hand it goes well: deleted from `~/.claude/skills`, it stays away, and `status` names only the other (both the same by reading; seen on Windows). If it is deleted everywhere, its updates end by themselves after a month.
- *Elsewhere*: [cli/cli 13706](https://github.com/cli/cli/issues/13706) "Add gh skill uninstall/remove" (24r, open) is the most wanted of all 87 requests about `gh skill`; [vercel-labs/skills 1034](https://github.com/vercel-labs/skills/issues/1034) (36r 5c, done), [75](https://github.com/vercel-labs/skills/issues/75) (7r, done).
- *Cost*: medium. The means are there: a folder that gives way with nothing in its place (the record `out`, `see_out`), moved and not deleted. In people's heads: a third word beside `disable` and `uninstall`.
- *Until then*: the answer of `disable` names the folders in which the skill lies, so that an agent or a person can delete them: a line. **The line now, the command when somebody asks, but before other new commands.**

**M-8 (3) A skill whose author publishes every day never arrives, and nobody is told since when it has been held back.**
- *Seen* (WSL): an author who publishes once a day for 21 days; the folder still has the first version, and `status` says every day anew "a new version waits until <the day after tomorrow>". It reads as if it were about to come.
- That it is so is decided with reasons (`docs/research.md`, "How long to wait"), and I do not reopen the rule. What is missing is the sentence "held back since …: its author changes it before the days are over".
- *Elsewhere*: others have met it since: [dependabot-core 13691](https://github.com/dependabot/dependabot-core/issues/13691) "stops updating frequently released … when a cooldown is configured" (16r 3c, done), [pnpm 11165](https://github.com/pnpm/pnpm/issues/11165) take the latest that is old enough (29r, done), [vscode 342090](https://github.com/microsoft/vscode/issues/342090) (5r 1c, open).
- *Cost*: one key (since when the installed one has not been the latest), one sentence. With the row of M-3 the person can act on it. **Now, or with M-3.**

**M-9 (3) A first installation does not say how young the thing is.**
- *Seen* (WSL): `install` of a skill from a repository made this very day, and of a version pushed a minute ago: "Done. … The latest version is installed." Not a word in either.
- *Why it matters*: README and `SECURITY.md` say that a first installation comes at once and that one has to look whose skill it is. The program has asked the host and could say it. The false skills of December lay in repositories of the same day (`docs/research.md`).
- *Elsewhere*: [vscode 321136](https://github.com/microsoft/vscode/issues/321136) "Apply minimum release age delay to extension installs (not just auto-updates)" (43r 3c, open). The earlier report had half of this (its point 11, "how young the repository is"); it was not taken up.
- *Cost*: a sentence in the answer, only if the repository is younger than 30 days or this version younger than the wait: "This repository was made today" / "This version came out 1 minute ago". A question or two to the host. It tells and decides nothing; still a narrow sign, so **the developer's word first; then now.**

**M-10 (3) Where no systemd runs, a skill cannot be installed at all.**
- *Who, when*: containers, cloud sandboxes of agents, devcontainers, in which an author's command is run by a script.
- *Seen* (WSL, with a `systemctl` that finds no bus): `install … --all` → "updates in the background need systemd, and it is not running for this user. Nothing was installed.", code 1. Clear, and right for an updater. But README promises authors "You need no installer of your own", and here they do.
- *And on a server* (not tried, from systemd's ways): timers of a user run only while that user is logged in, unless lingering is on. What was missed is made up at the next login. Nothing in README, `docs/` or the answers says so, while the project's own trial turns lingering on (`tests/guards/unix.yml`).
- *Elsewhere*: no request about containers found at `npx skills`; it is wanted there as "restore from a lock file" ([549](https://github.com/vercel-labs/skills/issues/549), 50r 10c).
- *Cost*: two sentences in README: for authors, "in a container use `npx skills add`"; for servers, `loginctl enable-linger`. An installation without updates: **never**, that is another program. **The sentences with the new README.**

**M-11 (3) Whoever has no skill yet is sent away.**
- *Seen* (both by reading, run on Windows): the first start on a computer without skills says "No skills were found … Install a skill first, then start this again." This program can install one: `install <address>`.
- *Cost*: a sentence with the command, by `how`. **Now.**

**M-12 (3) The words that people bring along are answered by the whole help, without a word of what was wrong.**
- *Seen* (Windows): `update`, `update demo`, `upgrade`, `list`, `check`, `remove demo`, `--version`, `status demo`: each time the 20 lines of `--help` and code 2. Every other tool of this kind has `update`; and what it means here exists, `enable demo` checks at once, which nobody would guess.
- *Cost*: a first line above the help: "There is no command update: updates come by themselves. To check now: … enable <skill>", and "There is no command …" for the others; `--version` as everywhere. A few lines. No new commands. **Now.**

**M-13 (3) The program's own renewal cannot be held.**
- *Who, when*: a company, or a careful person who has read one version and wants to keep it. `SECURITY.md` is open about the risk, but the only answer is not to use the program.
- *By reading*: `renew` runs in every daily start, there is no switch.
- *Cost*: small in code; in risk larger: copies that stay old for ever, against "Does not go out of date itself". **When somebody asks.** I looked for no votes on it.

### What should go, or should not come

**M-14 (3) The offer to install the skill for agents is shown often enough; the planned monthly repetition is too much.**
- *Seen*: the help behind every `?` has the same paragraph "It is easier to leave this to an agent …" and a row for it, at every question; besides it is offered once after the first enabling (`ROADMAP.md`; that one I did not see myself). `ROADMAP.md`, `skill-offer`, adds a monthly question and a line for agents.
- "Must never bother anyone" is the project's own rule, and its own study has the case of a repeated offer that annoyed (workers-sdk 14116, 3r 10c, in `competitors.md`). Besides, an agent would pass the line on to the user in the middle of other work.
- *My word*: one line for an agent after the first `enable` or `install`, once; no month. It is the developer's wish, so **theirs to decide**, with this in view.

**M-15 (4) A task in the scheduler for each skill.**
- What for? That one can be switched off in the system's settings. `disable` does that, and I can think of nobody who would go there instead. The price: as many rows in the system's settings and as many starts a day as skills, and the code that looks after tasks that somebody has switched off.
- *Not tried, and worth a trial on GitHub's macOS*: macOS tells of every new background item by a message of its own, and people complain of repeated ones ([openclaw 200170](https://github.com/openclaw/openclaw/issues/200170), 1r 2c; [a long thread](https://forums.macrumors.com/threads/barrage-of-background-items-added-notifications.2377082/)). `enable --all` with twenty skills may bring twenty of them, and a new number in `TASK`, which has every task written anew, twenty more. That would break "no notifications".
- *Cost of one task for all*: medium to large now, more with every user. **Look at macOS with twenty skills first; change only if it does bring messages.**

**M-16 (4) Small things that say nothing new.**
- "A copy that somebody puts into another program's folder is found at the next daily check …" stands under every `enable`, also where nothing was changed. Once, at the first enabling, is enough.
- README has the command from the web a dozen times, differing in the last words. For the new README: once for each system, then what goes behind it.

### To see it again

Behind the recipe of `tasks/common.md`, with `t`, `h`, `r` as there:

```python
# M-1
h.do('enable', t.PAGE, '--safe-days', '7'); print(h.do('disable', 'demo'), h.do('enable', 'demo'))
# M-2, after h.do('enable', t.PAGE)
r.push({'skills/demo/SKILL.md': None}); h.daily(1); print(h.talk('1'))
h.edit(checked='2026-11-01', day='2026-11-01', error=' GitHub did not answer, or there is no network'); print(h.talk('1'), h.do('status'))   # in a fresh home
# M-3, M-4: a version waits; taken at once; then status
r.push(t.under('skills/demo', {'SKILL.md': t.md('demo', 'x', 'y')})); h.daily(0.1); print(h.do('status'), h.do('enable', 'demo', '--safe-days', '0'), h.do('status'))
# M-8
for i in range(21): r.push(t.under('skills/demo', {'a.py': f'v{i}'})); h.daily(1)
# M-9
t.world.repo('new/skills', t.under('skills/demo', {'SKILL.md': t.md('demo', 'x')}), age=0); print(h.do('install', 'https://github.com/new/skills/tree/main/skills/demo', '--all'))
# M-10, sh only: a systemctl that says "Failed to connect to bus" and ends with 1, in a folder in front in PATH (h.do(…, env={'PATH': …}))
```

## Asked for elsewhere, and rightly not here

| What | Votes | Why not |
|---|---|---|
| A list file from which all is restored | [283](https://github.com/vercel-labs/skills/issues/283) 58r, [549](https://github.com/vercel-labs/skills/issues/549) 50r, [683](https://github.com/vercel-labs/skills/issues/683) 17r (all vercel-labs/skills) | mostly for projects and teams; for a new computer copying the folders is enough, see "Held" |
| Skills inside projects | many of the same | they lie in the project's git; changing them in silence would dirty it. Never |
| Another branch or a tag | vercel-labs/skills 394 8r, 950 3r | the refusal is clear. When an author asks |
| Exceptions from the wait for trusted authors | [vscode 321151](https://github.com/microsoft/vscode/issues/321151) 36r | the days are set for each skill already |
| Commands before and after an update | [unattended-upgrades 55](https://github.com/mvo5/unattended-upgrades/issues/55) 7r, its most wanted | the program never starts files of a skill, and says so. Never |
| Not on battery, not on a metered line | homebrew-autoupdate 94, 3r 8c | some kilobytes a day. Never |
| `status` for machines (JSON, an exit code for trouble) | vercel-labs/skills 1057, 4r | agents read the text. When somebody asks |
| Switching a skill off without deleting it | [634](https://github.com/vercel-labs/skills/issues/634) 28r | a matter of the agent programs. But "disable" is the same word: an agent told "disable demo" may take this command for it; a half-sentence in `SKILL.md` would do |

## The earlier report (`work/release/completeness/report.md`): what was not taken up

- Its point 2 (a way back): planned now; the paragraph on doing it by hand was not written. See M-5.
- Its point 7: done in `status`, not in the dialogue. See M-2.
- Its point 11 (how young the repository is): not taken up, without a reason that I found. It should be; see M-9.
- Its point 12 (private repositories): "only if somebody asks". I agree, but the votes are far higher than it says. See M-6.
- Its question B (a signature apart from GitHub): open. Right to leave until there are users.
- The rest is done or in `ROADMAP.md`.

## Held

- **A new computer.** The home folder copied, even to a path with another user name and without the tasks: `status` says that nothing is updated and gives the command, `enable --all` brings all back, with the wait of 7 days (WSL; same path on Windows too). With the folders of skills alone `enable --all` finds the sources of those that the catalogue knows. README could say this in two lines.
- **A new program.** Three skills went into a Claude Code installed later by three answers, "Choose all" first. `enable --all` says which program lacks them.
- **A skill wanted in one program only**: `install` with its name; taken out by hand it stays out.
- **One wait for all**: `enable --all --safe-days 5` changes it for those that are enabled already, and says from what.
- **Leaving**: `uninstall` leaves the skills and nothing else, no folder, no task.
- **Refusals**: another branch, a collection, a private repository, a foreign server, a short form `maker/skills`: each says what is wrong and that nothing was changed.
- **An edited file, a file put back by hand**: as README says.
- The list of programs, the three hosts, the two commands `enable` and `install`: I found nobody who would want less.

## Meant, and still odd

- The rows of sources show installs and stars (the stranger's "250,000 installs, 70,000 stars" below the author's 10,200), while README and `SKILL.md` say that neither tells anything. "The first to publish this version" stands beside the right one, but the larger numbers catch the eye.
- A removed skill stays "enabled" for ever, for its author may bring it back. Hence M-2.

## Not looked at

- macOS: nothing was tried there. M-15 needs it: twenty skills, `enable --all`, a picture of the screen.
- A real server without a login, and a real container: M-10 rests on a stand-in and on what systemd's guides say.
- Chains on Codeberg; the dialogue with PowerShell 7.
- Forums such as Reddit; snap's and VS Code's discussions outside their issues. Two web searches about how people keep skills in step brought mostly advertisements.
- Real people. Whether M-1 to M-4 are missed as much as I think, `real-use` will show.
