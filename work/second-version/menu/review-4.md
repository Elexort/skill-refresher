# Third look: the hour's margin (d932dcf)

Reviewer: Opus. "Run" means tried in a copy of the repository against the stand-in hosts, in made-up home folders; "read" means only read.

**In short.** Both faults of review-3.md are cured, in both scripts. No fault in the code; one line of a document is behind, and two of the new guards have no test.

## Faults

### 1. `docs/choice.md` does not know the new rule
- **Where:** "A silent one counts only if it could change the outcome": "made after the winner had both this version and the folder … is passed over" (read).
- **How:** now it has to be made an hour or more after that, and nobody is passed over once half an hour has gone by since the search began.
- **To the user:** nothing. But everybody is told to read this document before changing the choice, and an hour that is written down only in a code comment looks like a mistake to be tidied away.
- **Do:** one sentence there: an hour is left, because the log counts back from the moment of the question; after half an hour by this machine's clock (it may have slept) a silent one always counts.

## The questions

- **Is `now_here` / `NowHere` set wherever `now` is?** Yes (read): in both scripts the two places that give `now` a value, the search by names and `clock` / `Set-Clock`, set both. If it were ever empty, the difference would be huge and nobody would be chosen: the safe side.
- **Is the comparison the right way round?** Yes, all three in both scripts. `in_the_way`: a silent one counts from an age of `s - 60`, so more of them count than before. `was_before`: the question goes 60 minutes further back than the silent one's age, so at least
  30 are left when `now_holds` still says yes. `now_holds` is asked after the last question to the log, and `-ge 1800` in the ps1 is the exact opposite of `-lt 1800` in the sh.
  Run on both systems: a copy 3 minutes younger than the silent one, with 5 minutes gone, as the only holder and narrowed down among three; the same with 25 minutes gone: nobody each time. A silent one two hours younger than the version: chosen. Half an hour younger: nobody, as meant.
- **Does the next skill start afresh?** Yes (read). Each skill has its own search, `candidates` / `Get-Candidates` empties `now` first, and whatever fills it again sets the other too. The old `now_here` stays in between, but is not read before that.
- **Is anything passed over now that was not before?** One case, and rightly (read): a version that the winner had an hour before the silent one was made, but that was replaced within that hour. The old question, a minute before the birthday, found another version; the new one finds
  this one. The winner did have it first. Everything else only became stricter.
- **The answer when too much time has passed:** run on both systems with the limit of 1800 made impossible to keep: nobody, and the message names the silent host.

## Without a test

- **The hour in `in_the_way`.** With `s - 60` put back to `s + 0` in the sh script, the world of three holders with 25 minutes gone chooses the copy (run). The new check has a single holder, where `was_before` alone decides, so it would not notice (read). A second holder of
  the version, some minutes younger than the first, and 25 minutes in place of 5 would hold both.
- **`now_holds`.** Made to say yes always, `the_choice_and_silent_candidates` still passes (run). It needs the machine's clock moved, which the stand-in cannot do; a test of the text, or leaving it so, is enough.

Not run: the whole suite.

END OF REVIEW
