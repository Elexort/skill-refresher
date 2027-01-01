# Brief: free consumer antiviruses on GitHub's throw-away machines

You do this piece whole. Keep `state.md` in this folder. Report once, in `report.md` here; the message has the path, the result in a few lines and the questions.

## What for

The developer, 1 January 2027: «Антивирусы надо проверить повнимательнее, мы не хотим попасть под ложные срабатывания». Windows Defender, Smart App Control, XProtect, ClamAV and the public rules have been tried (`../report.md`, points 1 and 2). Not one consumer antivirus has: that is the largest gap. What is wanted is an answer for each of them: does it
refuse README's command, delete or lock the script or a starter, stop the scheduler's start, or ask the person something; and if so, which trait of ours it is.

## What the developer has allowed, and what not

Asked on 1 January: «Проверить бесплатные антивирусы (Avast, Malwarebytes, ESET, Huorong, сканер Kaspersky) на одноразовых машинах GitHub. Мне придётся принять их лицензии от вашего имени; где нужен аккаунт, пропущу.» Their answer: yes. So:

- The licences of free or trial antiviruses and scanners may be accepted, on GitHub's machines only. Read each one before: if it forbids this use (a server, a test of the product, something other than a person's own non-commercial use that our free project would not fall under), leave the product out and say why. If it forbids to publish what was found, nothing of that goes into the repository (it is public, `work/` too): put it into
  your last message only. Write down which licences were accepted: product, date of the text, by what act.
- No account, no e-mail address, no name, no payment data, no number of a licence. What wants one is left out.
- Nothing is uploaded to websites that scan. Nothing is installed on the developer's own computer, and no licence accepted there.
- Not allowed without asking: another licence than of an antivirus, for example an evaluation copy of Windows for a virtual machine.

## What is known

`../other-antiviruses.md` (read it whole): what runs where, the switches for a silent installation, addresses, what each maker's licence says, who looks at the text of scripts (AMSI). In short: `windows-11-arm` is a real Windows 11 and takes Avast, Malwarebytes, Huorong, ESET and Kaspersky; on a server most refuse to be installed. The scanners that are only started (Kaspersky's `KVRT.exe -accepteula`, Emsisoft's
`a2cmd`) need no restart: begin with them, they show what two more engines make of the files. `../workflows/defender.yml` is the whole life of the program step by step (the command from the web in several ways, the installation, the starters, the scheduler's start, the renewal, the uninstalling) with the places to look at afterwards; use it again.

## Tricky places

- **An antivirus that is not awake proves nothing.** For each: is its service running, is it registered (`root/SecurityCenter2`, `HKLM:\SOFTWARE\Microsoft\AMSI\Providers`), are its signatures of today, and does it find the test virus EICAR both as a file and as the text of a script (AMSI's own test line)? Without these controls say "not tried", not "silent".
- Defender goes to sleep when another one takes over: then what is seen is the other one's. Say which was awake.
- Some want a restart; GitHub's machine does not survive one. See how far the product works without it; if it does not, it is "not tried", and that is a result.
- An installation may cut the machine off the network, or hang at a window: give each step a time limit, one product a job, and keep the log out of reach of it (upload what there is at each stage).
- Downloads from the makers' own addresses only, the signature of each file checked before it is started.
- A verdict may hang on how new or rare the file is (reputation). Try a file of ours as it is on `main`, and say how the program got to the machine.
- Try the task and the starters in both forms, with `-ExecutionPolicy Bypass` as in 0.8.0 and with `RemoteSigned` as it will be in 0.8.1 (how: `../workflows/remote.yml`): whether that matters to anyone is worth knowing.
- If one of them raises an alarm: find the trait, by variants with one thing taken out, as in `../workflows/odds.yml`; do not write a way around the guard, propose what we should do otherwise, or that the maker be told.

## Frame

Work in a worktree of your own on temporary branches `try-av-…`, made from `next`; on them only your workflow is to run (delete `test.yml` there). At most 4 jobs at once: two other agents run long suites at GitHub today. Delete branches, runs and the worktree when you are done, and keep the workflows that measured in `workflows/` here. In this checkout change nothing but this folder; commit it by name on `next`, do not push. Nothing of the program is changed.
GitHub's 60 requests an hour without a login from this address are the developer's; `gh` goes under their login, for reading and for your own branches and runs.

## The report

A table: product, version and signatures, how it was installed, the controls, and what it said of each part (the command, the files, the scheduler's start, the rest), word for word where it said something. Then: what was left out and why; the licences accepted; proposals; lines for `docs/research.md` in place of "Consumer antiviruses were not tried".
