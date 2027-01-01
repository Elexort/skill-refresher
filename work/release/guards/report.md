# What the guards of a computer make of skill-refresher

*Of its proposals 1 to 6 are done (0.8.1); 7 and 8 wait for the release (`ROADMAP.md`). What measures lies in `tests/guards/`, what holds for long in `docs/research.md`, "Guards".*

Since then `defender.yml`, `control.yml`, `rules.yml`, `unix.yml` and all of `rules/` lie in `tests/guards/`; `workflows/` has the two that are not needed again.

Measured on 1 January 2027 with 0.7.0 and 0.8.0 (0.8.0 came into `main` meanwhile; the places that matter are the same in both). Nothing of the program was changed. What others have met: `others.md`. What can be tried with each other
antivirus and what the websites' terms allow: `other-antiviruses.md`. What measured: `workflows/`, and `rules/again.sh` for the rules held against our files and the logs. Words: an *alarm* stops or deletes something or tells the person; a *near-alarm* is a rule that only reports, as companies have them.

## In short

- **No antivirus that could be tried has raised an alarm at anything of ours**: Windows Defender at its strictest, ClamAV, Apple's XProtect, and, but for one careless rule, the large public sets of YARA rules.
- **Near-alarms, in companies only.** On Windows the start by the scheduler, `conhost.exe --headless … powershell.exe`: one rule "high" of Sigma's (experimental), one of Elastic's, and five "medium". No other way of starting without a window is better. On macOS and Linux one "medium" of Elastic's: our question to the git host looks like
  a file being sent away; that one can be taken out.
- **The harm that is really there is not an alarm but silence**: where a company restricts PowerShell after the program has been installed, updates stop without a word, and each command answers with an error of PowerShell's that says nothing. The program's own plain sentence for this case can never be reached.
- **Not tried: every other consumer antivirus.** Each wants a licence accepted, some an account. This is the largest gap, and only a person can close it.

## 1. Guard by guard

Our things: **W** the command from the web, **F** the files, **T** the scheduler's start, **D** what the program does (network, PATH, tasks, folders, renewal, uninstall).

| guard, version | tried on | what it said |
|---|---|---|
| Windows Defender, platform 4.18.26110.10, signatures 1.469.66 and .68; cloud level Default, High, High+, Zero tolerance; `workflows/defender.yml` | W in six ways, F, T, D | **silent, nothing refused**: 7 machines (Windows 11 25H2 ARM 3, Server 2025 2, Server 2022 2), 56 steps on each, README's command started 168 times. All 19 rules for attack surface reduction set to block, network protection and controlled folders on. A test virus was found on each. That the 19 rules were set was checked, not that each of them works on a server; on an eighth, a server without those rules, the same; three more gave no log (GitHub lost them), one broke off by a fault of the trial |
| Defender's watch over the clipboard (`DefenderSessionHelper.exe`, there and running); `workflows/odds.yml` | W, copied from a page in Edge | on Server 2025 both of README's commands arrive whole, nothing said. **But it proves nothing**: `powershell -c "irm … \| iex"`, which Defender refuses when it is started, was let through as well. On Windows 11 ARM the trial hung twice |
| Smart App Control, truly on, Windows 11 25H2 ARM; `control.yml`, `remote.yml` | W by `cmd /c`, F with and without the mark of the web, T, D with the renewal | all passes; PowerShell keeps its full language. It blocks Git's own `bash.exe`, so nothing can be said there from Git Bash |
| YARA-Forge 2026-12-27: core (5,086 rules), extended (10,833), full (11,838) | F | core and extended silent; full: one rule of quality 25 on the .ps1, `SECUINFRA_SUSP_Scheduled_Tasks_Create_From_Susp_Dir`. Its condition lacks brackets, so it hits every script with `Register-ScheduledTask` and `-Action` |
| signature-base 2026-12-25 (754 files); Elastic's YARA rules 2026-12-31 (1,076 files) | F | silent; controls found |
| ClamAV 1.4.6, daily 28228, heuristics and unwanted programs on | F | silent; control found |
| XProtect, macOS 26.7.3, its own rules (330) and v5377 (498) | F; the whole life played | silent, no event of XProtect's about us |
| Sigma 2026-12-31, by Hayabusa 4.7.0, all logs and Sysmon on, Windows Server 2025; `rules.yml` | W, F, T, D; for comparison uv, Bun, Deno, pnpm, Scoop, Git | **W: no rule of its own.** T: 1 high, 5 medium. Text of the script: 6 medium of little weight. Point 2 |
| Elastic's rules 2026-12-23 and 2026-12-31 on the same events (1,053 rules; 343 more could not be evaluated, most of them look at call stacks) | the same | T: 1 high ("Proxy Execution via Console Window Host", 73). Making a task: 1 medium. Elastic's own guard on the computer has that same rule, but exempts exactly our form: `--headless`, PowerShell, `-File` |
| Sigma (163, on processes and files) and Elastic (730 rules) for Linux, on auditd's log; `unix.yml` | `curl … \| sh`, F, timer, D | 2 medium of Sigma's and 1 of Elastic's on our questions to the host; 1 medium on `curl … \| sh`, 1 on `systemctl disable` |
| Sigma (75) and Elastic (487 rules) for macOS, on eslogger's log | the same with launchd | Elastic's one on our questions; else only low ones of no meaning |
| A company's App Control, and AppLocker for scripts (both put PowerShell into the Constrained Language) | there before the program, and after it | the program cannot work. Before: an error of PowerShell's in place of our sentence, nothing is left behind. After: silence and bare errors. Point 2 |
| Execution policy `AllSigned` by a group policy | before, after | before: our plain sentence. After: PowerShell says "not digitally signed", T fails in silence, `uninstall` is impossible |
| Execution policy `RemoteSigned` by a group policy | before, after | all passes |
| Firewalls that ask the person, and LuLu, BlockBlock on macOS | by reading only | Windows's own asks nothing about programs that call out. Comodo would probably lock the program into its sandbox. LuLu is likely to ask about `curl`, BlockBlock about each new task of launchd (`other-antiviruses.md`, 5) |

What the comparison shows: the rule "PowerShell Download and Execution Cradles" (high) hits the commands of uv, Deno, pnpm and Scoop and not ours; Elastic has two rules more for uv and one for Deno. Of the commands from the web only ours and Bun's are spared, and Bun's is one that Defender refuses (`docs/research.md`).
`@(goto) 2>nul &`, `raw.githubusercontent.com`, the change of PATH, the moved folders, the renewal and the uninstalling themselves: no rule named them, but for a low one on the deletion of a task.

## 2. Which trait each comes from

Shown by variants of the task and by copies with the trait taken out (`rules.yml`, `remote.yml`, `odds.yml`).

| near-alarm | trait | taken out |
|---|---|---|
| Sigma high "Potentially Suspicious Child Processes Spawned by ConHost"; medium "Powershell Executed From Headless ConHost", "Uncommon Child Process Of Conhost", "Conhost Spawned By Uncommon Parent", "Headless Process Launched Via Conhost"; Elastic high "Proxy Execution via Console Window Host" | `conhost --headless` in the task | All go without conhost. But then a window flashes, and Elastic's "Suspicious Execution via Scheduled Task" (medium 47) comes: PowerShell started straight by the scheduler with a file under `C:\Users`. `-WindowStyle Hidden`: the same, and one rule more. A `.vbs` by wscript: that one of Elastic's, three medium ones of Sigma's for scripts, and Windows is giving VBScript up. A `.cmd` by conhost: all but one stay. A task "whether the user is logged on or not", which shows no window by itself: **refused to an ordinary user** ("Access is denied") |
| Sigma medium "Change PowerShell Policies to an Insecure Level", at the task, the starters and the hand-over to the installed copy | `-ExecutionPolicy Bypass` | goes with `RemoteSigned`. The whole life passes with it on a fresh Windows 11 (policy "Restricted"), installed from a file with the mark of the web: our files never get that mark. It fails where the home folder lies on a share whose name has a dot (`\\10.0.0.5\…`) or under a drive letter for such a share; `Bypass` works there |
| Elastic medium "Potential Data Exfiltration Through Curl" (Linux, macOS) | `--data-binary "@$T/ask"` with an https address (`refs`, `had_it`) | goes when the words of the question stand in the command itself: the same log with only that changed, 19 commands, no hit left. Sigma's "Suspicious Curl File Upload" stays, it wants only `--data-` |
| Sigma medium "Suspicious Curl Change User Agents" | `-A skill-refresher` | not tried: a program that says who it is does right |
| **Windows itself marks our text as suspicious** (event 4104, level Warning) at every start, also with all logging off; Sigma's "Potentially Malicious PwSh" is only that mark | words on a list inside PowerShell: `Bypass`, `Add-Type`, `MemoryStream`, `ExpandString`, `Cryptography`, `TransformFinalBlock` | without all six: none. Without `Bypass` alone: unchanged. Each start writes the whole text, 1.3 MB, an installation 2.6 MB, into a log of 15 MB: a dozen starts push out everything else that is in it. Nobody is told; a company that collects this log sees it |
| Sigma medium "Powershell Create Scheduled Task", "Timestomp" (we set a file's time), "Usage Of Web Request Commands", "Token Obfuscation" (backticks), "Binary Or Script Dropper" (we write the `.cmd`) | what the program is for | not tried. The installers of others have most of them too |
| The sentence "PowerShell is restricted on this machine" is never said | it stands behind code that the Constrained Language forbids: the script ends at its first `[IO.Path]::GetFullPath`, line 138 | with the question as the first statement the plain sentence comes, by a starter, from a file and by `irm … \| iex`. **Not by README's command**: there PowerShell refuses `[scriptblock]::Create` before it has read a word of ours |
| The task reports success (0) although the script was not even started | `conhost --headless` does not hand the exit code on | not to be had together with conhost |

Left out as noise of GitHub's machine or of the trial: rules on WSL, a root certificate, `git.exe`, the folder TEMP; they fire as well where nothing of ours runs.

## 3. Proposals, the most useful first

1. **Ask for PowerShell's language as the very first statement of `skill-refresher.ps1`**, by means that the restricted language allows (`$ExecutionContext.SessionState.LanguageMode`, `Write-Host`), and drop the question that stands behind `$starts`. Text, as tried: "PowerShell is restricted on this computer, so the program cannot work here.
   Nothing was changed." *Gives*: before, "Cannot invoke method. Method invocation is supported only on core types in this language mode" for each command; after, that sentence, save for README's command; measured under App Control. Under AppLocker Windows itself refuses the `.cmd` with a sentence that says why, and ours would come only when the script is started as a file (not tried). *Costs*: one line; to be settled when it is made: the exit code (`exit` is forbidden under `irm | iex`), and a test in the restricted language.
   *Decides*: the lead.
2. **On macOS and Linux put the question to the git host into the command** (`--data-binary "$ask"`) instead of a file: `refs` and `had_it` in `skill-refresher.sh`. *Gives*: Elastic's only rule there goes, at every daily run. Whoever reads the list of processes sees what is asked, which is more honest than a file's name. *Costs*: next to nothing; the
   texts hold no `\0` and never begin with `@`. The twin needs no change, it starts no curl. *Decides*: the lead.
3. **`-ExecutionPolicy RemoteSigned` in place of `Bypass`** in the task, both starters, `Start-Copy` and the hand-over. *Gives*: one medium rule less at every start and every command, and the command line no longer asks for more than is needed. *Costs*: `$Task` becomes `'2'` (every task is made anew once); `Test-Starter` has to know the former text too, or an update takes our
   own starters for a stranger's; a home folder on a share stops working in silence, unless `Bypass` stays there, which would be a special case. I recommend it only with that question settled: `Test-Machine` can refuse such a home folder plainly, or the policy is chosen by whether the path is a share. *Decides*: the developer, as it is the form of the task.
4. **Have it measured regularly**, point 4. *Decides*: the lead.
5. **Three lines in `docs/program.md` or README on taking the program off by hand** where scripts have been forbidden since: delete the tasks `skill-refresher.*` in Task Scheduler, the folder `~\.skill-refresher`, and its entry in PATH. *Gives*: README names only `uninstall`, which cannot start then. *Decides*: the lead.
6. **Leave as they are**, and say so in the documents, for someone will want to "fix" them:
   - README's command: no rule and no level of Defender's had anything against it.
   - `conhost.exe --headless "…powershell.exe" … -File …`: all else is worse or impossible (point 2). Keep this very form: Elastic's guard exempts it by `--headless` and `-File`.
   - The six words in the script: they are needed, and to write around them would be hiding.
7. **Ask Elastic and Sigma for an exception** once there is a release: Elastic has one by name for winget-autoupdate, which starts its tasks the same way. *Gives*: the two "high" ones. *Costs*: a public request under the developer's name, and a small program may be told no. *Decides*: the developer.
8. **A signature**: not now. It would help only under `AllSigned` and with Smart App Control, which lets us pass already; that it changes Defender's mind about a .ps1 is nowhere shown. SignPath Foundation is free but turns little-known projects down and wants each release approved by hand, which does not fit a program that renews itself from `main`.
   Certum: from EUR 49. *Decides*: the developer.

## 4. What to look at regularly

- **At every push that changes `skill-refresher.ps1` or README, and once a week without a push** (`schedule:`), since the verdict comes from Microsoft's cloud and changes by itself: the job `defender`, which is there. Two changes: run it on `windows-11-arm` too, a real Windows 11; switch on all 19 rules for attack surface reduction, network protection and a
  cloud level of High+. The step that does so is in `workflows/defender.yml` (the service goes away for a moment after `Update-MpSignature`: wait for it, then count the rules that are on). Some 7 minutes a machine, free.
- **Before a release, or every three months**: `rules.yml`, `unix.yml`, their logs by `rules/again.sh`, and the YARA sets. The rules change slowly, and what they say is known now: only what is new matters.
- **When a word of the command, the task or a starter is changed**: `rules.yml` with the old and the new form beside each other.
- **After a release**: search the web and the issues for the program's name with "virus", "Defender", "blocked".

## 5. What could not be checked

| what | what it takes | what it would tell |
|---|---|---|
| Avast (the same maker: AVG, Norton, Avira), ESET, Malwarebytes, Huorong, Kaspersky, Bitdefender | A person who accepts the licences (Bitdefender and Norton: an account too), and a Windows 11 that may be thrown away; the first four run on `windows-11-arm` or a virtual machine | The main question that is left: whether they refuse the command or delete the script. Reports of others name Bitdefender, Kaspersky, ESET, McAfee and Norton against `irm … \| iex` and new .exe files; about our form there is nothing |
| The many engines of VirusTotal, Jotti | One minute, below | Which engines dislike the file itself. Not how they judge the command or the task |
| The clipboard watch of Defender | One minute, below | Whether README's command may be copied from the page. Microsoft hands this watch out until the end of 2026 and it is new: what it knows may change |
| Guards of companies (CrowdStrike, SentinelOne, Defender for Endpoint) | Money and a contract | Whether their own rules resemble Sigma's and Elastic's |
| Windows 10; LuLu, BlockBlock, Comodo | A person at such a computer | Whether they ask, and how often |

**By hand, a minute each:**

- *The file.* In a browser open `https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1`, Ctrl+S. Then https://virusscan.jotti.org → "Scan file" → choose it. And https://www.virustotal.com/gui/home/upload → choose it → confirm. Both pass the file on to the makers of antiviruses; it is public anyway. The same with `skill-refresher.sh`.
  VirusTotal's terms forbid to publish which engine said what: tell it in the conversation, do not write it into the repository.
- *The clipboard.* On a Windows 11 with Defender on: open the page of the repository in Edge, copy the command for Windows by the button, paste it into Notepad. Is it all there? Windows Security → Protection history: is there anything new?
- *Another antivirus.* On the computer that may be thrown away: install it, restart, paste README's command into cmd, install one skill. Then `schtasks /run /tn "skill-refresher.<skill>.<user>"`, `skill-refresher status`, `skill-refresher uninstall`. Write down each message, and the antivirus's own list of what it has blocked.

## Lines for `docs/research.md`

In place of "Other antiviruses: not tried." and after the point on Defender:

> - **Guards other than Defender, and Defender at its strictest** (1 January 2027, 0.7.0 and 0.8.0; how: `work/antiviruses/`). Windows Defender, signatures 1.469.66, on Windows 11 ARM, Server 2022 and 2025, 7 machines, at each cloud level up to "Zero tolerance" and with all 19 rules for attack surface reduction set to block: nothing against the command from the web in six ways, the installation, the starters, the task, the renewal, the uninstalling. ClamAV 1.4.6, Apple's XProtect (v5377), YARA-Forge core and extended, signature-base and Elastic's YARA rules have nothing against our files. Consumer antiviruses were not tried: each wants a licence accepted.
> - **Rules of companies** (Sigma by Hayabusa 4.7.0, Elastic, December 2026): none for README's command, while those of uv, Deno, pnpm and Scoop get a "high". `conhost --headless` with PowerShell gets a "high" of each. Without it a window flashes and another rule comes; `-WindowStyle Hidden` and a `.vbs` have rules of their own; a task "whether the user is
>   logged on or not" is refused to an ordinary user. Elastic's guard on the computer exempts `--headless` with `-File`.
> - **`-ExecutionPolicy RemoteSigned` is enough** for a file that the program has written itself, also on a fresh Windows 11: .NET sets no mark of the web. Not for a home folder on a share whose name has a dot, nor under a drive letter for such a share.
> - **Smart App Control** (Windows 11 25H2, on) lets all of ours pass, in PowerShell's full language. **App Control and AppLocker for scripts** put PowerShell into the Constrained Language: `[scriptblock]::Create` and every call of .NET fail, so what is to be said there has to stand before the first of them.
> - **PowerShell marks our text as suspicious** by a list of words (`Bypass`, `Add-Type`, `MemoryStream`, `ExpandString`, `Cryptography`, `TransformFinalBlock`) and then writes it into its log at every start, 1.3 MB, also with logging off. Nobody is told.
> - **`conhost --headless` hands no exit code on**: the scheduler shows 0 even if PowerShell refused the script.
> - eslogger on macOS passes over its own group of processes (`set -m` before it in a script); `Update-MpSignature` takes Defender's service away for a moment, and rules set meanwhile are lost without an error.

For `ARCHITECTURE.md` nothing; for `docs/program.md`, "Easy to break": "The task's form, `conhost.exe --headless … -File …`, stays: see `docs/research.md`, rules of companies."

## Found along the way

- `skill-refresher.sh`, `none_left`: where SIGPIPE is ignored, as in programs started by GitHub's runner and perhaps by other programs, bash on macOS writes "echo: write error: Broken pipe" between the lines of `status` and `install`: `grep -q` ends while the loop still writes. Seen in every run on macOS. Cheap to mend: take in all that the loop writes.
- `docs/research.md` says "six rules that companies switch on besides, set to report only": now there are 19, and they were set to block.
