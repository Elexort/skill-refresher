# Brief: what is changed after the report on antiviruses (Windows, the tests at GitHub, the documents)

You do this piece whole. Keep `state.md` in this folder. Report once. Where the findings come from: `../report.md`; read its points 1 to 4 first, the rest as you need it. The workflows that measured are in `../workflows/`.

## What for

The developer, 1 January 2027: «Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания». No antivirus that could be tried has raised an alarm. What is left are rules that companies use, and one real fault: where a company restricts PowerShell, the program fails with an error that
tells a person nothing.

## What is decided, and what waits

Points 1, 3 and 4 are decided: do them. **Point 2 and the weekly run in point 3 wait for the developer's word**: they have been asked today. Do everything else first and do not wait for it: if the answer comes while you work, you get it as a message; if it has not come when the rest is ready, report the rest, and you will be sent a message later. Nothing that depends on those two goes into a commit before that, notes on how you would do them go into your `state.md`.

1. **The language of PowerShell is asked as the very first statement** of `skill-refresher.ps1`, by means that the Constrained Language allows; the question that stands behind `$starts` today goes. Every command then ends with one plain sentence and not with PowerShell's "Cannot invoke method". If the program is installed already, the sentence goes on with how to take
   it off by hand, for `uninstall` cannot do it there: the tasks `skill-refresher.*` in Task Scheduler, the folder `~\.skill-refresher`, its entry in the user's PATH. The daily start stays silent. Yours: the exact words (as in `docs/commands.md`), the exit code without closing the session of somebody who has typed `irm … | iex`, whether `Write-Host` or another way.
   That README's command cannot say it there (PowerShell refuses `[scriptblock]::Create` before it has read us) stays so.
2. *(waits)* **`-ExecutionPolicy RemoteSigned` in place of `Bypass`**, everywhere: the task, both starters, `Start-Copy`, the hand-over to the installed copy. Our own file never has the mark of the web, so nothing more is needed, and the command line no longer asks for more than it needs. Where the program's folder lies on a share, by its address or under a drive letter, `Bypass` stays, for RemoteSigned refuses a file from a
   share whose name has a dot, and the updates would stop in silence: one place decides it, with this reason beside it, and nobody else asks. The task's form becomes `2`, so that every task is made anew once. The starters of before have to be known as ours (`Test-Starter`), and give way to the present ones at the moment when the tasks do. `docs/testing.md`, `docs/program.md` and `README.md` name `-ExecutionPolicy Bypass` here
   and there: go through them, README only if what it says is no longer true (then tell me the words, do not change it).
3. **The job `defender`** in `.github/workflows/test.yml`: on `windows-latest` and on `windows-11-arm`, a real Windows 11; with all 19 rules for attack surface reduction set to block, network protection on and the cloud's level High+, as in `../workflows/defender.yml` (after `Update-MpSignature` Defender's service is away for a moment: wait, then count that the rules are on, or the trial is worth nothing). *(Waits:)* and once a week by itself,
   because the verdict comes from Microsoft's cloud and changes without us; the weekly run starts this job only, not the whole suites.
4. **What stays as it is, and why**, goes into `docs/program.md`, "Easy to break": the task's form `conhost.exe --headless "…powershell.exe" … -File …` (every other way without a window is worse or refused, and Elastic's guard exempts just this one); the six words for which Windows marks our text as suspicious in its log (to write around them would be hiding). The lines for `docs/research.md` are ready in the report; put them in, shortened to
   what somebody will need and without what points to `work/` (the documents outlive it: how to measure again goes into `docs/testing.md`, and the workflows and `../rules/` that are needed for it to a place outside `work/`; propose which), and correct what the report says is out of date there. `docs/testing.md`: the job `defender` as it is then; what is not covered any more or still is not.

Not decided, not yours: the other antiviruses, a signature, a request to Elastic and Sigma, README's text.

## Tricky places

- The script runs from a file, by `irm … | iex` inside somebody's own session (no `exit` there, no preference changed), and by `[scriptblock]::Create`; PowerShell 5.1 and, from the web, 7. It is one block, so that half a download does nothing: the first statement stands inside it. The file is ASCII, no line over 160 letters.
- A session can be put into the Constrained Language by `$ExecutionContext.SessionState.LanguageMode = 'ConstrainedLanguage'`; find out how near that is to what App Control and AppLocker do (the report has both, with what was seen), and if a test in the suite can go by it. If it cannot, a measurement on a GitHub machine by `../workflows/control.yml` has to do, and the suite gets the part that it can.
- (With point 2) updates over the seam: 0.8.0 is in `main` and on the developer's computer from 3 January on. A run of 0.8.0 puts your version in place and goes on; the next run makes the task anew and brings the starters. Play this: installed by the 0.8.0 of `main`, renewed to yours, run, `status`, `disable`, `uninstall`, nothing of ours left behind, in `~\.local\bin` too.
- (With point 2) a starter that is running while it is rewritten; one that a person has changed is theirs and is not touched.
- The tests compare the texts of both scripts (`ONLY_PS` in `tests/test.py`).

## Frame

A worktree of your own, made from the branch `next`: `git worktree add -b after-antiviruses ~/source/repos/skr-after-av next`. Commit there; push that branch when the whole suite has passed here on Windows (`CLAUDE.local.md` of the main checkout: slow cores, `local/fast.py`, `local/on-copy.py`; `local/` is there, not in your worktree: copy a helper if it is bound to the checkout). GitHub's run of the branch
takes some 80 minutes and shows the changed job too. Merging is the lead's. In this checkout change nothing but this folder. Another agent changes `skill-refresher.sh` on the branch `proxy` and raises `VERSION` to 0.8.1 in both scripts, with the heading in `CHANGELOG.md`: leave those to it.
The developer's computer: never start the program with the real home folder, no `--real` and no `--only-real` on Windows here, no windows, nothing installed; its antivirus is off, so it proves nothing.
A review by a separate agent on Opus is part of the piece. Ask me (end your turn with the questions, after everything that does not depend on them) if one of the decisions above turns out to be wrong or much more costly than it looks.

## The report

As in the common rules. Besides: what a person in a restricted PowerShell sees, word for word, for each way of starting; with point 2, what Sigma's and Elastic's rules say of the new task (`../workflows/rules.yml` with the old and the new form, once) and what the updates over the seam showed; the sentence for README, if it needs one, in English and in Russian.
