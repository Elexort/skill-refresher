# 60 skills (30 popular, 30 out of collections): whom do three rules of choosing the source take, and how often do they have to ask
#  R1 the most installs, then stars; R2 the same among those that have had the skill for 30 days; R3 = R2, if the same owner leads by stars too
import functools, json, random, subprocess, sys, time, urllib.request, urllib.parse
from concurrent.futures import ThreadPoolExecutor
T = subprocess.run(['gh', 'auth', 'token'], capture_output=True, text=True).stdout.strip(); UA = {'User-Agent': 'curl/8'}; A = {'Authorization': 'Bearer ' + T}
def get(u, d=None, h={}): return urllib.request.urlopen(urllib.request.Request(u, data=d, headers={**UA, **h}), timeout=20).read()
def api(p):
    for k in range(2):
        try: return json.loads(get('https://api.github.com/' + p, h=A))
        except urllib.error.HTTPError as e:
            if e.code in (404, 409, 451): return {}
            bad.append((e.code, p[:60])); time.sleep(3)
        except Exception as e: bad.append((str(e)[:30], p[:60]))
    return {}
def pkt(s): return b'%04x' % (len(s) + 4) + s
def has(r, h):
    b = pkt(b'command=fetch\n') + b'0001' + pkt(b'no-progress\n') + pkt(b'want ' + h.encode() + b'\n') + pkt(b'done\n') + b'0000'
    try: return b'PACK' in get(f'https://github.com/{r}.git/git-upload-pack', b, {'Git-Protocol': 'version=2', 'Content-Type': 'application/x-git-upload-pack-request'})[:64]
    except Exception: return False
bad = []; folder = lambda p: p.split('/')[-2] if '/' in p else ''
@functools.lru_cache(None)
def skills(r): return [(x['path'], x['sha']) for x in api(f'repos/{r}/git/trees/HEAD?recursive=1').get('tree', []) if x['path'].endswith('SKILL.md')]
def look(q, name, h, n):
    t = skills(q); p = [x for x in t if x[1] == h] or [x for x in t if folder(x[0]).lower() == name.lower()]
    if not p: return
    j = json.dumps(p[0][0]); o, m = map(json.dumps, q.split('/'))
    try: d = json.loads(get('https://api.github.com/graphql', json.dumps({'query': 'query{repository(owner:%s,name:%s){nameWithOwner stargazerCount createdAt object(expression:"HEAD"){... on Commit{history(path:%s,first:60){nodes{file(path:%s){oid}}}}}}}' % (o, m, j, j)}).encode(), A))['data']['repository']
    except Exception as e: bad.append((str(e)[:30], q)); return
    if not d or not any((c.get('file') or {}).get('oid') == h for c in d['object']['history']['nodes']): return
    try: get(f'https://raw.githubusercontent.com/{q}/HEAD@%7B30.days.ago%7D/{urllib.parse.quote(p[0][0])}'); old = d['createdAt'] < '2026-11-27'
    except Exception: old = False
    return dict(repo=d['nameWithOwner'], stars=d['stargazerCount'], installs=n, old=old)
own = lambda y: y['repo'].split('/')[0].lower(); short = lambda y: f"{y['repo']} (installs {y['installs']}, stars {y['stars']})"
def rest(x, cat, ex):
    ok = [c for c, y in zip(cat, ex.map(lambda c: has(c[0], x[2]), cat)) if y]
    return x, [y for y in ex.map(lambda c: look(c[0], x[1], x[2], c[1]), ok) if y]
random.seed(9); t0 = time.time(); P = json.load(open('s.json')); random.shuffle(P); W = []; seen = {}
for r, n, i, a in P:
    if seen.get(r, 0) < 1: seen[r] = 1; W.append((r, n))
    if len(W) == 30: break
with ThreadPoolExecutor(32) as ex, ThreadPoolExecutor(32) as run:
    S = [(r, n, next((h for p, h in t if folder(p).lower() == n), None), 'popular') for (r, n), t in zip(W, ex.map(lambda w: skills(w[0]), W))]; S = [x for x in S if x[2]]
    C = ['github/awesome-copilot', 'ComposioHQ/awesome-claude-skills', 'davila7/claude-code-templates', 'openai/plugins', 'wshobson/agents', 'prat011/awesome-llm-skills', 'anthropics/skills', 'openai/skills', 'K-Dense-AI/scientific-agent-skills', 'sickn33/antigravity-awesome-skills']
    for r, t in zip(C, ex.map(skills, C)): S += [(r, folder(p), h, 'collection') for p, h in random.sample(t, min(3, len(t))) if folder(p)]
    F = []; t1 = time.time()
    for k, x in enumerate(S):   # the catalogue allows 30 questions a minute
        time.sleep(max(0, 2.05 * k - (time.time() - t1)))
        try: s = json.loads(get(f'https://skills.sh/api/search?q={urllib.parse.quote(x[1])}&limit=100'))['skills']
        except Exception as e: print('no answer of the catalogue for', x[1], str(e)[:40], flush=True); s = []
        c = {}
        for y in s:
            if y['name'].lower() == x[1].lower() and y['source'].count('/') == 1: c[y['source'].lower()] = y['installs']
        c.setdefault(x[0].lower(), 0); F.append(run.submit(rest, x, list(c.items()), ex))
    R = [f.result() for f in F]
json.dump(R, open('rules.json', 'w')); by_i = lambda y: (y['installs'], y['stars']); by_s = lambda y: (y['stars'], y['installs'])
for kind in ('popular', 'collection'):
    n = one = 0; r1 = r2 = r3 = ask2 = ask3 = 0; print('==', kind)
    for x, c in R:
        if x[3] != kind: continue
        n += 1; home = x[0].split('/')[0].lower(); o = [y for y in c if y['old']]; one += len(c) == 1
        if not c: print('nothing proved', x[1], x[0]); continue
        a = max(c, key=by_i); r1 += own(a) == home
        if own(a) != home: print(f'  R1 takes another: {x[1]} of {x[0]} -> {short(a)}; the most stars: {short(max(c, key=by_s))}')
        if not o: ask2 += 1; ask3 += 1; print('  R2 asks, nobody has had it for 30 days:', x[1], x[0]); continue
        b = max(o, key=by_i); s = max(o, key=by_s); r2 += own(b) == home
        if b is not a: print('  R2 differs from R1:', x[1], short(a), '->', short(b))
        if own(b) != own(s): ask3 += 1; print(f'  R3 asks: {x[1]} of {x[0]}: installs {short(b)}, stars {short(s)}')
        else: r3 += own(b) == home
    print(f'{kind}: {n} skills, {one} with one proved source; the repository it was taken from: R1 {r1}, R2 {r2} (asks {ask2}), R3 {r3} (asks {ask3})')
print(f'refusals met: {len(bad)} {bad[:4]}; {time.time() - t0:.0f} s')
