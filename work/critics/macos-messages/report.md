# What macOS shows when skills are enabled
2 January 2027, GitHub's runners (arm64), the machine user's own GUI session: **macOS 15.8.3** (24H241) and **26.7.3** (25G342). The plists were written, loaded and removed by the
program's own `schedule`, `unschedule` and `off_launchd` out of `skill-refresher.sh` 0.8.1; only the program behind the `<skill> updates` links was a two-line stand-in. "One agent
for all" is that function for a made-up skill, hence the name "skill-refresher updates". Counted in the Notification Centre's database, held against screenshots and the log of
`backgroundtaskmanagementd`. Both systems gave the same counts everywhere.

## 1 and 2. Messages when agents are added

| | messages | when |
|---|---|---|
| 20 agents, 1-3 s apart | **20**, one for each | the first about 10 s after the first agent, then batches of 1 to 5 about every 11 s, for about a minute |
| 20 agents within 1 s | **20**, one for each | 19 after 10-11 s, the last after 21 s |
| one agent for all | **1** | after about 10 s |

- 15: title "Background Items Added", text "“pdf updates” is an item that can run in the background. You can manage this in Login Items & Extensions."
- 26: title "App Background Activity", text "“pdf updates” can run in the background. You can manage background activity in Login Items & Extensions."
- **They did not go away by themselves**: still on screen when the runs ended (one agent on 15: 8 minutes after; the stack on 26: 11). Nobody touched the mouse or closed one.
- On screen and in the Notification Centre, 15: a separate card for each, down the right edge (6 whole and 1 cut off on 1024x768; the rest below), over whatever window is
  there. 26: **one stack**, the top card readable, the edges of others behind it, no number; it was not clicked open.
- The image's own agent `start_hca.sh` had one such message; it is not counted.

## 3. Written anew, loaded, taken out and put back

| what is done to an agent | new message (worded as the first) |
|---|---|
| loaded again, no file touched (`bootout`, `bootstrap`: what a login does) | none |
| written anew **with another text**, not loaded (`schedule quiet`: a new form of the task); loading it afterwards | **one**; none |
| written anew **with the same text**, not loaded | **one** |
| enabled again while enabled (same text written anew and loaded) | **one** |
| `disable`, 45 s, `enable` | **one** |
| removed (`disable`) | none; its row leaves System Settings, its old messages stay |

- **At most three for one agent**: a fourth and fifth rewrite brought none (log: `should post advisory=false`). Seen within some 15 minutes; whether the count starts again later
  or after a restart is not known.
- 20 agents, all written anew: 21 more (one got two); done again: 19; then all disabled and enabled: none, each had had its three.
- One agent: added 1; loaded again 0; `disable` + `enable` 1; another text 1; after that 0.
- Not told apart: whether the file written or the link made anew (`ln -sfn`) brings the message. The log says "plist or executable is modified".
- Beyond the brief: **the program replacing itself** (`settle_in`, behind the links of 6 agents) brought none, also after two were loaded again and another agent was added.

## 4. The page "Login Items & Extensions"
20 agents: 20 rows, each "<skill> updates" over "Item from unidentified developer.", with a file icon, a magnifying glass and a switch (on), in one alphabetical list with all
else, several screens long. One agent: one such row. The section is "Allow in the Background" on 15, "App Background Activity" on 26.

## 5. Do the machine's settings matter

- **Yes.** The images switch the Notification Centre off (`launchctl unload -w …/com.apple.notificationcenterui.plist`, in `actions/runner-images`). As the image is, nothing shows,
  although the system posts the messages (in the log and the database). When the Centre was loaded afterwards, they appeared.
- For the other trials it was loaded first; no other notification setting was touched; no Focus was on.
- `osascript -e 'display notification …'` is no control here: it is recorded with `presented=0` and never shown.

**Not seen.** A Mac with System Integrity Protection on (off on these images) with a person at it; a real logout or restart; a Focus switched on; sound; a switch turned off; whether a message leaves by itself after more than some minutes.

**To do it again.** A temporary branch with one workflow for `macos-15` and `macos-26`: load the Centre (`launchctl enable`, `load -w`), run `schedule` for the names, `screencapture`, read
`~/Library/Group Containers/group.com.apple.usernoted/db2/db`, open `x-apple.systempreferences:com.apple.LoginItems-Settings.extension`. The scripts as run (`trial/`) and three
screenshots are in `local/critics/macos-messages/`. Branch `try-macos-messages` and its runs are deleted. bash 3.2's `declare -f` garbles a function with a here-document.

## For `docs/research.md`, "Schedulers and systems"
- macOS 15.8 and 26.7 (2 January 2027): each new launch agent brings its own message (20 agents, 20 messages, however fast), which was still on screen 8 to 11 minutes later; writing its plist anew, even with the same text, and disable then enable bring another, at most three for one agent; loading it without writing, and replacing the program behind the links, bring none.
