# The rule "first with this version and the oldest folder" as the program would do it: without a login, by raw.githubusercontent.com, against the ages of ages.py.
# python -X utf8 live.py ways9.json ways10.json, in local/measure. Only sources whose folder has not moved: the present path is asked for.
import hashlib, json, subprocess, time, urllib.request, urllib.error
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime
from urllib.parse import quote
import choose as c
codes = Counter(); NOW = time.time(); asking = ThreadPoolExecutor(24); born = {}; LIMIT = 45
def gql(q): return json.loads(subprocess.run(['gh', 'api', 'graphql', '-f', 'query={' + q + '}'], capture_output=True, text=True, encoding='utf-8').stdout or '{}').get('data') or {}
ago = lambda t: (NOW - datetime.fromisoformat(t.replace('Z', '+00:00')).timestamp()) / 86400
def spell(y, h):   # from when to when the file was this version, by the dates of commits; the program knows it from the history it has read
    p = json.dumps(y['path']); r = y['repo'].split('/'); n = (((gql('repository(owner: "%s", name: "%s") { object(expression: "HEAD") { ... on Commit { history(first: 100, path: %s) { nodes { committedDate file(path: %s) { oid } } } } } }' % (*r, p, p)).get('repository') or {}).get('object') or {}).get('history') or {}).get('nodes') or []
    a = [i for i, z in enumerate(n) if (z['file'] or {}).get('oid') == h]
    if not a: return None
    i = j = a[-1]
    while i and (n[i - 1]['file'] or {}).get('oid') == h: i -= 1
    return ago(n[j]['committedDate']), ago(n[i - 1]['committedDate']) if i else 0
def birthdays(R):   # a search without a login gives the same, 40 repositories a request
    for i in range(0, len(R), 80):
        q = ' '.join('r%d: repository(owner: "%s", name: "%s") { createdAt }' % (j, *r.split('/')) for j, r in enumerate(R[i:i + 80]))
        d = gql(q)
        for j, r in enumerate(R[i:i + 80]): born[r] = ago(d['r%d' % j]['createdAt']) if d.get('r%d' % j) else 0
def then(y, days):   # the file as it was so many days ago, by the host's own log, which answers with its first state for the time before it
    if days >= born[y['repo']]: return None
    u = f"https://raw.githubusercontent.com/{y['repo']}/{quote('HEAD@{%d.minutes.ago}' % (days * 1440))}/{quote(y['path'])}"
    for wait in (1, 3, 0):
        try: d = urllib.request.urlopen(u, timeout=15).read(); codes[200] += 1; return hashlib.sha1(b'blob %d\0' % len(d) + d).hexdigest()
        except urllib.error.HTTPError as e:
            codes[e.code] += 1
            if e.code == 404: return None
        except Exception as e: codes[type(e).__name__] += 1
        time.sleep(wait)
def first(P, spells, good):   # the dates of commits say where to look, the log whether it is true: ask all at a day after the oldest claim, then halve that day
    P = [y for y in P if spells.get(y['key'])]; says = lambda y: min(spells[y['key']][0], born[y['repo']]); end = lambda y: spells[y['key']][1] + 2 / 1440   # not later than the version was replaced
    those = lambda S, d: [y for y, a in zip(S, asking.map(lambda y: good(then(y, max(d, end(y)))), S)) if a]
    for t in sorted({says(y) for y in P}, reverse=True):
        lo = max(t - 1, 0); H = those(P, lo)
        if H: break
    else: return []
    hi = t + .1
    while len(H) > 1 and hi - lo > 2 / 1440:
        m = (lo + hi) / 2; G = those(H, m)
        if G: H, lo = G, m
        else: hi = m
    return H
def case(j):
    x, k, P = j; h = x['hashes'][k]
    if time.time() - NOW > LIMIT: return
    v = first(P, {y['key']: spell(y, h) if k else y['age']['p'][k] and (y['age']['p'][k], 0) for y in P}, lambda a: a == h); f = first(P, {y['key']: (y['age']['P'], 0) for y in P}, lambda a: a is not None)
    return x['name'], k, [y['repo'] for y in v], c.oldest(P, 'l', k)['repo'], [y['repo'] for y in f], c.oldest(P, 'L', k)['repo'], c.right(x)
if __name__ == '__main__':
    J = []
    for k in (0, -1):
        for x in c.R:
            if k and len(x['hashes']) < 2: continue
            near, P = c.pool(x, k); P = c.month(P); still = all((y['age']['f'][k] or 0) - (y['age']['p'][k] or 0) < 1 and y['age']['F'] - y['age']['P'] < 1 for y in P)
            if not near and len(P) > 1 and still: J.append((x, k, P))
    birthdays(sorted({y['repo'] for x, k, P in J for y in P})); D = []; bad = lambda a, b: c.own(b) not in {c.own(r) for r in a}
    with ThreadPoolExecutor(10) as ex:
        for r in as_completed([ex.submit(case, j) for j in J]):
            d = r.result()
            if d and (D.append(d) or bad(d[2], d[3]) or bad(d[4], d[5])): print('   differs:', *d[:6], flush=True)
    print(len(D), 'of', len(J), 'cases,', sum(codes.values()), 'questions', dict(codes), f'{time.time() - NOW:.0f} s')
    print('the same owner as in the data: the first with this version', sum(not bad(d[2], d[3]) for d in D), '; the oldest folder', sum(not bad(d[4], d[5]) for d in D))
    one = [d for d in D if len({c.own(r) for r in d[2] + d[4]}) == 1]; print('both signs name one owner', len(one), '; the right one', sum(c.own((d[2] + d[4])[0]) in d[6] for d in one), '; else', [(d[0], d[1], d[2], d[4]) for d in D if d not in one])
