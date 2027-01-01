# Learning the proxy by asking the user's shell from launchd / a systemd user timer

Read on 1 January 2027. "(inferred)" marks my own conclusion, not something a source states. Issue counts are text matches on GitHub, not read one by one.

## 1. How others read the shell's environment

| Tool | Command | Output told apart | Streams | Time limit | Tells startup files | On failure |
|---|---|---|---|---|---|---|
| VS Code [src](https://github.com/microsoft/vscode/blob/main/src/vs/platform/shell/node/shellEnv.ts) | `-i -l -c` (csh, tcsh: `-ic`; pwsh: `-Login -Command`); runs its own binary to print JSON | random mark on both sides | stdin ignored, out/err piped, detached; waits for the pipes to close | 10 s, setting 1–120 | `VSCODE_RESOLVING_ENVIRONMENT=1` | error shown to the user; non-zero exit is failure |
| Zed [src](https://github.com/zed-industries/zed/blob/main/crates/util/src/shell_env.rs) | `-l -i -c "cd DIR; zed --printenv >&0"` (fish first `emit fish_prompt`; nu `-l -e`; tcsh: login by argv0) | own descriptor, then scans for JSON | stdin null, out/err piped, [new session](https://github.com/zed-industries/zed/blob/main/crates/util/src/util.rs) | none in this file | nothing | non-zero exit tolerated if the JSON arrived |
| JetBrains [src](https://github.com/JetBrains/intellij-community/blob/master/platform/platform-util-io/src/com/intellij/util/ShellEnvironmentReader.java) | `-l -i -c "env -0 > 'TMPFILE'"` (fish: no `-i`; csh, tcsh: no `-l`) | data in a temp file, noise in a log file | stdin not redirected | 20 s, then terminate, then kill the tree | `INTELLIJ_ENVIRONMENT_READER=true`; zsh: `DISABLE_AUTO_UPDATE=true` | exception, logged |
| Emacs exec-path-from-shell [src](https://github.com/purcell/exec-path-from-shell/blob/master/exec-path-from-shell.el) | `-l -i -c` (fish `-l`; tcsh `-d`; non-POSIX: wraps in `sh -c`); asks only for named variables with `printf` | `__RESULT\0…\0__RESULT` | out and err in one buffer | none; warns over 500 ms | nothing | error on non-zero exit |
| shell-env [src](https://github.com/sindresorhus/shell-env/blob/main/index.js), so also [shell-path](https://github.com/sindresorhus/shell-path/blob/main/index.js) and [fix-path](https://github.com/sindresorhus/fix-path/blob/main/index.js) | `-ilc` + `command env`; account's shell [before `$SHELL`](https://github.com/sindresorhus/default-shell/blob/main/index.js) | `_SHELL_ENV_DELIMITER_`, ANSI stripped | library defaults | none passed | `DISABLE_AUTO_UPDATE=true`, `ZSH_TMUX_AUTOSTARTED=true`, `ZSH_TMUX_AUTOSTART=false` | tries `/bin/zsh`, `/bin/bash`, then own environment |
| GitHub Desktop, git hooks only, opt-in [src](https://github.com/desktop/desktop/blob/development/app/src/lib/hooks/get-shell-env.ts), [shell](https://github.com/desktop/desktop/blob/development/app/src/lib/hooks/get-shell.ts) | `$SHELL` or `/bin/sh`, [`-ilc`](https://github.com/desktop/desktop/blob/development/app/src/lib/hooks/shell-escape.ts) + bundled `printenvz`; starts from an **empty** environment | `--printenvz--begin/end`, NUL-separated | piped | none | nothing | rejected |
| T3 Code [src](https://github.com/pingdotgg/t3code/blob/main/packages/shared/src/shell.ts) | `-ilc`, `printenv NAME` per variable | start/end marker per name | stdin and stderr ignored, detached | 5 s, SIGKILL on the shell only, to spare what the profile started | not checked | falls back |

- Cursor is closed source. It shows VS Code's message and has the same `shellEnvironmentResolutionTimeout` setting ([forum](https://forum.cursor.com/t/unable-to-resolve-your-shell-environment-in-a-reasonable-time-please-review-your-shell-configuration-and-restart/161024)), so presumably the same code (inferred).
- Claude Desktop runs a login shell through a helper; a user [measured](https://github.com/anthropics/claude-code/issues/92515) that only `PATH` survived. The [docs](https://code.claude.com/docs/en/desktop) now imply that from v2.1.304 exported variables are passed too. Flags are not published.
- Reading proxy variables this way specifically: proposed for T3 Code ([PR](https://github.com/pingdotgg/t3code/pull/15852), closed as superseded).

## 2. Trouble reported

How often: VS Code has [66 issues with "resolve your shell environment"](https://github.com/microsoft/vscode/issues?q=is%3Aissue+%22resolve+your+shell+environment%22), [5 of them mention tmux](https://github.com/microsoft/vscode/issues?q=is%3Aissue+%22resolve+your+shell+environment%22+tmux); Zed has [12 for "shell environment" hang](https://github.com/zed-industries/zed/issues?q=is%3Aissue+%22shell+environment%22+hang); exec-path-from-shell [7 for "slow"](https://github.com/purcell/exec-path-from-shell/issues?q=is%3Aissue+slow). Recurring across tools; no rate per user is known.

- **Startup files that ask:** oh-my-zsh's update prompt blocked the read ([shell-env #19](https://github.com/sindresorhus/shell-env/issues/19)).
- **Multiplexers:** `zellij` in `.zshrc` broke Zed's read ([#16171](https://github.com/zed-industries/zed/issues/16171)). A 5 s SIGKILL left daemonised servers behind: 76 in 13 hours on one machine ([Orca #40489](https://github.com/stablyai/orca/issues/40489)).
- **Hangs:** a command in `.zshrc` blocked on the pipes ([Zed #50355](https://github.com/zed-industries/zed/issues/50355)). A background child holding a pipe, much output, or no exit left Zed waiting for ever ([PR #67672](https://github.com/zed-industries/zed/pull/67672), closed unmerged, proposed: finish when the shell exits, kill the process group at 60 s). Same pipe trap noted in [T3 Code](https://github.com/pingdotgg/t3code/blob/main/packages/shared/src/shell.ts). I found no report that pins it on ssh-agent or gpg-agent by name.
- **Slow files:** the shell's whole start-up time is added ([exec-path-from-shell #75](https://github.com/purcell/exec-path-from-shell/issues/75)); its [README](https://github.com/purcell/exec-path-from-shell/blob/master/README.md) suggests dropping `-i`, which loses what is set only in `.zshrc`/`.bashrc`.
- **Shell options:** `noclobber` made the redirect into JetBrains' temp file fail ([report](https://www.dzombak.com/blog/2025/12/noclobber-breaks-jetbrains-ides-ability-to-read-your-shell-environment/)).
- **macOS privacy prompt:** a completion line in `.zshrc` (`op completion`) raised a permission dialog when Claude Desktop started ([1Password forum](https://www.1password.community/1password-at-home-31/1password-cli-op-command-causes-would-like-to-access-data-from-other-apps-warning-24173)). For a launchd job the dialog would name the job's program, probably `sh` or our link (inferred).
- **Job control:** interactive shells [take over the terminal](https://registerspill.thorstenball.com/p/how-to-lose-control-of-your-shell), which is why Zed and T3 Code detach. A launchd or systemd job has no controlling terminal, so this concerns only a probe run from a terminal (inferred).
- **Security agents:** one user reports an unkillable hang of `zsh -ilc` on Macs with Jamf Protect and CrowdStrike; maintainers could not reproduce it ([Orca #5657](https://github.com/stablyai/orca/issues/5657)).
- **What they did:** a marker variable for startup files (table; Orca's `ORCA_SHELL_PATH_PROBE`), the oh-my-zsh variables, time limits, process-group kill, running it without blocking.

Two facts for this program (neither job definition sets its own limit or cleanup):
- A `Type=oneshot` unit has [no start timeout by default](https://github.com/systemd/systemd/blob/main/man/systemd.service.xml): a hung shell would keep the unit "activating" indefinitely. The limit has to be the script's own.
- At job end systemd [kills the whole control group](https://github.com/systemd/systemd/blob/main/man/systemd.kill.xml), launchd [the job's process group](https://keith.github.io/xcode-man-pages/launchd.plist.5.html). So an agent or tmux server started by the startup files dies with the job (a daemon that left the group survives on macOS), possibly leaving stale socket files for the next terminal (inferred).

## 3. Security tools

**No public rule found that matches the shell step** `sh → zsh -ilc env` / `sh → bash -ilc env`, and no report of anything flagging it (the hang above is not an alert).

Searched: [SigmaHQ](https://github.com/SigmaHQ/sigma) macOS and Linux (incl. threat-hunting); [elastic/detection-rules](https://github.com/elastic/detection-rules) macOS, Linux, cross-platform, building blocks; [elastic/protections-artifacts](https://github.com/elastic/protections-artifacts/tree/main/behavior/rules) behaviour rules; [Jamf's public analytics](https://github.com/jamf/jamfprotect/tree/main/custom_analytic_detections); web search. **Not visible:** CrowdStrike, SentinelOne, Jamf Protect's built-in analytics, XProtect's behaviour rules.

Would match something:
- Sigma [bash interactive shell](https://github.com/SigmaHQ/sigma/blob/master/rules/linux/process_creation/proc_creation_lnx_bash_interactive_shell.yml) (low): `bash` with ` -i ` in the command line. `bash -i -l -c env` matches, `bash -ilc env` does not.
- The program itself, probe or no probe: Elastic [Unusual Hidden Payload Execution via systemd](https://github.com/elastic/detection-rules/blob/main/rules/linux/persistence_unusual_hidden_payload_execution_via_systemd.toml) (medium, new-terms: child of systemd with `/.` in an argument, as in `~/.skill-refresher/…`) and [Newly Observed Systemd or Cron Child Command Line](https://github.com/elastic/detection-rules/blob/main/rules/linux/persistence_newly_observed_systemd_cron_command_line.toml) (low, rare command line).

Close, but would not match:
| Rule | Why not |
|---|---|
| Sigma [Shell Invocation via Env](https://github.com/SigmaHQ/sigma/blob/master/rules/linux/process_creation/proc_creation_lnx_env_shell_invocation.yml) | needs `env` starting a shell, not the reverse |
| Sigma [suspicious interactive bash](https://github.com/SigmaHQ/sigma/blob/master/rules/linux/process_creation/proc_creation_lnx_susp_interactive_bash.yml) | parent must be `bash -i`, child a network tool or encoder |
| Elastic [Linux child of interactive shell](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/linux/execution_linux_suspicious_child_process_execution_via_interactive_shell.toml) | argument must be exactly `-i`/`-il`/`-li`, at most 2 arguments |
| Elastic [interactive shell via hidden process](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/macos/execution_macos_interactive_shell_spawned_via_hidden_process.toml) (and [Linux](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/linux/execution_interactive_shell_spawned_via_hidden_process.toml)) | needs a separate `-i` and a parent whose name starts with a dot |
| Elastic [child of interactive shell, macOS](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/macos/execution_suspicious_child_process_execution_via_interactive_shell.toml) | parent must be osascript, python or node |
| Elastic [environment secret collection](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/cross-platform/collection_environment_variable_secret_collection.toml) | needs `env … \| grep` with secret-like words in the parent's command line |
| Elastic [hidden child of launchd](https://github.com/elastic/detection-rules/blob/main/rules/macos/persistence_defense_evasion_hidden_launch_agent_deamon_logonitem_process.toml) | process name must start with a dot |
| Elastic [shell command via systemd timer](https://github.com/elastic/protections-artifacts/blob/main/behavior/rules/linux/persistence_unusual_command_execution_via_systemd_scheduled_task.toml) | direct child of systemd with `-c` and suspicious text |

Whatever the startup files themselves run appears under our job, and rules can judge that (inferred).

## 4. Other ways to learn the address at that moment

| Source | Sees | Does not see |
|---|---|---|
| The job's own environment: [`launchctl getenv`](https://keith.github.io/xcode-man-pages/launchctl.1.html) | `launchctl setenv` values, which new jobs already get | shell exports. Adds nothing |
| [`systemctl --user show-environment`](https://github.com/systemd/systemd/blob/main/man/systemctl.xml), [`environment.d`](https://github.com/systemd/systemd/blob/main/man/environment.d.xml) | manager's block, which user services [already inherit](https://github.com/systemd/systemd/blob/main/man/systemd.exec.xml) | shell exports not imported into it. Adds nothing |
| `/etc/environment` | Linux; the systemd user manager [already parses it](https://github.com/systemd/systemd/blob/main/man/environment.d.xml) | per-shell files; worth reading only if the job lacks it |
| [`scutil --proxy`](https://keith.github.io/xcode-man-pages/scutil.8.html) | macOS system proxy, which [curl's own sources](https://curl.se/docs/manpage.html) (options, config file, variables) do not include | shell exports; a PAC address is [useless to curl](https://everything.curl.dev/usingcurl/proxies/pac.html) |
| GNOME `org.gnome.system.proxy` | the Settings proxy. In manual mode [GNOME Terminal](https://gitlab.gnome.org/GNOME/gnome-terminal/-/blob/master/src/terminal-util.cc) and [Ptyxis](https://gitlab.gnome.org/chergert/ptyxis/-/blob/main/agent/ptyxis-agent-impl.c) set `http_proxy` etc. in their shells from it | shell exports |
| KDE [`kioslaverc`](https://github.com/nmoinvaz/proxyres/blob/master/config_kde.c) | Plasma's proxy setting | shell exports |
| `~/.curlrc` | [read by curl by default](https://curl.se/docs/manpage.html); `skill-refresher.sh` calls curl without `-q`, so a `proxy=` line should already work | everything else |
| git [`http.proxy`](https://git-scm.com/docs/git-config) | proxy given to git, readable with `git config --get` | everything else |

The GNOME row matters: a variable "seen in a terminal" may be injected by the terminal and stand in no startup file; `$SHELL -ilc` from the timer would not find it (inferred), GSettings would.

## For and against

For: the common method, used by all tools in section 1; the only one here that sees exports made in `.zshrc`/`.bashrc`; gated as proposed (seen once, direct connection failed) it touches few computers; I found no public detection rule that matches it.

Against: runs arbitrary user code unattended, daily, with the failures of section 2; `sh` needs its own time limit and group kill; misses variables typed by hand, set by a function run on demand, or added by the terminal; `$SHELL` may not be the shell the user works in; closed security products are unknown.

If built, what the sources above teach: ask for the proxy variables only, between markers; stdin from `/dev/null`; do not wait for pipe end-of-file; kill the group at the limit; set a marker variable and the oh-my-zsh/tmux ones; handle fish and csh flags apart. An alternative with no shell start: remember the address when the program sees it in the terminal (goes stale; may hold a password, then stored in a file) (inferred).
