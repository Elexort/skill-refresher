# What the hosts are asked, and what their answers are taken for

Read `../common.md` first. Document of this part: `docs/hosts.md`, whole; `docs/research.md` for what is known of each host.

What it is for: a host that is silent, refuses, is asked wrongly or answers nonsense must never pass for "no", and the person has to be told which it was: "did not answer, or there is no network" stands today for half a dozen other things.

## Yours

- O-2 and H-3 (one cause), R-3, R-4, R-5, R-6, E-2, C-14, O-8, R-10, A-5, H-8, E-8, D-3, D-11.
- L-4 is not yours: it goes with a decision about the scheduler.

## Decided

- An answer with code 200 that does not hold what was asked for is no answer: for every question, in one place as far as that can be done (`web`/`Send-One`, `many`/`Send-Many`), not by a check in each caller. An empty answer where there may be nothing is a "no" only if the host's form of an empty answer is recognised.
- A skill whose author has removed it is looked at again each day, also if the repository has no new commit. This must not cost a counted question a day for each such skill; if it cannot be had for nothing, say what it costs.
- R-3: the question about a folder at Codeberg is mended (the entry has the form that works).
- R-4: repositories with SHA-256 are not supported; the answer says so, in one sentence, and nothing is blamed on the network.
- R-5, R-6: one place notes that a host refuses for too many questions, and until when. If a host's silence keeps the program from choosing, the sources that are proved are shown with their commands, and it is said who was silent or refused.
- E-2: with a curl that cannot ask several at once as we need it, the questions go one after another. A job of `test.yml` with such a curl, if the suite can run there in less than half an hour; else only the scenarios about the network.
- C-14, O-8: a file that is not what its checksum says, and one that is too large, are said to be that.
- R-10: what is asked for comes compressed where the host and curl can, and a list that has been fetched is not fetched again in the same start.
- A-5: the second download goes by the same way as all other questions.
- H-8: a scenario in which Windows goes through a proxy, or the reason why there can be none.

## Where it is easy to go wrong

- The stand-in for the hosts (`tests/hosts.py`) answers as we believe that the hosts do. Where an entry says how a real host answers, the stand-in learns that first. Codeberg, GitLab and GitHub are asked from GitHub's machines only, by a trial branch that holds a workflow of its own (`docs/testing.md`, "Traps"), deleted afterwards.
- macOS's curl over HTTP/2 hangs with many files at once (`TOGETHER`); curl before 7.66 has no `--parallel`.
- The text of the question stands in curl's command and not in a file, and the words of the Windows command are as they are, because of antiviruses: `docs/research.md`, "Guards", before you change how anything is asked or started.
- Other menders change `choose`, `from_record`, `locate`, `ranked` (`source`) and `settle`, `look` (`drift`) at the same time.
