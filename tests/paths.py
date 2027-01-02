"""Chains of events that can happen to the folder of a skill: each is really run, and after every step it is checked that nothing of the
person's is lost, that the folder holds what it should, that nothing is left behind and that what is said is true.

    python tests/paths.py [WORD ...]     only the chains with one of the words in them, for instance "rewrites"; a whole
                                         chain, "clone: on, edit", is run even if it is not in the list
        --together 4                     so many at once
        --group NAME                     one part: config (an edited file, here), or lies, lies-git, sources, person, author, several, hindered, moved, broken-day, broken-own, broken-person, broken-twice, broken-again, broken-off, broken-moved, silent, refused, cut-off, late, broken-late, far, broken-far, turns, broken-turns, elsewhere, switched, broken-switched, broken-elsewhere, log, log-refused, log-cut-off, of these also NAME-git (in paths_folders.py)
        --these FILE                     the chains of this list, in JSON
        --list                           only name them
        --out FILE                       write down everything seen, as JSON
        --random N [--seed S] [--turns] [--elsewhere]  N chains put together at random; an odd one is run again by its text; with --turns files become folders and back, and git stops with half a file there; with --elsewhere something else works on the folders too
       --compare ONE OTHER              of two such files: where do the systems, or two versions of the script, differ?

For measuring anew which chains there are (sh only, needs bash):
        --every --lines --out FILE       all orders and variants, with the lines of the script that each goes through
        --unique FILE ...                the text for CHAINS below: of chains with the same lines and the same end only the shortest
        --unreached FILE FUNCTION ...    lines of these functions of the script that no chain has come to

A chain is written as "KIND: step, step, ...". The steps are the functions of Case, with a blank for the underscore. What should be in the folder
is worked out here from what README promises (Case.should), not from the script.
"""
import collections, concurrent.futures, json, os, pathlib, re, shutil, signal, subprocess, sys, time, traceback
import test
from test import AGENTS, CLAUDE, ME, WINDOWS, WORK, Home, link, md, world
from hosts import git as at_host, wipe

stumbled, answered = [], world.route   # a fault inside the stand-in must not pass for a host that is silent


def answer(host, path, *rest):
    try:
        return answered(host, path, *rest)
    except Exception as e:
        stumbled.append(f'{host}/{path}: {e!r}')
        raise


world.route = answer

CONFIG = 'config.json'
FIRST = '{\n  "port": 1,\n  "name": "x",\n  "key": "",\n  "mode": "fast"\n}\n'
PAGE = {'plain': 'https://github.com/maker/skills/tree/main/skills/demo', 'clone': 'https://github.com/maker/demo'}
PROBE = '[ -z "$SR_LINES" ] || { exec 19>>"$SR_LINES"; BASH_XTRACEFD=19; PS4=\'+$LINENO \'; set -x; }'   # the script itself takes 3 to 9


BY_LOG = True   # the wait is counted by the site's own log: a version that has lain there for days before the program first saw it waits only for the rest. None: it may come by that count or by the one from the first look


def version(n, config):
    """Every version changes SKILL.md, a tool and a table, takes a file away and brings one. What changes is longer than TELLING in the scripts, or it would not count when they look for the version of a copy; what stays the same is shorter."""
    return {'SKILL.md': md('demo', *'abcdefgh', f'version {n}'), 'tool.sh': ('run', f'echo the tool of version {n}\n'), 'lib/table.txt': f'the table of version {n}\n', f'lib/part{n}.txt': f'only version {n} has this\n', 'data/same.txt': 'same\n', **config}


def plain(v):
    return v[1] if isinstance(v, tuple) else v


def data(v):
    v = plain(v)
    return v if isinstance(v, bytes) else v.encode()


def is_link(p):
    return os.path.islink(p) or os.path.isjunction(p)   # test.link makes a junction on Windows


NOTE = 'WHERE_ARE_MY_OLD_FILES.txt'
ALL_THERE = re.compile(r'all that was (there|in .+)')   # what the note says instead of names if a whole folder was moved, this one or another
WAIT = 2 * 86400 - 3 * 3600


class Place(Home):
    """A home folder with temporary folders of its own, so that whatever is left there is seen."""
    lines = None

    def __init__(self):
        super().__init__()
        self.temp = self.path('tmp')
        self.temp.mkdir()
        self.no_git = False
        self.near = self.away = WORK / f'away{Home.count}'   # where what is the person's is moved to
        self.near.mkdir(exist_ok=True)
        self.far = None

    def to_another_disk(self):
        """In Linux /dev/shm is one; in Windows a path that begins with \\\\?\\ counts as another for [IO.Directory]::Move"""
        if WINDOWS:
            self.far = pathlib.Path('\\\\?\\' + str(self.near))
        elif os.path.isdir('/dev/shm') and os.stat('/dev/shm').st_dev != os.stat(WORK).st_dev:
            self.far = pathlib.Path(f'/dev/shm/{WORK.name}-away{Home.count}')
            self.far.mkdir()
        else:
            raise RuntimeError('there is no second disk here')
        self.away = self.far

    def gone(self):
        for d in {self.dir, self.near, self.far} - {None}:
            if os.path.lexists(d):
                wipe(d)

    def env(self):
        e = super().env()
        e.update(TMPDIR=str(self.temp), TEMP=str(self.temp), TMP=str(self.temp), GIT_CONFIG_GLOBAL=str(self.path('.gitconfig')), GIT_CONFIG_NOSYSTEM='1', SR_AWAY=str(self.away), SR_FAR='1' if self.away == self.far else '')
        if self.lines:
            e.update(SR_LINES=str(self.lines))
        if self.no_git and WINDOWS:
            e['PATH'] = os.pathsep.join(p for p in e['PATH'].split(os.pathsep) if not os.path.exists(os.path.join(p, 'git.exe')))
        elif self.no_git:
            bare = WORK / 'no-git'
            if not bare.exists():
                bare.mkdir()
                for d in reversed(os.environ['PATH'].split(':')):
                    if d.startswith(('/usr', '/bin')) and os.path.isdir(d):
                        for f in os.listdir(d):
                            if not f.startswith('git') and not os.path.lexists(bare / f):   # a link may lead nowhere
                                (bare / f).symlink_to(os.path.join(d, f))
            e['PATH'] = f'{WORK / "bin"}:{bare}'
        return e


def still_true(said, then):
    """Does status say the same, or only more exactly now whose a file is? One of the person's own, whose name the author has brought, or an edit beside a new version: the
    host is asked about it by the next check, and until then it is only said that it is not as in the version."""
    unasked, edited = (rf'In [^|]*? these files are not as {x}: (.*?)\. {y}[^|]*' for x, y in (('in the installed version', 'The next check brings'), ('the author has them, edited or damaged', 'They stay')))
    if said == then or not re.search(unasked, said):
        return said == then
    named = lambda x, t: {(m[0].split(' these files')[0].strip(), f) for m in re.finditer(x, t) for f in m[1].split(', ')}
    if not named(edited, said) <= named(edited, then) or named(unasked, said) | named(edited, said) != named(unasked, then) | named(edited, then):
        return False
    plain = lambda t: [x.strip() for x in re.sub(f'{unasked}|{edited}', '', t).split('|') if x.strip()]
    return plain(said) == plain(then)


def measured():
    """The script writes down its own lines: put into its second line, a comment, so that the numbers stay. bash takes the place of sh."""
    was = test.patched

    def patched(*a, **k):
        rows = was(*a, **k).split('\n')
        assert rows[1].startswith('# '), rows[1]
        rows[1] = PROBE
        return '\n'.join(rows)
    test.patched = patched
    sh = WORK / 'bin/sh'
    if not sh.exists():
        sh.symlink_to(shutil.which('bash'))


def called(args):
    """The name under which a command is judged: `enable --all` is not about one skill, as `enable` is"""
    return args[0] + '-all' * (args[1:] == ('--all',))


class Case:
    cleared, replaced = False, set()   # cleared: the system has cleared the folder for temporary files, and no daily run has come since
    KINDS = {'plain': 'an ordinary folder', 'clone': 'a clone', 'windows clone': 'a clone with Windows line ends', 'short clone': 'a clone of the last commit alone', 'linked clone': 'a clone elsewhere behind a link',
             'loose clone': 'a clone on no branch', 'two plain': 'ordinary folders in two programs, one edited', 'plain and clone': 'an ordinary folder and a clone, both edited',
             'two versions': 'ordinary folders in two programs, one a version behind the other, which has another config; the older is edited', 'middle plain': 'an ordinary folder with a version that has the SKILL.md of the one before'}

    def __init__(self, text):
        self.text = text
        self.kind, _, steps = text.partition(': ')
        self.steps = steps.split(', ')
        self.odd, self.seen = [], []
        self.h = h = Place()
        if Place.lines:
            Place.lines.write_text('')
        self.git_kind = 'clone' in self.kind
        self.under = '' if self.git_kind else 'skills/demo/'
        self.repo_name = 'maker/demo' if self.git_kind else 'maker/skills'
        self.r = world.repo(self.repo_name)
        world.catalogue.append(('demo', self.repo_name, 5))
        self.versions, self.n = [], 0          # [commit, files, when], the newest last; a version taken back goes
        self.all = {}                          # commit: files
        self.author({**version(1, {CONFIG: FIRST})}, ago=90)
        self.turned = None
        self.mine = None                       # what the person wants to have in the config: None, as it came; False: deleted
        self.hand = []                         # everything the person has ever written there
        self.blocked = self.replaces = self.hidden = self.removed = False
        self.repairs, self.knew = [], set()   # the folders that `install` names; those whose version is written down
        self.mending = False   # an update has been broken off, and is not finished yet
        self.forgotten = []
        self.agreed = set()   # the commits of the person's that were there when an address was given
        self.new_main, self.switched = False, set()   # is another branch the main one since the last check? What the next check sees for the first time then: its days count from that check, whatever the log says
        self.noted = {}                        # commit: from when its days are counted
        self.half = {}                         # what an update that was broken off has put there
        self.warned = set()
        self.there_before, self.back = {}, None   # there_before: {commit: when a version that was withdrawn and published again was there for the first time}; back: what `published again` brings
        self.owed, self.told_lost = {}, set()   # owed: {what was in a file of the person's: (the folder, its name)} of what was moved away
        self.seen_away, self.unnoted = set(), set()   # files in the folder for temporary files: seen there already; whose note has gone with the folder
        self.place()
        self.bystanders()

    # ---- what lies there ----
    def place(self):
        h = self.h
        self.copies = {}
        a = h.path(AGENTS, 'demo')
        if self.kind == 'two versions':
            first = self.all[self.r.head]
            self.theirs_ago(50)
            h.put(CLAUDE, first)
            h.put(AGENTS, self.all[self.r.head])
            self.copies.update({h.path(CLAUDE, 'demo'): 'plain', a: 'plain'})
        elif self.kind == 'middle plain':
            first = self.all[self.r.head]
            self.author({**first, 'tool.sh': ('run', 'echo between\n'), 'extra.sh': ('run', 'echo extra\n')}, ago=50)
            h.put(AGENTS, self.all[self.r.head])
            self.copies[a] = 'plain'
            self.author({**version(3, {CONFIG: FIRST}), 'extra.sh': ('run', 'echo extra 3\n')}, ago=20)
        elif self.kind in ('plain', 'two plain'):
            h.put(AGENTS, self.all[self.r.head])
            self.copies[a] = 'plain'
        else:
            where = h.path('src/demo') if self.kind == 'linked clone' else a
            more = {'windows clone': ['-c', 'core.autocrlf=true'], 'short clone': ['--depth', '1']}.get(self.kind, ['-c', 'core.autocrlf=false'])
            world.clone(*more, f'{world.web}github.com/maker/demo.git', str(where))
            self.copies[where] = 'clone'
            self.main = where
            self.git('remote', 'set-url', 'origin', 'https://github.com/maker/demo.git')
            if self.kind == 'linked clone':
                link(a, where)
            if self.kind == 'loose clone':
                self.git('checkout', '-q', '--detach')
        self.main = next(iter(self.copies))
        if self.kind in ('two plain', 'plain and clone'):
            h.put(CLAUDE, self.all[self.r.head])
            self.copies[h.path(CLAUDE, 'demo')] = 'plain'

    def bystanders(self):
        h = self.h
        h.put(AGENTS, {'SKILL.md': md('other', 'not concerned'), 'config.json': 'x'}, name='other')
        h.put(AGENTS, {'loose.txt': 'x'}, name=None)
        h.put('.cursor/skills', {'x.txt': 'x'}, name='empty')
        self.beside = self.outside()

    def outside(self):
        """Everything in the home folder but the copies and the program's own."""
        skip = [str(c) for c in self.copies] + [str(self.h.root), str(self.h.path('.tasks')), str(self.h.path('.tasks-off')), str(self.h.path('.gitconfig')),
                                                str(self.h.path('.config')), str(self.h.path('.local')), str(self.h.path('AppData')), str(self.h.path('.cache'))]
        found = {}
        for top, dirs, files in os.walk(self.h.dir):
            dirs[:] = [d for d in dirs if os.path.join(top, d) not in skip and not is_link(os.path.join(top, d))]
            for f in files:
                p = os.path.join(top, f)
                if p not in skip:
                    found[os.path.relpath(p, self.h.dir).replace(os.sep, '/')] = open(p, 'rb').read() if os.path.exists(p) else os.readlink(p).encode()   # a link that leads nowhere
            if not os.listdir(top):
                found[os.path.relpath(top, self.h.dir).replace(os.sep, '/') + '/'] = b''
        return found

    def git(self, *a, where=None, ok=True):
        t = f'{int(world.now())} +0000'
        # without its maintenance in the background, whose lock would come and go while the folders are compared
        r = subprocess.run(['git', '-C', str(where or self.main), '-c', 'gc.auto=0', '-c', 'maintenance.auto=false', '-c', 'core.fileMode=false', '-c', f'url.{world.web}github.com/.insteadOf=https://github.com/', *a], capture_output=True, text=True, encoding='utf-8',
                           env={**os.environ, 'GIT_AUTHOR_DATE': t, 'GIT_COMMITTER_DATE': t, 'GIT_CONFIG_GLOBAL': os.devnull, 'GIT_EDITOR': 'true', 'GIT_OPTIONAL_LOCKS': '0'})
        if ok and r.returncode:
            raise RuntimeError(f'git {a}: {r.stderr}')
        return r.stdout.strip() if ok else (r.returncode, r.stdout + r.stderr)

    # ---- the author ----
    def author(self, files, ago=0, new=False, dated=None):
        self.n += 1
        was = {} if new else {k: None for k in self.r.files}
        c = self.r.push({**was, **{self.under + k: v for k, v in files.items()}, **({} if self.git_kind else {'README.md': 'x'})}, ago=ago, new=new, dated=dated)
        if new:
            self.forgotten = [*self.all.values()]   # versions that nobody can ask the host for any more
        self.versions.append((c, files, world.now() - ago * 86400))
        self.all[c] = files

    def config(self, change=None):
        """The author's config as it is, with this change."""
        now = {k: v for k, v in self.versions[-1][1].items() if k.startswith(CONFIG) or k == 'settings.json'}
        return now if change is None else change(now)

    def _new(self, config=None, new=False):
        self.author(version(self.n + 1, self.config(config)), new=new)

    def new_version(self):
        self._new()

    def theirs(self):
        n = self.n + 1
        self._new(lambda c: {CONFIG: re.sub('"port": .*', f'"port": {n},', c.get(CONFIG, FIRST))})

    def theirs_ago(self, days):
        n = self.n + 1
        self.author(version(n, self.config(lambda c: {CONFIG: re.sub('"port": .*', f'"port": {n},', c[CONFIG])})), ago=days)

    def part(self):
        """the file of the author's that has the name of the person's own"""
        return {f'lib/part{self.own_n}.txt': self.all[self.versions[-1][0]].get(f'lib/part{self.own_n}.txt', 'the author has one too\n')}

    def part_stays(self):
        self.author({**version(self.n + 1, self.config()), **self.part()})

    def part_changes(self):
        self.author({**version(self.n + 1, self.config()), **{k: f'changed in {self.n + 1}\n' for k in self.part()}})

    def same_as_mine(self):
        self._new(lambda c: {CONFIG: self.edited(c.get(CONFIG, FIRST))})

    def deletes(self):
        self._new(lambda c: {})

    def renames(self):
        self._new(lambda c: {'settings.json': c[CONFIG]})

    def folder_there(self):
        self._new(lambda c: {f'{CONFIG}/inside.txt': 'now a folder\n'})   # `theirs` makes a file of it again

    def config_alone(self):
        c = self.config(lambda c: {CONFIG: re.sub('"port": .*', f'"port": {self.n + 1},', c[CONFIG])})
        self.author({**self.versions[-1][1], **c})

    def undone(self):
        self.back = self.versions[-1][1]
        self.author(self.versions[-2][1])

    def withdrawn(self):
        """main is set back by force to the commit before"""
        self.back = self.versions.pop()
        self.taken_back = getattr(self, 'taken_back', set()) | {self.back[0]}
        c, files, _ = self.versions[-1]
        self.versions[-1] = c, files, world.now()   # it is there anew, and waits anew
        self.noted.pop(c, None)
        self.switched.discard(c)
        self.head_is(c, files)

    def head_is(self, c, files):
        at_host(self.r.dir, 'update-ref', f'refs/heads/{self.r.main}', c)
        self.r.files = {**{self.under + k: v for k, v in files.items()}, **({} if self.git_kind else {'README.md': 'x'})}
        self.r.log.append((world.now(), c))

    def published_again(self):
        """what was withdrawn: the same commit by force, or by a commit more"""
        if isinstance(self.back, tuple):
            c, files, when = self.back
            self.there_before[c] = when
            self.versions.append((c, files, world.now()))
            self.head_is(c, files)
        else:
            self.author(self.back)
            self.there_before[self.versions[-1][0]] = self.versions[-3][2]

    def another_branch(self):
        """Another branch is the main one from now on; it has had a new version for five days"""
        self.n += 1
        files = version(self.n, self.config())
        c = self.r.push({**{k: None for k in self.r.files}, **{self.under + k: v for k, v in files.items()}, **({} if self.git_kind else {'README.md': 'x'})}, ago=5, to=f'side{self.n}')
        self.r.switch(f'side{self.n}')
        self.versions.append((c, files, world.now()))
        self.all[c] = files
        self.new_main = True

    def branch_renamed(self):
        """The main branch has another name from now on, and nothing else is new"""
        self.r.rename(f'name{len(self.r.log)}')
        self.new_main = True

    def branch_anew(self):
        """The main branch is made anew under its name, with a new version; its log begins now"""
        self.n += 1
        files = version(self.n, self.config())
        self.r.new_branch({**{self.under + k: v for k, v in files.items()}, **({} if self.git_kind else {'README.md': 'x'})})
        self.forgotten = [*self.all.values()]
        self.versions.append((self.r.head, files, world.now()))
        self.all[self.r.head] = files

    def old_date(self):
        """a new version, pushed now, whose commit says that it is a month old"""
        self.author(version(self.n + 1, self.config()), dated=30)

    def rewrites(self):
        self._new(new=True)

    def rewrites_all(self):
        """the same, and no file is as it was, so nothing tells which version a copy from before has"""
        n = self.n + 1
        self.author({**version(n, self.config(lambda c: {CONFIG: re.sub('"port": .*', f'"port": {n},', c[CONFIG])})), 'data/same.txt': 'not the same\n'}, new=True)

    def rewrites_theirs(self):
        n = self.n + 1
        self._new(lambda c: {CONFIG: re.sub('"port": .*', f'"port": {n},', c[CONFIG])}, new=True)

    def moves(self):
        """the skill, into another folder of the repository"""
        was, self.under = self.under, 'tools/demo/'
        files = self.versions[-1][1]
        c = self.r.push({**{was + k: None for k in files}, **{self.under + k: v for k, v in files.items()}})
        self.versions.append((c, files, world.now()))
        self.all[c] = files

    def repository_renamed(self):
        world.rename(self.r, 'maker/new-name')

    # ---- the person ----
    def own_file(self):
        """a new one, named like a file that the next version brings"""
        self.own_n = self.n + 1
        p = self.main / f'lib/part{self.own_n}.txt'
        p.write_bytes(b'my own part')
        self.hand.append(b'my own part')

    def own_file_gone(self):
        for p in (self.main / 'lib').iterdir():
            if p.read_bytes() == b'my own part':
                p.unlink()

    def blank(self):
        """what a sudden power-off leaves"""
        (self.main / CONFIG).write_bytes(b'')

    def zeros(self):
        (self.main / CONFIG).write_bytes(bytes(40))

    def as_theirs(self):
        """writes just what the author's newest version has"""
        self.write(lambda t: plain(self.versions[-1][1][CONFIG]))

    def edited(self, text, word='mine'):
        return re.sub('"key": .*', f'"key": "{word}",', plain(text))

    def write(self, f):
        for c in self.copies if self.kind == 'plain and clone' else [self.main]:
            p = c / CONFIG
            was = p.read_bytes() if p.is_file() else data(self.config().get(CONFIG, FIRST))
            now = f(was.decode()).encode()
            p.write_bytes(now)
            self.hand.append(now)
        self.mine = now

    def edit(self):
        self.write(self.edited)

    def edit_more(self):
        self.write(lambda t: self.edited(t, 'mine too'))

    def edit_skill(self):
        p = self.main / 'SKILL.md'
        now = p.read_bytes() + b'a line of mine\n'
        p.write_bytes(now)
        self.hand.append(now)

    def rewrite_skill(self):
        p = self.main / 'SKILL.md'
        now = md('demo', 'all my own', 'words').encode()
        p.write_bytes(now)
        self.hand.append(now)

    def edit_inside(self):
        """the author's file in the folder of `folder there`"""
        p = self.main / CONFIG / 'inside.txt'
        if not p.is_file():
            return self.note('(there is no such folder)')
        now = p.read_bytes() + b'a line of mine in it\n'
        p.write_bytes(now)
        self.hand.append(now)

    def own_inside(self):
        """a file of their own there"""
        if not (self.main / CONFIG).is_dir():
            return self.note('(there is no such folder)')
        self.hand.append(b'my own, in a folder of the author\'s\n')
        (self.main / CONFIG / 'mine.txt').write_bytes(self.hand[-1])

    def delete(self):
        (self.main / CONFIG).unlink()
        self.mine = False

    def line_ends(self):
        self.write(lambda t: t.replace('\r\n', '\n').replace('\n', '\r\n'))

    def no_run_bit(self):
        (self.main / 'tool.sh').chmod(0o644)

    def take_back(self):
        base = self.base(self.main)
        if self.copies[self.main] == 'clone':
            self.show_again()
            self.git('checkout', '-q', 'HEAD', '--', CONFIG)
        else:
            if CONFIG in self.all[base]:   # else theirs has been moved away, and there is nothing to take back
                (self.main / CONFIG).write_bytes(data(self.all[base][CONFIG]))
        self.mine = None
        self.hand = []

    def stage(self):
        self.git('add', '-A', CONFIG)
        self.removed = not (self.main / CONFIG).exists()

    def commit(self):
        self.git(*ME, 'commit', '-q', '-a', '-m', 'mine')

    def commit_elsewhere(self):
        """on a branch of their own, and back"""
        self.git('checkout', '-q', '-b', 'own')
        self.commit()
        self.git('checkout', '-q', 'main')
        self.mine = None

    def push(self):
        """to a repository of their own"""
        for b in self.git('for-each-ref', '--format=%(refname:short)', 'refs/heads').splitlines():
            self.git('update-ref', f'refs/remotes/fork/{b}', f'refs/heads/{b}')

    def stash(self):
        self.git(*ME, 'stash', '-q')
        self.mine = None

    def pop(self):
        self.git('stash', 'pop', '-q', ok=False)
        self.mine = (self.main / CONFIG).read_bytes()

    def show_again(self):
        self.git('update-index', '--no-skip-worktree', CONFIG, ok=False)
        self.git('update-index', '--no-assume-unchanged', CONFIG, ok=False)
        self.hidden = False

    def hide(self):
        self.hidden = True
        self.git('update-index', '--skip-worktree', CONFIG)

    def assume(self):
        self.hidden = True
        self.git('update-index', '--assume-unchanged', CONFIG)

    def pull(self):
        self.said_by_git = self.git('pull', '-q', '--ff-only', 'origin', 'main', ok=False)

    def pull_with_stash(self):
        self.git(*ME, 'stash', '-q')
        self.git('pull', '-q', '--ff-only', 'origin', 'main', ok=False)
        self.git('stash', 'pop', '-q', ok=False)
        self.mine = (self.main / CONFIG).read_bytes()
        self.hand.append(self.mine)

    def fetch(self):
        self.git('fetch', '-q', 'origin')

    def merge(self):
        """takes the author's changes in with a commit of the merge"""
        self.git('fetch', '-q', f'{world.web}github.com/maker/demo.git', '+main:refs/remotes/origin/main')
        self.git(*ME, 'merge', '-q', '-m', 'merged', 'origin/main', ok=False)

    def merge_halfway(self):
        """a merge with a conflict, not finished"""
        (self.main / CONFIG).write_text((self.main / CONFIG).read_text().replace('"port": 1', '"port": 77'))
        self.commit()
        self.merge()
        self.mine = (self.main / CONFIG).read_bytes()
        self.hand.append(self.mine)
        self.warned |= {'MERGE_HEAD'}
        self.blocked = True

    def copy_there(self):
        """into another program"""
        d = self.h.path(CLAUDE, 'demo')
        d.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(self.main, d)
        self.copies[d] = self.copies[self.main]
        self.beside = self.outside()

    def lose_folder(self):
        wipe(self.main)
        self.person_took_the_note()
        self.mine, self.hand = None, []

    def days_pass(self):
        """the program is not on, or the computer is off"""
        world.later(5)

    def one_day(self):
        world.later(1)

    def half_a_day(self):
        world.later(.5)

    def look(self):
        """the daily start, now"""
        self.program(daily=0, name='day')

    # ---- the program ----
    def program(self, *args, daily=None, name=None, ask=True):
        before = {c: self.tree(c) for c in self.copies}
        at = {c: self.base(c) for c in self.copies}
        old = {c: self.had(c, at[c]) for c in self.copies}
        away = {c: self.own_commits(c) for c in self.copies}
        if daily is not None and not self.h.state():
            world.later(daily)
            return   # it is not on: nothing is started
        unsent = {c for c in self.copies if away[c][1] or self.unsent(c)}
        self.agreed |= {k for c in self.copies for k in away[c][0]} if daily is None and args[0] == 'install' else set()
        world.asked.clear()
        dirs = {f for _, f in self.dirs(self.h.state())}
        self.knew = {c for c in self.copies if os.path.normcase(os.path.realpath(c)) in dirs}
        named = {'universal': AGENTS, 'claude-code': CLAUDE}
        self.repairs = [self.h.path(named[x], 'demo') for x in args[2:] if x in named] if args[:1] == ('install',) and daily is None else []
        if daily is not None:
            self.replaces = False
            self.h.daily(daily)
        else:
            self.h.do(*args)
        said, code, asked, raw = self.clean(self.h.out), self.h.code, world.downloads(), self.h.out
        self.replaced = set()   # clones that have been moved away whole, an ordinary folder is in their place
        for c, kind in self.copies.items():
            if kind == 'clone' and c.exists() and not (c / '.git').exists():
                self.copies[c] = 'plain'
                self.replaced.add(c)
                if not (self.replaces and away[c][0]):
                    self.note(f'{name or called(args)}: a clone of the very repository has become an ordinary folder')
                elif c in unsent:
                    self.note(f'{name or called(args)}: a clone has been moved away although there is work in it that is not pushed')
            elif kind == 'clone' and self.replaces and away[c][0] and c not in unsent and self.base(c) != at[c]:
                self.note(f'{name or called(args)}: a clone with commits of the person\'s own has stayed one, though `install` was to put the skill there')
        after = {c: self.tree(c) for c in self.copies}
        if ask:
            self.h.do('status')
        status = self.clean(self.h.out) if ask else 'a new version waits'
        self.judge(name or called(args), before, at, old, away, asked, after, said, code, status)
        self.moved(name or called(args), {c: self.at_home(c, before[c], after[c]) for c in self.copies}, raw, self.h.out if ask else None, daily is None)
        self.mending = self.mending and 'not finished' in status

    def _on(self, *args):
        self.turned = args
        self.replaces = args[0] == 'install'
        self.program(*args)

    def on(self):
        self._on('enable', PAGE['clone' if self.git_kind else 'plain']) if not self.git_kind else self._on('enable', 'demo')

    def on_by_name(self):
        self._on('enable', 'demo')

    def on_by_address(self):
        self._on('enable', PAGE['clone' if self.git_kind else 'plain'])

    def on_by_all(self):
        self._on('enable', '--all')

    def install(self):
        self._on('install', PAGE['clone' if self.git_kind else 'plain'], 'universal')

    def again(self):
        self.replaces = self.turned[0] == 'install'
        self.program(*self.turned)

    def install_shared(self):
        self._on('install', PAGE['plain'], 'universal')

    def off(self):
        self.program('disable', 'demo')

    def uninstall(self):
        self.program('uninstall')

    def day(self):
        self.program(daily=1, name='day')

    def wait(self):
        self.program(daily=2.1, name='wait')

    def comes(self):
        self.program(daily=1, name='day', ask=False)   # what it says on that day is seen where "day" is a step of its own
        self.wait()

    def day_without_network(self):
        world.down = {'github.com', 'api.github.com', 'raw.githubusercontent.com'}
        self.program(daily=2.1, name='day without network')
        world.down = set()

    def wait_without_git(self):
        self.h.no_git = True
        self.program(daily=2.1, name='wait without git')
        self.h.no_git = False

    def wait_without_answer_to_git(self):
        world.instead = lambda asked: (503, b'down') if asked.endswith(' fetch') else None
        self.blocked = True
        self.program(daily=2.1, name='wait')
        self.blocked, world.instead = False, None

    def wait_broken_off_halfway(self):
        """The same while git writes the config, or the file in the folder that it has become: half of it is there"""
        self.wait_broken_off(next(k for k in self.versions[-1][1] if k.startswith(CONFIG)))

    def wait_broken_off(self, at=None):
        """The power goes when some of the files are in place."""
        new, old, trees = self.versions[-1][1], self.tree(self.main), {c: self.tree(c) for c in self.copies}
        if self.copies[self.main] == 'clone':
            self.killed_in_git(at)
        else:   # before SKILL.md, the last of the files
            import paths_folders
            world.later(2.1)
            self.h.edit(day='2000-01-01')
            if not paths_folders.kill(self.h, ['run', 'demo'], file=self.main / (at or 'SKILL.md'))[1]:
                self.note('(the program was not killed: it had ended)')
        self.mending = True
        self.moved('wait broken off', {c: self.at_home(c, trees[c], self.tree(c)) for c in self.copies}, '', None, False, broken=True)
        if all(word == 'ok' for word, _ in self.dirs(self.h.state())):
            self.note('(the update was not under way)')
        self.half = {k: v for k, v in self.tree(self.main).items() if v != old.get(k) and k in new and v in (data(new[k]), at == k and data(new[k])[:len(data(new[k])) // 2])}
        if not self.half:
            self.note('(nothing of the update was there yet)')

    def killed_in_git(self, at=None):
        """git comes to the tool, the last of the files, and stops at a filter; then the program is killed with all that it has started. at: to this file, and half of it is written"""
        here, attributes, persons = WORK / f'here{Home.count}', self.main / '.git/info/attributes', WORK / f'gitconfig{Home.count}'
        persons.write_text(f'[filter "stop"]\n\tsmudge = "sh -c \'touch {here.as_posix()}; sleep 20\'"\n', newline='\n')   # one of the clone's own the program does not start
        attributes.parent.mkdir(exist_ok=True)
        attributes.write_text(f'{at or "tool.sh"} filter=stop\n')
        world.later(2.1)
        self.h.edit(day='2000-01-01')
        p = subprocess.Popen(self.h.cmd('run', 'demo'), env={**self.h.env(), 'GIT_CONFIG_GLOBAL': str(persons)}, cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, **({} if WINDOWS else {'start_new_session': True}))
        while not here.exists() and p.poll() is None:
            time.sleep(.1)
        if p.poll() is not None:
            self.note('(the program was not killed: it had ended)')
        elif WINDOWS:
            subprocess.run(['taskkill', '/F', '/T', '/PID', str(p.pid)], capture_output=True)
        else:
            os.killpg(p.pid, signal.SIGKILL)
        p.wait()
        time.sleep(.5)
        persons.unlink()
        if at and here.exists():   # git asks the filter first and opens the file then
            text = data(self.versions[-1][1][at])
            (self.main / at).parent.mkdir(exist_ok=True)
            (self.main / at).write_bytes(text[:len(text) // 2])
        attributes.unlink()
        (self.main / '.git/index.lock').unlink(missing_ok=True)
        wipe(self.h.temp)
        self.h.temp.mkdir()

    def lock_left(self):
        """git was killed: its lock stays"""
        (self.main / '.git/index.lock').write_text('')
        self.warned.add('index.lock')

    def lock_deleted(self):
        (self.main / '.git/index.lock').unlink()

    def wait_while_in_use(self):
        """another program holds SKILL.md open (Windows), or the folder may not be written into"""
        self.blocked = True
        if WINDOWS:
            with open(self.main / 'SKILL.md'):
                self.program(daily=2.1, name='wait')
        else:
            self.main.chmod(0o555)
            self.program(daily=2.1, name='wait')
            self.main.chmod(0o755)
        self.blocked = False

    # ---- what there is ----
    def tree(self, c):
        found = {}
        for top, dirs, files in os.walk(c):
            if '.git' in dirs:
                dirs.remove('.git')
            for f in files:
                p = os.path.join(top, f)
                if f != NOTE or top != str(c):   # the note is looked at by itself
                    found[os.path.relpath(p, c).replace(os.sep, '/')] = open(p, 'rb').read()
            if not dirs and not files and top != str(c):
                found[os.path.relpath(top, c).replace(os.sep, '/') + '/'] = b''
        return found

    def base(self, c):
        """The version that a copy has: a clone by its HEAD; another folder by its tool, which nobody edits, of several with this tool the one whose config lies there, else the one the program says"""
        if self.copies.get(c) == 'clone':
            at = [k for k in self.all if c.exists() and not self.git('merge-base', '--is-ancestor', k, 'HEAD', where=c, ok=False)[0]]
            return at[-1] if at else None
        tool = c / 'tool.sh'
        if not tool.exists():
            return None
        same = [k for k, v in self.all.items() if data(v['tool.sh']) == tool.read_bytes()]
        if len(same) > 1:
            lies = (c / CONFIG).read_bytes() if (c / CONFIG).is_file() else None
            fits = [k for k in same if CONFIG in self.all[k] and data(self.all[k][CONFIG]) == lies]
            said = (self.h.state() or {}).get('version_at')
            same = fits or [k for k in same if k == said] or same
        return same[-1] if same else None

    def had(self, c, at):
        """What the folder held before the person changed anything: the version's files, in a clone with what they have committed"""
        files = {k: data(v) for k, v in self.all[at].items()} if at else {}
        if at and self.copies[c] == 'clone':
            for k in CONFIG, 'SKILL.md':
                r = subprocess.run(['git', '-C', str(c), 'show', f'HEAD:{k}'], capture_output=True)
                files.pop(k, None)
                if not r.returncode and not r.stdout.startswith(b'tree '):
                    files[k] = r.stdout
        return files

    def number(self, commit):
        return list(self.all).index(commit) + 1 if commit in self.all else commit

    def clean(self, t):
        home = str(self.h.dir)
        for a in (home, home.replace('\\', '/'), home.replace("'", "'\\''").replace('\\', '/') if WINDOWS else home.replace("'", "'\\''")):
            t = t.replace(a, '~')
        for a in {self.h.away, self.h.near}:   # what comes after the skill's name there is another each time
            t = re.sub(re.escape(str(a)) + r'([\\/][\w.-]*?)?-\d{4}-\d\d-\d\d[^\s\\/]*', r'AWAY\1', t).replace(str(a), 'AWAY')
        for c in self.all:
            t = t.replace(c, f'<{self.number(c)}>')
        t = re.sub(r'\d{4}-\d\d-\d\d( \d\d:\d\d)?', 'DATE', t)
        t = re.sub(r'(?m)^To see how it goes:.*\n?|^(In a new terminal window|This program is installed now).*\n?|^skill-refresher \d.*\n?|^ *the last update: .*\n?', '', t)
        if WINDOWS:
            t = re.sub(r'~[^:;\n]*', lambda m: m[0].replace('\\', '/'), t)
        return re.sub(r'\s*\n\s*', ' | ', t.strip())

    # ---- what should be ----
    def edits(self, c, before, files):
        """What the person has changed of these files: {name: bytes, or None if deleted}"""
        same = (lambda a, b: a.replace(b'\r\n', b'\n') == b.replace(b'\r\n', b'\n')) if self.kind == 'windows clone' else (lambda a, b: a == b)
        return {k: before.get(k) for k, v in files.items() if k not in before and k == CONFIG or k in before and not same(before[k], v) and before[k] != self.half.get(k)}

    def should(self, c, before, old, to, away):
        """What README and the developer's word promise for a copy with this in it when the version `to` is put there: (tree, None), or (None, why not).
        old: what the folder held before the person changed anything; away: what own_commits says of it."""
        new = {k: data(v) for k, v in self.all[to].items()}
        edits = self.edits(c, before, old)
        if self.blocked and (WINDOWS or self.copies[c] == 'clone') or (c / '.git/index.lock').exists():
            return None, 'something else keeps it from being written'
        if self.copies[c] == 'plain':
            if c in self.replaced:
                return new, None
            if before.get('SKILL.md') in self.hand and b'all my own' in before['SKILL.md']:
                # Hardly a line is left, so it counts as another skill: only `install` takes its place, and then the whole folder is moved away.
                return (new, None) if self.replaces else (None, 'it counts as another skill')
            if to is None:
                return dict(before), None
            before = {k: v for k, v in before.items() if not k.startswith('.skill-refresher/')}   # prepared for an update that was broken off
            blank = lambda v: v is not None and not v.strip(b'\0')
            whole = self.repairs and c in self.repairs
            first = c not in self.knew   # the version that lies there is only known by its text: what the author ever had is the author's
            gone = [x for x in self.forgotten if first]
            ever = lambda k, v: any(data(x[k]) == v for x in self.all.values() if k in x)
            unknown = first and not any(data(x['SKILL.md']) == before.get('SKILL.md') for x in self.all.values() if x not in gone)   # its SKILL.md is that of no version, so the author's files come and the person's are moved away
            want = {}
            for k, v in new.items():
                b = before.get(k)
                if b is None or blank(b) and not blank(v) or b == self.half.get(k) or unknown or whole or (first or self.mending) and ever(k, b):
                    want[k] = v
                elif k not in old:
                    want[k] = b      # a file of the person's own under a name that the author brings for the first time: from now on an edited one
                else:
                    want[k] = b if b != old[k] and v == old[k] else v
            stay = {k: v for k, v in before.items() if k not in new and k not in self.half and (k not in old or unknown or v.replace(b'\r\n', b'\n') != old[k] and not ((first or self.mending) and ever(k, v)) or gone and not any(k in x for x in self.all.values() if x not in gone))}   # nothing is lost with other line ends; which version it was is not known: an older file of the author's stays and is named
            in_the_way = lambda k: any(n.startswith(k + '/') or k.startswith(n + '/') for n in new)   # a file where a folder comes, or a folder where a file comes
            return {**want, **{k: v for k, v in stay.items() if not in_the_way(k)}}, None
        ends = (lambda v: v and v.replace(b'\r\n', b'\n')) if self.kind == 'windows clone' else (lambda v: v)
        edits = {k: v for k, v in edits.items() if v is not None or self.removed or ends(new.get(k)) == ends(old.get(k))}   # git brings a deleted file back if the author has changed it, but not one taken out with `git add`
        for k, v in list(edits.items()):
            if self.mending and v is not None and ends(new.get(k)) != ends(old.get(k)):   # nobody can tell git's half of the work from an edit: moved away
                del edits[k]
            elif ends(new.get(k)) != ends(old.get(k)) and (ends(v) != ends(new.get(k)) or v is not None and any(n.startswith(k + '/') for n in new)):
                return None, 'the author has changed the same file'
        if self.hidden and new.get(CONFIG) != old.get(CONFIG):
            return None, 'git would not tell of an edit'
        own, alone = away
        if alone or set(own) - self.agreed:
            return None, 'there is a commit that ' + ('is not pushed' if alone else 'the source does not have, and `install` has not been told to replace it')
        if any(k not in old and before.get(k) not in (None, new[k]) and before[k] != self.half.get(k) and not (self.mending and k.startswith(CONFIG + '/')) for k in new):
            return None, 'a new file of the person\'s is in the way'
        under = lambda k, files: any(k.startswith(f'{n}/') for n in files)
        if not self.mending and any(k not in old and under(k, new) for k in before):
            return None, 'a file of the person\'s own lies in a folder that is to become a file'
        stay = {k: v for k, v in before.items() if k not in old and k not in new and k not in self.half and not (self.mending and under(k, {**old, **new}))}   # after a break the clone goes back to the version before first: where that has a file, a folder gives way
        return {**{k: v for k, v in new.items() if k not in edits}, **{k: v for k, v in edits.items() if v is not None}, **stay}, None

    def has_commit(self, c, k):
        return self.copies[c] == 'clone' and self.git('cat-file', '-e', k, where=c, ok=False)[0] == 0

    def own_commits(self, c):
        """The commits that the clone stands on and the author has never had: (which, is one of them pushed nowhere)"""
        if self.copies[c] != 'clone' or not c.exists():
            return [], False
        known = [k for k in self.all if self.has_commit(c, k)]
        own = self.git('rev-list', 'HEAD', '--not', *known, where=c).split()
        return own, bool(own) and bool(self.git('rev-list', '-n', '1', 'HEAD', '--not', '--remotes', '--tags', *known, where=c))

    def unsent(self, c):
        """Is there in the clone what no remote branch has: a change, a stash, a branch"""
        if self.copies[c] != 'clone' or not (c / '.git').exists():
            return False
        ask = lambda *a: self.git(*a, where=c, ok=False)[1].strip()
        return any(not x.startswith('??') for x in ask('status', '--porcelain').splitlines()) or bool(ask('stash', 'list')) or bool(ask('rev-list', '-n', '1', 'HEAD', '--branches', '--not', '--remotes', *[k for k in self.all if self.has_commit(c, k)]))

    # ---- what was moved away ----
    @staticmethod
    def note_in(folder):
        """[(names, where they are now)] of the note that lies in this folder"""
        f, found, names = pathlib.Path(folder) / NOTE, [], ''
        for line in f.read_text(encoding='utf-8-sig').splitlines() if f.is_file() else ():
            at = re.match(r'is now in (.+)', line)
            if at:
                found.append((names, pathlib.Path(at[1].strip().removeprefix('\\\\?\\'))))
            else:
                names = re.sub(r"^\d{4}-\d\d-\d\d \d\d:\d\d(, on .*? \((Windows|macOS|Linux)\))?: ?", "", line)
        return found

    def noted_away(self, folders):
        """The same of all these folders, and of those that they lead to: a folder that was moved away has taken its own note along"""
        found, look, seen = [], list(folders), set()
        while look:
            d = look.pop()
            if d not in seen:
                seen.add(d)
                rows = self.note_in(d)
                found += [(d, *r) for r in rows]
                look += [r[1] for r in rows]
        return found

    @staticmethod
    def files_in(where):
        """{name from there: what is in it}, git's own left out, the notes too"""
        return {p.relative_to(where).as_posix(): p.read_bytes() for p in sorted(pathlib.Path(where).rglob('*')) if p.is_file() and p.name != NOTE and '.git' not in p.relative_to(where).parts} if os.path.isdir(where) else {}

    def in_away(self):
        """{file: what is in it} of all that lies in the folder for temporary files"""
        return {self.h.near / k: v for k, v in self.files_in(self.h.near).items()} | ({self.h.far / k: v for k, v in self.files_in(self.h.far).items()} if self.h.far and not WINDOWS else {})

    @staticmethod
    def one_by_one(names):
        """The files and folders that an entry names, or None if it speaks of a skill's folder as a whole"""
        return None if ALL_THERE.fullmatch(names.strip()) else [x.strip().rstrip('/\\').replace('\\', '/') for x in names.split(', ') if x.strip()]

    def is_named(self, file, notes):
        """Does a note say where this file is? It names the file or a folder that it was in, or the whole folder"""
        for _, names, where in notes:
            if file.is_relative_to(where):
                k, names = file.relative_to(where).as_posix(), self.one_by_one(names)
                if names is None or any(k == x or k.startswith(x + '/') for x in names):
                    return True
        return False

    def is_theirs(self, k, v):
        """Has an author ever had this file so? Line ends do not count"""
        same = lambda v: v.replace(b'\r\n', b'\n')
        return any(same(data(x[k])) == same(v) for x in self.all.values() if k in x)

    def at_home(self, c, b, a):
        """What was in the folder, is not the author's, and is not there any more: {name: what was in it}"""
        return {k: v for k, v in b.items() if (not k.startswith('.skill-refresher/') or v in self.hand) and a.get(k) != v and v not in a.values() and v.strip(b'\0') and self.half.get(k) != v and not self.is_theirs(k, v) and not self.kept(c, v)}

    def moved(self, name, gone, raw, status, asked_for, broken=False, told=True):
        """Nothing of the person's is lost: what is not in its folder any more ({folder: {name: what was in it}}) lies whole in the folder for temporary files, a note in the skill's folder says where, and so do the answer and `status`.
        broken: the start was killed, so the note may not be there yet. told: is the skill on, so that `status` can tell?"""
        there = self.in_away()
        notes = self.noted_away(gone)
        here = self.all_here()
        for v in [v for v in self.owed if v in here]:   # it is back in a folder, and from now on looked for there
            del self.owed[v]
        rows = [(c, k, v, True) for c, files in gone.items() for k, v in files.items()] + [(c, k, v, False) for v, (c, k) in self.owed.items()]
        for c, k, v, now in rows:   # what was moved before has to be there still
            at = [p for p, x in there.items() if x == v and not (now and p in self.seen_away)]   # a copy from an earlier time does not help
            self.owed[v] = c, k
            if not at and self.put_aside(c, v):
                continue   # one skill is still giving way to another; what stays there for good is looked for elsewhere
            if not at:
                if v not in self.told_lost:
                    self.note(f'{name}: LOST what the person had in {k} of {self.clean(str(c))}')
                self.told_lost.add(v)
                del self.owed[v]
            elif not broken and c.exists() and (now or not set(at) & self.unnoted) and not any(self.is_named(p, self.noted_away([c]) if now and not self.after_break else notes) for p in at):
                self.note(f'{name}: {k} was moved away, and the note does not say so')
        if broken:
            return
        nowhere = {p for p in there if not self.is_named(p, notes)} - self.unnoted
        for p in list(nowhere):   # a folder that has gone for good can have no note: then the answer says it
            if not all(c.exists() for c in gone) and not any(p.is_relative_to(where) for _, _, where in notes) and any(str(d) in raw for d in p.parents if d not in (self.h.near, self.h.far) and d.is_relative_to(self.h.near)):
                nowhere.discard(p)
                self.unnoted.add(p)
        if nowhere:
            self.note(f'{name}: lies in the folder for temporary files, and nobody says so: {sorted(self.clean(str(p)) for p in nowhere)[:4]}')
            self.unnoted |= nowhere
        new = set(there) - self.seen_away
        for d in gone:
            last = [where for _, where in self.note_in(d) if where.exists()][-1:]
            for names, where in self.note_in(d):
                if not where.exists() and not (asked_for and self.cleared):   # the daily run takes such an entry out
                    self.note(f'{name}: the note names what is not there: {names}')
                elif where.exists() and (bad := [x for x in self.one_by_one(names) or () if not (where / x).exists()]):
                    self.note(f'{name}: the note names what is not there: {bad}')
                if where.exists() and self.one_by_one(names) is not None:   # a whole folder may be moved without looking into it
                    needless = [p.relative_to(where).as_posix() for p in new if p.is_relative_to(where)]
                    needless = [k for k in needless if (d in self.knew and self.is_theirs(k, there[where / k])) or (d / k).is_file() and (d / k).read_bytes() == there[where / k]]
                    with_it = {k.rpartition('/')[0] for k in self.one_by_one(names) if k not in needless}   # a folder in the place of a file goes as one, with what a person has in it
                    needless = [k for k in needless if not (k.rpartition('/')[0] in with_it and '.' in k.rpartition('/')[0].rpartition('/')[2])]
                    if needless:
                        self.note(f'{name}: was moved away without need: {needless}')
                if asked_for and any(p.is_relative_to(where) for p in new) and str(where) not in raw.replace('\\\\?\\', ''):
                    self.note(f'{name}: the answer does not say where to what was there has been moved')
                if (told and status is not None and where.exists() and self.h.state() and str(where) not in status.replace('\\\\?\\', '')
                        and not (where not in last and 'What was moved before that: ' in status)):   # of several it tells the last one, and where the others stand
                    self.note(f'{name}: `status` does not say where the files are that were moved')
            if (d / NOTE).is_file() and not self.note_in(d):
                self.note(f'{name}: there is a note, and it names nothing')
        self.seen_away, self.cleared = set(there), self.cleared and asked_for
        for root in {self.h.near, self.h.far} - {None}:
            for d in root.iterdir():
                if not any(x.is_file() for x in d.rglob('*')):
                    self.note(f'{name}: an empty folder is left in the folder for temporary files')
                    wipe(d)

    after_break = mending = False

    @staticmethod
    def dirs(state):
        """[(what is to be done with it, a folder)] of the state, by both its forms: "dir WORD FOLDER", and "dir WORD WITH FOLDER" since it knows of moving"""
        rows = [re.match(r'(\S+) (?:\S+ (?=/|[A-Za-z]:[\\/]))?(.+)', x).groups() for x in (state or {}).get('dir', [])]
        return [(word, os.path.normcase(os.path.realpath(f))) for word, f in rows]

    def all_here(self):
        return {v for c in self.copies for v in self.tree(c).values()}

    def put_aside(self, c, v):
        return False

    def person_took_the_note(self):
        """The person has deleted or replaced a folder: whatever its note spoke of, nobody has to tell any more"""
        notes = self.noted_away(self.folders())
        self.unnoted |= {p for p in self.in_away() if not self.is_named(p, notes)}

    def folders(self):
        return list(self.copies)

    def since(self, v):
        """When was this version pushed? If it has only been moved, counted from the first of the same files in a row"""
        i = self.versions.index(v)
        while i and self.versions[i - 1][1] == v[1]:
            i -= 1
        return self.versions[i][2]

    def ripe(self, name):
        """The versions whose time has come, so that they have to be put in: counted from when the program first saw each, less the whole days that it had lain there by then (BY_LOG); if it is being turned on, from the push"""
        now = world.now()
        for c in set(self.noted) - {v[0] for v in self.versions} if not world.down else ():
            del self.noted[c]   # withdrawn, and a check has seen that
            self.switched.discard(c)
        fresh = {v[0] for v in self.versions if v[0] not in self.noted}
        if self.new_main and self.knew and not world.down:
            self.switched |= fresh
        self.new_main = self.new_main and world.down
        for v in self.versions if not world.down else ():
            self.noted.setdefault(v[0], self.since(v) if name in ('enable', 'enable-all', 'install') and not self.knew else now if v[0] in self.switched else now - (now - self.since(v)) // 86400 * 86400 if BY_LOG else now)
        return [v for v in self.versions if v[0] in self.noted and now - self.noted[v[0]] >= WAIT]

    def may_come(self, ripe):
        """The commits of the versions that need not wait any more, by either count"""
        return {v[0] for v in ripe} | {v[0] for v in self.versions if BY_LOG is None and world.now() - self.there_before.get(v[0], v[2]) >= WAIT or world.now() - self.since(v) >= WAIT and not (self.knew and v[0] in self.switched)}

    def note(self, what):
        if what not in self.odd:
            self.odd.append(what)

    def same_tree(self, a, b):
        if self.kind == 'windows clone' or self.kind == 'plain and clone' and WINDOWS:
            a, b = ({k: v.replace(b'\r\n', b'\n') for k, v in x.items()} for x in (a, b))
        return a == b

    def judge(self, name, before, at, old, away, asked, after, said, code, status):
        now = self.h.state()
        row = dict(step=name, at=getattr(self, 'at', 0), said=said, code=code, status=status, copies=[])
        fine = re.search('up to date;|not all its files are as in the latest version', status)   # nothing is waited for; which files are another matter
        ripe = self.ripe(name)
        for c in self.copies:
            b, a, was = before[c], after[c], at[c]
            is_at = self.base(c)
            files = self.had(c, is_at)
            edits = self.edits(c, a, files)
            extra = sorted(k for k in a if k not in files)
            row['copies'].append(dict(kind=self.copies[c], version=self.number(is_at), before=self.number(was), config='gone' if CONFIG not in a else 'mine' if a[CONFIG] in self.hand else 'as it came' if CONFIG not in edits and is_at and a[CONFIG] == data(self.all[is_at].get(CONFIG, b'')) else 'other',
                                      edits=sorted(edits), extra=extra, changed=a != b, missing=[k for k in files if k not in a and k != CONFIG], half=sorted(k for k, v in self.half.items() if a.get(k) == v)))
            if self.copies[c] == 'clone':
                row['git'] = self.git('status', '-sb', '--porcelain', where=c, ok=False)[1].strip().split('\n')
                for x in ('index.lock', 'HEAD.lock', 'MERGE_HEAD'):
                    if (c / '.git' / x).exists() and x not in self.warned:
                        self.note(f'{x} is left in the clone')
                if c.exists() and self.git('for-each-ref', 'refs/skill-refresher', where=c, ok=False)[1].strip() and 'not finished' not in status and status != 'a new version waits':
                    self.note(f'{name}: a ref of the program\'s own is left in the clone')
            gone = [k for k in files if k not in a and k != CONFIG]
            if gone and c.exists() and is_at and not any((c / '.git' / x).exists() for x in ('MERGE_HEAD', 'index.lock')):
                self.note(f'{name}: {gone} of the version is not there' + (', and it says "up to date"' if fine else ''))
            # Never back, unless the author has.
            first = lambda k: next(i for i, v in enumerate(self.all.values()) if v == self.all[k])
            if was and is_at and list(self.all).index(is_at) < first(was) and was in [v[0] for v in self.versions]:
                self.note(f'back from version {self.number(was)} to {self.number(is_at)}')
            if self.all.get(was) != self.all.get(is_at) or self.copies[c] == 'plain' and a != b and name not in ('disable', 'uninstall') and is_at:
                want, why = self.should(c, b, old[c], is_at, away[c])
                if want is None:
                    self.note(f'{name}: updated although {why}')
                elif not self.same_tree(want, a):
                    self.note(f'{name}: version {self.number(is_at)} was put there, but these differ from what was to be: {sorted(k for k in {**want, **a} if want.get(k) != a.get(k))}')
            elif self.copies[c] == 'plain' and is_at and fine and c not in self.knew and name in ('enable', 'enable-all', 'install') and (want := self.should(c, b, old[c], is_at, away[c])[0]) and not self.same_tree(want, a):
                self.note(f'{name}: says "up to date", but these differ from what was to be: {sorted(k for k in {**want, **a} if want.get(k) != a.get(k))}')
            elif self.half and self.copies[c] == 'clone' and not edits.keys() - {CONFIG} and not [x for x in extra if x in self.half]:
                pass   # what had been put there half has been taken back
            elif self.mending and name in ('disable', 'uninstall') and is_at == self.versions[-1][0]:   # it finishes what was broken off
                if not self.same_tree(a, b) and (want := self.should(c, b, old[c], is_at, away[c])[0]) is not None and not self.same_tree(want, a):
                    self.note(f'{name}: finished what was broken off, but these differ from what was to be: {sorted(k for k in {**want, **a} if want.get(k) != a.get(k))}')
            elif not self.same_tree(a, b):
                k = sorted(k for k in {**b, **a} if a.get(k) != b.get(k))
                self.note(f'{name}: no new version, but it has changed {k}')
            if self.copies[c] == 'plain' and is_at and name not in ('disable', 'uninstall') and now:
                has = {k: data(v) for k, v in self.all[is_at].items()}
                replaced = [k for k in has if k in b and a.get(k) == has[k] != b[k] and k in old[c] and b[k] != old[c][k] and k not in self.half and not (self.mending and self.is_theirs(k, b[k]))]
                if c in self.repairs and [k for k in replaced if k not in said] and not re.search('Replaced in ', said):
                    self.note(f'{name}: replaced and not named: {[k for k in replaced if k not in said]}')
                differs = [k for k in has if k in a and a[k] != has[k] and k not in self.half]
                if fine and [k for k in differs if k not in status]:
                    self.note(f'{name}: `status` does not name what differs from the version: {[k for k in differs if k not in status]}')
            if is_at and self.all.get(was) != self.all[is_at] and self.all[is_at] != self.versions[-1][1] and not self.mending and not any(self.all.get(x) == self.all[is_at] for x in at.values()):   # or it catches up with another copy
                self.note(f'{name}: version {self.number(is_at)} was put there, but the author has another one there now')
            lost = [k for k, v in self.at_home(c, b, a).items() if v not in self.in_away().values()]   # moved says so
            older = [k for k in extra if k in b and any(k in x for x in self.all.values()) and k not in said + status]
            if older and name in ('enable', 'enable-all', 'install') and now and c not in self.knew and is_at and self.copies[c] == 'plain' and fine:
                self.note(f'{name}: perhaps left over from an older version, and not named: {older}')
            if lost:
                row['copies'][-1]['lost'] = lost[0]
            newest = self.versions[-1] if self.versions[-1] in ripe else None   # another one that comes out meanwhile starts the wait anew
            if fine and now and is_at and newest and now.get('version') and is_at != newest[0] and list(self.all).index(is_at) < list(self.all).index(newest[0]) and self.all[is_at] != newest[1]:
                self.note(f'{name}: says "up to date", but the version is {self.number(is_at)} and {self.number(newest[0])} has waited long enough')
            if name != 'disable' and not self.h.no_git and now and newest and is_at != newest[0] and self.all.get(is_at) != newest[1]:
                want, why = self.should(c, b, old[c], newest[0], away[c])
                if self.mending and self.copies[c] == 'clone' and self.edits(c, b, old[c]) and 'you have changed' in status:
                    pass   # after a break an edit may be moved away, or git refuses because of it as ever
                elif want is not None and is_at in [v[0] for v in self.versions[:-1]]:
                    row['copies'][-1]['refused'] = True
                    self.note(f'{name}: version {self.number(newest[0])} was not put there, though nothing of the promises stands against it')
                elif why and not re.search('not pushed|in its way|edited|your|changed|could not be replaced|git cannot|could not fetch|in use|index.lock|not finished in this folder|a new version waits|in the place of', status):
                    self.note(f'{name}: left alone and not said')
        if name in ('enable', 'enable-all', 'install') and not now and all(k == 'clone' for k in self.copies.values()) and not any(self.edits(c, before[c], old[c]) or away[c][0] for c in self.copies):
            self.note(f'{name}: a clone of the very repository, with nothing changed in it, is refused: {said[:200]}')
        if any(x in status for x in ('Exception', 'Traceback')):
            self.note('an error on the screen')
        # A version that waits is not downloaded.
        old = self.may_come(ripe) | {c for c in self.all if c not in [v[0] for v in self.versions]}
        young = [v[0] for v in self.versions if v[0] not in old]
        for c in self.copies:
            if name != 'install' and self.base(c) in young and self.all.get(at[c]) != self.all[self.base(c)]:
                self.note(f'{name}: version {self.number(self.base(c))} was put there before its time')
        lay = [] if self.knew else [c for c in young if any(t <= world.now() - 2 * 86400 and self.all.get(k) == self.all[c] for t, k in self.r.log)]   # by the log it lay there before the wait began, though not all the time since: its text may be asked for, to find out which version a copy is
        if (name != 'install' or self.knew) and (any(y in q and not (y in lay and q.endswith('/SKILL.md')) for y in young for q in asked) or self.versions[-1][0] in young and self.git_kind and any(' fetch' in q for q in asked)):
            self.note(f'{name}: a version that waits was downloaded: {[self.clean(q) for q in asked][:3]}')
        # Nothing left behind, nothing else touched.
        left = [str(p.relative_to(self.h.dir)) for p in self.h.dir.rglob('.skill-refresher*') if p != self.h.root and '.program' not in p.parts]
        if left:
            self.note(f'{name}: left behind {left}')
        if os.listdir(self.h.temp):
            self.note(f'{name}: left in the temporary folder {os.listdir(self.h.temp)}')
            wipe(self.h.temp); self.h.temp.mkdir()
        if any((self.h.root / x / 'lock').exists() or (self.h.root / x / 'lock').is_symlink() for x in ('demo', '.program')) and not WINDOWS:
            self.note(f'{name}: a lock is left')
        outside = self.outside()
        if outside != self.beside:
            self.note(f'{name}: changed what is not concerned: {sorted(k for k in {**outside, **self.beside} if outside.get(k) != self.beside.get(k))}')
        row['lines'] = self.read_lines()
        self.seen.append(row)

    def read_lines(self):
        if not Place.lines:
            return []
        found = sorted({int(x) for x in re.findall(r'(?m)^\++(\d+) ', Place.lines.read_text(errors='replace'))})
        Place.lines.write_text('')
        return found

    def kept(self, c, v):
        """Is it in the clone's git, reachable by a branch, a remote branch, the stash or the index?"""
        if self.copies[c] != 'clone':
            return False
        for ref in self.git('for-each-ref', '--format=%(refname)', where=c).splitlines() + ['HEAD', '']:
            t = subprocess.run(['git', '-C', str(c), 'show', f'{ref}:{CONFIG}'], capture_output=True)
            if not t.returncode and t.stdout.replace(b'\r\n', b'\n') == v.replace(b'\r\n', b'\n'):
                return True
        return False

    # ---- at the end of every chain ----
    def settle(self):
        """The same again and the next day change nothing; with the obstacle gone, the version comes by itself."""
        if self.steps[-1] in ('off', 'uninstall') or not self.h.state() or not self.h.tasks():
            return
        before = {c: self.tree(c) for c in self.copies}
        said = self.seen[-1]['status']
        self.h.out = said
        if self.steps[-1] in HINDERED:   # what kept it from its work is gone: now it goes on
            self.h.daily(1)
            self.ripe('run')
            self.h.do('status')
            said, before = self.clean(self.h.out), {c: self.tree(c) for c in self.copies}
        elif self.seen[-1]['step'] not in ('day', 'wait'):   # a start on the same day ends at once; after a command it is the first run
            self.h.do('run', 'demo')
            self.h.do('status')
        same = lambda t: t.replace('last checked never', 'last checked DATE')
        if same(self.clean(self.h.out)) != same(said) or before != {c: self.tree(c) for c in self.copies}:
            self.note(f'the same day once more: not the same: {self.clean(self.h.out)}')
        if self.h.state()['waiting']:
            self.day_of('wait')
            before, said = {c: self.tree(c) for c in self.copies}, self.seen[-1]['status']
        elif self.seen[-1]['step'] != 'wait' and self.versions[-1][2] > world.now() - 2 * 86400:
            self.day_of('day'); self.day_of('wait')
            before, said = {c: self.tree(c) for c in self.copies}, self.seen[-1]['status']
        self.h.daily(1)
        self.h.do('status')
        if before != {c: self.tree(c) for c in self.copies}:
            self.note('the next day changes the folder although nothing has happened')
        elif not still_true(same(said), same(self.clean(self.h.out))):
            self.note(f'the next day says something else: {said} >> {self.clean(self.h.out)}')
        for c, kind in self.copies.items():
            if kind == 'clone' and c.exists():
                (c / '.git/index.lock').unlink(missing_ok=True)
                self.git('update-index', '--no-skip-worktree', CONFIG, where=c, ok=False)
                self.git('update-index', '--no-assume-unchanged', CONFIG, where=c, ok=False)
                self.git('merge', '--abort', where=c, ok=False)
                self.git('reset', '-q', '--hard', self.base(c), where=c)   # commits of the person's stop an update for good, unless they are taken back
            elif c.exists():
                b = self.base(c)
                for k, v in self.had(c, b).items():
                    if k in (CONFIG, 'SKILL.md') or k.startswith(CONFIG + '/') and (c / CONFIG).is_dir():
                        (c / k).write_bytes(v)
            (c / CONFIG / 'mine.txt').unlink(missing_ok=True) if (c / CONFIG).is_dir() else None
        if (self.main / 'lib').is_dir():
            self.own_file_gone()
        self.h.daily(1)
        self.h.do('status')
        out = self.clean(self.h.out)
        for c, kind in self.copies.items():
            if c.exists():
                b, newest = self.base(c), self.versions[-1]
                left = list(self.edits(c, self.tree(c), self.had(c, b) if b == newest[0] else {k: data(v) for k, v in self.all[b].items()})) if b else ['all']
                extra = [k for k in self.tree(c) if b and k not in self.all[b]]
                if kind == 'clone' and b in getattr(self, 'taken_back', ()) and not left and 'git has a later version than the installed one' in out:   # a clone never goes back, and that is said
                    continue
                if self.all.get(b) != newest[1] or left or 'up to date;' not in out:
                    self.note(f'once all is taken back, the next day should have brought version {self.number(newest[0])} but it is {self.number(b)}, {left}; {out}')
                elif extra:
                    self.leftover = extra

    def heed_the_host(self):
        if stumbled:
            self.note(f'the stand-in for the hosts has a fault: {stumbled[:3]}')
            stumbled.clear()

    def day_of(self, step):
        """a step that the chain needs to come to rest"""
        self.steps.append('(' + step + ')')
        getattr(self, step)()

    def run(self):
        try:
            for i, s in enumerate(list(self.steps)):
                self.at = i + 1
                getattr(self, s.replace(' ', '_'))()
            self.ended = len(self.seen)
            self.settle()
        except Exception:
            self.note('broken off: ' + traceback.format_exc()[-600:])
        if test.fails:
            self.note(f'the shell complains: {test.fails}')
            test.fails.clear()
        self.heed_the_host()
        self.h.gone()
        return dict(chain=self.text, rested=self.steps, ended=getattr(self, 'ended', 0), seen=self.seen, odd=self.odd, leftover=getattr(self, 'leftover', None), rest=self.read_lines())


# ---- The chains ----
EDITS = {   # what a person can do to the file, by the kinds it is possible in
    'both': ['edit', 'delete', 'line ends', 'edit skill', 'rewrite skill', 'edit, own file'],
    'clone': ['edit, stage', 'edit, stage, edit more', 'delete, stage', 'edit, commit', 'edit, commit, push', 'edit, commit elsewhere', 'edit, stash', 'edit, hide', 'edit, assume'],
}
VERSIONS = ['new version', 'theirs', 'same as mine', 'deletes', 'renames', 'folder there', 'config alone', 'rewrites', 'rewrites theirs']
MORE = {
    'both': """
        edit, on, again                                 | on, edit, again                          | on, edit, install                  | edit, install             | on, edit, off, on
        edit, on by all                                 | edit, on by address                      | on, edit, uninstall                | on, edit, off             | edit, theirs, days pass, install
        edit, new version, days pass, install           | edit, new version, days pass, on by all  | edit, new version, days pass, on by address                    | edit, new version, install
        edit, theirs, install                           | on, edit, new version, install           | on, edit, theirs, install          | on, edit, theirs, comes, install
        on, edit, theirs, comes, again                  | on, edit, theirs, comes, off, on         | on, edit, theirs, comes, take back, day                        | on, edit, theirs, comes, delete, day
        on, edit, theirs, comes, as theirs, day         | on, edit, theirs, comes, edit more, day  | on, edit, theirs, comes, undone, comes                         | on, edit, theirs, comes, withdrawn, comes
        on, edit, theirs, comes, new version, comes     | on, edit, theirs, comes, theirs, comes   | on, edit, theirs, comes, deletes, comes                        | on, edit, theirs, comes, same as mine, comes
        on, edit, theirs, comes, rewrites, comes        | on, edit, new version, comes, withdrawn, comes          | on, edit, new version, comes, undone, comes     | on, edit, theirs, day, undone, comes
        on, edit, theirs, day, withdrawn, comes         | on, edit, deletes, comes, theirs, comes  | on, edit, deletes, comes, delete, day, wait                    | on, edit, renames, comes, new version, comes
        on, edit, folder there, comes, take back, day   | on, edit, folder there, comes, new version, comes       | on, delete, new version, comes, theirs, comes   | on, delete, deletes, comes, theirs, comes
        on, edit, new version, day without network, wait, day                                      | on, edit, new version, day, wait without git, day              | on, edit, new version, day, wait while in use, day
        on, edit, theirs, day, wait while in use, day   | on, edit, new version, day, wait broken off, day        | on, new version, day, wait broken off, edit, day | on, new version, day, wait broken off, day
        on, theirs, day, wait broken off, edit, day             | on, edit, new version, day, wait broken off, theirs, comes
        on, edit, new version, day, wait broken off, undone, comes | on, new version, day, wait broken off, theirs, day, edit, wait
        on, edit, own file, same as mine, comes, own file gone, day                                | on, edit, own file, new version, comes, own file gone, day     | on, edit, copy there, new version, comes
        on, own file, new version, comes                | own file, new version, days pass, on     | own file, new version, days pass, install
        on, edit, copy there, day                       | rewrites, days pass, on                  | rewrites, days pass, on by address | edit, rewrites, days pass, on by address
        edit, commit, push, rewrites, days pass, on by address | edit, commit, rewrites, days pass, on by address | on, edit, commit, push, new version, comes, new version, comes
        on, edit, copy there, theirs, comes             | on, edit, lose folder, new version, comes               | on, edit, repository renamed, new version, comes | on, edit, theirs, day, as theirs, wait
        on, edit, new version, day, install             | on, edit, theirs, day, install           | on, edit, new version, day, wait without answer to git, day    | edit, no run bit, on
        on, edit skill, theirs, comes                   | on, edit skill, again                    | on, rewrite skill, again           | on, rewrite skill, install | rewrite skill, install | edit skill, install""",
    'plain': """
        on, edit, theirs, day, wait broken off, day
        edit, on by name                                | edit, theirs, days pass, on by name      | on, edit, moves, comes             | on, edit, moves, day, new version, comes  | on, edit, moves, day, theirs, comes""",
    'clone': """
        on, edit, new version, day, pull, wait          | on, edit, theirs, day, pull, wait        | on, edit, new version, pull, day, wait                         | on, edit, theirs, day, pull with stash, wait
        on, edit, theirs, comes, pull with stash, day   | on, edit, new version, day, pull with stash, wait       | on, edit, new version, comes, pull, theirs, comes | on, edit, theirs, comes, stash, day
        on, edit, theirs, comes, stash, day, pop, day   | on, edit, theirs, comes, stage, day      | on, edit, theirs, comes, commit, day                           | on, edit, theirs, comes, commit, push, day
        on, edit, new version, comes, commit, new version, comes                                   | on, edit, new version, comes, stage, new version, comes        | on, edit, new version, comes, stash, new version, comes
        on, edit, commit, theirs, comes, merge halfway, day | on, edit, new version, day, wait broken off, rewrites, comes
        on, edit, commit, new version, comes, merge, day                                           | on, edit, commit, theirs, comes, merge, day                    | on, edit, commit, new version, day, merge, new version, comes
        on, new version, day, edit, commit, push, wait, new version, comes
        on, new version, day, edit, commit, push, wait  | on, edit, commit, push, new version, comes              | on, edit, commit, push, theirs, comes           | on, edit, rewrites, comes, fetch, day
        on, edit, rewrites, comes, take back, day       | on, edit, rewrites, fetch, comes         | on, edit, new version, comes, rewrites, comes                  | on, edit, commit, push, edit more, new version, comes
        on, edit, new version, day, wait broken off, lock left, day, lock deleted, day             | on, edit, own file, stage, theirs, comes
        on, edit, hide, theirs, comes, take back, day   | on, edit, stage, theirs, comes, commit, day             | on, edit, new version, comes, fetch, day        | on, edit, stage, same as mine, comes""",
}
KINDS = """
    edit, on | on, edit, new version, comes | on, edit, theirs, comes | on, edit, theirs, comes, take back, day | edit, new version, days pass, on | edit, theirs, days pass, on | on, line ends, new version, comes | on, edit, deletes, comes
    on, edit, rewrites, comes | on, edit, same as mine, comes | on, edit, install | on, edit, theirs, comes, install"""


# An ordinary folder, file by file: the person's own file of the name of one that comes, a damaged one, an edit beside what does not change it
HELD = """
    on, own file, new version, comes, part stays, comes                     | on, own file, new version, comes, part changes, comes, part changes, comes  | on, own file, new version, comes, new version, comes
    on, own file, new version, comes, off, on                               | on, own file, new version, comes, off, on, part changes, comes              | on, own file, new version, comes, own file gone, day
    on, own file, new version, comes, own file gone, part changes, comes    | on, own file, new version, comes, again                                     | on, own file, new version, comes, install
    on, own file, new version, comes, part changes, day, wait broken off, day   | on, own file, part changes, comes, install shared
    own file, on, new version, comes, part stays, comes                     | own file, part stays, days pass, on, part changes, comes                    | own file, rewrites, days pass, on   | rewrites all, days pass, on
    on, blank, day          | on, zeros, day        | on, blank, again      | on, blank, new version, comes | blank, on     | on, zeros, theirs, comes      | on, blank, deletes, comes
    on, edit, day, again    | on, edit, install, theirs, comes              | on, delete, day       | on, delete, again             | on, edit, off, on, new version, comes         | on, edit, off, on, theirs, comes"""


# Where the version of a copy has to be guessed at first
FIRSTS = """
    on, new version, comes | on, theirs, comes | edit, on, new version, comes | edit, on, theirs, comes | on, edit, new version, day, wait broken off, day | edit, install | on, copy there, day | new version, days pass, on | edit, new version, days pass, on
    on, off, on | on, edit, off, on, theirs, comes"""


# A version that comes while no check looks, stays, or is withdrawn for a while: a hacked one does so just while somebody fights over the repository
WAITS = """
    on, new version, days pass, day, wait       | on, new version, one day, day, day        | on, new version, days pass, new version, day, wait    | on, new version, half a day, day, wait
    on, new version, days pass, withdrawn, one day, published again, half a day, look, day, wait      | on, new version, days pass, undone, one day, published again, half a day, look, day, wait
    on, new version, day, withdrawn, day, published again, day, wait                                  | on, new version, day, undone, day, published again, day, wait
    new version, days pass, withdrawn, one day, published again, half a day, on, comes                | new version, days pass, undone, one day, published again, half a day, on, comes
    on, new version, days pass, day without network, day, wait
    on, new version, day, withdrawn, published again, day, wait                                       | on, new version, comes, withdrawn, day, published again, day, wait
    on, new version, comes, undone, day, published again, day, wait                                   | on, edit, new version, days pass, withdrawn, one day, published again, half a day, look, day, wait
    on, new version, one day, withdrawn, half a day, day, published again, day, day, wait             | on, new version, comes, withdrawn, comes, published again, comes
    new version, on                             | edit skill, new version, on                       | edit skill, new version, on by name                  | edit skill, new version, on by address"""
DATES = """
    old date, on                | old date, on by address        | old date, on by name        | old date, install          | edit, old date, on           | edit, old date, on by address
    edit skill, old date, on by name                             | edit skill, old date, on by address                      | edit skill, old date, install                      | edit skill, old date, on by all
    on, old date, install       | on, edit, old date, install    | on, old date, day, wait     | on, old date, day, install | on, edit skill, old date, install                  | on, old date, again
    old date, new version, on   | old date, one day, on by address, day                        | new version, days pass, old date, on by address    | new version, days pass, old date, install, comes"""
# A file of the author's becomes a folder, and a file again. "halfway" is for clones alone: only git writes a file right where it is to be.
TURNS = """
    on, folder there, day, wait broken off, day      | on, folder there, day, wait broken off halfway, day, day | on, folder there, day, wait broken off halfway, off  | on, folder there, day, wait broken off halfway, uninstall
    on, folder there, day, wait broken off halfway, on by address | on, folder there, day, wait broken off halfway, install                         | on, folder there, day, wait broken off halfway, theirs, comes
    on, folder there, day, wait broken off, edit inside, day, day | on, folder there, day, wait broken off, edit inside, off                       | on, folder there, day, wait broken off, edit inside, on by address
    on, folder there, day, wait broken off, own inside, day       | on, folder there, day, wait broken off halfway, own inside, day                | on, folder there, day, wait broken off, edit inside, theirs, comes
    on, folder there, comes, theirs, comes           | on, folder there, comes, theirs, day, wait broken off, day   | on, folder there, comes, theirs, day, wait broken off halfway, day, day
    on, folder there, comes, edit inside, theirs, comes           | on, folder there, comes, own inside, theirs, comes
    on, folder there, comes, edit inside, new version, comes      | on, folder there, comes, edit inside, new version, day, wait broken off, day"""
BRANCHES = """
    on, another branch, day, day, wait          | on, days pass, another branch, day, day, wait   | on, day, another branch, half a day, day, wait      | another branch, on, wait
    on, another branch, days pass, day, wait    | on, new version, day, another branch, day, wait | on, edit, another branch, day, wait                 | another branch, days pass, on
    on, new version, day, branch renamed, day, wait                | on, new version, days pass, branch renamed, day, day, wait       | on, branch renamed, day, wait     | on, branch renamed, new version, day, wait
    on, branch renamed, new version, days pass, day                | new version, days pass, branch renamed, on    | on, branch anew, half a day, day, day   | on, days pass, branch anew, half a day, day, day, wait
    on, branch anew, days pass, day             | on, new version, comes, another branch, comes, withdrawn, comes"""
MOVES = """
    on, edit, new version, day, moves, day      | on, new version, day, moves, day, wait      | on, new version, days pass, moves, day, wait      | on, new version, moves, days pass, day, wait         | new version, moves, days pass, on, comes"""   # not a clone: where the skill is the whole repository, it cannot be led on into a folder of it


def split(text):
    return [' '.join(x.split()) for row in text.strip().splitlines() for x in row.split('|') if x.strip()]


def orders(longest=5):
    """All orders of the plain steps: enabled once, up to two edits, taken back or not, up to two versions of the author's, noted only or brought too.
    Only those that are not the beginning of another one: what they come to on the way is seen as well."""
    found = []

    def go(done, on, edits, versions, noted, news, clean):
        n = len(found)
        if len(done) < longest:
            if not on:
                go(done + ['on'], True, edits, versions, noted, news, clean)
            elif news:
                go(done + ['comes'], on, edits, versions, False, False, clean)
                if not noted:
                    go(done + ['day'], on, edits, versions, True, news, clean)
            if noted and done[-1] != 'day':
                go(done + ['wait'], on, edits, versions, False, False, clean)
            if edits < 2 and clean:
                go(done + ['edit'], on, edits + 1, versions, noted, news, False)
            if not clean and done[-1] != 'edit':
                go(done + ['take back'], on, edits, versions, noted, news, True)
            for v in ('new version', 'theirs') if versions < 2 else ():
                go(done + [v], on, edits, versions + 1, False, True, clean)
                if not on:
                    go(done + [v, 'days pass'], on, edits, versions + 1, False, False, clean)
        if n == len(found) and on and done[-1] in ('on', 'wait', 'day', 'comes') and 'edit' in done:
            found.append(', '.join(done))
    go([], False, 0, 0, False, False, True)
    whole = {f + ', ' for f in found}
    return [f for f in found if not any(w != f + ', ' and w.startswith(f + ', ') for w in whole)]


def every():
    rows = []
    for kind in 'plain', 'clone':
        for e in EDITS['both'] + (EDITS['clone'] if kind == 'clone' else []):
            for v in VERSIONS:
                rows += [f'{kind}: {e}, {v}, days pass, on', f'{kind}: {e}, on, {v}, comes', f'{kind}: on, {v}, day, {e}, wait', f'{kind}: on, {e}, {v}, comes']
        rows += [f'{kind}: {c}' for c in split(MORE['both']) + split(MORE[kind])]
        rows += [f'{kind}: {o}' for o in orders()]
    rows += [f'{k}: {c}' for k in Case.KINDS if k not in ('plain', 'clone') for c in split(KINDS)]
    return list(dict.fromkeys(rows + by_file()))


def by_file():
    return [f'plain: {c}' for c in split(HELD)] + [f'{k}: {c}' for k in ('two versions', 'middle plain') for c in split(FIRSTS) if k == 'middle plain' or 'copy there' not in c] + [f'{k}: {c}' for k in ('plain', 'clone') for c in split(WAITS)] + [f'plain: {c}' for c in split(MOVES)] + [f'{k}: {c}' for k in ('plain', 'clone') for c in split(BRANCHES) + split(TURNS) if k == 'clone' or 'halfway' not in c] + [f'{k}: {c}' for k in ('plain', 'two plain', 'two versions', 'clone') for c in split(DATES) if k in ('plain', 'clone') or 'edit skill' not in c]


def listed():
    return list(dict.fromkeys([f'{k}: {c}' for k, v in CHAINS.items() for c in split(v)] + by_file()))


CHAINS = {   # those of --every in which the program goes another way or ends otherwise
    'plain': '''
        on, edit skill, again | on, edit, again | on, edit, install | on, edit, off | on, edit, uninstall | on, rewrite skill, again | on, rewrite skill, install | on, delete, deletes, comes
        on, delete, folder there, comes | on, edit skill, config alone, comes | on, edit skill, deletes, comes | on, edit skill, folder there, comes | on, edit skill, new version, comes | on, edit, config alone, comes
        on, edit, copy there, day | on, edit, folder there, comes | on, edit, moves, comes | on, edit, moves, day | on, edit, new version, comes | on, edit, new version, day | on, edit, new version, install
        on, edit, off, on | on, edit, same as mine, comes | on, line ends, folder there, comes | on, own file, new version, comes | on, rewrite skill, new version, comes | on, edit, lose folder, new version, comes
        on, edit, new version, day, install | on, edit, own file, config alone, comes | on, edit, own file, folder there, comes | on, edit, own file, same as mine, comes | on, edit, repository renamed, new version, comes
        on, edit, theirs, comes, install | on, edit, theirs, comes, off | on, new version, day, rewrite skill, wait | on, edit, deletes, comes, delete, day | on, edit, folder there, comes, take back, day
        on, edit, moves, day, new version, comes | on, edit, theirs, comes, as theirs, day | on, edit, theirs, comes, delete, day | on, edit, theirs, comes, edit more, day | on, edit, theirs, comes, off, on
        on, edit, theirs, comes, take back, day | on, edit, theirs, comes, withdrawn, comes | on, edit, theirs, day, undone, comes | on, edit, theirs, day, withdrawn, comes | on, new version, day, edit, own file, wait
        on, same as mine, day, edit, own file, wait | on, edit, deletes, comes, delete, day, wait | edit skill, install | edit, install | edit, on | edit, on by all | edit, on by name | rewrite skill, install
        edit, new version, install | edit, new version, on | edit, no run bit, on | edit, on, again | edit, own file, on | rewrites, days pass, on | delete, deletes, days pass, on | delete, folder there, days pass, on
        edit skill, config alone, days pass, on | edit skill, folder there, days pass, on | edit, config alone, days pass, on | edit, folder there, days pass, on | edit, new version, days pass, on
        edit, new version, days pass, on by all | edit, new version, on, day | edit, same as mine, days pass, on | edit, theirs, days pass, install | edit, theirs, days pass, on by name
        line ends, folder there, days pass, on | own file, new version, days pass, install | own file, new version, days pass, on | rewrite skill, deletes, days pass, on | rewrite skill, new version, days pass, on
        edit, new version, days pass, new version, on | edit, new version, on, day, comes | edit, own file, config alone, days pass, on | edit, own file, folder there, days pass, on | edit, own file, on, deletes, comes
        edit, own file, on, folder there, comes | edit, own file, rewrites, days pass, on | edit, own file, same as mine, days pass, on''',
    'clone': '''
        on, edit skill, again | on, edit, again | on, edit, install | on, edit, off | on, edit, uninstall | on, rewrite skill, install | on, delete, config alone, comes | on, delete, deletes, comes
        on, delete, folder there, comes | on, delete, new version, comes | on, delete, rewrites, comes | on, delete, theirs, comes | on, edit skill, config alone, comes | on, edit skill, new version, comes
        on, edit skill, rewrites, comes | on, edit, copy there, day | on, edit, new version, comes | on, edit, new version, day | on, edit, new version, install | on, edit, off, on | on, edit, rewrites, comes
        on, edit, same as mine, comes | on, edit, theirs, comes | on, own file, new version, comes | on, delete, stage, config alone, comes | on, delete, stage, theirs, comes | on, edit, commit elsewhere, deletes, comes
        on, edit, commit elsewhere, rewrites, comes | on, edit, commit elsewhere, same as mine, comes | on, edit, commit, new version, comes | on, edit, commit, new version, day | on, edit, copy there, new version, comes
        on, edit, copy there, theirs, comes | on, edit, hide, rewrites, comes | on, edit, lose folder, new version, comes | on, edit, new version, day, install | on, edit, new version, day, wait while in use
        on, edit, new version, day, wait without git | on, edit, new version, pull, day | on, edit, own file, new version, comes | on, edit, own file, rewrites, comes | on, edit, own file, theirs, comes
        on, edit, repository renamed, new version, comes | on, edit, stash, rewrites, comes | on, edit, theirs, comes, again | on, edit, theirs, comes, install | on, edit, theirs, comes, off
        on, new version, day, wait broken off, day | on, edit, commit, push, config alone, comes | on, edit, commit, push, deletes, comes | on, edit, commit, push, new version, comes
        on, edit, commit, push, same as mine, comes | on, edit, deletes, comes, delete, day | on, edit, new version, comes, fetch, day | on, edit, new version, comes, withdrawn, comes
        on, edit, new version, day, wait broken off, day | on, edit, new version, day, wait while in use, day | on, edit, new version, day, wait without git, day | on, edit, rewrites, comes, fetch, day
        on, edit, rewrites, comes, take back, day | on, edit, theirs, comes, as theirs, day | on, edit, theirs, comes, commit, day | on, edit, theirs, comes, delete, day | on, edit, theirs, comes, edit more, day
        on, edit, theirs, comes, off, on | on, edit, theirs, comes, pull with stash, day | on, edit, theirs, comes, undone, comes | on, edit, theirs, comes, withdrawn, comes | on, edit, theirs, day, undone, comes
        on, new version, day, edit, own file, wait | on, same as mine, day, edit, own file, wait | on, theirs, day, wait broken off, edit, day | on, edit, commit, new version, comes, merge, day
        on, edit, commit, theirs, comes, merge halfway, day | on, edit, commit, theirs, comes, merge, day | on, edit, deletes, comes, delete, day, wait | on, edit, new version, day, wait broken off, lock left, day
        on, edit, theirs, comes, commit, push, day | on, edit, theirs, comes, stash, day, pop, day | on, edit, new version, day, wait broken off, lock left, day, lock deleted, day | delete, on | edit skill, on
        edit, install | edit, on | edit, on by address | edit, on by all | rewrite skill, install | edit, commit, on | edit, new version, install | edit, new version, on | edit, own file, on | edit, theirs, install
        rewrites, days pass, on | rewrites, days pass, on by address | delete, config alone, days pass, on | delete, deletes, days pass, on | delete, folder there, days pass, on | delete, new version, days pass, on
        delete, rewrites, days pass, on | delete, theirs, days pass, on | edit skill, config alone, days pass, on | edit skill, new version, days pass, on | edit skill, rewrites, days pass, on
        edit, config alone, days pass, on | edit, new version, days pass, install | edit, new version, days pass, on | edit, new version, days pass, on by address | edit, new version, days pass, on by all
        edit, new version, on, day | edit, rewrites, days pass, on | edit, rewrites, days pass, on by address | edit, same as mine, days pass, on | edit, theirs, days pass, install | edit, theirs, days pass, on
        own file, new version, days pass, install | own file, new version, days pass, on | delete, stage, config alone, days pass, on | delete, stage, theirs, days pass, on | edit, commit elsewhere, deletes, days pass, on
        edit, commit elsewhere, rewrites, days pass, on | edit, commit elsewhere, same as mine, days pass, on | edit, commit, config alone, days pass, on | edit, commit, new version, days pass, on
        edit, commit, rewrites, days pass, on | edit, commit, rewrites, days pass, on by address | edit, hide, rewrites, days pass, on | edit, new version, days pass, new version, on | edit, new version, on, day, comes
        edit, own file, config alone, days pass, on | edit, own file, new version, days pass, on | edit, own file, rewrites, days pass, on | edit, own file, theirs, days pass, on | edit, stash, rewrites, days pass, on
        edit, theirs, on, day, comes | edit, commit, push, config alone, days pass, on | edit, commit, push, deletes, days pass, on | edit, commit, push, new version, days pass, on
        edit, commit, push, rewrites, days pass, on by address | edit, commit, push, same as mine, days pass, on''',
    'linked clone': '''
        on, edit, install | on, edit, new version, comes | on, edit, rewrites, comes | on, edit, same as mine, comes | on, edit, theirs, comes | on, edit, theirs, comes, install | on, edit, theirs, comes, take back, day
        edit, on | edit, new version, days pass, on | edit, theirs, days pass, on''',
    'two plain': '''
        on, edit, install | on, edit, deletes, comes | on, edit, new version, comes | on, edit, same as mine, comes | on, edit, theirs, comes, install | on, edit, theirs, comes, take back, day | edit, on
        edit, new version, days pass, on''',
    'plain and clone': '''
        on, edit, install | on, edit, deletes, comes | on, edit, new version, comes | on, edit, rewrites, comes | on, edit, same as mine, comes | on, edit, theirs, comes | on, edit, theirs, comes, install
        on, edit, theirs, comes, take back, day | edit, on | edit, new version, days pass, on | edit, theirs, days pass, on''',
}


# ---- What was seen ----
def outcome(row, versions):
    """The end of a step, without what differs from chain to chain only by its number."""
    if 'places' in row:
        import paths_folders
        return paths_folders.outcome(row)
    copies = []
    for c in row['copies']:
        behind = 'none' if c['version'] is None else 'newest' if c['version'] == versions else 'behind'
        others = bool([x for x in c['edits'] if x != CONFIG]), bool([x for x in c['extra'] if x != CONFIG])
        copies.append((c['kind'], behind, c['version'] != c['before'], c['config'], CONFIG in c['edits'], others, c['changed'], 'lost' in c))
    words = re.sub(r'part\d+|<\d+>', 'N', row['said'] + ' >> ' + row['status'])
    return row['step'], row['code'], words, tuple(copies)


def unique(rows):
    """{chain: how many others came to the same by the same lines}. A chain is taken if one of its steps went another way or ended otherwise than any step of a
    shorter one; the kinds of folder are not told apart by name, only by what happens. Chains in which the person has done nothing are left out."""
    steps = []
    for r in rows:
        kind, _, names = r['chain'].partition(': ')
        names = names.split(', ')
        for s in r['seen'][:r['ended']]:
            done = names[:s['at']]
            if s['step'] == 'day' and names[s['at'] - 1] == 'comes':
                continue   # half of a step
            steps.append((len(done), list(Case.KINDS).index(kind) * 2 + (names[0] != 'on'), f'{kind}: {", ".join(done)}', s, 1 + sum(x in AUTHOR for x in done), any(x in PERSON for x in done)))
    steps.sort(key=lambda x: x[:2])
    first, count = {}, {}
    for _, _, chain, s, made, touched in steps:
        key = outcome(s, made), tuple(s['lines'])
        first.setdefault(key, (chain, touched))
        count.setdefault(first[key][0], set()).add(chain)
    taken = {c for c, touched in first.values() if touched}
    return {c: len(v) - 1 for c, v in count.items() if c in taken}


def as_text(chains):
    """The list as it stands in CHAINS"""
    out = []
    for kind in Case.KINDS:
        rows = ['']
        for c in sorted((x.partition(': ')[2] for x in chains if x.startswith(kind + ': ')), key=lambda c: (not c.startswith('on, '), c.count(','), c)):
            if len(rows[-1]) + len(c) > 210:
                rows.append('')
            rows[-1] += (' | ' if rows[-1] else '') + c
        if rows[0]:
            out.append(f"    '{kind}': '''\n" + '\n'.join('        ' + r for r in rows) + "''',")
    return '\n'.join(out)


def unreached(rows, functions):
    hit = {n for r in rows for n in r['rest'] + [n for s in r['seen'] for n in s['lines']]}
    inside = ''
    for n, line in enumerate((test.HERE / 'skill-refresher.sh').read_text(encoding='utf-8').split('\n'), 1):
        head = re.match(r'(\w+)\(\)', line)
        inside = head[1] if head else '' if line == '}' else inside
        if inside in functions and n not in hit and re.match(r'\s+[^#\s]', line) and line.strip() not in ('fi', 'done', 'esac', 'else', ';;', '}'):
            print(inside, n, line.strip()[:200])


HINDERED = ['day without network', 'wait without git', 'wait while in use', 'wait without answer to git']
PERSON = ['edit', 'edit more', 'edit skill', 'rewrite skill', 'delete', 'line ends', 'take back', 'stage', 'commit', 'commit elsewhere', 'no run bit', 'own file', 'copy there']
UNTOUCHED = ['plain: rewrites, days pass, on', 'clone: rewrites, days pass, on', 'clone: rewrites, days pass, on by address', 'clone: on, new version, day, wait broken off, day']   # listed although nobody has edited anything: faults that need no edit
AUTHOR = ['new version', 'theirs', 'same as mine', 'deletes', 'renames', 'folder there', 'config alone', 'rewrites', 'rewrites theirs', 'undone', 'moves']


def compare(one, other):
    """Do both scripts do and say the same? A command to be copied is written in another way on each system."""
    others, differ = {r['chain']: r for r in other}, 0
    program = lambda text: re.sub(r"""("~/\.skill-refresher/skill-refresher\.sh"|'[A-Z]:/(?:[^']|'\\'')*?/\.bin/skill-refresher'|curl -fsSL \S+ \| sh -s --|powershell -NoProfile -Command "& \(\[scriptblock\]::Create\(\(irm \S+\)\)\)) ?([^|"]*)"?""", r'PROGRAM \2', text)
    alike = lambda s: re.sub(r'(If you know it|To begin|To take that back[^:]*|To keep that one): .*?(?= \| |$)', r'\1', ' >> '.join(program(x) if isinstance(x, str) else str(x) for x in outcome(s, 0)[:3])) + str(outcome(s, 0)[3])
    called = lambda s: program(' >> '.join([str(s['code']), s['said'], s['status']])) + json.dumps(outcome(s, 0)[3:])
    for r in one:
        for s, t in zip(r['seen'], others.get(r['chain'], r)['seen']):
            if (called(s) != called(t) if 'places' in s else alike(s) != alike(t)):
                differ += 1
                print(r['chain'], '', (called if 'places' in s else alike)(s), (called if 'places' in s else alike)(t), '', sep='\n')
                break
    print(f'compared: {sum(r["chain"] in others for r in one)}, not alike: {differ}')


def main():
    args = sys.argv[1:]

    def take(name, default=None):
        if name not in args:
            return default
        i = args.index(name)
        args.pop(i)
        if i == len(args) or args[i].startswith('--'):
            test.clean()
            sys.exit(f'{name}: what?\n\n{__doc__}')
        return args.pop(i)
    known = set(re.findall(r'--[a-z]+', __doc__)) | {'--part'}
    if unknown := [a for a in args if a.startswith('-') and a not in known]:   # else it would start the whole table
        test.clean()
        sys.exit(f'There is no {", ".join(unknown)}.\n\n{__doc__}')
    n, out, part, these, group = int(take('--together', 1)), take('--out'), take('--part'), take('--these'), take('--group')
    by_chance, seed = int(take('--random', 0)), take('--seed', '1')
    import paths_folders
    if '--compare' in args:
        i = args.index('--compare')
        compare(*(json.load(open(f, encoding='utf-8')) for f in args[i + 1:i + 3]))
        return test.clean()
    if '--unique' in args:
        rows = {r['chain']: r for f in args[args.index('--unique') + 1:] for r in json.load(open(f, encoding='utf-8'))}
        print(as_text([*unique([rows[c] for c in rows if c in set(every())]), *UNTOUCHED]))
        return test.clean()
    if '--unreached' in args:
        f, *functions = args[args.index('--unreached') + 1:]
        unreached(json.load(open(f, encoding='utf-8')), functions)
        return test.clean()
    lines, all_ = '--lines' in args, '--every' in args
    words = [a for a in args if not a.startswith('--')]
    whole = [w for w in words if ': ' in w]   # a whole chain means that one, be it in the list or not
    if part or these:
        chains = json.load(open(part or these, encoding='utf-8'))
    elif by_chance:
        chains = paths_folders.at_random_with_turns(by_chance, seed) if '--turns' in args else paths_folders.at_random(by_chance, seed, '--elsewhere' in args)
    else:
        chains = whole + [c for c in named(group, all_, paths_folders) if c not in whole and (not words or any(w in c for w in words if w not in whole))]
    if '--list' in args:
        print('\n'.join(chains), len(chains), sep='\n')
        return test.clean()
    began = time.time()
    rows = run_all([re.sub(r' (broken|silent|refused|cut off) anywhere', r' \1 at 9999', c) for c in chains], n, lines)
    for r in rows:
        if ' at 9999' in r['chain'] and 'changes' not in r:
            r['odd'] = r['odd'] or ['could not be run: the step that is to be broken off is none of the program']
        elif not by_chance and not part and (r.get('unreached') or r.get('changes') == 0):   # it passes for one that was tried
            r['odd'] = r['odd'] or ['could not be run: nothing was broken off, for the step came to its end before that place: ' + (', '.join(r.get('unreached', [])) or 'it changes nothing')]
    broken = {r['chain']: r for r in rows if ' at 9999' in r['chain'] and r.get('changes')}   # it came to its end, so the changes could be counted; now it is broken off before each of them
    if broken and not part:
        step = int(os.environ.get('SR_STRIDE') or 1)
        each = {c: [c.replace(' at 9999', f' at {i}') for i in range(1, r['changes'] + 1, step)] for c, r in broken.items()}
        ends = {r['chain']: r for r in run_all([c for v in each.values() for c in v], n, lines)}
        rows = [(paths_folders.together if ' broken at 9999' in r['chain'] else paths_folders.together_silent)(r, [ends[c] for c in each[r['chain']]]) if r['chain'] in each else r for r in rows]
    if out:
        json.dump(rows, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
    if not part:
        for r in rows:
            print(('odd   ' if r['odd'] else 'ok    ') + r['chain'] + (f' ({r["changes"]} places)' if 'changes' in r else '') + ''.join('\n      ' + o for o in r['odd']) + (f'\n      (always answered: {r["never"]})' if r.get('never') else ''))
        print(f'chains: {len(rows)} of {len(chains)}, odd: {sum(bool(r["odd"]) for r in rows)}, {time.time() - began:.0f} s')
    test.clean()
    if not part and any(r['odd'] for r in rows):
        sys.exit(1)


def run_all(chains, n, lines):
    if n > 1 and len(chains) > 1:
        def work(i):
            f = WORK / f'part{i}.json'
            f.write_text(json.dumps(chains[i::n * 8]), encoding='utf-8')
            r = subprocess.run([sys.executable, '-X', 'utf8', __file__, '--part', str(f), '--out', str(f) + '.out', *(['--lines'] if lines else [])], capture_output=True)
            if r.returncode or not os.path.exists(str(f) + '.out'):
                return [not_run(c, (r.stdout + r.stderr).decode(errors='replace')[-900:]) for c in chains[i::n * 8]]
            return json.load(open(str(f) + '.out', encoding='utf-8'))
        with concurrent.futures.ThreadPoolExecutor(n) as pool:
            rows = [r for p in pool.map(work, range(n * 8)) for r in p]
        place = {c: i for i, c in enumerate(chains)}
        rows.sort(key=lambda r: place[r['chain']])
        for f in WORK.glob('part*'):
            f.unlink()
        return rows
    else:
        if lines:
            measured()
            Place.lines = WORK / 'lines'
        return [one(c) for c in chains]


def one(chain):
    try:
        return make(chain).run()
    except Exception:   # it could not even be laid out: the others of this process go on
        return not_run(chain, traceback.format_exc()[-900:])


def not_run(chain, why):
    return dict(chain=chain, rested=[], ended=0, seen=[], odd=['could not be run: ' + why], leftover=None, rest=[], changes=0, last='', asked=[], unanswered=[])


def named(group, all_, folders):
    """The chains of one part, or of all: "config" is what is in this file, the others are in paths_folders"""
    parts = {'config': every() if all_ else listed(), **(folders.groups() if all_ else folders.listed())}
    if group and group not in parts:
        test.clean()
        sys.exit(f'There is no group {group}, but these: {", ".join(parts)}')
    return parts[group] if group else [c for p in parts.values() for c in p]


def make(chain):
    import paths_folders
    return Case(chain) if chain.partition(': ')[0] in Case.KINDS else paths_folders.Folders(chain)


if __name__ == '__main__':
    import paths   # so that there is one module of this name, for paths_folders too
    paths.main()
