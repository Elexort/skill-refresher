# State: `--for-all` and the new text of our skill

Finished and reported: commit 6e6f849 on branch `for-all`, pushed. Nothing is under way. What is left is the lead's: review of the report, merge into `next`, the version and `CHANGELOG.md`.

Checked on 6e6f849: the whole suite on Windows (2087 passed, 0 failed, 1 skip), in WSL (2111, 0 failed) and in WSL with `bash-3.2` and `original-awk` (2111, 0 failed); the 510 chains of `tests/paths.py` with "install" in their name or steps, none odd; GitHub's run 53149108894, all jobs passed (the job `defender` on ARM only at its second start: at the first it hung until its time limit).
