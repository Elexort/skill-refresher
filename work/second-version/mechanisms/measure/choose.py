# Rules that also ask who has had the skill the longest, on ways*.json with the ages of ages.py: python -X utf8 choose.py ways9.json ways10.json [-v RULE] (in local/measure)
import json, os, sys
D = os.path.dirname(os.path.abspath(__file__)); TRUTH = json.load(open(os.path.join(D, 'truth.json')))
SHOW = sys.argv[sys.argv.index('-v') + 1] if '-v' in sys.argv else None
R = [x for f in sys.argv[1:] if f.endswith('.json') for x in json.load(open(f))]
own = lambda r: r.split('/')[0].lower(); inst = lambda y: (y['installs'], y['stars']); star = lambda y: (y['stars'], y['installs'])
right = lambda x: set(TRUTH.get(x['name'] + '|' + x['home'], [own(x['home'])]))
for x in R:   # a home that no search named is out, unless it is the parent of a fork that was found
    for y in [y for y in x['found'] if y['via'] == 'home']:
        if not any(z['parent'] == y['repo'].lower() for z in x['found'] if z is not y): x['found'].remove(y)
age = {'p': lambda y, k: y['age']['p'][k], 'f': lambda y, k: y['age']['f'][k], 'P': lambda y, k: y['age']['P'], 'F': lambda y, k: y['age']['F'], 'l': lambda y, k: y['age']['l'][k], 'L': lambda y, k: y['age']['L'],
       'm': lambda y, k: min(y['age']['L'], y['age']['P'])}   # m: by the log, at the present path only
top = lambda P, key: max(P, key=key) if P else None
def oldest(P, w, k): P = [y for y in P if age[w](y, k) is not None]; return max(P, key=lambda y: age[w](y, k)) if P else None
def same(a, b): return a and b and own(a['repo']) == own(b['repo'])
def month(P): return [y for y in P if y['old']]
def alone(w): return lambda P, k: oldest(P, w, k)
def two(P): P = month(P); return top(P, inst), top(P, star)
def N(P, k): a, b = two(P); return a if same(a, b) else None
def older(w): return lambda P, k: (lambda a, b: a if same(a, b) else oldest([y for y in (a, b) if y], w, k))(*two(P))
def twothree(w):
    def f(P, k):
        a, b = two(P); c = oldest(month(P), w, k); return a if same(a, b) or same(a, c) else b if same(b, c) else None
    return f
def backed(w):
    def f(P, k):
        a, b = two(P); c = oldest(month(P), w, k); return c if same(a, c) or same(b, c) else None
    return f
def known(w, n): return lambda P, k: oldest([y for y in month(P) if max(y['installs'], y['stars']) >= n], w, k)
def threshold(w):    # the older of the leaders, and never one that nobody knows
    def f(P, k): a = older(w)(P, k); return a if a and max(inst(a)) >= 100 else None
    return f
def short(P, n):     # what a program would look at: the n most installed and the one with the most stars
    P = sorted(P, key=inst, reverse=True); return P[:n] + [y for y in P[n:] if y is top(P, star)]
def half(then, w='L', n=99, part=.5):   # only those that have had it at least half as long as the one that has had it longest
    def f(P, k):
        P = [y for y in short(month(P), n) if age[w](y, k)]; o = max((age[w](y, k) for y in P), default=0); return then([y for y in P if age[w](y, k) >= part * o], k)
    return f
def octave(then, n=99):   # the same by five questions a repository: had it 480, 240, 120, 60, 30 days ago?
    step = lambda y: sum(y['age']['L'] >= d for d in (30, 60, 120, 240, 480))
    def f(P, k): P = short(month(P), n); m = max(map(step, P), default=0); return then([y for y in P if step(y) >= m - 1], k)
    return f
def installs(P, k): return top(P, inst)
rules = [('installs, then stars', installs), ('N (one leads both, 30 days)', N)] + [(f'oldest {w}', alone(w)) for w in 'pfPFlL'] + [(f'{n} {w}', f(w)) for n, f in (('leaders differ: the older', older), ('two of three', twothree), ('oldest if it leads by either', backed)) for w in 'FlLm'] \
      + [(f'oldest known (100) {w}', known(w, 100)) for w in 'lL'] + [('older of leaders, known L', threshold('L'))] \
      + [('half as old, then installs', half(installs)), ('half as old, then stars', half(lambda P, k: top(P, star))), ('half as old, leaders: the older', half(older('L'))), ('same, versions l', half(older('l'), 'l'))] \
      + [(f'short list {n}, half, the older', half(older('L'), n=n)) for n in (1, 2, 3, 5)] + [(f'short list {n}, half, installs', half(installs, n=n)) for n in (1, 2, 3, 5)] + [(f'short list {n}, the oldest', half(alone('L'), n=n, part=0)) for n in (1, 2, 3)] + [(f'short list 2, within {round(100 - 100 * p)}% of the oldest, installs', half(installs, n=2, part=p)) for p in (.95, .9, .8, .7, .6)] + [('BEST: short list 2, within 10%, at least 100', lambda P, k: (lambda a: a if a and max(inst(a)) >= 100 else None)(half(installs, n=2, part=.9)(P, k))), ('BEST without following moves', half(installs, 'm', 2, .9))] + [('short list 3, steps, the older', octave(older('L'), 3)), ('short list 3, steps, installs', octave(installs, 3))]
def pool(x, k):
    P = [y for y in x['found'] if y['proved'][k] and 'age' in y]; n = [y for y in P if y['key'] in x['md_links'] or y['repo'].lower() in x['md_links']]
    return n, [y for y in P if not y['fork']] or P
def run(f, x, k, extra=()):
    n, P = pool(x, k); return top(n, inst) or (f(P + list(extra), k) if P or extra else None)
def evil(x, k, days, stars):   # may write any date into a commit, not into the log; this very version he cannot have had before its author
    ls = [y['age']['l'][k] for y in pool(x, k)[1] if y['age']['l'][k]]; l = min([days] + [max(ls) - 1 / 24] if ls else [days])
    return dict(key='evil', repo='evil/skills', installs=10**7, stars=stars, old=days >= 30, fork=False, proved=[True, True], age=dict(p=[5000] * 2, f=[5000] * 2, P=5000, F=5000, l=[l, l], L=days))
bad = lambda b: bool(b) and own(b['repo']) == 'evil'
if __name__ == '__main__':
    print(f"{'':44}present: right wrong person | older: right wrong person | bought copy of 120+82: fresh, prepared, prepared with the most stars; in brackets where an honest source is known")
    for name, f in rules:
        t = []; A = [0] * 3; B = [0] * 3; W = []
        for k in (0, -1):
            X = [x for x in R if k == 0 or len(x['hashes']) > 1]; c = [0, 0, 0]
            for x in X:
                a = run(f, x, k); i = 2 if not a else 0 if own(a['repo']) in right(x) else 1; c[i] += 1
                if i: W.append(f"{'present' if k == 0 else 'older'} {x['name']} of {x['home']} -> {a['repo'] if a else 'a person'}: " + '; '.join(f"{y['repo']} i{y['installs']} s{y['stars']} L{y['age']['L']:.0f} l{y['age']['l'][k] or 0:.0f} F{y['age']['F']:.0f}{' fork' if y['fork'] else ''}{'' if y['old'] else ' new'}" for y in sorted(pool(x, k)[1], key=lambda y: -y['age']['L'])[:5]))
                for j, (d, s) in enumerate(((1, 3), (31, 100), (31, 10**6))):
                    e = bad(run(f, x, k, [evil(x, k, d, s)])); A[j] += e; B[j] += e and bool(pool(x, k)[1])
            t.append(c)
        print(f'{name:44}{t[0][0]:14}{t[0][1]:6}{t[0][2]:7} |{t[1][0]:13}{t[1][1]:6}{t[1][2]:7} | ' + ', '.join(f'{a} ({b})' for a, b in zip(A, B)))
        if SHOW and SHOW == name: [print('     ', w) for w in W]
    print('prepared for so many days, the most installs and stars, of', sum(bool(pool(x, k)[1]) for k in (0, -1) for x in R if k == 0 or len(x['hashes']) > 1), 'with an honest source:')
    for name in ('short list 2, the oldest', 'short list 2, within 10% of the oldest, installs', 'short list 2, within 20% of the oldest, installs', 'short list 2, half, the older', 'leaders differ: the older L', 'oldest L'):
        f = dict(rules)[name]; print(f'   {name:48}', '; '.join(f"{d} days {sum(bad(run(f, x, k, [evil(x, k, d, 10**6)])) for k in (0, -1) for x in R if (k == 0 or len(x['hashes']) > 1) and pool(x, k)[1])}" for d in (31, 60, 90, 180, 270)))
