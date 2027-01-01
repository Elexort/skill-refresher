# Critic: environments (E)

## In short

- Looked at: version 0.8.1 of the branch `critics` on Windows (languages, calendars, a standard user, ARM, long and network paths),
  Linux (eight distributions, with and without systemd, root, login shells) and macOS.
- By: made-up homes with the stand-in hosts here and in containers, and GitHub's machines (there also the real Task Scheduler and launchd).
- How it stands: the ordinary computer is served well; the suite passes on every large system tried except AlmaLinux 8.
- The three that matter: Turkish and Azerbaijani Windows, an old curl (RHEL 8), a Linux shell without `XDG_RUNTIME_DIR`.
- No finding of weight 1.

## Findings

**E-1 (2) On a Windows set to Turkish or Azerbaijani the program refuses addresses with a capital `I`, says that a skill from such
a repository is on none of the three hosts, and writes `?` for every capital `I` in a file name.** *How*: a copy of the script with
`[Threading.Thread]::CurrentThread.CurrentCulture = 'tr-TR'` before its block (what Windows sets for a person in Turkey), in a made-up
home: (a) `enable https://github.com/Infra-AI/skills/tree/main/skills/demo`; (b) `enable demo` for a skill whose `.skill-lock.json`
names `https://github.com/maker-AI/skills.git`; (c) the whole suite that way on a GitHub machine. *Came*: (a) `this is not the page of
a repository or of a folder in it: …`; (b) `it was installed from https://github.com/maker-AI/skills.git, which is not on GitHub,
GitLab or Codeberg, so it cannot be updated`; (c) `you have changed SK?LL.md in this folder …`, `Moved out of the skill's folder …:
b, c, d, e, SK?LL.md.`: ten checks fail, all for this (those of a restricted PowerShell fail too, by the added line itself). Under
en-US all is well. *Should*: as under any language (README, "Where it takes updates from"; the answer names what was moved). *Why*:
Windows PowerShell 5.1 under `tr-TR` compares without case by the rules of that language: `I` is not in `[A-Za-z]`, nor in
`[ -~]`. *Both scripts?* ps1 only; sh sets `LC_ALL=C`. *Where*: `Read-Address`, `-notmatch '^[A-Za-z0-9._/-]+$'`; `Get-Shown` and
`Get-Unfit`, `-replace '[^ -~]+', '?'`; `Save-Moved` (a drive `I:`, by reading). *What to do*: `-cnotmatch` and `-creplace` in these
places, a few words; one scenario under `tr-TR`.

**E-2 (2) With a curl older than 7.66 (AlmaLinux 8, and so RHEL 8 and its relatives), one address that does not answer voids the
answers of all that were asked with it: where GitLab does not answer, `enable` by name fails for a skill on GitHub, and blames
skills.sh.** *How*: an `almalinux:8` container (curl 7.61.1), the stand-in for the hosts: a skill `hub/x` on GitHub that skills.sh
names, installed in `~/.agents/skills`; every question to `gitlab.com` gets no answer; `enable x`. *Came*: `skills.sh did not answer,
or there is no network. Nothing was changed.` The same with curl 8.14.1, and with 7.74.0 (Debian 11): `ENABLED … from GitHub`. The
project's own suite shows it on AlmaLinux 8, every time (`nor is one that is silent there too while others answer`, and `whoever
answers only the second time has answered: half`, for `enable` by name and `install`). *Should*: the skill enabled; no host said to
be silent that has answered (`docs/hosts.md`; README, "Linux with systemd and curl"). *Why*: such a curl cannot say which transfer
broke off, so after one that did none of the batch counts (the comment in `many`), and `--fail-early` asks nothing after it; the
retry starts from the same. *Both scripts?* sh only. *Where*: `many`. *What to do*: on such a curl ask the addresses one by one
(each has its own exit code), and have an old curl in `test.yml`: a function.

**E-3 (2) On Linux, from a shell without `XDG_RUNTIME_DIR` (after `su -` or `sudo -u`, in cron), `enable` says that systemd is not
running for the user, though it is, and `disable` leaves the timer loaded.** *How*: a container (Ubuntu 26.04) with systemd and the
user's manager running (`loginctl enable-linger`), a made-up repository; `enable <page>` and `disable demo` with `XDG_RUNTIME_DIR`
taken out of the environment. *Came*: `updates in the background need systemd, and it is not running for this user. Nothing was
installed.` With the variable the same command enables, and timer and service work. `disable` answers that updates are disabled and
removes the unit files, but the timer stays active until the next login and its link stays in `timers.target.wants` (README,
"`uninstall` removes all of it"). *Should*: work, or say what is missing. *Both scripts?* sh only, Linux only. *Where*: `able`, and
every `systemctl --user` in `schedule`, `unschedule`, `asleep`. *What to do*: when the variable is empty and
`/run/user/$(id -u)/bus` exists, set it at the start: a line.

**E-4 (3) On Windows the daily check is bound to a time in UTC, not to noon: after the change to summer time it runs at 13:00, and
after a flight to another time zone at whatever noon at home is there.** *How*: a GitHub machine, real Task Scheduler: time zone
W. Europe, `install … --all`; then `Set-TimeZone 'Tokyo Standard Time'`; then back, with the clock at 1 July. *Came*: `StartBoundary
2027-01-01T12:00:00+01:00`; in Tokyo `NextRunTime … 20:00`; in July `NextRunTime 2027-07-01T13:10`. *Should*: README, "Checks once a
day: at 12:00 or after login" (updates still come once a day). *Both scripts?* Windows by trial; systemd `OnCalendar` and launchd
`StartCalendarInterval` are local time by reading. *Where*: `Register-Task`, `New-ScheduledTaskTrigger -Daily -At '12:00'` writes
the offset into `StartBoundary` ("synchronize across time zones"). *What to do*: set `$daily.StartBoundary` to a time without an
offset, and raise `$Task`: two lines.

**E-5 (3) In the command prompt the command that the program shows to be copied is a syntax error, where its full path has to stand
in quotes (a blank in the home folder's name).** *How*: Windows, a home with a blank, the name not yet in PATH, as right after the
first install: the answer says `To see how it goes: & "C:\Users\…\.skill-refresher\.bin\skill-refresher.cmd" status`; paste it into
cmd. *Came*: `& was unexpected at this time.` *Should*: README, "Open PowerShell or the command prompt and paste", and "the answer
shows the full path before the word `status`". README's own "full path always works" line is for PowerShell and says so; the
program's answer does not. The answer seen on a GitHub machine, cmd's refusal of such a line here. *Both scripts?* ps1 only.
*Where*: `Get-How`, the last branch `else { "& `"$Starter`"" }`. *What to do*: say which window the line is for, or show one that
both take: a few lines.

**E-6 (3) `"skill-refresher" status`, with the name in quotes, fails in cmd once the name comes from PATH.** *How*: after an
install, in a new cmd: `"skill-refresher" status` (as a script or a tool that quotes every program's name does). *Came*: `The
argument '<current folder>\..\.program\skill-refresher.ps1' to the -File parameter does not exist`, after PowerShell's banner.
*Should*: the answer of `status`. *Why*: cmd gives a batch file that was found through PATH by a quoted name the current folder as
`%~dp0`. *Both scripts?* ps1 only. *Where*: `Get-Starter`, the `.cmd` text. *What to do*: name the script there from
`%USERPROFILE%`, as the Git Bash starter does: a line, and `$Task` raised.

**E-7 (3) On Linux, whoever sets `XDG_CONFIG_HOME` in their shell alone to another place than `~/.config` cannot enable anything,
and is not told why.** *How*: the container of E-3, `XDG_CONFIG_HOME=$HOME/dot`, `enable <page>`. *Came*: `the scheduler refused the
task. Automatic updates of demo were not enabled.`; an empty `~/dot/systemd/user` stays. *Why*: the units are written under the
shell's variable, and the user's systemd manager reads its own. *Should*: enabled (README, "Linux with systemd and curl"). *Both
scripts?* sh only. *Where*: the constant `UNITS`. *What to do*: take the manager's own value (`systemctl --user show-environment`),
else `~/.config`: two lines.

**E-8 (4) Without `curl` the shell's own complaint stands above the program's sentence.** *How*: Alpine container, `sh
skill-refresher.sh enable demo`. *Came*: `…/skill-refresher.sh: line 152: curl: not found`, then `'curl' is missing. Nothing was
installed.` *Where*: sh, the top-level `case $(curl --version)`. *What to do*: `2>/dev/null` there: a word.

**E-9 (4) With `TERM=dumb`, on macOS and Linux, the dialogue still writes escape sequences.** *How*: macOS runner, `TERM=dumb`, the
dialogue under `script`. *Came*: `[K` at the end of the lines that move, and colour codes around `ENABLED` (a dumb terminal shows
them as text). `docs/dialogue.md` says only that nothing is erased then. *Where*: sh `busy`, `calm` and the `green=` line. *What to
do*: treat `dumb` as no colour and no moving line: two lines.

## Held

- Windows, a standard user (member of Users alone), name `Иван Ünal & O'K`, real hosts and the real Task Scheduler: install,
  status, the task (Limited, Interactive; that it runs could not be seen, the user was not logged on), the name in cmd, PowerShell and
  Git Bash, enable, disable, uninstall; nothing left, PATH as before.
- Windows code pages 437, 866, 932, 1251, 65001: the same answer. Calendars of Saudi Arabia (Um al-Qura), Iran (Persian) and
  Thailand, each set inside the script: the whole suite, nothing of the program's fails.
- Windows 11 on ARM: the whole suite, 2074 checks, none fails.
- The `sh` command pasted into Git Bash: refused with the Windows command to run instead, nothing installed.
- A file path over 260 signs with long paths off: nothing is put in, the answer and `status` name the path. Two names that differ
  only in case: refused by name.
- A home on a network path (`\\localhost\C$\…`, the whole suite, stand-in scheduler): 1885 checks pass. What fails is the tests'
  own: junctions that cannot be made on a share (twelve scenarios stop early), checks that expect `RemoteSigned` where the program
  names `Bypass` for a share on purpose, and cmd's warning about a current folder on a share.
- macOS 15 on Intel, Japanese language, Thai calendar, UTC+14, zsh, a `.zprofile` without a last line end: install, the name in a
  new shell, a run started by launchd, the dialogue, uninstall; `.zprofile` byte for byte as before. The suite there: 1930 checks
  pass, none fails (cut off by my limit of 100 minutes, not run again: CI covers macOS).
- Ubuntu 26.04 (uutils, dash, mawk) with a real systemd user session, as a user and as root: enable, the timer, the service run,
  status, uninstall; zsh's new shell.
- The whole suite in containers of Arch, openSUSE Tumbleweed and Fedora 43, and on Ubuntu 22.04 and Ubuntu 24.04 on ARM: nothing
  of the program's fails (one check needs an executable `/dev/shm`; one, on Fedora and AlmaLinux, expects that the shell says
  something where SIGPIPE is ignored: the systems' own, not the program's).
- Ctrl+C while the person's shell is asked, AlmaLinux 8: nothing is left. The suite's checks of it fail there for their own reason:
  `sleep` runs as `coreutils … /bin/sleep`, so the scenario's `pkill ^/bin/sleep` misses the daemon that it starts on purpose.
- A shell that the program does not know (tcsh): it says so and how to call it.
- No systemd, no `curl`, minimal images (Alpine, openSUSE, AlmaLinux 8): one clear sentence, nothing written.
- The dialogue 40 columns wide, Windows: lines break between words, rows keep their indent.

## Meant, and still odd

- A shell that the program does not know gets no lines in its file, also where it is `sh` or `dash` and `~/.profile` would do (on
  Debian it takes `~/.local/bin` up at the next login anyway): the answer says that the terminal does not look there.

## Not looked at

- Windows 10 itself, and 1809 (CI's `windows-2022` is the nearest): a machine of one's own.
- A real change of the system's language or "UTF-8 for everything" (both want a restart; `Set-Culture` had no effect on new
  processes of a runner, so cultures were set inside the script): a machine that can be restarted.
- The old console and Windows Terminal as windows, Windows Terminal's fonts: by a person.
- The real Task Scheduler with the home on a share or another drive (which execution policy is named there is being changed and was
  not judged): a machine with a share, after that change.
- cygwin and msys2 other than Git Bash; ksh and nushell as login shells; NixOS, Void and Gentoo with a running systemd or without
  (NixOS image gave nothing to try): containers or virtual machines of theirs.
- macOS 13 and 14: GitHub offers no such runner.
- Summer time under systemd and launchd, and Linux locales: by reading only (the sh script sets `LC_ALL=C`).
- The daily run behind a proxy on Ubuntu 26.04: the real-scheduler check of the branch `critics` fails there, because the runner
  has an empty `~/.bash_profile` and the check writes the proxy into `~/.bashrc`, which a login bash then never reads (seen on 24.04
  too). `next` has the check changed already.

## Table

| Environment | What was played | Result |
|---|---|---|
| Windows 11 here, 5.1 and 7, made-up homes | cultures, long paths, 40 columns, quoting in cmd | E-1, E-5 |
| Windows runner, standard user and administrator, real scheduler | the branch's script file: install, enable, disable, status, the name, time zones, uninstall | held; E-4, E-6 |
| Windows runner, cultures tr-TR, ar-SA, fa-IR, th-TH set in the script | whole suite | E-1; the rest pass |
| Windows 11 ARM runner | whole suite | passes |
| Windows runner, home on a network path | whole suite | the program passes; tests' own failures |
| macOS 15 Intel runner | install, shell, launchd run, dialogue, uninstall; suite | passes; E-9 |
| Ubuntu 26.04, runner and container with systemd | suite with real scheduler and hosts; chains by hand, also as root | E-3, E-7; one check of the tests' own |
| Ubuntu 22.04, Ubuntu 24.04 ARM runners | whole suite | passes |
| Fedora 43, Arch, openSUSE Tumbleweed containers | whole suite | passes, but for the containers' own |
| AlmaLinux 8 (curl 7.61) | whole suite, single scenarios | E-2; two checks of the tests' own |
| Debian 11 (curl 7.74) | one silent host | passes |
| Alpine, openSUSE, AlmaLinux, Fedora minimal images | first start | one clear sentence; E-8 |

GitHub: ran on branches `try-critics-environments-` `one`, `two`, `alma`, `proxy`, `culture`, `some`, `wide`, `unc`, `bashrc`; the
branches and their runs are deleted.
