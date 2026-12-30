# Small faults of 0.6.0

Seen when every chain of events was tried (`tests/paths.py`; the chain stands beside the fault where there is one), by the builder and by the reviewers. On `7d1ce09`.

## What the program says or does

- a folder that is rightly left alone, because another skill was put into it after the person had agreed that it may give way: `status` does not name it, as it does in every other such case.
- `install` killed right after it has made the skill's folder, then `remove` or `uninstall`: the empty folder stays.
- macOS and Linux, a folder that may not be written to: `install` says that the former skill is still there, though the new one is in its place and only the person's new files wait beside it, and a complaint of `mv` is seen on the screen.
- `install` while git is missing, over a clone of this very skill: the clone is taken for another skill, and stays so when git is back.
- a clone of another repository gives way with commits of the person's that are pushed: nothing is lost, but the answer does not say where they are, as it does of a clone that stays.
- `add NAME` where another skill lies in the place of one that is on: "none of the copies … is from …", without what helps (`add` with an address).
- after a break in the middle of a replacement empty folders of the former skill stay in the new one.
- `add` with an address killed at the very end of a replacement, the person puts the former skill back by hand, then `add NAME`: files of the new one are written beside it (two places of 51 in Linux, eight of 38 on Windows; `other: on by address broken at 44, puts other there, on`).
- `install` killed before it has made its first folder, then `add NAME`: "is in no folder of a known program", though `status` says that it will be tried again and the next day's run installs it.
- after a break the answer does not say what was replaced.
- `remove` while another start holds the lock for more than 15 seconds: in sh the skill's state is thrown away, in PowerShell it is kept for the next command.
- a copy whose version is not found: a file of the person's own under the name of one of the skill's is replaced, and named as one that somebody had changed.
- a replacement killed half way and then given another source: files of the skill that had to give way stay beside the new one, and are named (`unknown: on by address broken at 30, other by address`).
- a version refused for a link in it: "it has a link in it, more", where `more` is the link's name; and one case in which the command that takes back stands twice in the answer.
- `add-all` ends with the code 0 where `add NAME` gives 1 for a skill that is refused.
- A pull request that the author has squashed: the person's own commits stay in their clone and are nowhere in the source, so the clone is not updated until they give the address.
- A damaged copy of which no file fits any version stays as it is while a version waits; the answer says so.
- PowerShell: an update that was broken off is finished by reading whole files into memory (`Complete-Broken`): with a file over 2 GB it cannot, and the folder stays as it was broken off until the next run gets there with the host.

## In the code

- `old`, `base` with `base_files`, and `own` say in three ways what a folder may have (the rework makes one of them).
- At a first `add` with an address the same history is read twice: for the proof, and for the likeness.
