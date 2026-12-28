# Fourth look: a silent candidate younger than 30 days is passed over

Reviewer: Opus. Reviewed as a diff against a920954; the scripts are the same in 37afb45. Only this rule was judged, not the wording in the same diff. "Run" means tried in a copy against the stand-in hosts, in made-up home folders; "read" means only read.

**In short.** No faults. It is built as the lead gave it, alike in both scripts, and no way was found in which it lets a copy win. One case is left in which such a young one still leads to a person; that is safe.

## The questions

- **Built so, and the same bound?** Yes (read). `in_the_way`: `$5 < now - month`, the pool: `$4 < now - MONTH`; `Test-InTheWay`: skipped when `Born -ge Now - Month`, the pool keeps `Born -lt Now - Month`. Exact opposites, on the same `now`. It works only where minutes are given;
  a link, a fork and an unknown birthday are looked at before it, and `all` is as it was.
- **Could its answer have changed who is chosen?** No (read). `sift` puts one so young among `proved` or `similar` without reading its history, and the pool then leaves it out. Beyond the pool only two things of `proved` count:
  - links, and a linked one still counts;
  - `first_fork`, where an early date in the young one could at most keep a fork from being asked for its parent. Without it more forks are asked, which is the safe side.

  A person is not passed by either: had it answered, the same source would have been chosen without asking. Run: 20 random worlds in sh and 8 in ps1, up to two copies, the young one from 1 to 29.9 days old, each asked with its answer and without. The same outcome in all 28, and no copy won.
- **Does `was_before` / `Test-Before` ask the right moment?** Yes. It takes the oldest of all, and it is asked only if somebody of 30 days or more is in the way; so the oldest is never one of the young ones, and they cannot move the moment.
  Run on both systems: a version of 62 days with silent ones of 61.5 and 20 days: chosen; 62.5 and 20: nobody. A version of 5 days with 31 and 20, in either order: nobody; with 29.95, 20 and 6: chosen.
- **Do the tests hold the rule?** Yes. `the_choice_and_silent_candidates` passes on both systems; with one thing changed in the sh script (run):

  | Changed | Checks that fail |
  |---|---|
  | without the rule | 20 days; 29.9 days |
  | the bound 20 days further back | 30.1 days |
  | young ones pass with `all` too | "there is nobody else"; "nobody would be chosen anyway" |
  | young linked ones pass | "as young, but SKILL.md links to it" |
  | young forks pass | "a young fork: its parent may be older" |

## Doubt

- **One source alone, whose version the log never showed by itself**, because it was pushed together with a later one. If everybody answers, a single source is chosen without asking the log for the moment. That shortcut in `by_log` / `Select-ByLog` is taken only if nobody at all is silent (`[ ! -s "$T/muted" ]`, `-not $G.Muted`),
  so a silent one of 20 days still leads to "GitLab asks to wait", though its answer would have changed nothing (run on both systems). It was so before this change too, and it agrees with "nobody would be chosen anyway: everything stays as it is".
  I would leave it: it is rare and safe. If it is wanted, `! in_the_way 0` in that place does it; tried in sh only, it chose the source, but `since_b` has to be set to 0 beside `since_a`, or the shell complains further down.

Not run: the whole suite.

END OF REVIEW
