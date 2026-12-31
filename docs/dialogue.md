# The dialogue

For whoever changes what the program asks a person, or what is seen meanwhile. Who may ask at all, how texts are written and how a
command is shown: `ARCHITECTURE.md`, "Talking to a person". The names are those of the sh script; the twin has the same parts. How
to try it: `testing.md`, "A person at the terminal".

- **A question** (`question`, `row`, `under`, `reply`; `New-Question`, `Add-Row`, `$G.Ask`, `Read-Reply`): the only way to ask. It
  numbers the rows, reads one number, several, days or an address, repeats itself after a wrong answer and gives back "back" for
  -1, Esc and the end of the input; `help` names the function that explains the question to whoever types `?`. Each screen is a
  loop of its own in which "back" returns 1 to the one before it. Something new to ask copies `ask_days`, the simplest. The rows of a
  menu that is not always the same are written with `act`, and `acted` says which was chosen.
- **Into which programs** (`ask_where`; `Read-Where`): after the source, before the days (`where_and_days`); for several skills before the
  search, for that may take minutes; for an enabled one behind a row of its menu, for which no host is asked. The first line names where it
  is updated or will be. The rest are rows, and what one will replace there stands beside it; what nobody can choose, such as unfinished work
  in a git folder, stands above with the reason, and on the skill's own screen. Nothing of it is said once more at the end: whoever has not
  chosen a row has seen it. If no copy is from the source, every place is a row, and there is no "Nowhere else": nothing would be left to enable.
- **What was chosen** is in `$T/gives` and `bring` (`into_wanted`), so that the present version comes at once, into the folders that had the
  skill too; else the new folder would be empty until the wait is over. "Nowhere else" and "back" leave nothing of it (`no_address`).
- **Several at once** (`enable_many`): their sources are not known when the programs are asked about, so nothing is replaced then, and one line
  at the end says where a skill did not go. One whose source a person has to name, and of which no copy is from there, gets the question
  for itself (`source_of_one`). Those left without a source, skipped or not asked about any more, are named at the end (`undecided`).
- **The line that moves** (`busy`, `calm`, `tell`; `Show-Busy`, `Hide-Busy`, `Write-Out`): `busy` says what is being done, and
  does nothing where nobody asks. Whatever is written meanwhile goes through `tell`, or it lands in that line. Whatever may take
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
