# View: odd behaviour (letter O) → `work/critics/odd.md`

What does the program do when it is used otherwise than meant, or when the world is not as it should be, and is that what a person would expect? For each thing: what was done, what came, what state was left behind, does the next start put it right.

Begin with what the tests do not cover: `docs/testing.md` says what they do, and the names and heads of the scenarios in `tests/test.py` and the chains in `tests/paths*.py` show the rest. Do not repeat what they hold already. Among the things to try:

- orders and repetitions of commands; flags in odd places, doubled, with `=`, without a value, unknown, in capitals; names mistyped, with spaces, with letters of other scripts, with a slash, `.`/`..`, a path in place of a name, an address of another page of the host, an address with a query or a `#`; empty arguments; several skills at one go; answers in the dialogue that are not numbers, are too large, doubled, pasted with several lines at once;
- two starts at once, of every two commands that may meet: the daily start, the dialogue left open for hours, `uninstall`;
- Ctrl+C, a window that is closed, a killed process, at each stage: before the first question, while it searches, while it puts files in place, while it schedules; and what the next start then says;
- no network, half an answer, a page of a hotel's login in place of the answer, a host that takes very long, one that answers with an error of its own, a redirect;
- a full disk; folders that cannot be written to or read; a home that is read-only; files that are open elsewhere; a folder that is renamed, moved, or gone between two steps or two days; folders that are replaced by a file, or the other way round;
- clocks set forward and back by an hour, a day, a year; a computer whose clock is wrong from the start; the change to summer time;
- damaged files of the program's own: each of them empty, cut in half, full of zeros, with `\r\n`, from a later version, with a key twice; its folder deleted in part; the task deleted or changed by hand;
- one folder by two ways (links, junctions, letters in another case, a drive made by `subst`, a UNC path), a skill's folder that is a link to another skill, a circle of links;
- very many skills (hundreds), a skill with thousands of files or hundreds of megabytes, a very large `SKILL.md`, an empty one, one in another encoding or without a head, names with up to 255 letters.

Both systems. At the end a table of all that was tried, a line each, with "as expected" or the number of the finding.
