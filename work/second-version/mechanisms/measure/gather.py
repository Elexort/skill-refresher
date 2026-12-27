# For the 60 skills of rules.py (same seed): everything the rules of choosing need, into ways.json; judge.py applies the rules.
# Run in local/measure (what was gathered is kept there: s.json of popular.py, sample*.json, ways*.json): python -X utf8 gather.py [seed], a login of gh is needed. Three to four minutes.
# Then: python -X utf8 judge.py ways9.json ways10.json [-v]. Seeds 9 and 10 gave the 120 skills of mechanisms.md.
# Each skill is taken twice: its present SKILL.md and an older version of it, as on a machine that is behind.
import difflib, functools, hashlib, json, os, random, re, subprocess, sys, time, urllib.error, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 9
T = subprocess.run(['gh', 'auth', 'token'], capture_output=True, text=True).stdout.strip(); A = {'Authorization': 'Bearer ' + T}
bad = []; lost = []; q = urllib.parse.quote; folder = lambda p: p.split('/')[-2] if '/' in p else ''
def get(u, d=None, h={}): return urllib.request.urlopen(urllib.request.Request(u, data=d, headers={'User-Agent': 'curl/8', **h}), timeout=25).read()
def api(p, d=None):
    for k in range(4):
        try:
            a = json.loads(get('https://api.github.com/' + p, d, A))
            if not (d and any(e.get('type') == 'RATE_LIMIT' for e in a.get('errors') or [])): return a
            bad.append(('RATE_LIMIT', p[:60])); time.sleep(5 + 10 * k)   # GraphQL says this with a 200: taken for an answer, it reads as "no such file"
        except urllib.error.HTTPError as e:
            if e.code in (404, 409, 451, 422): return {}
            bad.append((e.code, p[:60])); time.sleep(4 + 6 * k)
        except Exception as e: bad.append((str(e)[:30], p[:60]))
    lost.append(p[:60]); return {}
@functools.lru_cache(None)
def raw(r, c, p):
    for _ in range(2):
        try: return get(f'https://raw.githubusercontent.com/{r}/{c}/{q(p)}')
        except urllib.error.HTTPError as e:
            if e.code == 404: return None
            time.sleep(2)
        except Exception: pass
def has(rs, hs):     # the quick question, asked through GraphQL: without a login GitHub answers 401 to everything after some thousands of them
    out = {}; rs = list(rs)
    for i in range(0, len(rs), 50):
        part = rs[i:i + 50]; ask = ' '.join(f'h{j}:object(oid:"{h}"){{oid}}' for j, h in enumerate(hs))
        d = api('graphql', json.dumps({'query': 'query{' + ' '.join(f'r{k}:repository(owner:{json.dumps(r.split("/")[0])},name:{json.dumps(r.split("/")[1])}){{{ask}}}' for k, r in enumerate(part)) + '}'}).encode()).get('data') or {}
        for k, r in enumerate(part): out[r] = any((d.get(f'r{k}') or {}).values())
    return out
@functools.lru_cache(None)
def tree(r): return [(x['path'], x['sha']) for x in api(f'repos/{r}/git/trees/HEAD?recursive=1').get('tree', []) if x['type'] == 'blob']
def skills(r): return [x for x in tree(r) if x[0].endswith('SKILL.md')]
WHO = 'nameWithOwner stargazerCount createdAt isFork parent{nameWithOwner} owner{__typename login ... on Organization{isVerified}}'
def versions(r, at, p, who=''):
    o, m, a, j = map(json.dumps, (*r.split('/'), at, p))
    d = (api('graphql', json.dumps({'query': 'query{repository(owner:%s,name:%s){%s object(expression:%s){... on Commit{history(path:%s,first:60){nodes{oid committedDate parents(first:1){nodes{oid}} file(path:%s){oid}}}}}}}' % (o, m, who or 'id', a, j, j)}).encode()).get('data') or {}).get('repository') or {}
    n = ((d.pop('object', None) or {}).get('history') or {}).get('nodes') or []
    return d, [(c['oid'], (c.get('file') or {}).get('oid'), c['committedDate']) for c in n], (n[-1]['parents']['nodes'] or [{}])[0].get('oid') if n and len(n) < 60 else None
def history(r, p, want=()):   # who the repository is, and all versions of the file, the newest first; follows the folder where it moved
    d, v, up = versions(r, 'HEAD', p, WHO)
    if not v: return
    for _ in range(3):
        if not want or not up or all(h in [x[1] for x in v] for h in want): break
        t = api(f'repos/{r}/git/trees/{up}?recursive=1').get('tree', []); q2 = [x['path'] for x in t if x['path'].endswith('SKILL.md') and x['path'] != p and folder(x['path']).lower() == folder(p).lower()]
        if not q2: break
        p = min(q2, key=len); _, w, up = versions(r, up, p); v += w
    d['versions'] = v; return d
def like(a, b):      # text likeness as agent-skills-updater counts it for SKILL.md
    if not a or not b: return 0
    return 0.9 * difflib.SequenceMatcher(None, a.decode('utf-8', 'replace').splitlines(), b.decode('utf-8', 'replace').splitlines(), autojunk=False).ratio()
LINK = re.compile(rb'https?://github\.com/([\w.-]+)/([\w.-]+)'); NOT = {'orgs', 'settings', 'features', 'topics', 'sponsors', 'marketplace', 'apps', 'about', 'login', 'notifications', 'users'}
def links(b): return list(dict.fromkeys(f'{o.decode()}/{r.decode().removesuffix(".git").rstrip(".")}'.lower() for o, r in LINK.findall(b or b'') if o.decode() not in NOT))
def look(r, name, hs, md, info):
    t = skills(r); p = [x for x in t if x[1] in hs] or [x for x in t if folder(x[0]).lower() == name.lower()] or (t if len(t) == 1 else [])
    if not p: return
    p = min(p, key=lambda x: (x[1] not in hs, len(x[0])))[0]; d = history(r, p, hs)
    if not d: return
    v = [x[1] for x in d['versions']]; head = raw(r, 'HEAD', p)
    old = d['createdAt'] < '2026-11-27' and raw(r, 'HEAD@%7B30.days.ago%7D', p) is not None
    return {**info, 'repo': d['nameWithOwner'], 'path': p, 'stars': d['stargazerCount'], 'created': d['createdAt'][:10], 'fork': d['isFork'], 'parent': ((d.get('parent') or {}).get('nameWithOwner') or '').lower(), 'org': d['owner'].get('isVerified'),
            'proved': [h in v for h in hs], 'at': [v.index(h) if h in v else None for h in hs], 'first': [min((x[2] for x in d['versions'] if x[1] == h), default=None) for h in hs], 'old': old, 'like': [round(like(m, head), 2) for m in md]}
def sample():
    if os.path.exists(f'sample{SEED}.json'): return json.load(open(f'sample{SEED}.json'))   # the draw follows the catalogue's front page, so it is kept
    random.seed(SEED); P = json.load(open('s.json')); random.shuffle(P); W = []; seen = {}
    for r, n, i, a in P:
        if seen.get(r, 0) < 1: seen[r] = 1; W.append((r, n))
        if len(W) == 30: break
    S = [(r, n, next((p for p, h in t if folder(p).lower() == n), None), 'popular') for (r, n), t in zip(W, ex.map(lambda w: skills(w[0]), W))]; S = [x for x in S if x[2]]
    C = ['github/awesome-copilot', 'ComposioHQ/awesome-claude-skills', 'davila7/claude-code-templates', 'openai/plugins', 'wshobson/agents', 'prat011/awesome-llm-skills', 'anthropics/skills', 'openai/skills', 'K-Dense-AI/scientific-agent-skills', 'sickn33/antigravity-awesome-skills']
    for r, t in zip(C, ex.map(skills, C)): S += [(r, folder(p), p, 'collection') for p, h in random.sample(t, min(3, len(t))) if folder(p)]
    return S
def one(x, cat, gh):
    r, name, p, kind = x; d = history(r, p); v = [(c, h) for c, h, _ in d['versions'] if h] if d else []
    if not v: return
    u = [v[0]] + [y for y in v if y[1] != v[0][1]][:9][-1:]; hs = [h for _, h in u]; md = [raw(r, c, p) for c, _ in u]; b = p[:-8]
    text = b'\n'.join(raw(r, 'HEAD', f) or b'' for f, _ in tree(r) if f.startswith(b) and re.search(r'(\.(md|markdown|txt|json|ya?ml|toml)|LICEN[CS]E|NOTICE)$', f, re.I)) if b.count('/') and len([1 for f, _ in tree(r) if f.startswith(b)]) < 40 else md[0]
    L = links(text); fm = (md[0] or b'').split(b'\n---')[0]; c = {}
    for k, y in enumerate(cat):
        if y['name'].lower() == name.lower() and y['source'].count('/') == 1: c.setdefault(y['source'].lower(), dict(installs=y['installs'], rank=k, via='catalogue'))
    for k, y in enumerate(gh): c.setdefault(y['full_name'].lower(), dict(installs=0, via='name'))['nrank'] = k
    for y in L: c.setdefault(y, dict(installs=0, via='link'))
    c.setdefault(r.lower(), dict(installs=0, via='home'))
    ok = has(c, hs)
    top = sorted((y for y in c if c[y].get('installs')), key=lambda y: -c[y]['installs'])[:4]    # agent-skills-updater looks at these whether they had the file or not
    return dict(home=r, name=name, path=p, kind=kind, hashes=hs, sha256=[hashlib.sha256(m or b'').hexdigest()[:7] for m in md], links=L, md_links=links(md[0]), fm_links=links(fm), asked=len(c), yes=sum(ok.values()), top4=top,
                found=[y for y in ex.map(lambda y: look(y, name, hs, md, dict(c[y], key=y)), [y for y in c if ok[y] or y in top]) if y])
if __name__ == '__main__':
    t0 = time.time(); os.makedirs('cache', exist_ok=True)
    def cached(f, u, k, h={}):
        f = 'cache/' + re.sub(r'\W', '_', f)
        if not os.path.exists(f):
            try: s = json.loads(get(u, h=h))[k]
            except Exception as e: print('no answer:', f, str(e)[:50], flush=True); return []
            json.dump(s, open(f, 'w'))
        return json.load(open(f))
    if not os.path.exists('official.json'): json.dump(sorted({o.lower() for o in re.findall(r'\{\\"owner\\":\\"([^"\\]+)\\",\\"repos', get('https://www.skills.sh/official').decode())}), open('official.json', 'w'))
    with ThreadPoolExecutor(32) as ex, ThreadPoolExecutor(16) as run:
        S = sample(); F = []; t1 = time.time(); k = 0; print(len(S), 'skills', flush=True)
        for x in S:   # the catalogue: at most 25 a minute; GitHub's search: 30 a minute with a login
            if not os.path.exists('cache/' + re.sub(r'\W', '_', 'cat-' + x[1])): time.sleep(max(0, 2.6 * k - (time.time() - t1))); k += 1
            a = cached('cat-' + x[1], f'https://skills.sh/api/search?q={q(x[1])}&limit=100', 'skills')
            b = cached('gh-' + x[1], f'https://api.github.com/search/repositories?q={q(x[1])}+in:name&sort=stars&per_page=30', 'items', A)
            F.append(run.submit(one, x, a, [dict(full_name=y['full_name']) for y in b]))
        R = [y for y in (f.result() for f in F) if y]
    json.dump(R, open(f'ways{SEED}.json', 'w'), indent=1); print(len(R), 'skills;', sum(len(x['found']) for x in R), 'candidates; refusals', len(bad), bad[:5], f'{time.time() - t0:.0f} s')
