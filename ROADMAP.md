# Roadmap

Items stand in the order in which they will be taken up.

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

## way-back-and-collections

Version 0.9.0, the last before the release. Not begun before the developer says so: 0.8 is to be tried for longer first, and what is mended meanwhile goes out as 0.8.1, 0.8.2 and so on (their word of 1 January 2027). A skill can be put back to the version before the last update, by a command and by a row in its menu: the version left is not installed again, the next one is (so does snap). `install` with the address of a
collection lets one choose from it, or takes all.

## release

Version 1.0.0, after `way-back-and-collections`; the developer decides. The repository has been public since December 2026, for the free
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
