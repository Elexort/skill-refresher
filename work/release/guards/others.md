# What computer guards have made of comparable programs (web research, 2027-01-01)

Marks: **[R]** read on the page (for long issues: opening and some comments); **[S]** only a search result's title or snippet.
Counts are lower bounds from keyword searches of each tracker, not a census. Stars = GitHub stars today, a rough size of use.
Nothing was run or tested; no claim here comes from our own antivirus trial.

## 1. Per program

| program (stars) | reports found, period | guard and detection | trait alarmed at | outcome / what helped | links |
|---|---|---|---|---|---|
| Scoop (25k) | ~6, 2020-2026 | Defender AMSI; Bitdefender Heur.BZC.ZFV.Boxter; Sangfor/Google/Ikarus "Trojan.PowerShell"; McAfee | `iwr get.scoop.sh \| iex` blocked as script content; a post-install script; its own `autoupdate.ps1` on VirusTotal; a third-party `scoop-search.exe` | maintainer: false positive, exclude Scoop's folder; some engines dropped it; 2026 PR to tell users "blocked by antivirus" | ScoopInstaller/Scoop #4097 2020-08 [R], #4385 2021-06 [S], #6002 2024-06 [R], #6108 2024-08 / PR #6829 2026-11 [R], #6590 2026-01 [R] |
| Chocolatey (12k) | ~2, 2020 | AMSI (McAfee installed) | `iex DownloadString(install.ps1)` | users: download the script first, then run it | chocolatey/choco #2132 2020-10 [R], #2072 2020-07 (a package) [S] |
| uv (94k) | ~10, 2025-2026 | Bitdefender Heur.BZC.PYV.Boxter; Defender Phonzy.A!ml; ESET "PUA blacklist" of the download URL; Kaspersky PDM; company EDR | `irm\|iex` install; unsigned `uvw.exe`; new release URL; locking of files while scanning | Bitdefender fixed after a user's report the same day; binaries signed since 0.12.12 (2026-09), maintainers say it will not immediately end false positives; umbrella issue says "report to your vendor" | astral-sh/uv #13553 2025-05 [R], #15011 2025-08 [R], #16518 2025-10 [R], #10336 2025-01 (signing) [R], #20792 2026-07 [R], #22456 2026-10 [R], #20906 2026-08 [S] |
| Bun (98k) | ~6, 2025-2026 | ESET Win64/Filecoder.ABZ (twice); Defender Wacatac.H!ml; Norton | the exe / release zip of a new version | exclusions; closed as duplicates | oven-sh/bun #28711 2026-03 [R], #21952 2025-08 [S], #26820 2026-02 [R], #19155 2025-04 [S] |
| Deno (109k) | ~7, 2020-2026 | Defender; Defender Cloxer; Avast; Norton MD:HttpRequest-inf | `install.ps1`; exe; URLs in a README | "report to the antivirus maker"; the install.ps1 report has no replies | denoland/deno #36087 2026-07 [R], #36729 2026-08 [S], #33549 2026-04 [R], #4820, #6739, #18922 2020-23 [S] |
| mise (38k) | 1 alarm + AV file locks, 2026 | Defender **on Linux**, Trojan:Win32/Cloxer | the self-updated binary | no fix stated; accepted by SignPath Foundation, certificate pending (2026-12); retries added for files held by AV on Windows | jdx/mise #15497 2026-11 [R], #16727 2026-12 [R], PRs #14703, #15138 2026-10 [S] |
| pnpm (37k) | 2 threads (one with 23 comments), 2023-2026 | Defender Wacatac.B!ml; AVG FileRepMalware | PowerShell installer's downloaded file / exe | closed "not something pnpm can fix"; **docs now recommend npm on Windows** because Defender may block the exe | pnpm/pnpm #7064 2023-09 [S], #7303 2023-11..2026-09 [R]; pnpm.io/installation [R] |
| oh-my-posh (24k) | ~3, 2021-2022, none later | unnamed antiviruses | the exe/installer | docs mention AV only for slowness (exclusions); winget is the main way | JanDeDobbeleer/oh-my-posh #767, #1361, #2142 [S] |
| Topgrade (5k) | nothing | - | - | - | tracker searched "virus", "Defender", "antivirus" |
| winutil (69k) | ~6, 2023-2026 | AMSI "script contains malicious content"; Defender Wacatac.H!ml; BitDefender | the script itself (it tweaks Windows, so not comparable) | latest release / "old copy" | ChrisTitusTech/winutil #612, #1742, #2088, #2907, #3125 [S], #4120 2026-02 [R] |
| rustup (7k) | rare, 1-2 | Defender Wacatac.B!ml | `rustup-init.exe` | definitions update | rust-lang/rustup #4238 2025-03 [R], #3228 (unsigned installer) [S] |
| fnm / volta (28k / 13k) | 1-2 each | Defender Randet.A!plock; SmartScreen | exe; signed msi without reputation | fnm: gone within a month; volta: signed but "not enough reputation yet" | Schniz/fnm #1007 2023-07 [R], volta-cli/volta #942 2021-02 [R], #1867 2024-08 [S] |
| Claude Code (161k) | none found for the installer itself; ~3 for the running tool | Defender FileFix.BBA!MTB; Sabsik.EN.A!ml | a long composed `pwsh -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command …` line (process launch blocked); a zip in %TEMP% | Sabsik one gone within 12 h (signature update); installer docs mention only AV locking files, and EDR/AppLocker allow-lists | anthropics/claude-code #90706 2026-08 [R], #118660 2026-12 [R]; code.claude.com/docs/en/troubleshoot-install [R] |
| Codex CLI (141k) | ~10, 2026 (mostly the agent's commands and helper exe) | Defender Commando.A!ml, ClickFix.*!MTB, FileFix, PowhidSubExec.B; McAfee Real Protect-PSL `rp-fileless` | installer: command line `pwsh -ExecutionPolicy Bypass -c …irm…\|iex`; McAfee: the (downloaded) install.ps1, also when run with `-File` | mostly open | openai/codex #49734 2026-09 [R], #36118 2026-07 [R], #31419, #32343, #44913, #49672 [R], #52604, #66175, #71737 [S] |
| Cursor CLI | 1 forum thread + mentions, 2026 | Defender Commando.A!ml | copied install command (`powershell -c "irm…\|iex"` from cmd per a third party); the installed CLI then quarantined | staff: ML false positive; run `irm … \| iex` directly in PowerShell; restore from quarantine | forum.cursor.com/t/…/168461 2026-08 [R, partly S] |
| OpenCode (238k) | ~30, 2025-07..2026-09, burst 2026-01 | Defender Wacatac.H!ml; Kaspersky; SmartScreen; Smart App Control (event 3077) | unsigned Bun-built exe and DLLs extracted to %TEMP% | **full code signing** (v1.3.4, 2026-03): maintainer expects no more warnings; one report in 2026-09 | anomalyco/opencode #8510 [R], #7592, #7919, #10493, #26587, #49047 [S] |
| Gemini CLI (110k) | 2, 2026-02 | Defender (Mac), VirusTotal | bundled clipboard helper binaries | - | google-gemini/gemini-cli #18981, #20687 [S] |
| Ollama (192k) | ~5, 2024-02 wave, little since | Defender, Kaspersky, Bitdefender | Windows installer exe | none found about `install.ps1` | ollama/ollama #2519, #2664, #2684, #2855, #6342 [S] |

Smaller projects whose **one-liner** was blocked (the most comparable class; all 2025-2026):
- Laravel: `powershell -ExecutionPolicy Bypass -c "irm …\|iex"` -> Defender (Threat ID 2147852719, on the command line), Kaspersky (download), uBlock Origin (the docs page). laravel/rust #101, 2026-12-01 [R]
- posit-dev/air #418, 2025-10: Defender for Endpoint "ClickFix" in a company; binaries signed 2026-02, maintainer "hopeful" [R]
- ahujasid/mcp-for-blender #401, 2026-10: Commando.A!ml on the command line [R]
- reason-machines/reason-network #186, 2026-11: `irm … \| iex` -> AMSI Trojan:PowerShell/TermFix.SC [R]
- microsoft/aspire.dev #306, 2026-01: Bitdefender Boxter on `irm\|iex`; dotnet/aspire #14203: they now sign the script (closed; no word on whether alarms stopped) [R comments of #14203, S #306]
- timwessels/thoughtborne-windows #348, 2026-12: only the `powershell -c "irm…\|iex"` form is hit, the same line typed in an open PowerShell is not [R]

## 2. PowerShell started hidden or by Task Scheduler

- winget-autoupdate (2k stars), the closest analogue. Used `wscript invisible.vbs`: AppLocker blocked the unsigned .vbs (#514, 2023-12) [R], VBScript deprecation (#465, 2023-11; a third-party run-hidden exe was feared to trigger AV/EDR) [R]. Today its user-context tasks are **`conhost.exe --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File …`** (`Sources/Winget-AutoUpdate/config/WAU-MSI_Actions.ps1`) [R]. No antivirus report about conhost in its tracker (searched "conhost"). Its other AV reports are about the release zip/.lnk (#590, 2024-03, ~14 engines; #832, #540, #519) [R #590, S rest].
- Scoop auto-update tasks, Topgrade schedules, PowerShell-profile updaters, BurntToast tasks: **nothing found**.
- `conhost --headless` is named by detection rules:
  - Sigma "Powershell Executed From Headless ConHost Process", 2024-07-23, level medium, false positives "Unknown"; it matches `--headless` + `powershell`. https://github.com/SigmaHQ/sigma/blob/master/rules/windows/process_creation/proc_creation_win_conhost_headless_powershell.yml [R]
  - Splunk "Windows ConHost with Headless Argument", since 2023-11-16, any `--headless`. splunk/security_content `detections/endpoint/windows_conhost_with_headless_argument.yml` [R]
  - Elastic "Proxy Execution via Console Window Host", since 2025-08, **severity high**: `--headless` + powershell/cmd/script/http/… It has **hand-written exclusions for winget-autoupdate** (so its tasks did match) and OpenSSH. elastic/detection-rules `rules/windows/defense_evasion_indirect_exec_conhost.toml` [R]
  - FortiSIEM has a rule of the same name as Sigma's [S].
- Why: malware uses exactly this in scheduled tasks. Huntress 2024-07 (`conhost --headless powershell …` tasks) [S] https://www.huntress.com/blog/fake-browser-updates-lead-to-boinc-volunteer-computing-software ; TA397 2025-06 [S]; GhostWeaver 2026-03 [S]; Kimsuky 2026-08 [S].
- False-alarm rate: **no measured rate found**. VirusTotal blog 2026-10-27: 947 sandboxed files with `conhost.exe --headless` since 2026-09-01, "part of that is legitimate software" (terminals' pseudo-consoles) https://blog.virustotal.com/2026/10/process-trees-in-livehunt-yara-rules.html [R].
- **No report found of a consumer antivirus alarming at `conhost --headless` as such** (silence, not proof). These are EDR/SIEM rules; one small project documented in advance that EDR may flag its tasks (glunk-works/claude-workbench #1018, 2026-10 [R]).
- Other start forms that did alarm: hidden JScript launcher by wscript from a task -> Defender ObfusScript.A!ml, quarantined (mrd1234/watchhub-comms #254, 2026-10 [R]; the files were in %TEMP%); `-EncodedCommand` scheduled health check (openclaw/openclaw #138224, 2026-09 [S]); `schtasks /Create` of a watchdog -> Commando.A!ml (digitalhabits/dh-blocker #155 [S]).

## 3. `irm | iex` since ClickFix

What changed in guards:
- **Microsoft Defender now watches the clipboard**: `DefenderSessionHelper.exe` detects malicious commands copied from web pages before they are run; remediation rolling out to all Defender Antivirus devices, due by end of 2026 (Ignite post, 2026-11-17 [R]) https://techcommunity.microsoft.com/blog/microsoftthreatprotectionblog/ignite-2026-what%E2%80%99s-new-in-endpoint-security/4573835
- Detection names seen on commands/installers: Trojan:Win32/Commando.A!ml, Trojan:Win32/ClickFix.*!MTB / SA!A, Trojan:PowerShell/TermFix.SC, FileFix.BBA!MTB (sources above); Microsoft's own blog also lists Behavior:Win32/SuspClickFix.*, VirTool:Script/AmsiSuspClickfix.B (2026-12-08 [S]).
- Two different layers: (a) the **command line of a new process** is judged (`powershell -c "irm…|iex"`, "Affected resource: CmdLine"), before anything is downloaded; (b) **AMSI** judges the downloaded script text (reason-network, winutil, WithSecure on Win11Debloat #312 2025-09 [R], McAfee on Codex).
- macOS 26.4 (2026-03): Terminal warns on paste ("Possible malware, Paste blocked" only for people who rarely use Terminal; "Malware Detected"/"Malicious Script Blocked" for known malware). https://support.apple.com/en-us/127377 [R]
- uBlock Origin blocks ClickFix-looking commands on docs pages (laravel #101 [R]).
- Windows Terminal: multi-line/large-paste warning, not content-aware; a one-line command does not trigger it (Tom's Guide 2026-03 [S]; learn.microsoft.com Terminal docs [S]).

Recommended spelling today (docs read 2027-01-01 [R]):
- `irm URL | iex`: Scoop, Deno, Claude Code, Ollama, winutil.
- `powershell -c "irm…|iex"` (the form most often hit): uv and Codex (with `-ExecutionPolicy ByPass`), Bun (without).
- pnpm: `Invoke-WebRequest … | Invoke-Expression`, but recommends npm on Windows. Chocolatey: `Set-ExecutionPolicy Bypass -Scope Process -Force; …; iex (…DownloadString(…))`. oh-my-posh: winget.
- Signature block present in today's install script: Codex, Ollama, Chocolatey. Absent: Claude, uv, Bun, Deno, pnpm, Cursor, Scoop, winutil (I grepped the files).

Did anyone change the command because of antivirus? Among the large ones, **none found** (their docs still print the forms above; history not checked). Small ones, in different directions: to the bare in-shell form (thoughtborne #348, planned); from "save .ps1 to %TEMP%, `-ExecutionPolicy Bypass -File`" to in-memory `[scriptblock]::Create` because Kaspersky flagged the former (Alishahryar1/free-claude-code commit ca137a7 [S]); from one-liner to download-then-run to avoid AMSI (labsai/EDDI commit 5268d8c [S]); a `.cmd` fallback for Cortex XDR (herdrdev/herdr PR #3133 [S]). So **no spelling is known to be safe**. Nothing found specifically on `powershell -Command "& ([scriptblock]::Create((irm …)))"`; since it starts a new process whose command line holds the URL, it is presumably in class (a) (my inference, untested).

## 4. What helps free projects

- **Report the false positive to Microsoft**: https://www.microsoft.com/en-us/wdsi/filesubmission, "software developer"; sign in to track [R]. Microsoft: **no allow-list programme for developers**; consistent signing helps identify the source; dispute via the form's developer contact. https://learn.microsoft.com/en-us/defender-xdr/developer-faq [R]. So a verdict is per file; nothing promises it holds for the next version. **No official turnaround time found.** A command-line detection has no file to submit (noted in thoughtborne #348 [R]).
- Other vendors: a user's report to Bitdefender was resolved the same day (uv #13553 [R]). No other data on times.
- **SignPath Foundation** (free) https://signpath.org/terms.html [R]: OSI licence, no proprietary parts, maintained, already released, documented; **verifiable reputation**; built automatically from the repository, **manual approval of every release**, MFA, a "Code signing policy" section and privacy statement on the home page, uninstall offered, system changes announced. Publisher shown is SignPath Foundation. It signs `.ps1/.psm1/.psd1` (`<powershell-file>` + `authenticode-sign`, docs.signpath.io/artifact-configuration/reference [R]). Small projects are being refused for lack of stars/forks/outside mentions (2026: i999rri/GhosttyWin32 #46, Arsarneq/docent #72, a V2EX post [S]). mise was accepted and still waited for its certificate (2026-12 [R]).
- **Azure Artifact (Trusted) Signing**: $9.99/month Basic (5,000 signatures), paid subscription; **individuals only in the US and Canada**; organisations in a short list of countries. https://learn.microsoft.com/en-us/azure/artifact-signing/quickstart [S]
- **Certum Open Source**: EUR 49 cloud, 25 code only, 69 set with card and reader. https://shop.certum.eu/code-signing.html [S]
- Does signing a `.ps1` change verdicts?
  - **Smart App Control: yes, it matters.** It blocks downloaded (Mark-of-the-Web) `.ps1` files from the shell and checks signatures of scripts that engines load; unsigned and unknown = blocked. https://textslashplain.com/2026/04/28/smart-app-control/ [R], https://learn.microsoft.com/en-us/windows/security/application-security/application-control/smart-app-control [R]. Several projects say SAC also puts PowerShell into Constrained Language Mode, which breaks .NET calls in unsigned scripts [S, not confirmed in Microsoft docs - worth a test on a SAC machine].
  - AppLocker/WDAC "signed scripts only" policies: signing is what makes it run [S Microsoft docs; R WAU #514].
  - **Defender AV (AMSI, command line): no demonstration found either way.** Command-line verdicts precede the download, so a signature cannot affect them (inference).
  - SmartScreen: nothing found about scripts run via `irm | iex`.
- **winget: not possible for a .ps1-only program** - "Scripts are expressly disallowed as installers" (microsoft/winget-pkgs doc/Policies.md [S, quoted]); portable type takes only .exe (winget-cli #5237, #6038 [S]).
- **Scoop**: Main bucket wants a well-known developer tool (about 500 stars / 150 forks), no elaborate install scripts [S, ScoopInstaller/Main README]; otherwise Extras (their criteria) or one's own bucket. A Scoop install does not get past SAC (basecamp/hey-cli install docs [S]).

## 5. macOS and Linux

- `curl … | sh`: **very few guard reports found** compared with Windows.
  - macOS XProtect "Malicious Script Blocked": unsloth's `curl … | sh` installer, 2026-11, killed because a dependency spec (`transformers==5.13.1`) read as an address on Apple's Safe Browsing list; fixed by changing the version (unslothai/unsloth #18699 [R]). Afterwards Terminal also refused to paste the command.
  - XProtect script check killing an agent's shell commands (can1357/oh-my-pi #23179, 2026-12 [R]); false positives on unsigned binaries (openai/codex #24246, #31377, 2026 [S]).
  - EDR: Jamf Protect has "SuspiciousCurlCommand" (curl piped into an interpreter) https://learn.jamf.com/r/en-US/jamf-protect-evaluation-guide/SuspiciousCurlCommand [S]; Elastic has a pipe-to-shell rule for containers [S]. No honest installer reporting such a company alert was found.
- launchd agents whose program is a shell script: macOS names a background item after the **first program argument**, so it shows as `sh`/`bash`, often "unidentified developer" (rustdesk/rustdesk PR #16879, 2026-11 [R]); users ask why "bash" appeared (apple.stackexchange.com/questions/478292, 2025-01 [S]). RustDesk's fix: start the signed binary directly.
- BlockBlock alerts on any new persistence item by design (https://objective-see.org/products/blockblock.html [S]); LuLu: nothing found.
- Linux: **ClamAV: nothing found**; systemd user units/timers: nothing found. One alarm from Defender for Linux on a downloaded binary (mise #15497 [R]), none on a shell script.
