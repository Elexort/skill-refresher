# After ages.py: once more, slowly, for the candidates that can decide a choice (the right owners, the leaders, the oldest) and for those without an age;
# the longer chain stays. python -X utf8 again.py 9 10 [-u: only those without a sound age], in local/measure
import json, sys, time
from concurrent.futures import ThreadPoolExecutor
ONLY = '-u' in sys.argv; seeds = [a for a in sys.argv[1:] if a.isdigit()]; TR = json.load(open(__file__.replace('again.py', 'truth.json'))); sys.argv = ['x', *seeds]
import ages as A, gather as g
if __name__ == '__main__':
    t0 = time.time(); own = lambda r: r.split('/')[0].lower(); J = []; n = longer = 0
    W = {s: json.load(open(f'ways{s}.json')) for s in seeds}; K = {s: json.load(open(f'chains{s}.json')) for s in seeds}; T = []
    for s in seeds:
        i = 0
        for x in W[s]:
            P = [y for y in x['found'] if any(y['proved'])]; js = K[s][i:i + len(P)]; idx = list(range(i, i + len(P))); i += len(P)
            home = set(TR.get(x['name'] + '|' + x['home'], [own(x['home'])])); Q = [y for y in P if not y['fork']]; pick = {id(y) for y in P if own(y['repo']) in home or 'age' not in y}
            for key, c in ((lambda y: y['installs'], 3), (lambda y: y['stars'], 2), (lambda y: y.get('age', {}).get('L', 0), 3)): pick |= {id(y) for y in sorted(Q, key=key, reverse=True)[:c]}
            if ONLY: pick = {id(y) for y in P if 'age' not in y or y['age'].get('bad')}
            T += [(s, k, x, y) for k, y in zip(idx, P) if id(y) in pick]
    print(len(T), 'to look at again', flush=True)
    def one(t):
        s, k, x, y = t; i = {}; ch = A.chain(y['repo'], y['path'], i); old = K[s][k]
        if not ch or not i.get('createdAt') or old and len(ch) <= len(old['paths']) and not y.get('age', {}).get('bad'): return None
        v = [z for _, c in ch for z in c]; hs = x['hashes']; f = lambda c, h: max((a for o, a in c if o == h), default=None); first = {}; last = {}
        for n, (o, _) in enumerate(v):
            if o: first.setdefault(o, n); last[o] = n
        y['age'] = dict(p=[f(ch[0][1], h) for h in hs], f=[f(v, h) for h in hs], P=max(a for _, a in ch[0][1]), F=max(a for _, a in v), paths=[p for p, _ in ch], versions=len({o for o, _ in v if o}), repo=A.ago(i['createdAt']))
        j = dict(r=y['repo'], paths=[p for p, _ in ch], hs=[h for h in hs if h in last], all=hs, first=first, last=last, created=i['createdAt'], branch=i['branch']); K[s][k] = j; return {**j, 'y': y}
    with ThreadPoolExecutor(3) as ex:
        J = [j for j in ex.map(one, T) if j]; print(len(J), 'have a longer past now or had no sound age', f'{time.time() - t0:.0f} s', 'not found out', len(A.missed), A.missed[:3], flush=True)
        A.ex = ex; A.log(J); need = J + [dict(y=y, r=y['repo'], branch=None, start={0: 1}, only=True) for _, _, _, y in T if 'age' in y and y['age'].get('start') and not y['age'].get('born') and not any(j['y'] is y for j in J)]
        for j in need:
            if j.get('only'): j['branch'] = (A.gql('query{repository(owner:%s,name:%s){defaultBranchRef{name}}}' % tuple(map(json.dumps, j['r'].split('/')))).get('repository') or {}).get('defaultBranchRef', {}).get('name')
            b = A.born(j) if j['start'] else None; a = j['y']['age']
            if j.get('only'):
                if b: a['L'] = b if a['L'] == a['repo'] else a['L']; a['l'] = [b if v == a['repo'] else v for v in a['l']]; a['born'] = b
                continue
            val = lambda k: (b or a['repo']) if k in j['start'] else sum(j['iv'][k]) / 2
            a['L'] = val(0); a['l'] = [val(1 + j['hs'].index(h)) if h in j['hs'] else None for h in j['all']]; a['born'] = b; a['bad'] = j.get('bad', False); a['start'] = bool(j['start'])
    for s in seeds: json.dump(W[s], open(f'ways{s}.json', 'w'), indent=1); json.dump(K[s], open(f'chains{s}.json', 'w'))
    print('beginnings of logs asked for', len(need) - len(J), '; still not found out', len(A.missed), A.missed[:5], 'refusals', len(g.bad), 'never answered', len(g.lost), g.lost[:4], f'{time.time() - t0:.0f} s')
