# How complete is skill-refresher on its way to 1.0?

31 December 2026. From reading alone: README, documents, both scripts (as of 16:36, 0.7.0 in work and counted as done), the repository's public settings, `npx skills` as of today, issues of comparable tools. Nothing was run.

**In short.** What the program does to a person's files, how it finds a source, waits and leaves again is well covered. What is missing lies around that: a way back from a bad update, the program's own update channel, networks behind a proxy, and what a
stranger reads first. Most of it is small.

**Changed since the roadmap was written:** `npx skills` released its wait in 1.13.0, on 29 December. `ROADMAP.md` ("ready and not released") and `docs/research.md`, "Other tools", are out of date. See 2A.

## 1. What is missing

### Before 1.0

**1. The program has never renewed itself from its real repository** (`docs/testing.md`, "Not covered"; with a stand-in it is tested well). This is the only way a mistake can be mended on other people's computers: if it fails there, no later version arrives and nobody is told.
- *Takes:* small. `tests/real.py` gives the script a low version number and lets it renew from `main`; and once somebody looks whether the first version after 0.7.0 reaches an installed copy by itself.
- Write down with it what to do about a bad release (read from the code): taken back within two days, it reaches nobody; later only a higher number helps, and that takes two days as well; two script changes within two days put both off; the command from the web brings the newest program at once. Users should know the last one.
- *Sure:* very.

**2. No way back to the version before.** A skill updates overnight and is worse, or speaks of commands the installed tool lacks. One can only disable updates and fetch the old files by hand; an address of a commit or tag is refused. The project has its own case: `STATE.md` warns the developer
off `browser-use`, whose new skill does not fit the installed program.
- *Go by:* the most wanted request about versions at `npx skills` (issue 11, 32 votes) names "your setup breaks silently" and no way to "roll back" among its reasons; pinning has 8 votes there (500), 7 at Claude Code (63986). I found no issue about a way back alone. Skill Hub (nimonht), which also updates on a schedule, has `rollback`.
- *Takes:* medium: a command, a row in the dialogue and "skip this version until a newer one comes", in both scripts; the state already holds the commit before the last update. At the least, small: a paragraph in README on doing it by hand.
- *When:* the paragraph before 1.0; the command too, if there is no hurry. *Sure:* of the gap very, of the demand fairly.

**3. The program's own update channel is unguarded.** Whoever gets into the GitHub account runs code on every user's computer two days later; the wait helps only if somebody notices, and nobody is set to. `main` has no protection, private vulnerability reporting is off, there is no `SECURITY.md`. The
roadmap speaks only of keeping unfinished work out of `main`. For whoever must decide whether to trust the program this is the first question.
- *Takes:* small: a rule on `main` against rewriting and deleting it; private reporting on; a short `SECURITY.md`; and `status` says when a new version of the program itself is waiting, with a link to the change. That sign does not depend on the account. Signing: 2B.
- *Sure:* very.

**4. Behind a proxy it can be enabled but then never updates (macOS, Linux).** In a terminal curl takes the proxy from the shell's variables; the scheduler's start does not have them. The project solved this for moved folders (`CODEX_HOME`), not for proxies, and no document mentions them. Windows uses the system's setting.
- *Go by:* the code (not tried). Four issues in two similar apps, all from Chinese-speaking users: Skills Manager 656 (solved by entering the proxy), 621, 665; cc-switch 8813. None found at `npx skills`, which runs in the terminal.
- *Takes:* small: `enable` notices such a variable and says what to do (a line in `~/.curlrc`, which the background start does read), and README says it too. Noting the proxy itself is medium, and the address may hold a password.
- *Sure:* of the fault very, of how many it hits less.

**5. Windows 10 and macOS 13 and 14 are promised but were never tried** (`docs/testing.md`). Windows 10 still has 25.7% of Windows desktops (StatCounter, November 2026).
- *Takes:* small: GitHub's `windows-2022` machine in the tests, which is close to Windows 10 but not the same, and the dialogue once on a real or virtual Windows 10. GitHub has no macOS below 15: try it elsewhere, or promise "15 and newer; 13 and 14 should work".
- *Sure:* that it is untested, very; that something breaks, no.

**6. README leaves a stranger's first questions open.** Small; additions, as the developer has approved the text. Sure: fairly.
- *Why not `npx skills update`?* Not a word. Three lines: by itself, whatever installed the skill, your files stay.
- *What does it look like?* No picture; Skills Manager shows seven. `tests/demo.py` can produce the screen.
- *What does the protection cover?* Only updates. A first `install` comes at once, and the known attacks were on first installs (JFrog, December 2026). The bullet "With protection" should say so.
- *"One tiny file"* has 270 to 290 KB and over 4,000 lines. Whoever opens it before pasting the command will doubt the rest. "One file".
- *The fix is out, how do I get it now?* By `enable <skill> --safe-days 0`, then `--safe-days 2`; written nowhere. The design turned down a flag `--now`; a sentence is enough.
- The repository has no topics to be found by. The list of folders came from an MIT project: add its copyright notice, to be safe.

**7. `status` promises "whether all is well" and leaves out two things.** It does not say if the program's own renewal is refused or long overdue; and a skill last checked six weeks ago still shows `ENABLED`, only the date gives it away. As there is no log, `status` is also all that a user can send, and there is no form for a report.
- *Takes:* small: a line for the program, a remark if the last check is over a week old, an issue form asking for the system and the output of `status`. *Sure:* fairly.

### After 1.0

**8. An author with a set of skills must give one command for each:** `install` with the address of a collection refuses. Of 64 skills in `docs/research.md` 40 came from big collections, and `npx skills add <repository>` lets one choose or takes all. Medium: a question with several answers, and a word for "all its skills", as `--all` means all programs.
Before 1.0 if authors are to be the main road to users. Sure: fairly.

**9. Upgrades from every released version.** From 1.0 on people jump from any old version to the newest. A tag and a release for each version, from 1.0 on; and with the version after it a test that starts from the real old script and its state. Small. Sure: very.

**10. The weekly test on all three systems.** The roadmap plans only `defender`, on Windows. The program relies on undocumented answers of GitHub and skills.sh. Run `--only-real` everywhere, and compare the list of programs with that of `npx skills`. GitHub stops scheduled jobs of a public repository after 60 days without activity. Small. Sure: very.

**11. `install` says how young the repository is.** The false skills of December lay in repositories made for the purpose. The program knows the birthday already, so a line in the answer costs no request. It only tells and decides nothing; still, agree it with the developer (`CLAUDE.md`, narrow signs). Small. Sure: fairly.

### Only if somebody asks

**12. Private repositories, or a GitHub login for more than 60 questions an hour.** Asked for at `npx skills` (issues 162, 474, 1441: 16, 5 and 3 votes), but a background program that holds a person's token costs trust. Medium to large.

## 2. Questions for the developer

- **A. Does a release still make sense, now that `npx skills` has a wait?** I would say yes. Nothing starts it by itself, which was the roadmap's condition; the wait is off by default and begins anew with any commit in the repository; the request to keep a person's edits (455) is still open. But a line in a scheduler now brings its
  users close, so the difference has to be said early in README. Look again right before the release.
- **B. Sign the program's updates with a key that is not on GitHub?** Then a stolen account alone is not enough. Tauri's updater requires it, Sparkle recommends it. Against: much work, `openssl` is not on every Linux, a lost key ends all updates, and a key on the computer where agents work protects less. I would release with point 3 and decide when there are users.
- **C. The address is for ever.** Authors will copy `raw.githubusercontent.com/Elexort/skill-refresher/main/…` into their pages. Installed copies survive a renaming; those commands may not, and a stranger who takes the freed name would answer them. I would keep the address, never rename anything in it, and so settle the names before 1.0. A domain of one's own can lapse.
- **D. What does 1.0 promise?** I would write one sentence: the commands and flags in README go on working in all 1.x.
- **E. Is silence right when a skill has failed to update for weeks?** Today only `status` tells; a notice would go against the rule. I would keep the rule and do point 7.
- **F. Skills inside projects.** `npx skills add` installs into the current project by default, so some newcomers will read "No skills were found". I would not update projects, but say in that message that only the home folder is looked at.

## 3. Looked at and sufficient

- A person's files, broken-off updates, clones: thought through and tested in unusual depth.
- Getting rid of it: `uninstall` takes everything out and says what.
- A repository renamed, or made anew by a stranger, the program's own too: it is known by its number.
- The list of programs: has every program with a folder in the home folder that `npx skills` knows today, and some twenty more folders.
- Undocumented answers of the hosts: if the log fails, the wait is counted from the first look.
- Skills that change every day lag behind: measured and decided.
- Agents: commands end without a question, answers carry ready commands, errors have exit codes.
- Linux without systemd: refused at once, with the reason.
- The name: free on npm; on GitHub only unrelated projects.
- Documents and tests for whoever goes on with the project.

## 4. What 1.0 could do without

- **The third way for authors in README:** both scripts, over half a megabyte, inside a skill that is usually one file of 12 KB. The command from the web does the same. Take out the paragraph; the code needs no change.
- **"Technical details" on the first page:** 140 of 356 lines. Good text that hides the short part; it could be a page of its own. A matter of taste.
