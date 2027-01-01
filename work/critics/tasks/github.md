# Trying things on GitHub's machines

The project's repository is public, so the machines are free; everything there can be read by anyone, the logs too. **Nothing that could be used to attack a user of the program goes there.**

- A branch of its own for each trial, `try-critics-<view>-<word>`, pushed from a repository of its own in your temporary folder, never from the main checkout or the worktree:
  `python -X utf8 local/critics/tools/take.py <tmp>/gh` ; then in it delete everything in `.github/workflows/` and put your one workflow there; `git init -q -b try-critics-…`, `git add -A`, `git commit -q -m "Trial [try-critics]"` with the last line `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`, and `git push -q <address> HEAD:refs/heads/try-critics-…`. The address: `git -C ~/source/repos/skr-critics remote get-url origin`.
- The workflow: `on: push: branches: [try-critics-…]`, `permissions: contents: read`, a `timeout-minutes` for every job, and `strategy.max-parallel` that keeps to your share of machines. What a job finds it prints, or hands over as an artifact (`gh run download`).
- There a machine is thrown away afterwards: there you may start the program as a person does, with the real home folder and the real scheduler. On Linux a session for systemd first: see `.github/workflows/test.yml`.
- Without a login a machine has 60 questions an hour at GitHub for its address, and the address is shared. `${{ github.token }}` may be given to your own scripts, not to the program.
- Look at the run by `gh run list --branch …`, `gh run view … --log-failed`; wait in a loop as `common.md` says, with at least 30 seconds between two questions.
- When the trial is done: `gh run delete <id>` for its runs, `git push <address> --delete try-critics-…`. Say in your file under which names you ran something and that it is deleted.
- Other agents use the same repository at the same time: touch only branches and runs that you have made.
