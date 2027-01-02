# The mending, cut into pieces

By the lead, 2 January 2027. Every finding of the critics stands in one line here. How it is done: `common.md`; each piece has its folder with a brief. A piece that is accepted is merged into `next` by the lead and struck out here.

| Piece | Findings | When |
|---|---|---|
| ~~`memory`~~ | T-1, T-2 (S-T1), T-5, T-6, T-10, O-1, O-3, O-6, O-7, W-3, A-2, A-9, A-12, D-2, D-5, N-2, N-3, L-5, L-6, S-1, S-2, S-3, S-5, C-12 | merged on 2 January (GitHub's run 53239794987); 20 of the chains `broken-…` are odd since: being mended |
| ~~`drift`~~ | N-1, N-4, N-9, F-3, C-16, A-7 | merged on 2 January (GitHub's run 53257580600: one line too long, mended since, and GitHub's limit on macOS); C-16 is taken back |
| `source` | S-4, O-12 (S-O1), R-1, R-2 (S-R1), R-7, R-8, R-9, H-11, G-1, A-1, A-3, W-1, W-2, W-4, C-3, C-6, C-7, C-8, N-12; N-6 after the developer's word | begun |
| ~~`hosts`~~ | O-2, O-8, H-3, H-8, R-3, R-4, R-5, R-6, R-10, E-2, E-8, C-14, A-5, D-3, D-11 | merged on 2 January (GitHub's run 53218213089) |
| ~~`tests`~~ | H-2, H-4, H-5, H-6, H-7, H-9, H-10, H-12, H-13, A-4, A-14, A-15, D-9 | merged on 2 January (GitHub's run 53230405164) |
| `computer` | O-4, O-9, N-5, N-7, N-8, N-10, C-4, E-1, E-3, E-4, E-5, E-6, E-7, C-10, C-11, L-3, F-9, H-1, D-7 | begun on 2 January |
| `answers` | A-6, A-8, A-10, A-11, D-4, F-1, F-2, F-4 to F-8, F-10 to F-13, G-2 to G-5, G-8, G-9, M-1 to M-4, M-7 (the folders named by `disable`), M-8, M-11, M-12, M-16, O-5, O-10, O-11, T-3, T-4, T-7, T-8, T-9, W-5, W-6, W-7, E-9; with it the roadmap's `skill-offer` (M-14) | after `source`; the brief is ready |
| `documents` | C-1, C-2, C-5, C-9, C-13, C-15, C-17 to C-23, D-1, D-6, D-8, D-10, D-12 to D-15, A-13, G-7, G-10, N-11, the remarks of our own skill's critic on README | last; README's sentences go to the developer first |

Decided by the developer on 2 January: each skill keeps a task of its own, and what that costs is accepted (M-15, L-1, L-2, L-4); no sentence on how young a first installation is (M-9); no row and no flag for a version that waits, for `install` brings it at once (F-5, M-3: in `answers`); a pinned skill is left out by "all" and enabled when chosen (N-6: in `source`); a folder of skills that is a link into the person's repository is updated (N-5: in `computer`).

Not mended: M-5 (the way back is an item of its own), M-6 (private repositories: when somebody asks, by the person's own git; the developer is told), M-13 (the program's own renewal is not held: what is wrong in it has to reach everybody), G-6 (done already).

Left over from the finished pieces, for those to come:

- `source`: a repository with SHA-256 among the candidates is left out in silence, so a stranger's copy can be chosen while the author's is there: it is to keep others from being chosen, as one with too many files does (`unseen`), and to be named.
- `answers`: a file list of 40 pages is told as "did not answer", not as too many files; an empty repository, and one closed by law, as "asks to wait" or "did not answer".
- `documents`: README, "Works with public repositories on GitHub, GitLab and Codeberg": those that keep their files under SHA-256 are not supported.
- Whoever merges `source`: `KNOWN` in `tests/names.py` (A-3) goes then.
- `answers`: a table in the `.ps1` for what belongs to the work on one skill (`$G`, A-4), in place of the list of 51 written by hand in `Add-OwnSkill`; two branches that no scenario goes through (H-9): GitHub's limit while "looking at what is there" (`Start-OneOfMany`), and two copies of which only the first is certainly from the source (`Find-Source`).
- Debt: `tests/test.py` has over 8,000 lines. To be cut into parts when all pieces are merged, not before.
- `documents`, from `memory`: README, "Your own files and edits": the note says when and on which computer something was moved (so the computer's name goes along with a folder that is passed on; perhaps a sentence in SECURITY.md too). README, "Skills that git has installed": "While it updates such a skill, git starts no program that the folder's own settings name, such as a hook or a filter; what you have set up for all your repositories, such as Git LFS, goes on. Where this cannot be made sure of, the folder is left as it is, and `status` says why."
- `documents`: `ARCHITECTURE.md` has grown over 150 lines: what only one part needs goes into `docs/`.
- Known and left: two homes on one computer with one folder of skills (N-3, the critic's own recipe): the note names the computer, not the home, so the second home's check takes the first one's entry out.
- `documents`, from `drift` (`work/critics/mending/drift/report.md` has the sentences): README, a missing, empty or zeroed file, and one over 1 MB; what `status` names; an earlier or later version that something else has put there; a clone that is behind is brought on; skills that are updated are better kept out of a repository of dotfiles and a synchronised folder, and enabled on each computer. C-16 is taken back: a folder without its `SKILL.md` counts as one from which the person has taken the skill, or switched it off, so README's "a missing file is brought again" holds for every other file.
- Known and left, rare, each healed by the next version or the next check: the cases marked (r) in the same report; they go into `docs/folders.md` if they are not there.
- After all pieces: an architecture critic over both scripts. They had 4,600 and 4,900 lines before the mending and have grown by some 700 each: what can be said more simply?
- `documents`, M-10: README for authors, "in a container without systemd use another installer"; for servers, `loginctl enable-linger`.
- `documents`, N-10, C-4: Hermes Agent's own 43 skills lie in folders by category and are renewed by itself: README says that the program does not look into such folders. If it did, "all" would take all 43, each with a task, and Hermes would take them for changed by the person and renew them no more (its `tools/skills_sync.py`, 2 January 2027). Two different skills of one name, one in a category and one beside it, make Hermes refuse both (`tools/skills_tool.py`, `locate_skill`).
- `documents`, from `drift`: a skill that somebody has switched off by renaming its `SKILL.md` is left alone and found again when it is switched on; but one whose `SKILL.md` was edited besides counts as another skill then (by its text it cannot be told from a stranger's). A clause in README, "Your own files and edits".
- Known and left, rare, by reading only: two worktrees of one repository, both with the skill, share the mark of an update that git has begun; a lock left in one lets the other be mended at the wrong moment. `refs/worktree/…` would part them.
