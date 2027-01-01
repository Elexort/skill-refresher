# The twins: do the two scripts do the same? (version 0.8.1)

## In short

Looked at: whether the two scripts do the same, by reading both whole side by side, by the same scenes, commands and dialogues, run on Windows and in Linux under WSL, and by chains of `tests/paths.py` compared between them.
The large things are alike: what is done to folders, how a version waits and how a source is found gave the same answers, files and states.
Found: differences in the small rules (case of letters, order, what a record may lack), two of which change what gets updated, and one piece of advice that leads nowhere on both.

## Findings

**W-1 (2) A skill that its author has moved is followed on Windows and reported as removed on macOS and Linux, if the `name:` in its SKILL.md is spelled in another case than the folder of the installed copy.**
*How*: `skills/demo` with `name: demo`, enabled by its page; one push removes `skills/demo/SKILL.md` and adds `other/thing/SKILL.md` with `name: Demo` and a changed text, dated 5 days back; two daily runs; `status`.
*Came*: Windows: "updated from GitHub: maker/skills, folder other/thing / up to date", the new text installed. sh: "its author has removed it, or has moved it and it is not certain where", the old text, no more updates. With `name: demo` both follow.
*Should*: the same on both. Windows is right: names are compared without case everywhere else (`enable <skill>`, names of programs).
*Both scripts?* tried on both. *Where*: `inner_name` and its caller `by_name` (`!= "$skill"`, and the key `name:` itself) / `Get-InnerName` (`-match`, `-eq`).
*What to do*: compare without case in the sh script. A line or two.

**W-2 (2) An entry of `~/.agents/.skill-lock.json` that has no `skillPath` is believed on Windows and passed over on macOS and Linux.**
*How*: a skill in `~/.agents/skills/demo`; the lock file has for it only `sourceUrl` (and `sourceType`); the repository has `skills/demo`; `enable demo`.
*Came*: Windows: "Automatic updates are enabled now, from GitHub: maker/skills". sh: "not found where it is from. If you know it: …", exit 1. (skills.sh of the stand-in does not list it; where it does list a repository, sh would go by the search, not by what is written down.) Whether today's `npx skills` writes such entries I could not check.
*Should*: README, "Where a skill is from has often been written down when it was installed"; the same on both.
*Both scripts?* tried on both. *Where*: `recorded` (`json '@ sourceUrl skillPath'` prints only objects that have every key) / `Get-Recorded`.
*What to do*: take `sourceUrl` without `skillPath` in the sh script. A few lines.

**W-3 (2) The command that `status` gives for a skill whose state cannot be read does not work, with either script.**
*How*: enable a skill; empty `~/.skill-refresher/demo/state` (or fill it with rubbish); `status`; then the command it names.
*Came*: `status`: "demo: its state cannot be read. Enable its updates again: … enable demo". `enable demo`: "there is no public repository  on . Nothing was changed.", exit 1, and `status` goes on saying the same. The way out that I saw: `disable demo`, then `enable` with the address.
*Should*: the advised command enables it again, or the advice names one that does.
*Both scripts?* tried on both, the same words. *Where*: `enable_one` (`load "$ROOT/$skill"`, its failure is not looked at) / `Enable-One` (`[void](Read-State …)`).
*What to do*: where the state cannot be read, look for the source as for a skill that is not enabled. A few lines.

**W-4 (3) Of two folders of a repository that fit equally well, the two scripts can take different ones.**
*How*: a repository with `x/B/demo` and `x/a/demo`, both once with the installed text, then each changed differently; skills.sh lists it; `enable demo`.
*Came*: the state has `path x/a/demo` on Windows, `path x/B/demo` with sh: from then on the two systems install different texts.
*Should*: one order. sh sorts bytes (`LC_ALL=C`), `Sort-Object` sorts by the words of the language, without case (punctuation too has another place in it).
*Both scripts?* tried on both. *Where*: `ranked` / `Get-Ranked`. Needs two candidates of equal rank and equal length of path.
*What to do*: sort by ordinal in the .ps1, as `Get-Candidates` does. A few lines.

**W-5 (3) `disable` wants the exact case of a skill's name with sh, not on Windows.**
*How*: an enabled `demo`; `disable Demo`.
*Came*: Windows: "Automatic updates of Demo are disabled." sh: "automatic updates of Demo are not enabled. Say which one: … They are enabled for: demo", exit 1. The same the other way round with a skill whose folder is `Demo`.
*Should*: the same on both. Windows is right: `enable DEMO` finds `demo` with both scripts.
*Both scripts?* tried on both. *Where*: `disable_one` (`grep -qxF`) / `Disable-One` (`-notcontains`).
*What to do*: take the exact name, else the one that differs only in case, as `enable_one` does. A line or two.

**W-6 (4) Addresses and options typed with capitals are taken on Windows and refused or misread by the sh script.**
*How*: `enable` with `https://WWW.github.com/…`, with `…/Tree/main/…`, with `….GIT`, or `enable x --SAFE-DAYS 3`.
*Came*: Windows takes all four. sh: "the address must be a page on github.com, …" (untrue of the first), "this is not the page of a repository or of a folder in it", "the repository GitHub: maker/skills.GIT was not found", the usage text with exit 2.
*Should*: the same on both.
*Both scripts?* tried on both. *Where*: `understand` (`${a#www.}` before the host is lowercased, `case` by exact letters) / `Read-Address` (`-replace`, `-split` ignore case).
*What to do*: lowercase the host before `www.` is cut; the other two hardly matter. A line.

**W-7 (4) Lists stand in another order on each system.**
*How*: (a) two repositories with the installed text, no installs, 10 and 9 stars, names `Zed/skills` and `abc/skills`; `enable demo`. (b) enabled skills `demo`, `tool` and `Extra`; `status`, `disable`.
*Came*: Windows: abc, Zed (by name). sh: Zed, abc: after the installs it sorts the rest of the row as text, so 10 stars stand before 9. An agent may take the first. (b) Windows: demo, Extra, tool. sh: Extra, demo, tool (`"$ROOT"/*/state` by bytes).
*Should*: one order.
*Both scripts?* tried on both. *Where*: `offers` and the end of `candidates` (`sort`), `enabled_ones` / `Save-Offers`, `Get-Candidates`, `Get-Enabled`.
*What to do*: sort by the same keys on both. A few lines.

## Held

- Reading both function by function: the lists of programs and folders, the constants (wait and its three hours, pauses, page sizes, limits), the questions to the hosts and their order, retries and the rate limit, how a version is counted and waits, the search and the choice, what is moved away, clones, the parsing of arguments and the usage text, but for what is found above.
- The same states and commands on both (33 scenes: enable and disable, refusals, waiting, a moved, renamed, removed skill or repository, no answer, half an answer, wrong bytes, a rate limit, install over another skill, clones, links, folders moved by variables, GitLab and Codeberg, a lock file and `gh skill` records, a disabled task): the same answers, exit codes, files, states, tasks, notes and requests, but for what is found above, platform wording and paths.
- The dialogue: 12 scenes (choosing, many skills, the menu with skills enabled, days, `install` asking where, an unsure source, no network, wrong answers, `?`, Esc): all 189 screens alike but for colour, and the same states after them.
- Requests to the hosts: equal in most steps. Where they differ the answers do not, and only two steps differ by a request that counts against GitHub's hourly limit (install of an address with no skill: sh asks one more; install when the scheduler refuses the task: Windows one more).
- 157 chains of `tests/paths.py` that break nothing off, run on both and compared: no difference that I can put down to the scripts (what differs comes from the file system, the system's own error texts and, once, the speed of the run).
- A file system without case (macOS): the sh script asks whether it is there and refuses two files that differ only in case, as the .ps1 does (read, not tried).

## Meant, and still odd

- The .ps1 refuses a version with a name that Windows cannot hold (`con.txt`, `a.`), which the sh script installs: one skill can be had on one of a person's computers and not on the other.
- A proxy named only by the variables of a terminal is used for all requests by the sh script; on Windows only git goes by it, the rest goes by the settings of Windows (`docs/hosts.md`; by reading). README does not say so.
- Where a file cannot be moved away, Windows passes on the system's own message and the sh script says "nothing can be written to …".

## Not looked at

- macOS itself and its bash 3.2 and awk: everything "sh" here is Linux under WSL. How: the scenes on a Mac.
- The real hosts, `npx skills`, `gh skill` and the real schedulers (W-2 rests on whether an entry without `skillPath` occurs).
- What is seen in a real terminal: redrawing, widths, colours, Ctrl+C.
- The chains that break a run off at a numbered point: the points differ between the systems, so their results cannot be compared.
- Not followed up, being no matter of the twins: of all 608 chains, run under WSL only, the checks of `tests/paths.py` marked four:
  - `nothing, claude newest: other by address silent at 4, adds folder next, install other claude broken at 16, deletes folder, on by address` (enabled, but no task);
  - `file, claude link to other clone: in use, on by address, set free, install other claude, install silent at 1, install claude` (a file in the skill's place is not updated and nothing says so; marked on Windows too);
  - `other clone with worktree, claude empty: install other broken at 15, puts mine there, off broken at 48, off`;
  - `newest, claude link into checkout: in use, off, set free, in use, install shared, set free, install other broken at 46, install, install other claude`.

