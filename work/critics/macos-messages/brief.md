# What does macOS show a person when skills are enabled?

Given by the lead. Result: `work/critics/macos-messages/report.md`, at most 60 lines, and the two or three screenshots that prove it in `local/critics/macos-messages/` (not in git).

## What it is for

On macOS this program makes one launch agent for each skill that it updates (`schedule` in `skill-refresher.sh`: a plist in `~/Library/LaunchAgents`, whose first argument is a link
named `<skill> updates`, so that System Settings show that name). One thing has to be decided: do we keep one agent for each skill, or have one for all of them? For that we need to
know what the person sees in both cases. Nobody has looked yet.

## What to find out

On GitHub's machines with macOS 15 and macOS 26 (if there is an image of it), in the session of the machine's own user:

1. `enable --all` with 20 skills: does macOS show a message for an agent that was added, and how many: one for each, one for several, or none? What do they say, how long do they stay, what is left
   of them in the Notification Centre? Adding them one after another as the program does, some 1 to 3 seconds apart, and all within one second.
2. The same with one agent for all skills.
3. What comes when the plist files are written anew with another text (what the program does to all of them when the form of its task changes) and are loaded again; and when an agent is taken out and put back (`disable`, `enable`).
4. What the page "Login Items & Extensions" of System Settings looks like with 20 of them, and with one.
5. Is whether these messages are shown a matter of the machine's settings there (notifications off for these images, a "do not disturb")? If you see none, prove that one would have been seen: show some other
   message of the system or of `osascript -e 'display notification …'` in the same way, and look into the system's log for what the background task management decided (`log show` with the process `backgroundtaskmanagementd` and its like, `sudo sfltool dumpbtm`).

## How

- `docs/testing.md`, "Traps": for a question about a clean machine push a temporary branch that holds only a workflow of its own; delete the branch and its runs afterwards. `screencapture` works there, System Settings included. `docs/research.md`, "Schedulers and systems", has what is known.
- The plist files: take the text from `schedule`, with a small script in the place of the program; or use the real program with the tests' stand-in for the hosts (`tests/test.py`, `t.Home()`), whichever is less work. If you make them by hand, say in the report what differs from ours (the link as the first argument matters for the name that is shown).
- Screenshots come back as artifacts of the run: look at them yourself with the tool Read.
- Name the branch `try-macos-messages`. Nothing goes to `main` or `next` from you but your report, as a commit by name with `[skip ci]` at the end of its first line, on `next` in the main checkout, without a push.
- On this computer nothing may run but git, `gh` and small text tools until the file `local/quiet` in the main checkout is gone: somebody measures seconds here.
- At most 5 macOS machines work at once for this account and others need them too: no more than two of yours at a time.
- No names, addresses or keys of anybody in what goes to GitHub.

## The report says

What was seen for 1 to 5 on each system, with the number of messages; what could not be seen and why; how to do it again, in a few lines; and one line that could stand in `docs/research.md`. No advice on which of the two ways to take: only what the person sees.
