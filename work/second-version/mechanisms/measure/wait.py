# How long is a skill behind its repository with a wait of 1 to 3 days, checked once a day, over half a year of 371 popular skills?
# Run popular.py first (it makes s.json here): python -X utf8 popular.py && python -X utf8 wait.py
import json, time, collections
from datetime import datetime, timedelta, timezone
S = json.load(open('s.json')); SPAN = 180; now = datetime.now(timezone.utc)
def behind(ages, N, first_sight, phase):   # the longest time, in days, during which the installed version was not the latest
    T = sorted(SPAN - a for a in ages if a <= SPAN); have = seen = -1; seen_at = 0; since = None; worst = 0; k = -1; out = 0
    for d in range(SPAN):
        t = d + phase
        while k + 1 < len(T) and T[k + 1] <= t:
            k += 1
            if since is None: since = T[k]
        if k == have: continue
        if k != seen: seen, seen_at = k, t
        if (t - seen_at if first_sight else t - T[k]) >= N - 1e-9: worst = max(worst, t - since); out += t - since; since = None; have = k
    if since is not None: worst = max(worst, SPAN - since); out += SPAN - since
    return worst, out / SPAN
often = [x for x in S if sum(a <= SPAN for a in x[3]) >= 20]
print(f'{len(S)} skills, {len(often)} of them changed 20 times or more in half a year')
for name, X in (('all', S), ('changed often', often)):
    for first_sight in (True, False):
        print(f'== {name}; counted from', 'the day we saw it' if first_sight else "its age by the host's log")
        for N in (0, .9, 1, 1.5, 1.9, 2, 2.5, 2.9, 3, 7):
            W = []; O = []
            for x in X:
                r = [behind(x[3], N, first_sight, p) for p in (.1, .35, .6, .85)]; W.append(sum(a for a, b in r) / 4); O.append(sum(b for a, b in r) / 4)
            n = len(W); m = sorted(W); print(f'   wait {N:3}: longest time behind: median {m[n // 2]:4.1f} days, over 7 days {sum(v > 7 for v in W) / n:4.0%}, over 14 {sum(v > 14 for v in W) / n:4.0%}, over 30 {sum(v > 30 for v in W) / n:4.0%}, worst {m[-1]:3.0f}; outdated {sum(O) / n:4.1%} of the time')
wd = collections.Counter((now - timedelta(days=a)).weekday() for x in S for a in x[3] if a <= SPAN); s = sum(wd.values()); print('changes by weekday, Monday first:', ' '.join(f'{wd[i] / s:.0%}' for i in range(7)))
P = collections.Counter(); weeks = 0
for x in often:     # the longest pause that touches each week
    T = sorted(SPAN - a for a in x[3] if a <= SPAN)
    for w in range(0, SPAN - 7, 7):
        E = [w] + [t for t in T if w < t < w + 7] + [w + 7]; g = max(b - a for a, b in zip(E, E[1:])); weeks += 1
        for N in (1, 1.5, 1.9, 2, 2.5, 3): P[N] += g >= N
print('weeks of the skills changed often that have a pause of at least:', ' '.join(f'{N} days {P[N] / weeks:.0%};' for N in (1, 1.5, 1.9, 2, 2.5, 3)))
