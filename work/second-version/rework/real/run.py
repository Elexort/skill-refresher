"""`add NAME` of the real script on the 202 real cases, and what it costs in requests.

    gh auth token | python -X utf8 run.py CASES ANSWERS RESULTS [AT_ONCE [WORD…]]     (in WSL the token goes through the same pipe)

Between the script and the hosts stands a pass-through: it keeps every answer in the folder ANSWERS, so that the second script costs no
new requests, and adds the login for api.github.com only. The token is read from the standard input and is written nowhere.
At most 1,500 counted requests an hour and 5 a second; the searches at their own pace.
With FRESH=1 nothing kept is used and nobody is held back: for the time it takes. `when` in the results: start, end, what was asked.
"""
import email.utils, hashlib, http.client, http.server, json, os, pathlib, re, shutil, subprocess, sys, threading, time, urllib.parse
from concurrent.futures import ThreadPoolExecutor
TOKEN = sys.stdin.readline().strip(); CASES, ANSWERS, RESULTS = map(pathlib.Path, sys.argv[1:4]); AT_ONCE = int((sys.argv[4:] or ['3'])[0]); WORDS = sys.argv[5:]
CASES, ANSWERS, RESULTS = CASES.resolve(), ANSWERS.resolve(), RESULTS.resolve(); ANSWERS.mkdir(exist_ok=True); sys.argv = ['x']
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[4] / 'tests'))
import test as t
gate, turn, hour, asked, pool, base = threading.Lock(), {}, [], {}, {}, {}
FRESH = os.environ.get('FRESH'); when = {}
PACE = {'counted': .2, 'search': 2.2, 'skills.sh': 2.4}
KEEP = ('date', 'etag', 'content-type', 'x-gitlab-blob-id', 'x-ratelimit-reset', 'x-ratelimit-remaining')

def kind(host, path):
    if host == 'api.github.com': return 'search' if path.startswith('search/') else 'counted'
    if host == 'github.com': return 'atom' if '.atom' in path else 'git'
    return {'raw.githubusercontent.com': 'raw', 'skills.sh': 'skills.sh'}.get(host, 'other hosts')

def send(method, host, path, body, headers):
    for again in (0, 1, 2):
        with gate: free = pool.setdefault(host, []); c = free.pop() if free and not again else None
        c = c or http.client.HTTPSConnection(host, timeout=60)
        try:
            c.request(method, '/' + path, body or None, headers); r = c.getresponse(); data = r.read()
        except Exception:
            c.close()
            if again == 2: raise
            continue
        with gate: pool[host].append(c)
        return r.status, data, {k.lower(): v for k, v in r.getheaders()}

def ask(method, host, path, body, headers):
    k = kind(host, path)
    if k in PACE:
        with gate:
            now = time.time(); hour[:] = [h for h in hour if h > now - 3600]
            at = max(now, turn.get(k, 0)); turn[k] = at + PACE[k]
            if k == 'counted':
                if len(hour) >= 1500: print('1,500 counted requests in an hour: stopping', flush=True); os._exit(3)
                hour.append(now)
        if not FRESH: time.sleep(at - now)
    for _ in range(5):
        h = dict(headers, **({'Authorization': 'Bearer ' + TOKEN} if host == 'api.github.com' else {}))
        code, data, more = send(method, host, path, body, h)
        if code not in (301, 302, 307, 308) or not more.get('location'): break
        u = urllib.parse.urlsplit(urllib.parse.urljoin(f'https://{host}/{path}', more['location'])); host, path = u.netloc, u.path.lstrip('/') + ('?' + u.query if u.query else '')
        if code < 303: method, body = ('HEAD' if method == 'HEAD' else 'GET'), b''
    return code, data, {a: b for a, b in more.items() if a in KEEP}

class Pass(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_GET(self):
        body = self.rfile.read(int(self.headers.get('Content-Length') or 0))
        case, host, path = (self.path.lstrip('/').split('/', 2) + [''])[:3]
        asked[case].append((kind(host, path), f'{host}/{path}'))
        at = 'minutes, ' if '.minutes.ago' in path else ''
        f = ANSWERS / hashlib.sha1(f'{at}{self.command} {host}/{path}\n'.encode() + body).hexdigest()
        t0 = time.time()
        if f.exists() and not FRESH: head, _, data = f.read_bytes().partition(b'\n'); code, more = json.loads(head)
        else:
            headers = {k: self.headers[k] for k in ('User-Agent', 'Git-Protocol', 'Content-Type') if self.headers.get(k)}
            # The script counts from the time of an answer that may have been kept for hours: "so many minutes ago" is moved by as much.
            late = int((time.time() - base.get(case, time.time())) / 60) if at else 0
            there = re.sub(r'(\d+)\.minutes\.ago', lambda m: f'{int(m[1]) + late}.minutes.ago', path)
            try: code, data, more = ask(self.command, host, there, body, headers)
            except Exception as e: code, data, more = 502, repr(e).encode(), {}
            if code in (200, 404, 422, 451, 409) or code == 401 and host != 'api.github.com':
                new = f.with_suffix(f'.{threading.get_ident()}'); new.write_bytes(json.dumps([code, more]).encode() + b'\n' + data); os.replace(new, f)
            else: asked[case].append(('refused', f'{code} {host}/{path}'))
        when.setdefault(case, []).append((t0, time.time(), kind(host, path), path[:150], code))
        if 'q=repo:' in path and more.get('date'): base[case] = email.utils.parsedate_to_datetime(more['date']).timestamp()
        self.send_response_only(code)
        for k, v in more.items(): self.send_header(k, v)
        self.send_header('Content-Length', str(len(data))); self.end_headers()
        if self.command != 'HEAD': self.wfile.write(data)
    do_POST = do_HEAD = do_GET
    def log_message(self, *a): pass

http.server.ThreadingHTTPServer.handle_error = lambda *a: None   # a script closes its connections as it likes
server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Pass); threading.Thread(target=server.serve_forever, daemon=True).start()
done = json.loads(RESULTS.read_text(encoding='utf-8')) if RESULTS.exists() else {}
lock = threading.Lock()

def text(c):   # the file itself, by its hash
    f = ANSWERS / ('text.' + c['hash'])
    if not f.exists():
        code, data, _ = ask('GET', 'api.github.com', f"repos/{c['home']}/git/blobs/{c['hash']}", b'', {'User-Agent': 'x', 'Accept': 'application/vnd.github.raw'})
        assert code == 200, (code, c['name']); f.write_bytes(data)
    return f.read_bytes()

def one(job):
    n, c = job; key = f"{c['name']}|{c['k']}|{c['home']}"
    with lock: h = t.Home()
    asked[f'c{n}'] = log = []; p = t.WORK / f'c{n}' / t.SCRIPT.name; p.parent.mkdir()
    p.write_text(t.patched(web=f'http://127.0.0.1:{server.server_port}/c{n}/'), encoding='utf-8', newline='\n')
    h.put(t.AGENTS, {'SKILL.md': text(c)}, c['name']); t0 = time.time()
    h.do('add', c['name'], script=p)
    s = h.state(c['name']) or {}
    r = dict(repo=s.get('repo'), path=s.get('path'), host=s.get('host'), out=re.sub(r'"?/?[^" ]*home \d+[^"]*"', 'PROGRAM', h.out)[:3000], seconds=round(time.time() - t0, 1),
             when=[(round(a - t0, 2), round(b - t0, 2), *c) for a, b, *c in when.get(f'c{n}', [])] if FRESH else [],
             counts={k: sum(a == k for a, _ in log) for k in ('counted', 'search', 'skills.sh', 'git', 'atom', 'raw', 'other hosts', 'refused')},
             counted=[u for a, u in log if a == 'counted'], refused=[u for a, u in log if a == 'refused'][:5])
    with lock:
        done[key] = r; RESULTS.write_text(json.dumps(done, indent=1), encoding='utf-8')
        own = lambda r: (r or '').split('/')[0].lower(); print(f"{'same' if own(r['repo']) == own(c['expected']) else 'DIFFERS'} {key}: {r['repo']} / {c['expected']} {r['seconds']} s {r['counts']}", flush=True)
    t.wipe(h.dir); t.wipe(p.parent)

J = [(n, c) for n, c in enumerate(json.loads(CASES.read_text(encoding='utf-8'))) if f"{c['name']}|{c['k']}|{c['home']}" not in done and (not WORDS or any(w in c['name'] for w in WORDS))]
try:
    with ThreadPoolExecutor(AT_ONCE) as ex: list(ex.map(one, J))
finally:
    os.chdir(t.HERE); t.wipe(t.WORK)
    if t.WINDOWS: subprocess.run(['reg', 'delete', rf'HKCU\Software\{t.KEY}', '/f'], capture_output=True)
