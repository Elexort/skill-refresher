# Brief: a moving picture of the interactive mode, for README

README tells what the program does; a stranger decides in some ten seconds whether to read on. A picture near its top is to show the interactive mode at work: the program starts, finds the skills, one chooses by numbers, and
it says ENABLED in green.

## What to make

- **`tests/picture.py`**: makes the picture by one command, from what the real program shows, not from text typed by hand: it plays the dialogue with the made-up skills of `tests/demo.py` (see there how `terminal.play(...).screens` gives the
  screen at each question) and writes the picture. So when a text of the dialogue changes, the picture is made anew by one command.
- **`.github/interactive-mode.svg`**: the picture. An SVG that moves by CSS keyframes inside it.

## How it has to be

- GitHub shows it through `<img>`: no script, no font or file from outside, all styles inside. Font: `ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace`. A different font on the reader's side must not break the columns or run out of the frame: place
  each line by itself and give it `textLength` where that helps, or leave room.
- A dark terminal window with round corners and a plain title bar, good to look at on GitHub's light and dark pages alike. Contrast as for text to be read. Green only what the program itself paints green (`paint` in `skill-refresher.sh`).
- README is some 830 pixels wide on a desktop: the text no smaller than 13 pixels there, so about 84 columns at most (`play(..., columns=…)` breaks the lines as the real one does).
- **The story**, at most some 20 seconds, then again from the start: the command `skill-refresher` is typed; the list of skills; a number is typed; the question about programs; numbers are typed; the days; the number is typed; the result, and the list with ENABLED. Each question takes the
  place of the last one, as in the real program. Each screen stands long enough to be read, the last one the longest. Choose the skill and the answers that make the shortest and clearest story. Take a home where one skill is enabled already, not the very first start:
  that one ends with a long text on how the program was installed.
- Where nothing moves (`prefers-reduced-motion`, a viewer without CSS animation) the most telling screen is seen, whole: the one with ENABLED.
- Light: below 60 KB. A `<title>` and `<desc>` for those who do not see it.

Everything else about its look is yours to decide.

## Mind

- Another agent is changing the scripts and `tests/` in this checkout meanwhile. So work on a copy: `git archive 186dfc3` into a folder of your own under the scratchpad, and put only the two files above into the checkout at the end.
- `README.md` is not touched. Say in the report which line shows the picture there, with a text for `alt`.
- Look at what you have made, as pictures: Edge without a window (`"C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" --headless --screenshot=… --window-size=…`, a profile folder of its own by `--user-data-dir`), each screen of the story, inside an `<img>` on a white and on a dark page (`#0d1117`),
  at 830 and at 390 pixels wide. To stop it at a moment give a copy of the picture a negative `animation-delay` and `animation-play-state: paused`. No window may open: the developer may be at the computer.
- Nothing personal in the picture: no user name, no path of this computer.
- Longer runs on Windows by `python -X utf8 local/fast.py …`.
- Commit the two files by name, on the branch the checkout is on; do not push.

## Report

Your last message: what the story shows, how long it is, how large the file is, how you have looked at it and what you saw, the paths of two or three of the screenshots (leave them in the scratchpad), the line for README, the line for `docs/testing.md` on `tests/picture.py`.
