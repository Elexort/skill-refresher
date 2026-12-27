# Does a weighted sum choose the source better than a rule of steps? python -X utf8 formula.py ways9.json ways10.json (in local/measure, after ages.py)
# Every number is taken as a share of the largest among the sources of the skill; the weights are searched on a grid of 0.05.
import math, random
from concurrent.futures import ProcessPoolExecutor
import choose as c
CASES = [(x, k) for k in (0, -1) for x in c.R if k == 0 or len(x['hashes']) > 1]
NAMES = ('folder', 'version', 'stars', 'installs')
G = [(a / 20, b / 20, s / 20, (20 - a - b - s) / 20) for a in range(21) for b in range(21 - a) for s in range(21 - a - b)]
COPIES = [(31, 100), (31, 10**6), (60, 10**6), (90, 10**6), (180, 10**6), (270, 10**6), (365, 10**6)]   # days in the log, stars; always the most installs
def table(P, k, log):   # the shares of each source
    f = math.log1p if log else float
    v = [[f(z or 0) for z in (y['age']['L'], y['age']['l'][k], y['stars'], y['installs'])] for y in P]; m = [max(z) or 1 for z in zip(*v)]
    return [[a / b for a, b in zip(r, m)] for r in v]
def winners(P, k, log):   # for each set of weights, which source it takes; the first of equals, and a copy stands first
    v = table(P, k, log); keep = [i for i, r in enumerate(v) if not any(all(a >= b for a, b in zip(q, r)) and (q != r or j < i) for j, q in enumerate(v) if j != i)]
    if len(keep) == 1: return [keep[0]] * len(G)
    return [max(keep, key=lambda i: v[i][0] * a + v[i][1] * b + v[i][2] * s + v[i][3] * n) for a, b, s, n in G]
def case(job):   # for each set of weights: 0 right, 1 wrong, 2 a person; and whether each copy gets in
    i, log = job; x, k = CASES[i]; near, P = c.pool(x, k); n = c.top(near, c.inst); ok = c.right(x); no = [[False] * len(G) for _ in COPIES]; mark = lambda y: 0 if c.own(y['repo']) in ok else 1
    if n: return [mark(n)] * len(G), no
    old = c.month(P); m = [mark(y) for y in old]; o = [m[w] for w in winners(old, k, log)] if old else [2] * len(G)
    return o, [[w == 0 for w in winners([c.evil(x, k, d, s)] + old, k, log)] for d, s in COPIES] if P else no
show = lambda w: ' '.join(f'{n} {v:.2f}' for n, v in zip(NAMES, w) if v)
def line(name, o, b): print(f'{name:80}{o.count(0):6}{o.count(1):6}{o.count(2):6}   ' + ' '.join(f'{v:5}' for v in b), flush=True)
def main():
    print(f"{len(CASES)} cases, {sum(bool(c.pool(x, k)[1]) for x, k in CASES)} with an honest source\n{'':80} right wrong person  copies of {', '.join(f'{d} d' + (' 100 stars' if s == 100 else '') for d, s in COPIES)}")
    with ProcessPoolExecutor(8) as ex: done = {log: list(ex.map(case, [(i, log) for i in range(len(CASES))], chunksize=5)) for log in (False, True)}
    for log, D in done.items():
        O = list(zip(*(o for o, b in D))); T = [[sum(b[j][w] for o, b in D) for j in range(len(COPIES))] for w in range(len(G))]; R = [o.count(0) for o in O]; best = [w for w in range(len(G)) if R[w] == max(R)]
        print(f"-- {'logarithms' if log else 'shares'}: {len(best)} of {len(G)} sets of weights reach {max(R)} right")
        at = lambda w: min(range(len(G)), key=lambda i: sum(abs(a - b / sum(w)) for a, b in zip(G[i], w)))
        for name, i in (("the user's example, 1 : 0.9 : 0.8: ", at((1, 0, .9, .8))), ('most right, then the fewest copies: ', min(best, key=lambda i: sum(T[i]))), ('fewest copies, then the most right: ', min(range(len(G)), key=lambda i: (sum(T[i]), -R[i]))),
                        ('', at((1, 0, 0, 0))), ('', at((0, 1, 0, 0)))): line(name + show(G[i]), O[i], T[i])
        random.seed(1); skill = [x['name'] + x['home'] for x, k in CASES]; got = []; picked = {}
        for _ in range(40):   # weights chosen on four fifths of the skills, tried on the rest
            names = sorted(set(skill)); random.shuffle(names); held = set(names[:len(names) // 5]); out = [i for i, s in enumerate(skill) if s in held]; tr = [i for i, s in enumerate(skill) if s not in held]
            t = [sum(O[w][i] == 0 for i in tr) for w in range(len(G))]; w = min((w for w in range(len(G)) if t[w] == max(t)), key=lambda w: sum(T[w])); got.append((sum(O[w][i] == 0 for i in out) / len(out), sum(O[w][i] == 1 for i in out) / len(out))); picked[show(G[w])] = picked.get(show(G[w]), 0) + 1
        print(f'   on skills not used for choosing the weights: right {sum(a for a, b in got) / 40:.1%}, wrong {sum(b for a, b in got) / 40:.1%}; picked', sorted(picked.items(), key=lambda p: -p[1])[:3])
    def changed(x, k): P = c.pool(x, k)[1]; return bool(P) and max(y['age']['L'] or 0 for y in P) - max(y['age']['l'][k] or 0 for y in P) > 1
    print('-- rules of steps; then: three copies at once, of 31 and of 180 days; a contributor who had this version a day before the author took it from him, with a copy of 60 and of 180 days, of', sum(changed(x, k) for x, k in CASES), 'cases where this is not the first version')
    three = lambda x, k, d: [dict(c.evil(x, k, d, 10**6), repo='evil/skills', key=f'evil{i}') for i in range(3)]
    def giver(x, k, d):   # only an owner whose skill is older than this version can have taken it from somebody
        if not changed(x, k): return dict(c.evil(x, k, 1, 3))
        e = c.evil(x, k, d, 10**6); v = max([y['age']['l'][k] or 0 for y in c.pool(x, k)[1]] or [0]) + 1; e['age'].update(l=[v, v], L=max(d, v)); return e
    def agree(P, k): P = c.month(P); a, b = c.oldest(P, 'l', k), c.oldest(P, 'L', k); return a if c.same(a, b) else None
    for name, f in [('hybrid: short list, within 10% of the oldest folder the most installed', dict(c.rules)['short list 2, within 10% of the oldest, installs'])] + [(a + 'the oldest ' + n, c.half(c.alone(w), w, m, 0)) for a, m in (('short list, ', 2), ('', 999)) for n, w in (('folder', 'L'), ('version', 'l'))] + [('the oldest version and the oldest folder have one owner, else a person', agree)]:
        o = []; b = [0] * (len(COPIES) + 4); told = []
        for x, k in CASES:
            a = c.run(f, x, k); o.append(2 if not a else 0 if c.own(a['repo']) in c.right(x) else 1)
            if c.pool(x, k)[1]:
                for j, e in enumerate([[c.evil(x, k, d, s)] for d, s in COPIES] + [three(x, k, 31), three(x, k, 180), [giver(x, k, 60)], [giver(x, k, 180)]]): b[j] += c.bad(c.run(f, x, k, e))
            if f is agree and o[-1] and c.pool(x, k)[1]: P = c.month(c.pool(x, k)[1]); told.append((x['name'], k, x['home'], [(w, y['repo'], round(y['age']['L'], 1), round(y['age']['l'][k] or 0, 1), y['installs'], y['stars']) for w in 'lL' for y in [c.oldest(P, w, k)] if y]))
        line(name, o, b)
        for t in told: print('     ', *t)
if __name__ == '__main__': main()
