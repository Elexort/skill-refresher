# State of the piece "antiviruses" (worker's working memory)

Started 1 January 2027, 11:07. Result: `report.md` here. Workflows that measured: `workflows/` here. Nothing of the checkout outside this folder is changed.

- The temporary branches `try-av-…`, their runs and the worktree are deleted.
- Raw data (logs, evtx, rule sets, scripts that look at them): the scratchpad, folder `av/`; WSL: `/tmp/av`. Not kept.
- Limit: 8 jobs at once until 13:45, then 15.

## Findings so far (the raw logs are in the scratchpad)
- YARA (YARA-Forge 20261227 core 5086, extended 10833, full 11838 rules; signature-base 2026-12-25, 754 files; Elastic's 1076 files): silent, but one rule of the full set alone (SECUINFRA_SUSP_Scheduled_Tasks_Create_From_Susp_Dir, quality 25, its condition lacks brackets: any script with Register-ScheduledTask and -Action). ClamAV 1.4.6, daily 28228, PUA on: silent; controls found. XProtect (macOS 26.7.3, built-in 330 rules, v5377 498 rules): silent.
- Sigma by Hayabusa 4.7.0, windows-2025, the whole life, all logs on, Sysmon: README's command: nothing of its own (the high rule for `irm ... | iex` hits uv, Deno, pnpm, Scoop). The scheduler's start: 1 high (experimental), 4 medium by `conhost --headless` + PowerShell, 1 medium by `-ExecutionPolicy Bypass`. Script text: some medium of little weight.
  Variants: RemoteSigned takes one rule away; without conhost the conhost rules go, but a window flashes, and Elastic's rule for PowerShell with a file under C:\Users started by the scheduler fires.
- Elastic, all scenes evaluated (1053 rules; 230 EQL that need fields we do not have and 109 ES|QL left out): SIEM "Proxy Execution via Console Window Host" (high 73) on our task; "Scheduled Task Created by a Windows Script" (medium) at registration; Elastic's endpoint rule exempts exactly `--headless` + PowerShell + `-File`. "Binary Masquerading via Untrusted Path", "Program Files Directory Masquerading", WSL, root certificate: they fire on everything there, also where nothing of ours ran: faults of the evaluation or noise of the machine. Others: uv and Deno give "Suspicious Windows Powershell Arguments", uv an endpoint rule more; we do not.
- Linux (Sigma 163 rules, Elastic 730): medium "Suspicious Curl File Upload" and Elastic's "Potential Data Exfiltration Through Curl" (medium) on our POST to git-upload-pack: `--data-binary @file` (skill-refresher.sh l.433, l.916); medium "Suspicious Curl Change User Agents" (`-A`); "Shell Pipe to Shell" (curl | sh); "Disable Or Stop Services" (systemctl disable).
- Smart App Control really on (Windows 11 25H2 ARM): command by cmd, starter, task, disable, uninstall pass, FullLanguage; it blocked Git's own bash.exe. Not tried: renewal, a .ps1 with the mark of the web.
- App Control with a company's policy, AppLocker for scripts (both Constrained Language): README's command fails with PowerShell's raw "Cannot invoke method..." before our text; from a file the script fails raw at l.138, so the plain message at l.4806 is never reached. Installed first: every command raw, the task silent with result 0. Nothing left behind when it was there first.
  The check as the first statement of the script: the plain text comes by -File and by `irm | iex`, not by [scriptblock]::Create (fails before the script is read).
- Policy AllSigned before: plain message. After: PowerShell's own error by name, the task silent with result 0 (conhost swallows the code), uninstall impossible. Policy RemoteSigned: everything works.
- Defender (signatures 1.469.66.0): 56 of 56 on windows-2025 (ASR rules were not on there, a fault of the trial), 56 of 56 on windows-11-arm with 19 of 19 ASR rules blocking, cloud levels up to ZeroTolerance. Silent everywhere; EICAR found.
- PowerShell's own log with a fresh Windows's settings: Windows marks our text as suspicious (4104, Warning) at every start: install 114 records 2.6 MB, first start of a day 56/1.3 MB, a start that ends at once 36/1.3 MB; the log holds 15 MB, so some ten starts fill it. Without Bypass alone: the same. Without Bypass, MemoryStream, Add-Type, ExpandString, Cryptography, TransformFinalBlock: none.
- others.md, other-antiviruses.md: research by two agents, done.
- 0.8.0 is in main since about 12:00: README's command gets it.

- Clipboard (windows-2025): DefenderSessionHelper.exe is there and running; README's commands copied in Edge arrive whole, Defender silent. But the control (`powershell -c "irm ... | iex"`) was silent too: proves nothing.
- S4U task by an ordinary user: "Access is denied" (an Interactive one is registered).
- remote.yml: RemoteSigned in all 5 places, fresh Windows 11 policy (Restricted), installed from a marked file: whole life with renewal passes; fails on \\127.0.0.1\c$ and a drive letter for it, passes on \\localhost\c$. Smart App Control on, as the program is now: whole life with renewal passes.
- macOS (eslogger with `set -m`): only Elastic's "Potential Data Exfiltration Through Curl"; gone on Linux's log when the body stands in the command.
- Defender again on windows-2025, 19 of 19 ASR rules on: 56 of 56 on both machines, silent, control found.
- Jobs of 53109795998 (2022 ×2, arm 1) and 53111277968 (clipboard arm) hang for half an hour without a log, also after a cancel: machines lost by GitHub, force-cancel asked for at 12:29.

- Defender on Server 2022 ×2 and Windows 11 ARM ×2 (signatures 1.469.66/.68, 19 of 19 rules on): 56 of 56 on each, silent, control found. So 7 machines with all rules on.
- The clipboard trial on ARM hung twice: left to a person.

## Done
report.md is written; the way to hold the rules against logs and files is kept in `rules/`. What is left needs a decision or a person: report.md, points 3 and 5. Next, if asked: the changes of point 3.
