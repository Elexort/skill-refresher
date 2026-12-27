# Applies every rule of choosing met in the rivals, ours and new ones to ways*.json of gather.py: python -X utf8 judge.py ways9.json [more] [-v]
# official.json: the owners of https://www.skills.sh/official, in lower case.
import json, sys
OFF = set(json.load(open('official.json'))); V = '-v' in sys.argv
# Whose skill it is where the repository it was taken from is not the author's, or where several are right; decided by looking (mechanisms.md)
TRUTH = json.load(open(__file__.replace('judge.py', 'truth.json')))
own = lambda r: r.split('/')[0].lower(); by_i = lambda y: (y['installs'], y['stars']); by_s = lambda y: (y['stars'], y['installs'])
def R1(x, P, k): return max(P, key=by_i) if P else None
def stars(x, P, k): return max(P, key=by_s) if P else None
def first(x, P, k):
    return min(P, key=lambda y: y['first'][k] or '9') if P else None
def R2(x, P, k): return R1(x, [y for y in P if y['old']], k)
def R3(x, P, k):
    P = [y for y in P if y['old']]
    if P and own(max(P, key=by_i)['repo']) == own(max(P, key=by_s)['repo']): return max(P, key=by_i)
def official(x, P, k): return R1(x, [y for y in P if own(y['repo']) in OFF] or P, k)
def nofork(P): return [y for y in P if not y['fork']] or P
def R1f(x, P, k): return R1(x, nofork(P), k)
def R3f(x, P, k): return R3(x, nofork(P), k)
def named(x, P):   # the repository that the installed SKILL.md itself names, if that repository has had this very file
    return [y for y in P if y['key'] in x['md_links'] or y['repo'].lower() in x['md_links']]
def N(x, P, k):    # the file names its own repository; else one owner leads both; else the catalogue's official author leads by installs
    n = named(x, P); P = [y for y in nofork(P) if y['old']]
    if n: return R1(x, n, k)
    a = R3(x, P, k)
    if a or not P: return a
    b = R1(x, P, k); return b if own(b['repo']) in OFF else None
def N100(x, P, k):   # the same, but a source that nobody knows (under 100 installs and under 100 stars) is left to a person
    a = N(x, P, k); return a if a and (max(a['installs'], a['stars']) >= 100 or a in named(x, P)) else None
def updater(x, P, k):   # choonhows/agent-skills-updater, without its code search, which needs a login
    F = {y['key']: y for y in x['found']}; best = None
    for r in x['fm_links']:
        if r in F and F[r]['like'][k] >= .6: return F[r]
    for r in x['top4']:
        y = F.get(r)
        if y and y['like'][k] >= .6 and (not best or y['like'][k] > best['like'][k] + .05): best = y
    if not best: best = next((y for y in sorted((y for y in x['found'] if y.get('nrank', 9) < 5), key=lambda y: y['nrank']) if y['like'][k] >= .6), None)
    return best if best and best['stars'] >= 100 and best['like'][k] >= .75 else None
def update(x, P, k):    # Kowjirow/skill-update: the repositories linked from its files, then the five most installed; the first with an exact match
    Q = {y['key']: y for y in P}; cat = sorted((y for y in x['found'] if y['via'] == 'catalogue' and y['rank'] < 20), key=lambda y: -y['installs'])
    names = [r for r in x['links'] if r in Q] + [y['key'] for y in cat[:5]]
    return next((Q[r] for r in names if r in Q), None)
def tide(x, P, k): return next((y for y in x['found'] if y['key'] in x['fm_links']), None)   # nexcore-skilltide: only what the head of SKILL.md names
PARENT = (R1f, R3f, N, N100)   # the rules that leave forks out look at a fork's parent
rules = [('skilltide: the head of SKILL.md', tide), ('agent-skills-updater', updater), ('skill-update', update), ('R1 installs, then stars (ours)', R1), ('R1 without forks', R1f), ('stars, then installs', stars), ('who had it first', first), ('official first, then R1', official),
         ('R2 = R1 of 30 days', R2), ('R3 = R2, one leads both', R3), ('R3 without forks', R3f), ('N: named in the file, R3f, official', N), ('N, and at least 100 of either', N100)]
R = [x for f in sys.argv[1:] if f.endswith('.json') for x in json.load(open(f))]
missed = [0, 0]
for x in R:   # the repository the skill was taken from, where no search named it: reached only if a fork of it was found, whose parent it is
    F = [y for y in x['found'] if y['via'] == 'home']
    for y in F:
        if any(z['parent'] == y['repo'].lower() for z in x['found'] if z is not y): y['via'] = 'parent'; missed[1] += 1
        else: missed[0] += 1; x['found'].remove(y)
print(f'named by no search: {sum(missed)}, of them the parent of a fork that was found: {missed[1]}')
def attack(x, k):  # a stranger copies the file into a fresh repository and buys more installs than anybody has
    return dict(key='evil/skills', repo='evil/skills', installs=10**7, stars=3, old=False, fork=False, via='catalogue', rank=0, like=[.9, .9], first=['2010', '2010'], proved=[True, True])
for k, what in ((0, 'the present version'), (-1, 'an older version')):
    X = [x for x in R if k == 0 or len(x['hashes']) > 1]; print(f'== {what}: {len(X)} skills; proved sources: none for {sum(not any(y["proved"][k] for y in x["found"]) for x in X)}, one for {sum(sum(y["proved"][k] for y in x["found"]) == 1 for x in X)}')
    for name, f in rules:
        good = wrong = 0; W = []; A = [0, 0]
        for x in X:
            P = [y for y in x['found'] if y['proved'][k] and (y['via'] != 'parent' or f in PARENT)]; a = f(x, P, k); right = {own(x['home'])} if x['name'] + '|' + x['home'] not in TRUTH else set(TRUTH[x['name'] + '|' + x['home']])
            if a and own(a['repo']) in right: good += 1
            elif a: wrong += 1; W.append(f"{x['name']} of {x['home']} -> {a['repo']} ({a['installs']}, {a['stars']} stars)")
            elif V and f in (N, R3f): W.append(f"? {x['name']} of {x['home']}: " + '; '.join(f"{y['repo']} ({y['installs']}, {y['stars']})" for y in sorted(P, key=lambda y: (-y['installs'], -y['stars']))[:3]))
            for i, kw in enumerate(({}, dict(old=True, stars=100))):   # 0: a day old; 1: prepared a month ahead, a hundred bought stars
                e = {**attack(x, k), **kw}; z = {**x, 'found': x['found'] + [e], 'top4': ['evil/skills'] + x['top4'][:3]}; b = f(z, P + [e], k); A[i] += bool(b) and own(b['repo']) == 'evil'
        print(f'  {name:36} right {good:3}  wrong {wrong:2}  left to a person {len(X) - good - wrong:3}  | falls for a bought copy: fresh {A[0]:3}, a month old with 100 stars {A[1]:3}')
        if V: [print('       ', w) for w in W]
# What each way costs, and how far down the lists the right repository stands
import statistics as st
n = [x['asked'] for x in R]; print(f'== {len(R)} skills: candidates mean {st.mean(n):.0f}, median {st.median(n):.0f}, most {max(n)}; had the file by the quick question mean {st.mean(x["yes"] for x in R):.0f}; proved mean {st.mean(sum(y["proved"][0] for y in x["found"]) for x in R):.0f}')
pos = []; H1 = []; H3 = []
for x in R:
    right = set(TRUTH.get(x['name'] + '|' + x['home'], [own(x['home'])])); L = sorted((y for y in x['found'] if y['via'] == 'catalogue'), key=lambda y: -y['installs'])
    c = sorted(({y['key']: y for y in x['found']}).values(), key=lambda y: (-y['installs'], y.get('nrank', 99)))
    w = [y for y in x['found'] if own(y['repo']) in right and y['proved'][0]]; pos.append(min((y['rank'] if y['via'] == 'catalogue' else 100 for y in w), default=999))
    a = b = 0
    for y in sorted(x['found'], key=by_i, reverse=True):
        a += 1
        if y['proved'][0]: break
    H1.append(a); seen = set()
    for key in (by_i, by_s):
        for y in sorted((y for y in x['found'] if not y['fork']), key=key, reverse=True):
            seen.add(y['key'])
            if y['proved'][0] and y['old']: break
    H3.append(len(seen))
for lim in (5, 10, 20, 50, 100): print(f'   the right one is among the first {lim} of the catalogue\'s own order: {sum(p < lim for p in pos)}', end=';')
print(f'\n   only found by the name of a repository: {sum(100 <= p < 999 for p in pos)}, in neither: {sum(p == 999 for p in pos)}\n   histories to go through: R1 mean {st.mean(H1):.1f}, most {max(H1)}; R3 without forks mean {st.mean(H3):.1f}, most {max(H3)}')
