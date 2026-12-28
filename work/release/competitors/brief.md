# Who else keeps the skills of AI agents up to date

## What for

`skilldir-refresh` is a small free program, to be published soon: it keeps installed agent skills (folders with a
SKILL.md) up to date by itself, in the background, in the folders of about a hundred harnesses (Claude Code, Codex,
Cursor and so on) on Windows, macOS and Linux. The user has to decide how to present it, and whether it is worth
publishing at all, so they need to know what it competes with and how closely. Its features, against which the others
are to be compared:

1. It works by itself: the system's scheduler starts it once a day; nobody runs a command.
2. It waits: a new version is installed only when it has stood for 3 days (adjustable), against hacked versions.
3. It updates every copy of a skill on the machine, in whatever harness it lies.
4. It takes in skills that were installed by any other means: it finds the repository by the text of SKILL.md.
5. It keeps the user's own files in the skill's folder (settings, keys, data).
6. One file, sh or PowerShell; no Node, Python or git.
7. GitHub, GitLab, Codeberg.
8. A skill's author can bring it along, so that the skill renews itself.

## What to find out

You are in charge of the whole: start up to three helpers (`general-purpose`, Sonnet, effort `medium`), one for each part
below, in one message so that they work at the same time; check the claims that matter yourself; merge everything.

- **Official means.** `npx skills` (vercel-labs/skills), `gh skill` (GitHub CLI), and what the harnesses do themselves:
  plugins and marketplaces of Claude Code, plugins and skills of Codex, Cursor, Gemini CLI extensions, Copilot (CLI
  and VS Code), OpenCode, OpenClaw with ClawHub, Kiro, Windsurf and others that matter. Do they renew skills without a
  command? Skills of any origin, or only those from their own shop? What are the plans: open and closed issues and pull
  requests about automatic updates, about a waiting period, what the makers answered?
- **Independent tools.** Everything on GitHub, npm, PyPI, Homebrew, crates that updates or manages skills on a machine:
  search by many wordings (skills updater, auto-update skills, skill manager, skills sync, agent skills cron, keep
  skills up to date; also in Chinese: 技能 更新, 技能管理), including desktop programs. Among those already known:
  `agent-skills-updater`, `M1chlCZ/skill-updater`, `yizhiyanhua-ai/skills-updater`, `biw/skills-updater`,
  skills-manager, openskills, skillkit, skillshare, tessl, agentskill.sh. Do not stop at these.
- **Around it.** Recipes that people use instead (cron with `npx skills update`, topgrade, dotfiles, Renovate or
  Dependabot for skills in repositories). Is there a demand: how often people ask for automatic updates of skills or
  complain about outdated ones (issues with their numbers of reactions, Reddit, Hacker News, blogs)? Is a waiting
  period for skills discussed or offered anywhere? And one more question: how do other command-line programs give agents a
  skill about themselves (browser-use, playwright-cli, agent-browser, Google Workspace CLI, Unity, Stripe and the
  like): silently at installation, by asking, or by a command to run; did anybody object to the silent way?

For each tool: address; who makes it; what it does, in a line; features 1 to 8, each as yes, no or partly, with a word on
how; systems and requirements; stars, weekly downloads or installs, first and last release or commit; whether it is
alive.

## How

- The state of December 2026. Prefer the source itself (the README, the documentation, the code, the issue) to articles
  about it. A feature counts as present only if the documentation or the code says so; for the five closest rivals look
  into the code for features 1, 2, 3 and 4. What could not be checked is marked so.
- `gh` is logged in and may be used for reading. Send nothing about this project or its author anywhere, post nothing.
- No more than about a hundred requests to one site; GitHub's search allows 30 a minute.

## Result

`competitors.md` beside this file, in English, up to 150 lines: a table of all that were found, grouped as direct rivals
(work by themselves), near ones (update by command) and far ones; under it a paragraph on each of the five closest: how it
does it, where it is better than we are, where we are; the demand with numbers; the plans of the official tools that could
make ours needless; what was not checked. Every fact with its address.

Your last message: the five closest rivals in a line each with the feature where they win and where we win, which of our
eight features nobody else has, the greatest danger, the answer about skills that programs install about
themselves, and the path of the file. Do not commit anything: the lead will.
