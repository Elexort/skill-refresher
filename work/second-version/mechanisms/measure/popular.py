# popular skills: how long can one be changed without a quiet pause, so that "stood for N days" never comes true?
import json, re, subprocess, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
T = subprocess.run(['gh', 'auth', 'token'], capture_output=True, text=True).stdout.strip(); H = {'User-Agent': 'curl/8', 'Authorization': 'Bearer ' + T}; t0 = time.time()
def call(u, d=None): return json.loads(urllib.request.urlopen(urllib.request.Request(u, data=d, headers=H), timeout=30).read())
h = urllib.request.urlopen(urllib.request.Request('https://skills.sh/', headers={'User-Agent': 'curl/8'}), timeout=25).read().decode('utf-8', 'replace')
by = {}
for a, c, n in re.findall(r'\\?"source\\?":\\?"([\w.-]+/[\w.-]+)\\?",\\?"skillId\\?":\\?"[^"\\]+\\?",\\?"name\\?":\\?"([^"\\]+)\\?",\\?"installs\\?":(\d+)', h): by.setdefault(a.lower(), []).append((c.lower(), int(n)))
now = datetime.now(timezone.utc)
def one(r):
    try: t = call(f'https://api.github.com/repos/{r}/git/trees/HEAD?recursive=1')['tree']
    except Exception: return []
    f = {x['path'].split('/')[-2].lower(): x['path'].rsplit('/', 1)[0] for x in t if x['path'].endswith('/SKILL.md')}; p = [(n, f[n], i) for n, i in by[r] if n in f][:15]; out = []
    if not p: return out
    q = 'query{repository(owner:%s,name:%s){object(expression:"HEAD"){... on Commit{%s}}}}' % (*map(json.dumps, r.split('/')), ' '.join(f'h{i}:history(path:{json.dumps(x[1])},first:100){{totalCount nodes{{committedDate}}}}' for i, x in enumerate(p)))
    try: d = call('https://api.github.com/graphql', json.dumps({'query': q}).encode())['data']['repository']['object']
    except Exception: return out
    for i, x in enumerate(p): out.append((r, x[0], x[2], sorted((now - datetime.fromisoformat(y['committedDate'].replace('Z', '+00:00'))).total_seconds() / 86400 for y in d[f'h{i}']['nodes'])))
    return out
with ThreadPoolExecutor(12) as ex: S = [y for x in ex.map(one, by) for y in x]
json.dump(S, open('s.json', 'w')); print(len(S), 'skills of', len({x[0] for x in S}), 'repositories', f'{time.time() - t0:.0f} s')
def runs(ages, N, span=180):   # ages in days, newest first; a run is a row of changes with no pause of N days; the user waits its length plus N
    a = [x for x in ages if x <= span][::-1]; out = []
    if not a: return out
    s = a[0]; p = a[0]
    for x in a[1:]:
        if p - x >= N: out.append(s - p + N); s = x
        p = x
    out.append(s - p + min(N, p)); return out
for N in (1, 3, 7):
    m = [max(runs(x[3], N) or [0]) for x in S]; k = len(m)
    print(f'wait of {N} days: longest time behind in half a year: median {sorted(m)[k // 2]:.0f} days; over 7 days {sum(v > 7 for v in m) / k:.0%}, over 14 {sum(v > 14 for v in m) / k:.0%}, over 30 {sum(v > 30 for v in m) / k:.0%}, over 60 {sum(v > 60 for v in m) / k:.0%}')
w = sorted(((max(runs(x[3], 3) or [0]), x[0], x[1], x[2], len([a for a in x[3] if a <= 180])) for x in S), reverse=True)[:14]
for x in w: print(f'   {x[0]:.0f} days: {x[1]} {x[2]}, installs {x[3]}, changes in half a year {x[4]}')
