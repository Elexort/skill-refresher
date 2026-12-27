# How long each proved candidate of ways*.json has had the skill: by the dates of its commits and by GitHub's own log of pushes. Adds to the same files.
# python -X utf8 ages.py 9 10, in local/measure, after gather.py. All through GraphQL and api.github.com with a login.
#  p, f: first day of the versions by commits at the present path / with the folder followed; P, F: of the folder with any version; l: the same three by the log, in days ago
import json, os, sys, threading, time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
NOW = datetime.now(timezone.utc); seeds = sys.argv[1:]; sys.argv = ['x']
import gather as g
ago = lambda s: (NOW - datetime.fromisoformat(s.replace('Z', '+00:00'))).total_seconds() / 86400
gql = lambda q: (g.api('graphql', json.dumps({'query': q}).encode()) or {}).get('data') or {}
gate = threading.Lock(); turn = [0.0]; missed = []
def rest(p):             # 4 a second: faster ones were refused, and others use the same login
    with gate: w = max(0, turn[0] - time.time()); turn[0] = max(turn[0], time.time()) + .25
    time.sleep(w); n = len(g.bad); a = g.api(p)
    if not a and any(p[:60] == b[1] for b in g.bad[n:]): missed.append(p)
    return a
def segment(r, at, p, who=None):   # every change of the file at this path, the newest first, and the commit before the first of them
    o, m = map(json.dumps, r.split('/')); out = []; cur = ''; up = None; w = 'createdAt defaultBranchRef{name} ' if who is not None else ''
    for _ in range(8):
        rep = gql('query{repository(owner:%s,name:%s){%sobject(expression:%s){... on Commit{history(path:%s,first:100%s){pageInfo{hasNextPage endCursor} nodes{oid committedDate parents(first:2){nodes{oid}} file(path:%s){oid}}}}}}}' % (o, m, w, json.dumps(at), json.dumps(p), cur, json.dumps(p))).get('repository') or {}; d = (rep.get('object') or {}).get('history')
        if w and rep: who.update(createdAt=rep.get('createdAt'), branch=(rep.get('defaultBranchRef') or {}).get('name')); w = ''
        if not d: break
        out += [((c.get('file') or {}).get('oid'), ago(c['committedDate'])) for c in d['nodes']]; up = [x['oid'] for x in d['nodes'][-1]['parents']['nodes']] if d['nodes'] else None
        if not d['pageInfo']['hasNextPage']: break
        cur = ',after:' + json.dumps(d['pageInfo']['endCursor'])
    return out, up
def chain(r, p, who):    # [(path, changes)…]: goes on in the commit before the first one, at the very same file, else at a folder of the same name
    out = []; at = 'HEAD'; name = g.folder(p).lower()
    for _ in range(6):
        v, up = segment(r, at, p, None if out else who)
        if not v: break
        out.append((p, v)); first = next((h for h, _ in reversed(v) if h), None); nxt = None
        for u in up or []:
            t = [(x['path'], x['sha']) for x in rest(f'repos/{r}/git/trees/{u}?recursive=1').get('tree', []) if x['type'] == 'blob' and x['path'].endswith('SKILL.md')]
            c = [x for x in t if x[1] == first] or [x for x in t if g.folder(x[0]).lower() == name]
            c = [x for x in c if x[0] not in [y[0] for y in out]]
            if c: nxt = (u, min((x[0] for x in c), key=lambda x: (g.folder(x).lower() != name, len(x)))); break
        if not nxt: break
        at, p = nxt
    return out
def log(jobs):           # by narrowing down, 5 questions at a time, to three hours: when did the log first have (0) the folder, (1, 2) these versions
    for j in jobs:
        j['iv'] = {k: [0.0, ago(j['created'])] for k in range(1 + len(j['hs']))}; j['start'] = {}
    def ask(part, pts):
        q = []
        for i, j in enumerate(part):
            o, m = map(json.dumps, j['r'].split('/')); q.append(f'r{i}:repository(owner:{o},name:{m}){{' + ' '.join(f't{t}p{k}:object(expression:{json.dumps(f"HEAD@{{{h}.hours.ago}}:{p}")}){{oid}}' for t, h in enumerate(pts[id(j)]) for k, p in enumerate(j['paths'])) + '}')
        d = gql('query{' + ' '.join(q) + '}')
        for i, j in enumerate(part):
            a = d.get(f'r{i}'); j['ans'] = {h: next((x['oid'] for x in (a.get(f't{t}p{k}') for k in range(len(j['paths']))) if x), None) for t, h in enumerate(pts[id(j)])} if a else None
    def true(j, k, oid):
        if not oid: return False
        if k == 0 or oid == j['hs'][k - 1]: return True
        return oid in j['last'] and j['first'][oid] <= j['last'][j['hs'][k - 1]]    # as new as that version or newer
    for rnd in range(7):
        pts = {}
        for j in jobs:
            if rnd == 0: pts[id(j)] = [239976]                                      # the oldest state that the log knows
            else: pts[id(j)] = sorted({round(24 * (a + (b - a) * s / 6)) for a, b in (j['iv'][k] for k in j['iv'] if k not in j['start']) if b - a > .125 for s in range(1, 6)})
        todo = [j for j in jobs if pts[id(j)]]; parts = []
        for j in todo:
            if parts and sum(len(pts[id(x)]) * len(x['paths']) for x in parts[-1]) + len(pts[id(j)]) * len(j['paths']) < 90 and len(parts[-1]) < 30: parts[-1].append(j)
            else: parts.append([j])
        list(ex.map(lambda p: ask(p, pts), parts))
        for j in todo:
            if j['ans'] is None: j['bad'] = True; continue
            for k in j['iv']:
                if k in j['start']: continue
                if rnd == 0:
                    if true(j, k, j['ans'][239976]): j['start'][k] = True
                    continue
                a, b = j['iv'][k]
                for h in pts[id(j)]:
                    d = h / 24
                    if a < d < b:
                        if true(j, k, j['ans'][h]): a = max(a, d)
                        else: b = min(b, d)
                j['iv'][k] = [a, b]
def born(j):             # the log begins with the file in it: when does it begin?
    b = rest(f"repos/{j['r']}/activity?activity_type=branch_creation&ref=refs/heads/{j['branch']}&per_page=1")
    return ago(b[0]['timestamp']) if b else None
if __name__ == '__main__':
    t0 = time.time(); W = {s: json.load(open(f'ways{s}.json')) for s in seeds}; J = []
    with ThreadPoolExecutor(24) as ex, ThreadPoolExecutor(24) as ex2:
        C = [(x, y) for s in seeds for x in W[s] for y in x['found'] if any(y['proved'])]; print(len(C), 'proved candidates', flush=True)
        def one(c):
            x, y = c; i = {}; ch = chain(y['repo'], y['path'], i); v = [z for _, s in ch for z in s]; hs = x['hashes']
            if not ch or not i.get('createdAt'): return
            f = lambda s, h: max((a for o, a in s if o == h), default=None)
            y['age'] = dict(p=[f(ch[0][1], h) for h in hs], f=[f(v, h) for h in hs], P=max(a for _, a in ch[0][1]), F=max(a for _, a in v), paths=[p for p, _ in ch], versions=len({o for o, _ in v if o}), repo=ago(i['createdAt']))
            first = {}; last = {}
            for n, (o, _) in enumerate(v):
                if o: first.setdefault(o, n); last[o] = n
            return dict(y=y, r=y['repo'], paths=[p for p, _ in ch], hs=[h for h in hs if h in last], all=hs, first=first, last=last, created=i['createdAt'], branch=i['branch'])
        for s in seeds:      # the first half is kept, so that the log can be asked again
            f = f'chains{s}.json'; c = [(x, y) for x in W[s] for y in x['found'] if any(y['proved'])]
            if not os.path.exists(f): json.dump([j and {**j, 'y': None, 'age': j['y']['age']} for j in ex2.map(one, c)], open(f, 'w'))
            for (x, y), j in zip(c, json.load(open(f))):
                if j: j['y'] = y; y['age'] = j.pop('age'); J.append(j)
        print(len(J), 'followed', f'{time.time() - t0:.0f} s', flush=True)
        Y = [y for s in seeds for x in W[s] for y in x['found'] if 'age' in y]
        log(J); print('log asked', f'{time.time() - t0:.0f} s', flush=True)
        B = dict(zip(map(id, J), ex2.map(lambda j: born(j) if j['start'] else None, J)))
        for j in J:
            a = j['y']['age']; b = B[id(j)]; val = lambda k: (b or j['y']['age']['repo']) if k in j['start'] else sum(j['iv'][k]) / 2
            a['L'] = val(0); a['l'] = [val(1 + j['hs'].index(h)) if h in j['hs'] else None for h in j['all']]; a['born'] = b; a['start'] = bool(j['start']); a['bad'] = j.get('bad', False)
    for s in seeds: json.dump(W[s], open(f'ways{s}.json', 'w'), indent=1)
    print(sum(y['age']['start'] for y in Y), 'had it when their log begins;', sum(y['age']['bad'] for y in Y), 'without an answer; not found out', len(missed), missed[:4], 'never answered', len(g.lost), f'{time.time() - t0:.0f} s')
