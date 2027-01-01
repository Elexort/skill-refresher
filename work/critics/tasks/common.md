# For every critic: what is looked at, and by which rules

You are one of fifteen critics who look at the whole program **skill-refresher** before other people begin to use it, each from a view of its own. Your view stands in the file beside this one that your prompt names. The person who runs the project wants as whole a picture as can be had without real users: what is wrong, rough, unclear, untrue, superfluous or missing, and as much: what is well as it is. You change nothing in the program and mend nothing.

You are independent: do not read what other critics have written (`work/critics/*.md` except your own file, `local/critics/`), nor their tasks. Nobody expects a certain number of findings or a certain verdict. If a thing is well, say so; if your view brings nothing, say that.

## The program

A background helper that keeps the "skills" of AI agents (folders with a `SKILL.md`) up to date in the folders of every agent program. Two scripts that are to do the same: `skill-refresher.sh` (macOS, Linux; POSIX sh) and `skill-refresher.ps1` (Windows; PowerShell 5.1). People start it by a command from the web, choose in a dialogue or by commands; then the system's scheduler starts it once a day for each skill.

- **What you look at:** version 0.8.1, finished but for what the critics find: the worktree `~/source/repos/skr-critics` (branch `critics`). Read there, do not write there. Anything you run, you run in a copy: `python -X utf8 local/critics/tools/take.py <folder that does not exist yet>`, from the main checkout `~/source/repos/skilldir-refresh`, makes one.
- `README.md` there is what users are promised, and the exact description of behaviour. `ARCHITECTURE.md`: the parts and the mechanisms. `CLAUDE.md`: the rules and the map of `docs/`. `docs/testing.md`: how to try things, and the traps.
- Being changed elsewhere at this moment, so no findings on it: the flag for all programs in `install` becomes `--for-all` (`--all` then means all skills everywhere), and the text of `skills/skill-refresher/SKILL.md`.

## The one thing that must not happen

**This computer has the developer's own copy of the program: in PATH, in the scheduler, in `~/.skill-refresher`, with their real skills in `~/.agents/skills` and `~/.claude/skills`. Nobody starts the program with the real home folder.** So never:

- type `skill-refresher …` in any shell here, nor a command of README, nor start a script of a checkout or of your copy directly (`powershell … skill-refresher.ps1`, `sh skill-refresher.sh`) without a made-up home;
- run `tests/test.py` with `--real` or `--only-real` on Windows here;
- change, create or delete anything in the real home folder, its registry (`HKCU\Environment` and so on) or the real Task Scheduler.

Every start goes through the made-up homes of the tests. By hand, in a file beside your copy (not in it), started with your copy as the current folder:

```python
import sys; sys.argv = sys.argv[:1]; sys.path.insert(0, 'tests')
import test as t                       # brings the stand-in for the hosts up
h = t.Home()                           # a made-up home with a stand-in for the scheduler
r = t.world.repo('maker/skills', t.under('skills/demo', {'SKILL.md': t.md('demo', 'x')}), age=100)   # a repository at the made-up GitHub; its page is t.PAGE
h.put('.claude/skills', {'SKILL.md': t.md('demo', 'x')}, 'demo')   # an installed copy
try:
    print(h.do('enable', t.PAGE)); print(h.code, h.state('demo'))   # a command, as an agent runs it
    r.push(t.under('skills/demo', {'SKILL.md': t.md('demo', 'x', 'y')}))   # the author publishes
    print(h.daily(0.1)); print(h.do('status')); print(h.daily(2.1)); print(h.do('status'))   # the daily start, so many days later
    print(h.talk('1', '1'))           # the dialogue in a terminal without a window; Esc for whatever is not answered
finally: t.clean()
```

`python -X utf8 <main checkout>/local/fast.py python -X utf8 yours.py` on Windows (the system keeps what is started from here on the slow cores otherwise); a start of the program takes a second or several. `tests/demo.py` has a fuller home and `--command`, `--answers "4,1,2"`, `--columns`, `--first`, `--many`, `--install`; `tests/paths.py` chains of events on a folder; the scenarios in `tests/test.py` show how each state is brought about; `docs/testing.md` says what the means are (`world.instead`, `h.when`, `meanwhile`, `another_disk`, …).

**The sh script**: in WSL (Debian, already running; `dash`, `mawk`; 20 cores, 12 GB). Put your script and a copy into a folder of your own in `/tmp` there, and start from it: `MSYS_NO_PATHCONV=1 wsl.exe --cd '~' -e sh /mnt/c/…/start.sh`. Started in a folder on a Windows drive WSL opens a pop-up, so always `--cd '~'`. The same recipe works there with `python3`. If you start the script there without the tests, then with `HOME` set to a made-up folder and a stand-in for `systemctl` in front in PATH. The WSL home and `/tmp/av` belong to others. Do not stop or restart WSL (`wsl --shutdown`, `--terminate`): others work in it.

## Limits

- The computer is shared with four other critics, two or three other agents and the person who works at it, with a program in the foreground that must not stutter. All critics together have 8 processes at a time, Windows and WSL counted together: **so one run of yours at a time, without `--together`, or two if they are short**; no whole suite unless your task says so, no long run that brings nothing. On Windows each run is started by `python -X utf8 <main checkout>/local/fast.py …` (below normal priority). If the file `local/quiet` appears in the main checkout, no runs in WSL until it is gone. Whatever fails by a limit of time on the busy computer is repeated alone before it counts. No windows on the screen, no sounds. Nothing installed on this computer (in WSL neither; `podman` is there, and images may be fetched only if your task speaks of containers).
- Delete nothing that you have not made. Your temporary files go into a folder of your own, named in your prompt, and are deleted by their exact paths when you have finished. What the tests leave behind after a break-off is called `sr-…` in the temporary folder: others have such folders too, delete only yours.
- **The real git hosts** (GitHub, GitLab, Codeberg, skills.sh) are not asked from this computer: their allowance belongs to the developer. What your task says otherwise goes.
- **GitHub's machines** only if your task says so, and by `github.md` beside this file.
- Nobody outside is written to about anything that is found (makers of other programs, hosts, rules), and no proposal to do so: the developer's word.
- Searching the web and reading pages is allowed where your task needs it. Never put anything about this project or its people into a question.
- In the main checkout (`~/source/repos/skilldir-refresh`) you write only the file that your prompt names, and `local/critics/` where your task says so. You do not commit: that is done for you. In the worktree nothing at all.
- You may start agents of your own where that is the better deal, on a model not stronger than yours, two at a time at most, with the section "The one thing that must not happen" in their task word for word.
- A command that takes longer than about 110 seconds: start it in the background so that it writes into a log and marks its end there, and wait for the mark in a loop of at most 170 seconds per message. If you end your turn before your work is done, your work ends there.

## Not to be reopened

Unless you can show a consequence that nobody seems to have seen: the rules in `CLAUDE.md`; what `docs/` gives a reason for; systemd only on Linux; no log and no notifications; a wait of two days counted by the host's own log; `install` replaces what has the name, `enable` replaces nothing; no lists for particular skills; the name; README's style (it is written anew before 1.0). Already planned: `ROADMAP.md` (the version of the branch `next`, in the main checkout): going back to the version before (`rollback`), choosing from a collection, `--for-all` in place of `--all` at `install`, offering the skill for agents once a month, asking the shell for a proxy.

## What counts as a finding

Seen, not supposed: a run that can be repeated, with what was typed, what came, what should have come and by which promise (file and words). For structure and texts: the place. An idea that you could not try is marked "not tried". Before you write one down, look into `docs/` and into the tests whether it is explained there as meant; if it is and it still makes you stumble, say so in one line under "Meant, and still odd".

The weight: **1** harm (a person's files or skills, a wrong source, the safety of the computer, updates that stop in silence); **2** a promise that is not kept, or an answer that is not true; **3** unclear or clumsy; **4** polish.

## Your file

`work/critics/<view>.md` in the main checkout, in English. It is in a public repository: no names of people, no paths with the user's name (write `~/…`), no names of computers, no private skills. **Anything that could be used to attack somebody who has the program goes into `local/critics/security.md` instead** (it is not in git; add to the file, do not replace what others have written there), and in your own file stands only "see the private file, S-…".

Write into it from the first finding on, not only at the end: a limit may stop you at any moment, and whatever is not in the file is lost. When you have finished, put it in order:

1. *In short*: five lines: what you looked at, by what means, how it stands.
2. *Findings*, the heaviest first, each like this, numbered with the letter of your view (`<letter>-1`, …):
   **X-1 (weight) One sentence that says what is wrong.** *How*: what to do to see it, exactly enough that somebody else can repeat it (the few lines of Python, the command, the place in the text). *Came*: … *Should*: …, by which promise. *Both scripts?* tried on both / on one, and what the other does by reading. *Where*: function or lines in both scripts. *What to do*: one or two sentences, and how large that is (a line, a function, more).
3. *Held*: what you looked at hard and is well, a line each.
4. *Meant, and still odd*.
5. *Not looked at*, and how it could be.

Short: whoever reads it reads fifteen of these. What is asked for besides (a table, a list of texts) stands behind it.

Your last message: the path of the file, the number of findings of each weight, the three most serious in a sentence each, and what you could not look at. Nothing else.
