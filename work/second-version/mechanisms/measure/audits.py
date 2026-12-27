# How soon do the catalogue's three auditors look at a changed skill, and what do they say? Needs s.json of popular.py.
# One request a repository, 20 a minute: python -X utf8 audits.py [repositories]
import json, sys, time, urllib.parse, urllib.request
from collections import Counter
from datetime import datetime, timezone
N = int(sys.argv[1]) if len(sys.argv) > 1 else 45; now = datetime.now(timezone.utc); by = {}
for r, n, i, a in json.load(open('s.json')):
    if a: by.setdefault(r, []).append((n, i, a[0]))
S = sorted(by.items(), key=lambda y: min(x[2] for x in y[1]))[:N]; rows = []; marks = {}
for k, (r, l) in enumerate(S):
    t = time.time()
    try: d = json.loads(urllib.request.urlopen(urllib.request.Request('https://add-skill.vercel.sh/audit?' + urllib.parse.urlencode({'source': r, 'skills': ','.join(x[0] for x in l)}), headers={'User-Agent': 'curl/8'}), timeout=25).read())
    except Exception as e: print('no answer', r, str(e)[:60]); d = {}
    for n, i, age in l:
        for w, v in (d.get(n) or {}).items():
            marks.setdefault(w, Counter())[v.get('risk')] += 1
            if v.get('analyzedAt'): rows.append((w, n, r, age, (now - datetime.fromisoformat(v['analyzedAt'].replace('Z', '+00:00'))).total_seconds() / 86400, v.get('risk')))
        if not d.get(n): marks.setdefault('no audit at all', Counter())[r] += 1
    time.sleep(max(0, 3.1 - (time.time() - t)))
json.dump(rows, open('audits.json', 'w')); print(len(S), 'repositories,', sum(len(x[1]) for x in S), 'skills')
for w in sorted({x[0] for x in rows}):
    m = [x for x in rows if x[0] == w]; print(w, 'marks', dict(marks[w]))
    for lo, hi in ((0, .5), (.5, 1), (1, 2), (2, 3), (3, 7), (7, 30), (30, 999)):
        c = [x for x in m if lo <= x[3] < hi]
        if c: print(f'   last change {lo} to {hi} days ago: {len(c)} skills, analysed since the change {sum(x[4] < x[3] for x in c)}; median age of the analysis {sorted(x[4] for x in c)[len(c) // 2]:.1f} days')
print({k: sum(v.values()) for k, v in marks.items() if k == 'no audit at all'})
