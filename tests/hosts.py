"""A stand-in for GitHub, GitLab, Codeberg and skills.sh, with a clock of its own.

Answers from real git repositories, in the form in which the hosts were seen to answer (docs/research.md). The
scripts reach it because the tests replace their one constant "https://" by the address of this server.
"""
import base64, copy, datetime, gzip, http.server, json, os, re, shutil, socket, socketserver, stat, subprocess, threading, time, urllib.parse

DAY = 86400
BEHIND = 'http://hosts.invalid/'   # an address that nobody finds but World.proxy


def git(where, *args, data=None, env=None):
    # Named outright: where safe.bareRepository is "explicit", as in the terminal of the Claude app, git does not find it by itself.
    bare = ['--git-dir=.'] if os.path.exists(os.path.join(where, 'HEAD')) else []
    r = subprocess.run(['git', '-C', str(where), *bare, '-c', 'core.autocrlf=false', *args], input=data, capture_output=True,
                       env={**os.environ, **(env or {})})
    if r.returncode:
        raise RuntimeError(f'git {args}: {r.stderr.decode(errors="replace")}')
    return r.stdout


def iso(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


class Repo:
    """files: {name: text or bytes}; ('link', target), ('run', text) and ('module', hash) are the special ones."""

    def __init__(self, world, host, name, number, age, stars, parent=None):
        self.world, self.host, self.name, self.id, self.stars, self.parent = world, host, name, number, stars, parent
        self.mute = False   # GitHub does not say when its branch was made
        self.sha256 = False   # it keeps its files under SHA-256: git's questions get 200 and nothing
        self.main, self.since = 'main', 0   # the main branch, and since which entry of the log it has been that
        self.others, self.sides = [], {}   # the pushes to branches that are not the main one now: (when, commit, branch); and what each has: (files, commit)
        self.shown = None   # so many files GitHub names of a whole repository that has too many
        self.created, self.files, self.log = world.now() - age * DAY, {}, []   # log: that of HEAD. GitHub answers by it, so of the time before a switch it tells what the former main branch had
        self.dir = world.root / f'{len(os.listdir(world.root))}.git'
        subprocess.run(['git', 'init', '-q', '--bare', '-b', 'main', str(self.dir)], check=True)
        git(self.dir, 'config', 'uploadpack.allowAnySHA1InWant', 'true')
        git(self.dir, 'config', 'core.protectNTFS', 'false')
        git(self.dir, 'config', 'core.protectHFS', 'false')   # on a Mac git would leave such a name out, without a word

    def push(self, files, ago=0, new=False, dated=None, to=None):
        """A commit on the main branch with these changes (None takes a file away), pushed so many days ago by the host's clock.
        dated: the commit says another day; anybody can write one there. to: on another branch, which begins at what the main one has now."""
        was, head = self.sides.get(to) or (self.files, self.head if self.log else None)
        now = {k: v for k, v in {**({} if new else was), **files}.items() if v is not None}
        rows = []
        for name, v in now.items():
            mode, v = {'link': '120000', 'run': '100755', 'module': '160000'}[v[0]] if isinstance(v, tuple) else '100644', v[1] if isinstance(v, tuple) else v
            if mode != '160000':
                v = git(self.dir, 'hash-object', '-w', '--stdin', data=v if isinstance(v, bytes) else v.encode()).decode().strip()
            rows.append(f'{mode} {v}\t{name}\0')
        index = {'GIT_INDEX_FILE': str(self.dir / 'index.new')}
        (self.dir / 'index.new').unlink(missing_ok=True)
        git(self.dir, 'update-index', '-z', '--index-info', data=''.join(rows).encode(), env=index)
        tree = git(self.dir, 'write-tree', env=index).decode().strip()
        t = f'{int(self.world.now() - (ago if dated is None else dated) * DAY)} +0000'
        who = {f'GIT_{a}_{b}': v for a in ('AUTHOR', 'COMMITTER') for b, v in (('NAME', 'x'), ('EMAIL', 'x@x'), ('DATE', t))}
        parent = ['-p', head] if head and not new else []
        commit = git(self.dir, 'commit-tree', tree, *parent, '-m', 'change', env=who).decode().strip()
        git(self.dir, 'update-ref', f'refs/heads/{to or self.main}', commit)
        if to:
            self.sides[to] = now, commit
            self.others.append((self.world.now() - ago * DAY, commit, to))
        else:
            self.files = now
            self.log.append((self.world.now() - ago * DAY, commit))
        return commit

    def new_branch(self, files):
        """The main branch is made anew, under the same name, and its log with it."""
        self.push(files, new=True)
        self.log = self.log[-1:]

    def switch(self, to):
        """Another branch is the main one from now on."""
        self.others += [(t, c, self.main) for t, c in self.log[self.since:]]
        self.main, (self.files, commit) = to, self.sides[to]
        git(self.dir, 'symbolic-ref', 'HEAD', f'refs/heads/{to}')
        self.log.append((self.world.now(), commit))
        self.since = len(self.log)

    def rename(self, name):
        """The main branch has another name from now on: for the lists of pushes it is a new one."""
        git(self.dir, 'update-ref', f'refs/heads/{name}', self.head)
        self.sides[name] = self.files, self.head
        self.others.append((self.world.now(), self.head, name))
        self.switch(name)

    @property
    def pushes(self):
        """To all branches, the oldest first: (when, commit, branch)"""
        return sorted([*self.others, *((t, c, self.main) for t, c in self.log[self.since:])], key=lambda p: p[0])

    @property
    def head(self):
        return self.log[-1][1]

    def resolve(self, ref):
        m = re.fullmatch(r'HEAD@\{(\d+)\.(days|minutes)\.ago\}(.*)', ref)
        if m:
            if self.host == 'gitlab.com' or not self.log:   # what a test has broken off may still ask while the next one makes its repositories
                return None
            then = [c for t, c in self.log if t <= self.world.now() - int(m[1]) * (DAY if m[2] == 'days' else 60)] or [self.log[0][1]]
            ref = then[-1] + m[3]
        try:
            return git(self.dir, 'rev-parse', '--verify', '-q', ref + '^{commit}').decode().strip()
        except RuntimeError:
            return ref if re.fullmatch('[0-9a-f]{40}', ref) and self.has(ref) else None

    def has(self, hash):
        return subprocess.run(['git', '-C', str(self.dir), 'cat-file', '-e', hash], capture_output=True).returncode == 0

    def tree(self, ref, folder):
        """[(mode, type, hash, name)] of everything under the folder, or None"""
        commit = self.resolve(ref)
        if not commit:
            return None
        try:
            out = git(self.dir, 'ls-tree', '-r', '-t', '-z', commit + (f':{folder}' if folder else ''))
        except RuntimeError:
            return None
        rows = [re.fullmatch(r'(\d+) (\w+) (\w+)\t(.*)', r, re.S).groups() for r in out.decode().split('\0') if r]
        return rows or None

    def changes(self, ref, path):
        commit = self.resolve(ref)
        return commit and [tuple(r.split()) for r in git(self.dir, 'log', '--format=%H %cI', commit, *(['--', path] if path else [])).decode().splitlines()]

    def file(self, ref, path):
        try:
            return git(self.dir, 'cat-file', 'blob', f'{self.resolve(ref)}:{path}')
        except RuntimeError:
            return None


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def server_bind(self):   # Python's own also asks for the full name of this machine: half a minute on GitHub's newest macOS
        socketserver.TCPServer.server_bind(self)
        self.server_name, self.server_port = self.server_address[:2]


class World:
    def __init__(self, root):
        self.root = root
        root.mkdir(parents=True)
        self.shift, self.faults = 0, []   # faults: questions at which the stand-in itself has failed
        self.fresh()
        world = self

        class Handler(http.server.BaseHTTPRequestHandler):
            protocol_version = 'HTTP/1.1'

            def do_GET(self):
                world.answer(self)
            do_POST = do_HEAD = do_GET

            def date_time_string(self, timestamp=None):
                return super().date_time_string(world.now())

            def log_message(self, *args):
                pass
        self.server = Server(('127.0.0.1', 0), Handler)
        self.server.handle_error = lambda *a: None   # a client that was killed
        self.web = f'http://127.0.0.1:{self.server.server_address[1]}/'
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def proxy(self, login=None):
        """A proxy, and the only one who knows where BEHIND is: there it finds these hosts. login: "user:password", without which it refuses. Has address, without
        the login, through, what was asked by way of it, and shutdown()"""
        world = self

        class Through(self.server.RequestHandlerClass):
            def do_GET(self):
                if login and self.headers.get('Proxy-Authorization') != 'Basic ' + base64.b64encode(login.encode()).decode():
                    self.close_connection = True
                    self.send_error(407)
                    return
                p.through.append(self.path)
                self.path = self.path.replace(BEHIND, '/', 1).replace(world.web, '/', 1)
                world.answer(self)
            do_POST = do_HEAD = do_GET
        p = Server(('127.0.0.1', 0), Through)
        p.handle_error = lambda *a: None
        p.address, p.through = f'127.0.0.1:{p.server_address[1]}', []
        threading.Thread(target=p.serve_forever, daemon=True).start()
        return p

    def fresh(self):
        """Forgets all repositories; the clock goes on."""
        self.names, self.ids, self.catalogue, self.asked = {}, {}, [], []
        self.left, self.down, self.tired, self.compact, self.slow, self.hook, self.instead = 60, set(), set(), False, 0, None, None
        self.packed = []   # what was sent compressed

    def keep(self, where):
        """The repositories as they are, copied into this folder, and the clock: what take_back gives again."""
        repos = list({id(r): r for r in [*self.names.values(), *self.ids.values()]}.values())
        for r in repos:
            shutil.copytree(r.dir, where / r.dir.name)
        where_is = lambda d: {k: repos.index(r) for k, r in d.items()}
        fields = [{k: v for k, v in r.__dict__.items() if k != 'world'} for r in repos]
        return where, self.shift, copy.deepcopy((fields, where_is(self.names), where_is(self.ids), self.catalogue))

    def take_back(self, kept):
        where, self.shift, state = kept
        fields, names, ids, self.catalogue = copy.deepcopy(state)
        repos = []
        for of_one in fields:
            r = Repo.__new__(Repo)
            r.__dict__.update(of_one, world=self, dir=self.root / f'{len(os.listdir(self.root))}.git')
            shutil.copytree(where / of_one['dir'].name, r.dir)
            repos.append(r)
        self.names, self.ids = ({k: repos[i] for k, i in d.items()} for d in (names, ids))

    def now(self):
        return time.time() + self.shift

    def later(self, days):
        self.shift += days * DAY

    def repo(self, name, files=None, age=100, host='github.com', id=None, stars=5, parent=None):
        number = id or 1000 + len(os.listdir(self.root))
        r = Repo(self, host, name, number, age, stars, parent)
        self.names[host, name.lower()] = self.ids[host, number] = r
        if files is not None:
            r.push(files, ago=age)
        return r

    def rename(self, repo, name):   # the old name goes on leading to it until a stranger takes it
        repo.name = name
        self.names[repo.host, name.lower()] = repo

    def delete(self, repo):
        self.names = {k: v for k, v in self.names.items() if v is not repo}
        self.ids = {k: v for k, v in self.ids.items() if v is not repo}

    def clone(self, *args, ago=0):
        """git clone, so many days ago by the clock of the hosts, and from their own address: git writes that down, and the program holds it against what they say."""
        subprocess.run(['git', 'clone', '-q', *args], check=True, env={**os.environ, 'GIT_COMMITTER_DATE': f'{int(self.now() - ago * DAY)} +0000'})
        journal = os.path.join(args[-1], '.git', 'logs', 'HEAD')
        with open(journal, 'rb') as f:
            text = f.read()
        with open(journal, 'wb') as f:
            f.write(text.replace(self.web.encode(), b'https://'))

    def downloads(self):
        """What was taken of the files themselves since the last call of asked.clear()"""
        return [a for a in self.asked if re.search(r'raw|git-upload-pack fetch|/archive', a) and not a.endswith(' HEAD')]

    # ---- answers ----
    def answer(self, h):
        body = h.rfile.read(int(h.headers.get('Content-Length') or 0))
        if h.headers.get('Transfer-Encoding') == 'chunked':
            while size := int(h.rfile.readline(), 16):
                body += h.rfile.read(size)
                h.rfile.readline()
        if h.headers.get('Content-Encoding') == 'gzip':
            body = gzip.decompress(body)
        path, _, query = h.path.lstrip('/').partition('?')
        q = {k: v[0] for k, v in urllib.parse.parse_qs(query).items()}
        host, _, path = path.partition('/')
        self.asked.append(f'{host}/{urllib.parse.unquote(path)}{"?" + query if query else ""}'
                          + (' fetch' if b'command=fetch' in body else '') + (' HEAD' if h.command == 'HEAD' else ''))
        code, data, more, other = 404, b'Not Found', {}, None
        try:
            if self.hook:
                self.hook(self.asked[-1])
            other = self.instead and self.instead(self.asked[-1])   # (code, body) or (code, body, headers), 'half': the connection breaks off, or 'silent': no answer at all
            if other == 'silent':
                h.close_connection = True
                try:
                    h.connection.shutdown(socket.SHUT_RDWR)
                except OSError:   # the client has gone already
                    pass
                return
            if other and other != 'half':
                code, data, *rest = other
                more = rest[0] if rest else {}
            elif host in self.down:
                code, data = 503, b'down'
            else:
                r = self.route(host, path, q, body, h)
                if r is not None:
                    code, data, *rest = r
                    more = rest[0] if rest else {}
        except Exception as e:   # a fault of the stand-in must be seen
            code, data = 500, repr(e).encode()
            self.faults.append(f'hosts.py: {self.asked[-1]} {e!r}')
            print('hosts.py:', self.asked[-1], repr(e))   # whatever reads no faults
        # Compressed for whoever asks for it. Of a file whose headers alone are asked for, GitHub then tells the compressed size and a weak ETag.
        if code == 200 and data and 'gzip' in (h.headers.get('Accept-Encoding') or '') and 'Content-Encoding' not in more:
            data, more = gzip.compress(data), {**more, 'Content-Encoding': 'gzip', **({'ETag': 'W/' + more['ETag']} if 'ETag' in more else {})}
            self.packed.append(self.asked[-1])
        try:
            h.send_response(code)
            for k, v in more.items():
                h.send_header(k, v)
            h.send_header('Content-Length', str(len(data)))
            h.end_headers()
            if other == 'half':
                h.wfile.write(data[:len(data) // 2])
                h.close_connection = True
            elif h.command != 'HEAD':
                h.wfile.write(data)
        except OSError:
            pass

    def json(self, host, v):
        text = json.dumps(v, ensure_ascii=False, indent=2 if host == 'api.github.com' and not self.compact else None,
                          separators=None if host == 'api.github.com' and not self.compact else (',', ':'))
        if host != 'api.github.com':   # Rails and Go escape these
            text = text.replace('&', '\\u0026').replace('<', '\\u003c').replace('>', '\\u003e')
        return 200, text.encode(), {'Content-Type': 'application/json; charset=utf-8'}

    def route(self, host, path, q, body, h):
        un = urllib.parse.unquote
        m = re.fullmatch(r'(.+?)\.git/(git-upload-pack|info/refs)', path)
        if m:
            repo = self.names.get((host, m[1].lower()))
            if not repo or host in self.tired and h.command == 'POST':   # after too many questions, seen on GitHub
                return 401, b'Repository not found.', {'WWW-Authenticate': 'Basic realm="x"'}
            if repo.sha256:
                if m[2] == 'git-upload-pack':
                    return 200, b'', {'Content-Type': 'application/x-git-upload-pack-result'}
                advert = b'001e# service=git-upload-pack\n0000000eversion 2\n0013ls-refs=unborn\n0012server-option\n0019object-format=sha256\n0000'
                return 200, advert, {'Content-Type': 'application/x-git-upload-pack-advertisement'}
            v2 = {**os.environ, 'GIT_PROTOCOL': h.headers.get('Git-Protocol') or ''}
            refs = m[2] == 'info/refs'
            out = subprocess.run(['git', 'upload-pack', '--stateless-rpc', *(['--advertise-refs'] if refs else []), str(repo.dir)],
                                 input=body, capture_output=True, env=v2).stdout
            if refs:
                out = (b'' if v2['GIT_PROTOCOL'] == 'version=2' else b'001e# service=git-upload-pack\n0000') + out
            kind = 'advertisement' if refs else 'result'
            return 200, out, {'Content-Type': f'application/x-git-upload-pack-{kind}'}
        if host == 'skills.sh':
            return self.json(host, {'query': q['q'], 'skills': [dict(id=f'{s}/{n}', skillId=n, name=n, installs=i, source=s)
                                                              for n, s, i in self.catalogue if q['q'].lower() in n.lower()]})
        if host == 'api.github.com':
            return self.github(path, q, un)
        if host == 'raw.githubusercontent.com':
            m = re.fullmatch(r'([^/]+/[^/]+)/([^/]+)/(.+)', path)
            return self.raw(host='github.com', name=m[1], ref=un(m[2]), file=un(m[3]))
        if host == 'github.com':
            m = re.fullmatch(r'([^/]+/[^/]+)/commits/([^/]+?)(?:/(.+))?\.atom', path)
            repo = m and self.names.get((host, m[1].lower()))
            commits = repo and repo.changes(un(m[2]), un(m[3] or ''))
            if not commits or repo is None:   # of a folder that never was, 404; of one that is gone, its changes
                return None
            if repo.name.lower() != m[1].lower():
                return 301, b'', {'Location': f'{self.web}github.com/{repo.name}/{path[len(m[1]) + 1:]}'}
            entries = ''.join(f'<entry><id>tag:github.com,2008:Grit::Commit/{c}</id>\n<updated>{t.replace("+00:00", "Z")}</updated></entry>\n' for c, t in commits[:20])
            feed = f'<?xml version="1.0" encoding="UTF-8"?>\n<feed xmlns="http://www.w3.org/2005/Atom">\n<updated>2000-01-01T00:00:00Z</updated>\n{entries}</feed>\n'
            return 200, feed.encode(), {'Content-Type': 'application/atom+xml; charset=utf-8'}
        if host == 'gitlab.com':
            m = re.fullmatch(r'(.+)/-/raw/([^/]+)/(.+)', path)
            return self.raw(host, m[1], un(m[2]), un(m[3])) if m else self.gitlab(path, q, un)
        if host == 'codeberg.org':
            m = re.fullmatch(r'([^/]+/[^/]+)/raw/commit/([^/]+)/(.+)', path)
            return self.raw(host, m[1], un(m[2]), un(m[3])) if m else self.codeberg(path, q, un)

    def raw(self, host, name, ref, file):
        repo = self.names.get((host, name.lower()))
        data = repo and repo.file(ref, file)
        if data is None:
            return (404, b'<!DOCTYPE html><title>Not Found</title>', {'Content-Type': 'text/html; charset=utf-8'}) if host == 'gitlab.com' else None
        return 200, data, {'ETag': f'"{git(repo.dir, "hash-object", "--stdin", data=data).decode().strip()}"', 'Content-Type': 'text/plain; charset=utf-8'}

    def github(self, path, q, un):
        if path == 'search/repositories':
            word = q['q'].split(' ')[0].lower()
            asked = [w[5:] for w in q['q'].lower().split(' ') if w.startswith('repo:')]
            return self.json('api.github.com', {'items': [dict(id=r.id, full_name=r.name, owner={'id': 1}, stargazers_count=r.stars, created_at=iso(r.created), fork=bool(r.parent))
                                                          for r in self.ids.values() if r.host == 'github.com' and (r.name.lower() in asked if asked else word in r.name.split('/')[1].lower())]})
        if self.left <= 0:
            return 403, b'{"message": "API rate limit exceeded"}', {'x-ratelimit-reset': str(int(self.now()) + 1800), 'x-ratelimit-remaining': '0'}
        self.left -= 1
        m = re.fullmatch(r'(?:repositories/(\d+)|repos/([^/]+/[^/]+))(?:/(.*))?', path)
        repo = self.ids.get(('github.com', int(m[1]))) if m[1] else self.names.get(('github.com', m[2].lower()))
        if not repo:
            return None
        if m[2] and repo.name.lower() != m[2].lower():
            return 301, b'', {'Location': f'{self.web}api.github.com/repositories/{repo.id}' + (f'/{m[3]}' if m[3] else '')
                              + ('?' + urllib.parse.urlencode(q) if q else '')}
        rest = m[3] or ''
        if not rest:
            return self.json('api.github.com', dict(id=repo.id, full_name=repo.name, owner=dict(id=7, login='x'), created_at=iso(repo.created),
                                                    default_branch=repo.main, fork=bool(repo.parent), stargazers_count=repo.stars,
                                                    parent=repo.parent and dict(id=repo.parent.id, full_name=repo.parent.name, owner=dict(id=8, login='y'), stargazers_count=repo.parent.stars,
                                                                                created_at=iso(repo.parent.created), fork=bool(repo.parent.parent))))
        if rest.startswith('git/trees/'):
            ref, _, folder = un(rest[10:]).partition(':')
            rows = repo.tree(ref, folder)
            if rows is None:
                return None
            cut = not folder and repo.shown is not None
            return self.json('api.github.com', dict(sha=ref, tree=[dict(path=p, mode=m, type=t, sha=s, url='https://x/y') for m, t, s, p in rows[:repo.shown if cut else None]], truncated=cut))
        if rest == 'activity':
            # The branches that a fork was made with are not named.
            return self.json('api.github.com', [] if repo.parent or repo.mute else [dict(id=1, before='0' * 40, after=c, ref=q['ref'], timestamp=iso(t), activity_type=q['activity_type'],
                                                     actor=dict(id=2, login='x')) for t, c, b in repo.pushes if q['ref'] == f'refs/heads/{b}'][:1])
        if rest == 'commits':
            commits = repo.changes(q['sha'], q['path'])
            n, k = int(q['per_page']), int(q.get('page', 1)) - 1
            return commits is not None and self.json('api.github.com', [
                dict(sha=c, commit=dict(author=dict(name='x', date='2001-01-01T00:00:00Z'), committer=dict(name='x', date=t.replace('+00:00', 'Z')), message='a "b" {c}, [d]\n\\',
                                        tree=dict(sha='0' * 40, url='u')), comments_url='u', author=None, parents=[dict(sha='1' * 40, url='u', html_url='h')]) for c, t in commits[k * n:k * n + n]]) or None

    def gitlab(self, path, q, un):
        if path == 'api/v4/projects':
            return self.json('gitlab.com', [dict(id=r.id, path_with_namespace=r.name, namespace=dict(id=3, name='x'), star_count=r.stars, created_at=iso(r.created))
                                            for r in self.ids.values() if r.host == 'gitlab.com' and q['search'].lower() in r.name.lower()])
        m = re.fullmatch(r'api/v4/projects/([^/]+)(?:/(.*))?', path)
        if not m:
            return None
        key = un(m[1])
        repo = self.ids.get(('gitlab.com', int(key))) if key.isdigit() else self.names.get(('gitlab.com', key.lower()))
        if not repo:
            return None
        rest = m[2] or ''
        if not rest:
            return self.json('gitlab.com', dict(id=repo.id, description='x "y"', path_with_namespace=repo.name, created_at=iso(repo.created), namespace=dict(id=3)))
        if rest == 'events':   # of all branches, the newest first; its own days are whole ones
            events = [e for t, c, b in repo.pushes if iso(t)[:10] < q.get('before', '9') for e in ((t, c, b), (t - 60, '3' * 40, 'other'))]
            n, k = int(q['per_page']), int(q['page']) - 1
            return self.json('gitlab.com', [] if repo.stars == 0 else [
                dict(id=1, project_id=repo.id, action_name='pushed to', target_type=None, author=dict(id=3, username='x'), created_at=iso(t).replace('Z', '.123Z'),
                     push_data=dict(commit_count=1, action='pushed', ref_type='branch', commit_from='1' * 40, commit_to=c, ref=b, commit_title='x {"')) for t, c, b in events[::-1][k * n:k * n + n]])
        if rest == 'repository/tree':
            rows = repo.tree(q['ref'], q.get('path', ''))
            if rows is None:
                return None
            n, k = int(q['per_page']), int(q['page']) - 1
            top = q.get('path', '') + '/' if q.get('path') else ''
            return self.json('gitlab.com', [dict(id=s, name=p.split('/')[-1], type=t, path=top + p, mode=m) for m, t, s, p in rows[::-1]][k * n:k * n + n])   # in no order that one may count on
        if rest == 'repository/commits':
            commits = repo.changes(q['ref_name'], q['path'])
            n, k = int(q['per_page']), int(q['page']) - 1
            return commits is not None and self.json('gitlab.com', [dict(id=c, short_id=c[:8], title='x {"', parent_ids=['1' * 40], committed_date=t.replace('+00:00', '.000+00:00')) for c, t in commits[k * n:k * n + n]]) or None
        m = re.fullmatch(r'repository/files/([^/]+)', rest)
        data = m and repo.file(q['ref'], un(m[1]))
        return data is not None and data is not False and m and (200, b'', {'x-gitlab-blob-id': git(repo.dir, 'hash-object', '--stdin', data=data).decode().strip(),
                                                                            'x-gitlab-commit-id': '2' * 40}) or None

    def codeberg(self, path, q, un):
        m = re.fullmatch(r'api/v1/repos/([^/]+/[^/]+)(?:/(.*))?', path)
        repo = m and self.names.get(('codeberg.org', m[1].lower()))
        if not repo:
            return None
        rest = m[2] or ''
        if not rest:
            return self.json('codeberg.org', dict(id=repo.id, owner=dict(id=2, full_name='X'), full_name=repo.name, fork=bool(repo.parent), created_at=iso(repo.created),
                                                  parent=repo.parent and dict(id=repo.parent.id, owner=dict(id=3, full_name='Y'), full_name=repo.parent.name, fork=False, stars_count=1,
                                                                              created_at=iso(repo.parent.created))))
        if rest.startswith('git/trees/'):
            if '/' in rest[10:]:   # a folder below the first level is found only with its slashes escaped
                return 404, b'404 page not found\n', {'Content-Type': 'text/plain; charset=utf-8'}
            ref, _, folder = un(rest[10:]).partition(':')
            rows = repo.tree(ref, folder)
            if rows is None:
                return 400, json.dumps({'message': f'sha not found [{un(rest[10:])}]'}).encode(), {'Content-Type': 'application/json;charset=utf-8'}
            return self.json('codeberg.org', dict(sha=ref, tree=[dict(path=p, mode=m, type=t, size=1, sha=s, url='u') for m, t, s, p in rows], truncated=False))
        if rest == 'commits':
            commits = repo.changes(q['sha'], q.get('path', ''))
            if commits == [] and q.get('path'):
                return 404, b'{"message":"FileCommitsCount","errors":[]}', {'Content-Type': 'application/json;charset=utf-8'}
            n, k = int(q['limit']), int(q.get('page', 1)) - 1
            return commits is not None and self.json('codeberg.org', [
                dict(url='u', sha=c, html_url='h', commit=dict(url='u', author=dict(name='x', date='2001-01-01T00:00:00Z'), committer=dict(name='x', date=t), tree=dict(sha='0' * 40, url='u')),
                     author=dict(html_url='x'), parents=[dict(url='u', sha='1' * 40)]) for c, t in commits[k * n:k * n + n]]) or None


def wipe(folder):   # git makes its objects read-only, and Windows does not delete such files
    def again(f, path, _):
        os.chmod(os.path.dirname(path), stat.S_IRWXU)   # elsewhere it is the folder that has to be writable
        os.chmod(path, stat.S_IRWXU)
        f(path)
    if os.path.exists(folder):
        shutil.rmtree(folder, onerror=again)
