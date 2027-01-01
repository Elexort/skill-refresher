# State of the piece "antiviruses" (worker's working memory)

Started 1 January 2027, 11:07. Result: `report.md` here. Workflows that measured: `workflows/` here. Nothing of the checkout outside this folder is changed.

- Worktree for the temporary branches: the scratchpad's `av-worktree` (remove at the end: `git worktree remove`), branches `try-av-…`, each with one workflow, pushed by the scratchpad's `av/push.sh NAME`.
- Raw data (logs, evtx, rule sets, scripts that look at them): the scratchpad, folder `av/`; WSL: `/tmp/av`. Not kept.
- Limit: 8 jobs at once until 13:45, then 15.

## Branches pushed, to be deleted with their runs
try-av-rules (53109274246), try-av-control (53109413403, 53110102349 cancelled, 53110158614), try-av-defender (53109795998), try-av-unix (53110407584, 53111304148), try-av-odds (53110833639, 53111277968). Look with `gh run list` for all that begin with try-av-.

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

## Left
odds.yml again (clipboard, s4u), unix.yml again (macOS), defender.yml again (servers with the ASR rules on); which single word marks the text (log); a copy with RemoteSigned through the whole life; the renewal and a file with the mark of the web under Smart App Control; report; clean up.
