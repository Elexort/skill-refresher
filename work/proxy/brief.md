# Brief: updates where the internet is reached through a proxy (macOS, Linux)

You do this piece whole: the sh script, its tests, the documents. Keep `state.md` in this folder. Report once.

## What for

The scheduler (launchd, a systemd user timer) starts the program without the variables of the user's shell. Where the internet is reached only through a proxy that the shell names (`https_proxy` and the like), a person enables a skill in the
terminal, all goes well, and from then on no update ever comes; nobody is told. The developer's idea of 1 January 2027, word for word: «А мы можем сразу смотреть в терминале адрес при запуске обновления или это будет подозрительно для антивирусов?» ("Can we
look up the address in the terminal at the very time of an update, or will antiviruses find that suspicious?"). Before that they had asked what happens if a noted address changes: so noting it once is not enough. How others ask a shell for its variables, what trouble
they had and what guards of a computer make of it: `asking-the-shell.md` here; read it first, it decides the details that this brief leaves open.

Windows needs nothing: .NET goes by the system's settings. The twin stays as it is, but for texts that both have.

## What is decided

1. **Directly first.** Nothing changes for whoever has no proxy, and no shell is ever started on their computer. At work with the proxy and at home without it both work.
2. **The mark.** Every start from a shell (all commands but `run`, `status` too) in whose environment curl would find a proxy for an https address notes it in the program's folder: the address, or, if it holds a user name or a password, only that there is one. **A password is
   never written anywhere**, no file, no message, no list of processes of ours. A shell that names none changes nothing in the note. Nothing is noted while the program is not installed; `uninstall` takes the note away with the rest.
3. **Only where there is a mark, and only after the direct way has failed** (no connection, not an answer that we do not like: 403, 404 or 429 are answers), the user's own shell is asked for the address of today, once in a start, in the background, without a terminal, with a limit of time.
   If it names one, that one is taken, with its password if it has one; else the noted one, if that is a whole address. What was asked is asked once more by this way, and the rest of the start, git too, goes by it. If that does not work either, all is as it is today: no answer, later attempts,
   and each later attempt of `run` begins with the direct way.
4. **One way for every command**, not for `run` alone: an agent's shell may lack the variable as well. Where the environment of a start names a proxy itself, curl goes by it as it does now.
5. If nothing worked, the message about the host that is silent (`why_not`) says that neither the direct way nor the proxy helped, and names the address without a password. It is the sentence that `status` shows days later, so it has to be clear there.

6. **What `asking-the-shell.md` settles.** It is the common way (VS Code, Zed, JetBrains and others), and no public rule of a guard matches it, so it is built; what is found out about the closed ones comes from the piece on antiviruses. One cluster of letters, `-ilc`, never ` -i ` by itself: a public rule looks for that
   with bash. Only the variables in question are asked for, between marks, into a file and not through a pipe that a daemon may keep open. A variable of ours tells the start-up files what is going on, and the ones that keep oh-my-zsh from asking and tmux from starting are set. No look into the settings of GNOME, KDE or
   macOS: a case of its own for each. Where the terminal puts the variable in by itself from those settings, the shell does not know it when asked, and the noted address serves.

Open, yours to decide: where in `fetch`, `web` and `many` this stands, so that it is there once; the form of the note; which shells are asked and how each is called; what a start tells the shell so that start-up files and their tools stay quiet; the limit of time; how the answer is told from what the
start-up files print. Ask me before you add a command, a flag, a question to a person or a new file outside the program's folder.

## Tricky places

- The user's start-up files are anybody's code: they print, wait for an answer, start tmux, another shell or a daemon that keeps our output open, take ten seconds, or fail. None of this may hang a start, kill it, or leave processes behind. Neither macOS nor every Linux has `timeout`.
- `run` on macOS ends with its own task (`a_run`, `off_launchd`), and whatever a run leaves behind is killed by launchd and systemd: a daemon of the user's that we have started with their shell goes too. Say in the report what that means for `ssh-agent` and the like.
- An interactive shell takes the terminal if there is one: from a command that a person or an agent has started it must not get hold of it (Ctrl+C, job control, the dialogue's screen).
- The tests' hosts answer on `http://127.0.0.1`; curl takes `https_proxy` for https only, and `HTTP_PROXY` in capitals not at all. What is handed to curl has to work for both. The stand-in for a proxy and for "the direct way fails": a name that nobody resolves, and a small proxy that knows it.
- `curl` also reads `~/.curlrc` at every start, and git its own `http.proxy`: whoever has written the proxy there is served already, and must not be worse off.
- macOS's sh is bash 3.2, its awk is not GNU's (`docs/testing.md`); the sh script has no local variables (`ARCHITECTURE.md`, "Easy to break").
- What `run` throws away before each attempt (`docs/hosts.md`, the end of "A question").

## Tests

A scenario of its own, on macOS and Linux: directly nothing, the shell knows: it works, for curl and for a clone of git; the address in the start-up file is another one than the noted one; a variable that was only typed in: the noted one; an address with a password works and is found in no file under the made-up home
afterwards, nor in what was said; a shell that hangs, that prints, that leaves a daemon with our output, that is none of the known ones; neither way works: the message, and nothing else is changed; the direct way works: no shell was started (a start-up file that leaves a trace tells); without
a mark none was started either. Put each fault in once and see the test find it. Then the whole suite in WSL, once with the system's shell and once with macOS's (`CLAUDE.local.md` of the main checkout has the commands; `local/` is there, not in your worktree), and GitHub's run of your branch for macOS.

## Documents

`docs/hosts.md` (a question), `docs/research.md` (what of `asking-the-shell.md` lasts), `ARCHITECTURE.md` (a line in "Questions to a host", and the note among the files), a line or two for README's "Technical details": not into README but into your report, in English and in Russian, for the developer reads them first. `VERSION` 0.8.1 in both
scripts, a heading in `CHANGELOG.md` with at most one point, in the words of a selling point.

## Frame

Work in the worktree `~/source/repos/skr-proxy`, on the branch `proxy`; commit there, push that branch (GitHub's tests start by it; a push costs a run of 80 minutes, so push when the suites have passed here). Merging is mine. Never start the program with the real home folder. Another agent works on antiviruses in
`work/antiviruses/`; it changes neither script. A review by a separate agent on Opus is part of your piece (`~/.claude/CLAUDE.md`, "Review"). What is beyond about 100 lines of script is a sign that the design should be simpler: then ask.
