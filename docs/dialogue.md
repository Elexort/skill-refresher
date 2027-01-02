# The dialogue

For whoever changes what the program asks a person, or what is seen meanwhile. Who may ask at all: `ARCHITECTURE.md`, "Talking to a
person". How texts are written, a command is shown and an answer is made: `commands.md`. The names are those of the sh script; the twin
has the same parts. How to try it: `testing.md`, "A person at the terminal".

- **One place on the screen** (`wipe`, `took`; `Clear-Question`, `Add-Drawn`): an answered question stays while the program works, and whatever comes next
  takes its place. For this the lines written since the last result are counted, and nobody but these writes to the screen (`tests/names.py` looks for others):
  - *a result*, `say` (`Write-Out`): what has become of what the person asked for, done or not done and why. It stays for good; the question before it goes. It is
    what every text is that is written in the ordinary way, so one that somebody forgets to think about is never lost.
  - *a notice*, `notice` (`Add-Notice`): helps with the question that comes next, such as why an address is no good. It waits for that question, stands above it and
    goes with it. If a result comes first it is not shown at all: so nothing goes there that a person has to know without a question.
  - *the question*: its lines and rows, and `remark` (`Write-Remark`), under it, to a wrong answer. The help after `?` stands above the question from then on. The question
    inside the help takes the place of the one around it, which then comes back: there is never more than one on the screen.
- **Nothing of anybody else's is erased.** The count is kept too low rather than too high: a line of ours that stays does no harm. Nothing is erased, and
  all goes on one under the other, where the width is not known, is 20 or less, or has changed since the question was shown; where `TERM` is `dumb`, on macOS and Linux
  also where it is empty. What has scrolled out of the window stays above it. After a Ctrl+Z the question stays too, for others have written below it. Not known, and so not spared: what a program in the background writes while a question waits.
- **A question** (`question`, `row`, `under`, `reply`; `New-Question`, `Add-Row`, `$G.Ask`, `Read-Reply`): the only way to ask. It
  numbers the rows, reads one number, several, days or an address, repeats itself after a wrong answer and gives back "back" for
  -1, Esc and the end of the input; `help` names the function that explains the question to whoever types `?`. What is wrong with an address is a notice, and
  the question is asked once more. Each screen is a
  loop of its own in which "back" returns 1 to the one before it. Something new to ask copies `ask_days`, the simplest. The rows of a
  menu that is not always the same are written with `act`, and `acted` says which was chosen.
- **Into which programs** (`ask_where`; `Read-Where`): after the source, before the days (`where_and_days`); for several skills before the
  search, for that may take minutes; for an enabled one behind a row of its menu, for which no host is asked. The first line names where it
  is updated or will be. The rest are rows, and what one will replace there stands beside it; what nobody can choose, such as unfinished work
  in a git folder, stands above with the reason, and on the skill's own screen. Nothing of it is said once more at the end: whoever has not
  chosen a row has seen it. If no copy is from the source, every place is a row, and there is no "Nowhere else": nothing would be left to enable. Nor is it there where it would do the same as "back": from the menu of what is enabled already
  (`where_else`). For `install` of such a skill it is: files that are missing are put back then, and copies that have come since are taken up.
- **What was chosen** is in `$T/gives` (`into_wanted`), so that the present version comes at once, into the folders that had the
  skill too; else the new folder would be empty until the wait is over. "Nowhere else" and "back" leave nothing of it (`no_address`).
- **Several at once** (`enable_many`; the way itself, which `enable --all` goes too: `commands.md`): their sources are not known when the programs are asked about, so nothing is replaced then, and one line
  at the end says where a skill did not go. One whose source a person has to name, and of which no copy is from there, gets the question
  for itself (`source_of_one`). Those left without a source, skipped or not asked about any more, are named at the end (`undecided`).
- **The line that moves** (`busy`, `calm`; `Show-Busy`, `Hide-Busy`): `busy` says what is being done, and
  does nothing where nobody asks. `say` stops it, so that nothing lands in that line. Whatever may take
  more than a second sets its own `busy`. `leave` gives the terminal back as it was.
- **Which source** (`set_source`, `offers`): the sources found are rows. If different skills lie under the name, each row begins with the
  programs that have it, and a line above says why there is a choice (`docs/choice.md`).
- **The end** is said by `report_one`, or `report_row` for one of several, in the words of the commands (`tell_it`). It leaves out only what else
  lies under the name: that has been in the question.
- **An address that a person pastes** (`find_given`): only the skill in hand is looked for there, by its text, then by its name;
  from then on it is a source like one that the program has proposed. A source that an installer has written down is taken without a
  question, even if no copy is from there; whoever goes back from the next question is asked for another one.
- **Ctrl+C** (`note_break`, `heed_break`; `Suspend-Break`, `Resume-Break`, `Assert-NotBroken`): while files are put in place it is
  only noted; then the dialogue says how it went and leaves.
- On Windows the question reads keys itself, and a starter's or `iex`'s own PowerShell stays above the program: it must outlive a
  Ctrl+C (`Start-Copy`), or the prompt comes back while the program still writes.
