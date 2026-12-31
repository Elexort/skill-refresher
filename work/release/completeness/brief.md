# Brief: how complete is the project, on its way to 1.0?

The developer wants to know what the project still needs, or would do well to have, before its first release, 1.0.0, beside what
`ROADMAP.md` names. Their words: «стоит запустить критика который подумает о полноте проекта и движению к 1.0, что еще должно быть или было бы
хорошо но не сделано из неназванного в роадмапе». They decide on your report without opening the code, so each point has to be clear by itself.

## What to read

- `README.md` whole: what users are promised. `ARCHITECTURE.md` and `CLAUDE.md` you have.
- `ROADMAP.md`, `CHANGELOG.md`, `docs/program.md`, `docs/research.md`, `docs/testing.md` with its part "Not covered", `skills/skill-refresher/SKILL.md`, `.github/`.
- `work/release/competitors/competitors.md`: the other tools, as of 27 December 2026.
- `work/second-version/programs/brief.md`: what is being built right now, for 0.7.0. Count it as done.
- `work/second-version/menu/developer.md` (Russian): the developer's decisions word for word. What they have turned down is not a gap.
- The two scripts where a question needs them.

## How to judge

Go the way of each of those who have to do with the program, from the first time they hear of it until they get rid of it: somebody who tries it
for the first time; somebody who has relied on it for a year; somebody with whom something went wrong; somebody who has to decide whether to trust it; an
agent that is told to use it; the author of a skill; whoever keeps the project going, which is the developer alone, with agents. Look at the
project as something published as well, not only at the scripts.

Before you call something missing, look whether it is there after all, under another name or in a document. Then find out whether it matters: what
happens without it, how others in the same place do it (the competitors, background updaters of other kinds), whether their users ask for it and how
often. A single voice is not a need; say how many you have seen, and where. It may turn out that little is missing: a short list that holds is worth
more than a long one.

A point that goes against a rule in `CLAUDE.md` (no dependencies, no log, no notifications, no lists for particular skills, a narrow sign only with the
developer's word) says so, and why it would be worth it.

## Limits

- Change nothing in this checkout but this folder: another agent is at work in it, and the scripts, tests and documents change under your eyes.
- Start neither the program nor its tests. The developer has the program installed here, and it is theirs.
- `gh api` works under the developer's login: read only, and stay below 300 requests. Post nothing anywhere. No unauthenticated requests to
  `api.github.com` from this computer. Nothing about the developer or this computer goes into a request or a search.

## The result

`report.md` in this folder, in English, about two pages:

1. What is missing, the most important first. For each: what it is; for whom, and what happens without it, with what you go by; what it would take
   (small, medium, large, and one phrase why); before 1.0, after it, or only if somebody asks; how sure you are.
2. What is a question of direction or of taste, for the developer: the options, and what you would do.
3. What you looked at and found sufficient, a line each.
4. What is there and a 1.0 could do without, if anything.

Your last message: the path, and the five most important points in a line each.
