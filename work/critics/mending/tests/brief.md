# The tests: what they would not notice, and why they are slow

Read `../common.md` first. Document of this part: `docs/testing.md`, whole. The findings with their proof: `work/critics/tests.md` (a critic spoiled the program on purpose and looked whether the tests notice), and `work/critics/architecture.md` for A-4, A-14 and A-15.

What it is for: four others mend both scripts right now, and two more pieces follow. Whatever the tests do not notice, nobody will.

## Yours

H-2, H-4, H-5, H-6, H-7, H-9, H-10, H-12, H-13, A-4, A-14, A-15, D-9. You change `tests/`, `docs/testing.md` and, if need be, `.github/workflows/test.yml`; the scripts only where a better test shows a fault that is a matter of a line or two, else report it. H-1 (when the daily start comes) goes with the scheduler and is not yours.

## Decided

- **First and by itself, because the others need it at once: A-4**, the check in `tests/names.py` for long names and for files of `$T`, and **A-15**, answers in a dialogue by a piece of the row's text. Commit these two, tell the lead in your `state.md`, and go on; the lead merges them ahead of the rest.
- H-2: `talk` looks whether the program has ended and whether answers were left over, for every scenario.
- H-4: the parts with the real GitHub are to be tried on macOS in every whole run. The machines there share an address, so the allowance of 60 is often used up. GitHub gives each run a token of its own with a much larger allowance; the program takes none and is not to. Think of a way by which the tests bring it in between (a small relay in `hosts.py` that passes the questions on to the
  real host and adds the token), and say what is then no longer tried; what README promises of the commands from the web is tried as it stands, without it. If a part was left out after all, the run is not green.
- H-12: a name or a flag that does not exist ends the tests with an error and the names that there are.
- A-14: a home with one enabled skill is made once and copied, where a scenario is not about enabling. Measure before and after, on Windows and in WSL.
- D-9: how to write a scenario, in `docs/testing.md`, as short as it can be: what there is, which one to copy, what has to be in it.
- A check that cannot fail (H-6) is mended or goes. For each that you change show by a spoiled script that it fails now.

## Where it is easy to go wrong

- Four others add scenarios to `tests/test.py` at the same time. Do not move or rename what is there without need, and merge `next` often.
- Faster must not mean less: the number of checks may fall only where you can say which one was for nothing.
