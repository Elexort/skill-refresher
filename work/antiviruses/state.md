# State of the piece "antiviruses" (worker's working memory)

Started 1 January 2027, 11:07. Result: `report.md` here. Workflows that measured: `workflows/` here. Nothing of the checkout outside this folder is changed.

- Worktree for the temporary branches: the scratchpad's `av-worktree` (remove at the end: `git worktree remove`), branches `try-av-…`, each with one workflow, pushed by the scratchpad's `av/push.sh NAME`.
- Raw data (logs, evtx, rule sets, scripts that look at them): the scratchpad, folder `av/`; WSL: `/tmp/av`. Not kept.
- Limit: 8 jobs at once until 13:45, then 15.

## Branches pushed, to be deleted with their runs
try-av-rules (53109274246, done, artifacts taken), try-av-control (53109413403 done; 53110102349 cancelled; 53110158614 app-control and applocker anew), try-av-defender (53109795998, runs). try-av-probe is deleted.

## Findings so far
- YARA (YARA-Forge 20261227 core 5086, extended 10833, full 11838 rules; signature-base 2026-12-25, 754 files): silent, but one rule of the full set alone (SECUINFRA_SUSP_Scheduled_Tasks_Create_From_Susp_Dir, quality 25, its condition lacks brackets: any script with Register-ScheduledTask and -Action). ClamAV 1.4.6, daily 28228, PUA on: silent; controls found.
- Sigma by Hayabusa 4.7.0, windows-2025, the whole life, all logs on, Sysmon: README's command: nothing of its own (the rule for `irm … | iex`, high, hits uv, Deno, pnpm, Scoop). The scheduler's start: 1 high (experimental), 4 medium by `conhost --headless` + PowerShell, 1 medium by `-ExecutionPolicy Bypass`. Script text: some medium of little weight.
  Variants: RemoteSigned takes one rule away; without conhost the conhost rules go, but a window flashes, and Elastic's rule for PowerShell with a file under C:\Users started by the scheduler fires.
- Elastic: SIEM rule "Proxy Execution via Console Window Host" (high 73) fires on our task; Elastic's endpoint rule exempts exactly `--headless` + PowerShell + `-File`.
- Smart App Control really on (Windows 11 25H2 ARM): command by cmd, starter, task, uninstall pass, FullLanguage; it blocked Git's own bash.exe.
- Policy AllSigned before: plain message. After: PowerShell's own error by name, the task fails in silence with result 0 (conhost swallows the code), uninstall impossible. Policy RemoteSigned: everything works. AppLocker for scripts after: starter and script blocked, the same silence; before: to be measured anew.
- PowerShell itself marks our script as suspicious (4104 at level Warning): written to the log at every start also with logging off? To measure: count and size per start.
- others.md, other-antiviruses.md: research by two agents, done.

## Left
unix.yml (Linux auditd, macOS eslogger, XProtect's own YARA rules); app-control, applocker; defender's results; rules2: default logging, S4U task, clipboard watcher of Defender; report.
