# What the program says, and one way for many skills

Read `../common.md` first. Documents of this part: `docs/commands.md` and `docs/dialogue.md`, whole; `work/way-back-and-collections/design.md`, for what is built on your part next. Given by the lead.

What it is for: the answer of a command and the dialogue are all that a person or an agent sees of the program; there is no log and no notification. Critics who played first-time users and agents got lost where an answer is silent, untrue, or the same twenty lines for every mistake.

## Yours

A-6, A-8, A-10, A-11, D-4; F-1, F-2, F-4 to F-8, F-10 to F-13; G-2 to G-5, G-8, G-9; M-1 to M-4, M-7 (the folders named by `disable`), M-8, M-11, M-12, M-14, M-16; O-5, O-10, O-11; T-3, T-4, T-7, T-8, T-9; W-5, W-6, W-7; E-9. From the finished pieces: what `../plan.md` names under "Left over" for `answers`.

Each finished piece has brought new sentences, written plainly and not gone over as a whole: `report.md` of `hosts`, `memory`, `drift`, `source` and `computer` lists them as they stand on the screen (in the main checkout, `work/critics/mending/<name>/report.md`, not in git; of `hosts` see `docs/commands.md` and the scripts). You see to it that they speak one language: one thing by one word, the same case in the same sentence, wherever it is told.

## The order

1. The structure, before any text: one loop for many skills, whoever asks and whoever reports (A-6); one place for the end of a command (A-8); `enable_it` with its inputs named and one word in place of three flags (A-10); what is repeated by hand (A-11); in the `.ps1` a table of what belongs to the work on one skill (A-4's rest). No answer changes by it: the tests show that. Commit it apart, and have it reviewed before you go on: `install` of a collection will be a third caller of that loop.
2. The answers of commands. 3. The dialogue. 4. The offer of the skill.

## Decided

- **A command written wrongly** (T-4, O-5, G-5, M-12): one line that names the word that was not understood and what would be right, and that nothing was changed; below it how this one command is written. The whole help only where there is no such command. Words that people bring along are answered by what they mean here: `update`, `upgrade`, `check` (updates come by themselves, once a day; to look now: `enable <skill>`), `list` (`status`), `remove` (this program removes no skill; `disable` ends its updates), `--version` (`status` tells it; the developer wants no such flag). No new commands, and `status` takes no name.
- Names of skills, and the host and the flags in an address or a command, are taken whatever the case of their letters, on both systems (W-5, W-6); a full stop at the end of an address is not part of it (O-10).
- **Many at once** (T-3, F-2): for each skill what came of it. Nothing that was asked for is left out without its name and the reason, in the dialogue neither; "Nothing was changed" is never said where something was.
- **`disable`** (M-1, M-7): the answer gives the command that enables the skill again, with its address, and the days if they are not the usual ones; and it names the folders in which the skill stays. Nothing is kept of a disabled skill: the developer's word of December.
- **The list in the dialogue** (M-2): a skill that is enabled and gets no updates says so in its row, behind ENABLED, in a few words and not in green: removed by its author, cannot be installed, not checked since a day. The reason in full is on its own screen, as `status` tells it; so is a file that was moved away (F-6). One function says how a skill stands, for the list, the screen and `status`.
- **The day of the last update** is kept in the state and told by `status` and on the skill's screen (M-4, G-8), with the address of the history of the skill's own folder at its host, on all three hosts. An older state has no day: then none is told.
- **A version held back again and again** (M-8): since when, and why: its author changes the skill before the days are over.
- **`status`** names in one line the skills that are installed and not updated (G-3). "Not finished" is only what the program goes on with by itself; what waits for the person is told as such, with what to do (T-7).
- **One rule for the wait, the developer's word of 2 January: `enable` always waits, `install` never does** (F-4, F-5, M-3, M-9, G-2). `enable`, and whatever the dialogue does without installing anywhere, brings the latest version only when it has lain at its host for the days of the wait, as today. `install` with an address brings it at once into all programs that have the skill from this source, enabled or not, and leaves the wait as it is set; today it lets a version wait if the skill is enabled already (`fresh` in `enable_it`, "If the updates of the skill are enabled already" in README). So this is also the way to a new version now: the usage text says it in these words, and nothing of ours advises `--safe-days 0` for it any more. No row "install now" in the dialogue, no flag, no sentence on how young a first installation is: the developer has declined all three.
- In the dialogue "Install into other programs", for a skill that is enabled while a version waits, stays as it is: the new place gets the version that the others have, and the newer one goes on waiting (the developer's word of 2 January: whoever chooses this row wants the skill in one more place, not a newer one). The answer says which version came and until when the newer one waits.
- The help at "How many days" says what 0 does, truly.
- **The help behind `?`** (F-1, F-11): a number means there what it means in the question: the list stays in sight, and the row that installs the program as a skill comes behind its last number; where the number is itself the answer (days), that row is not there. Nothing is installed before a question that names the programs.
- **Empty Enter does nothing**, by the developer's word; only say "Type a number" (F-12).
- **Installing something new** stays a command: no row in the dialogue for it (the developer's word of 31 December). Where no skill is found, and in the help at the list, a sentence says that the program can install one, with the command (F-7, M-11).
- **Where else to install it** (F-8): a line names the programs of this computer that read the shared folder; what becomes of one that is not listed. `install` with the name of an enabled skill answers with the command that is right, its address filled in.
- **Under every `enable`** the sentence on copies put into other folders stays, for each agent is a new one; not where nothing was changed (M-16).
- **Lists** (W-7): skills by name, whatever the case; repositories by installs, then by stars as numbers, then by name.
- `TERM=dumb`: no colours, no line that moves (E-9).
- **The offer of our own skill** (`ROADMAP.md`, `skill-offer`; M-14): once a month, by the developer's word, against the critic's. While no program of this computer has the skill: in the dialogue as a question after something was done; to an agent as one line at the end of what `enable` and `install` answer, with the command and the request to ask the user first. The day of each of the two is in the program's own state.
- A file list cut off by the host is told as too many files; an empty repository, and one closed by law, as what it is.

## Where it is easy to go wrong

- Every text is a promise in every case in which it comes: go through the cases of each before you write it, and through both systems. One thing by one word: the words are in `docs/commands.md`.
- People read it: plain, short, no sentence that only soothes. An agent reads it too, mostly a weak one, and copies commands as they stand: each command on a line of its own, from `how`, whole.
- The developer has shaped the dialogue: what it asks, the order of the questions, `ENABLED` once at the end of a row, `-1` and Esc for back, numbers in rising order, the next question in the place of the last. None of this changes.
- A question never comes to an agent: no command but `install` in a terminal without a program asks anything. The monthly offer is a line for it, not a question.
- The state gets a key or two: the form stays 2, and a state without them is whole (`load`, and the comment that explains the keys).
- The help stays one screen. Whatever you add to it, take something out.

## Result

As `../common.md` says. In the report every new or changed text as it stands on the screen, old beside new, sorted by where it is seen: the developer is shown them in their own language.
