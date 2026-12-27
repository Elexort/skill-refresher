# On ways*.json with ages: do the dates of commits agree with GitHub's log, what do moves change, and what does the short rule cost? python -X utf8 confirm.py ways9.json ways10.json
import statistics as st, sys
sys.argv = [a for a in sys.argv if a != '-v']
from choose import R, right, own, pool, inst, star, top, month, same
C = [(x, y) for x in R for y in x['found'] if 'age' in y]; H = [(x, y) for x, y in C if own(y['repo']) in right(x)]
for n, S in (('all proved candidates', C), ('of the right owners', H)):
    ok = sum(y['age']['L'] >= y['age']['F'] - 3 for _, y in S); pre = [y for _, y in S if y['age']['F'] > y['age']['repo'] + 1]
    v = [(y['age']['f'][k], y['age']['l'][k]) for x, y in S for k in range(len(x['hashes'])) if y['age']['f'][k] and y['age']['l'][k]]
    print(f"{n}: {len(S)}; folder: the log has it within 3 days of its first commit {ok}; commits older than the repository itself {len(pre)}, of them not marked as forks {sum(not y['fork'] for y in pre)}; this version: {sum(b >= a - 3 for a, b in v)} of {len(v)}")
    print(f"   moved at least once {sum(len(y['age']['paths']) > 1 for _, y in S)}; by the present path the folder looks younger by over 3 days: {sum(y['age']['P'] < y['age']['F'] - 3 for _, y in S)}; there since the log begins {sum(y['age']['start'] for _, y in S)}, of them a branch made over 3 days after the repository {sum(bool(y['age']['start'] and y['age']['born'] and y['age']['born'] < y['age']['repo'] - 3) for _, y in S)}")
# The cost of "the two most installed and the most starred; the oldest, within 10% the most installed", for a program without a login.
# The age is compared by asking both for the file at the same moment: raw.githubusercontent.com/{repo}/HEAD@{N.days.ago}/{path}, not counted; a birthday limits it (from the search)
N = []; N0 = []; RAW = []; MOVES = []; D = 0
for x in R:
    n, P = pool(x, 0); P = month(P); RAW.append(0); MOVES.append(0)
    if n or not P: N.append(bool(n)); N0.append(bool(n)); continue
    a = sorted(P, key=inst, reverse=True)[:2]; b = top(P, star); s = a + [b] * (b not in a); N.append(len(s)); N0.append(1 + (b is not a[0]))
    if len(s) < 2: continue
    D += 1; MOVES[-1] = sum(len(y['age']['paths']) - 1 for y in s); lo, hi = 30., max(y['age']['repo'] for y in s); live = s
    while hi - lo > .1 * hi:
        t = (lo + hi) / 2; RAW[-1] += len(live); have = [y for y in live if y['age']['L'] >= t]
        if have: live = have; lo = t
        else: hi = t
        if len(live) == 1: break
print(f'histories a skill: rule N {st.mean(N0):.2f}, the short list {st.mean(N):.2f} (counted, one each); ages compared for {D} of {len(R)} skills; for these raw questions mean {sum(RAW) / D:.1f}, most {max(RAW)}; a skill {st.mean(RAW):.2f}; trees to follow moves (counted) {st.mean(MOVES):.2f} a skill, skills with any {sum(m > 0 for m in MOVES)}')
