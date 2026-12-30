# The dialogue

For whoever changes what the program asks a person, or what is seen meanwhile. Who may ask at all, how texts are written and how a
command is shown: `ARCHITECTURE.md`, "Talking to a person". The names are those of the sh script; the twin has the same parts. How
to try it: `testing.md`, "A person at the terminal".

- **A question** (`question`, `row`, `under`, `reply`; `New-Question`, `Add-Row`, `$G.Ask`, `Read-Reply`): the only way to ask. It
  numbers the rows, reads one number, several, days or an address, repeats itself after a wrong answer and gives back "back" for
  -1, Esc and the end of the input; `help` names the function that explains the question to whoever types `?`. Each screen is a
  loop of its own in which "back" returns 1 to the one before it. Something new to ask copies `ask_days`, the simplest.
- **The line that moves** (`busy`, `calm`, `tell`; `Show-Busy`, `Hide-Busy`, `Write-Out`): `busy` says what is being done, and
  does nothing where nobody asks. Whatever is written meanwhile goes through `tell`, or it lands in that line. Whatever may take
  more than a second sets its own `busy`. `leave` gives the terminal back as it was.
- **An address that a person pastes** (`find_given`): only the skill in hand is looked for there, by its text, then by its name;
  it counts like that of a command. If the program itself proposes a source, `judge` says which copies are not from there, and
  only a person may have them replaced (`agree`).
- **Ctrl+C** (`note_break`, `heed_break`; `Suspend-Break`, `Resume-Break`, `Assert-NotBroken`): while files are put in place it is
  only noted; then the dialogue says how it went and leaves.
- On Windows the question reads keys itself, and a starter's or `iex`'s own PowerShell stays above the program: it must outlive a
  Ctrl+C (`Start-Copy`), or the prompt comes back while the program still writes.
