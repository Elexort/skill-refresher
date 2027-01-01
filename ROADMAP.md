# Roadmap

Items stand in the order in which they will be taken up. The developer's plan of 1 January 2027: in 0.8.x everything is mended and added that can be found without real users; 0.9 gathers cases of real use; then a new README; then 1.0.

## first-real-use

The developer has the program on their own computer since 31 December 2026 (0.7.0), with `exa-search` enabled and a wait of 1 day. 0.8.0 is in `main` since 1 January 2027 and has to come there by itself two days later: look whether it did, for its own renewal
has only been tried on GitHub's machines. After two weeks look whether an update of a skill came and whether anything bothered them. `browser-use` next, if its new version suits the installed program. Not `unity-cli`: that skill is built into Unity's own
tool and is renewed with it.
If the program often says that nobody could be chosen because of a collection with too many files: such a one matters only if its repository is
older than the time since when the found one has had the skill. For a source that gave no answer this is done already.

## antiviruses

The developer's word of 1 January 2027: «Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания». First what the guards of a computer make of the program, and which trait of it each alarm comes from (`work/antiviruses/brief.md`); then what is changed is
agreed with the developer and goes out as 0.8.x. With them: tell Microsoft of the false alarm about a command from the web (`docs/research.md`), have the files looked at by the many antiviruses of virustotal.com, and whether the job `defender` runs once a week, for its verdict
changes without us (GitHub writes them a mail when it fails, and stops such jobs after 60 days without activity).

## proxy

Version 0.8.1, macOS and Linux. Where the internet is reached only through a proxy, the scheduler starts the program without the shell's variables: a skill can be enabled and is never updated, and nobody is told. The developer's idea of 1 January 2027: the
daily start goes directly first; if that fails, and a terminal has once had such a variable, it asks the user's own shell for the address of today, and only if that names none it goes by the last one seen. So a new address does no harm, and one with a password need not be
kept. Windows needs nothing: .NET goes by the system's settings. `work/proxy/`.

## critics

0.8.x. A wave of critics over the whole program, each with a view of its own (`work/critics/brief.md`), then the mending of what they find, cut into pieces by the part of the program, each looked at once more by the critic who found it. What changes what the program does or promises is decided by the developer.

## for-all

0.8.x, with the texts, and before an author copies our command into a page. The developer's word of 1 January 2027: `--all` means all skills in every command, as in `enable --all` and `disable --all` today, and "into all programs" is `--for-all`. So `install ADDRESS --for-all` in place of `install ADDRESS --all`, in both scripts, README (the Russian one too), `SKILL.md`, `docs/commands.md` and the tests. `install` with
`--all` and the address of one skill then names no program: the answer lists them and says `--for-all`; nothing is guessed. Today the skill has to explain the double meaning to agents; that sentence goes.

## skill-offer

0.8.x, together with what the critics say of the dialogue and the texts. The program offers to install the skill about itself for agents only once, in the interactive mode, after the first skill has been enabled there; a command never speaks of it. The developer's word of 1 January 2027: offer it once a month. While no program has the skill: in the interactive mode as a question after something was done, and
to an agent as one line at the end of what `enable` and `install` answer, with the command and the request to ask the user first. The day of each of the two is written into the program's own state.

## way-back-and-collections

0.8.x, when what the critics have found is mended (moved here from 0.9 by the developer on 1 January 2027, so that 0.9 adds nothing new). A skill can be put back to the version before the last update, by a command and by a row in its menu: the version left is not installed again, the next one is (so does snap). `install` with the address of a
collection lets one choose from it, or takes all.

## real-use

Version 0.9. Other projects and people begin to use the program: `read-page` first, which the developer sees to themselves. What comes up is gathered and mended before 1.0. What an author has to know: the program only puts files in place, a skill that needs something done after an update has to say so itself. From here on there are users besides the developer, so the name stays (their word of 31 December 2026).

## readme

Before 1.0, in a session of its own that the developer starts: README is written anew. First a skill for writing READMEs is looked for; the result has to attract people and use what a page at GitHub can show. What it says now is true, and stands in Russian in `work/release/readme/readme-ru.md`.

## release

Version 1.0.0, after `real-use` and `readme`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. Run `--only-real` once a week on all three systems, for the hosts' answers that we go by are described nowhere.
From 1.0 on a tag for each version, and a test that begins with the script and the state of the one before. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is out since 1.13.0 (29 December 2026),
switched off by default, and nothing in it starts by itself; if it learns that too, discuss with the developer whether releasing still makes sense.
Topics for the repository. README says that the commands and flags in it go on working in all of 1.x.
README in Russian, for the developer to read whenever it changes: `work/release/readme/readme-ru.md`.
**The name has to be settled before it**, for authors will copy the command with the address into their pages. The developer's conditions: short; it begins with the word that comes to mind first in a terminal, `skill`, and Tab offers the rest; not like all the others; no hint that something has to be pressed.
Known (31 December 2026): "skill refresher" is first of all a course that brushes up one's own skills; `skill-autoupdater` is one letter away from `skill-autoupdate`, somebody's package on npm for nearly the same; `keep-skills-updated` was offered and not taken.
No way over from the old name is written: until the release there will most likely be no users but the developer, who takes the old copy off by `uninstall` (an installed copy looks for itself by the file's name). If there are users by then, the name stays: their word of 31 December.
