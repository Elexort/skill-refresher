# Brief: what the guards of a computer make of the program

You are in charge of this piece: you plan it, start helpers if that is a better deal, accept their work, and report once. Keep `state.md` in this folder.

## What for

The developer, 1 January 2027: «Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания» ("The antiviruses have to be checked more closely, we do not want to be hit by false alarms").
The program is a background helper that nobody watches: if an antivirus deletes its file, forbids its task or refuses the command from README, either the person is frightened or the updates stop in silence. So far only
Windows Defender has been tried (`docs/research.md`, "Windows Defender" and the point after it; `docs/program.md`, "Easy to break"; the job `defender` in `.github/workflows/test.yml`; `work/release/antivirus/spellings.yml`).

## What is to come out

`report.md` in this folder, in English, to be read by the lead without opening the code:

1. A table: which guard (antivirus, rule set, policy, sandbox; its version and the day) against which of our things (below), and what it said. Alarms, near-alarms (a higher setting, a rule that only reports) and silence alike.
2. For each alarm or near-alarm: the trait of the program that it comes from, shown by taking the trait out of a copy and measuring again.
3. Proposals, the most useful first: the exact change; what it gives, measured before and after where that is possible; what it costs or may break (a console window that flashes, an older Windows, an installation that exists already); whose decision it
   is. The command in README, the form of the scheduler's task, a new way of installing, anything that costs money or needs an account are the developer's.
4. What should be looked at regularly from now on, and how (at every push, once a week).
5. What could not be checked, what it would take (a person's minute, an account, a licence, money) and what it would tell. For what a person can do by hand in a minute: the exact steps.

Besides: the lines for `docs/research.md`, ready to be put in (only what lasts: on what, when, under what conditions), and the workflows with which you measured, kept in this folder so that the measurement can be repeated.
**You do not change the two scripts, the tests or the documents of the checkout.** Whether and how the program is changed is decided after your report; then you will most likely be asked to do it.

## Our things that are looked at

- **The command from the web**: README's for a person and for agents, pasted into cmd, PowerShell 5.1 and 7, Git Bash, and started by another program (`cmd /c`, `cmd /d /s /c "…"`, no shell); on macOS and Linux `curl … | sh`.
- **Files on the disk**: `skill-refresher.ps1` (some 320 KB, ASCII, not signed) in `~\.skill-refresher\.program\`; the two starters (`Get-Starter` in the .ps1: a `.cmd` that begins with `@(goto) 2>nul & "…powershell.exe" -NoProfile -ExecutionPolicy
  Bypass -File …`, and a sh script without an ending for Git Bash); `skill-refresher.sh`; the plist of launchd; the service and timer of systemd.
- **The scheduled task** (`Register-Task`): at login and at noon `conhost.exe --headless "…\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "…\skill-refresher.ps1" run <skill>`. `conhost --headless` is there because a console window flashes at every start
  otherwise, and nothing may ever bother the person.
- **What it does**: asks api.github.com, github.com, raw.githubusercontent.com, gitlab.com, codeberg.org and skills.sh over https by .NET's HttpClient; changes PATH in `HKCU\Environment` if `~\.local\bin` is not in it; registers and deletes tasks; puts files into folders such as `~\.claude\skills`;
  moves folders into `%TEMP%`; starts `git.exe`; moves a little wheel on the screen from a second runspace; once in a while replaces its own file by a new one from `raw.githubusercontent.com` (`Update-Self`); `uninstall` deletes itself.

The whole life is played by `tests/real.py` (`the_scheduler`, `the_readme`, the renewal) and can be started on GitHub's machines by `python -X utf8 tests/test.py --only-real`; `docs/testing.md` says how.

## Ways, the telling and cheap ones first

These are the lead's ideas, not findings: check whether they work, leave out what tells nothing, add better ones.

1. **Public detection rules against what really happens.** Companies' guards work with rules like those of SigmaHQ. On a Windows machine of GitHub switch on the logging (creation of processes with command lines, PowerShell's script blocks, the Task Scheduler's log, created tasks), play the
   program's whole life, and hold the event logs against all Sigma rules with Hayabusa or Chainsaw. For comparison play the installers of a few well-known programs the same way, to know what is ordinary. Elastic's open detection rules: read those that fit, for Windows, macOS and Linux.
2. **Public YARA rules** (YARA-Forge's sets, Neo23x0/signature-base) against all our files. ClamAV, with its own signatures and well-known others, on both systems.
3. **Defender beyond the job that exists**: `windows-11-arm` (a real Windows 11, free for public repositories), `windows-2022`; the cloud's level set to high and above; all rules for attack surface reduction set to block; its verdict wavers between machines, so each on several.
4. **Smart App Control and application control**: what becomes of the command, the starters, the task and the program's own renewal on a Windows 11 where it is on. Windows ships the policy as an example (`C:\Windows\schemas\CodeIntegrity\ExamplePolicies\SmartAppControl.xml`).
   If PowerShell is restricted there: does the program say so plainly, also when the restriction comes after it has been installed?
5. **What has happened to others**: programs that are installed by `irm | iex` or `curl | sh`, that keep a PowerShell script in the scheduler or renew themselves (Scoop, Chocolatey, uv, Bun, Deno, mise, pnpm, oh-my-posh, Topgrade, winutil, the installers of Claude Code and Codex and others). Which guards gave alarms, for
   what, how often, what helped (another spelling, a signature, a report to the maker, a package manager). Word the questions so that they push towards no answer.
6. **Other antiviruses** that people with AI agents have: Avast, AVG and Norton, Kaspersky, ESET, Bitdefender, Malwarebytes, McAfee, Avira, Sophos, Trend Micro, Dr.Web, 360, Huorong, and the guards of companies. Find out what can be done with each without buying or registering anything: scanners without installation, trials that
   install on GitHub's machines (the consumer ones refuse Windows Server; `windows-11-arm` is not one), websites that look a file over with many engines (VirusTotal, Jotti, Kaspersky's OpenTIP, Hybrid Analysis, MetaDefender).

Traits that the lead would look at first, as questions, not as answers: `conhost --headless` with PowerShell; `-ExecutionPolicy Bypass` where `RemoteSigned` might do as well, since our file has no mark of the web; `@(goto) 2>nul &`; a script that is made from what was just downloaded;
`raw.githubusercontent.com` as the place it comes from; PowerShell as the one who asks the network, for firewalls that ask the person; the missing signature (for free projects there is SignPath Foundation).

## Constraints

- **The developer's computer.** Windows's own protection is switched off here, so a trial on it says nothing of antiviruses. Install nothing on it, open no windows, change no setting, never start the program with the real home folder, never run `--real` or `--only-real` on Windows here. Reading, searching, WSL for scanning files with YARA and ClamAV from a
  folder of their own: yes.
- **GitHub's machines** are free for this public repository. Until about 13:45 the tests of 0.8.0 run there and go first: use at most 8 jobs at once until then, afterwards at most 15.
- You may push **temporary branches only**, named `try-av-…`, each with one workflow and nothing else changed, from a worktree of your own outside this checkout (`git worktree add`). Take the results out, then delete the branch, its runs (`gh run delete`) and the worktree. Everything there is public:
  neutral names, no personal data, nothing from `local/`. No pull request, no release, no tag, nothing into `main` or the branch of this checkout.
- **Accept no licence or terms in the developer's name, make no account, buy nothing, use no account or key you may find.** What needs that goes into point 5 of the report, with what it would tell. Websites: read their terms first; a file of ours that is public already may be given to one of them if its terms let an
  unregistered visitor do so in the way you do it; stop where a captcha stands or automation is forbidden.
- No antivirus is to be got around: the aim is that the program does not look like what it is not. No hiding of words, no splitting of strings, nothing that makes the script harder to read.
- No user name, e-mail or anything that is not public in this repository in requests to outside services.
- Commit your own files by name (`git commit -- work/antiviruses/…`) on whatever branch this checkout is on; do not switch it, do not push it. Others work in it too.
- If two of these collide, the constraints win over completeness. Stop when what is left needs a person: a report after the telling checks is worth more than a complete one tomorrow.

## Not yours

Whether asking the user's shell for the address of a proxy (macOS, Linux) looks suspicious is looked at by somebody else: `work/proxy/asking-the-shell.md`.
