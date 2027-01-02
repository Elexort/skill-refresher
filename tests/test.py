"""One suite for both scripts: each scenario runs the real script against a stand-in for the hosts (hosts.py).

    python tests/test.py [WORD ...]      only the scenarios whose name has one of the words
    python tests/test.py --together 4    in so many processes at once
    python tests/test.py --part 2/3      the second third of them, every third one: for GitHub, where each part has a machine
    python tests/test.py --real          also a few against the real hosts, and the real scheduler in the real home,
                                         under the name test-skill
    AWK=mawk python3 tests/test.py       with another awk
"""
import ast, collections, concurrent.futures, contextlib, ctypes, datetime, hashlib, json, os, pathlib, plistlib, re, shlex, shutil, signal, subprocess, sys, tempfile, textwrap, threading, time, traceback, urllib.parse
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hosts, names, terminal
from hosts import wipe
from terminal import CTRL_C, ESC, UP, narrow, row, when

WINDOWS, MAC = os.name == 'nt', sys.platform == 'darwin'
NAME = 'skill-refresher'
OWN_ID = 1513520631
HERE = pathlib.Path(__file__).resolve().parent.parent
SCRIPT = HERE / (NAME + ('.ps1' if WINDOWS else '.sh'))
VERSION = re.search(r'(?m)^VERSION=(.+)$', (HERE / f'{NAME}.sh').read_text(encoding='utf-8'))[1]
WORK = pathlib.Path(tempfile.mkdtemp(prefix='sr-')).resolve()
POWERSHELL = [os.path.expandvars(r'%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe'), '-NoProfile', '-ExecutionPolicy', 'Bypass']
KEY = f'sr-test-{os.getpid()}'   # in place of the user's real PATH
NOTE = 'WHERE_ARE_MY_OLD_FILES.txt'
AGENTS, CLAUDE, CODEX, CURSOR = '.agents/skills', '.claude/skills', '.codex/skills', '.cursor/skills'
world = hosts.World(WORK / 'hosts')
fails, scenarios = [], []


def scenario(f):
    scenarios.append(f)
    return f


def check(what, ok, more=''):
    print(('ok    ' if ok else 'FAIL  ') + what + ('' if ok else f'\n      {more}'), flush=True)
    if not ok:
        fails.append(what)


# The shell, or a tool that the script has started, complains: the script has tripped over its own text, even if what it did looks right.
COMPLAINT = re.compile(r'(?m)^(?!.* cannot be moved to ).*(Illegal number|integer expression|operator expected|unexpected operator|[Ss]yntax error|[Bb]ad substitution|: (command )?not found$|No such file or directory|Permission denied|'
                       r'^(awk|sed|grep|cut|sort|cat|mv|cp|rm|tr|head|tail|date|wc|paste|find|mkdir|ls|ln|chmod): |CategoryInfo|FullyQualifiedErrorId).*$')


# A sentence with an empty list in it, or with nothing where a word belongs: no check of what an answer says would miss such a one.
EMPTY = re.compile(r'(?m)^(?! *-?\d+\) ).*(?:[:,] *[.,;](?=\s|$)|\(\)|(?<=[a-z,.]) {2}(?=[a-z])).*$')   # but for the rows of a question, whose texts stand in a column


def quiet(out):
    if m := COMPLAINT.search(out):
        check('no complaint of the shell itself', False, m[0])
    if m := EMPTY.search(out):
        check('no sentence with nothing where something belongs', False, m[0])


# ---- The script, with the stand-in in place of the hosts and of the scheduler ----
TASKS = r'''
$Test = "$env:USERPROFILE\.tasks"
function New-ScheduledTaskAction { param($Execute, $Argument) "$Execute $Argument" }
function Register-ScheduledTask { param($TaskName, $Action, $Trigger, $Settings, $Principal, $Description, [switch]$Force)
    if (Test-Path -LiteralPath "$env:USERPROFILE\no-tasks") { throw 'refused' }
    if (Test-Path -LiteralPath "$env:USERPROFILE\slow-tasks") { [IO.File]::WriteAllText("$env:USERPROFILE\now", ''); [Threading.Thread]::Sleep(1500) }
    [void][IO.Directory]::CreateDirectory($Test)
    $when = @($Trigger | ForEach-Object { "$($_.CimClass.CimClassName) start=$($_.StartBoundary) delay=$($_.Delay) every=$($_.DaysInterval) within=$($_.RandomDelay)" })
    $how = "missed=$($Settings.StartWhenAvailable) battery=$(-not $Settings.DisallowStartIfOnBatteries) $(-not $Settings.StopIfGoingOnBatteries) enabled=$($Settings.Enabled)"
    [IO.File]::WriteAllText("$Test\$TaskName", (@("$Action") + $when + $how + "user=$($Principal.UserId)") -join "`n"); if (Test-Path -LiteralPath "$Test-off") { [IO.File]::Delete("$Test-off\$TaskName") } }
function New-TestScheduler { $o = New-Object PSObject; $o | Add-Member ScriptMethod Connect { }; $o | Add-Member ScriptMethod GetFolder { $this }
    $o | Add-Member ScriptMethod GetTask { if (-not (Test-Path -LiteralPath "$Test\$($args[0])")) { throw [IO.FileNotFoundException]'none' }; @{ Enabled = -not (Test-Path -LiteralPath "$Test-off\$($args[0])") } }
    $o | Add-Member ScriptMethod GetTasks { if (Test-Path -LiteralPath $Test) { foreach ($f in [IO.Directory]::GetFiles($Test)) {
        @{ Name = [IO.Path]::GetFileName($f); Definition = @{ Principal = @{ UserId = ([IO.File]::ReadAllText($f) -split 'user=')[1] } } } } } }; $o }
function Get-ScheduledTask { param($TaskName, $ErrorAction) if (Test-Path -LiteralPath "$Test\$TaskName") { @{ TaskName = $TaskName } } }
function Unregister-ScheduledTask { param($TaskName, [switch]$Confirm, $ErrorAction)
    if (Test-Path -LiteralPath "$env:USERPROFILE\slow-tasks") { [IO.File]::WriteAllText("$env:USERPROFILE\now", ''); [Threading.Thread]::Sleep(1500) }; [IO.File]::Delete("$Test\$TaskName") }
function Start-Sleep { param($Seconds) if ($Seconds -gt 30 -and (Test-Path -LiteralPath "$env:USERPROFILE\on-sleep.cmd")) { & "$env:USERPROFILE\on-sleep.cmd" | Out-Null }
    if ($Seconds -lt 30) { [Threading.Thread]::Sleep(1000 * $Seconds) } }
'''
STUBS = {
    'systemctl': '''#!/bin/sh
shift; case $1 in
    show-environment) ;; daemon-reload) ;;
    show) [ ! -e "$HOME/units" ] || cat "$HOME/units"; [ ! -e "$HOME/at" ] || echo "$XDG_RUNTIME_DIR" >> "$HOME/at" ;;
    enable) [ ! -e "$HOME/no-tasks" ] || exit 1; [ ! -e "$HOME/slow-tasks" ] || { : > "$HOME/now"; /bin/sleep 1.5; }; mkdir -p "$HOME/.tasks"; d=$HOME/.config; [ ! -e "$HOME/units" ] || d=$HOME/"its own"; cp "$d/systemd/user/$3" "$HOME/.tasks/${3%.timer}"; rm -f "$HOME/.tasks-off/${3%.timer}" ;;
    disable) [ ! -e "$HOME/slow-tasks" ] || { : > "$HOME/now"; /bin/sleep 1.5; }; rm -f "$HOME/.tasks/${3%.timer}" ;;
    is-active) shift; code=4 quiet=; for u; do [ "$u" != -q ] || { quiet=1; continue; }; s=inactive
        [ ! -e "$HOME/.tasks/${u%.timer}" ] || { code=3; [ -e "$HOME/.tasks-off/${u%.timer}" ] || code=0 s=active; }; [ -n "$quiet" ] || echo "$s"; done; exit $code ;;
    list-units) for u in "$HOME/.tasks"/*; do [ ! -e "$u" ] || echo "${u##*/}.timer loaded active waiting"; done ;;
esac
''',
    'launchctl': '''#!/bin/sh
[ ! -e "$HOME/over-ssh" ] || case $1 in print|bootstrap|bootout) exit 1 ;; esac   # nobody is logged in at the screen
case $1 in
    bootstrap|load) [ ! -e "$HOME/no-tasks" ] || exit 1; [ ! -e "$HOME/slow-tasks" ] || { : > "$HOME/now"; /bin/sleep 1.5; }; mkdir -p "$HOME/.tasks"; [ ! -e "$HOME/loads" ] || echo "$3" >> "$HOME/loads"; n=${3##*/}; cp "$3" "$HOME/.tasks/${n%.plist}"; rm -f "$HOME/.tasks-off/${n%.plist}" ;;
    bootout) [ ! -e "$HOME/slow-tasks" ] || { : > "$HOME/now"; /bin/sleep 1.5; }; rm -f "$HOME/.tasks/${2##*/}" ;;
    list) if [ -n "$2" ]; then [ -e "$HOME/.tasks/$2" ]; else for u in "$HOME/.tasks"/*; do [ ! -e "$u" ] || printf '%s\t0\t%s\n' - "${u##*/}"; done; fi ;;
    print) case $2 in gui/*/*) [ -e "$HOME/.tasks/${2##*/}" ] && [ ! -e "$HOME/.tasks-off/${2##*/}" ] ;; esac ;;
esac
''',
    'cp': '#!/bin/sh\ncase $2 in *.skill-refresher/*/[0-9]*) [ ! -e "$HOME/disk-is-full" ] ;; esac && exec /bin/cp "$@"\nhead -c 9 "$1" > "$2"; exit 1\n',
    'sleep': '#!/bin/sh\n[ "${1%.*}" -gt 30 ] || exec /bin/sleep "$1"\n[ ! -e "$HOME/on-sleep" ] || sh "$HOME/on-sleep"\n',
}


def patched(version=None, web=None, stubs=True, wait=None, token=False):
    """stubs: with a made-up scheduler; on macOS and Linux it is in PATH. wait: so many days in place of two. token: its questions to api.github.com go
    with GitHub's token for this run, which the program itself takes none of (real.py)."""
    t, web = SCRIPT.read_text(encoding='utf-8'), web or world.web
    was = {"$Web = 'https://'": f"$Web = '{web}'{TASKS if stubs else ''}"} if WINDOWS else {'\nWEB=https://\n': f'\nWEB={web}\n'}
    if WINDOWS and stubs:
        was['New-Object -ComObject Schedule.Service'] = 'New-TestScheduler'
    if WINDOWS and stubs:   # a hidden console is not wider than the screen; one that is told its width has room for a whole paragraph
        was['{ try { [Console]::WindowWidth } catch { } }'] = '{ if ($env:SR_WIDTH) { [int]$env:SR_WIDTH } else { [Console]::WindowWidth } }'
    if WINDOWS and (stubs or not os.environ.get('CI')):
        was["'HKCU:\\Environment'"] = f"'HKCU:\\Software\\{KEY}'"
        was["'HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Environment'"] = f"'HKCU:\\Software\\{KEY}\\machine'"
    if stubs:
        was.update({'$SecondTry = 2 ': '$SecondTry = 0 '} if WINDOWS else {'\nSECOND_TRY=2 ': '\nSECOND_TRY=0 '})
        was.update({"$AwayTo = \"$([Environment]::GetFolderPath('LocalApplicationData'))\\Temp\"": '$AwayTo = $env:SR_AWAY'} if WINDOWS else {'\nAWAY=/var/tmp ': '\nAWAY=$SR_AWAY '})
        if not WINDOWS:   # where the folders for a session are
            was['\nRUNS=/run/user\n'] = '\nRUNS=${SR_RUNS-/run/user}\n'
        if not WINDOWS:   # where git may lie although PATH does not say so: see without_git
            was['PATH=$PATH:/opt/homebrew/bin:/usr/local/bin '] = 'PATH=$PATH${SR_PATH-:/opt/homebrew/bin:/usr/local/bin} '
    if wait is not None:
        was.update({'\n$Wait = 2 ': f'\n$Wait = {wait} '} if WINDOWS else {'\nWAIT=2 ': f'\nWAIT={wait} '})
    if token and WINDOWS:
        was['), "$Web$a"\n'] = '), "$Web$a"\n            if ($env:SR_TOKEN -and $q.RequestUri.Host -eq \'api.github.com\') { [void]$q.Headers.TryAddWithoutValidation(\'Authorization\', "Bearer $env:SR_TOKEN") }\n'
    elif token:   # curl sends what this file has to that one host, and to no other
        was['-A "$NAME" "$@"'] = '-A "$NAME" ${SR_NETRC:+--netrc-file "$SR_NETRC"} "$@"'
    for k, v in was.items():
        assert t.count(k) == 1, k
        t = t.replace(k, v)
    if stubs:   # a copy of all that is said for good
        was = {'    if ($OfQuestion) { Add-Drawn': '    if ($env:SR_SAID -and -not $OfQuestion) { [IO.File]::AppendAllText($env:SR_SAID, $text) }\n    if ($OfQuestion) { Add-Drawn'} if WINDOWS else {
            '\n    note "$@" | show\n}': '\n    [ -z "$SR_SAID" ] || note "$@" >> "$SR_SAID"\n    note "$@" | show\n}'}
        if WINDOWS:   # and a mark for each question, for terminal.py
            was["$Host.UI.Write('> '); $G.Waiting = $true"] = "$Host.UI.Write('> '); if ($env:SR_ASKED) { [IO.File]::AppendAllText($env:SR_ASKED, '?') }; $G.Waiting = $true"
        # and something that happens, once, between the writing of a skill's state and its putting in place
        was.update({'    Move-Over "$file.new" $file\n': '    if ($X.Folder -ne $Itself -and (Test-Path -LiteralPath ($once = "$env:USERPROFILE\\on-save.cmd"))) { Move-Item -Force -LiteralPath $once -Destination "$env:USERPROFILE\\once.cmd"; & "$env:USERPROFILE\\once.cmd" | Out-Null }\n    Move-Over "$file.new" $file\n'} if WINDOWS else {
            ' = end ] && mv -f "$S/state.new" "$S/state" ||': ' = end ] && { [ "$S" = "$ITSELF" ] || [ ! -e "$HOME/on-save" ] || { mv "$HOME/on-save" "$HOME/once"; sh "$HOME/once" > /dev/null; }; } && mv -f "$S/state.new" "$S/state" ||'})
        for k, v in was.items():
            assert t.count(k) == 1, k
            t = t.replace(k, v)
    if version:
        t = re.sub(r"(?m)^(\$Version = '|VERSION=)[\d.]+", lambda m: m[1] + version, t, count=1)
    return t


def program(version=None):
    p = WORK / f'program{version or ""}' / SCRIPT.name
    if not p.exists():
        p.parent.mkdir(exist_ok=True)
        p.write_text(patched(version), encoding='utf-8', newline='\n')
    return p


if not WINDOWS:
    (WORK / 'bin').mkdir()
    for n, t in STUBS.items():
        (WORK / 'bin' / n).write_text(t)
        (WORK / 'bin' / n).chmod(0o755)
    for n in 'awk', 'sh':   # another one than the system's
        if os.environ.get(n.upper()):
            (WORK / 'bin' / n).symlink_to(shutil.which(os.environ[n.upper()]))


# without a program of this name that this computer has: it would be found before the one of the made-up home
PATH = os.pathsep.join(d for d in os.environ['PATH'].split(os.pathsep) if d and not any(os.path.exists(os.path.join(d, NAME + end)) for end in ('', '.cmd')))
MOVED = {'CLAUDE_CONFIG_DIR', 'CODEX_HOME', 'AUTOHAND_HOME', 'GROK_HOME', 'HERMES_HOME', 'OPENCLAW_STATE_DIR', 'QWEN_HOME', 'REASONIX_HOME', 'VIBE_HOME'}


class Home:
    count = 0

    def __init__(self):
        Home.count += 1
        self.number = Home.count
        world.fresh()
        self.dir = WORK / f"home {Home.count} [1] & 50% it's Дом"
        self.dir.mkdir()
        self.away = WORK / f'away{Home.count}'   # stands for the computer's folder for temporary files, where what is in the way is moved to
        self.away.mkdir()
        self.root = self.dir / f'.{NAME}'
        self.out, self.code, self.errors = '', 0, ''
        self.also = {}   # more variables for every start

    def path(self, *parts):
        return self.dir.joinpath(*parts)

    def put(self, folder, files, name='demo', eol=None):
        d = self.path(folder, name) if name else self.path(folder)
        for f, v in files.items():
            if v is None:
                continue
            run = isinstance(v, tuple)
            v = v[1] if run else v
            (d / f).parent.mkdir(parents=True, exist_ok=True)
            (d / f).write_bytes(v if isinstance(v, bytes) else (v.replace('\n', eol) if eol else v).encode())
            if world.shift:   # else the time of the disk stays: one that is set is rounded, and may come before that of a file written just before
                os.utime(d / f, (world.now(),) * 2)   # by the clock of the hosts
            if run:
                (d / f).chmod(0o755)
        return d

    def env(self):
        e = {k: v for k, v in os.environ.items() if not k.startswith('XDG_') and not k.lower().endswith('_proxy') and k not in MOVED | {'SUDO_USER'}} | {'SR_AWAY': str(self.away)}
        if WINDOWS:
            seven = pathlib.Path(shutil.which('pwsh') or r'C:\Program Files\PowerShell\7\pwsh.exe').resolve().parent / 'Modules'
            e.update(USERPROFILE=str(self.dir), PSModulePath=str(seven), PATH=PATH)
        else:
            e.update(HOME=str(self.dir), PATH=f'{WORK / "bin"}:{PATH}', SHELL='/bin/sh')   # one whose files are not edited
            e.pop('ZDOTDIR', None)
        return e | self.also

    def installed(self):
        return self.root / '.program' / SCRIPT.name if WINDOWS else self.root / SCRIPT.name

    def cmd(self, *args, script=None):
        if not script:
            script = self.installed() if self.installed().exists() else program()
        return [*(POWERSHELL + ['-File'] if WINDOWS else ['sh']), str(script), *args]

    def do(self, *args, script=None, env=None):
        r = subprocess.run(self.cmd(*args, script=script), env={**self.env(), **(env or {})}, cwd=WORK, stdin=subprocess.DEVNULL,
                           capture_output=True, **({} if WINDOWS else {'start_new_session': True}))
        self.code, self.out = r.returncode, (r.stdout + r.stderr).decode('utf-8', 'replace').replace('\r\n', '\n')
        self.errors = r.stderr.decode('utf-8', 'replace').replace('\r\n', '\n')
        quiet(self.out)
        return self.out

    def talk(self, *answers, args=(), script=None, env=None, columns=300, cmd=None, some_stay=False, some_unasked=False):
        """At a terminal; returns all that was written there, the answers included. An answer is what is typed, or row('Choose all'), by the text of the rows.
        A question without an answer gets Esc. The program has to end by itself, and to ask for every answer that is given here, unless some_unasked. TERM=dumb: on Windows only the end can
        be read, so nothing is replaced there but in the scenarios about that. some_stay: lines of a question may stay, of others none may go."""
        said = WORK / 'said'   # all that the program has said for good
        said.write_bytes(b'')
        self.out = terminal.play(cmd or self.cmd(*args, script=script), answers, {**self.env(), 'TERM': 'dumb' if WINDOWS else 'xterm', 'SR_SAID': str(said), **({'SR_WIDTH': str(columns)} if columns > 120 else {}), **(env or {})}, WORK, columns)
        self.code = self.out.code
        quiet(self.out)
        if not self.out.ended:
            check('the dialogue ends by itself', False, self.out.screens[-1])
        if self.out.unasked and not some_unasked:
            check('every answer is asked for', False, (self.out.unasked, self.out.screens[-1]))
        for pieces, screen in self.out.unfound:
            check(f'each of these names one row of the question: {pieces}', False, screen)
        for at, what, screen in self.out.wrong:
            if not some_stay or 'has been touched' in what:
                check(f'the screen keeps to its rules, at question {at}: {what}', False, screen)
        plain = lambda s: re.sub(r'\x1b\[\d*m|[\s\x01\x02\x1f]', '', s)
        last = plain(self.out.screens[-1])
        for line in said.read_text(encoding='utf-8').splitlines():
            if plain(line) not in last:
                check('what was said for good is still on the screen at the end', False, (line, self.out.screens[-1]))
        return self.out

    def when(self, what, *args, after=0):
        """Starts the program with these arguments whenever it pauses between two attempts ('sleep'), or once, when it has written the state of a skill and not yet put it in place ('save'):
        the first time, or after so many"""
        f = self.path(f'on-{what}' + '.cmd' * WINDOWS)
        line = subprocess.list2cmdline(self.cmd(*args)).replace('%', '%%') if WINDOWS else shlex.join(self.cmd(*args))
        for i in reversed(range(after + 1)):
            (self.path(f'on-{what}.{i}') if i else f).write_text('@chcp 65001 >nul\n@' * WINDOWS + line + '\n', encoding='utf-8')
            line = f'ren "%~dp0on-{what}.{i}" on-{what}.cmd' if WINDOWS else f'mv "$HOME/on-{what}.{i}" "$HOME/on-{what}"'   # what is there before it only brings it
        return f

    def state(self, name='demo'):
        f = self.root / name / 'state'
        if not f.exists():
            return None
        s = {k: [] for k in ('dir', 'other', 'file', 'now', 'had', 'edit', 'wrong')}
        for left in reversed(range(100)):
            try:
                text = f.read_text(encoding='utf-8')
                break
            except PermissionError:   # Windows: a start that is going on puts it in place at this very moment
                if not left:
                    raise
                time.sleep(0.02)
        for line in text.splitlines()[1:]:
            k, _, v = line.partition(' ')
            if k in s and isinstance(s[k], list):
                s[k].append(v)
            else:
                s[k] = v
        return s

    def edit(self, name='demo', **changes):
        f = self.root / name / 'state'
        t = f.read_text(encoding='utf-8')
        for k, v in changes.items():
            t = re.sub(rf'(?m)^{k} .*$', lambda m: f'{k} {v}', t)
        f.write_text(t, encoding='utf-8', newline='\n')

    def daily(self, days=1, name='demo'):
        """So many days later: what the scheduler starts."""
        world.later(days)
        self.edit(name, day='2000-01-01')
        if (self.root / '.program/state').exists():
            self.edit('.program', day='2000-01-01')
        return self.do('run', name)

    def has(self, folder, files, name='demo'):
        d = self.path(folder, name)
        return all((d / f).is_file() and (d / f).read_bytes() == (v[1] if isinstance(v, tuple) else v).encode() if v is not None else not (d / f).exists()
                   for f, v in files.items())

    def moved(self, folder=None, name='demo'):
        """What has been moved to the folder for temporary files, out of this folder or of all: {file: text}"""
        place = '*' if folder is None else re.sub(r'/\.*', '-', f'{folder}/{name}'.lstrip('.')) + '*'
        return {f.relative_to(d).as_posix(): f.read_bytes().decode('utf-8', 'replace').replace('\r\n', '\n') for d in self.away.glob(f'*/{place}') for f in d.rglob('*') if not f.is_dir()}

    def note(self, folder, name='demo'):
        f = self.path(folder, name, NOTE)
        return f.read_text(encoding='utf-8') if f.exists() else ''

    def noted(self, folder, *files, name='demo'):
        """Have just these been moved out of the folder, and does the note there say so?"""
        places = re.findall('(?m)^is now in (.*)$', self.note(folder, name))
        there = {f.relative_to(p).as_posix() for p in map(pathlib.Path, places) for f in p.rglob('*') if not f.is_dir()}
        return set(files) == there == set(self.moved(folder, name))

    def tells(self, folder, *files, name='demo'):
        """Does the last answer say that these have been moved out of the folder, and to where?"""
        said, place = re.findall("(?m)Moved out of the skill's folder in [^:]*: (.*?)[.] Now in (.*), until the system clears it", self.out), re.sub(r'/\.*', '-', f'{folder}/{name}'.lstrip('.'))
        return sorted(files) in [sorted(names.split(', ')) for names, where in said if pathlib.Path(where.strip('"')).name.startswith(place)]   # each system sorts them in its own way

    def sleeps(self, name='demo'):
        """Somebody disables its task in the system's scheduler."""
        for task in self.tasks():
            if task.startswith(f'{NAME}.{name}'):
                self.path('.tasks-off').mkdir(exist_ok=True)
                self.path('.tasks-off', task).write_text('')

    def tasks(self):
        d = self.path('.tasks')
        return sorted(p.name for p in d.iterdir()) if d.exists() else []


KEPT = {}   # what made_once has set up in this process


def made_once(build, *args):
    """A home as build(home, *args) sets it up, with the stand-in's repositories: set up once in a process, then copied. For a scenario that is not about the
    setting up, which is the dearest thing the program does. What build does depends on its arguments alone; it ends well and leaves no link and nothing moved
    away. Nothing counts as asked of the hosts yet."""
    key = build.__code__.co_filename, build.__code__.co_firstlineno, repr(args)
    h = Home()
    if key not in KEPT:
        build(h, *args)
        assert not h.code and not list(h.away.iterdir()), (h.code, h.out)
        kept = WORK / f'kept{len(KEPT)}'
        shutil.copytree(h.dir, kept / 'home', symlinks=True)
        KEPT[key] = h.number, h.out, kept / 'home', world.keep(kept / 'hosts')
    else:
        number, out, home, hosts_then = KEPT[key]
        was, now = f'home {number} ', f'home {h.number} '   # every path in the copy begins with the home's
        shutil.copytree(home, h.dir, symlinks=True, dirs_exist_ok=True)
        for f in h.dir.rglob('*'):
            if f.is_symlink():
                to = os.readlink(f).replace(was, now)
                f.unlink()
                f.symlink_to(to)
            elif f.is_file() and '.git' not in f.parts:
                data = f.read_bytes()
                new = data.replace(was.encode(), now.encode()).replace(was.encode('utf-16-le'), now.encode('utf-16-le'))
                if new != data:
                    f.write_bytes(new)
        world.take_back(hosts_then)
        h.code, h.out = 0, out.replace(was, now)
    world.asked.clear()
    world.left = 60
    return h


def v1_on(h, ago):
    two_versions(ago)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)


def v1_enabled(ago):
    """h, r: a home with V1 in the shared folder, enabled from PAGE when V2 was so many days old; made once."""
    return made_once(v1_on, ago), world.names['github.com', 'maker/skills']


def from_page(h, files, folders):
    world.repo('maker/skills', under('skills/demo', files), age=50)
    for f in folders:
        h.put(f, files)
    h.do(*(('enable', PAGE) if folders else ('install', PAGE, 'universal')))


def set_up(files, *folders):
    """A home with the skill of PAGE, published 50 days ago with these files: installed into the shared folder, or enabled where it lies in these; made once."""
    return made_once(from_page, files, folders)


def md(name, *lines):
    return f'---\nname: {name}\ndescription: about {name}\n---\n' + ''.join(x + '\n' for x in lines)


def by_gh(text, repo, path, tree):
    """What `gh skill` (2.102.0) makes of a SKILL.md: the head is written anew, sorted and with the origin in it, and the blank line after it goes. Only for heads of plain entries"""
    _, head, rest = text.split('---\n', 2)
    origin = f"""metadata:
    github-path: {path}
    github-ref: refs/heads/main
    github-repo: https://github.com/{repo}
    github-tree-sha: {tree}
"""
    return '---\n' + ''.join(sorted([*head.splitlines(True), origin])) + '---\n' + rest.lstrip('\n')


ODD = 'data/odd {,} #%20 & \'é\'.txt' if WINDOWS else 'data/odd {,} "q" #%20 & \'é\' <b>.txt'
V1 = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'same.txt': 'same\n', 'gone/a.txt': 'leaves\n', 'gone/b.txt': 'leaves too\n', ODD: 'odd\n', 'empty': ''}
V2 = {'SKILL.md': md('demo', 'one', 'two', 'three', 'four'), 'tool.sh': ('run', 'echo hi\n'), 'gone/a.txt': None, 'gone/b.txt': None, ODD: 'odd two\n'}
PAGE = 'https://github.com/maker/skills/tree/main/skills/demo'
LATER = {**V1, **V2}


# How an answer begins, for a skill of PAGE.
NOW, BEFORE = 'Done. Automatic updates are enabled now, from GitHub: maker/skills.', 'automatic updates had been enabled before, from GitHub: maker/skills.'


def under(folder, files):
    return {f'{folder}/{k}' if folder else k: v for k, v in files.items()}


def two_versions(ago=0, host='github.com', folder='skills/demo', repo='maker/skills'):
    r = world.repo(repo, {**under(folder, V1), 'README.md': 'x'}, host=host)
    if ago is not None:
        r.push(under(folder, V2), ago=ago)
    return r


# ---- Scenarios ----
@scenario
def answers_by_the_text_of_rows():
    """What terminal.row() types. The tests' own, no script is started."""
    screen = ['$ skill-refresher', 'Skills:', '  -1) Back (or Esc)', '   1) demo', '   2) demo-two (Universal) ENABLED', '   3) Choose', '      all of them', 'Which?', '> ']
    for pieces, typed in (('demo',), '1'), (('demo-two',), '2'), (('Choose all', 'Back'), '3 -1'), (('o',), None), (('not there',), None):
        check(f'{pieces}: {typed}', terminal.numbers(pieces, screen) == typed, terminal.numbers(pieces, screen))
    check('the rows of a question that has been answered are not counted', terminal.numbers(('demo',), screen + ['> 1', '   4) demo', '> ']) == '4')


@scenario
def choose_all_leaves_links_out():
    h = Home()
    for n in 'demo', 'second':
        world.repo(f'maker/{n}', {'SKILL.md': md(n, 'x')}, age=50)
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    world.catalogue = [('demo', 'maker/demo', 300), ('second', 'maker/second', 300)]
    lies = h.put('work', {'SKILL.md': md('linked', 'x')}, 'linked')   # in a checkout of several skills
    subprocess.run(['git', 'init', '-q', str(h.path('work'))], check=True)
    link(h.path(AGENTS, 'linked'), lies)
    out = h.talk(row('Choose all'), '2')
    check('"Choose all" leaves out what is only a link to where somebody develops it, and says so', '\nLeft out: linked, a link to where somebody develops it.\n' in out
          and h.state() and h.state('second') and not h.state('linked') and h.has('work', {'SKILL.md': md('linked', 'x')}, 'linked'), out)


@scenario
def a_list_in_pages():
    # GitLab names a hundred files at a time; and 200 files are ten times as many as are asked for at once.
    many = {'SKILL.md': md('demo', 'x'), **{f'lib/{i:03}.txt': f'{i}\n' for i in range(199)}}
    h = Home()
    world.repo('maker/skills', under('skills/demo', many), age=50, host='gitlab.com')
    h.do('install', 'https://gitlab.com/maker/skills/-/tree/main/skills/demo', 'universal')
    got = collections.Counter(world.downloads())
    twice = [a for a, n in got.items() if n > 1 and not a.endswith('/SKILL.md')]   # SKILL.md is also read beforehand
    check('a folder of 200 files on GitLab: all are there, and none was asked for twice', h.code == 0 and h.has(AGENTS, many) and len(got) == 200 and not twice, (len(got), twice, h.out))

    # GitHub names all of a folder at once: no second page is asked for, however many files there are.
    many = {'SKILL.md': md('demo', 'x'), **{f'lib/{i:04}.txt': f'{i}\n' for i in range(1000)}}
    h = Home()
    world.repo('maker/skills', under('skills/demo', many), age=50)
    h.put(AGENTS, many)
    h.do('enable', PAGE)
    trees = [a for a in world.asked if '/git/trees/' in a]
    check('1001 files on GitHub: their list is one question, and nothing is downloaded', h.code == 0 and h.state() and len(trees) <= 2 and 'page=' not in ''.join(trees) and not world.downloads(), (trees[:3], world.downloads()[:3], h.out))


@scenario
def a_version_waits():
    h, r = Home(), two_versions()
    h.put(AGENTS, V1)
    h.put(CODEX, V1)
    h.path('.claude').mkdir()
    own = h.put(AGENTS, {'config.json': 'mine', 'data/notes.txt': 'mine too', 'gone/b.txt': 'changed by me'})
    h.do('enable', PAGE)
    check('a new version is noted, not installed', h.code == 0 and h.has(AGENTS, {'SKILL.md': V1['SKILL.md']}) and h.state()['waiting'] and not h.state()['version'], h.out)
    check('it is said until when it waits', 'waits until' in h.out, h.out)
    check('a task is made', len(h.tasks()) == 1 and 'demo' in h.tasks()[0], h.tasks())
    check('nothing of it was downloaded', not any(r.head in a for a in world.downloads()), world.downloads())
    before = h.state()
    world.asked.clear()
    h.do('run', 'demo')
    check('a second start on the same day asks nobody', not world.asked and h.state() == before)
    h.daily(1.8)
    check('it still waits before its days are over', h.has(AGENTS, {'tool.sh': None}) and not world.downloads(), world.downloads())
    h.daily(0.19)
    check('with one check a day, a few minutes earlier than the day before, two days are over at the second one: it is installed everywhere', h.has(AGENTS, {k: v for k, v in LATER.items() if k != 'gone/b.txt'}) and h.has(CODEX, LATER), h.state())
    check('files of the user\'s own stay', (own / 'config.json').read_text() == 'mine' and (own / 'data/notes.txt').read_text() == 'mine too')
    check('a leftover of the old version that was edited stays', (own / 'gone/b.txt').read_text() == 'changed by me')
    check('an emptied folder goes', not h.path(CODEX, 'demo/gone').exists())
    check('only what differs was downloaded', len([a for a in world.downloads() if r.head in a]) == 3 and not any('same.txt' in a for a in world.downloads()), world.downloads())
    check('no trace of the work is left', not list(h.dir.rglob(f'.{NAME}')) [1:], list(h.dir.rglob(f'.{NAME}')))
    check('a program without the skill does not get it', not h.path(CLAUDE).exists())
    if not WINDOWS:
        check('the run bit is set', os.access(own / 'tool.sh', os.X_OK) and not os.access(own / 'same.txt', os.X_OK))
    r.push({'other.txt': 'elsewhere'})
    h.daily()
    check('a change elsewhere in the repository is not a version', not h.state()['waiting'])
    world.asked.clear()
    h.daily()
    check('a day without news costs one request', [a for a in world.asked if NAME not in a] == ['github.com/maker/skills.git/git-upload-pack'], world.asked)
    r.push({'skills/demo/new.txt': '3'})
    h.daily(0.1)
    h.daily(1.5)
    r.push({'skills/demo/new.txt': '4'})
    h.daily(0.4)
    check('another version starts the wait anew', h.has(AGENTS, {'new.txt': None}))
    h.daily(1.5)
    check('and it is still waiting a day and a half later', h.has(AGENTS, {'new.txt': None}))
    h.daily(0.4)
    check('then comes the later of the two', h.has(AGENTS, {'new.txt': '4'}))
    h.path(CODEX, 'demo/same.txt').write_text('mine')
    h.path(AGENTS, 'demo/same.txt').write_bytes(bytes(5))
    r.push({'skills/demo/new.txt': '5'})
    h.daily()
    h.daily(2.1)
    check('an edited file that the author has not changed stays, one of zero bytes is put right with the next version', h.has(CODEX, {'same.txt': 'mine', 'new.txt': '5'}) and h.has(AGENTS, {'same.txt': 'same\n'}))


@scenario
def the_wait_by_the_log():
    """For how many days a version has been there without a break the log of the host tells, not the program's first look."""
    log = lambda asked: re.search(r'HEAD@\{\d+\.days', urllib.parse.unquote(asked)) or '/events' in asked

    def published(host):
        r = world.repo('maker/skills', {**under('skills/demo', V1), 'README.md': 'w'}, host=host)
        r.push({'README.md': 'x'}, ago=50)   # else the log of Codeberg does not tell whether the branch is new
        return r

    def is_on(host='github.com'):
        h, r = Home(), published(host)
        h.put(AGENTS, V1)
        h.do('enable', f'https://{host}/maker/skills{TREE[host]}skills/demo')
        check('(it is on)', h.state() and h.state()['version'], h.out)
        r.push({'README.md': 'y'})
        h.daily()
        return h, r
    for host in TREE:
        h, r = is_on(host)
        r.push(under('skills/demo', V2))
        world.later(1)
        r.push({'README.md': 'z'})
        world.asked.clear()
        h.daily(4)
        check(f'{host}: one that came and lay there while the computer was off is put in at the first check', h.has(AGENTS, LATER) and not h.state()['waiting'], h.state())
        check(f'{host}: that costs one counted question more than another version', host != 'github.com' or len(counted()) == 2, world.asked)
        r.push({'skills/demo/new.txt': '1'})
        h.daily(1.2)
        check(f'{host}: one of yesterday waits the day that is left', h.state()['waiting'] and h.has(AGENTS, {'new.txt': None}), h.state())
        world.asked.clear()
        h.daily(0.8)
        check(f'{host}: and the log is not asked again', h.has(AGENTS, {'new.txt': None}) and not [a for a in world.asked if log(a)], world.asked)
        h.daily(0.1)
        check(f'{host}: then it comes', h.has(AGENTS, {'new.txt': '1'}), h.state())
        for n in '234':
            r.push({'skills/demo/new.txt': n})
            h.daily(7)
            check(f'{host}: a version every week and a start every week: each comes', h.has(AGENTS, {'new.txt': n}), h.state())
        # Hacked, taken back, and hacked again.
        for how in 'a commit', 'force':
            for new in False, True:
                h, r = (Home(), published(host)) if new else is_on(host)
                good = r.head
                r.push({'skills/demo/new.txt': 'evil'})
                world.later(1)
                if how == 'force':
                    r.log.append((world.now(), good))
                    hosts.git(r.dir, 'update-ref', 'refs/heads/main', good)
                    r.files['skills/demo/new.txt'] = None
                else:
                    r.push({'skills/demo/new.txt': None})
                world.later(1)
                r.push({'skills/demo/new.txt': 'evil'})
                world.later(0.5)
                if new:
                    h.put(AGENTS, V1)
                    h.do('enable', f'https://{host}/maker/skills{TREE[host]}skills/demo')
                else:
                    h.daily(0)
                waits = lambda: h.has(AGENTS, {'new.txt': None}) and (h.state() or {}).get('waiting')
                check(f'{host}: taken back by {how} yesterday and there again: it waits' + (' when it is enabled, too' if new else ''), waits(), f'{h.out} {h.state()}')
                h.daily(1.5)
                check(f'{host}: for all its days', waits(), h.state())
                h.daily(0.4)
                check(f'{host}: and no longer', h.has(AGENTS, {'new.txt': 'evil'}), h.state())
        # The log says nothing.
        for what in (503, b'down'), (429, b'slow down'), (404, b''):
            h, r = is_on(host)
            world.instead = lambda asked: what if log(asked) else None
            r.push(under('skills/demo', V2))
            h.daily(5)
            check(f'{host}: the log answers {what[0]}: it waits from now on', h.code == 0 and h.state()['waiting'] and h.has(AGENTS, V1) and not h.state()['error'], h.state())
            world.instead = None
            h.daily(1.8)
            check(f'{host}: as long as another', h.has(AGENTS, V1), h.state())
            h.daily(0.1)
            check(f'{host}: and no longer', h.has(AGENTS, LATER), h.state())
        # A branch beside the main one has had a hacked version for long, since before our last look or after it, and becomes the main one. GitLab's log goes by the name.
        for gap in 1 / 24, 1, 3:
            for ago in 40, gap:
                h, r = is_on(host)
                r.others.append((world.now() - 60, r.head, 'side'))   # made from the main one before our last look: then both had the same
                world.later(gap + 0.01)
                r.push(under('skills/demo', V2), ago=ago, to='side')
                r.switch('side')
                world.asked.clear()
                h.daily(0)
                after = f'{host}: a branch that has had the version for {ago:.2f} days is the main one, {gap:.2f} days after the last look'
                check(f'{after}: it waits from now', h.has(AGENTS, V1) and h.state()['waiting'] and abs(int(h.state()['seen']) - world.now()) < 60 and h.state().get('main') == 'side', h.state())
                check(f'{after}: the log is not asked', not [a for a in world.asked if log(a)], world.asked)
        h.daily(1.8)
        check(f'{host}: for all its days', h.has(AGENTS, V1), h.state())
        h.daily(0.1)
        check(f'{host}: and no longer', h.has(AGENTS, LATER), h.state())
        r.push({'skills/demo/new.txt': 'n'})
        h.daily(3)
        check(f'{host}: the next version of that branch comes by the log again', h.has(AGENTS, {'new.txt': 'n'}), h.state())
        # The main branch only has another name now; or the state does not tell which one it was.
        for what in 'renamed', 'not known':
            h, r = is_on(host)
            r.push(under('skills/demo', V2))
            world.later(3)
            r.rename('trunk') if what == 'renamed' else h.edit(main='')
            h.daily(0)
            check(f'{host}: the main branch is {what}: the version waits from now', h.has(AGENTS, V1) and h.state()['waiting'] and abs(int(h.state()['seen']) - world.now()) < 60, h.state())
    # The day of the first question that gets no answer ends the count.
    h, r = is_on()
    h.do('enable', 'demo', '--safe-days', '7')
    r.push(under('skills/demo', V2))
    world.instead = lambda asked: (503, b'down') if 'HEAD@{4.days' in asked else None
    h.daily(9)
    world.instead = None
    h.daily(3.8)
    check('of nine days three are known: four are left', h.has(AGENTS, V1), h.state())
    h.daily(0.1)
    check('and not more', h.has(AGENTS, LATER), h.state())
    # What a merge brings in may bear any date: the files themselves decide.
    h, r = is_on()
    world.later(2)
    r.push(under('skills/demo', V2))
    feed = lambda asked: re.search(r'/commits/[^/]+/skills/demo\.atom', asked)
    world.instead = lambda asked: (200, b'<entry><id>tag:github.com,2008:Grit::Commit/' + b'a' * 40 + b'</id></entry>') if feed(asked) else None
    h.daily(0.5)
    check('the feed names one and the same commit for every day, but the files were others: it waits', h.state()['waiting'] and h.has(AGENTS, V1), h.state())
    world.instead = None
    h.daily(1.8)
    check('for all its days', h.has(AGENTS, V1), h.state())
    # A main branch made anew answers with its oldest state.
    h, r = is_on()
    r.new_branch(under('skills/demo', V2))
    h.daily(1.5)
    check('a branch made anew yesterday: it has been there for a day, not for two', h.has(AGENTS, V1) and h.state()['waiting'], h.state())
    h.daily(0.8)
    check('one is left', h.has(AGENTS, V1), h.state())
    h.daily(0.1)
    check('and no more', h.has(AGENTS, V2), h.state())
    # Changed first, moved later: it is the same version.
    h, r = is_on()
    r.push(under('skills/demo', V2))
    world.later(3)
    r.push({**under('skills/demo', {k: None for k in {**V1, **V2}}), **under('new/demo', LATER)})
    h.daily(1.5)
    check('one that has been moved since is as old as it is', h.has(AGENTS, LATER) and h.state()['path'] == 'new/demo', h.state())
    # A skill that is the whole repository.
    h, r = Home(), world.repo('maker/demo', V1)
    h.put(AGENTS, V1)
    h.do('enable', 'https://github.com/maker/demo')
    r.push(V2)
    h.daily(5)
    check('a repository that is one skill', h.has(AGENTS, LATER), h.state())


@scenario
def the_first_update():
    h, r = v1_enabled(5)
    check('a version that has stood long enough comes at once', h.has(AGENTS, LATER) and 'Brought to the latest version: Universal.' in h.out, h.out)
    h, r = Home(), two_versions(ago=5, host='gitlab.com', repo='group/sub/skills')
    h.put(AGENTS, V1)
    h.do('enable', 'https://gitlab.com/group/sub/skills/-/tree/main/skills/demo')
    check('on GitLab too: its list of pushes tells it', h.has(AGENTS, LATER), h.out)
    h = Home()
    r = world.repo('group/skills', under('skills/demo', V1), host='gitlab.com', stars=0)
    r.push(under('skills/demo', V2), ago=5)
    h.put(AGENTS, V1)
    h.do('enable', 'https://gitlab.com/group/skills/-/tree/main/skills/demo')
    check('if the list tells nothing, the first one waits', h.has(AGENTS, V1) and 'waits until' in h.out, h.out)
    h.daily(2.1)
    check('and comes when its days are over', h.has(AGENTS, LATER), h.state())
    h = Home()
    r = two_versions(ago=5, host='gitlab.com')
    r.push({'skills/demo/new.txt': 'n'}, ago=1, dated=50)
    h.put(AGENTS, V1)
    h.do('enable', 'https://gitlab.com/maker/skills/-/tree/main/skills/demo')
    check('a forged date in the commit does not help there', h.has(AGENTS, {'new.txt': None}) and 'waits until' in h.out, h.out)
    h, r = Home(), two_versions(ago=5, host='codeberg.org')
    h.put(AGENTS, V1)
    h.do('enable', 'https://codeberg.org/maker/skills/src/branch/main/skills/demo/SKILL.md')
    check('on Codeberg it comes at once', h.has(AGENTS, LATER), h.out)
    h = Home()
    r = world.repo('maker/skills', age=1)
    r.push(under('skills/demo', V1), ago=1)
    r.push(under('skills/demo', {'x': 'y'}), ago=1)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    check('a repository younger than the wait does not pass for an old one', h.has(AGENTS, {'x': None}) and 'waits until' in h.out, h.out)
    h, r = Home(), two_versions(ago=1)
    h.put(AGENTS, V1)
    h.do('enable', PAGE, '--safe-days', '0')
    check('--safe-days 0 does not wait', h.has(AGENTS, LATER), h.out)
    h = Home()
    r = two_versions(ago=5)
    h.put(AGENTS, V1, eol='\r\n')
    h.do('enable', PAGE)
    check('a copy with the line ends of Windows is recognised, its leftovers too', h.has(AGENTS, LATER), h.out)


@scenario
def cut_short():
    h, r = Home(), two_versions(ago=5)
    h.put(AGENTS, V1)
    h.put(CODEX, V1)
    h.do('enable', PAGE)
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two', 'three', '5'), 'skills/demo/a.txt': 'a', 'skills/demo/b.txt': 'b', 'skills/demo/same.txt': None})
    h.daily()
    # As if the power had gone after the first of the files: the state says what was to be done, one folder has a part of it.
    third = r.head
    s = h.root / 'demo/state'
    kept = s.read_bytes()
    h.daily(2.1)
    done = h.state()
    check('(the version was installed)', h.has(AGENTS, {'a.txt': 'a', 'same.txt': None}))
    for d in (AGENTS, CODEX):
        wipe(h.path(d, 'demo'))
        h.put(d, LATER)
    h.put(AGENTS, {'a.txt': 'a', f'.{NAME}/1': 'half'})   # as version 0.8.1 and those before it left it
    text = kept.decode()
    text = re.sub('(?m)^(waiting|waiting_at) .*$', r'\1 ', text)
    text = re.sub('(?m)^version .*$', f'version {done["version"]}', text)
    text = re.sub('(?m)^version_at .*$', f'version_at {third}', text)
    text = re.sub('(?m)^dir ok -', 'dir new ?', text)
    text = re.sub('(?m)^file \\d+ ', 'had - ', text).replace('\nend\n', '\n' + ''.join(f'file {f}\n' for f in done['file']) + 'end\n')
    s.write_bytes(text.encode())
    r.push({'skills/demo/a.txt': 'newer still'})
    h.daily()
    check('what was cut short is finished, though a newer version has come out', h.has(AGENTS, {'a.txt': 'a', 'b.txt': 'b', 'same.txt': None}) and h.has(CODEX, {'a.txt': 'a', 'same.txt': None}), h.state())
    check('and the newer one waits', bool(h.state()['waiting']))
    check('nothing of the work is left', not h.path(AGENTS, 'demo', f'.{NAME}').exists())
    # A run that is really killed, while it downloads.
    r.push({f'skills/demo/many/{i}.txt': str(i) for i in range(5)})
    h.daily()
    world.later(2.1)
    h.edit(day='2000-01-01')
    killed = threading.Event()
    p = subprocess.Popen(h.cmd('run', 'demo'), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def kill(what):
        if '/many/3' in what and not killed.is_set():
            p.kill()
            killed.set()
    world.hook = kill
    p.wait()
    world.hook = None
    time.sleep(1)
    check('(the run was killed)', killed.is_set() and h.has(AGENTS, {'many/0.txt': None}))
    h.do('run', 'demo')
    check('the next start finishes it on the same day', h.has(AGENTS, {f'many/{i}.txt': str(i) for i in range(5)}), h.state())


@scenario
def versions_that_are_refused():
    bad = {'without a SKILL.md': {'SKILL.md': None}, 'with a link': {'more': ('link', '../../../secret')}, 'with a submodule': {'sub': ('module', '1' * 40)},
           'with a Git LFS pointer': {'big.bin': 'version https://git-lfs.github.com/spec/v1\noid sha256:0\nsize 1\n'},
           'with a backslash in a name': {'a\\b.txt': 'x'}, 'with a line break in a name': {'a\ndays 0\nb.txt': 'x'},
           'with a space at the start of a name': {' a.txt': 'x'}}
    if WINDOWS:
        bad.update({'with a name that Windows cannot have': {'what?.txt': 'x'}, 'with the name of a device': {'docs/nul.txt': 'x'}, 'with a point at the end': {'dir./x': 'x'}})
    if WINDOWS or MAC:
        bad['with two names that differ in case'] = {'Same.txt': 'x'}
    for what, change in bad.items():
        h, r = Home(), two_versions(None)
        h.put(AGENTS, V1)
        h.do('enable', PAGE)
        r.push(under('skills/demo', {**change, 'tool.sh': 'x'}))
        h.daily()
        h.daily(2.1)
        check(f'a version {what} is not installed', h.has(AGENTS, {**V1, 'tool.sh': None}) and h.state()['refused'], h.state())
        check('(the days are as they were)', h.state()['days'] == '2')
        world.asked.clear()
        h.daily()
        check('and is not asked for again', len([a for a in world.asked if NAME not in a]) == 1 and 'cannot be installed' in h.do('status'), h.out)
        r.push(under('skills/demo', {**{k: None for k in change if k != 'SKILL.md'}, 'SKILL.md': V2['SKILL.md'], 'tool.sh': 'x'}))
        h.daily()
        h.daily(2.1)
        check('the next good one is', h.has(AGENTS, {'SKILL.md': V2['SKILL.md'], 'tool.sh': 'x'}), h.state())


@scenario
def the_skill_is_gone():
    h, r = v1_enabled(5)
    r.push(under('skills/demo', {k: None for k in LATER}))
    h.daily()
    check('a skill removed by its author stays as it is', h.has(AGENTS, LATER) and h.code == 0 and h.tasks())
    check('status says so', 'removed it' in h.do('status'), h.out)
    REASON = 'there is no such skill at GitHub: maker/skills, folder skills/demo: its author has removed it, or has moved it and it is not certain where. Nothing was changed.'
    was = h.state()
    h.path('.claude').mkdir()
    for programs in (), ('claude-code',), ('--for-all',):
        h.do('install', PAGE, *programs)
        check(f'install {" ".join(programs) or "without programs"} refuses with the reason', h.code == 1 and h.out == f'{NAME}: {REASON}\n' and h.state() == was, h.out)
    out = h.talk(args=('install', PAGE))
    check('and asks a person nothing', h.code == 1 and REASON in out and 'Where to install' not in out, out)
    r.push({'skills/demo/README.md': 'moved out'})
    h.do('install', PAGE)
    check('the folder is there, but no skill in it: the same', h.code == 1 and h.out == f'{NAME}: the folder skills/demo at GitHub: maker/skills has no SKILL.md, so it is no skill. Nothing was changed.\n', h.out)
    r.push({'skills/demo/README.md': None})
    world.instead = lambda asked: (503, b'down') if re.search(r'git/trees/HEAD\?', asked) else None   # whether it has moved
    h.do('install', PAGE)
    check('no answer is no reason', h.code == 1 and 'did not answer' in h.out and 'removed' not in h.out, h.out)
    world.instead = None
    r.push({k.replace('skills/', 'other/', 1): v for k, v in under('skills/demo', LATER).items()})
    h.do('install', PAGE)
    check('it has only moved: where to install it is asked', h.code == 1 and 'where to install demo? Name the programs' in h.out and 'removed' not in h.out, h.out)
    h.do('install', PAGE, 'claude-code')
    check('and it is installed, although the address is the old one', h.code == 0 and h.has(CLAUDE, LATER) and h.state()['there'] == 'other/demo', (h.out, h.state()))
    wipe(h.path('.claude'))
    r.push(under('other/demo', {k: None for k in LATER}))
    h.daily()
    world.asked.clear()
    h.daily()
    # its SKILL.md is looked at besides, by its headers: a look that was wrong must not stand until the next push
    check('and it costs one counted request a day', len([a for a in world.asked if NAME not in a and not a.endswith('SKILL.md HEAD')]) == 1, world.asked)
    r.push(under('skills/demo', {**LATER, 'back.txt': 'b'}))
    h.daily()
    h.daily(2.1)
    check('if it comes back, it goes on', h.has(AGENTS, {'back.txt': 'b'}), h.state())
    # The repository is renamed, and a stranger takes the name. Only by its number is it known, and the program has not looked since.
    page = 'https://github.com/better/name/tree/main/skills/demo'
    world.rename(r, 'better/name')
    world.names['github.com', 'maker/skills'] = world.repo('stranger/skills', {'README.md': 'x'})
    r.push({**under('skills/demo', {**{k: None for k in LATER}, 'back.txt': None}), **under('other/demo', {**LATER, 'SKILL.md': LATER['SKILL.md'] + 'five\n'})})
    h.path('.claude').mkdir()
    h.do('install', page)
    check('renamed and moved at once: it is found, and it is asked where to install it', h.code == 1 and 'where to install demo?' in h.out and 'removed' not in h.out, h.out)
    h.path('.claude').rmdir()
    r.push(under('other/demo', {k: None for k in LATER}))
    h.do('install', page)
    check('renamed and deleted: the reason names the present repository', h.code == 1 and h.out == f'{NAME}: {REASON}\n'.replace('maker/skills', 'better/name'), h.out)
    world.delete(r)
    h.daily()
    check('a repository that is gone is no fault either', h.code == 0 and h.has(AGENTS, LATER) and 'no longer there' in h.do('status'), h.out)
    wipe(h.path(AGENTS, 'demo'))
    h.daily()
    h.daily(31)
    check('with the copies gone too, its updates are disabled by themselves after a month', not h.state() and not h.tasks())


@scenario
def folders_that_come_and_go():
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    foreign = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'same.txt': 'not yours'}
    h.do('enable', PAGE)
    h.put(CLAUDE, foreign)
    h.do('enable', 'demo')
    check('another skill of the same name is left alone, and it is said', h.has(CLAUDE, foreign) and 'Left alone' in h.out, h.out)
    r.push({'skills/demo/new.txt': '1'})
    h.daily(0.1)
    h.put(CODEX, V1)
    world.asked.clear()
    h.daily()
    check('a copy in a new program gets the version that the others have', h.has(CODEX, {**LATER, 'new.txt': None}), h.state())
    check('the other skill is not gone into anew every day', not any('.atom' in a and NAME not in a for a in h_asked_after(h)), world.asked)
    wipe(h.path(CODEX, 'demo'))
    h.daily(3)
    check('a deleted copy does not come back', not h.path(CODEX, 'demo').exists() and h.has(AGENTS, {'new.txt': '1'}) and len(h.state()['dir']) == 1)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, foreign)
    r.push({'skills/demo/new.txt': '2'})
    h.daily()
    h.daily(2.1)
    check('another skill put into the place of ours is not touched', h.has(AGENTS, {**foreign, 'new.txt': None}), h.state())
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, {**LATER, 'SKILL.md': LATER['SKILL.md'].replace('three', 'edited')})
    h.daily()
    h.daily(5)
    check('(a copy edited while nobody knew it is left alone)', h.has(AGENTS, {'new.txt': None}))
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, V1)
    h.daily()
    check('our own skill is taken again', h.has(AGENTS, {'new.txt': '2'}), h.state())
    h.put(AGENTS, {'SKILL.md': LATER['SKILL.md'].replace('three', 'edited')})
    r.push({'skills/demo/new.txt': '3'})
    h.daily()
    h.daily(2.1)
    check('a SKILL.md that the user has edited stays while the author does not change it', h.has(AGENTS, {'new.txt': '3', 'SKILL.md': LATER['SKILL.md'].replace('three', 'edited')}), h.state())
    r.push({'skills/demo/SKILL.md': LATER['SKILL.md'] + 'five\n'})
    h.daily()
    h.daily(2.1)
    check('and gives way when they do', h.has(AGENTS, {'SKILL.md': LATER['SKILL.md'] + 'five\n'}), h.state())
    wipe(h.path(AGENTS, 'demo'))
    wipe(h.path(CLAUDE, 'demo'))
    h.daily()
    h.daily(29)
    check('a skill missing everywhere is waited for', h.state() and h.tasks() and 'no folder' in h.do('status'), h.out)
    h.daily(2)
    check('and after a month its updates are disabled by themselves', not h.state() and not h.tasks())

    h = Home()
    r = world.repo('maker/short', {'SKILL.md': md('short', 'one line')})
    h.put(AGENTS, {'SKILL.md': md('short', 'one line')}, 'short')
    h.do('enable', 'https://github.com/maker/short')
    mine = {'SKILL.md': md('short', 'mine').replace('about short', 'my own')}
    h.put(AGENTS, mine, 'short')
    r.push({'SKILL.md': md('short', 'another line')})
    h.daily(name='short')
    h.daily(2.1, name='short')
    check('another skill put into the place of a very short one is not touched either', h.has(AGENTS, mine, 'short'), h.state('short'))


@scenario
def moved_by_a_variable():
    h, r = Home(), two_versions(5)
    there = {'CLAUDE_CONFIG_DIR': str(h.path('else where')), 'CODEX_HOME': str(h.path('.codex')), 'QWEN_HOME': 'relative', 'VIBE_HOME': str(h.path('none'))}
    h.put('else where/skills', V1)
    h.path('.codex').mkdir()
    h.do('enable', PAGE, env=there)
    check('a folder named by a variable is seen', h.code == 0 and h.has('else where/skills', LATER), h.out)
    noted = lambda: (h.root / '.program/folders').read_text(encoding='utf-8').splitlines()
    check('and written down, it alone, and once', len(noted()) == 1 and noted()[0].startswith('own .claude/skills ') and h.do('enable', PAGE, env=there) and len(noted()) == 1, noted())
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()
    h.daily(2.1)
    check('a start without the variable goes on there', h.has('else where/skills', {'new.txt': 'n'}), h.state())
    wipe(h.path('else where/skills/demo'))
    h.put('else where', {'settings': 'x'}, name='')
    h.do('install', PAGE, 'claude-code')
    check('install puts it there too', h.has('else where/skills', {**LATER, 'new.txt': 'n'}), h.out)
    h.do('uninstall')
    check('uninstall takes the list with it', not h.root.exists(), h.out)


def h_asked_after(h):
    world.asked.clear()
    h.daily(0)
    return list(world.asked)


def link(path, target):
    path.parent.mkdir(parents=True, exist_ok=True)
    if WINDOWS:
        subprocess.run(['cmd', '/c', 'mklink', '/j', str(path), str(target)], check=True, capture_output=True)
    else:
        path.symlink_to(target)


UNPUSHED = 'there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first'
OWN = 'it has commits that are not in main of GitHub: maker/demo, so it is left as it is'


ME = ['-c', 'user.name=Me', '-c', 'user.email=me@example.com']


def a_clone(h, more, files, host):
    world.repo('maker/demo', files, host=host)
    clone = h.path(AGENTS, 'demo')
    world.clone(*more, f'{world.web}{host}/maker/demo.git', str(clone))
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', f'https://{host}/maker/demo.git'], check=True)
    h.do('enable', 'demo')


def clone_on(*more, files=V1, host='github.com'):   # a clone that is on, and up to date
    h = made_once(a_clone, more, files, host)
    r, clone = world.names[host, 'maker/demo'], h.path(AGENTS, 'demo')
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    check('(it is on)', bool(h.state()), h.out)
    return h, r, clone, git


def later(h, days=2.1):
    h.daily(); h.daily(days)


def fine(h, r, git):   # the clone is at the latest commit, with nothing changed
    return git('rev-parse', 'HEAD') == r.head and git('-c', 'core.fileMode=false', 'status', '--porcelain', '--untracked-files=no') == '' and 'up to date' in h.do('status')


@scenario
def clones():
    h, r, clone, git = clone_on()
    r.push(V2)
    later(h)
    check('after an update its own remote branch has come along: nothing is ahead', fine(h, r, git) and git('status', '-sb') == '## main...origin/main', git('status', '-sb'))
    git('update-ref', 'refs/remotes/origin/main', r.log[0][1])   # as an earlier version left it
    r.push({'more.txt': 'a'})
    later(h)
    check('what this program has brought is not taken for somebody\'s own', fine(h, r, git), h.out)
    r.push({**r.files, 'more.txt': 'rewritten', 'other.txt': 'x'}, new=True)
    later(h)
    check('the author has rewritten the history: it is updated all the same', (clone / 'other.txt').exists() and fine(h, r, git) and git('symbolic-ref', '--short', 'HEAD') == 'main', (h.out, h.state()))
    check('and nothing is ahead or behind', git('status', '-sb') == '## main...origin/main', git('status', '-sb'))

    h, r, clone, git = clone_on(host='gitlab.com', files={**V1, 'B/one.txt': '1', 'a-b.txt': '2', 'a/two.txt': '3', 'a.txt': '4'})
    r.push({'B/one.txt': 'more', 'é.txt': 'x'})
    later(h)
    check('a host names the files in no order of git\'s: git has fetched the version that is expected', fine(h, r, git), (h.out, h.do('status')))

    edit = lambda f: lambda c, g: (c / f).write_text('mine')
    hide = lambda f, how: lambda c, g: ((c / f).write_text('mine'), g('update-index', how, f))
    kept = {   # what is not pushed, and the version does not touch it: it comes, and that stays
        'an edit': edit('same.txt'),
        'an edit that is staged': lambda c, g: ((c / 'same.txt').write_text('mine'), g('add', 'same.txt')),
        'an edit that git was told to pass over': hide('same.txt', '--skip-worktree'),
        'an edit that git takes for unchanged': hide('same.txt', '--assume-unchanged'),
        'a commit on another branch': lambda c, g: (g('checkout', '-q', '-b', 'mine'), g(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine'), g('checkout', '-q', 'main')),
        'a stash': lambda c, g: ((c / 'same.txt').write_text('mine'), g(*ME, 'stash', '-q')),
    }
    for what, do in kept.items():
        h, r, clone, git = clone_on()
        do(clone, git)
        r.push(V2)
        text = (clone / 'same.txt').read_text()
        later(h)
        check(f'{what}: the version comes, and it stays', git('rev-parse', 'HEAD') == r.head and (clone / 'tool.sh').exists() and (clone / 'same.txt').read_text() == text and (NOT_ALL if text == 'mine' else 'up to date') in h.do('status') and ('mine' in git('branch', '--list', 'mine') or 'branch' not in what) and (git('stash', 'list') or 'stash' not in what), h.out)
        if text == 'mine' and 'told' not in what and 'takes' not in what:
            r.push({'more.txt': 'a'})
            later(h)
            check('and the next one too', (clone / 'more.txt').exists() and (clone / 'same.txt').read_text() == 'mine' and NOT_ALL in h.do('status'), h.out)
    BOTH = 'you have changed SKILL.md in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash'
    refused = {
        'an edit of a file that the version changes': (edit('SKILL.md'), BOTH, lambda c, g: g('checkout', '--', 'SKILL.md')),
        'the same, and git was told to pass over it': (hide('SKILL.md', '--skip-worktree'), BOTH, lambda c, g: (g('update-index', '--no-skip-worktree', 'SKILL.md'), g('checkout', '--', 'SKILL.md'))),
        'the same, and git takes it for unchanged': (hide('SKILL.md', '--assume-unchanged'), BOTH, lambda c, g: (g('update-index', '--no-assume-unchanged', 'SKILL.md'), g('checkout', '--', 'SKILL.md'))),
        'a commit': (lambda c, g: g(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine'), OWN, lambda c, g: g('update-ref', 'refs/remotes/origin/main', 'HEAD')),
        'a commit on no branch': (lambda c, g: (g('checkout', '-q', '--detach'), g(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')), OWN, lambda c, g: g('checkout', '-q', 'main')),
    }
    for what, (do, why, undo) in refused.items():
        h, r, clone, git = clone_on()
        do(clone, git)
        r.push(V2)
        at, text = git('rev-parse', 'HEAD'), (clone / 'SKILL.md').read_text()
        later(h)
        check(f'{what}: it is left as it is, and said', git('rev-parse', 'HEAD') == at and (clone / 'SKILL.md').read_text() == text and not (clone / 'tool.sh').exists() and why in h.do('status') and 'by itself' not in h.out, h.out)
        undo(clone, git)
        h.daily()
        check('pushed, or taken back: the next day brings the version', (clone / 'tool.sh').exists() and 'up to date' in h.do('status'), h.out)
    for what, do in kept.items():
        h, r, clone, git = clone_on()
        do(clone, git)
        text = (clone / 'same.txt').read_text()
        r.push({**r.files, 'more.txt': 'rewritten'}, new=True)
        later(h)
        check(f'{what}, and a rewritten history: the version comes, and it stays', git('rev-parse', 'HEAD') == r.head and (clone / 'more.txt').exists() and (clone / 'same.txt').read_text() == text and (NOT_ALL if text == 'mine' else 'up to date') in h.do('status') and ('mine' in git('branch', '--list', 'mine') or 'branch' not in what) and (git('stash', 'list') or 'stash' not in what), h.out)
    for what in 'an edit of a file that it changes', 'a commit':
        h, r, clone, git = clone_on()
        (clone / 'same.txt').write_text('mine')
        if what == 'a commit':
            git(*ME, 'commit', '-q', '-a', '-m', 'mine')
        r.push({**r.files, 'same.txt': 'theirs'}, new=True)
        later(h)
        check(f'{what}, and a rewritten history: it is left as it is, and said', (clone / 'same.txt').read_text() == 'mine' and (OWN if what == 'a commit' else 'you have changed same.txt in this folder') in h.do('status') and 'by itself' not in h.out, h.out)


def without_git(h, but='git'):
    """From now on this home has all the programs but git, or another one; returns how to give it back."""
    with_it = h.env
    if WINDOWS:
        path = os.pathsep.join(p for p in os.environ['PATH'].split(os.pathsep) if not os.path.exists(os.path.join(p, 'git.exe')))
    else:
        bare = h.path(f'no-{but}')
        bare.mkdir(exist_ok=True)
        for d in reversed(os.environ['PATH'].split(':')):
            for f in os.listdir(d) if d.startswith(('/usr', '/bin')) and os.path.isdir(d) else ():
                if not f.startswith(but) and not (bare / f).is_symlink():
                    (bare / f).symlink_to(os.path.join(d, f))
        path = f'{WORK / "bin"}:{bare}'
    h.env = lambda: {**with_it(), 'PATH': path, 'SR_PATH': ''}
    return lambda: setattr(h, 'env', with_it)


@scenario
def git_is_missing():
    h, r, clone, git = clone_on()
    r.push(V2)
    back = without_git(h)
    later(h)
    check('a clone that is on stays in the list while git is missing, and the reason is said', len(h.state()['dir']) == 1 and not (clone / 'tool.sh').exists() and 'git is not installed' in h.do('status').lower(), (h.out, h.state()))
    back()
    h.daily()
    check('and it goes on when git is there again', fine(h, r, git), (h.out, h.state()))
    h.do('disable', 'demo')
    r.push({'more.txt': 'a'})
    world.later(3)
    back = without_git(h)
    h.do('enable', 'https://github.com/maker/demo')
    check('one that is to be enabled: nobody can tell, so nothing is done, and the reason is said', h.code == 1 and 'git is not installed' in h.out.lower() and not (clone / 'more.txt').exists(), h.out)
    h.do('install', 'https://github.com/maker/demo', 'claude-code')
    check('beside another folder too', h.code == 0 and h.has(CLAUDE, {**V2, 'more.txt': 'a'}) and re.search('Left alone: [^\n]*Git is not installed', h.out) and not (clone / 'more.txt').exists(), h.out)
    back()
    h.daily()
    check('it is not taken for another skill for good: once git is there it is updated', fine(h, r, git) and (clone / 'more.txt').exists(), (h.out, h.state()))


@scenario
def clones_with_commits_of_the_person():
    # Theirs is pushed, but the source does not have it: nothing but an address makes the folder leave it.
    for where in 'beside the source', 'in a fork that it was cloned from', 'nowhere':
        h, r, clone, git = clone_on(files={**V1, 'config.json': '{}'})
        if 'fork' in where:
            git('remote', 'set-url', 'origin', 'https://github.com/me/demo.git')
        r.push({'same.txt': 'theirs'})
        h.daily()
        (clone / 'config.json').write_text('mine')
        git(*ME, 'commit', '-q', '-a', '-m', 'mine')
        if where != 'nowhere':
            git('update-ref', f'refs/remotes/{"origin" if "fork" in where else "own"}/main', 'HEAD')
        at = git('rev-parse', 'HEAD')
        h.daily(2.1)
        check(f'a commit of the person\'s, pushed {where}: it is left alone, and said', git('rev-parse', 'HEAD') == at and OWN in h.do('status') and 'up to date' not in h.out and 'by itself' not in h.out, h.out)
        h.do('enable', 'demo')
        check('enable with its name says so too, and that is no success', h.code == 1 and git('rev-parse', 'HEAD') == at and OWN in h.out and 'another skill' not in h.out, h.out)
        h.do('enable', 'https://github.com/maker/demo')
        check('with the address it stays as well', h.code == 1 and git('rev-parse', 'HEAD') == at and OWN in h.out and 'another skill' not in h.out, h.out)
        h.do('install', 'https://github.com/maker/demo', 'universal')
        if where == 'nowhere':
            check('and install says the same, for what is in it is nowhere else', h.code == 1 and git('rev-parse', 'HEAD') == at and OWN in h.out, h.out)
            git(*ME, 'merge', '-q', '-m', 'both', r.head if not git('fetch', '-q', f'{world.web}github.com/maker/demo.git') else '')
            h.daily()
            check('merged by hand, only what is the person\'s differs', (clone / 'same.txt').read_text() == 'theirs' and (clone / 'config.json').read_text() == 'mine'
                  and NOT_ALL in h.do('status') and 'version: config.json. This folder belongs to git' in h.out, h.out)
        else:
            gone = h.moved(AGENTS)
            check('install moves it away as a whole, .git too, and an ordinary folder comes', h.code == 0 and h.has(AGENTS, {**r.files, 'config.json': '{}', '.git/HEAD': None}) and gone['config.json'] == 'mine' and '.git/HEAD' in gone
                  and f'\nReplaced in Universal: {"the skill from GitHub: me/demo" if "fork" in where else "a git clone of this very skill"}. Now in ' in h.out and 'up to date' in h.do('status'), h.out)
            h.do('enable', 'https://github.com/maker/demo')
            check('and that is told once', 'Replaced' not in h.out and h.moved(AGENTS) == gone, h.out)

    # On top of the latest version, and the skill is only enabled now, with a version that waits.
    h, r = Home(), world.repo('maker/demo', V1)
    clone = h.path(AGENTS, 'demo')
    world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    git('remote', 'set-url', 'origin', 'https://github.com/maker/demo.git')
    (clone / 'SKILL.md').write_text(md('demo', 'quite', 'another', 'text'))
    git(*ME, 'commit', '-q', '-a', '-m', 'mine')
    git('update-ref', 'refs/remotes/own/main', 'HEAD')
    said = h.do('install', 'https://github.com/maker/demo', 'universal')
    check('a clone of the source with another text committed on top is the source\'s all the same', h.has(AGENTS, {**V1, '.git/HEAD': None}) and 'a git clone of this very skill. Now in' in said and 'another skill' not in said, said)
    # An address given while a version waits: what is agreed to is the clone with this SKILL.md, and what is not pushed never goes.
    for more in False, 'pushed', 'not pushed', 'another text':
        h, r = Home(), world.repo('maker/demo', V1)
        clone = h.path(AGENTS, 'demo')
        world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
        git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
        git('remote', 'set-url', 'origin', 'https://github.com/maker/demo.git')
        git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
        git('update-ref', 'refs/remotes/own/main', 'HEAD')
        r.push({'same.txt': 'theirs'})
        at = git('rev-parse', 'HEAD')
        h.do('enable', 'https://github.com/maker/demo')
        h.do('install', 'https://github.com/maker/demo', 'universal')
        check('installed while a version waits: it is said what will become of the clone', git('rev-parse', 'HEAD') == at and 'waits until' in h.out and re.search(r'and is moved away then: ~.*skills.demo \(a git clone of this very skill\)\.\n', h.out), h.out)
        if more:
            if more == 'another text':
                (clone / 'SKILL.md').write_text(md('demo', 'mine'))
            git(*ME, 'commit', '-q', '-a', '--allow-empty', '-m', 'mine too')
            if more != 'not pushed':
                git('update-ref', 'refs/remotes/own/main', 'HEAD')
            at = git('rev-parse', 'HEAD')
        h.daily(2.1)
        came = lambda: h.has(AGENTS, {**r.files, '.git/HEAD': None}) and '.git/HEAD' in h.moved(AGENTS) and 'up to date' in h.do('status')
        if more == 'not pushed':
            check('a commit made since that is not pushed stops it', git('rev-parse', 'HEAD') == at and UNPUSHED in h.do('status'), h.out)
            git('update-ref', 'refs/remotes/own/main', 'HEAD')
            h.daily()
            check('and when it is pushed, the version comes', came(), h.out)
        elif more == 'another text':
            check('with another SKILL.md nobody has agreed to that', git('rev-parse', 'HEAD') == at and OWN in h.do('status'), h.out)
        else:
            check(f'and it goes when the version has waited{", with a commit made and pushed since" if more else ""}', came(), h.out)

    # The person has pulled what still waits, and has a commit on top.
    h, r, clone, git = clone_on()
    r.push({'same.txt': 'theirs'})
    h.daily()
    git('fetch', '-q', f'{world.web}github.com/maker/demo.git', '+main:refs/remotes/origin/main')
    git('reset', '-q', '--hard', 'origin/main')
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    git('update-ref', 'refs/remotes/own/main', 'HEAD')
    h.do('install', 'https://github.com/maker/demo', 'universal')
    check('a pulled version that waits, and a commit on top: with install the installed version comes, as in every other folder, and the clone lies elsewhere', h.code == 0 and h.has(AGENTS, {**V1, '.git/HEAD': None}) and h.moved(AGENTS)['same.txt'] == 'theirs', h.out)
    h.daily(2.1)
    check('and the later one when it has waited', h.has(AGENTS, r.files) and 'up to date' in h.do('status'), h.out)

    # A clone of one commit at a tag has no remote branch, and still nothing of the person's.
    h = Home()
    two_versions(5)
    f = world.repo('fake/demo', {'SKILL.md': md('demo', 'foreign')})
    hosts.git(f.dir, 'tag', 'v1', f.head)
    clone = h.path(CLAUDE, 'demo')
    world.clone('--depth', '1', '--branch', 'v1', f'{world.web}github.com/fake/demo.git', str(clone))
    h.do('install', PAGE, 'claude-code')
    check('a clone of one commit at a tag is replaced', h.code == 0 and h.has(CLAUDE, LATER) and not (clone / '.git').exists(), h.out)

    # The same from the source itself, which has rewritten its history since.
    h, r = Home(), world.repo('maker/demo', V1)
    hosts.git(r.dir, 'tag', 'v1', r.head)
    clone = h.path(AGENTS, 'demo')
    world.clone('--depth', '1', '--branch', 'v1', f'{world.web}github.com/maker/demo.git', str(clone))
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    git('remote', 'set-url', 'origin', 'https://github.com/maker/demo.git')
    world.later(1)
    r.push({**V1, 'more.txt': 'a'}, new=True)
    world.later(5)
    h.do('enable', 'demo')
    check('a clone of one commit at a tag, and a rewritten history: nobody can tell whether that was ever in main, and that is what is said', h.code == 1 and OWN in h.out, h.out)
    h.do('install', 'https://github.com/maker/demo', 'universal')
    check('with install the version comes', h.code == 0 and h.has(AGENTS, {**r.files, '.git/HEAD': None}) and '.git/HEAD' in h.moved(AGENTS), h.out)

    # A commit on a branch counts, one that only a tag has goes along with the folder.
    h = Home()
    two_versions(5)
    world.repo('fake/demo', {'SKILL.md': md('demo', 'foreign')})
    clone = h.path(CLAUDE, 'demo')
    world.clone(f'{world.web}github.com/fake/demo.git', str(clone))
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    git('tag', 'mine')
    h.do('install', PAGE, 'claude-code')
    check('a commit that is not pushed, with a tag: the folder is not replaced', h.code == 1 and (clone / '.git').exists() and UNPUSHED in h.out, h.out)
    git('reset', '-q', '--hard', 'origin/main')
    h.do('install', PAGE, 'claude-code')
    check('one that only a tag has goes along', h.code == 0 and h.has(CLAUDE, LATER) and '.git/refs/tags/mine' in h.moved(CLAUDE), h.out)


@contextlib.contextmanager
def another_disk():
    """A folder on another disk than the home folders: in Linux in /dev/shm, on macOS on a small image, on Windows at GitHub on drive D:, else a path that counts as another disk for [IO.Directory]::Move: nobody's own drives are written to. None if there is none."""
    far = image = None
    if WINDOWS:
        there = pathlib.Path('D:/') if 'GITHUB_ACTIONS' in os.environ and WORK.drive.upper() != 'D:' and os.path.isdir('D:/') and os.access('D:/', os.W_OK) else None
    elif MAC:
        image, there = WORK / 'disk.dmg', WORK / 'disk'
        subprocess.run(['hdiutil', 'create', '-quiet', '-size', '24m', '-fs', 'HFS+', '-volname', 'sr', str(image)], check=True)
        subprocess.run(['hdiutil', 'attach', '-quiet', '-nobrowse', '-mountpoint', str(there), str(image)], check=True)
    else:
        there = pathlib.Path('/dev/shm') if os.path.isdir('/dev/shm') and os.stat('/dev/shm').st_dev != os.stat(WORK).st_dev else None
    try:
        if there:
            far = pathlib.Path(tempfile.mkdtemp(prefix='sr-', dir=there))
        elif WINDOWS:
            far = pathlib.Path(f'\\\\?\\{tempfile.mkdtemp(dir=WORK)}')
            if 'GITHUB_ACTIONS' in os.environ:
                print('note  no other disk here: a folder that only counts as one stands for it')
        yield far
    finally:
        if far:
            wipe(far)
        if image:
            subprocess.run(['hdiutil', 'detach', '-quiet', '-force', str(there)])


@contextlib.contextmanager
def meanwhile(when, do):
    """While the program is at work: do() as soon as when() holds, once. What comes back is not empty then."""
    over, done = threading.Event(), []

    def watch():
        while not over.is_set():
            if when():
                do()
                done.append(1)
                return
            time.sleep(0)

    t = threading.Thread(target=watch)
    t.start()
    try:
        yield done
    finally:
        over.set()
        t.join()


def readable(path, yes):
    """May the person themselves read this file or folder?"""
    if WINDOWS:
        subprocess.run(['icacls', str(path), *(['/remove:d', '*S-1-1-0'] if yes else ['/deny', '*S-1-1-0:(RD)'])], check=True, capture_output=True)
    else:
        path.chmod((0o755 if path.is_dir() else 0o644) if yes else 0)


def all_in(folder):
    """What lies there, folders and links too: {path: bytes, or what it is}"""
    return {p.relative_to(folder).as_posix(): os.readlink(p) if p.is_symlink() else 'a folder' if p.is_dir() else p.read_bytes() for p in folder.rglob('*')}


@scenario
def to_another_disk():
    with another_disk() as far:
        if not far:
            return print('skip  there is no other disk here')
        no_links = str(far).startswith('\\\\?')
        ours = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x'}
        theirs = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'login.txt': 'key', 'deep/er/y': 'y', **{f'many/{n}': f'number {n}' for n in range(300)}}

        def laid(**more):
            h = Home()
            h.away = far / f'away{Home.count}'
            h.away.mkdir()
            world.repo('maker/skills', under('skills/demo', ours), age=50)
            d = h.put(AGENTS, {**theirs, **more})
            (d / 'empty').mkdir()
            if not no_links:
                link(d / 'a link', h.put('elsewhere', {'z': 'z'}))
            if not WINDOWS:
                (d / 'two\nlines').write_text('a name with a line break')
                (d / 'deep/er/y').chmod(0o755)
                (d / 'deep/er').chmod(0o555)
            return h, d

        def copy_of(h, thing=''):
            """something of the copy, if it is there already"""
            return next(h.away.glob(f'*/agents-skills-demo/{thing}'), None)

        def no_deleting(h, folder):
            """What is in that folder cannot be deleted once it is called `gone`. Returns how to give that back, by its path then"""
            if WINDOWS:
                for f, right in ('many/5', '(DE)'), ('many', '(DC)'):
                    subprocess.run(['icacls', str(folder / f), '/deny', f'*S-1-1-0:{right}'], check=True, capture_output=True)
                return lambda there: [subprocess.run(['icacls', str(there / f), '/remove:d', '*S-1-1-0'], check=True, capture_output=True) for f in ('many', 'many/5')]
            bare = h.path('an-rm-that-cannot')
            bare.mkdir()
            (bare / 'rm').write_text('#!/bin/sh\nfor x; do case $x in */gone) exit 1 ;; esac; done\nexec /bin/rm "$@"\n')
            (bare / 'rm').chmod(0o755)
            h.also = {'PATH': f'{bare}:{WORK / "bin"}:{PATH}'}
            return lambda there: h.also.clear()

        def as_before(h, d, was):
            return all_in(d) == was and [p.name for p in d.parent.iterdir()] == ['demo'] and not [p for p in h.away.rglob('*') if not p.is_dir()]

        h, d = laid()
        was = all_in(d)
        with meanwhile((d.parent / f'.{NAME}.demo/gone').is_dir, lambda: None) as renamed:
            h.do('install', PAGE, 'universal')
        check('before it is deleted it has another name', renamed)
        there = copy_of(h)
        check('a whole folder goes to another disk with all that is in it', h.code == 0 and h.has(AGENTS, {**ours, 'login.txt': None}) and there and all_in(there) == was and str(there) in h.note(AGENTS) and [p.name for p in d.parent.iterdir()] == ['demo']
              and (WINDOWS or os.access(there / 'deep/er/y', os.X_OK)), (h.out, there and set(all_in(there).items()) ^ set(was.items()), list(d.parent.iterdir())))

        # Not all of it can be copied, and a program that is at work there deletes a file of its own meanwhile.
        h, d = laid(secret='nobody can read it', **{'.lock': 'x'})
        was = {k: v for k, v in all_in(d).items() if k != '.lock'}
        readable(d / 'secret', False)
        with meanwhile(lambda: copy_of(h, '.lock'), lambda: (d.parent / f'.{NAME}.demo/old/.lock').unlink()) as gone:
            h.do('install', PAGE, 'universal')
        if WINDOWS or os.geteuid():
            check('one of its files cannot be read: nothing has gone and nothing is replaced', h.code == 1 and (d / 'secret').exists() and not (d / NOTE).exists() and re.search('it cannot be moved to [^\n]*: [^\n]*[^.\n]\n', h.out) and 'What lies there now stays' in h.out, (h.out, list(d.parent.iterdir())))
            readable(d / 'secret', True)
            (d / '.lock').unlink(missing_ok=True)   # it was there still
            check('all is as it was, but for what has gone by itself', gone and as_before(h, d, was), (gone, set(all_in(d).items()) ^ set(was.items()), list(d.parent.iterdir()), list(h.away.rglob('*'))[:9]))
            h.daily()
            check('and it goes when it can', h.has(AGENTS, {**ours, 'login.txt': None}) and copy_of(h) and all_in(copy_of(h)) == was, h.do('status'))

        # The disk is full: a small one, or no program may write a file of that size.
        if not WINDOWS:
            h, d = laid(**{'many/big': 'x' * 30000000, 'zz/last': 'the last one'})
            was, cmd = all_in(d), h.cmd
            if not MAC:
                h.cmd = lambda *a, **k: ['sh', '-c', 'trap "" XFSZ; ulimit -f 4096; exec "$@"', '-', *cmd(*a, **k)]
            h.do('install', PAGE, 'universal')
            check('one that does not fit stays, and half of it does not lie about', h.code == 1 and as_before(h, d, was) and 'it cannot be moved to' in h.out, (h.out, list(d.parent.iterdir()), list(h.away.rglob('*'))[:9]))

        # Somebody puts a folder of their own into the place while the former one is on its way.
        h, d = laid()
        was, mine = all_in(d), {'SKILL.md': md('demo', 'mine', 'alone'), 'mine.txt': 'mine'}
        with meanwhile(lambda: copy_of(h, 'many'), lambda: h.put(AGENTS, mine)) as put:
            h.do('install', PAGE, 'universal')
        check('the place is filled meanwhile: what is there stays, and the skill does not pass for installed', put and h.code == 1 and h.has(AGENTS, {**mine, 'x.sh': None}) and 'cannot write there' in h.out and 'Done.' not in h.out and not [x for x in h.state()['dir'] if x.startswith('ok')], (put, h.out, h.state()))
        check('it is said where the former one is, and not that it stays', f'\nTaken out of Universal: another skill of this name or one changed by hand. Now in {copy_of(h)}' in h.out and 'What lies there now stays' not in h.out and all_in(copy_of(h)) == was, h.out)
        h.daily()
        check('the next start leaves a note for them, and nothing of ours', h.has(AGENTS, {**mine, 'x.sh': None}) and str(copy_of(h)) in h.note(AGENTS) and [p.name for p in d.parent.iterdir()] == ['demo'], (h.note(AGENTS), h.do('status'), list(d.parent.iterdir())))

        # Killed while the original is deleted, when a part of it has gone. What says so then is the note in the new version, which has not come yet.
        for then in ['run', 'demo'], ['disable', 'demo'], ['gone'], ['stuck'], None:
            if not WINDOWS and not os.geteuid():
                break
            h, d = laid()
            files, by = {k for k, v in all_in(d).items() if not (d / k).is_dir()}, d.parent / f'.{NAME}.demo'
            p = subprocess.Popen(h.cmd('install', PAGE, 'universal'), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, **({} if WINDOWS else {'start_new_session': True}))
            while p.poll() is None and not copy_of(h, 'many'):
                pass
            subprocess.run(['taskkill', '/F', '/T', '/PID', str(p.pid)], capture_output=True) if WINDOWS else os.killpg(p.pid, signal.SIGKILL)   # on Windows the copy that has just been installed goes on as a process of its own
            p.wait()
            there, unlink = copy_of(h), os.rmdir if WINDOWS else os.unlink
            # The copy is finished by hand, over what is there of it.
            for x in [there, *there.rglob('*')]:
                if x.is_dir() and x.name != 'a link':
                    x.chmod(0o755)
            if not no_links and os.path.lexists(there / 'a link'):
                unlink(there / 'a link')
            shutil.copytree(by / 'old', there, dirs_exist_ok=True, ignore=shutil.ignore_patterns('a link'))
            if not no_links:
                link(there / 'a link', h.path('elsewhere/demo'))
            if then == ['gone']:   # as it is left by a start that is killed while it deletes
                (by / 'old').rename(by / 'gone')
                (by / 'gone/login.txt').unlink()
                h.daily()
                check('killed while what has been copied was being deleted: the half of it does not come back', h.has(AGENTS, {**ours, 'login.txt': None}) and h.note(AGENTS).count('is now in') == 1 and h.noted(AGENTS, *files)
                      and [x.name for x in d.parent.iterdir()] == ['demo'], (h.do('status'), h.note(AGENTS), list(d.parent.iterdir())))
                continue
            if then == ['stuck']:
                (by / 'old').rename(by / 'gone')
                give_back = no_deleting(h, by / 'gone')
                h.do('enable', 'demo')
                check('killed then, and the half of it cannot be deleted: ours comes, that is said, and what is left too', h.has(AGENTS, {**ours, 'login.txt': None}) and (by / 'gone').is_dir()
                      and 'What had been broken off is finished' in h.out and f'.{NAME}.demo cannot be deleted' in h.out and f'.{NAME}.demo cannot be deleted' in h.do('status') and h.note(AGENTS).count('is now in') == 1, (h.out, h.note(AGENTS)))
                give_back(by / 'gone')
                h.daily()
                check('and deletes it when it can', [x.name for x in d.parent.iterdir()] == ['demo'] and 'cannot be deleted' not in h.do('status'), (h.out, list(d.parent.iterdir())))
                continue
            if then:   # and the rest cannot go for once
                (by / 'old/login.txt').unlink()
                (by / 'old/secret').write_text('nobody can read it')
                readable(by / 'old/secret', False)
                h.daily() if then[0] == 'run' else h.do(*then)
                check(f'killed when a part has gone, then {then[0]}, and the rest cannot go: it is back in its place, and the note there says where the part is', (d / 'secret').exists() and not (d / 'login.txt').exists() and str(there) in h.note(AGENTS) and [x.name for x in d.parent.iterdir()] == ['demo']
                      and 'it cannot be moved to' in (h.do('status') if then[0] == 'run' else h.out), (h.out, h.note(AGENTS), list(d.parent.iterdir())))
                readable(d / 'secret', True)
                if then[0] == 'run':
                    h.daily()
                    check('and when it can, the note names both places', h.has(AGENTS, ours) and len(set(re.findall('(?m)^is now in (.*)$', h.note(AGENTS)))) == h.note(AGENTS).count('is now in') == 2 and h.noted(AGENTS, *files, 'secret', NOTE), (h.do('status'), h.note(AGENTS)))
                continue
            for f in files:   # all of it, but for the empty folders; and then somebody puts a link into the place, where no note can be
                (by / 'old' / f).parent.chmod(0o755)
                (by / 'old' / f).unlink()
            if not no_links:
                unlink(by / 'old/a link')
                link(d, h.put('elsewhere', {'z': 'z'}))
                h.daily()
                check('killed when all has gone, and a link is in the place: ours stays beside it with the note, and it is said where', [x.name for x in (h.path('elsewhere/demo')).iterdir()] == ['z'] and str(there) in (by / 'new' / NOTE).read_text(encoding='utf-8') and f'{NAME}.demo{os.sep}new{os.sep}{NOTE}' in h.do('status'), (h.out, list(d.parent.iterdir())))
                unlink(d)
            h.daily()
            check('killed when all has gone: ours comes, and the note names one place', h.has(AGENTS, ours) and h.note(AGENTS).count('is now in') == 1 and h.noted(AGENTS, *files) and [x.name for x in d.parent.iterdir()] == ['demo'], (h.do('status'), h.note(AGENTS)))

        # What has been copied cannot be deleted.
        h, d = laid()
        by, give_back = d.parent / f'.{NAME}.demo', no_deleting(h, d)
        h.do('install', PAGE, 'universal')
        cannot = f'.{NAME}.demo cannot be deleted; nothing in it is needed any more'
        check('what has been copied cannot be deleted: ours comes all the same, and it is said what is left and where the copy is', h.code == 0 and h.has(AGENTS, {**ours, 'login.txt': None}) and (by / 'gone').is_dir()
              and cannot in h.out and f'Now in {copy_of(h)}' in h.out and 'What lies there now stays' not in h.out, (h.code, h.out, list(by.iterdir())))
        world.names['github.com', 'maker/skills'].push(under('skills/demo', {**ours, 'x.sh': 'x 2'}))
        h.daily()
        check('the next start tries it again and copies nothing anew', h.has(AGENTS, ours) and cannot in h.do('status') and len(list(h.away.glob('*/agents-skills-demo'))) == 1 and h.note(AGENTS).count('is now in') == 1, (h.out, h.note(AGENTS)))
        h.daily(2.1)
        check('updates go on meanwhile', h.has(AGENTS, {**ours, 'x.sh': 'x 2'}) and cannot in h.do('status') and 'ENABLED' in h.out, (h.out, h.state()))
        h.do('disable', 'demo')
        check('disable says what is left, and not that the skill was never there', h.code == 0 and cannot in h.out and 'had not been installed' not in h.out and h.has(AGENTS, ours | {'x.sh': 'x 2'}), h.out)
        h.do('enable', PAGE)
        h.daily()
        check('enabled again, the next check names it once more', cannot in h.do('status') and h.has(AGENTS, ours | {'x.sh': 'x 2'}), h.out)
        give_back(by / 'gone')
        h.daily()
        check('and when it can be deleted, nothing of it is left', h.has(AGENTS, {**ours, 'x.sh': 'x 2'}) and [x.name for x in d.parent.iterdir()] == ['demo'] and 'up to date' in h.do('status') and 'cannot be deleted' not in h.out, (h.out, list(d.parent.iterdir())))

        # Nothing can be written beside the place any more.
        if not WINDOWS and os.geteuid():
            h, d = laid()
            with meanwhile(lambda: copy_of(h, 'many'), lambda: d.parent.chmod(0o555)):
                h.do('install', PAGE, 'universal')
            check('ours cannot come after the former one has gone: the answer says so', h.code == 1 and not d.exists() and 'cannot write there' in h.out and f'Now in {copy_of(h)}' in h.out and 'What lies there now stays' not in h.out, h.out)
            d.parent.chmod(0o755)
            h.daily()
            check('and the next start puts it there', h.has(AGENTS, {**ours, 'login.txt': None}) and str(copy_of(h)) in h.note(AGENTS) and 'up to date' in h.do('status'), h.out)

        # A single thing that is in the way.
        h, d = laid()
        h.put(CLAUDE, ours)
        wipe(h.path(AGENTS))
        r = world.repo('maker/skills', under('skills/demo', ours), age=50)
        h.do('enable', PAGE)
        d = h.put(CLAUDE, {'new/x': 'x', 'new/deep/y': 'y'})
        (d / 'new/x').chmod(0o444)
        (d / 'new/empty').mkdir()
        if not no_links:
            link(d / 'new/link', h.path('elsewhere/demo'))
        was = all_in(d / 'new')
        r.push(under('skills/demo', {'new': 'the author has a file of this name'}))
        h.daily()
        h.daily(2.1)
        there = next(h.away.glob('*/*/new'), None)
        check('a folder where the author has a file now goes there too', h.has(CLAUDE, {'new': 'the author has a file of this name'}) and there and all_in(there) == was and str(there.parent) in h.note(CLAUDE), (h.do('status'), list(h.away.rglob('*'))[:9]))


@scenario
def meanwhile_somebody_works_there():
    # A file of the author's is edited while others go.
    edited = {f'e{n:03}': 'mine' for n in range(400 if WINDOWS else 100)}
    h = Home()
    first = {'SKILL.md': md('demo', 'one', 'two'), 'z.sh': 'z 1', **dict.fromkeys(edited, 'one')}
    r = world.repo('maker/skills', under('skills/demo', first), age=90)
    h.put(AGENTS, first)
    h.do('enable', PAGE)
    h.put(AGENTS, edited)
    now = {**dict.fromkeys(edited, 'two'), 'z.sh': 'z 2'}
    r.push(under('skills/demo', now))
    h.daily()
    with meanwhile(lambda: next(h.away.glob('*/*/e000'), None), lambda: h.path(AGENTS, 'demo/z.sh').write_text('mine too')) as done:
        h.daily(2.1)
    check('a file that is edited while others are moved is not written over', done and h.has(AGENTS, {'z.sh': 'mine too'}) and 'cannot replace z.sh' in h.do('status'), (done, h.out))
    h.daily()
    check('at the next start it is moved away like them', h.has(AGENTS, now) and h.noted(AGENTS, *edited, 'z.sh') and 'up to date' in h.do('status'), h.out)

    # A folder that nobody can look into, where the author has a file now.
    if WINDOWS or os.geteuid():
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', first), age=90)
        h.put(AGENTS, first)
        h.do('enable', PAGE)
        d = h.put(AGENTS, {'n/closed/x': 'x'})
        readable(d / 'n/closed', False)
        r.push(under('skills/demo', {'n': 'a file', 'z.sh': 'z 2'}))
        h.daily()
        h.daily(2.1)
        check('a folder that cannot be read is not taken for the author\'s: nothing is replaced, and it is said', h.has(AGENTS, {'z.sh': 'z 1', NOTE: None}) and (d / 'n/closed').is_dir() and [p.name for p in (d / 'n').iterdir()] == ['closed']
              and re.search('n cannot be moved to [^\n]*: not all of it can be read', h.do('status')), (h.out, list(d.rglob('*'))[:9]))
        readable(d / 'n/closed', True)
        h.daily()
        check('and it goes on when it can be', h.has(AGENTS, {'n': 'a file', 'z.sh': 'z 2'}) and h.noted(AGENTS, 'n/closed/x'), h.do('status'))

    h = Home()
    world.repo('maker/skills', under('skills/demo', first), age=90)
    h.put(AGENTS, first)
    h.do('enable', PAGE)
    wipe(h.path(AGENTS, 'demo'))
    h.daily()
    h.do('disable', 'demo')
    check('disabled when its only folder is gone: it is not said that the skill stays', h.code == 0 and 'It is in none of its folders any more.' in h.out and 'stays where it is' not in h.out, h.out)


@scenario
def what_is_moved_away():
    first = {'SKILL.md': md('demo', 'one', 'two'), 'a.sh': 'a 1', 'lib/b': 'b 1'}

    def on(**more):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', first), age=90)
        h.put(AGENTS, first)
        h.do('enable', PAGE)
        h.put(AGENTS, {'a.sh': 'mine', 'own.txt': 'mine', **more})
        return h, r

    def comes(h, r, **files):
        r.push(under('skills/demo', files))
        h.daily()
        h.daily(2.1)

    h, r = on()
    comes(h, r, **{'a.sh': 'a 2'})
    note = h.note(AGENTS)
    check('an edited file that the author changes is moved away, and the note says where to', h.has(AGENTS, {**first, 'a.sh': 'a 2', 'own.txt': 'mine'}) and h.moved() == {'a.sh': 'mine'} and h.noted(AGENTS, 'a.sh')
          and re.fullmatch(rf'Written by {NAME}, for the person .*\n.*clears by itself.*\n\d{{4}}-\d\d-\d\d \d\d:\d\d, on .+: a\.sh\nis now in .*\n', note.replace('\r', '')), note)
    top = next(h.away.iterdir())
    check('the folder there has the name of the skill, no blank of ours, and is for this user alone', re.match(rf'{NAME}-demo-\d{{4}}-\d\d-\d\d-\w+$', top.name) and [p.name for p in top.iterdir()] == ['agents-skills-demo'] and (WINDOWS or top.stat().st_mode & 0o77 == 0), list(h.away.rglob('*')))
    h.do('status')
    check('status names the place while it is there', h.tells(AGENTS, 'a.sh'), h.out)
    h.do('disable', 'demo')
    check('(what was moved long ago is not told again)', 'Moved out' not in h.out, h.out)
    h.do('enable', PAGE)
    check('the note is no file of the person\'s', 'but not in this version: own.txt. Perhaps' in h.out, h.out)
    h.put(AGENTS, {'lib/b': 'mine too'})
    comes(h, r, **{'lib/b': 'b 2'})
    check('a later move adds to the note', h.noted(AGENTS, 'a.sh', 'lib/b') and h.note(AGENTS).count('is now in ') == 2, h.note(AGENTS))
    check('status tells the last one, and where the others stand', h.do('status').count('Moved out of') == 1 and h.tells(AGENTS, 'lib/b') and re.search(rf'until the system clears it\. What was moved before that: ~[^\n]*{NOTE}\.\n', h.out), h.out)
    wipe(top)
    h.put(AGENTS, {'a.sh': 'mine again'})
    comes(h, r, **{'a.sh': 'a 3'})
    check('what the system has cleared is taken out of it then', h.noted(AGENTS, 'a.sh', 'lib/b') and h.note(AGENTS).count('is now in ') == 2 and h.moved()['a.sh'] == 'mine again', h.note(AGENTS))
    wipe(h.away)
    check('and status is silent about it', 'Moved out' not in h.do('status'), h.out)
    h.daily()
    check('when nothing of it is there any more the note goes', not h.note(AGENTS) and h.has(AGENTS, {'a.sh': 'a 3'}), h.note(AGENTS))

    # It cannot be moved: nothing is replaced, and that is said.
    h, r = on()
    away, h.away = h.away, h.path('no', 'folder')
    h.path('no').write_text('a file')
    comes(h, r, **{'a.sh': 'a 2', 'lib/b': 'b 2'})
    check('nothing can be moved: nothing is replaced in that folder, and it is said', h.has(AGENTS, {**first, 'a.sh': 'mine', NOTE: None, f'.{NAME}': None}) and re.search('cannot be moved to|nothing can be written to', h.do('status')), (h.out, list(h.path(AGENTS).rglob('*'))))
    h.away = away
    h.daily()
    check('and it goes on when it can be', h.has(AGENTS, {'a.sh': 'a 2', 'lib/b': 'b 2'}) and h.noted(AGENTS, 'a.sh'), (h.do('status'), h.state()))

@scenario
def a_whole_folder_is_moved():
    OTHER = PAGE.replace('maker', 'other')
    ours = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x', 'cfg': 'ours'}
    theirs = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'y.sh': 'y', 'cfg': 'theirs'}

    def two():
        h = Home()
        world.repo('maker/skills', under('skills/demo', ours), age=50)
        world.repo('other/skills', under('skills/demo', theirs), age=50)
        return h

    # It cannot be moved: the former one comes back to its place, and nothing of ours is left.
    h = two()
    d = h.put(AGENTS, {**theirs, 'login.txt': 'key'})
    away, h.away = h.away, h.path('no', 'folder')
    h.path('no').write_text('a file')
    h.do('install', PAGE, 'universal')
    check('nothing can be moved: the other skill stays in its place, and it is said', h.code == 1 and h.has(AGENTS, {**theirs, 'login.txt': 'key', 'x.sh': None, NOTE: None}) and [p.name for p in d.parent.iterdir()] == ['demo'] and re.search('cannot be moved to|nothing can be written to', h.out), (h.out, list(d.parent.rglob('*'))))
    h.away = away
    h.daily()
    check('and it goes when it can', h.has(AGENTS, {**ours, 'y.sh': None}) and h.moved(AGENTS) == {**theirs, 'login.txt': 'key'} and 'up to date' in h.do('status'), h.out)

    # Of the former source an edited file moves, and what the person has beside it stays. The note stays with the folder that is moved next, and with the one that comes.
    h = two()
    h.put(AGENTS, ours)
    h.do('enable', PAGE)
    h.put(AGENTS, {'x.sh': 'mine', 'cfg': 'mine', 'login.txt': 'key'})
    h.do('install', OTHER, 'universal')
    check('another source: edited files of the former one are moved away, those of the same name too', h.code == 0 and h.has(AGENTS, {**theirs, 'x.sh': None, 'login.txt': 'key'}) and h.moved(AGENTS) == {'x.sh': 'mine', 'cfg': 'mine'} and h.noted(AGENTS, 'x.sh', 'cfg'), (h.out, h.moved()))
    h.put(AGENTS, {'SKILL.md': md('demo', 'something', 'else', 'again')})
    h.do('install', PAGE, 'universal')
    note = h.note(AGENTS)
    check('what the note of a folder says goes on in that of the next one', h.has(AGENTS, {**ours, 'login.txt': None}) and note.count('is now in ') == 2 and 'all that was there' in note and 'cfg' in note and h.moved(AGENTS)['login.txt'] == 'key', (h.out, note))

    # The edited file of the former source lies where the other one has a file: it goes with its folder, once.
    h = Home()
    world.repo('maker/skills', under('skills/demo', {**ours, 'x/old.txt': 'old', 'x/same.txt': 'same'}), age=50)
    world.repo('other/skills', under('skills/demo', {**theirs, 'x': 'a file'}), age=50)
    h.put(AGENTS, {**ours, 'x/old.txt': 'old', 'x/same.txt': 'same'})
    h.do('enable', PAGE)
    h.put(AGENTS, {'x/old.txt': 'mine'})
    h.do('install', OTHER, 'universal')
    check('another source: an edited file goes with the folder that is in the way, and is not looked for once more', h.code == 0 and h.has(AGENTS, {**theirs, 'x': 'a file', 'cfg': 'theirs'}) and h.moved(AGENTS) == {'x/old.txt': 'mine', 'x/same.txt': 'same'}
          and h.noted(AGENTS, 'x/old.txt', 'x/same.txt') and 'up to date' in h.do('status'), (h.out, h.note(AGENTS)))

    # What nobody may read goes with the rest, and nobody is told so in the words of the system. Of a SKILL.md Windows says why it stays.
    if WINDOWS or os.geteuid():
        h = two()
        d = h.put(AGENTS, {**theirs, 'closed/x': 'x'})
        readable(d / 'closed', False)
        h.do('install', PAGE, 'universal')
        check('a folder in it that cannot be read goes too', h.code == 0 and h.has(AGENTS, {**ours, 'closed': None}) and len(list(h.away.glob('*/*/closed'))) == 1 and 'all that was there' in h.note(AGENTS), h.out)
        h.daily()
        h.do('status')
        check('and the note is kept', 'up to date' in h.out and 'all that was there. Now in' in h.out and 'all that was there' in h.note(AGENTS), h.out)
        for p in h.away.glob('*/*/closed'):
            readable(p, True)
        for how in ['install', PAGE, 'universal'], ['enable', 'demo'], ['enable', '--all']:
            h = two()
            d = h.put(AGENTS, theirs)
            readable(d / 'SKILL.md', False)
            h.do(*how)
            check(f'a SKILL.md that cannot be read, {how[0]}: it is said in words of ours', 'Exception' not in h.out and ('not found where it is from' if how[0] != 'install' else 'Windows says: ' if WINDOWS else 'Done. Automatic updates are enabled now') in h.out, h.out)
            for p in [d / 'SKILL.md', *h.away.glob('*/*/SKILL.md')]:
                readable(p, True)


@scenario
def files_that_an_older_version_had():
    text = [f'line {i}' for i in range(9)]
    old, new = {'SKILL.md': md('demo', *text), 'old.txt': 'old', 'was/a.txt': 'a', 'was/b.txt': 'b', 'same.txt': 'same'}, {'SKILL.md': md('demo', *text, 'more'), 'old.txt': None, 'was/a.txt': None, 'was/b.txt': None}
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', old), age=20)
    r.push(under('skills/demo', new), ago=9)
    mine = {**old, 'SKILL.md': md('demo', *text[:7], 'mine', 'mine too'), 'was/b.txt': 'edited', 'mine/x': 'x', 'mine/y': 'y', 'notes.txt': 'n'}
    for how in ['enable', PAGE], ['install', PAGE, 'universal']:
        h.put(AGENTS, mine)
        h.do(*how)
        if how[0] == 'enable':
            check('a copy whose SKILL.md was edited: enable replaces nothing, with the address either, and has the command that does', h.code == 1 and h.has(AGENTS, mine) and not h.moved() and not h.root.exists()
                  and 'none of the copies of demo is from GitHub: maker/skills. Nothing was changed.' in h.out and re.search(r'install https://github\.com/maker/skills/tree/HEAD/skills/demo Universal"?$', h.out.strip()), h.out)
            continue
        check(f'{how[0]}: nobody can tell which version it is, so the author\'s comes and the edited one is moved away; what else is there stays', h.code == 0 and h.has(AGENTS, {'SKILL.md': new['SKILL.md'], 'old.txt': 'old', 'was/a.txt': 'a', 'was/b.txt': 'edited', 'mine/x': 'x', 'notes.txt': 'n'}) and h.noted(AGENTS, 'SKILL.md') and h.tells(AGENTS, 'SKILL.md'), h.out)
        check('and what cannot be told from a file of the person\'s is named', 'but not in this version: mine/, notes.txt, old.txt, was/. Perhaps left over' in h.out and 'delete only what you know' in h.out, h.out)
        h.daily()
        check('and only once', 'not in this version' not in h.do('status') + h.do('enable', 'demo'), h.out)
    # What waits is not downloaded, not even to compare it.
    for host, page in ('github.com', '/tree/main/'), ('gitlab.com', '/-/tree/main/'), ('codeberg.org', '/src/branch/main/'):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', old), age=20, host=host)
        h.put(AGENTS, old)
        h.do('enable', f'https://{host}/maker/skills{page}skills/demo')
        r.push(under('skills/demo', new))
        h.put(CODEX, {**old, 'SKILL.md': md('demo', *text[:7], 'mine', 'mine too')})
        world.asked.clear()
        h.do('install', f'https://{host}/maker/skills{page}skills/demo', 'codex')
        check(f'{host}, an edited copy while a version waits: that is not downloaded', 'waits until' in h.out and not any(r.head in a or '/HEAD/' in a for a in world.downloads()), (h.out, world.downloads()))


# A skill much of which is rewritten each time: eight of twelve lines are others from one version to the next, so that the newest does not know the first.
LABEL = {'github.com': 'GitHub', 'gitlab.com': 'GitLab', 'codeberg.org': 'Codeberg'}
TREE = {'github.com': '/tree/main/', 'gitlab.com': '/-/tree/main/', 'codeberg.org': '/src/branch/main/'}
lines_of = lambda n: [f'line {i}' for i in range(4)] + [f'line {i} of version {n}' for i in range(8)]
version_of = lambda n: {'SKILL.md': md('demo', *lines_of(n)), f'only{n}.txt': f'{n}', 'same.txt': 'same'}
edited_of = lambda n: {**version_of(n), 'SKILL.md': md('demo', *lines_of(n), 'mine'), '.env': 'key'}
EDITED_1 = edited_of(1)
VERSION_3 = {**version_of(3), 'only1.txt': None, 'only2.txt': None}


def published(host='github.com', third=9):
    r = world.repo('maker/skills', under('skills/demo', version_of(1)), age=60, host=host)
    r.push(under('skills/demo', {**version_of(2), 'only1.txt': None}), ago=30)
    if third is not None:
        r.push(under('skills/demo', {**version_of(3), 'only2.txt': None}), ago=third)
    return r, f'https://{host}/maker/skills{TREE[host]}skills/demo'


@scenario
def an_edited_copy_of_an_old_version():
    # It is not known for this skill any more: nothing is lost, for it is moved away as a whole.
    for host in TREE:
        h, (r, url) = Home(), published(host)
        h.put(AGENTS, EDITED_1)
        h.do('enable', url)
        check(f'{host}: enable leaves an edited copy of an old version alone', h.code == 1 and h.has(AGENTS, EDITED_1) and not h.moved(), h.out)
        h.do('install', url, 'universal')
        check(f'{host}: install moves it away as a whole, with the login beside it', h.code == 0 and h.has(AGENTS, {**VERSION_3, '.env': None}) and h.moved(AGENTS) == EDITED_1 and h.noted(AGENTS, *EDITED_1)
              and f'\nReplaced in Universal: another skill of this name or one changed by hand. Now in {h.away}' in h.out, h.out)
        h.put(CLAUDE, FOREIGN)
        h.do('install', url, 'claude-code')
        check(f'{host}: so is another skill', h.code == 0 and h.has(CLAUDE, {**VERSION_3, '.env': None}) and h.moved(CLAUDE) == FOREIGN, h.out)

    # Enabled, but it could be put nowhere yet: there is no text of ours then.
    if WINDOWS or os.geteuid():
        h, (r, url) = Home(), published()
        h.put(AGENTS, edited_of(3))
        there = h.put(CLAUDE, FOREIGN)
        there.chmod(0o555)
        user = subprocess.Popen([sys.executable, '-c', 'input()'], cwd=there, stdin=subprocess.PIPE) if WINDOWS else None
        time.sleep(.5 if WINDOWS else 0)
        h.do('install', url, 'claude-code')
        check('the place is in use: the skill does not come yet, and no text of it is kept', h.code == 1 and h.has(CLAUDE, FOREIGN) and h.state() and not (h.root / 'demo/SKILL.md').exists(), (h.out, h.state()))
        user and user.communicate(b'\n')
        there.chmod(0o755)
        h.do('install', url, 'universal')
        check('the next install still knows an edited copy, and its login stays', h.has(AGENTS, {**VERSION_3, '.env': 'key'}), (h.out, h.moved()))

        # The same when the source changes: no copy of the former one passes for an edited one of the new.
        h, (r, url) = Home(), published()
        h.do('install', url, 'universal')
        was = all_in(h.path(AGENTS, 'demo'))
        world.repo('other/demo', {'SKILL.md': md('demo', 'quite', 'another', 'one'), 'theirs.txt': 'theirs'}, age=50)
        there = h.put(CLAUDE, FOREIGN)
        there.chmod(0o555)
        user = subprocess.Popen([sys.executable, '-c', 'input()'], cwd=there, stdin=subprocess.PIPE) if WINDOWS else None
        time.sleep(.5 if WINDOWS else 0)
        h.do('install', 'https://github.com/other/demo', 'claude-code')
        user and user.communicate(b'\n')
        there.chmod(0o755)
        check('another source comes, and its place is in use: the copy of the former one stays', all_in(h.path(AGENTS, 'demo')) == was and h.has(CLAUDE, FOREIGN), h.out)
        h.do('install', 'https://github.com/other/demo', 'universal')
        check('the next install moves that away as another skill, and says so', h.has(AGENTS, {'theirs.txt': 'theirs'}) and h.moved(AGENTS) == {k: v.decode() for k, v in was.items() if isinstance(v, bytes)}
              and re.search('Replaced in Universal: [^\n]*Now in ', h.out), (h.out, h.moved()))

        # But one that the person has edited, and that is still to go over, is known by nothing else.
        h, (r, url) = Home(), published()
        world.repo('other/demo', {'SKILL.md': md('demo', 'quite', 'another', 'one'), 'theirs.txt': 'theirs'}, age=50)
        h.do('install', url, 'universal')
        mine = h.path(AGENTS, 'demo/SKILL.md')
        mine.write_text(mine.read_text(encoding='utf-8') + 'mine\n', encoding='utf-8', newline='\n')
        edited = mine.read_text(encoding='utf-8')
        h.away.mkdir(exist_ok=True)
        h.away.chmod(0o555)
        with open(mine) if WINDOWS else contextlib.nullcontext():   # open in another program
            h.do('install', 'https://github.com/other/demo', 'universal')
        h.away.chmod(0o755)
        check('another source is to come into an edited copy, and cannot yet: it is said', mine.read_text(encoding='utf-8') == edited and 'tried again by itself' in h.out, h.out)
        h.daily()
        check('the next start brings it, and the edit is moved away', h.has(AGENTS, {'theirs.txt': 'theirs'}) and h.moved(AGENTS).get('SKILL.md') == edited and 'up to date' in h.do('status'), (h.out, h.moved()))

    # The host does not say what there was.
    h, (r, url) = Home(), published()
    h.put(AGENTS, EDITED_1)
    h.put(CLAUDE, FOREIGN)
    world.instead = lambda a: (503, b'down') if 'SKILL.md.atom' in a or 'commits?' in a else None
    h.do('enable', url)
    world.instead = None
    check('no answer about the older versions: nothing gives way', h.code == 1 and h.has(AGENTS, EDITED_1) and h.has(CLAUDE, FOREIGN) and 'did not answer' in h.out, h.out)

    # On already, and a version waits: that one is not looked at, and what gives way does so for the installed one.
    h, (r, url) = Home(), published(third=None)
    h.put(AGENTS, {**version_of(2)})
    h.do('enable', url)
    r.push(under('skills/demo', {**version_of(3), 'only2.txt': None}))
    h.daily()
    of_3 = {**version_of(3), 'SKILL.md': md('demo', *lines_of(3), 'mine'), '.env': 'key'}
    h.put(CODEX, edited_of(2))
    h.put(CLAUDE, of_3)
    h.put('.trae/skills', FOREIGN)
    world.asked.clear()
    h.do('install', url, 'codex', 'claude-code', 'trae')
    check('while a version waits: an edited copy of the installed one keeps its login, every other one is moved away as a whole, the waiting one is not downloaded',
          h.code == 0 and h.has(CODEX, {**version_of(2), '.env': 'key'}) and h.has(CLAUDE, {**version_of(2), '.env': None}) and h.moved(CLAUDE) == of_3 and h.has('.trae/skills', {**version_of(2), '.env': None})
          and h.moved('.trae/skills') == FOREIGN and 'What lies there now stays' not in h.out and not any(r.head in a for a in world.downloads()), (h.out, world.downloads()))
    h.daily(2.1)
    check('and then that one comes everywhere', all(h.has(d, {**VERSION_3, '.env': key}) for d, key in ((CODEX, 'key'), (CLAUDE, None), ('.trae/skills', None))) and 'up to date' in h.do('status'), (h.out, h.state()))


@scenario
def what_the_host_does_not_tell():
    no_pushes = lambda a: (200, b'[]') if '/events' in a else None
    h, r = Home(), world.repo('maker/skills', under('skills/demo', version_of(1)), age=0.5, host='gitlab.com')
    h.put(AGENTS, version_of(1))
    world.instead = no_pushes
    h.do('enable', f'https://gitlab.com/maker/skills{TREE["gitlab.com"]}skills/demo')
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, FOREIGN)
    r.push(under('skills/demo', version_of(2)))
    h.daily()
    world.asked.clear()
    h.do('install', f'https://gitlab.com/maker/skills{TREE["gitlab.com"]}skills/demo', 'universal')
    check('the only copy is gone: a version that waits is not downloaded to compare another skill with it', not any(r.head in a and 'SKILL.md' in a for a in world.downloads()) and h.has(AGENTS, FOREIGN), (h.out, world.downloads()))

    if not WINDOWS:
        h, (r, url) = Home(), published()
        (h.put(AGENTS, EDITED_1) / 'SKILL.md').chmod(0)
        h.do('install', url, 'universal')
        for f in h.away.glob('*/*/SKILL.md'):
            f.chmod(0o644)
        check('a SKILL.md that may not be read: moved away with the rest', h.has(AGENTS, VERSION_3) and h.moved(AGENTS) == EDITED_1 and 'ermission' not in h.out, h.out)

    # Two that have it, and nobody knows which was first; then an address on a host that does not answer.
    h = Home()
    for owner in 'one', 'two':
        world.repo(f'{owner}/skills', under('skills/demo', version_of(1)), age=60, host='gitlab.com')
    h.put(AGENTS, version_of(1))
    world.instead = lambda a: (200, b'[]') if '/events' in a else (503, b'down') if 'codeberg' in a else None
    out = h.talk('1', 'https://codeberg.org/maker/skills', ESC)
    check('an address on a host that does not answer: it is said', 'did not answer' in out and '\n1.' not in out and 'nvocation' not in out, out)


def scripts(host='github.com', age=100):
    """A skill whose author changes scripts without touching SKILL.md. Returns its repository and what the folder had after each commit."""
    a, b = md('demo', 'one', 'two', 'three'), md('demo', 'one', 'two', 'three', 'four')
    had = [{'SKILL.md': a, 'run.sh': 'run 1', 'conf': 'conf', 'late': 'late 1', 'was/old.txt': 'old'}]
    for more in ({'x.sh': 'x 1'}, {'x.sh': 'x 2', 'run.sh': 'run 2'}, {'x.sh': 'x 3', 'SKILL.md': b, 'was/old.txt': None}, {'x.sh': 'x 4', 'late': 'late 2', 'new.txt': 'new'}):
        had.append({**had[-1], **more})
    r = world.repo('maker/skills', {**under('skills/demo', had[0]), 'README.md': 'x'}, host=host, age=age)
    for i, now in enumerate(had[1:], 1):
        r.push(under('skills/demo', now), ago=age - 10 * i)
    return r, had


@scenario
def which_version_a_copy_is():
    # A copy of a version that is not older than the wait itself, not edited.
    for host in TREE:
        for how in ['enable'], ['install', 'universal']:
            for told in False, True:   # does SKILL.md tell the versions apart?
                h = Home()
                first = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x 1', 'gone.sh': 'gone'}
                second = {**first, 'new.sh': 'new 1', 'x.sh': 'x 2', 'SKILL.md': md('demo', 'one', 'two', 'three', 'four' if told else 'three')}
                third = {**second, 'new.sh': 'new 2', 'x.sh': 'x 3', 'gone.sh': None, 'SKILL.md': md('demo', 'one', 'two', 'three', 'five' if told else 'three')}
                r = world.repo('maker/skills', under('skills/demo', first), host=host, age=60)
                r.push(under('skills/demo', second), ago=1)
                r.push(under('skills/demo', third), ago=0.2)
                h.put(AGENTS, {**second, 'conf': 'mine'})
                url = f'https://{host}/maker/skills{TREE[host]}skills/demo'
                h.do(how[0], url, *how[1:])
                said = h.out
                # install puts the latest version in at once, and with enable the one of today waits
                early = how == ['enable'] and [a for a in world.downloads() if r.head in a and '.sh' in a]
                in_time = h.has(AGENTS, second if how == ['enable'] else third)
                h.daily(2.1)
                h.daily(0.1)
                check(f'{host}, {how[0]}: a copy of yesterday\'s version, {"known by its SKILL.md" if told else "with the SKILL.md of all of them"}, becomes the new one, and nothing of one that waits is downloaded before',
                      h.has(AGENTS, {**third, 'conf': 'mine'}) and 'edited or damaged' not in h.do('status') and in_time and not early, (said, in_time, early, h.state(), h.out))

    # A file that the author has taken away without touching SKILL.md.
    h = Home()
    a, b = md('demo', 'one', 'two'), md('demo', 'one', 'two', 'three')
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': a, 'x.sh': 'x', 'gone.sh': 'gone'}), age=60)
    r.push({'skills/demo/between.sh': 'between'}, ago=50)
    r.push({'skills/demo/gone.sh': None, 'skills/demo/between.sh': None}, ago=40)
    r.push({'skills/demo/SKILL.md': b}, ago=30)
    h.put(AGENTS, {'SKILL.md': a, 'x.sh': 'x', 'gone.sh': 'gone'})
    h.do('enable', PAGE)
    check('what the author has taken away goes, though SKILL.md did not change with it', h.code == 0 and h.has(AGENTS, {'SKILL.md': b, 'x.sh': 'x', 'gone.sh': None}) and 'not in this version' not in h.out, h.out)
    h.do('disable', 'demo')
    h.put(AGENTS, {'SKILL.md': a, 'gone.sh': 'gone', 'between.sh': 'between'})
    h.do('enable', PAGE)
    check('one that came and went meanwhile is named', h.has(AGENTS, {'SKILL.md': b, 'gone.sh': None, 'between.sh': 'between'}) and 'not in this version: between.sh.' in h.out, h.out)
    h.path(AGENTS, 'demo/x.sh').unlink()
    check('status says of a missing file that it is, and what brings it', 'missing or empty: x.sh. To have them again: ' in h.do('status') and 'They stay' not in h.out, h.out)


@scenario
def status_of_a_skill_taken_away():
    """Somebody deletes a copy of a skill that is updated: what status says at once is what it says after the next check, which forgets that copy."""
    for what, gone in {'the folder': [''], 'what is in it': ['SKILL.md', 'x.sh'], 'SKILL.md': ['SKILL.md']}.items():
        for where, row in (([CLAUDE], 'demo (Universal) ENABLED'), ([AGENTS, CLAUDE], 'demo: it is in no folder now; after a month its updates are disabled by themselves')):
            h = Home()
            world.repo('maker/skills', under('skills/demo', {**V1, 'x.sh': 'x'}))
            for f in AGENTS, CLAUDE:
                h.put(f, {**V1, 'x.sh': 'x'})
            h.do('enable', PAGE)
            for f in where:
                for k in gone:
                    p = h.path(f, 'demo', k)
                    wipe(p) if p.is_dir() else p.unlink()
            at_once = h.do('status')
            h.daily(.1)
            dateless = lambda t: re.sub(r'last checked \d{4}-\d\d-\d\d', 'last checked DATE', t)   # midnight may fall between the two
            check(f'{what} is deleted in {len(where)} of 2 places', at_once.startswith(row + '\n') and 'missing or empty' not in at_once and dateless(at_once) == dateless(h.do('status')), (at_once, h.out))


@scenario
def a_skill_switched_off_by_another_name():
    """Somebody, or a manager of skills, renames SKILL.md: no program sees the skill then, and nothing comes to it until it has its name again. In a clone too."""
    nowhere = 'demo: it is in no folder now; after a month its updates are disabled by themselves\n'
    for clone in False, True:
        what = 'a clone' if clone else 'a folder'
        if clone:
            h, r, at, git = clone_on()
            under_it = lambda files: files
        else:
            h = Home()
            at = h.path(AGENTS, 'demo')
            under_it = lambda files: under('skills/demo', files)
            r = world.repo('maker/skills', under_it(V1))
            h.put(AGENTS, V1)
            h.do('enable', PAGE)
        (at / 'SKILL.md').rename(at / 'SKILL.md.disabled')
        there = {p.name: p.read_bytes() for p in at.iterdir() if p.is_file()}
        same = lambda: {p.name: p.read_bytes() for p in at.iterdir() if p.is_file()} == there
        check(f'{what} without its SKILL.md: status says that the skill is nowhere', h.do('status').startswith(nowhere) and 'missing or empty' not in h.out, h.out)
        h.daily()
        check(f'{what}: a day later nothing has come', same() and h.do('status').startswith(nowhere), (h.out, h.state()))
        for v in V2, {**V2, 'SKILL.md': md('demo', 'three'), 'three.txt': '3'}:
            r.push(under_it(v))
            later(h)
        check(f'{what}: nor do the next versions', same() and h.do('status').startswith(nowhere) and not h.moved(), (h.out, h.state()))
        check(f'{what}: enable does not bring it either, and says so', h.do('enable', 'demo') and h.code == 1 and same(), h.out)
        (at / 'SKILL.md.disabled').rename(at / 'SKILL.md')
        check(f'{what}: it has its name again, and status says what comes', 'is there again; the next daily check looks at it' in h.do('status'), h.out)
        h.daily()
        check(f'{what}: the next check brings the latest version', fine(h, r, git) if clone else h.has(AGENTS, {**V2, 'SKILL.md': md('demo', 'three'), 'three.txt': '3'}) and 'up to date;' in h.do('status'), (h.out, h.state()))
        check('and nothing had to give way', not h.moved(), h.moved())
        (at / 'SKILL.md').rename(at / 'SKILL.md.disabled')
        check(f'{what} switched off, then disabled: it is in no folder', 'It is in none of its folders any more.' in h.do('disable', 'demo') and (at / 'SKILL.md.disabled').exists(), h.out)

    def on(*places):
        h, r = Home(), world.repo('maker/skills', under('skills/demo', V1))
        for p in places:
            h.put(p, V1)
        h.do('enable', PAGE)
        return h, r, h.path(places[0], 'demo/SKILL.md')

    # In one of two programs: the other goes on, and the one comes after it.
    h, r, its = on(CLAUDE, AGENTS)
    its.rename(f'{its}.disabled')
    r.push(under('skills/demo', V2))
    later(h)
    check('switched off in one of two folders: the other is updated, that one is not', h.has(AGENTS, LATER) and h.has(CLAUDE, {**V1, 'SKILL.md': None}) and h.do('status').startswith('demo (Universal) ENABLED\n') and 'up to date;' in h.out, (h.out, h.state()))
    pathlib.Path(f'{its}.disabled').rename(its)
    h.daily()
    check('and when it has its name again, that one too', h.has(CLAUDE, LATER) and h.do('status').startswith('demo (Universal, Claude Code) ENABLED\n') and not h.moved(), (h.out, h.state()))
    # The state is lost meanwhile.
    h, r, its = on(AGENTS)
    its.rename(f'{its}.disabled')
    h.daily()
    r.push(under('skills/demo', V2))
    later(h)
    harmed(h.root / 'demo/state', 'empty')
    h.daily()
    check('switched off, and the state is lost: nothing comes', h.has(AGENTS, {**V1, 'SKILL.md': None}), (h.out, h.state()))
    pathlib.Path(f'{its}.disabled').rename(its)
    later(h)
    check('and it is brought up to date afterwards', h.has(AGENTS, LATER) and 'up to date;' in h.do('status') and not h.moved(), (h.out, h.state()))
    # `install` leaves it alone.
    h, r, its = on(AGENTS)
    its.rename(f'{its}.disabled')
    h.do('install', PAGE, 'universal')
    check('install does not put it there, and says why', h.code == 1 and h.has(AGENTS, {**V1, 'SKILL.md': None}) and 'has no SKILL.md: left alone' in h.out, h.out)
    # An empty one has its name: it is mended.
    for what in b'', b'\0' * 100:
        h, r, its = on(AGENTS)
        its.write_bytes(what)
        h.daily(.1)
        check(f'a SKILL.md of {len(what)} zeros is mended', h.has(AGENTS, V1) and 'up to date;' in h.do('status'), h.out)
    # A clone in which git was killed between taking the old SKILL.md away and writing the new one.
    def killed(lock=True):
        h, r, clone, git = clone_on()
        r.push(V2)
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', r.head)
        git('update-ref', f'refs/skill-refresher/{r.head}', r.head)
        (clone / 'SKILL.md').unlink()
        if lock:
            (clone / '.git/index.lock').write_text('')
        return h, r, clone, git

    h, r, clone, git = killed()
    h.daily(2.1)
    check('killed just at the SKILL.md of a clone: the lock that git has left is named', 'index.lock' in h.do('status'), (h.out, h.state()))
    (clone / '.git/index.lock').unlink()
    h.daily()
    check('and without it the clone becomes whole', fine(h, r, git), (h.out, git('status', '--porcelain')))
    h, r, clone, git = killed()
    h.do('disable', 'demo')
    check('disabled then: it is said that the clone is there without its SKILL.md, and who knows more', 'its SKILL.md is not there, so no program sees the skill. git status tells there' in h.out and 'What is there of it is not whole.' in h.out and
          'in none of its folders' not in h.out and 'enable the updates once more' not in h.out and not h.state(), h.out)
    h, r, clone, git = killed(lock=False)
    h.do('disable', 'demo')
    check('disabled without a lock: the clone is whole again, and nothing else is said', (clone / 'SKILL.md').is_file() and git('status', '--porcelain') == '' and 'broken off' not in h.out and 'not whole' not in h.out and not h.state(), h.out)


@scenario
def edits_in_an_ordinary_folder():
    page = PAGE.replace('github.com/maker/skills/tree', 'gitlab.com/maker/skills/-/tree'), PAGE.replace('github.com/maker/skills/tree/main', 'codeberg.org/maker/skills/src/branch/main')
    pages = {'github.com': PAGE, 'gitlab.com': page[0], 'codeberg.org': page[1]}
    # A copy that somebody else has put there: its version is known by SKILL.md alone, and that says little.
    for host in pages:
        for n in range(4):
            h = Home()
            r, had = scripts(host)
            h.put(AGENTS, had[n])
            h.do('enable', pages[host])
            check(f'{host}, a copy of version {n + 1}, not edited, becomes exactly the new one', h.code == 0 and h.has(AGENTS, had[4]) and not h.moved() and 'not as the author' not in h.out, (h.out, h.state()))
            if host == 'github.com':
                check(f'and that costs few requests ({60 - world.left})', 60 - world.left <= 6, world.asked)
        h = Home()
        r, had = scripts(host)
        h.put(AGENTS, {**had[2], 'conf': 'mine', 'run.sh': 'mine', 'x.sh': 'mine', 'late': 'mine', 'new.txt': 'mine', 'own.txt': 'mine', 'was/old.txt': 'mine'})
        h.do('enable', pages[host])
        check(f'{host}, edited before it was enabled: what the author has not changed since stays, the rest is the author\'s, a file of one\'s own stays',
              h.code == 0 and h.has(AGENTS, {**had[4], 'conf': 'mine', 'run.sh': 'mine', 'new.txt': 'mine', 'own.txt': 'mine', 'was/old.txt': 'mine'}) and h.noted(AGENTS, 'late', 'x.sh')
              and h.tells(AGENTS, 'late', 'x.sh'), (h.out, h.state()))
        h = Home()
        r, had = scripts(host)
        h.put(AGENTS, {**had[2], 'conf': 'mine', 'run.sh': 'mine', 'late': 'mine'})
        h.do('enable', pages[host])
        check(f'{host}, which of the versions with this SKILL.md it was the other files tell', h.code == 0 and h.has(AGENTS, {**had[4], 'conf': 'mine', 'run.sh': 'mine'}) and h.moved(AGENTS) == {'late': 'mine'} and h.tells(AGENTS, 'late'), (h.out, h.state()))
        out = h.do('status')
        check('status names what is not as the author has it, and how to get theirs', 'edited or damaged: conf, run.sh. They stay' in out and f'install {pages[host].replace("/main/", "/HEAD/")} Universal' in out, out)

    # No answer is not a no.
    h = Home()
    r, had = scripts()
    h.put(AGENTS, {**had[1], 'conf': 'mine'})
    world.instead = lambda a: (503, b'down') if 'x.sh' in a or 'conf' in a else None
    h.do('enable', PAGE)
    check('no answer about the history of a file: nothing is replaced', h.code == 1 and h.has(AGENTS, {**had[1], 'conf': 'mine'}) and 'did not answer' in h.out, h.out)
    world.instead = None
    h.do('enable', PAGE)
    check('and with one it goes on', h.code == 0 and h.has(AGENTS, {**had[4], 'conf': 'mine'}), h.out)

    # From then on.
    h.put(AGENTS, {'new2.txt': 'mine', 'run.sh': 'mine', 'late': '', 'was/more.txt': 'mine'})
    h.do('enable', PAGE)
    check('enable once more: edits stay, what was damaged comes again', h.code == 0 and h.has(AGENTS, {**had[4], 'conf': 'mine', 'run.sh': 'mine'}), h.out)
    r.push({'skills/demo/new2.txt': 'author', 'skills/demo/run.sh': 'run 3'})
    h.daily()
    h.daily(2.1)
    now = {**had[4], 'conf': 'mine', 'run.sh': 'run 3', 'new2.txt': 'mine'}
    check('a new version replaces an edited file that it changes, which is moved away; a file of one\'s own that it brings too stays', h.has(AGENTS, now) and h.noted(AGENTS, 'run.sh'), h.state())
    check('status says so', 'installed version: new2.txt. The next check' in h.do('status') and 'edited or damaged: conf. They' in h.out and h.tells(AGENTS, 'run.sh'), h.out)
    h.daily()
    check('and from the next check on that it is no version of the author\'s', 'edited or damaged: conf, new2.txt. They' in h.do('status') and 'installed version' not in h.out, h.out)
    h.put(AGENTS, {'conf': 'mine once more'})
    r.push({'skills/demo/new2.txt': 'author 2'})
    h.daily()
    h.daily(2.1)
    now = {**now, 'new2.txt': 'author 2', 'conf': 'mine once more'}
    check('from then on it is a file of the skill that they have edited: it is moved away when the author changes theirs', h.has(AGENTS, now) and h.noted(AGENTS, 'run.sh', 'new2.txt') and h.moved()['new2.txt'] == 'mine', (h.state(), h.note(AGENTS)))
    h.put(CODEX, {**had[4], 'run.sh': 'run 3', 'new2.txt': 'author 2', 'conf': 'mine too', 'late': 'mine too'})
    h.daily()
    check('a copy in another program with edits: they stay too', h.has(CODEX, {'conf': 'mine too', 'late': 'mine too'}) and len(h.state()['dir']) == 2, h.state())
    h.do('install', PAGE, 'universal')
    check('install with the address brings the author\'s and says where the edited ones are now', h.code == 0 and h.has(AGENTS, {**now, 'conf': 'conf'}) and h.has(CODEX, {'conf': 'mine too'}) and h.moved()['conf'] == 'mine once more' and h.tells(AGENTS, 'conf'), h.out)
    now['conf'] = 'mine'
    h.put(AGENTS, {'conf': 'mine'})
    h.do('disable', 'demo')
    h.do('enable', PAGE)
    check('off and on: edits stay', h.code == 0 and h.has(AGENTS, now) and h.has(CODEX, {'conf': 'mine too', 'late': 'mine too'}), (h.out, h.state()))
    h.path(AGENTS, 'demo/new2.txt').unlink()
    h.path(AGENTS, 'demo/x.sh').write_text('')
    world.asked.clear()
    h.daily()
    check('at the next check, though there is nothing new', h.has(AGENTS, {'new2.txt': 'author 2', 'x.sh': 'x 4', 'conf': 'mine'}) and len(world.downloads()) == 2, (h.state(), world.downloads()))
    h.path(AGENTS, 'demo/x.sh').unlink()
    h.put(AGENTS, {'x.sh/mine': 'mine'})
    h.do('status')
    check('a folder of the person\'s in the place of a file: status names the file', 'these files are missing or empty: x.sh' in h.out, h.out)
    h.daily()
    check('and at the next check the folder is moved away and the file comes again', h.has(AGENTS, {'x.sh': 'x 4', 'conf': 'mine'}) and h.moved(AGENTS)['x.sh/mine'] == 'mine' and h.noted(AGENTS, *h.moved(AGENTS)), (h.note(AGENTS), h.moved(AGENTS), h.do('status')))
    h.path(AGENTS, 'demo/SKILL.md').write_bytes(bytes(100))
    h.daily()
    h.do('enable', 'demo')
    check('a SKILL.md of zero bytes is put right', h.has(AGENTS, {'SKILL.md': had[4]['SKILL.md']}), (h.out, h.state()))
    first = {'SKILL.md': md('demo', 'one', 'two'), 'run.sh': long('run'), 'old.sh': long('old'), 'conf': long('conf')}
    for empty in (b'', bytes(100)):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', first), age=60)
        now = {**first, 'SKILL.md': md('demo', 'one', 'two', 'three')}
        r.push(under('skills/demo', now), ago=30)
        there = {**first, 'SKILL.md': empty.decode(), 'conf': long('mine'), '.env': 'key'}
        h.put(AGENTS, there)
        h.do('install', PAGE, 'universal')
        check('a copy whose SKILL.md is empty, not known so far: install moves it away as a whole, and why is said', h.code == 0 and h.has(AGENTS, {**now, '.env': None}) and h.moved(AGENTS) == there and '\nReplaced in Universal: with an empty or damaged SKILL.md. Now in' in h.out, (h.out, h.state()))


def a_day(h, days=1):   # what is asked about the skill on it
    world.asked.clear()
    h.daily(days)
    return [a for a in world.asked if 'skill-refresher' not in a]


NOT_ALL = 'not all its files are as in the latest version; the wait is'


@scenario
def something_else_puts_an_older_version_back():
    """Git, a backup, a tool for dotfiles, a second computer work on the same folders."""
    h = Home()
    r, had = scripts()
    h.put(AGENTS, had[4])
    h.put(CODEX, had[4])
    h.do('enable', PAGE)
    idle = a_day(h)
    check('a day on which nothing differs: nothing is downloaded, no file is asked about', len(idle) <= 2 and not world.downloads(), idle)
    now = {**had[4], 'x.sh': 'x 5', 'new.txt': None, 'more.txt': 'more'}
    r.push(under('skills/demo', now))
    later(h)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, {**had[4], 'conf': 'mine', 'own.txt': 'mine'})
    out = h.do('status')
    check('the version before, put back: status does not call it the latest one, and says what comes of it', NOT_ALL in out
          and 'are missing or empty: more.txt.' in out and 'are not as in the installed version: conf, x.sh, new.txt. The next check brings those up to date that are only of another version, but for what is larger than 1 MB; what was edited stays.' in out and 'Codex: ' not in out, out)
    asked = a_day(h)
    check('the next check brings it up, and what was edited stays', h.has(AGENTS, {**now, 'conf': 'mine', 'own.txt': 'mine'}) and h.has(CODEX, now) and not h.moved() and not h.note(AGENTS), (h.out, h.state()))
    check('only what differs is downloaded', len([a for a in world.downloads() if '/x.sh' in a or '/more.txt' in a]) == 2 and not [a for a in world.downloads() if '/SKILL.md' in a or '/new.txt' in a], asked)
    out = h.do('status')
    check('status names the edited one', NOT_ALL in out and 'edited or damaged: conf. They stay' in out and 'more.txt' not in out, out)
    out = h.talk('1', ESC)
    check('so does the dialogue', 'Not all its files are as in the latest version. New versions wait 2 days.' in out and 'edited or damaged: conf. They stay' in out and 'The latest version is installed' not in out, out)
    check('about an edited file nobody is asked again', len(a_day(h)) == len(idle) and len(a_day(h)) == len(idle), (idle, world.asked))
    h.put(AGENTS, {'conf': 'mine too'})
    a_day(h)
    check('about another text of it once', len(a_day(h)) == len(idle) and h.has(AGENTS, {'conf': 'mine too'}) and [x.split(' ')[2] for x in h.state()['edit']] == ['conf'], (h.state(), world.asked))
    h.put(AGENTS, {'conf': 'conf'})
    a_day(h)
    check('taken back: all is as it was', 'up to date;' in h.do('status') and not h.state()['edit'] and not [x for x in h.state()['dir'] if not x.startswith('ok - ')], (h.out, h.state()))

    # One that the state does not know any more.
    for how in 'day', 'enable':
        wipe(h.path(AGENTS, 'demo'))
        h.put(AGENTS, {**had[1], 'conf': 'mine'})
        h.daily() if how == 'day' else h.do('enable', 'demo')
        check(f'a much older version, {how}: it becomes exactly the installed one, and what was edited stays', h.has(AGENTS, {**now, 'conf': 'mine', 'was/old.txt': None}) and not h.moved() and 'edited or damaged: conf.' in h.do('status'), (h.out, h.state()))
    h.put(AGENTS, {'conf': 'conf', 'x.sh': 'x 2', 'late': '\0' * 90})
    out = h.do('status')
    check('single files: status says which', 'missing or empty: late.' in out and 'not as in the installed version: x.sh. The next' in out, out)
    h.daily()
    check('an old one, and one full of zeros: both come at the next check', h.has(AGENTS, now) and 'up to date;' in h.do('status'), (h.out, h.state()))

    # Nobody answers.
    h.put(AGENTS, {'x.sh': 'x 1', 'conf': 'mine'})
    world.instead = lambda a: (503, b'down') if '/conf' in a or '/x.sh' in a else None
    h.daily()
    check('no answer about a file: it stays', h.has(AGENTS, {'x.sh': 'x 1', 'conf': 'mine'}), h.out)
    world.instead = None
    h.daily()
    check('and with an answer it comes', h.has(AGENTS, {**now, 'conf': 'mine'}), (h.out, h.state()))

    # The author's next version in between.
    h.put(AGENTS, {'conf': 'conf'})
    last = {**now, 'x.sh': 'x 6', 'more.txt': None}
    r.push(under('skills/demo', last))
    h.daily(.1)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, had[4])
    h.daily(.1)
    check('put back while the next one waits: the installed one comes, and not the one that waits', h.has(AGENTS, now) and h.state()['waiting'], (h.out, h.state()))
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, had[4])
    h.daily(2.1)
    check('put back on the day on which the next one comes: that comes', h.has(AGENTS, last) and h.has(CODEX, last) and not h.moved(), (h.out, h.state()))
    r.push({k: None for k in r.files if k.startswith('skills/')} | {'README.md': 'nothing'})
    h.daily()
    h.put(AGENTS, {'x.sh': 'x 5'})
    h.daily()
    out = h.do('status')
    check('the author has taken the skill away: what was put back stays, and is named without a promise', h.has(AGENTS, {'x.sh': 'x 5'}) and 'not as in the installed version: x.sh.\n' in out, out)

    # What was there before the skill was enabled, or moved by its author.
    h = Home()
    r, had = scripts()
    h.put(AGENTS, had[2])
    h.do('enable', PAGE)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, had[2])
    asked = a_day(h)
    check('what lay there when it was enabled, put back: it is brought up, and no file is asked about', h.has(AGENTS, had[4]) and not [a for a in asked if '/commits/' in a and '/skills/demo/' in a], (asked, h.state()))
    r.push({**{f'skills/demo/{k}': None for k in had[4]}, **under('tools/demo', had[4])})
    h.daily(.1)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, {**had[0], 'conf': 'mine'})
    h.daily(.1)
    check('the author has moved it, and a version from before that is put back: it is brought up too, and what was edited stays',
          h.state()['path'] == 'tools/demo' and h.has(AGENTS, {**had[4], 'conf': 'mine', 'was/old.txt': None}) and not h.moved(), (h.out, h.state()))


@scenario
def something_else_brings_the_version_that_waits():
    def waits(**more):
        h = Home()
        r, had = scripts()
        h.put(AGENTS, {**had[4], **more})
        h.put(CODEX, had[4])
        h.do('enable', PAGE)
        now = {**had[4], 'x.sh': 'x 5', 'new.txt': None, 'more.txt': 'more'}
        r.push(under('skills/demo', now))
        h.daily(.1)
        h.path(AGENTS, 'demo/new.txt').unlink()
        h.put(AGENTS, {k: v for k, v in now.items() if v is not None and k not in more})
        return h, r, had, now
    LATER_ONE = 'these files are from a later version than the installed one, for something else has put them there: x.sh, more.txt. They stay as they are until the next version is installed.'
    h, r, had, now = waits(conf='mine')
    out = h.do('status')
    check('status says that something else has put it there', LATER_ONE in out and 'missing' not in out and 'waits until' in out, out)
    a_day(h, .1)
    a_day(h, .1)
    check('it is left alone, and nothing of it is downloaded', h.has(AGENTS, {**now, 'conf': 'mine'}) and h.has(CODEX, had[4]) and not [a for a in world.downloads() if r.head in a] and not h.moved(), (h.out, h.state()))
    check('and status still says so', LATER_ONE in h.do('status') and 'edited or damaged: conf.' in h.out, h.out)
    h.daily(2.1)
    out = h.do('status')
    check('the wait is over: both have it, and what was edited stays', h.has(AGENTS, {**now, 'conf': 'mine'}) and h.has(CODEX, now) and not h.moved() and 'later version' not in out and 'edited or damaged: conf.' in out, (out, h.state()))

    h, r, had, now = waits()
    last = {**now, 'x.sh': 'x 6', 'more.txt': None, 'last.txt': 'last'}
    r.push(under('skills/demo', last))
    h.daily(.1)
    h.daily(.1)
    check('another one has come out meanwhile: it is still a later one than the installed', h.has(AGENTS, now) and LATER_ONE in h.do('status'), (h.out, h.state()))
    h.daily(2.1)
    check('and becomes exactly the last one', h.has(AGENTS, last) and h.has(CODEX, last) and not h.moved() and 'up to date;' in h.do('status'), (h.out, h.state()))

    h, r, had, now = waits()
    r.push(under('skills/demo', {**had[4], 'more.txt': None}))
    h.daily(.1)
    h.daily(.1)
    check('the author has withdrawn it: the installed one comes back', h.has(AGENTS, {**had[4], 'more.txt': None}) and not h.moved() and 'up to date;' in h.do('status') and not [x for x in h.state()['had'] if x[0] == '+'], (h.out, h.state()))

    h, r, had, now = waits()
    h.do('disable', 'demo')
    h.do('enable', PAGE)
    h.daily(.1)
    h.daily(2.1)
    check('disabled and enabled meanwhile: the same in the end', h.has(AGENTS, now) and h.has(CODEX, now) and not h.moved(), (h.out, h.state()))


@scenario
def what_lies_there_is_of_which_version():
    """A file that is missing is no sign of another version: what the person has edited stays"""
    def on(files, **more):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', files), age=100)
        h.put(AGENTS, files)
        h.do('enable', PAGE)
        return h, r
    first = {'SKILL.md': md('demo', 'x', 'y'), 'a.py': 'a\n', 'conf': 'c1\n', 'old.txt': 'old\n'}
    for how in 'day', 'enable':
        h, r = on(first)
        now = {**first, 'conf': 'c2\n', 'new.txt': 'new\n'}
        r.push(under('skills/demo', now))
        later(h)
        h.put(AGENTS, {'conf': 'c2\nmine\n'})
        h.daily()
        h.path(AGENTS, 'demo/new.txt').unlink()
        h.daily() if how == 'day' else h.do('enable', 'demo')
        check(f'one file edited and another one deleted, {how}: that one comes again, and the edit stays', h.has(AGENTS, {**now, 'conf': 'c2\nmine\n'}) and not h.moved(), (h.out, h.moved(), h.state()))
    h, r = on(first)
    now = {**first, 'conf': 'c2\n', 'old.txt': None}
    r.push(under('skills/demo', now))
    later(h)
    h.put(AGENTS, {'conf': 'c2\nmine\n', 'old.txt': 'old\n'})
    h.daily()
    check('a file that the author has dropped is put back beside an edited one: it says nothing of the other one\'s version', h.has(AGENTS, {**now, 'conf': 'c2\nmine\n'}) and not h.moved(), (h.out, h.moved(), h.state()))
    h, r = on(first)
    r.push(under('skills/demo', now))
    h.daily(.1)
    h.put(AGENTS, {'conf': 'c1\nmine\n'})
    h.path(AGENTS, 'demo/old.txt').unlink()
    out = h.do('status')
    h.daily(.1)
    check('the same while a version waits that changes the one and has the other no more: the folder is not ahead', 'later version' not in out and 'missing or empty: old.txt.' in out and h.has(AGENTS, {**first, 'conf': 'c1\nmine\n'}), (out, h.out, h.state()))
    h.daily(2.1)
    check('and when it comes the edit gives way, as always', h.has(AGENTS, now) and h.moved() == {'conf': 'c1\nmine\n'}, (h.out, h.moved()))

    h, r = on(first)
    now = {**first, 'conf': 'c2\n', 'new.txt': 'new\n'}
    r.push(under('skills/demo', now))
    h.daily(.1)
    h.put(AGENTS, {**now, 'conf': 'c2\nmine\n'})
    h.daily(.1)
    h.daily(2.1)
    check('the version that waits comes from elsewhere and is edited: the edit stays when its time has come', h.has(AGENTS, {**now, 'conf': 'c2\nmine\n'}) and not h.moved(), (h.out, h.moved(), h.state()))

    # A file that only the later version has lies beside an edit, and the author takes that version back: the folder goes back too, but for the edit.
    for edited in 'c1', 'c2':
        h, r = on(first)
        r.push(under('skills/demo', now))
        h.daily(.1)
        h.put(AGENTS, {'new.txt': 'new\n', 'conf': f'{edited}\nmine\n'})
        h.daily(.1)
        r.push({'skills/demo/new.txt': None, 'skills/demo/conf': first['conf']})
        h.daily(.1)
        check(f'the version that waited is taken back, and conf was edited from {edited}: the edit stays, what only that version had goes',
              h.has(AGENTS, {**first, 'conf': f'{edited}\nmine\n', 'new.txt': None}) and not h.moved(), (h.out, h.moved(), h.state()))

    # Something has brought one file of the version that waits, and the next version comes out before its time.
    h, r = on(first)
    r.push(under('skills/demo', {**first, 'a.py': 'a2\n', 'new.txt': 'new\n'}))
    h.daily(.1)
    h.put(AGENTS, {'a.py': 'a2\n'})
    h.daily(.1)
    r.push({'skills/demo/a.py': 'a3\n', 'skills/demo/new.txt': None})
    h.daily(.1)
    h.daily(.1)
    out = h.do('status')
    h.daily(2.1)
    check('a file of a version that waited and was overtaken is still known: it is no edit, and is replaced', 'are from a later version than the installed one, for something else has put them there: a.py.' in out
          and 'edited or damaged' not in out and h.has(AGENTS, {**first, 'a.py': 'a3\n'}) and not h.moved(), (out, h.moved(), h.state()))
    h.daily()
    check('and that version is forgotten when nothing of it lies there any more', not any(l.startswith('+') for l in h.state()['had']), h.state()['had'])

    # The version that somebody has put back is not known here, and one of the questions about it gets no answer: no bit of each.
    older = {'SKILL.md': md('demo', 'x', 'y'), 'a.py': 'a\n', 'b.py': 'b\n'}
    for what, part in ('of the files of that version', '/git/trees/'), ('of the history of a file', 'a.py'):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', older), age=100)
        newest = {'SKILL.md': md('demo', 'x', 'z'), 'a.py': 'a2\n', 'b.py': 'b2\n'}
        r.push(under('skills/demo', newest), ago=50)
        h.put(AGENTS, newest)
        h.do('enable', PAGE)
        h.put(AGENTS, older)
        silent = []
        world.instead = lambda q: silent.append(q) or 'silent' if part in q else None
        h.daily(.1)
        world.instead = None
        then = h.has(AGENTS, older)
        h.daily()
        check(f'an unknown version was put back, and there is no word {what}: it stays whole, and is brought up a day later', silent and then and h.has(AGENTS, newest) and not h.moved(), (then, silent, h.out, h.moved(), h.state()))

    # The same where the version before the installed one has most in common with it, by a command too; and the answer that is missing may be the second of two.
    texts = lambda s, a, b, c: {'SKILL.md': md('demo', 'x', s), 'a.py': f'{a}\n', 'b.py': f'{b}\n', 'c.py': f'{c}\n'}
    oldest, middle, newest = {**texts('s0', 'a0', 'b1', 'c1'), 'z.txt': 'z\n'}, {**texts('s1', 'a1', 'b1', 'c1'), 'z.txt': None}, {**texts('s1', 'a1', 'b2', 'c2'), 'z.txt': None}
    for how in 'day', 'enable':
        for what, part in ('of the files of that version', '/git/trees/'), ('of the history of a file', 'SKILL.md'):
            h = Home()
            r = world.repo('maker/skills', under('skills/demo', oldest), age=100)
            r.push(under('skills/demo', middle), ago=50)
            h.put(AGENTS, {k: v for k, v in middle.items() if v})
            h.do('enable', PAGE)
            r.push(under('skills/demo', newest))
            later(h)
            h.put(AGENTS, oldest)
            silent = []
            world.instead = lambda q: silent.append(q) or 'silent' if part in q and not re.search('/HEAD:', q) else None   # the list of the latest version comes
            h.edit(day='2000-01-01')
            h.daily() if how == 'day' else h.do('enable', 'demo')
            world.instead = None
            out, then, day = h.out, h.has(AGENTS, oldest), h.state()['day']
            tried = h.do('status')
            h.daily()
            check(f'the version before the former one was put back, no word {what}, {how}: it stays whole, the check does not count, and a day later all is new', silent and then and day == '2000-01-01' and h.has(AGENTS, newest) and not h.moved()
                  and 'did not answer' in tried and (how == 'day' or 'did not answer' in out), (then, day, silent, out, tried, h.moved(), h.state()))

    # An edit that was made on the version that waits, and no answer about it at the very check at which its time has come.
    h, r = on(texts('s1', 'a1', 'b1', 'c1'))
    r.push(under('skills/demo', texts('s2', 'a2', 'b2', 'c2')))
    h.daily(.1)
    h.put(AGENTS, {**texts('s2', 'a2', 'b2', 'c2'), 'c.py': 'c2\nmine\n'})
    world.instead = lambda q: 'silent' if 'c.py' in q else None
    h.daily(2.1)
    world.instead = None
    check('no word about an edit made on the version that is installed now: the edit stays', h.has(AGENTS, {**texts('s2', 'a2', 'b2', 'c2'), 'c.py': 'c2\nmine\n'}) and not h.moved() and h.state()['waiting'] == '', (h.moved(), h.state()))

    # A large file is not read at a check: that the later version has one of that name is no sign of it.
    h, r = on(first)
    r.push(under('skills/demo', {**first, 'conf': 'c2\n', 'big.bin': 'b' * 1500000}))
    h.daily(.1)
    h.put(AGENTS, {'conf': 'c1\nmine\n', 'big.bin': 'm' * 1500000})
    h.daily(.1)
    h.daily(2.1)
    check('a large file of the same name as in the version that waits: the edit was made on the installed one and gives way',
          h.has(AGENTS, {'conf': 'c2\n', 'big.bin': 'm' * 1500000}) and h.moved() == {'conf': 'c1\nmine\n'}, (h.out, h.moved(), h.state()))

    # With the line ends of Windows.
    h = Home()
    had = [{'SKILL.md': md('demo', f'x{i}', 'y'), 'a.py': f'a\n{i}\n', 'b.py': f'b\n{i}\n'} for i in range(3)]
    r = world.repo('maker/skills', under('skills/demo', had[0]), age=100)
    for i in 1, 2:
        r.push(under('skills/demo', had[i]), ago=90 - 10 * i)
    h.put(AGENTS, had[2])
    h.do('enable', PAGE)
    h.put(AGENTS, had[0], eol='\r\n')
    h.daily()
    check('a much older version with other line ends, put back: it is brought up', h.has(AGENTS, had[2]) and not h.moved() and 'up to date;' in h.do('status'), (h.out, h.state()))

    # What is larger than 1 MB is not read every day.
    big = {**first, 'big.bin': '1' * 1500000}
    h, r = on(big)
    r.push(under('skills/demo', {'big.bin': '2' * 1500000}))
    later(h)
    h.put(AGENTS, {'big.bin': '1' * 1500000})
    h.daily()
    out = h.do('status')
    check('a large one, put back: status says that enable brings it', 'not as in the installed version: big.bin. The next check' in out and 'but for what is larger than 1 MB' in out and NOT_ALL in out, out)
    h.do('enable', 'demo')
    check('and it does', h.has(AGENTS, {**big, 'big.bin': '2' * 1500000}) and 'up to date;' in h.do('status'), h.out)
    h.put(AGENTS, {'big.bin': '3' * 1500000})
    h.do('enable', 'demo')
    h.daily()
    h.daily()
    check('a large one that was edited: what enable has found out is not forgotten', 'edited or damaged: big.bin.' in h.do('status') and 'next check' not in h.out, h.out)

    # Many edits, and a host that has the commit no more.
    many = {**first, **{f'n{i}': f'{i}\n' for i in range(9)}}
    h, r = on(many)
    idle = len(a_day(h))
    h.put(AGENTS, {f'n{i}': 'mine\n' for i in range(9)})
    a_day(h)
    check('many edited files: each is asked about once', len(a_day(h)) == idle and len(h.state()['edit']) == 9, (world.asked, h.state()))
    r.push(under('skills/demo', {'n1': 'new\n'}))
    later(h)
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, {**many, 'n1': 'new\n', 'conf': 'mine\n'})
    world.instead = lambda a: (404, b'{"message": "Not Found"}') if 'conf' in a else None
    h.daily()
    check('the host knows nothing of the commit: that is no answer, and nothing is noted', h.has(AGENTS, {'conf': 'mine\n'}) and not h.state()['edit'], (h.out, h.state()))
    world.instead = None
    h.daily()
    check('and the next day it is asked again', len(h.state()['edit']) == 1, h.state())

    # One that is refused is not waited for.
    h, r = on(first)
    r.push(under('skills/demo', {'a.py': 'a 2\n', 'pointer': 'version https://git-lfs.github.com/spec/v1\noid sha256:' + '0' * 64 + '\nsize 1\n'}))
    later(h)
    h.put(AGENTS, {'a.py': 'a 2\n'})
    h.daily()
    out = h.do('status')
    check('files of a version that cannot be installed', 'cannot be installed' in out and 'there: a.py. They stay as they are until the next version is installed.' in out and 'wait is over' not in out, out)

    # Only the case of a name has changed, where a system does not tell the two apart. Elsewhere a hard link stands for that.
    if not WINDOWS:
        h, r = on({**first, 'Readme.md': 'read\n'})
        r.push(under('skills/demo', {'Readme.md': None, 'README.md': 'read\n'}))
        later(h)
        if not h.path(AGENTS, 'demo/Readme.md').exists():
            os.link(h.path(AGENTS, 'demo/README.md'), h.path(AGENTS, 'demo/Readme.md'))
        check('a file under its former name in another case is the same file', 'up to date;' in h.do('status') and 'Readme.md' not in h.out, h.out)


@scenario
def something_else_moves_a_clone():
    h, r, clone, git = clone_on()
    r.push(V2)
    later(h)
    git('reset', '-q', '--hard', 'HEAD~1')
    out = h.do('status')
    check('a clone that was put back: status says so', 'git has an earlier version than the installed one. The next check brings it up to date' in out and NOT_ALL in out, out)
    h.daily()
    check('the next check brings it on', fine(h, r, git) and not h.moved(), h.out)
    git('reset', '-q', '--hard', 'HEAD~1')
    h.do('enable', 'demo')
    check('so does enable', fine(h, r, git), h.out)
    git('reset', '-q', '--hard', 'HEAD~1')
    (clone / 'same.txt').write_text('mine')
    h.daily()
    check('an edit that is in nobody\'s way stays', git('rev-parse', 'HEAD') == r.head and (clone / 'same.txt').read_text() == 'mine' and 'same.txt. This folder belongs to git, so they stay as they are' in h.do('status') and NOT_ALL in h.out, h.out)
    git('checkout', '-q', '--', 'same.txt')
    git('reset', '-q', '--hard', 'HEAD~1')
    (clone / 'SKILL.md').write_text('mine')
    at = git('rev-parse', 'HEAD')
    h.daily()
    check('one of a file that the version changes: it is left as it is, and said', git('rev-parse', 'HEAD') == at and (clone / 'SKILL.md').read_text() == 'mine' and 'you have changed SKILL.md in this folder' in h.do('status'), h.out)
    git('checkout', '-q', '--', 'SKILL.md')
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    at = git('rev-parse', 'HEAD')
    h.daily()
    check('a commit of the person\'s on the earlier one: it is left as it is, and said', git('rev-parse', 'HEAD') == at and OWN in h.do('status'), h.out)

    h, r, clone, git = clone_on()
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    at = git('rev-parse', 'HEAD')
    h.daily()
    check('a commit of the person\'s on the installed one: nothing is missing', git('rev-parse', 'HEAD') == at and 'up to date;' in h.do('status'), h.out)
    h, r, clone, git = clone_on()
    r.push(V2)
    h.daily()
    git('fetch', '-q', f'{world.web}github.com/maker/demo.git', 'main')
    git('merge', '-q', '--ff-only', 'FETCH_HEAD')
    out = h.do('status')
    check('a clone that was pulled while the version waits: status says that it is a later one', 'git has a later version than the installed one, for something else has put it there. It stays until the next version is installed.' in out and 'earlier' not in out and 'belongs to git' not in out, out)
    h.daily()
    check('and it stays so', git('rev-parse', 'HEAD') == r.head, h.out)
    h.daily(2.1)
    check('until the wait is over', fine(h, r, git), h.out)
    r.push({'same.txt': 'newer\n'})
    git('fetch', '-q', f'{world.web}github.com/maker/demo.git', 'main')
    git('merge', '-q', '--ff-only', 'FETCH_HEAD')
    git('update-ref', 'refs/remotes/origin/main', 'FETCH_HEAD')
    check('one that nobody has heard of yet: nothing in it is called changed', 'git has a later version than the installed one. It stays until the next version is installed.' in h.do('status') and 'belongs to git' not in h.out, h.out)
    later(h)
    (clone / 'same.txt').write_text('mine')
    git(*ME, 'commit', '-q', '-a', '-m', 'mine')
    check('a commit of the person\'s that changes a file: the file is named', 'not as in the installed version: same.txt. This folder belongs to git, so they stay as they are.' in h.do('status') and NOT_ALL in h.out, h.out)

    h, r, clone, git = clone_on()
    (clone / 'mine.txt').write_text('mine')
    git('add', 'mine.txt')
    check('a file that the person has added is not called changed', 'up to date;' in h.do('status') and 'mine.txt' not in h.out, h.out)
    git(*ME, 'commit', '-q', '-m', 'mine')
    check('nor is one that they have committed', 'up to date;' in h.do('status') and 'mine.txt' not in h.out, h.out)

    # Git puts some files there in another form than it keeps them, Git LFS above all.
    h, r, clone, git = clone_on()
    (h.dir / '.gitconfig').write_text('[filter "other"]\n\tclean = sed s/REAL/KEPT/\n\tsmudge = sed s/KEPT/REAL/\n', newline='\n')
    h.also = {'GIT_CONFIG_GLOBAL': str(h.dir / '.gitconfig')}
    r.push({'.gitattributes': 'big.* filter=other\n', 'big.txt': 'KEPT\n'})
    later(h)
    check('a file that git keeps in another form is as in the version', (clone / 'big.txt').read_text() == 'REAL\n' and 'up to date;' in h.do('status') and 'belongs to git' not in h.out, h.out)
    h.also = {}
    (h.dir / '.gitconfig').unlink()
    git('config', 'filter.other.clean', 'sed s/REAL/KEPT/')
    check('where the clone itself names what makes that form, the answer says what it may be', 'not as in the installed version: big.txt (perhaps it is only its own git filter, other, that makes it look so: this program does not start it). This folder belongs to git' in h.do('status'), h.out)
    h.daily()
    check('and nothing is done about it', (clone / 'big.txt').read_text() == 'REAL\n' and h.state()['dir'][0].startswith('ok - '), (h.out, h.state()['dir']))

    # The clone as it was, its .git too: it never had the commit of the installed version.
    h, r, clone, git = clone_on()
    copy = h.path('copy')
    shutil.copytree(clone, copy, symlinks=True)
    r.push(V2)
    later(h)
    check('(the next version is there)', fine(h, r, git), h.out)
    wipe(clone)
    shutil.copytree(copy, clone, symlinks=True)
    check('a backup has put the whole clone back: status says so', 'git has an earlier version than the installed one.' in h.do('status') and NOT_ALL in h.out, h.out)
    h.daily()
    check('and the next check brings it on', fine(h, r, git), h.out)

    # No answer of git is not a no: here it may not even be asked.
    h, r, clone, git = clone_on()
    git('config', 'include.path', '../.gitconfig')
    h.daily()
    check('a clone that git may not be asked about counts as it did', h.state()['dir'][0].startswith('ok - ') and 'up to date;' in h.do('status') and 'earlier' not in h.out, (h.out, h.state()['dir']))
    (clone / 'same.txt').write_text('mine')
    check('what is not as in the version is named there too', 'not as in the installed version: same.txt. This folder belongs to git, so they stay as they are.' in h.do('status') and NOT_ALL in h.out, h.out)


@scenario
def what_gh_skill_writes():
    """gh writes the head of SKILL.md anew: this is what gh 2.102.0 made of this one"""
    text = """---
name: demo
description: "Quoted: what it does"
license: 'MIT'
# a comment
allowed-tools: [Bash, Read]
metadata:
  version: "1.0"
  author: me
---

# Demo

x  
---
y
"""
    def by(tree, body=text.partition('---\n\n')[2]):
        return f"""---
allowed-tools:
    - Bash
    - Read
description: 'Quoted: what it does'
license: MIT
metadata:
    author: me
    github-path: skills/demo
    github-ref: refs/heads/main
    github-repo: https://github.com/maker/skills
    github-tree-sha: {tree}
    version: "1.0"
name: demo
---
{body}"""
    first = {'SKILL.md': text, 'run.sh': long('run'), 'gone.sh': long('gone')}
    last = {'SKILL.md': text + 'more\n', 'run.sh': long('run 2'), 'gone.sh': None}
    for behind in False, True:
        for mine in False, True:
            h = Home()
            r = world.repo('maker/skills', under('skills/demo', first), age=60)
            if behind:
                r.push(under('skills/demo', last), ago=30)
            tree = hosts.git(r.dir, 'rev-parse', f'{r.log[0][1]}:skills/demo').decode().strip()
            its = by(tree) + 'my own line\n' * mine
            h.put(AGENTS, {**first, 'SKILL.md': its})
            what = f'gh has put {"an older version" if behind else "the latest version"} there{", and the person has written into it" if mine else ""}'
            h.do('enable', 'demo')
            out = h.out + h.do('status')
            if mine and not behind:
                check(f'{what}: that stays, and is named', h.has(AGENTS, {**first, 'SKILL.md': its}) and 'edited or damaged: SKILL.md.' in out and not h.moved(), out)
            else:
                check(f'{what}: {"it is moved away" if mine else "nothing counts as edited"}', h.has(AGENTS, last if behind else {'run.sh': first['run.sh']}) and (h.moved() == {'SKILL.md': its} if mine else not h.moved() and 'edited' not in out and 'up to date;' in out), (out, h.moved(), h.state()))
            n = len(a_day(h))
            check('and the next days ask nothing about it', n <= 2 and len(a_day(h)) == n, world.asked)
    # A comment in the head is the person's, for gh leaves the author's out.
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', first), age=60)
    its = by(hosts.git(r.dir, 'rev-parse', 'HEAD:skills/demo').decode().strip()).replace('license:', '# never use rm here\nlicense:')
    h.put(AGENTS, {**first, 'SKILL.md': its})
    h.do('enable', 'demo')
    check('a comment that the person has written into the head stays', h.has(AGENTS, {**first, 'SKILL.md': its}) and 'edited or damaged: SKILL.md.' in h.do('status'), (h.out, h.state()))
    # A text of several lines: what is in it is no comment, and the order of its lines counts.
    lines = ['name: demo', 'description: |-', '    # first', '    second', '', '    third: 3', 'license: MIT']
    for moved, by_two in (False, False), (False, True), (1, False), (2, False):   # gh sets them in by four, whatever the author does
        block = {'SKILL.md': '\n'.join(['---', *[x[2:] if by_two and x[:1] == ' ' else x for x in lines], '---', '', 'x', ''])}
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', block), age=60)
        now = by(hosts.git(r.dir, 'rev-parse', 'HEAD:skills/demo').decode().strip(), 'x\n').splitlines()
        its = [*lines[1:6], 'license: MIT', *[x for x in now if x.startswith(('metadata', '    github-'))], 'name: demo']
        if moved == 1:
            its[1], its[2] = its[2], its[1]
        elif moved:
            its[2] = '  ' + its[2]
        h.put(AGENTS, {'SKILL.md': '\n'.join(['---', *its, '---', 'x', ''])})
        h.do('enable', 'demo')
        check(f'a text of several lines in the head{", two of them changed about" if moved == 1 else ", one of them set in further" if moved else ", set in by two" if by_two else ""}', ('edited or damaged: SKILL.md.' in h.do('status')) == bool(moved) and h.has(AGENTS, block) != bool(moved), (h.out, h.state()))
    # Afterwards: gh update puts another version there, or the same one once more.
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', first), age=60)
    r.push(under('skills/demo', last), ago=30)
    h.put(AGENTS, {k: v for k, v in last.items() if v})
    h.do('enable', PAGE)
    for i, files in enumerate((first, last)):
        tree = hosts.git(r.dir, 'rev-parse', f'{r.log[i][1]}:skills/demo').decode().strip()
        h.put(AGENTS, {**{k: v for k, v in files.items() if v}, 'SKILL.md': by(tree, files['SKILL.md'].partition('---\n\n')[2])})
        h.daily()
        out = h.do('status')
        check(f'gh puts {"an older version" if not i else "the installed version"} there afterwards: the next check makes the installed one of it', h.has(AGENTS, {'run.sh': last['run.sh'], 'gone.sh': None}) and not h.moved() and 'up to date;' in out and 'edited' not in out, (out, h.state()))


@scenario
def what_a_folder_had_before():
    # Two folders with different versions, and a break: what each of them had before is known of each.
    h = Home()
    r, had = scripts()
    h.put(AGENTS, had[4])
    h.put(CODEX, had[4])
    h.do('enable', PAGE)
    h.put(AGENTS, {'conf': 'mine', 'own.txt': 'mine', 'was/x': 'in the way'})
    link(h.path(AGENTS, 'demo/dir'), h.put('elsewhere', {'x': 'x'}))
    r.push({'skills/demo/conf': 'conf 2', 'skills/demo/a.txt': 'a', 'skills/demo/own.txt': 'author', 'skills/demo/late': 'late 3', 'skills/demo/b.txt': 'b 2', 'skills/demo/dir/z': 'z'})
    h.daily()
    h.daily(2.1)
    s = h.state()
    check('(a link is in the way, so nothing is done there)', h.has(AGENTS, {**had[4], 'conf': 'mine', 'own.txt': 'mine'}) and s['dir'][0].startswith('new ') and s['dir'][1].startswith('ok ') and any(line.startswith(s['dir'][0].split()[1]) for line in s['had']), s)
    h.put(AGENTS, {'late': 'late 3', 'b.txt': 'b 2'})   # as if it had been broken off after these two
    r.push({'skills/demo/late': 'late 2', 'skills/demo/b.txt': 'b 3', 'skills/demo/own.txt': 'author 2'})
    h.daily()
    h.put(CODEX, {'conf': 'mine too'})
    (os.rmdir if WINDOWS else os.unlink)(h.path(AGENTS, 'demo/dir'))
    h.daily(2.1)
    check('broken off, and a newer version has come out: what the program had put there is no edit, and the person\'s is not taken for the author\'s',
          h.has(AGENTS, {**had[4], 'conf': 'conf 2', 'a.txt': 'a', 'own.txt': 'mine', 'late': 'late 2', 'b.txt': 'b 3', 'dir/z': 'z'}) and h.noted(AGENTS, 'conf'), h.state())
    check('the other folder, which had the version between, is held against that one', h.has(CODEX, {**had[4], 'conf': 'mine too', 'own.txt': 'author 2', 'b.txt': 'b 3'}), h.state())
    s = h.state()
    check('then nothing of that is kept but what the version before had', {line.split()[0] for line in s['had']} == {s['former']}, s)

    # Moved, with the same SKILL.md, after a script had been changed.
    h = Home()
    a = {'SKILL.md': md('demo', 'one', 'two'), 'x.sh': 'x 1', 'conf': 'conf'}
    r = world.repo('maker/skills', {**under('old/demo', a), 'README.md': 'x'}, age=100)
    r.push({'old/demo/x.sh': 'x 2'}, ago=80)
    r.push({**under('old/demo', dict.fromkeys(a)), **under('skills/demo', {**a, 'x.sh': 'x 2'})}, ago=60)
    h.put(AGENTS, a)
    h.do('enable', PAGE)
    check('a copy from before the skill was moved, not edited, becomes the new one', h.code == 0 and h.has(AGENTS, {**a, 'x.sh': 'x 2'}), (h.out, h.state()))

    # The same, found by the daily run, and the host does not answer about the old folder until the second attempt: no answer is not a no.
    h = Home()
    r = world.repo('maker/skills', {**under('old/demo', {**a, 'x.sh': 'x 0'}), 'README.md': 'x'}, age=100)
    for n in 1, 2:
        r.push({'old/demo/x.sh': f'x {n}'}, ago=90 - n * 5)
    r.push({**under('old/demo', dict.fromkeys(a)), **under('skills/demo', {**a, 'x.sh': 'x 2'})}, ago=60)
    h.put(AGENTS, {**a, 'x.sh': 'x 2'})
    h.do('enable', PAGE)
    h.put(CODEX, a)
    mark, asked = h.path('second'), []
    h.path('on-sleep.cmd' if WINDOWS else 'on-sleep').write_text('@echo x > "%~dp0second"\n' if WINDOWS else f'echo x > "{mark}"\n', encoding='utf-8')
    world.instead = lambda what: asked.append(what) or (503, b'down') if 'old/demo' in what and not mark.exists() else None
    h.daily()
    world.instead = None
    check('no answer about the folder of before at the first attempt, and one at the second: a copy from there becomes the new one', asked and mark.exists() and h.has(CODEX, {**a, 'x.sh': 'x 2'}) and 'edited' not in h.do('status'), (asked, h.out, h.state()))

    # From another source: held against what was installed from the former one.
    h = Home()
    r, had = scripts()
    world.repo('other/skills', under('skills/demo', {**had[4], 'conf': 'other', 'more.txt': 'other'}), age=50)
    h.put(AGENTS, had[4])
    h.do('enable', PAGE)
    h.put(AGENTS, {'conf': 'mine', 'run.sh': 'mine', 'more.txt': 'mine'})
    h.do('enable', PAGE.replace('maker', 'other'))
    check('another source with the same SKILL.md, by enable: no file is replaced', h.code == 0 and 'other/skills' in h.state()['repo'] and h.has(AGENTS, {**had[4], 'conf': 'mine', 'run.sh': 'mine', 'more.txt': 'mine'}) and not h.moved(), (h.out, h.state()))
    h.do('enable', PAGE)
    h.do('install', PAGE.replace('maker', 'other'), 'universal')
    check('another source, by install: every file is as its author has it, and what was edited has been moved away', h.code == 0 and 'other/skills' in h.state()['repo'] and h.has(AGENTS, {**had[4], 'conf': 'other', 'more.txt': 'other'})
          and h.noted(AGENTS, 'conf', 'more.txt', 'run.sh') and '\nMoved out of the skill\'s folder in Universal: conf, more.txt, run.sh. Now in ' in h.out, (h.out, h.state()))

    # A file kept by Git LFS: the list has only a pointer to it.
    pointer = 'version https://git-lfs.github.com/spec/v1\noid sha256:%s\nsize 1\n'
    h = Home()
    r, had = scripts()
    text = md('demo', 'one', 'two', 'three', 'four', 'five')
    r.push({'skills/demo/big.bin': pointer % 1, 'skills/demo/SKILL.md': text}, ago=40)
    h.put(AGENTS, {**had[4], 'SKILL.md': text, 'big.bin': 'the real one'})
    h.do('enable', PAGE)
    r.push({'skills/demo/conf': 'conf 2'})
    h.daily()
    h.daily(2.1)
    check('a version comes though the folder has the real file in place of an unchanged Git LFS pointer', h.has(AGENTS, {'conf': 'conf 2', 'big.bin': 'the real one'}), (h.out, h.state()))
    h.do('install', PAGE, 'universal')
    check('install with the address leaves the real file too, and says why', h.code == 0 and h.has(AGENTS, {'conf': 'conf 2', 'big.bin': 'the real one'}) and 'Git LFS' in h.out and 'Moved out' not in h.out and NOT_ALL in h.do('status'), (h.out, h.state()))
    h.path(AGENTS, 'demo/big.bin').unlink()
    h.do('enable', 'demo')
    check('one that the person has deleted does not stop anything', h.code == 0 and not h.path(AGENTS, 'demo/big.bin').exists() and 'Git LFS' in h.out and NOT_ALL in h.do('status'), (h.out, h.state()))
    h.put(AGENTS, {'big.bin': 'the real one'})
    r.push({'skills/demo/conf': 'conf 3', 'skills/demo/big.bin': pointer % 2})
    h.daily()
    h.daily(2.1)
    check('one that changes the pointer is refused, with the reason', h.has(AGENTS, {'conf': 'conf 2', 'big.bin': 'the real one'}) and 'Git LFS pointer in place of a file, big.bin' in h.do('status'), h.out)


long = lambda text: f'{text}: a line as long as those of a script'


@scenario
def a_version_that_is_not_found():
    # The author has rewritten the history: SKILL.md is much like that of today, but nothing else ever was so.
    was = {'SKILL.md': md('demo', 'one', 'two', 'three', 'of before'), 'run.sh': long('before'), 'conf': long('before')}
    now = {'SKILL.md': md('demo', 'one', 'two', 'three', 'of today'), 'run.sh': long('today'), 'conf': long('today'), 'new.txt': 'new'}
    h = Home()
    world.repo('maker/skills', under('skills/demo', now), age=50)
    h.put(AGENTS, {**was, 'own.txt': 'mine'})
    h.do('install', PAGE, 'universal')
    check('a copy from before a rewritten history becomes the new version, and what was replaced is named', h.code == 0 and h.has(AGENTS, {**now, 'own.txt': 'mine'}) and h.moved(AGENTS) == was and h.noted(AGENTS, *was) and h.tells(AGENTS, *sorted(was, key=str.lower if WINDOWS else None)) and 'another skill' not in h.out, h.out)
    h = Home()
    world.repo('maker/skills', under('skills/demo', now), age=50)
    h.put(AGENTS, {**was, 'conf': long('today')})
    h.do('install', PAGE, 'universal')
    check('so it is if half of the files fit', h.code == 0 and h.has(AGENTS, now) and h.noted(AGENTS, 'SKILL.md', 'run.sh') and 'another skill' not in h.out, h.out)
    h = Home()
    world.repo('maker/skills', under('skills/demo', {'SKILL.md': now['SKILL.md']}), age=50)
    h.put(AGENTS, {'SKILL.md': was['SKILL.md']})
    h.do('install', PAGE, 'universal')
    check('and if there is nothing but SKILL.md', h.has(AGENTS, {'SKILL.md': now['SKILL.md']}) and h.noted(AGENTS, 'SKILL.md'), h.out)
    # Beside a skill that is on, while a version waits.
    for how in ['enable', PAGE], ['install', PAGE, 'claude-code']:
        h = Home()
        names = 'abcde'
        first = {'SKILL.md': md('demo', 'one', 'two', 'three'), **{f: long(f) for f in names}}
        r = world.repo('maker/skills', under('skills/demo', first), age=50)
        h.put(AGENTS, first)
        h.do('enable', PAGE)
        check('(nothing waits, so nothing of that is said)', 'What lies there now' not in h.out, h.out)
        r.push({'skills/demo/new.txt': 'new'})
        h.daily()
        copy = {**first, 'SKILL.md': md('demo', 'one', 'two', 'three', 'mine'), **{f: long('mine ' + f) for f in names[1:]}}
        h.put(CLAUDE, copy)
        h.do(*how)
        if how[0] == 'enable':
            check('enable leaves alone what nobody can tell the version of', h.code == 0 and h.has(CLAUDE, copy) and 'Left alone' in h.out, h.out)
            continue
        check(f'{how[0]}: a copy that nobody can tell the version of is brought to the installed one at once, though a newer one waits', h.code == 0 and h.has(CLAUDE, {**first, 'new.txt': None}) and h.moved(CLAUDE) == {f: copy[f] for f in ('SKILL.md', *names[1:])} and h.tells(CLAUDE, 'SKILL.md', *names[1:]) and 'waits until' in h.out, (h.out, h.state()))
        h.daily(2.1)
        check('(and then that one comes)', h.has(CLAUDE, {**first, 'new.txt': 'new'}), (h.out, h.state()))

    # GitHub tells the size without the file: only what has the size of the file here is looked at.
    for size, by in (3000, 'the file'), (1500000, 'the list of the commit'):
        h = Home()
        big = lambda n: f'{n}' * (size + n)
        first = {'SKILL.md': md('demo', 'one', 'two'), 'big': big(1), 'x': 'x'}
        r = world.repo('maker/skills', under('skills/demo', first), age=60)
        for n in range(2, 7):
            r.push({'skills/demo/big': big(n)}, ago=60 - n)
        r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two', 'three')}, ago=20)
        h.put(AGENTS, {**first, 'big': big(3), 'x': 'x'})
        h.do('enable', PAGE)
        got = [a for a in world.downloads() if a.endswith('/big')]
        check(f'an old version of a file of {size} bytes is known by its size and {by}: nothing else is downloaded', h.code == 0 and h.has(AGENTS, {'big': big(6)}) and len(got) == (2 if size < 1000000 else 1), (h.out, got))
        h.do('disable', 'demo')
        h.put(AGENTS, {**first, 'big': big(3)[:-9] + 'mine'})
        world.asked.clear()
        h.do('enable', PAGE)
        got = [a for a in world.downloads() if a.endswith('/big')]
        check('an edited one stays, and no version of it is downloaded', h.code == 0 and h.has(AGENTS, {'big': big(3)[:-9] + 'mine'}) and not got, (h.out, got))


@scenario
def the_last_word():
    OTHER = PAGE.replace('maker', 'other')
    ours = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x'}
    theirs = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'y.sh': 'y'}

    def two():
        h = Home()
        world.repo('maker/skills', under('skills/demo', ours), age=50)
        world.repo('other/skills', under('skills/demo', theirs), age=50)
        return h
    # There and back: a login stays, for the program knows what it has put there itself.
    h = two()
    h.put(AGENTS, ours)
    h.do('enable', PAGE)
    h.put(AGENTS, {'login.txt': 'key'})
    h.do('enable', OTHER)
    check('enable does not go over to another source, no copy is from there', h.code == 1 and h.has(AGENTS, {**ours, 'login.txt': 'key'}) and h.state()['repo'] == 'maker/skills', h.out)
    h.do('install', OTHER, 'universal')
    check('another source, with quite another text: only what was the former one\'s goes, a login stays and is named', h.code == 0 and h.has(AGENTS, {**theirs, 'x.sh': None, 'login.txt': 'key'}) and 'not in this version: login.txt.' in h.out, h.out)
    h.do('install', PAGE, 'universal')
    check('and back', h.code == 0 and h.has(AGENTS, {**ours, 'y.sh': None, 'login.txt': 'key'}), h.out)
    h.put(AGENTS, {**theirs, 'x.sh': None})
    h.path(AGENTS, 'demo/x.sh').unlink()
    h.do('install', OTHER, 'universal')
    check('(something else was put there meanwhile: replaced as a whole, or it is from there)', h.code == 0 and h.has(AGENTS, theirs) and h.state()['repo'] == 'other/skills', (h.out, h.state()))

    # It could not finish: what is going to give way is named.
    h = two()
    d = h.put(AGENTS, {**theirs, 'login.txt': 'key'})
    if WINDOWS:
        with open(d / 'login.txt'):
            h.do('install', PAGE, 'universal')
    else:
        d.parent.chmod(0o555)
        h.do('install', PAGE, 'universal')
        d.parent.chmod(0o755)
    check('install that could not finish names what is still to give way', h.code == 1 and h.has(AGENTS, {**theirs, 'login.txt': 'key'}) and "What lies there now stays until the new version can be put in its place, and is moved away then: ~" in h.out, h.out)

    # Broken off while the folders changed places; then the person wants the former one.
    for how in ['install', OTHER, 'universal'],:
        h = two()
        h.do('install', PAGE, 'universal')
        broken_exchange(h, AGENTS, {**theirs, 'login.txt': 'key'}, ours, 'out')
        h.do(*how)
        said = h.code, h.out
        h.daily()
        h.daily(2.1)
        check(f'{how[0]} with the address of the former one after a break: it comes, and what was there with the login has been moved away', said[0] == 0 and h.has(AGENTS, {**theirs, 'login.txt': None, 'x.sh': None}) and h.moved(AGENTS) == {**theirs, 'login.txt': 'key'} and 'all that was there' in h.note(AGENTS) and h.state()['repo'] == 'other/skills' and not h.path(AGENTS, f'.{NAME}.demo').exists(), (said, h.state()))

    # Small things.
    h = two()
    h.put(AGENTS, ours)
    h.do('enable', PAGE)
    broken_off(h, AGENTS, {**ours, 'x.sh': 'x 0'}, ours, [])
    h.do('enable', '--all')
    check('enable --all finishes what was broken off', h.code == 0 and h.has(AGENTS, ours) and 'What had been broken off is finished.' in h.out and 'Nothing was changed' not in h.out and h.state()['dir'][0].startswith('ok '), h.out)
    h.do('enable', '--all')
    check('(and then nothing is left to be done)', 'Nothing was changed: automatic updates had been enabled before' in h.out and 'broken off' not in h.out, h.out)
    wipe(h.path(AGENTS, 'demo'))
    h.do('enable', 'demo')
    check('its folder is gone: refused, and status does not call it up to date', h.code == 1 and 'up to date' not in h.do('status').split('the wait')[0], h.out)
    h = two()
    h.put(AGENTS, ours)
    h.do('enable', PAGE)
    world.names['github.com', 'maker/new'] = world.names['github.com', 'maker/skills']
    world.repo('maker/skills', under('skills/demo', theirs), age=40)
    h.do('enable', PAGE)
    check('somebody else has the old name now: no command that would lead to them again', 'take that back' not in h.out, h.out)
    if not WINDOWS:
        h = two()
        h.put(AGENTS, {'SKILL.md': ours['SKILL.md']})
        world.names['github.com', 'maker/skills'].push({'skills/demo/lib/z': 'z'}, ago=30)
        h.path('outside').mkdir()
        h.path(AGENTS, 'demo/lib').symlink_to(h.path('outside'))
        h.do('enable', PAGE)
        check('behind a link: it is said what helps', 'put a folder in the place of the link' in h.out, h.out)


@scenario
def a_break_and_what_the_person_does_then():
    OTHER = PAGE.replace('maker', 'other')
    ours = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x'}
    theirs = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'y.sh': 'y'}
    mine = {'SKILL.md': md('demo', 'my', 'very', 'own', 'text'), 'x.sh': 'my x', 'key.txt': 'key'}

    # The old skill was on its way, or gone already, and before the new one was there the person has put one of their own into its place: only an address makes that one go too.
    for at in 'out', 'away':
        for how in ['the next day'], ['enable', 'demo'], ['install', PAGE, 'claude-code'], ['disable', 'demo'], ['install', PAGE, 'universal'], ['enable', PAGE]:
            h = set_up(ours)
            broken_exchange(h, AGENTS, theirs, ours, at)
            h.put(AGENTS, mine)
            goes = 'universal' in how
            if len(how) == 1:
                h.daily()
            else:
                h.do(*how)
            said = h.out
            if how[0] != 'disable':
                h.daily()
            check(f'the old one was {at}, and something of theirs is there: {" ".join(how[:1] + how[2:])}', h.has(AGENTS, {**ours, 'key.txt': None} if goes else {**mine, 'y.sh': None}) and not h.path(AGENTS, f'.{NAME}.demo').exists()
                  and set(h.moved(AGENTS)) - {NOTE} == {*theirs, *(mine if goes else ())} and h.note(AGENTS).count(': all that was there') == 1 + goes, (said, h.moved(AGENTS), h.note(AGENTS), h.state() if (h.root / 'demo/state').exists() else ''))
            if len(how) == 1:
                check('and it is named', 'Left alone' in h.do('status'), h.out)

    # Only a file of theirs, into the place that is still empty.
    for how in ['disable', 'demo'], ['install', PAGE, 'universal'], ['enable', 'demo']:
        h = set_up(ours)
        broken_exchange(h, AGENTS, theirs, ours, 'out')
        h.put(AGENTS, {'key.txt': 'key', 'sub/y': 'y'})
        h.do(*how)
        there = {'key.txt': 'key', 'sub/y': 'y', **(dict.fromkeys(ours) if how[0] == 'disable' else ours)}
        check(f'a file put into the empty place is not lost: {how[0]}', h.has(AGENTS, there) and h.moved(AGENTS) == theirs and 'all that was there' in h.note(AGENTS) and not h.path(AGENTS, f'.{NAME}.demo').exists(), (h.out, h.moved(), h.note(AGENTS)))

    # A wrong address that could not be followed, then the right one.
    old = {**ours, 'SKILL.md': md('demo', 'one', 'two'), 'x.sh': 'x 0'}
    for how in ['enable', PAGE], ['install', PAGE, 'universal']:
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', old), age=90)
        r.push(under('skills/demo', ours), ago=50)
        world.repo('other/skills', under('skills/demo', theirs), age=50)
        d = h.put(AGENTS, {**old, 'login.txt': 'key'})
        if WINDOWS:
            with open(d / 'x.sh'):
                h.do('install', OTHER, 'universal')
        else:
            d.parent.chmod(0o555)
            h.do('install', OTHER, 'universal')
            d.parent.chmod(0o755)
        check('(it could not be put in place)', h.code == 1 and h.has(AGENTS, {**old, 'y.sh': None}) and h.state()['dir'][0].startswith('in '), (h.out, h.state()))
        h.do(*how)
        check(f'a wrong address, then {how[0]} with the right one: the old copy becomes the new version', h.code == 0 and h.has(AGENTS, {**ours, 'y.sh': None, 'login.txt': 'key'}), (h.out, h.state()))

    # An edited old copy has hardly anything of the latest version in it: it is known by the same old version, unedited in another program, whichever that is.
    first, second = ({**ours, 'SKILL.md': md('demo', *lines)} for lines in (('a', 'b', 'c'), ('p', 'q', 'r')))
    for how in ['install', PAGE, 'claude-code'], ['enable', PAGE]:
        for base in first, second, None:
            h = Home()
            r = world.repo('maker/skills', under('skills/demo', first), age=90)
            r.push(under('skills/demo', second), ago=70)
            r.push(under('skills/demo', ours), ago=50)
            h.put(AGENTS, first)
            h.put(CODEX, second)
            h.put(CLAUDE, {**(base or theirs), 'SKILL.md': (base or theirs)['SKILL.md'] + 'mine\n', 'login.txt': 'key'})
            h.do(*how)
            if how[0] == 'enable':
                check('enable leaves it alone', h.code == 0 and h.has(CLAUDE, {'login.txt': 'key'}) and not h.moved(CLAUDE) and 'Left alone' in h.out, h.out)
                continue
            check(f'{how[0]}: an old copy edited in one program, unedited in {"the shared folder" if base is first else "Codex" if base else "none"}', h.code == 0 and h.has(CLAUDE, {**ours, 'y.sh': None, 'login.txt': 'key' if base else None}) and set(h.moved(CLAUDE)) == ({'SKILL.md'} if base else {'SKILL.md', 'y.sh', 'login.txt'}), (h.out, h.moved(), h.state()))

    # A change of source was broken off, and the person goes back: nothing of the other one stays.
    for moved in ['y.sh'], ['x.sh', 'y.sh', 'SKILL.md']:
        for how in ['install', PAGE, 'universal'], ['enable', OTHER], ['enable', PAGE]:
            h = Home()
            world.repo('maker/skills', under('skills/demo', ours), age=50)
            world.repo('other/skills', under('skills/demo', theirs), age=50)
            h.put(AGENTS, ours)
            h.do('install', OTHER, 'universal')
            broken_off(h, AGENTS, ours, {**theirs, 'x.sh': None}, moved)
            h.put(AGENTS, {'login.txt': 'key'})
            h.do(*how)
            if how == ['enable', PAGE]:
                check('enable of the former one: what was broken off is finished, and then no copy is from there', h.code == 1 and h.has(AGENTS, {**theirs, 'x.sh': None, 'login.txt': 'key'}) and h.state()['repo'] == 'other/skills', (h.out, h.state()))
                continue
            want = {**theirs, 'x.sh': None} if OTHER in how else {**ours, 'y.sh': None}
            check(f'{moved[-1]} of the other source was there: {how[0]} of {"it" if OTHER in how else "the former one"} leaves no mixture', h.code == 0 and h.has(AGENTS, {**want, 'login.txt': 'key'}) and 'but not all' not in h.out, (h.out, h.state()))


@scenario
def what_must_not_be_forgotten():
    # SKILL.md is the same in two versions, and the later one brings a file of a name that the person has given to one of their own.
    for young in False, True:
        for page in PAGE, 'https://gitlab.com/maker/skills/-/tree/main/skills/demo':
            h = Home()
            host = page.split('/')[2]
            r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'one'), 'a': 'a'}), host=host, age=90)
            r.push(under('skills/demo', {'SKILL.md': md('demo', 'one', 'two'), 'a': 'a 2'}), ago=1.5 if young else 40)
            h.put(AGENTS, {'SKILL.md': md('demo', 'one', 'two'), 'a': 'a 2', 'f g.txt': 'mine'})
            r.push({'skills/demo/f g.txt': "the author's"}, ago=1 if young else 30)
            h.do('enable', page)
            h.daily()
            h.daily(2.1)
            check(f'(until then it stays)', h.has(AGENTS, {'a': 'a 2', 'f g.txt': 'mine'}) and 'edited or damaged: "f g.txt".' in h.do('status'), (h.out, h.state()))
            r.push({'skills/demo/f g.txt': "the author's 2", 'skills/demo/a': 'a 3'})
            h.daily()
            h.daily(2.1)
            check(f'{host}, {"young" if young else "old"}: a file of the person\'s own that passes for an edited one is moved away when the author changes theirs', h.has(AGENTS, {'a': 'a 3', 'f g.txt': "the author's 2"}) and h.moved() == {'f g.txt': 'mine'}, (h.out, h.state()))

    # The person wants the author's files, but a version waits.
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'one', 'two', 'three'), 'k.sh': 'k', 'l': 'l'}), age=90)
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two', 'three', 'four'), 'skills/demo/new.txt': 'new'}, ago=0.5)
    h.put(AGENTS, {'SKILL.md': md('demo', 'one', 'two', 'three'), 'k.sh': 'mine', 'l': 'l', 'new.txt': 'my own'})
    h.do('enable', PAGE)
    h.do('install', PAGE, 'universal')
    check('(it waits)', h.has(AGENTS, {'k.sh': 'mine'}) and h.state()['waiting'], (h.out, h.state()))
    h.daily()
    h.daily(2.1)
    check('install brings the author\'s files when the version has waited, and moves away what had their names', h.has(AGENTS, {'SKILL.md': md('demo', 'one', 'two', 'three', 'four'), 'k.sh': 'k', 'new.txt': 'new'}) and h.noted(AGENTS, 'k.sh', 'new.txt'), (h.out, h.state()))

    # Git LFS: one more program cannot have the skill, and those that have it go on.
    h = Home()
    pointer = 'version https://git-lfs.github.com/spec/v1\noid sha256:1\nsize 1\n'
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'one'), 'big.bin': pointer}), age=90)
    h.put(AGENTS, {'SKILL.md': md('demo', 'one'), 'big.bin': 'the real one'})
    h.do('enable', PAGE)
    h.do('install', PAGE, 'claude-code')
    check('one more program cannot have a skill with a Git LFS pointer: refused before anything is changed', h.code == 1 and 'cannot be installed: it has a Git LFS pointer' in h.out and len(h.state()['dir']) == 1, (h.out, h.state()))
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two')})
    h.daily()
    h.daily(2.1)
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two', 'three'), 'skills/demo/big.bin': pointer + 'x'})
    h.daily()
    h.do('install', PAGE, 'claude-code')
    check('so it is while a version waits that is refused for the same file', h.code == 1 and 'cannot be installed: it has a Git LFS pointer' in h.out and len(h.state()['dir']) == 1, (h.out, h.state()))
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two'), 'skills/demo/big.bin': pointer})
    h.daily()
    check('(back to the version before)', h.code == 0 and not h.state()['waiting'], (h.out, h.state()))
    check('and the next version comes to the one that has it', h.has(AGENTS, {'SKILL.md': md('demo', 'one', 'two'), 'big.bin': 'the real one'}), (h.out, h.state()))

    if not WINDOWS:
        h = Home()
        files = {'SKILL.md': md('demo', 'one'), 'x.sh': 'x'}, {'SKILL.md': md('demo', 'one', 'two'), 'x.sh': 'x 2'}
        world.repo('maker/skills', under('skills/demo', files[1]), age=50)
        h.do('install', PAGE, 'universal')
        held_by_another(h, files)

    # A folder in it that may not be read.
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'one'), 'a': 'a'}), age=90)
    r.push({'skills/demo/SKILL.md': md('demo', 'one', 'two')}, ago=50)
    closed = h.put(AGENTS, {'SKILL.md': md('demo', 'one'), 'a': 'a', 'closed/x': 'x'}) / 'closed'
    readable(closed, False)
    h.do('enable', PAGE)
    readable(closed, True)
    check('a folder in it that may not be read does not matter', h.code == 0 and h.has(AGENTS, {'SKILL.md': md('demo', 'one', 'two'), 'closed/x': 'x'}) and 'denied' not in h.out, h.out)


def numbers():
    """Whose numbers of processes a lock means that is made here."""
    own = pathlib.Path('/proc/self/ns/pid')
    return os.uname().nodename + (os.readlink(own) if own.is_symlink() else '')


def held_by_another(h, files):
    """disable while a living process has the lock and is putting files into the folder: nothing there is touched, though the wait for the lock ends."""
    broken_off(h, AGENTS, *files, [])
    stage = h.path(AGENTS, 'demo', f'.{NAME}', NUMBER[AGENTS])
    before = {f.name: f.read_bytes() for f in stage.iterdir()}
    p = subprocess.Popen(['sh', '-c', 'sleep 300; :', NAME], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    (h.root / 'demo/lock').symlink_to(f'{p.pid}@{numbers()}')
    h.do('disable', 'demo')
    check('disable while another start has the lock: what it is putting there is not touched', before and stage.is_dir() and {f.name: f.read_bytes() for f in stage.iterdir()} == before and h.has(AGENTS, files[0]), (h.out, h.code))
    check('and what is known of the skill is kept for the next command', (h.root / 'demo/leaving').is_file() and not h.tasks(), list(h.root.rglob('*')))
    os.killpg(p.pid, 9)
    p.wait()
    h.do('status')
    check('which finishes what that start had begun, and disables the skill for good', not (h.root / 'demo').exists() and not stage.exists() and h.has(AGENTS, files[1]), (h.out, list(h.root.rglob('*')), list(h.path(AGENTS).rglob('*'))))


def blob_of(text):
    return hashlib.sha1(b'blob %d\0' % len(text.encode()) + text.encode()).hexdigest()


NUMBER = {AGENTS: 'abcdef', CODEX: 'abcdeg', CLAUDE: 'abcdeh'}   # of a list of ours and of the working folder that goes with it


def broken_off(h, folder, before, now, moved, staged=True, installing=False, former=False):
    """As if the power had gone while the files of now were put into the folder: moved are there already, the others lie in the working folder, and what is to be done stands in the list in our own folder.
    Not staged: before that list was whole, so nothing had begun. former: as version 0.8.1 and those before it left it, with the list in the working folder."""
    path, was = h.path(folder, 'demo'), {} if installing else before
    wipe(path)
    h.put(folder, was)
    gone = [f for f in was if now.get(f) is None]
    todo = gone + sorted((f for f in now if now[f] is not None and now[f] != was.get(f)), key=lambda f: f == 'SKILL.md')
    for f in moved:
        if f not in todo:
            continue
        if f in gone:
            h.path(folder, 'demo', f).unlink()
        else:
            h.put(folder, {f: now[f]})
    stage = f'.{NAME}' if former else f'.{NAME}/{NUMBER[folder]}'
    h.put(folder, {f'{stage}/{i}': now[f] for i, f in enumerate(todo, 1) if f not in gone + moved and (staged or i > 1)})
    lines = ''.join(f'drop {blob_of(was[f])} {f}\n' if f in gone else f'put{"" if WINDOWS else "100644"} {blob_of(now[f])} {f}\n' for f in todo)
    if former and staged:
        h.put(folder, {f'{stage}/plan': lines})
    elif not former:
        (h.root / f'demo/plan.{NUMBER[folder]}').write_text(f'{path}\n' + (f'{lines}end\n' if staged else ''), encoding='utf-8', newline='\n')
    t = (h.root / 'demo/state').read_text(encoding='utf-8')
    t = re.sub('(?m)^dir ok - (.*)$', lambda m: f'dir {"add -" if installing else "new " + "a" * 40} {m[1]}' if m[1] == str(path) else m[0], t)
    lines = [f'had {"a" * 40} {blob_of(v)} {f}' for f, v in was.items()]
    (h.root / 'demo/state').write_text(t.replace('\nend\n', '\n' + '\n'.join(lines) + '\nend\n'), encoding='utf-8', newline='\n')


def broken_exchange(h, folder, theirs, ours, at):
    """As if the power had gone while another skill gave way: ours is whole beside its place (None: nothing comes there), and theirs is still there ("there"), or on its way ("out"), or in the folder for temporary files ("away")."""
    path, beside = h.path(folder, 'demo'), f'.{NAME}.demo'
    wipe(path)
    if ours:
        h.put(folder, ours, name=f'{beside}/new')
    if at == 'away':
        to = h.away / f'{NAME}-demo-2026-01-02-abcdef' / re.sub(r'/\.*', '-', f'{folder}/demo'.lstrip('.'))
        for f, text in theirs.items():
            (to / f).parent.mkdir(parents=True, exist_ok=True)
            (to / f).write_bytes(text.encode())
        if ours:
            h.put(folder, {NOTE: f'What stood in the way.\n2026-01-02 12:00: all that was there\nis now in {to}\n'}, name=f'{beside}/new')
    else:
        h.put(folder, theirs, name='demo' if at == 'there' else f'{beside}/old')
    f = h.root / 'demo/state'
    t = f.read_text(encoding='utf-8')
    text = f'dir {"in" if ours else "out"} {blob_of(theirs["SKILL.md"])} {path}'
    t = re.sub('(?m)^dir [a-z]+ [^ ]+ (.*)\n', lambda m: '' if m[1] == str(path) else m[0], t)
    f.write_text(t.replace('\nend\n', f'\n{text}\nend\n'), encoding='utf-8', newline='\n')


@scenario
def turned_off_after_a_break():
    before = {'SKILL.md': md('demo', 'one'), 'a.txt': 'a 1', 'b.txt': 'b 1', 'gone.txt': 'gone', 'conf': 'conf'}
    now = {'SKILL.md': md('demo', 'one', 'two'), 'a.txt': 'a 2', 'b.txt': 'b 2', 'c.txt': 'c', 'conf': 'conf'}
    off = ('disable', 'demo'), ('disable', '--all'), ('uninstall',)
    for i, how in enumerate(off):
        h = set_up(now, AGENTS, CODEX)
        r = world.names['github.com', 'maker/skills']
        broken_off(h, AGENTS, before, now, ['a.txt'])
        h.put(AGENTS, {'conf': 'mine', 'own.txt': 'mine', 'b.txt': 'mine'})
        broken_off(h, CODEX, before, now, [], staged=False)
        world.asked.clear()
        h.do(*how)
        check(f'{how[0]} after an update that was broken off: it is finished, without a host, and what the person has stays',
              h.code == 0 and h.has(AGENTS, {**now, 'gone.txt': None, 'conf': 'mine', 'own.txt': 'mine', f'.{NAME}': None}) and h.noted(AGENTS, 'b.txt') and h.tells(AGENTS, 'b.txt') and not world.asked and not h.tasks(), (h.out, world.asked, list(h.path(AGENTS).rglob('*'))))
        check('broken off before the first file was moved: the old version is whole', h.has(CODEX, {**before, 'c.txt': None, f'.{NAME}': None}), list(h.path(CODEX).rglob('*')))
        h = set_up(now)
        r = world.names['github.com', 'maker/skills']
        broken_off(h, AGENTS, before, now, ['a.txt'], installing=True)
        h.do(*how)
        check('while it was being installed: finished', h.code == 0 and h.has(AGENTS, {**now, f'.{NAME}': None}) and 'not been installed' not in h.out, h.out)
        h = set_up(now)
        r = world.names['github.com', 'maker/skills']
        broken_off(h, AGENTS, before, now, [], staged=False, installing=True)
        if i:
            h.put(AGENTS, {'own.txt': 'mine'})
        h.do(*how)
        check('and if nothing of it was there yet: the person\'s stays, and it is said',
              h.code == 0 and (h.has(AGENTS, {**dict.fromkeys(now), 'own.txt': 'mine', f'.{NAME}': None}) if i else not h.path(AGENTS, 'demo').exists()) and 'had not been installed yet' in h.out, (h.out, list(h.path(AGENTS).rglob('*'))))

        h = set_up(now)
        r = world.names['github.com', 'maker/skills']
        broken_off(h, AGENTS, before, now, [], staged=False, installing=True)
        wipe(h.path(AGENTS, 'demo'))
        h.path(AGENTS, 'demo').mkdir()
        h.do(*how)
        check('killed when it had only made the folder: the empty folder goes', h.code == 0 and not h.path(AGENTS, 'demo').exists() and 'had not been installed yet' in h.out, (h.out, list(h.path(AGENTS).rglob('*'))))

    h = Home()
    r = world.repo('maker/skills', under('skills/demo', now), age=50)
    h.put(AGENTS, {f'.{NAME}/1': 'half'})
    h.do('install', PAGE, 'universal')
    check('nothing but our working folder is left there, and nobody knows of it any more: that is an empty folder', h.code == 0 and h.has(AGENTS, {**now, f'.{NAME}': None}), (h.out, list(h.path(AGENTS).rglob('*'))))

    h = set_up(now, AGENTS)
    r = world.names['github.com', 'maker/skills']
    h.put(AGENTS, {'SKILL.md': md('demo', 'foreign')})
    h.do('enable', 'demo')
    check('another skill lies in its place, and its name alone is given: the answer has the command that replaces it', h.code == 1 and 'none of the copies of demo is from GitHub: maker/skills. Nothing was changed. To put the one from there in their place: ' in h.errors and 'its SKILL.md was never published there' in h.errors and re.search('install https://github.com/maker/skills/tree/HEAD/skills/demo Universal', h.errors)
          and h.has(AGENTS, {'SKILL.md': md('demo', 'foreign')}), h.out)

    h = set_up(now, AGENTS)
    r = world.names['github.com', 'maker/skills']
    wipe(h.path(AGENTS, 'demo'))
    h.do('disable', 'demo')
    check('its folder was deleted: that is said', 'in none of its folders any more' in h.out, h.out)

    # disable itself is killed: whatever comes next goes on from there.
    for how in (('status',), ('enable', PAGE), ('uninstall',), ('run', 'demo')):
        h = set_up(now, AGENTS)
        r = world.names['github.com', 'maker/skills']
        broken_exchange(h, AGENTS, {'SKILL.md': md('demo', 'foreign')}, now, 'out')
        (h.root / 'demo/state').rename(h.root / 'demo/leaving')
        h.do(*how)
        check(f'a disable that was killed, then {how[0]}: nothing of it is left, and what was broken off is finished', bool(h.tasks()) == (how[0] == 'enable') and not (h.root / 'demo/leaving').exists()
              and not h.path(AGENTS, f'.{NAME}.demo').exists() and h.has(AGENTS, now) and h.noted(AGENTS, 'SKILL.md'), (h.out, h.tasks()))

    # A clone that gives way with nothing in its place, and new files in it.
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', now), age=50)
    world.repo('other/demo', {'SKILL.md': md('demo', 'foreign'), 'x': 'x'})
    clone = h.path(CODEX, 'demo')
    world.clone(f'{world.web}github.com/other/demo.git', str(clone))
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/other/demo.git'], check=True)
    h.put(CODEX, {'mine.txt': 'mine'})
    h.do('install', PAGE, 'codex')
    note = h.note(AGENTS)
    check('a clone that goes with nothing in its place goes with the new files in it, and the note beside ours tells of it', h.code == 0 and h.has(AGENTS, now) and not clone.exists() and h.moved(CODEX)['mine.txt'] == 'mine' and '.git/HEAD' in h.moved(CODEX)
          and '\nTaken out of Codex: the skill from GitHub: other/demo. Now in' in h.out and f': all that was in ~{os.sep}{pathlib.Path(CODEX, "demo")}\n' in note, (h.out, note))
    check('status names it as well', '    Taken out of Codex: all that was there. Now in' in h.do('status'), h.out)

    # An agreement that a clone may give way was for one source only.
    h = Home()
    world.repo('maker/skills', under('skills/demo', {**now, 'lib/table.txt': 'theirs'}), age=50)
    world.repo('other/demo', {'SKILL.md': md('demo', 'foreign'), 'x': 'x'})
    clone = h.path(CLAUDE, 'demo')
    world.clone(f'{world.web}github.com/other/demo.git', str(clone))
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/other/demo.git'], check=True)
    h.do('enable', 'https://github.com/other/demo')
    h.put(CLAUDE, {'lib/table.txt': 'mine', 'x': 'edited'})
    h.do('install', PAGE, 'claude-code')
    check('(there is an edit in it that is not pushed, so the clone stays)', (clone / '.git').exists() and 'not pushed' in h.out, h.out)
    h.put(CLAUDE, {'x': 'x'})
    h.do('install', 'https://github.com/other/demo', 'claude-code')
    check('back to its own source: it is still a clone', h.code == 0 and (clone / '.git').exists() and h.has(CLAUDE, {'lib/table.txt': 'mine', 'x': 'x'}) and 'commits' not in h.out and 'up to date' in h.do('status'), (h.out, list(clone.rglob('*'))[:12], h.state()))


@scenario
def what_status_says_of_the_time():
    h, r, clone, git = clone_on()
    (clone / 'SKILL.md').write_text('mine')
    r.push(V2)
    later(h)
    check('a version that no folder has got is the new one, not the last update', 'the new version: https' in h.do('status') and 'the last update' not in h.out, h.out)
    day = h.state()['checked']
    check('refused, and still checked: the day of the check is told', f'last checked {day}' in h.do('status') and 'waits until' not in h.out, h.out)
    h = Home()
    r = two_versions(5)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    r.push(under('skills/demo', {'tool.sh': 'x'}))
    h.daily()
    check('(a version waits)', 'waits until' in h.do('status'), h.out)
    wipe(h.path(AGENTS, 'demo'))
    h.daily(2.1)
    check('the folder is gone and the wait is over: no date that has passed', 'waits until' not in h.do('status') and 'it is in no folder now' in h.out, h.out)


LONG_AGO, PERHAPS = 'The last check was more than a week ago.', ' Perhaps this computer has been off since, or the scheduler does not start its task.'


@scenario
def a_last_check_long_ago():
    day = lambda n: str(datetime.date.today() - datetime.timedelta(n))
    remark = lambda h: [line.strip() for line in h.do('status').splitlines() if LONG_AGO in line]
    h, r = on()
    known = h.state()
    for n in 0, 7, -30:
        h.edit(checked=day(n))
        check(f'checked {n} days ago: nothing is remarked', remark(h) == [], h.out)
    h.edit(checked=day(9), day=day(9))
    said = remark(h)
    check('more than a week ago: status says so, and what helps', len(said) == 1 and re.fullmatch(re.escape(f'{LONG_AGO}{PERHAPS} To check now: ') + '.*enable demo', said[0]) and f'; last checked {day(9)}\n    {LONG_AGO}' in h.out, h.out)
    task = h.path('.tasks', h.tasks()[0])
    task.write_text('no good')
    r.push({'skills/demo/new.txt': 'x'})
    world.later(3)
    h.do('enable', 'demo')
    check('and that does it: checked at once, and the task is made anew', h.code == 0 and h.has(AGENTS, {'new.txt': 'x'}) and h.state()['checked'] == day(0) and task.read_text() != 'no good' and remark(h) == [], (h.out, h.state()))
    h.edit(checked=day(9)); h.do('enable', '--all')
    check('enable --all does it too', h.code == 0 and h.state()['checked'] == day(0), (h.out, h.state()))
    h.edit(checked='', day=day(9))
    check('without a day of the check that of the start counts', len(remark(h)) == 1 and f'last checked {day(9)}' in h.out, h.out)
    h.edit(checked=day(9), error='GitHub did not answer, or there is no network')
    said = remark(h)
    check('the last start had no answer: that is the reason already', len(said) == 1 and said[0].startswith(f'{LONG_AGO} To check now: ') and 'not finished, it will be tried again by itself: GitHub did not answer' in h.out, h.out)
    h.edit(error='')
    f = h.root / 'demo/state'
    kept = f.read_text(encoding='utf-8')
    f.write_text(kept.replace('\nend\n', f'\nwrong self {h.path(AGENTS, "demo")}\t~/x cannot be replaced\nend\n'), encoding='utf-8', newline='\n')
    check('what only the person can put right is no reason for it', remark(h)[0].startswith(LONG_AGO + PERHAPS) and '~/x cannot be replaced' in h.out, h.out)
    f.write_text(kept, encoding='utf-8', newline='\n')
    h.sleeps()
    check('its task is disabled: what helps is said once, by that', remark(h) == [] and h.out.count('enable demo') == 1 and "disabled in the system's scheduler, or gone" in h.out, h.out)
    h.do('enable', 'demo')
    r.push(under('skills/demo', {k: None for k in (*V1, 'new.txt')}))
    h.daily()
    h.edit(checked=day(9))
    said = remark(h)
    check('its author has removed it: the command is named all the same', len(said) == 1 and re.fullmatch(re.escape(f'{LONG_AGO}{PERHAPS} To check now: ') + '.*enable demo', said[0]), h.out)
    h.do('enable', 'demo')
    check('and it does ask', h.code == 1 and 'its author has removed it' in h.out and 'Nothing was changed.' in h.out, h.out)
    h.sleeps()
    said = remark(h)
    check('its task is disabled too: only what helps, for the reason is said', len(said) == 1 and re.fullmatch(re.escape(f'{LONG_AGO} To check now: ') + '.*enable demo', said[0]) and "disabled in the system's scheduler, or gone" in h.out, h.out)
    h, r = on()
    kept = h.path(AGENTS, 'demo').rename(h.dir / 'kept')
    h.edit(checked=day(9))
    check('its folder has gone since: no command that would be refused', remark(h) == [LONG_AGO + PERHAPS], h.out)
    h.daily()
    h.edit(checked=day(9))
    check('nor once that is noted', remark(h) == [LONG_AGO + PERHAPS] and 'it is in no folder now' in h.out and 'enable demo' not in h.out, h.out)
    kept.rename(h.path(AGENTS, 'demo'))
    check('it is back: the command is named', len(remark(h)) == 1 and 'To check now: ' in h.out, h.out)
    h.do('enable', 'demo')
    check('and does it', h.code == 0 and remark(h) == [] and 'up to date' in h.out, h.out)


@scenario
def what_status_says_of_the_program():
    old, new = program(), program('0.90.0')
    link = f'https://github.com/Elexort/{NAME}/commits/main/{SCRIPT.name}'
    h, r = Home(), two_versions(5)
    own = world.repo(f'Elexort/{NAME}', {SCRIPT.name: old.read_bytes()}, id=OWN_ID)
    last = lambda: h.do('status').rpartition('\n\n')[2]
    h.put(AGENTS, V1)
    h.do('enable', PAGE, script=old)
    check('before the first daily start: its version', last() == f'{NAME} {VERSION}\n', h.out)
    h.daily()
    check('nothing new: the same', h.state('.program') and last() == f'{NAME} {VERSION}\n', h.out)
    own.push({SCRIPT.name: new.read_bytes()})
    h.daily()
    until = time.strftime('%Y-%m-%d %H:%M', time.localtime(int(h.state('.program')['seen']) + 2 * 86400 - 10800))
    world.asked.clear()
    waits = last()
    check('a new version waits: until when, and where to see what has changed', waits == f'{NAME} {VERSION}: a new version waits until {until}. What has changed: {link}\n', h.out)
    check('no host is asked for it', not world.asked, world.asked)
    check('the skill is up to date all the same', 'up to date; the wait is' in h.out, h.out)
    seen = h.state('.program')['seen']
    h.edit('.program', seen=str(int(time.time()) - 9 * 86400))   # by the machine's clock: no host is asked, and the stand-in's may be far ahead
    check('it has waited long enough', last() == f'{NAME} {VERSION}: a new version has waited long enough and comes at the next check. What has changed: {link}\n', h.out)
    h.edit('.program', seen=seen)
    was = h.installed().read_bytes()
    h.installed().write_bytes(new.read_bytes())
    check('it is in its place, but that is not noted: a start was killed', h.state('.program')['waiting'] and last() == f'{NAME} 0.90.0\n', h.out)
    h.installed().write_bytes(was)
    h.sleeps()
    check('the scheduler starts none of the skills: then it does not come either', last() == f'{NAME} {VERSION}\n', h.out)
    # A person fetches a later one from the web meanwhile.
    h.do('enable', PAGE, script=program('0.89.0'))
    check('one has come by another way: what was noted before is not said of it', last() == f'{NAME} 0.89.0\n', h.out)
    h.daily()
    check('the next check looks for it anew, and by the log it has waited', h.installed().read_bytes() == new.read_bytes() and last() == f'{NAME} 0.90.0\n', (h.out, h.state('.program')))
    own.push({SCRIPT.name: old.read_bytes()})
    h.daily()
    h.daily(2.1)
    refused = f'the latest version cannot be installed: it is broken, or older than this one; waiting for the next one. What has changed: {link}\n'
    check('an older one is refused, and that is said', h.installed().read_bytes() == new.read_bytes() and last() == f'{NAME} 0.90.0: {refused}', h.out)
    own.push({SCRIPT.name: program('0.91.0').read_text(encoding='utf-8')[:-200]})
    h.daily()
    check('another one waits anew', f'{NAME} 0.90.0: a new version waits until ' in last(), h.out)
    h.daily(2.1)
    check('half a file is refused too', last() == f'{NAME} 0.90.0: {refused}', h.out)
    check('the dialogue does not speak of it', 'cannot be installed' not in h.talk() and link not in h.out, h.out)
    h.do('disable', 'demo')
    check('with no skill enabled nothing is checked, so nothing is said', last() == f'{NAME} 0.90.0\n' and 'not enabled for any skill yet' in h.out, h.out)
    h.do('enable', PAGE)
    own.push({SCRIPT.name: new.read_bytes()})
    h.daily()
    check('and when the installed one is the latest again, nothing either', last() == f'{NAME} 0.90.0\n', h.out)


@scenario
def clones_and_files_of_the_person():
    h, r, clone, git = clone_on()
    (clone / 'settings.json').write_text('mine')
    (clone / '.git/info/exclude').write_text('secret\n')
    (clone / 'secret').write_text('mine')
    if not WINDOWS:
        (clone / 'same.txt').chmod(0o755)
    r.push(V2)
    later(h)
    check('new files are no obstacle, nor is a file that may be started now; they stay', (clone / 'tool.sh').exists() and (clone / 'settings.json').read_text() == (clone / 'secret').read_text() == 'mine' and 'up to date' in h.do('status'), h.out)
    r.push({'secret': 'theirs'})
    later(h)
    check('unless the version has a file of that name: then nothing is written over it', (clone / 'secret').read_text() == 'mine' and re.search(r'git cannot put the new version there: [^\n]*secret', h.do('status')) and 'by itself' not in h.out, h.out)
    (clone / 'secret').unlink()
    h.daily()
    check('and when it is gone, the version comes', (clone / 'secret').read_text() == 'theirs' and fine(h, r, git), h.out)

    # A person has pulled what still waits.
    for new in False, True:
        h, r, clone, git = clone_on()
        r.push({**r.files, 'a.txt': 'one'}, new=new)
        h.daily()
        r.push({'a.txt': 'two'})
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', '+main:refs/remotes/origin/main')
        git('reset', '-q', '--hard', 'origin/main')
        later(h)
        check(f'a person has pulled a later version{", after a rewritten history" if new else ""}: it never goes back', (clone / 'a.txt').read_text() == 'two' and fine(h, r, git), (h.out, h.state()))

    h, r, clone, git = clone_on()
    git('checkout', '-q', '-b', 'dev')
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    git('update-ref', 'refs/remotes/origin/dev', 'HEAD')
    dev = git('rev-parse', 'HEAD')
    r.push(V2)
    later(h)
    check('on another branch of the source, with a commit that main does not have: it is left alone, and said', not (clone / 'tool.sh').exists() and git('rev-parse', 'HEAD') == dev and OWN in h.do('status') and 'up to date' not in h.out, h.out)
    h.do('install', 'https://github.com/maker/demo', 'universal')
    check('with install the version comes, and the clone with its branch lies elsewhere', h.has(AGENTS, {**r.files, '.git/HEAD': None}) and h.moved(AGENTS)['.git/refs/heads/dev'].strip() == dev and 'up to date' in h.do('status'), h.out)

    # The main branch had another name when the clone was made.
    h, r, clone, git = clone_on()
    git('branch', '-q', '-m', 'main', 'master')
    git('update-ref', 'refs/remotes/origin/master', 'HEAD')
    git('update-ref', '-d', 'refs/remotes/origin/main')
    git('symbolic-ref', 'refs/remotes/origin/HEAD', 'refs/remotes/origin/master')
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'of the source, by its main branch of then')
    git('update-ref', 'refs/remotes/origin/master', 'HEAD')
    h.edit(version_at='', changed='')
    r.push(V2, new=True)
    later(h)
    check('what the main branch of then has is the source\'s', (clone / 'tool.sh').exists() and git('rev-parse', 'HEAD') == r.head and 'up to date' in h.do('status'), h.out)

    h, r, clone, git = clone_on()
    r.push({**V2, 'new.txt': 'n'})
    h.daily()
    (clone / 'new.txt').write_bytes(b'n')   # as an update that was broken off leaves it
    (clone / 'SKILL.md').write_bytes(V2['SKILL.md'].encode())
    h.daily(2.1)
    check('what is left of an update that was broken off is not taken for somebody\'s own', fine(h, r, git) and (clone / 'tool.sh').exists(), h.out)

    h, r, clone, git = clone_on()
    lock = clone / '.git/index.lock'
    lock.write_text('')
    r.push(V2)
    later(h)
    check('while another git is at work there it waits, and says so', not (clone / 'tool.sh').exists() and 'git is at work in this folder, or was broken off there; if no git is running, delete ~' in h.do('status'), h.out)
    lock.unlink()
    h.daily()
    check('and comes the next day', fine(h, r, git), h.out)

    h = Home()
    r = world.repo('maker/demo', V1)
    r.push({'x': '1'}, ago=8); r.push({'x': '2'}, ago=7)
    clone = h.path(AGENTS, 'demo')
    world.clone('--depth', '1', f'{world.web}github.com/maker/demo.git', str(clone))
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    git('remote', 'set-url', 'origin', 'git@github.com:maker/demo.git')
    h.do('enable', 'demo')
    r.push(V2)
    later(h)
    check('a clone of the latest commit alone is updated', fine(h, r, git), h.out)
    r.push({**r.files, 'x': '3'}, new=True)
    later(h)
    check('also after a rewritten history', fine(h, r, git), h.out)


@scenario
def clones_that_git_cannot_bring_on():
    # A file that cannot be replaced: git says that all went well all the same.
    for gone in False, True:
        h, r, clone, git = clone_on()
        r.push({'same.txt': None if gone else 'theirs', 'more.txt': 'a'})
        at, held = git('rev-parse', 'HEAD'), None
        if WINDOWS:
            held = subprocess.Popen([sys.executable, '-c', 'import sys; f = open(sys.argv[1]); input()', str(clone / 'same.txt')], stdin=subprocess.PIPE)
            time.sleep(1)
        else:
            (clone / 'data').chmod(0o555)
            r.push({ODD: None if gone else 'theirs'})
        later(h)
        said = h.do('status')
        check(f'a file that cannot be {"deleted" if gone else "replaced"}: the folder stays whole at the former version, and it is said', git('rev-parse', 'HEAD') == at and git('status', '--porcelain') == '' and not (clone / 'more.txt').exists() and 'some of its files could not be replaced' in said, (said, git('status')))
        if held:
            held.communicate(b'\n')
        else:
            (clone / 'data').chmod(0o755)
        h.daily()
        check('and the next day it comes', fine(h, r, git) and (clone / 'more.txt').exists() and git('status', '--porcelain') == '', h.out)

    # Broken off in the middle, with a file of the person's edited too.
    h, r, clone, git = clone_on(files={**V1, 'config.json': '{}'})
    r.push({'same.txt': 'theirs', 'more.txt': 'a', 'gone/a.txt': None})
    h.daily()
    (clone / 'config.json').write_text('mine')
    (clone / 'same.txt').write_text('theirs')
    (clone / 'more.txt').write_text('a')
    (clone / 'gone/a.txt').unlink()
    (clone / '.git/index.lock').write_text('')
    h.daily(2.1)
    check('killed in the middle: the lock that git has left is named', 'delete ~' in h.do('status') and 'index.lock' in h.do('status'), h.out)
    (clone / '.git/index.lock').unlink()
    h.daily()
    check('without it the rest comes, and what the person has edited stays', git('rev-parse', 'HEAD') == r.head and git('status', '--porcelain') == 'M config.json' and (clone / 'config.json').read_text() == 'mine', (h.do('status'), git('status', '--porcelain')))

    # The same with a program, a file that has another name now, and a further version before anybody looks at the lock.
    for further in False, True:
        h, r, clone, git = clone_on(files={**V1, 'long.txt': 'a line\n' * 30, 'config.json': '{}'})
        r.push({'same.txt': 'theirs', 'run.sh': ('run', 'new'), 'long.txt': None, 'other/long.txt': 'a line\n' * 30})
        first = r.head
        h.daily()
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', first)
        git('update-ref', f'refs/skill-refresher/{first}', first)
        (clone / 'config.json').write_text('mine')
        (clone / 'same.txt').write_text('theirs')
        (clone / 'run.sh').write_text('new')
        (clone / 'other').mkdir()
        (clone / 'long.txt').rename(clone / 'other/long.txt')
        (clone / '.git/index.lock').write_text('')
        h.daily(2.1)
        if further:
            r.push({'same.txt': 'theirs again', 'run.sh': ('run', 'newer')})
        h.daily()
        (clone / '.git/index.lock').unlink()
        h.daily(2.1)
        check(f'killed in the middle, with a program and a file of another name{", and another version since" if further else ""}: it comes', git('rev-parse', 'HEAD') == r.head and git('-c', 'core.fileMode=false', 'status', '--porcelain') == 'M config.json' and not (clone / 'long.txt').exists() and not git('for-each-ref', 'refs/skill-refresher'), (h.do('status'), git('status', '--porcelain')))

    # Disabled while something is in the way: nobody will mend it, so it is said how it stands.
    for off, setting in (['disable', 'demo'], ''), (['uninstall'], ''), (['disable', 'demo'], 'lfs.extension.x.clean'):
        h, r, clone, git = clone_on()
        r.push({'same.txt': 'theirs', 'more.txt': 'a'})
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', r.head)
        git('update-ref', f'refs/skill-refresher/{r.head}', r.head)
        (clone / 'same.txt').write_text('theirs')
        if setting: git('config', setting, 'cat')
        else: (clone / '.git/index.lock').write_text('')
        out = h.do(*off)
        check(f'{off[0]} with {"a setting for which git may not be asked" if setting else "the lock of git"} there: it is said that the files may be of two versions', (setting or 'index.lock') in out and 'may be of the new version already. To have all of one version, enable the updates once more' in out and not h.state(), out)
        if setting: git('config', '--unset', setting)
        else: (clone / '.git/index.lock').unlink()
        h.do('enable', 'https://github.com/maker/demo')
        later(h)
        check('enabled once more it is whole', fine(h, r, git) and (clone / 'more.txt').exists() and not git('for-each-ref', 'refs/skill-refresher'), (h.out, git('status', '--porcelain')))
    h, r, clone, git = clone_on()
    check('without a break nothing of that is said', 'of the new version' not in h.do('disable', 'demo'), h.out)

    # A settings file that the person and the author have both taken out of git, and the person has kept.
    for broken in False, True:
        h, r, clone, git = clone_on(files={**V1, 'config.json': '{}'})
        r.push({'config.json': None, 'same.txt': 'theirs'})
        first = r.head
        h.daily()
        git('rm', '-q', '--cached', 'config.json')
        (clone / 'config.json').write_text('my key')
        if broken:
            git('fetch', '-q', f'{world.web}github.com/maker/demo.git', first)
            git('update-ref', f'refs/skill-refresher/{first}', first)
            (clone / 'same.txt').write_text('theirs')
            r.push({'same.txt': 'theirs again'})
        later(h)
        check(f'a file that the author and the person have both taken out of git{", and a break" if broken else ""}: git refuses, and all stays as the person has it', (clone / 'config.json').read_text() == 'my key' and git('status', '--porcelain') == 'D  config.json\n?? config.json' and (clone / 'same.txt').read_text() == V1['same.txt'] and re.search(r'git cannot put the new version there: [^\n]*config\.json', h.do('status')), (h.out, git('status', '--porcelain')))

    # Git was killed while it wrote: one file is not there, one is cut short, a new one too.
    for further in False, True:
        h, r, clone, git = clone_on(files={**V1, 'long.txt': 'a line\n' * 30, 'config.json': '{}', 'gone.txt': 'gone', 'data.txt': 'data'})
        r.push({'gone.txt': None, 'data.txt': 'data 2', 'same.txt': 'theirs', 'long.txt': 'another line\n' * 30, 'more.txt': 'more\n' * 9})
        first, at = r.head, git('rev-parse', 'HEAD')
        h.daily()
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', first)
        git('update-ref', f'refs/skill-refresher/{first}', first)
        (clone / 'config.json').write_text('mine')
        (clone / 'same.txt').unlink()
        (clone / 'long.txt').write_bytes(b'another line' + (b'\r' if git('config', '--default', 'false', 'core.autocrlf') == 'true' else b'') + b'\nanoth')
        (clone / 'more.txt').write_bytes(b'mor')
        (clone / 'gone.txt').write_text('mine')
        (clone / 'data.txt').write_text('mine')
        if further:
            r.push({'same.txt': 'theirs again', 'more.txt': None})
        later(h)
        check(f'killed while a file was written, and the person has edited two since{", and another version came" if further else ""}: what is of neither version moves away, but a file that the new one does not have is in nobody\'s way',
              git('rev-parse', 'HEAD') == at and (clone / 'gone.txt').read_text() == 'mine' and 'you have changed gone.txt in this folder' in h.do('status') and h.moved(AGENTS)['data.txt'] == 'mine' and 'data.txt' in h.note(AGENTS)
              and (clone / 'long.txt').read_text() == 'a line\n' * 30 and (clone / 'data.txt').read_text() == 'data' and not (clone / 'more.txt').exists() and not git('for-each-ref', 'refs/skill-refresher'), (h.out, git('status', '--porcelain'), h.moved()))
        git('checkout', '-q', '--', 'gone.txt')
        h.daily()
        check('and with that taken back the version comes', git('rev-parse', 'HEAD') == r.head and git('status', '--porcelain') == f'M config.json\n?? {NOTE}' and (clone / 'data.txt').read_text() == 'data 2' and NOT_ALL in h.do('status'), (h.out, git('status', '--porcelain')))

    # A file that the person has deleted is no text of theirs.
    h, r, clone, git = clone_on()
    (clone / 'same.txt').unlink()
    r.push({'same.txt': 'theirs'})
    later(h)
    check('a file that the person has deleted and the version changes: it comes back', fine(h, r, git), h.out)

    h, r, clone, git = clone_on(files={**V1, 'config.json': '{}'})
    (clone / 'config.json').unlink()
    r.push({'config.json': None, 'config.json/a': 'a'})
    later(h)
    check('and if the version has a folder of that name, it comes too', fine(h, r, git) and (clone / 'config.json/a').exists(), h.out)

    # Cloned before the history was rewritten, and enabled after that.
    for how in ['enable', 'demo'], ['enable', 'https://github.com/maker/demo'], ['enable', '--all']:
        h, r = Home(), world.repo('maker/demo', V1)
        clone = h.path(AGENTS, 'demo')
        world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
        subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
        world.later(1)
        r.push({**V2, 'SKILL.md': md('demo', 'a new text')}, new=True)
        world.later(5)
        h.do(*how)
        check(f'cloned before the author rewrote the history, {" ".join(how)}: it is known as the author\'s, and stays a clone', h.state() and (clone / '.git').exists() and subprocess.run(['git', '-C', str(clone), 'rev-parse', 'HEAD'], capture_output=True, text=True).stdout.strip() == r.head and 'another skill' not in h.out, h.out)

    # Broken off on the way back: HEAD is at the new version, one file is still the former one.
    h, r, clone, git = clone_on()
    former = git('rev-parse', 'HEAD')
    r.push({'same.txt': 'theirs'})
    h.daily()
    git('fetch', '-q', f'{world.web}github.com/maker/demo.git', r.head)
    was = (clone / 'same.txt').read_bytes()
    git('reset', '-q', '--hard', r.head)
    (clone / 'same.txt').write_bytes(was)
    for c in former, r.head:
        git('update-ref', f'refs/skill-refresher/{c}', c)
    h.daily(2.1)
    check('broken off on the way back: that file comes too', fine(h, r, git) and (clone / 'same.txt').read_text() == 'theirs' and not git('for-each-ref', 'refs/skill-refresher'), (h.out, git('status', '--porcelain')))

    # A file that has another name now and cannot be deleted.
    h, r, clone, git = clone_on(files={**V1, 'data/long.txt': 'a line\n' * 30})
    r.push({'data/long.txt': None, 'other/long.txt': 'a line\n' * 30})
    at = git('rev-parse', 'HEAD')
    if WINDOWS:
        held = subprocess.Popen([sys.executable, '-c', 'import sys; f = open(sys.argv[1]); input()', str(clone / 'data/long.txt')], stdin=subprocess.PIPE)
        time.sleep(1)
    else:
        (clone / 'data').chmod(0o555)
    later(h)
    check('a file that was renamed and cannot be deleted: the former version stays whole', git('rev-parse', 'HEAD') == at and git('status', '--porcelain') == '' and 'could not be replaced' in h.do('status'), (h.out, git('status')))
    if WINDOWS:
        held.communicate(b'\n')
    else:
        (clone / 'data').chmod(0o755)
    h.daily()
    check('and comes when it can', fine(h, r, git) and not (clone / 'data/long.txt').exists(), h.out)

    # Something of the person's is half done.
    h, r, clone, git = clone_on()
    git(*ME, 'checkout', '-q', '-b', 'side')
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'side')
    git('checkout', '-q', 'main')
    git(*ME, 'merge', '-q', '--no-ff', '--no-commit', 'side')
    r.push(V2)
    later(h)
    check('a merge that is not finished stays as it is, and it is said', (clone / '.git/MERGE_HEAD').exists() and 'a merge, rebase or the like is not finished' in h.do('status'), h.out)
    git(*ME, 'merge', '--abort')
    h.daily()
    check('without it the version comes', fine(h, r, git), h.out)

    # After a rewritten history the commits of before are known by the journal.
    for own_fetch in False, True:
        h, r, clone, git = clone_on()
        git('branch', 'try')
        r.push({**r.files, 'more.txt': '1'}, new=True)
        if own_fetch:
            git('fetch', '-q', f'{world.web}github.com/maker/demo.git', '+main:refs/remotes/origin/main')
        later(h)
        check(f'a second branch and a rewritten history{", which the person has fetched" if own_fetch else ""}: it comes', fine(h, r, git), h.do('status'))
        r.push({**r.files, 'more.txt': '2'}, new=True)
        later(h)
        check('and so does the next one', fine(h, r, git) and git('rev-parse', 'try'), h.do('status'))
    # What the person has fetched and the program has never seen: after a rewritten history only the journal knows that it was published.
    h, r, clone, git = clone_on()
    r.push({'more.txt': '1'})
    fetch = lambda: git('fetch', '-q', f'{world.web}github.com/maker/demo.git', '+main:refs/remotes/origin/main')
    fetch()
    git('merge', '-q', '--ff-only', 'origin/main')
    r.push({**r.files, 'more.txt': '2'}, new=True)
    fetch()
    later(h)
    check('a version that the person has pulled and the program never saw, then a rewritten history that they have fetched: it comes', fine(h, r, git), h.do('status'))

    # Another repository in the environment, as people with dotfiles have it.
    h, r, clone, git = clone_on()
    other = h.path('dotfiles')
    subprocess.run(['git', 'init', '-q', str(other)], check=True)
    r.push(V2)
    h.daily()
    world.later(2.1)
    env = {'GIT_DIR': str(other / '.git'), 'GIT_WORK_TREE': str(other)}
    h.edit(day='2000-01-01')
    h.do('run', 'demo', env=env)
    check('git is asked about this folder, whatever the environment says', fine(h, r, git) and not (other / '.git/FETCH_HEAD').exists(), h.out)


@scenario
def clones_and_what_stands_in_the_way():
    """A folder of the person's in the place of a file, their file or link in the place of a folder: git deletes some of that without a word when it is told to put one file back."""
    old = {**V1, 'x': 'x 1', 'y': 'y 1', 'z': 'z 1', 'whole': 'whole 1', 'dir/a': 'a 1', 'left/a': 'a 1', 'link': 'link 1', '.gitignore': '*.key\n'}
    new = {'x': 'x 2', 'y': None, 'z': None, 'z/a': 'z 2', 'whole': None, 'whole/a': 'whole 2', 'dir/a': 'a 2', 'left/a': None, 'link': None, 'link/a': 'link 2', 'n': 'n 2', 'new/a': 'new 2', 'last/a': 'last 2'}
    in_the_way = ['x/mine', 'x/my.key', 'y/deep/mine', 'z/mine', 'dir', 'left']   # a folder where a file was, is or will be; a file where a folder was
    beside = ['n/mine', 'n/my.key', 'new']   # these are in the way of the new version only, and that is git's own affair
    def put(clone, *names):
        for name in names:
            f = clone / name
            for p in [f, *f.parents]:
                if p.is_file() or p == f and p.is_dir():
                    p.unlink() if p.is_file() else wipe(p)
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(f'mine: {name}')
    for act in ['run', 'demo'], ['disable', 'demo'], ['enable', 'https://github.com/maker/demo'], ['uninstall']:
        h, r, clone, git = clone_on(files=old)
        at = git('rev-parse', 'HEAD')
        r.push({**new, 'same.txt': 'theirs'})
        h.daily()
        # Broken off when git had put all of it there, and not yet its index.
        git('fetch', '-q', f'{world.web}github.com/maker/demo.git', r.head)
        git('update-ref', f'refs/skill-refresher/{r.head}', r.head)
        for f, v in {**new, 'same.txt': 'theirs'}.items():
            (clone / f).unlink(missing_ok=True)
        for f, v in {**new, 'same.txt': 'theirs'}.items():
            if v:
                (clone / f).parent.mkdir(exist_ok=True)
                (clone / f).write_text(v)
        put(clone, *in_the_way, *beside)
        if not WINDOWS:
            wipe(clone / 'link')
            link(clone / 'link', h.put('elsewhere', {'a': 'not of the skill'}))
            wipe(clone / 'last')
            link(clone / 'last', h.path('elsewhere', 'demo'))
        world.later(2.1)
        if act[0] == 'run':
            h.daily(0)
        else:
            h.do(*act)
        after = f'broken off, then {act[0]}'
        moved = h.moved(AGENTS)
        check(f'{after}: what is in the way of the former version is moved away, and the note says so', {k: moved.get(k) for k in in_the_way} == {k: f'mine: {k}' for k in in_the_way} and h.noted(AGENTS, *moved), (moved, h.note(AGENTS)))
        check(f'{after}: with a folder goes what is in it, and nothing else', set(moved) - {*in_the_way, 'z/a', 'link'} == set(), moved)
        check(f'{after}: what is in the way of the new one only stays', all((clone / f).read_text() == f'mine: {f}' for f in beside), list(clone.iterdir()))
        check(f'{after}: the clone is whole', git('rev-parse', 'HEAD') == at and all((clone / f).is_file() for f in old) and not git('diff', '--name-only', 'HEAD') and not git('for-each-ref', 'refs/skill-refresher'), git('status'))
        if not WINDOWS:
            check(f'{after}: a link goes as a link, or stays, and what it leads to is not touched', [p.is_symlink() for p in h.away.rglob('link')] == [True] and (clone / 'last').is_symlink() and h.path('elsewhere', 'demo/a').read_text() == 'not of the skill', list(h.away.rglob('*')))
        if act[0] in ('run', 'enable'):
            check(f'{after}: git says what is in its way', 'git cannot put the new version there' in h.do('status'), h.out)
            put(clone, 'n')
            for f in 'n', 'new', *([] if WINDOWS else ['last']):
                (clone / f).unlink()
            h.daily()
            check(f'{after}: without that the new version comes, and the note stays', git('rev-parse', 'HEAD') == r.head and git('status', '--porcelain') == f'?? {NOTE}' and h.noted(AGENTS, *moved), (h.do('status'), git('status')))

    # The new version makes a folder of a file, and what is in it is of neither version: it goes with the folder.
    for what, left in ('is there by half', 'y 2 of the au'), ('has been edited', 'y 2 of the author\nmine'):
        for act in ['run', 'demo'], ['disable', 'demo'], ['enable', 'https://github.com/maker/demo'], ['install', 'https://github.com/other/demo', 'universal']:
            h, r, clone, git = clone_on(files={**V1, 'x': 'x 1'})
            at, other = git('rev-parse', 'HEAD'), {'SKILL.md': md('demo', 'quite', 'another'), 'o': 'o'}
            world.repo('other/demo', other, age=50)
            r.push({'x': None, 'x/y.txt': 'y 2 of the author', 'same.txt': 'theirs'})
            h.daily()
            (clone / '.git/index.lock').write_text('')   # so the state is that of an update that has begun
            h.daily(2.1)
            (clone / '.git/index.lock').unlink()
            git('fetch', '-q', f'{world.web}github.com/maker/demo.git', r.head)
            git('update-ref', f'refs/skill-refresher/{r.head}', r.head)
            put(clone, 'x/y.txt')
            (clone / 'x/y.txt').write_text(left)
            if act[0] == 'run':
                h.daily(0)
                h.daily()
            else:
                h.do(*act)
            after = f'broken off, x/y.txt {what}, then {" ".join(act)}'
            named = h.noted(AGENTS, 'x/y.txt') and left in [p.read_text() for p in h.away.rglob('y.txt')]
            if act[0] == 'install':
                check(f'{after}: the other skill is in its place, and the note says where all of it is', h.code == 0 and h.has(AGENTS, {**other, 'x': None, '.git': None}) and left in [p.read_text() for p in h.away.rglob('y.txt')] and h.note(AGENTS).count('is now in ') == 2, (h.out, h.note(AGENTS)))
            elif act[0] == 'disable':
                check(f'{after}: the clone is whole', named and git('rev-parse', 'HEAD') == at and git('status', '--porcelain') == f'?? {NOTE}' and not git('for-each-ref', 'refs/skill-refresher'), (h.out, git('status')))
            else:
                check(f'{after}: it is at the new version', named and fine(h, r, git) and git('status', '--porcelain') == f'?? {NOTE}' and (clone / 'x/y.txt').read_text() == 'y 2 of the author', (h.do('status'), git('status')))

    # Without a break: git refuses, and nothing has gone.
    for what, at, files in ('is changed', 'x', ['x/mine']), ('goes', 'y', ['y/mine', 'y/my.key']), ('becomes a folder', 'z', ['z/my.key']), ('comes', 'n', ['n/my.key']), ('is in a folder', 'dir/a', ['dir']), ('is to be in a folder', 'new/a', ['new']):
        h, r, clone, git = clone_on(files=old)
        was = git('rev-parse', 'HEAD')
        put(clone, *files)
        before = all_in(clone)
        r.push({**{k: v for k, v in new.items() if k.split('/')[0] == at.split('/')[0]}, 'same.txt': 'theirs'})
        later(h)
        now = all_in(clone)
        check(f'a file {what} where the person has {files[0]}: it is refused, nothing has gone or changed', git('rev-parse', 'HEAD') == was and {k: v for k, v in now.items() if not k.startswith('.git/')} == {k: v for k, v in before.items() if not k.startswith('.git/')} and not h.moved() and 'not finished' in h.do('status'), (h.out, now.keys() ^ before.keys()))


AT_SOURCE = 'in a git checkout of the very repository that the skill comes from'


@scenario
def folders_that_lead_into_a_repository():
    """Many keep their settings in a repository of their own, and the folder of skills, or the one above it, is a link into that. Its skills are updated like all others; git will show that, and it is said."""
    def begin(linked, skills, remote='https://github.com/me/dotfiles.git', **more):
        h, r = Home(), two_versions(5)
        h.put(skills, V1)
        git = lambda *a: subprocess.run(['git', '-C', str(h.path('dotfiles')), '-c', 'user.name=t', '-c', 'user.email=t@t', *a], capture_output=True, text=True, check=True).stdout
        git('init', '-q'); git('remote', 'add', 'origin', remote)
        for f, text in more.items():
            h.path('dotfiles', f'.{f}').write_text(text)
        git('add', '-A'); git('commit', '-qm', 'x')
        h.path(linked).parent.mkdir(exist_ok=True); link(h.path(linked), h.path('dotfiles/claude' if linked == '.claude' else skills))
        world.catalogue = [('demo', 'maker/skills', 300)]
        return h, r, git
    SHOWS = f'Updates will change files in the git repository ~{os.sep}dotfiles, and git will show them as changed.'
    for linked in '.claude', CLAUDE:
        h, r, git = begin(linked, 'dotfiles/claude/skills')
        h.do('enable', 'demo')
        check(f'{linked} leads into it: the skill is enabled and updated', h.code == 0 and h.state() and h.has('dotfiles/claude/skills', LATER) and h.out.startswith('demo (Claude Code) ENABLED\n') and 'Left alone' not in h.out, h.out)
        check('that git will show it is said once', h.out.count(SHOWS) == 1 and 'tool.sh' in git('status', '--porcelain'), (h.out, git('status', '--porcelain')))
        r.push({'skills/demo/more.txt': 'more'}); h.daily(); h.daily(2.1)
        check('and the next version comes too', h.has('dotfiles/claude/skills', {'more.txt': 'more'}), h.state())
        h.do('enable', 'demo', '--safe-days', '3')
        check('of one that is enabled already it is not said again', SHOWS not in h.out and h.code == 0, h.out)
        world.repo('maker/other', {'SKILL.md': md('other', 'x')})
        h.do('install', 'https://github.com/maker/other', 'Claude', 'Code')
        check('a skill is installed there too', h.code == 0 and h.path('dotfiles/claude/skills/other/SKILL.md').exists() and h.out.count(SHOWS) == 1, h.out)
        other = h.put('dotfiles/claude/skills', {'SKILL.md': md('third', 'mine')}, 'third'); world.repo('maker/third', {'SKILL.md': md('third', 'quite', 'another')})
        h.do('install', 'https://github.com/maker/third', 'Claude', 'Code')
        check('and in the place of another one of the name, which is moved away', h.code == 0 and 'another' in (other / 'SKILL.md').read_text() and h.moved('dotfiles/claude/skills', 'third') or h.moved(CLAUDE, 'third'), (h.out, h.moved()))
    h, r, git = begin('.claude', 'dotfiles/claude/skills', gitignore='claude/skills/\n')
    h.do('enable', 'demo')
    check('git is told to pass the folder over: nothing is said of it', h.code == 0 and h.has('dotfiles/claude/skills', LATER) and 'git' not in h.out.lower().replace('github', ''), h.out)
    # The repository is the skill's own source: it is developed there, or cloned
    for remote in 'https://github.com/maker/skills.git', 'git@github.com-work:Maker/Skills', 'short:skills':
        h, r, git = begin(CLAUDE, 'dotfiles/skills', remote)
        git('config', 'url.https://github.com/maker/.insteadOf', 'short:')
        h.do('enable', 'demo')
        check('a checkout of its source: it is left alone, with the reason', h.code == 1 and not h.state() and h.has('dotfiles/skills', {**V1, 'tool.sh': None}) and f'{os.sep}dotfiles{os.sep}skills{os.sep}demo is {AT_SOURCE}, so it is left alone.' in h.out and 'install' not in h.out, h.out)
        h.do('enable', '--all')
        check('enable --all leaves it out', not h.state() and f'demo: left out, it is {AT_SOURCE}.' in h.out, h.out)
        out = h.talk('1', '1', some_unasked=True)
        check('and so does the dialogue', f'demo is {AT_SOURCE}, so it is left alone.' in out and not h.state(), out)
        h.put(AGENTS, V1)
        h.do('enable', 'demo')
        check('with a copy elsewhere that one is updated', h.code == 0 and h.has(AGENTS, LATER) and h.has('dotfiles/skills', {**V1, 'tool.sh': None}) and f'Left alone: ~{os.sep}dotfiles{os.sep}skills{os.sep}demo, {AT_SOURCE}.' in h.out, h.out)
        out = h.do('status')
        check('status says it too', f'Left alone: ~{os.sep}dotfiles{os.sep}skills{os.sep}demo, {AT_SOURCE}.' in out, out)
        h.do('install', PAGE, 'Claude', 'Code')
        check('install does not put it there either', f'{AT_SOURCE}: left alone.' in h.out and h.has('dotfiles/skills', {**V1, 'tool.sh': None}), h.out)
        wipe(h.path('dotfiles/skills/demo'))
        h.do('install', PAGE, 'Claude', 'Code')
        check('nor if nothing is there', f'is {AT_SOURCE}, so it is left alone and demo is not there.' in h.out and not h.path('dotfiles/skills/demo').exists(), h.out)
    # A folder of skills that is a link, and in another one a link to a skill in it
    h, r, git = begin(CODEX, 'dotfiles/claude/skills')
    h.path(CLAUDE).mkdir(parents=True); link(h.path(CLAUDE, 'demo'), h.path('dotfiles/claude/skills/demo'))
    h.do('enable', 'demo')
    check('the same folder reached by a link of the skill\'s own and by its folder of skills: it is updated, once', h.code == 0 and h.has('dotfiles/claude/skills', LATER) and len(h.state()['dir']) == 1 and not h.state()['other'] and '(Claude Code, Codex) ENABLED' in h.out, (h.out, h.state()))
    h, r, git = begin(CLAUDE, 'dotfiles/claude/skills')
    back = without_git(h); h.do('enable', 'demo')
    check('without git nobody can tell whose it is: it is left alone, and that is said', h.code == 1 and not h.state() and 'in a git repository, and git is not installed, so nobody can tell whether the skill is developed there, so it is left alone' in h.out, h.out)
    back(); h.do('enable', 'demo'); without_git(h)
    r.push({'skills/demo/more.txt': 'more'}); h.daily(); h.daily(2.1)
    check('once it is updated, it stays so when git is gone', h.has('dotfiles/claude/skills', {'more.txt': 'more'}) and len(h.state()['dir']) == 1 and not h.state()['missing'], h.state())
    # The author gives the repository another name: the checkout has the former one
    h, r, git = begin(CLAUDE, 'dotfiles/skills', 'https://github.com/maker/skills.git')
    h.put(AGENTS, V1); h.do('enable', 'demo')
    world.rename(r, 'maker/better'); r.push({'skills/demo/more.txt': 'more'}); h.daily(); h.daily(2.1); h.do('enable', 'demo')
    check('a checkout of its source under a former name is left alone too', h.has(AGENTS, {'more.txt': 'more'}) and h.state()['repo'] == 'maker/better' and h.has('dotfiles/skills', {**V1, 'tool.sh': None, 'more.txt': None}) and
          f'Left alone: ~{os.sep}dotfiles{os.sep}skills{os.sep}demo, {AT_SOURCE}.' in h.out, (h.out, h.state()))
    for page in 'https://github.com/maker/better/tree/main/skills/demo', PAGE:
        h.do('install', page, 'Claude', 'Code')
        check('and install puts nothing there', f'{AT_SOURCE}: left alone.' in h.out and h.has('dotfiles/skills', {**V1, 'tool.sh': None, 'more.txt': None}) and not h.moved(), h.out)
    world.rename(r, 'maker/best'); r.push({'skills/demo/more.txt': 'more of it', 'other/demo/SKILL.md': md('demo', 'quite', 'another')}); h.daily(); h.daily(2.1)
    untouched = lambda: f'{AT_SOURCE}: left alone.' in h.out and h.has('dotfiles/skills', {**V1, 'tool.sh': None, 'more.txt': None}) and not h.moved('dotfiles/skills') and not h.moved(CLAUDE)
    for name in 'best', 'better', 'skills':
        h.do('install', f'https://github.com/maker/{name}/tree/main/other/demo', 'Claude', 'Code')
        check(f'nor another skill of this repository, whichever of its names the address has: {name}', untouched(), h.out)
    git('remote', 'set-url', 'origin', 'https://github.com/maker/best')
    h.do('install', PAGE, 'Claude', 'Code')
    check('the checkout has the present name, and the address a former one', untouched(), h.out)
    git('remote', 'set-url', 'origin', 'https://github.com/maker/skills'); world.repo('fake/demo', {'SKILL.md': md('demo', 'of', 'somebody', 'else')})
    h.do('install', 'https://github.com/fake/demo', 'Claude', 'Code')
    check('for a skill from elsewhere those names say nothing: that repository is one of the person\'s', h.code == 0 and 'somebody' in h.path('dotfiles/skills/demo/SKILL.md').read_text() and h.moved(), h.out)
    # Pinned, and left alone for the other reason
    for beside in False, True:
        h, r, git = begin(CLAUDE, 'dotfiles/skills', 'https://github.com/maker/skills.git')
        pin = h.path('dotfiles/skills/demo/SKILL.md'); text = by_gh(pin.read_text(encoding='utf-8'), 'maker/skills', 'skills/demo', hosts.git(r.dir, 'rev-parse', f'{r.log[0][1]}:skills/demo').decode().strip()).replace('    github-ref:', '    github-pinned: v1.0.0\n    github-ref:')
        pin.write_bytes(text.encode())
        if beside:
            h.put(AGENTS, V1)
        h.do('enable', '--all')
        check('a pinned copy in a checkout of the source is left alone as any other there' + (', and keeps none beside it from being enabled' if beside else ''), 'pinned' not in h.out and pin.read_bytes() == text.encode() and
              (h.has(AGENTS, LATER) if beside else f'demo: left out, it is {AT_SOURCE}.' in h.out), h.out)


@scenario
def one_folder_deeper():
    """Some programs find skills one folder deeper too, and with one of the same name there may show it twice or refuse both. Where install has put a skill, such a one is named; nothing else changes."""
    h, r = Home(), two_versions(5)
    SAYS = lambda *at: f'A skill of this name lies one folder deeper too, in ~{os.sep}{os.path.join(*at)}. '
    TWICE = 'A program that looks there as well may show it twice or refuse both, so one of the two should go.'
    HERMES = '.hermes/skills'
    h.put(f'{HERMES}/mlops', V1); h.put(f'{HERMES}/.git', V1); h.put(f'{HERMES}/.{NAME}.x', V1); h.put(f'{HERMES}/two/deep', V1); h.put(f'{HERMES}/empty/demo', {'x': 'x'}, '')
    name = next(line.split(' ', 1)[1] for line in re.search(r'(?msi)^\$?OWN ?= ?[@"\']+\n(.*?)^["\']', SCRIPT.read_text(encoding='utf-8'))[1].splitlines() if line.startswith(HERMES + ' '))
    h.do('install', PAGE, *name.split())
    says = SAYS('.hermes', 'skills', 'mlops', 'demo') + TWICE
    check('install names the one that lies there', h.code == 0 and h.has(HERMES, LATER) and h.out.count('one folder deeper') == 1 and says in h.out, h.out)
    check('and leaves it alone', h.has(f'{HERMES}/mlops', V1))
    h.do('status'); out = h.out; h.do('enable', 'demo')
    check('status and enable know nothing of it', 'deeper' not in out + h.out and 'mlops' not in out + h.out, out + h.out)
    h.put(AGENTS, V1); h.put(f'{AGENTS}/.system', V1)
    h.do('install', PAGE, 'Universal', *name.split())
    check('where it was before nothing was put, so nothing is said', h.code == 0 and 'deeper' not in h.out, h.out)
    h.do('disable', 'demo'); wipe(h.path(HERMES, 'demo'))
    world.catalogue = [('demo', 'maker/skills', 300)]
    out = h.talk('1', '1', row(name), '2', some_unasked=True)
    check('the dialogue says it too, where it installs into more programs', h.has(HERMES, LATER) and says in out, out)
    h, r = Home(), world.repo('maker/skills', under('skills/demo', {**V1, 'demo/SKILL.md': md('demo', 'within')}))
    h.do('install', PAGE, 'Universal')
    check('what the author has within the skill itself is none', h.code == 0 and h.path(AGENTS, 'demo/demo/SKILL.md').exists() and 'deeper' not in h.out, h.out)


@scenario
def links_and_clones():
    h, r = Home(), two_versions(5)
    h.put('elsewhere', V1)
    link(h.path(CLAUDE, 'demo'), h.path('elsewhere/demo'))
    link(h.path(CODEX), h.path(CLAUDE))
    h.put('work/repo', V1)
    subprocess.run(['git', 'init', '-q', str(h.path('work/repo'))], check=True)
    subprocess.run(['git', '-C', str(h.path('work/repo')), 'remote', 'add', 'origin', 'git@github.com:maker/skills.git'], check=True)
    link(h.path(CURSOR), h.path('work/repo'))
    h.do('install', PAGE, 'claude-code')
    check('install: a link that leads elsewhere goes, a folder comes in its place, and it is said', h.has('elsewhere', {**V1, 'tool.sh': None}) and h.has(CLAUDE, LATER) and h.path(CLAUDE, 'demo').resolve() == h.path(CLAUDE).resolve() / 'demo' and len(h.state()['dir']) == 1
          and '\nReplaced in Claude Code, Codex: a link to ~' in h.out and 'What it led to stays as it is.' in h.out and 'What lies there' not in h.out, h.out)
    h.do('disable', 'demo')
    wipe(h.path(CLAUDE, 'demo'))
    link(h.path(CLAUDE, 'demo'), h.path('elsewhere/demo'))
    h.do('enable', PAGE)
    check('enable with the address does not touch a link: the folder behind it is updated', h.has('elsewhere', LATER) and h.path(CLAUDE, 'demo').resolve() == h.path('elsewhere/demo').resolve() and len(h.state()['dir']) == 1, h.out)
    h.do('disable', 'demo')
    wipe(h.path('elsewhere/demo'))
    h.put('elsewhere', V1)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.do('enable', 'demo')
    check('behind links the real folder is updated, once', h.has('elsewhere', LATER) and len(h.state()['dir']) == 1, h.out)
    check('a link stays a link', h.path(CLAUDE, 'demo').resolve() == h.path('elsewhere/demo').resolve() and (h.path(CLAUDE, 'demo').is_symlink() or WINDOWS))
    check('a folder of skills that leads into a checkout of the very source is left alone', h.has('work/repo', V1) and f'Left alone: ~{os.sep}work{os.sep}repo{os.sep}demo, {AT_SOURCE}.' in h.out, h.out)

    h = Home()
    r = world.repo('maker/demo', V1)
    clone = h.path(AGENTS, 'demo')
    world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
    git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
    git('remote', 'set-url', 'origin', 'git@github.com:maker/demo.git')
    r.push(V2)
    out = h.talk('2', '2')
    check('"Choose all" takes a clone like any other skill', h.state() and 'Left out' not in out and 'Automatic updates are enabled: demo (Universal).' in out, out)
    h.do('disable', 'demo')
    h.do('enable', '--all')
    check('and so does enable --all', bool(h.state()), h.out)
    h.do('disable', 'demo')
    h.do('enable', 'demo')
    check('a clone is enabled by its remote', bool(h.state()) and not h.has(AGENTS, {'tool.sh': V2['tool.sh']}), h.out)
    h.daily(2.1)
    check('and is updated by git', git('rev-parse', 'HEAD') == r.head and git('status', '--porcelain') == '' and (clone / 'tool.sh').exists(), h.state())
    (clone / 'same.txt').write_text('my own')
    r.push({'same.txt': 'theirs'})
    h.daily()
    h.daily(2.1)
    check('changes of the user\'s own in a clone survive', (clone / 'same.txt').read_text() == 'my own' and 'demo: you have changed same.txt in this folder and the new version changes it too' in h.do('status'), h.out)
    git('checkout', 'same.txt')
    h.daily()
    check('once they are taken back, the next day brings the version', (clone / 'same.txt').read_text() == 'theirs' and 'up to date' in h.do('status'), h.out)
    git('remote', 'set-url', 'origin', 'https://me:SECRET@example.com/maker/demo.git')
    h.do('disable', 'demo')
    h.do('enable', 'demo')
    check('a password in the remote is not shown', h.code == 1 and 'example.com' in h.out and 'SECRET' not in h.out, h.out)
    if not WINDOWS:
        h, r = Home(), two_versions(5)
        d = h.put(AGENTS, V1)
        h.path('outside').mkdir()
        h.path('outside/y.txt').write_text('outside')
        (d / 'extra').symlink_to(h.path('outside'))
        r.push({'skills/demo/extra/x.txt': 'ours'}, ago=4)
        h.do('enable', PAGE)
        check('nothing is written through a link inside the skill', not h.path('outside/x.txt').exists() and h.has(AGENTS, {'tool.sh': None}) and 'behind a link' in h.out, h.out)
        h, r = Home(), two_versions(5)
        d = h.put(AGENTS, V1)
        (d / 'gone').chmod(0o555)
        d.chmod(0o555)
        h.do('enable', PAGE)
        check('a read-only copy is no obstacle', h.has(AGENTS, LATER), h.out)


@scenario
def files_in_the_way():
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    h.put(AGENTS, {'tool.sh/mine.txt': 'keep me'})
    h.put(CODEX, V1)
    h.path(CODEX, 'demo/tool.sh/empty/too').mkdir(parents=True)
    link(h.path(CLAUDE, 'demo/tool.sh'), h.put('elsewhere', {'x': 'x'}))
    h.put(CLAUDE, V1)
    h.do('enable', PAGE)
    check('a folder of the user\'s in the place of a file is moved away, an empty one goes, of a link only the link', h.has(AGENTS, LATER) and h.has(CODEX, LATER) and h.has(CLAUDE, LATER) and h.has('elsewhere', {'x': 'x'})
          and h.noted(AGENTS, 'tool.sh/mine.txt') and not h.moved(CODEX), (h.out, h.moved()))
    check('and it is said', h.tells(AGENTS, 'tool.sh/mine.txt'), h.out)
    h.do('status')
    check('by status too', h.tells(AGENTS, 'tool.sh/mine.txt'), h.out)
    r.push({'skills/demo/same.txt': None, 'skills/demo/same.txt/inside': 'now a folder', 'skills/demo/data': 'now a file', f'skills/demo/{ODD}': None})
    h.daily()
    h.daily(2.1)
    check('a file that becomes a folder, and the other way round', h.has(AGENTS, {'same.txt/inside': 'now a folder', 'data': 'now a file'}), h.state())
    if WINDOWS:
        h, r = Home(), two_versions(5)
        d = h.put(AGENTS, V1)
        h.put(CODEX, V1)
        with open(d / 'SKILL.md'):
            h.do('enable', PAGE)
            check('a file in use: nothing is touched in that folder', h.has(AGENTS, {**V1, 'tool.sh': None}) and h.has(CODEX, LATER) and 'in use' in h.out, h.out)
        h.daily()
        check('and it is tried again the next day', h.has(AGENTS, LATER), h.state())
        (d / 'SKILL.md').chmod(0o444)
        r.push({'skills/demo/SKILL.md': md('demo', 'read-only')})
        h.daily()
        h.daily(2.1)
        check('a read-only file is no obstacle', h.has(AGENTS, {'SKILL.md': md('demo', 'read-only')}), h.state())


    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    h.put(CODEX, V1)
    h.do('enable', PAGE)
    r.push({'skills/demo/new.txt': 'n', 'skills/demo/SKILL.md': md('demo', 'new')})
    h.daily()
    f = h.path(AGENTS, 'demo/SKILL.md')
    readable(f, False)
    h.daily(2.1)
    check('a copy that cannot be read is no reason to leave the others', h.has(CODEX, {'new.txt': 'n'}) and (not WINDOWS or 'may not be changed' in h.do('status')), h.do('status'))
    readable(f, True)
    h.daily()
    check('and it is put right when it can be', h.has(AGENTS, {'new.txt': 'n', 'SKILL.md': md('demo', 'new')}), h.state())
    if not WINDOWS:
        r.push({'skills/demo/SKILL.md': md('demo', *map(str, range(99)))})
        h.daily()
        h.path('disk-is-full').write_text('')
        h.daily(2.1)
        check('a full disk: half a file is not put in place', h.has(AGENTS, {'SKILL.md': md('demo', 'new')}) and 'cannot write' in h.do('status'), h.out)
        h.path('disk-is-full').unlink()
        h.daily()
        check('and it goes on when there is room', h.has(AGENTS, {'SKILL.md': md('demo', *map(str, range(99)))}), h.state())


def once(word, what):
    """Does it when such a request comes, before the answer."""
    def hook(address):
        if word in address:
            world.hook = None
            what()
    world.hook = hook


@scenario
def at_the_same_time():
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    once('git/trees/HEAD', lambda: r.push({'skills/demo/new.txt': 'n'}))
    h.do('enable', PAGE)
    check('pushed while it is being enabled: it waits', h.code == 0 and h.has(AGENTS, {'new.txt': None}) and h.state()['waiting'], h.out)
    h.daily(1)
    check('a day later too', h.has(AGENTS, {'new.txt': None}), h.state())
    h.daily(2.1)
    check('and then it comes', h.has(AGENTS, {**LATER, 'new.txt': 'n'}), h.state())

    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    world.catalogue = [('demo', 'maker/skills', 7)]
    once('.atom', lambda: r.push({'skills/demo/new.txt': 'n'}))
    h.do('enable', 'demo')
    h.daily()
    h.daily(2.1)
    check('pushed while its source is searched for: it is not overlooked', h.has(AGENTS, {'new.txt': 'n'}), h.state())

    h, r = v1_enabled(5)
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()

    anew = threading.Thread(target=h.do, args=('enable', PAGE, '--safe-days', '30'))

    def again():
        h.do('disable', 'demo')
        anew.start()   # it waits for the run to let go of the skill, and the run waits for this answer: so not one after the other
        time.sleep(2)
    once('raw.', again)
    h.daily(2.1)
    anew.join()
    check('disabled and enabled again during a run: the run stops', h.has(AGENTS, {'new.txt': None}) and h.state() and h.state()['days'] == '30', h.state())

    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    one, two = [], []
    once('git-upload-pack', lambda: two.append(h.do('enable', 'https://github.com/no/such')))
    one.append(h.do('enable', PAGE))
    check('two first starts at once: the one that is refused takes nothing from the other', h.code == 0 and h.installed().exists() and h.state() and h.tasks() and 'was not found' in two[0], one + two)

    h, r = Home(), two_versions(5)
    own = world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    own.push({SCRIPT.name: program('0.9.0').read_bytes()})
    h.daily()
    said = []
    once(f'raw.githubusercontent.com/Elexort/{NAME}', lambda: said.extend((h.do('uninstall'), h.code)))
    h.daily(2.1)
    check('uninstall while the program renews itself says how it went', not h.root.exists() if said[1] == 0 else 'in use' in said[0], said)
    if h.root.exists():
        h.do('uninstall')
    check('and nothing is left', not h.root.exists() and not h.tasks(), said)


@scenario
def adding_again():
    h, r = Home(), two_versions(ago=1)
    other = world.repo('another/place', under('demo', {'SKILL.md': md('demo', 'other'), 'o.txt': 'o'}))
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    a = h.state()
    h.do('enable', PAGE + '/', '--safe-days', '7')
    b = h.state()
    check('enable twice keeps the wait and changes the days', a['seen'] == b['seen'] and a['waiting'] == b['waiting'] and b['days'] == '7' and len(h.tasks()) == 1, h.out)
    h.do('enable', PAGE)
    check('without the days they stay', h.state()['days'] == '7')
    h.do('enable', PAGE, '--safe-days', '1')
    check('fewer days take effect at once', h.has(AGENTS, LATER), h.out)
    h.path(AGENTS, 'demo/same.txt').write_text('')
    h.path(AGENTS, 'demo/tool.sh').unlink()
    h.do('enable', PAGE)
    check('enable puts a damaged file right', h.has(AGENTS, LATER))
    h.put(CODEX, {'SKILL.md': md('demo', 'other'), 'o.txt': 'o'})
    h.put(CLAUDE, {'SKILL.md': md('demo', 'foreign'), 'x': 'y'})
    h.do('install', 'https://github.com/another/place/tree/main/demo', 'universal', 'claude-code')
    check('another address takes over in the programs named and where its own copy lies, and the answer tells where it was from until now', h.code == 0 and h.state()['repo'] == 'another/place' and len(h.state()['dir']) == 3 and h.has(AGENTS, {'SKILL.md': md('demo', 'other'), 'tool.sh': None}) and h.has(CLAUDE, {'SKILL.md': md('demo', 'other'), 'x': None})
          and 'It is updated from GitHub: another/place now, and no more from GitHub: maker/skills. Replaced in Universal: the skill from GitHub: maker/skills.' in h.out and 'To take that back, in its latest version: ' in h.out and h.moved(CLAUDE) == {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
          and '\nReplaced in Claude Code: another skill of this name or one changed by hand. Now in ' in h.out, h.out)
    h.do('install', *re.search(r'take that back, in its latest version: .* install (https://\S+ .*)', h.out).group(1).split())
    check('and that command does', h.code == 0 and h.state()['repo'] == 'maker/skills' and h.has(AGENTS, LATER) and h.has(CLAUDE, {'SKILL.md': md('demo', 'other')}) and 'no more from GitHub: another/place' in h.out, h.out)
    h.do('enable', 'https://github.com/another/place/tree/main/demo')
    before = h.state()
    for what, address, says in [
            ('of no such repository', 'https://github.com/no/such/tree/main/demo', 'was not found'),
            ('of no such folder', 'https://github.com/maker/skills/tree/main/skills/none', 'folder'),
            ('of another branch', 'https://github.com/maker/skills/tree/dev/skills/demo', 'main branch'),
            ('of a commit', f'https://github.com/maker/skills/blob/{r.head}/skills/demo/SKILL.md', 'main branch'),
            ('of another host', 'https://example.com/maker/skills', 'github.com'),
            ('of a user', 'https://github.com/maker', 'not the page')]:
        h.do('enable', address)
        check(f'an address {what} is refused', h.code == 1 and says in h.out and h.state() == before, h.out)
    for args in (['enable'], ['enable', PAGE, '--now'], ['enable', PAGE, '--safe-days', '31'], ['enable', PAGE, '--safe-days'], ['enable', PAGE, '--all'], ['enable', '--all', 'demo'], ['enable', PAGE, 'universal'], ['install'], ['update'], ['status', 'x']):
        h.do(*args)
        # what is not understood gets the list of commands, a value that does not fit gets its sentence
        code, says = (1, '--safe-days takes a number from 0 to 30. Nothing was changed.') if '--safe-days' in args else (2, f'asks what to do: for people, in a terminal')
        check(f'refused: {" ".join(args[-2:])}', h.code == code and says in h.errors and h.state() == before, (h.code, h.out, h.errors))
    for days in '30', '0':   # the most and the least that --safe-days takes
        h.do('enable', 'demo', '--safe-days', days)
        check(f'--safe-days {days} is taken', h.code == 0 and h.state()['days'] == days, (h.out, h.state()))
    h.do('enable', 'nothing')
    check('a name that is not installed is refused', h.code == 1 and 'in no folder of a known program' in h.errors, (h.out, h.errors))
    h, r = Home(), two_versions(ago=1)
    h.put(AGENTS, V1)
    world.down.add('github.com')
    t = time.time()
    h.do('enable', PAGE)
    check('without the host enable says so after one attempt', h.code == 1 and 'did not answer' in h.out and not h.root.exists() and len(world.asked) < 3, h.out)
    world.down.clear()
    h.path('no-tasks').write_text('')
    h.do('enable', PAGE)
    check('if the scheduler refuses, nothing is enabled', h.code == 1 and not h.root.exists() and h.has(AGENTS, V1), h.out)


@scenario
def addresses():
    h = Home()
    r = world.repo('maker/one', {**V1, 'docs/x': 'y'})
    h.put(AGENTS, V1)
    h.do('enable', 'https://github.com/Maker/One.git')
    check('a bare repository that is a skill: the copy is found by its file', h.code == 0 and h.state()['path'] == '' and h.state()['repo'].lower() == 'maker/one', h.out)
    r.push({'SKILL.md': V2['SKILL.md']})
    h.daily()
    h.daily(2.1)
    check('and it is updated', h.has(AGENTS, {'SKILL.md': V2['SKILL.md'], 'docs/x': 'y'}), h.state())
    h = Home()
    r = two_versions(5)
    r.push({'skills/second/SKILL.md': md('second', 'x')}, ago=4)
    h.put(AGENTS, V1)
    h.do('enable', 'https://www.github.com/maker/skills?tab=readme#x')
    check('a bare repository of many: the one that is installed', h.code == 0 and h.state()['path'] == 'skills/demo', h.out)
    h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
    h.do('enable', 'https://github.com/maker/skills')
    check('if there are two of them, it asks for the folder', h.code == 1 and 'own folder' in h.out, h.out)
    h = Home()
    r = world.repo('maker/skills', under('skills/short name', V1))
    r.push(under('skills/short name', V2), ago=5)
    h.put(AGENTS, V1)
    h.do('enable', 'https://github.com/maker/skills/blob/main/skills/short%20name/SKILL.md')
    check('a folder of another name than the skill, with a space', h.code == 0 and h.has(AGENTS, LATER), h.out)
    h = Home()
    r = two_versions(5, folder='tools/blob/demo')
    h.put(AGENTS, V1)
    h.do('enable', 'https://GitHub.com/maker/skills/tree/main/tools/blob/demo/')
    check('the host in capitals, and a folder named blob', h.code == 0 and h.has(AGENTS, LATER), h.out)
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    h.do('enable', 'https://github.com/maker/skills/tree/main/skills')
    check('the folder above the only skill: the skill in it is meant', h.code == 0 and h.state()['path'] == 'skills/demo' and h.has(AGENTS, LATER), h.out)


@scenario
def where_from():
    h = Home()
    r = two_versions(5)
    world.repo('thief/collection', under('demo', V1), stars=90000, age=90)
    fork = world.repo('big/collection', {'demo/SKILL.md': md('demo', 'not the same')}, stars=5)
    (fork.dir / 'objects/info/alternates').write_text(str(r.dir / 'objects') + '\n')
    world.catalogue = [('demo', 'big/collection', 5000), ('demo', 'maker/skills', 300), ('demo', 'thief/collection', 2), ('demo-more', 'x/y', 9), ('demo', 'gone/away', 10)]
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    old, new = r.log[0][1], r.head
    check('status links to what the last update changed', f'https://github.com/maker/skills/compare/{old}...{new}' in h.do('status').replace(world.web, 'https://'), h.out)
    check('by name: the first of the proved ones, not the one with the most stars', h.code == 0 and h.state()['repo'] == 'maker/skills' and h.has(AGENTS, LATER), h.out)

    asked = lambda who: [a for a in world.asked if who in a and 'fetch' in a]
    h = Home()
    r = two_versions(5)
    world.repo('copy/cat', under('demo', V1), age=99)
    world.catalogue = [('demo', f'none/n{i}', 900 - i) for i in range(5)] + [('demo', 'maker/skills', 7), ('demo', 'copy/cat', 3)]
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('one beyond the first five is found when none of these is proved', h.code == 0 and h.state()['repo'] == 'maker/skills', h.out)
    h = Home()
    r = two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 900)] + [('demo', f'none/n{i}', 90 - i) for i in range(9)]
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('when one is proved, the others are not asked', h.code == 0 and asked('none/n3') and not asked('none/n4'), world.asked)

    h = Home()
    r = two_versions(5)
    world.catalogue = [('demo', 'none/such', 900), ('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    world.tired.add('github.com')
    h.do('enable', 'demo')
    check('a 401 to every question is no answer, not "not found"', h.code == 1 and 'asks to wait' in h.out and 'not found' not in h.out and not h.state(), h.out)
    h.do('enable', PAGE)
    check('with an address too', h.code == 1 and 'asks to wait' in h.out and 'not found' not in h.out, h.out)
    world.tired.clear()
    h.do('enable', PAGE)
    world.tired.add('github.com')
    h.daily()
    check('nor is the repository of a skill gone', h.state()['gone'] == '' and 'no longer' not in h.do('status'), h.state())
    world.tired.clear()
    h.daily()
    check('and the next day all is well', h.state()['gone'] == '' and h.state()['error'] == '', h.state())

    h = Home()
    r = world.repo('maker/skills', under('old/place/demo', V1))
    r.push({**under('old/place/demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=50)
    r.push({'skills/demo/SKILL.md': V2['SKILL.md']}, ago=40)
    r.push({**under('skills/demo', {k: None for k in V1}), **under('plugins/tool/skills/demo', LATER)}, ago=30)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('an outdated copy is recognised though the folder has moved twice', h.code == 0 and h.state()['path'] == 'plugins/tool/skills/demo' and h.has(AGENTS, LATER), h.out)

    h = Home()
    r = two_versions(None)
    r.push({'skills/demo/SKILL.md': md('demo', 'middle')}, ago=1.5)
    r.push({'skills/demo/SKILL.md': md('demo', 'last')}, ago=1)
    h.put(AGENTS, {**V1, 'SKILL.md': md('demo', 'middle')})
    h.do('enable', PAGE)
    check('a copy younger than the wait is recognised by its hash alone', h.code == 0 and bool(h.state()) and not any('raw' in a and a.endswith('SKILL.md') and r.log[0][1] not in a for a in world.asked), h.out)

    h = Home()
    r = world.repo('maker/skills')
    for i in range(130):
        r.push({'skills/demo/SKILL.md': md('demo', f'version {i}')}, ago=200 - i)
    h.put(AGENTS, {'SKILL.md': md('demo', 'version 3')})
    h.do('enable', PAGE)
    check('a version beyond the hundredth is found', h.code == 0 and h.has(AGENTS, {'SKILL.md': md('demo', 'version 129')}), h.out)
    wipe(h.path(AGENTS, 'demo'))   # which version an edited copy was is found out by the texts
    for host, page in (('gitlab.com', '/-/tree/main/'), ('codeberg.org', '/src/branch/main/')):
        r = world.repo('maker/other', host=host)
        for i in range(60):
            r.push({'demo/SKILL.md': md('demo', f'version {i}')}, ago=100 - i)
        h.put(CODEX, {'SKILL.md': md('demo', 'version 3')})
        h.do('enable', f'https://{host}/maker/other{page}demo')
        check(f'an old version is recognised on {host}', h.code == 0 and h.state()['host'] == host, h.out)
        check('without a download', host != 'gitlab.com' or len([a for a in world.asked if '/raw/' in a]) == 1)

    h = Home()
    r = two_versions(5)
    h.path('.agents').mkdir()
    lock = '{"version": 3, "skills": {"x, {\\"y\\"": {"sourceUrl": "https://github.com/a/b.git", "skillPath": "SKILL.md"}, "demo": {"source": "maker/skills", "sourceUrl": "https://github.com/maker/skills.git", "skillPath": "skills/demo/SKILL.md"}}, "dismissed": {}}'
    h.path('.agents/.skill-lock.json').write_text(lock)
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('by name: what npx skills wrote down', h.code == 0 and h.has(AGENTS, LATER) and not any('skills.sh' in a for a in world.asked), h.out)
    h = Home()
    r = two_versions(5)
    tree = hosts.git(r.dir, 'rev-parse', f'{r.log[0][1]}:skills/demo').decode().strip()
    h.put(AGENTS, {**V1, 'SKILL.md': by_gh(V1['SKILL.md'], 'maker/skills', 'skills/demo', tree)})
    h.do('enable', 'demo')
    check('by name: what gh skill wrote down is the proof', h.code == 0 and h.has(AGENTS, LATER), h.out)
    h = Home()
    r = two_versions(5)
    h.path('.agents').mkdir()
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"demo": {"source": "x.dev", "sourceType": "well-known", "sourceUrl": "https://x.dev/docs", "skillPath": "SKILL.md"}}}')
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('a skill from a website: no other source is searched for', h.code == 1 and 'https://x.dev/docs' in h.out and not any('skills.sh' in a for a in world.asked), h.out)
    check('enable --all says so too', 'https://x.dev/docs' in h.do('enable', '--all') and not h.state(), h.out)
    out = h.talk('1')
    check('and the dialogue', 'https://x.dev/docs' in out and 'aste' in out and not h.state(), out)
    h.do('enable', PAGE)
    check('with an address it goes', h.code == 0 and h.has(AGENTS, LATER), h.out)

    h = Home()
    r = two_versions(5)
    h.put(AGENTS, {**V1, 'SKILL.md': md('demo', 'changed by hand')})
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.do('enable', 'demo')
    check('a copy changed by hand is left alone without a terminal', h.code == 1 and h.has(AGENTS, {'tool.sh': None}) and 'not found' in h.out, h.out)
    h.talk('1', PAGE, '1', ESC)
    check('the dialogue with the address: Esc at the days leaves it', h.has(AGENTS, {'tool.sh': None}) and not h.state() and '1) Universal   will replace another skill of this name' in h.out and 'How many days' in h.out, h.out)
    h.talk('y', args=('install', PAGE, 'universal'), some_unasked=True)
    check('install replaces it, without a question, and says so', h.code == 0 and '> ' not in h.out and 'one changed by hand. Now in ' in h.out and h.has(AGENTS, LATER), h.out)


@scenario
def where_from_when_it_is_not_plain():
    """The name in a SKILL.md, the root of a repository, and what an installer has written down only in part."""
    def called(line, other=None):
        h, r = Home(), world.repo('maker/skills', under('skills/code-review', {**V1, 'SKILL.md': V1['SKILL.md'].replace('name: demo', line)}))
        h.path(AGENTS).mkdir(parents=True)
        if other:
            h.put(AGENTS, {'SKILL.md': md(other, 'quite', 'another')}, other)
        h.do('install', PAGE.replace('demo', 'code-review'), 'universal')
        return h
    h = called('name: Code Review', 'Code')
    check('a name of two words is no folder\'s: the name of the folder is taken, and another skill by the first word stays', h.code == 0 and bool(h.state('code-review'))
          and h.path(AGENTS, 'code-review/SKILL.md').exists() and not h.moved() and not h.state('Code'), h.out)
    for line, name in ('name: "other"', 'other'), ("name: 'other'  # the name", 'other'), ('name:   other   ', 'other'), ('name: other # short', 'other'), ('name: "Code Review"', 'code-review'), ('name: other: more', 'code-review'), \
            ('name: "other # more"', 'code-review'), ("name: 'other' more", 'code-review'), ('name:', 'code-review'), ('title: x', 'code-review'):
        h = called(line)
        check(f'{line}: {name}', h.code == 0 and bool(h.state(name)) and h.path(AGENTS, name, 'SKILL.md').exists(), h.out)

    # The author moves it to a folder of another name, and the name inside is spelled with a capital.
    h, r = Home(), two_versions(None)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    r.push({**under('skills/demo', {k: None for k in V1}), **under('other/thing', {'SKILL.md': md('Demo', 'quite', 'another', 'text')})}, dated=5)
    h.daily()
    r.push({'README.md': 'something'}, ago=-2.1)
    h.daily(2.1)
    check('the name inside is compared without regard to the case of its letters', h.state()['path'] == 'other/thing' and h.has(AGENTS, {'SKILL.md': md('Demo', 'quite', 'another', 'text')}), (h.do('status'), h.state()))

    # The skill is the whole repository, which has another name, and keeps another text under the skill's name too.
    def whole(beside=True):
        h = Home()
        r = world.repo('maker/demo-tool', V1)
        r.push({**V2, **(under('.claude/skills/demo', {'SKILL.md': md('demo', 'how', 'to', 'work', 'on', 'this')}) if beside else {})}, ago=40)
        world.catalogue = [('demo', 'maker/demo-tool', 300)]
        h.put(AGENTS, V1)
        return h
    for beside in False, True:
        h = whole(beside)
        h.do('enable', 'demo')
        check(f'a skill at the root of a repository of another name{", beside a folder that has the name of the skill" * beside}', h.code == 0 and h.state()['path'] == '' and h.has(AGENTS, LATER), h.out)
    h = whole()
    out = h.talk('1', '1', '2')
    check('the dialogue finds it too', h.state() and h.state()['path'] == '' and h.has(AGENTS, LATER), out)
    h = whole()
    world.catalogue = []
    out = h.talk('1', 'https://github.com/maker/demo-tool', '1', '2')
    check('and by the address of the repository', h.state() and h.state()['path'] == '' and 'It fits: GitHub: maker/demo-tool\n' in out, out)
    out = h.talk('1', '2')
    h = whole()
    world.catalogue = []
    out = h.talk('1', 'https://github.com/maker/demo-tool/tree/main/.claude/skills/demo', ESC)
    check('but the folder in the address is the one that is meant', 'It fits: GitHub: maker/demo-tool, folder .claude/skills/demo\n' in out, out)

    # Several folders, the best of them not the first in the list.
    for folder, others in ('z/demo', under('a/long/way/demo', V1)), ('z/demo', under('a/demo', {'SKILL.md': md('demo', 'quite', 'another')})), ('z/other', {}):
        h = Home()
        world.repo('maker/skills', {**under('a/first', {'SKILL.md': md('first', 'x')}), **others, **under(folder, V1)})
        world.catalogue = [('demo', 'maker/skills', 300)]
        h.put(AGENTS, V1)
        h.do('enable', 'demo')
        check(f'the best folder is taken, wherever it stands in the list: {folder}', h.code == 0 and h.state()['path'] == folder, (h.out, h.state()))

    # Two folders with the same text, whose paths are as long.
    h = Home()
    world.repo('maker/skills', {**under('x/B/demo', V1), **under('x/a/demo', V1)})
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    h.do('enable', 'demo')
    check('of two that fit equally well the first by its bytes, on every system', h.code == 0 and h.state()['path'] == 'x/B/demo', (h.out, h.state()))

    # The record of an installer.
    def noted(**entry):
        h, r = Home(), two_versions(5)
        h.put(AGENTS, V1)
        h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': {'other': {'sourceUrl': 'https://github.com/a/b.git', 'skillPath': 'SKILL.md'}, 'demo': entry}}))
        return h
    h = noted(sourceUrl='https://github.com/maker/skills.git')
    h.do('enable', 'demo')
    check('an installer\'s record without a path: the folder is found in the repository that it names', h.code == 0 and h.state()['path'] == 'skills/demo' and h.has(AGENTS, LATER) and not any('skills.sh' in a for a in world.asked), h.out)
    h = noted(skillPath='skills/demo/SKILL.md')
    h.do('enable', 'demo')
    check('one without an address is none', h.code == 1 and any('skills.sh' in a for a in world.asked), h.out)
    h = noted(sourceUrl='https://github.com/maker/tool.git')
    world.repo('maker/tool', V1).push({**V2, **under('.claude/skills/demo', {'SKILL.md': md('demo', 'how', 'to', 'work', 'on', 'this')})}, ago=40)
    h.do('enable', 'demo')
    check('and the root of that repository counts as well', h.code == 0 and h.state()['repo'] == 'maker/tool' and h.state()['path'] == '' and h.has(AGENTS, LATER), h.out)

    # Put there under another name, which the installer writes into the file: no version of the author's has this text.
    h = noted(sourceUrl='https://github.com/maker/skills.git', skillPath='skills/demo/SKILL.md')
    h.put(AGENTS, {**V1, 'SKILL.md': V1['SKILL.md'].replace('name: demo', 'name: another')})
    h.do('enable', 'demo')
    check('a copy with another name: where it was installed from is said, why it is not updated, and what to do', h.code == 1 and not h.state()
          and f'it was installed from GitHub: maker/skills, {UNLIKE} To put what is published there in its place: ' in h.out
          and ' install https://github.com/maker/skills/tree/HEAD/skills/demo\n' in h.out.replace('"', '') and h.out.endswith('Nothing was changed.\n'), h.out)
    h.do('enable', '--all')
    check('and enable --all says the same', f'demo: it was installed from GitHub: maker/skills, {UNLIKE}' in h.out and not h.state(), h.out)

    # Here it lies under another name than there, so what is published does not take its place.
    h = noted(sourceUrl='https://github.com/maker/skills.git', skillPath='skills/former/SKILL.md')
    world.repo('maker/skills', under('skills/former', {'SKILL.md': md('former', 'x')}), age=50)
    h.put(AGENTS, {'SKILL.md': md('demo', 'x')})
    h.do('enable', 'demo')
    check('a copy of a skill that has another name there', h.code == 1 and not h.state() and f'it was installed from GitHub: maker/skills, {UNLIKE} To install what is published there, under the name that it has there: ' in h.out
          and ' install https://github.com/maker/skills/tree/HEAD/skills/former' in h.out, h.out)

    # The author has taken the skill away.
    h = noted(sourceUrl='https://github.com/maker/skills.git', skillPath='skills/demo/SKILL.md')
    world.names['github.com', 'maker/skills'].push({**under('skills/demo', {k: None for k in LATER}), 'README.md': 'x'}, ago=1)
    h.do('enable', 'demo')
    check('what an installer has written down and the author has removed: enable says it, as enable --all does', h.code == 1 and not h.state()
          and h.out.removeprefix(f'{NAME}: ').startswith('GitHub: maker/skills had it, but has no such skill now. If you know where it is now: ')
          and ' enable <address of its page>' in h.out and h.out.endswith('\nNothing was changed.\n'), h.out)
    h.do('enable', '--all')
    check('(enable --all)', 'demo: GitHub: maker/skills had it, but has no such skill now. If you know where it is now: ' in h.out, h.out)


@scenario
def the_dialogue_without_a_certain_source():
    """What one skill has left behind when it is looked for does not get in the way of the next question."""
    mine, other = {'SKILL.md': md('demo', 'mine', 'a')}, {'SKILL.md': md('demo', 'mine', 'b', 'c')}

    def once_had(name, *texts):   # it had them in another folder than the one of the skill that it has now
        r = world.repo(name, under('skills/demo', {'SKILL.md': md('demo', 'of', name)}), age=90)
        for text in texts:
            r.push(under('demo', text), ago=50)
            r.push({'demo/SKILL.md': None}, ago=50)
        world.catalogue.append(('demo', name, 70))
    h = world_of(mine)
    once_had('copy/cat', mine)
    world.repo('maker/skills', under('skills/demo', mine), age=200).push({'skills/demo/SKILL.md': None, 'README.md': 'x'}, ago=50)
    world.catalogue.append(('demo', 'maker/skills', 70))
    picks(h, None, 'one had it and has removed it, another is only similar: both are said', 'GitHub: maker/skills had it, but has no such skill now. These are only similar: ', 'https://github.com/copy/cat/tree/HEAD/skills/demo')
    for row in '1', '2':   # which of the two stands first is told by their birthdays, a second apart or the same
        h = Home()
        once_had('maker/skills', mine)
        once_had('copy/cat', mine)
        h.put(AGENTS, mine)
        h.do('enable', 'demo')
        only = 'These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one.'
        check('the command shows those that are only similar, as the dialogue does', h.code == 1 and f'not found where it is from. {only}\n' in h.out and not h.state() and ' install <address of its page>' in h.out
              and all(re.search(rf'(?m)^    70 installs, 5 stars, since \d{{4}}-\w{{3}}: https://github\.com/{n}/tree/HEAD/skills/demo$', h.out) for n in ('copy/cat', 'maker/skills')), h.out)
        out = h.talk('1', row, '1', '0')
        check('in the same words', only in out, out)
        name = re.search(rf'(?m)^ *{row}\) GitHub: (\S+)', out.partition('Where to update demo from?')[2])[1]
        check(f'of two that are only similar number {row} is chosen: it is asked for its own text, and the next question comes',
              'did not answer' not in out and 'Where to install demo' in out and h.state() and h.state()['repo'] == name, out)

    # Written down is one that never had this text, and there are two different copies.
    h = Home()
    world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'x')}))
    once_had('copy/cat', mine, other)
    h.put(AGENTS, mine)
    h.put(CLAUDE, other)
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
    before = set(WORK.iterdir())
    out = h.talk('1')
    check('one that is written down and never had this text: the question about the programs comes', 'demo will be updated from GitHub: maker/skills' in out and 'Where to install demo' in out, out)
    check('and nothing is written into the current folder', set(WORK.iterdir()) - before <= {WORK / 'said'}, set(WORK.iterdir()) - before)


# ---- A skill that its author moves ----
def on(files=V1, folder='skills/demo', more={'README.md': 'x'}, **add):
    """The skill is on and up to date."""
    h, r = Home(), world.repo('maker/skills', {**under(folder, files), **more})
    h.put(AGENTS, files)
    h.do('enable', f'https://github.com/maker/skills/tree/main/{folder}' if folder else 'https://github.com/maker/skills', '--safe-days', '2')
    check('(it is on)', h.state() and h.state()['version'], h.out)
    return h, r


def gone(folder, files=V1):
    return under(folder, {k: None for k in files})


def counted():
    return [a for a in world.asked if a.startswith('api.github.com')]


@scenario
def moved_to_another_folder():
    h, r = on()
    r.push({**gone('skills/demo'), **under('plugins/x/skills/demo', V1)})
    world.asked.clear()
    h.daily()
    s = h.state()
    check('only moved: it goes on from the new folder without a wait', h.code == 0 and s['path'] == s['there'] == 'plugins/x/skills/demo' and not s['waiting'] and not s['gone'], s)
    check('for one counted request more', len(counted()) == 3 and not world.downloads(), counted())
    r.push(under('plugins/x/skills/demo', V2))   # with what is there: LATER
    h.daily()
    check('the next version waits', h.has(AGENTS, V1) and h.state()['waiting'], h.state())
    h.put(CODEX, V1)
    h.path(AGENTS, 'demo/same.txt').unlink()
    h.edit(dir=f'new {h.state()["dir"][0].split(" ", 1)[1]}')
    h.daily(0.5)
    check('a copy that lacks a file is completed from the new folder meanwhile', h.has(AGENTS, V1), h.out)
    h.daily(1.5)
    check('and comes', h.has(AGENTS, LATER) and h.has(CODEX, LATER) and 'up to date' in h.do('status'), h.out)
    h.do('enable', PAGE)
    check('enable with the old address goes on with what is there', h.code == 0 and h.state()['path'] == 'plugins/x/skills/demo' and h.state()['days'] == '2' and not h.state()['waiting'], h.out)

    h, r = on()
    r.push({**gone('skills/demo'), **under('tools/other-name', V1), 'skills/else/SKILL.md': md('else', 'x')})
    h.daily()
    check('the same file in a folder of another name', h.state()['path'] == 'tools/other-name' and not h.state()['waiting'], h.state())

    h, r = on()
    r.push({**gone('skills/demo'), **under('new/demo', LATER)})
    world.asked.clear()
    h.daily()
    s = h.state()
    check('moved and changed: it waits', h.has(AGENTS, V1) and s['waiting'] and s['there'] == 'new/demo' and s['path'] == 'skills/demo' and not world.downloads(), s)
    h.path(AGENTS, 'demo/same.txt').unlink()
    h.edit(dir=f'new {s["dir"][0].split(" ", 1)[1]}')
    world.asked.clear()
    h.daily(0.5)
    check('a copy that lacks a file is completed from the old folder', h.has(AGENTS, V1) and not counted(), h.state())
    check('status names the new folder', 'folder new/demo' in h.do('status') and 'waits until' in h.out, h.out)
    world.asked.clear()
    h.daily(1.5)
    check('and comes when its days are over, for no request more', h.has(AGENTS, LATER) and h.state()['path'] == 'new/demo' and len(counted()) == 2, counted())
    check('with a link to what has changed', re.search(r'compare/[0-9a-f]{40}\.\.\.[0-9a-f]{40}', h.do('status')), h.out)

    h, r = on()
    r.push({**gone('skills/demo'), **under('new/demo', LATER)})
    h.daily(0.1)
    r.push({**gone('new/demo', LATER), **under('newer/demo', LATER)})
    h.daily(1)
    check('moved once more while it waits: the wait goes on', h.state()['there'] == 'newer/demo' and h.has(AGENTS, V1), h.state())
    h.daily(1)
    check('and ends', h.has(AGENTS, LATER) and h.state()['path'] == 'newer/demo', h.state())

    h, r = on()
    r.push({**gone('skills/demo'), 'README.md': 'moved out', 'src/SKILL.md': md('demo', 'all', 'new')})
    h.daily()
    check('another name and another text: not looked into while it is younger than the wait', 'removed it' in h.state()['gone'] and not world.downloads(), h.state())
    r.push({'README.md': 'something'}, ago=-2.5)
    h.daily(2.5)
    check('later it is known by the name inside, and as it has been there for so long it comes at once', h.state()['path'] == 'src' and h.has(AGENTS, {'SKILL.md': md('demo', 'all', 'new')}) and not h.state()['gone'], h.state())

    h, r = on(folder='')
    r.push({**gone('', [f for f in V1 if f != 'same.txt']), **under('skills/demo', V1)})
    h.daily()
    check('from the repository\'s root into a folder', h.state()['there'] == 'skills/demo' and h.state()['waiting'] and not h.state()['refused'], h.state())
    h.daily(2)
    check('and it comes, without what lay around it', h.has(AGENTS, {**V1, 'README.md': None}) and h.state()['path'] == 'skills/demo', h.state())
    for host in TREE:
        h, r = Home(), world.repo('maker/demo', {**under('skills/demo', V1), 'README.md': 'x'}, host=host)   # by the name of the repository the root is the skill's folder
        r.push({'README.md': 'y'}, ago=50)
        h.put(AGENTS, V1)
        h.do('enable', f'https://{host}/maker/demo{TREE[host]}skills/demo')
        r.push({**gone('skills/demo'), **LATER})
        for n in range(3):
            h.daily(0.5)
            check(f'{host}: into the root, and changed: it waits, check {n + 1}', h.has(AGENTS, V1) and h.state()['waiting'] and not h.state()['gone'] and (h.state()['path'], h.state()['there']) == ('skills/demo', ''), h.state())
        h.daily(1)
        check(f'{host}: and it comes', h.has(AGENTS, LATER) and not h.state()['waiting'] and h.state()['path'] == h.state()['there'] == '', h.state())
        r.push({'tool.sh': 'newer'})
        h.daily(1); h.daily(2)
        check(f'{host}: so does the next version', h.has(AGENTS, {'tool.sh': 'newer'}) and 'up to date' in h.do('status'), h.state())

    h, r = on()
    r.push({**gone('skills/demo', [f for f in V1 if f != 'same.txt']), **under('skills/demo/inner/demo', V1)})
    h.daily()
    check('something was left in the old folder', h.state()['path'] == 'skills/demo/inner/demo' and not h.state()['refused'], h.state())


@scenario
def moved_or_another_skill():
    h, r = on()
    r.push({**gone('skills/demo'), **under('a/demo', V2), 'b/demo/SKILL.md': md('demo', 'else')})
    h.daily()
    check('two folders of its name: none is taken', 'removed it' in h.state()['gone'] and h.has(AGENTS, V1), h.state())
    world.asked.clear()
    h.daily()
    check('and it is not looked for again without a new commit', not counted(), counted())
    r.push({'b/demo/SKILL.md': None})
    h.daily()
    check('one of them goes: the other is it, and has been there for its days', h.state()['path'] == 'a/demo' and h.has(AGENTS, V2) and not h.state()['gone'], h.state())

    h, r = on()
    r.push({**gone('skills/demo'), **under('a/one', V1), **under('b/two', V1)})
    h.daily()
    check('the same file in two folders of other names: none', h.state()['gone'], h.state())
    r.push(under('c/demo', V1))
    h.daily()
    check('the same file in one of its name goes before them', h.state()['path'] == 'c/demo', h.state())

    h, r = on()
    r.push({**gone('skills/demo'), 'SKILL.md': md('other', 'a skill of its own')})
    h.daily()
    r.push({'README.md': 'y'}, ago=-2.5)
    h.daily(2.5)
    check('the only SKILL.md there, in the root, is of another skill: not taken', h.state()['gone'] and h.has(AGENTS, V1), h.state())

    h, r = on()
    r.push({**gone('skills/demo'), 'a/x/SKILL.md': md('demo', 'p'), 'a/y/SKILL.md': md('demo', 'q')})
    r.push({'README.md': 'y'}, ago=-2.5)
    h.daily(2.5)
    check('two with its name inside: none', h.state()['gone'], h.state())

    h, r = on()
    r.push(gone('skills/demo'))
    pushed = []

    def push(asked):   # the author does it in two steps, and the second comes between two answers
        if 'git/trees' in asked and not pushed:
            pushed.append(1)
            r.push(under('new/demo', LATER))
    world.hook = push
    h.daily()
    world.hook = None
    if h.state()['gone']:
        h.daily()
    check('the author is still pushing: found, and it waits', h.state()['there'] == 'new/demo' and h.state()['waiting'] and h.has(AGENTS, V1), h.state())
    check('what is written down is of one moment', h.state()['waiting_at'] == h.state()['head'] == r.head, h.state())
    h, r = on()
    r.push(gone('skills/demo'))
    asked_for = []

    def back(asked):   # taken away by mistake, and back before the whole repository is asked for
        if 'git/trees' in asked:
            asked_for.append(asked)
            if len(asked_for) == 2:
                r.push({**under('skills/demo', V1), **under('b/demo', V1)})
    world.hook = back
    h.daily()
    world.hook = None
    check('in its place after all', h.state()['path'] == 'skills/demo' and not h.state()['gone'] and not h.state()['waiting'], h.state())

    h, r = on()
    r.push({**gone('skills/demo'), **under('new/demo', V1)})
    world.instead = lambda asked: (403, b'no') if re.search(r'git/trees/HEAD\?', asked) else None
    h.daily()
    check('no answer about the whole repository is not "removed"', h.code == 1 and not h.state()['gone'] and h.state()['path'] == 'skills/demo' and h.state()['error'], h.state())
    world.instead = None
    h.daily(0)
    check('the next start finds it', h.state()['path'] == 'new/demo' and not h.state()['error'], h.state())


@scenario
def moved_with_another_beside_it():
    other = {'SKILL.md': md('demo', 'another', 'skill', 'of the name')}
    h, r = on(folder='a/demo', more=under('b/demo', other))
    r.push(gone('a/demo'))
    h.daily()
    r.push({'README.md': 'y'})
    h.daily(2.5)
    check('one of the same name that was beside it all along is not it', 'removed it' in h.state()['gone'] and h.state()['there'] == 'a/demo' and h.has(AGENTS, V1), h.state())
    h, r = on(folder='a/demo')
    r.push(under('b/demo', other))
    h.daily()
    r.push({'README.md': 'y'})
    h.daily()
    r.push(gone('a/demo'))
    h.daily()
    check('nor one that came later, but before ours went', 'removed it' in h.state()['gone'], h.state())
    r.push(under('c/demo', V2))
    h.daily(0.1)
    check('a new folder goes before it', h.state()['there'] == 'c/demo' and h.state()['waiting'] and not h.state()['gone'], h.state())
    r.push({'README.md': 'z'})
    h.daily(1)
    r.push(gone('c/demo', LATER))
    h.daily(1)
    check('nor when ours goes again while it waits', h.state()['gone'] and h.has(AGENTS, V1), h.state())
    h, r = on(more=under('', {'SKILL.md': md('demo', 'the whole', 'collection')}))
    r.push(gone('skills/demo'))
    h.daily()
    r.push({'README.md': 'y'}, ago=-2.5)
    h.daily(2.5)
    check('nor the root, with its name inside', h.state()['gone'] and h.has(AGENTS, V1), h.state())
    h, r = on(more=under('b/demo', other))
    world.instead = lambda asked: (404, b'') if asked.endswith(' HEAD') else None   # the author has rewritten the history, and the host cleared up
    r.push(gone('skills/demo'))
    h.daily()
    world.instead = None
    check('nothing is taken if the host has dropped the commit at which it was last seen', h.state()['gone'], h.state())
    h, r = on()
    r.push({**gone('skills/demo', [f for f in V1 if f != 'same.txt']), **under('a/demo', V2), **under('b/demo', other)})
    h.daily()
    check('two of its name, and a file left behind', 'no SKILL.md' in h.state()['refused'], h.state())
    r.push(gone('b/demo', other))
    h.daily(0.5)
    check('one of them goes: the other is it', h.state()['there'] == 'a/demo' and h.state()['waiting'] and not h.state()['refused'], h.state())
    h, r = on(more=under('b/demo', V1))
    r.push(gone('skills/demo'))
    h.daily()
    check('but a copy of it that was beside it is', h.state()['path'] == 'b/demo' and not h.state()['gone'] and not h.state()['waiting'], h.state())
    h = Home()
    r = world.repo('maker/skills', {**under('skills/demo', V1), **under('b/demo', other)})
    r.push(gone('skills/demo'), ago=50)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    check('enable with the old address does not take it either, least of all at once', h.code == 1 and h.has(AGENTS, V1) and not h.state() and ('there is no folder skills/demo' in h.out or 'removed it' in h.out), h.out)


@scenario
def taken_away_and_back():
    h, r = on()
    r.push({'skills/demo/SKILL.md': None})
    h.daily()
    check('without SKILL.md it is refused', 'no SKILL.md' in h.state()['refused'], h.state())
    r.push(under('skills/demo', V1))
    h.daily()
    h.do('enable', 'demo', '--safe-days', '5')
    check('back again: enable goes', h.code == 0 and h.state()['days'] == '5' and not h.state()['refused'], h.out)


@scenario
def moved_and_added():
    h = Home()
    r = world.repo('maker/skills', {**under('skills/demo', V1), 'README.md': 'x'})
    r.push({**gone('skills/demo'), **under('new/demo', V1)}, ago=1)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    check('enable with the address of before', h.code == 0 and '\nDone. Automatic updates are enabled now, from GitHub: maker/skills, now in folder new/demo. The latest version is installed.\n' in h.out and h.state()['there'] == 'new/demo', h.out)
    check('what has only been moved does not wait', h.state()['version'] and h.state()['path'] == 'new/demo', h.state())
    h = Home()
    r = world.repo('maker/skills', {**under('skills/demo', V1), 'README.md': 'x'})
    r.push({**gone('skills/demo'), **under('new/demo', {**V1, 'new.txt': 'n'})}, ago=50)
    r.push({'README.md': 'y'}, ago=1)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    check('moved long ago, with a new file: at once', h.has(AGENTS, {'new.txt': 'n'}) and 'Brought to the latest version: Universal.' in h.out, h.out)
    h, r = on()
    r.push({**gone('skills/demo'), **V1})
    h.do('enable', PAGE)
    check('moved into the root', ', now in the root of the repository. ' in h.out and h.state()['waiting'], h.out)
    h, r = on()
    h.do('enable', PAGE, '--safe-days', '7')
    r.push({**gone('skills/demo'), **under('new/demo', V1)})
    world.later(1)
    h.do('enable', 'https://github.com/maker/skills/tree/main/new/demo')
    check('enable with the new address before the daily check has seen it', h.code == 0 and h.state()['path'] == 'new/demo' and not h.state()['waiting'] and h.state()['days'] == '7' and 'The latest version is installed.' in h.out, f'{h.out} {h.state()}')
    h, r = on()
    r.push({**gone('skills/demo'), **under('new/demo', LATER)})
    h.do('enable', PAGE)
    check('the old address, and it has changed too: it waits', h.code == 0 and h.state()['waiting'] and h.has(AGENTS, V1) and h.state()['there'] == 'new/demo', h.out)
    h.do('enable', PAGE)
    h.do('enable', 'https://github.com/maker/skills/tree/main/new/demo')
    check('either address again changes nothing', h.code == 0 and h.state()['waiting'] and h.state()['version'] and h.has(AGENTS, V1), h.state())
    h.do('install', 'https://github.com/maker/skills/tree/main/new/demo', 'universal')
    check('nor does install', h.code == 0 and h.state()['waiting'] and h.has(AGENTS, V1), h.out)
    h.do('enable', 'demo', '--safe-days', '0')
    check('unless it is wanted at once', h.has(AGENTS, LATER) and h.state()['there'] == 'new/demo', h.out)
    h, r = on()
    r.push(under('other/demo', V1), ago=9)
    r.push(under('other/demo', V2))
    h.do('enable', 'https://github.com/maker/skills/tree/main/other/demo')
    check('another folder of the same name is another source while the old one is there', h.state()['path'] == 'other/demo' and h.state()['waiting'], f'{h.out} {h.state()}')
    r.push({**under('one/demo', V1), **under('two/demo', V1), **gone('other/demo', LATER), **gone('skills/demo')})
    h.do('enable', 'https://github.com/maker/skills/tree/main/gone/demo')
    check('a wrong address, and it may be any of two: refused, nothing changed', h.code == 1 and 'removed it' in h.out and h.state()['path'] == 'other/demo', f'{h.out} {h.state()}')
    # Enabled for the first time, by the address of before, and the text has changed since.
    other = {'SKILL.md': md('demo', 'another', 'skill', 'of the name')}
    for host in TREE:
        old = f'https://{host}/maker/skills{TREE[host]}skills/demo'
        for how, had in (['enable', old], V1), (['install', old, 'universal'], {}):
            h = Home()
            r = world.repo('maker/skills', {**under('skills/demo', V1), **under('b/demo', other)}, host=host)
            r.push({**gone('skills/demo'), **under('new/demo', LATER)}, ago=50)
            r.push({'README.md': 'y'}, ago=1)
            h.put(AGENTS, had)
            h.do(*how)
            check(f'{host}, {how[0]}: found where it is now, for that folder is new; one of its name that was beside it all along is not it', h.code == 0 and h.has(AGENTS, LATER) and h.state()['path'] == 'new/demo' and
                  ('now in folder new/demo' if had else f'There is no folder skills/demo at {LABEL[host]}: maker/skills now. The skill demo is in folder new/demo.') in h.out, h.out)
    h = Home()
    r = world.repo('maker/skills', {**under('skills/demo', V1), **under('b/demo', other)})
    for folder in 'never/demo', 'never/there':
        h.do('install', f'https://github.com/maker/skills/tree/main/{folder}', 'universal')
        check('an address that never was one is refused', h.code == 1 and f'there is no folder {folder}' in h.out and not h.state() and not h.path(AGENTS).exists(), h.out)
    r.push(gone('skills/demo'), ago=50)
    h.do('install', PAGE, 'universal')
    check('so is that of a skill which its author has removed, though another one has its name', h.code == 1 and 'there is no folder skills/demo' in h.out and not h.path(AGENTS).exists(), h.out)


@scenario
def a_commit_elsewhere():
    h, r = on()
    for i in range(3):
        r.push({'README.md': f'{i}'})
        world.asked.clear()
        h.daily()
        check('a commit elsewhere in the repository costs no counted request', not counted() and h.state()['head'] == r.head and h.state()['day'] != '2000-01-01', world.asked)
    r.push(under('skills/demo', V2))
    h.daily(0.1)
    check('a change of the skill is seen the same day', h.state()['waiting'], h.state())
    r.push({'README.md': 'z'})
    world.asked.clear()
    h.daily(1)
    check('elsewhere while a version waits', not counted() and h.has(AGENTS, V1), counted())
    r.push({'README.md': 'zz'})
    h.daily(1)
    check('it comes when its days are over', h.has(AGENTS, LATER), h.state())
    for what in (503, b'no'), (200, b'<feed></feed>'), 'half':
        world.instead = lambda asked: what if '.atom' in asked else None
        r.push({'README.md': f'{what}'})
        h.daily()
        check('a feed that does not answer changes nothing', h.code == 0 and h.state()['head'] == r.head and not h.state()['waiting'] and not h.state()['touched'], h.state())
        r.push({'skills/demo/new.txt': f'{what}'})
        h.daily()
        check('and a change is seen', h.state()['waiting'], h.state())
        world.instead = None
        h.daily(2.1)
    r.push({'README.md': 'x'})
    h.daily()
    r.push({'skills/demo/new.txt': 'the last'})
    r.push({'README.md': 'xx'})
    h.daily()
    check('a change with another commit after it', h.state()['waiting'], h.state())
    h, r = on()
    known = h.state()['touched']
    fork = world.repo('maker/other', under('skills/demo', V1))
    hosts.git(fork.dir, 'fetch', '-q', str(r.dir), 'main:refs/heads/main', '-f')
    fork.log = list(r.log)
    fork.push(under('skills/demo', V2))
    world.names['github.com', 'maker/skills'] = fork   # a stranger, with the author's history
    h.daily()
    check('a stranger under the old name is seen by the first change', known and not h.state()['waiting'] and 'no longer' not in h.do('status'), h.state())


@scenario
def a_task_that_is_off():
    h, r = on()
    check('status with the task there', 'up to date; the wait is 2 days; last checked' in h.do('status') and 'scheduler' not in h.out, h.out)
    task = h.tasks()[0]
    h.path('.tasks-off').mkdir()
    h.path('.tasks-off', task).write_text('')
    check('disabled in the scheduler', 'disabled in the system\'s scheduler, or gone' in h.do('status') and 'enable demo' in h.out, h.out)
    h.do('enable', 'demo', '--safe-days', '1')
    check('enable gives it a task again', 'Automatic updates are enabled again, from GitHub: maker/skills: their task had been disabled' in h.out and 'New versions wait 1 day now, until now it was 2.' in h.out and 'up to date; the wait is 1 day;' in h.do('status'), h.out)
    h.path('.tasks', task).unlink()
    check('deleted there', 'disabled in the system\'s scheduler, or gone' in h.do('status'), h.out)
    h.do('enable', '--all')
    check('and enable --all gives it one too', h.tasks() == [task] and 'Automatic updates are enabled again' in h.out and '\ndemo (Universal) ENABLED\n' in '\n' + h.out, h.out)


ASLEEP = ': its task is disabled in the system\'s scheduler, or gone'


def committed(folder):
    """A repository of the person's own, which is nowhere else."""
    git = lambda *a: subprocess.run(['git', '-C', str(folder), '-c', 'user.name=t', '-c', 'user.email=t@t', *a], check=True, capture_output=True)
    git('init', '-q')
    git('add', '-A')
    git('commit', '-qm', 'x')


def unpushed(h, folder):
    h.put(folder, {'SKILL.md': md('demo', 'mine')})
    committed(h.path(folder, 'demo'))


@scenario
def rows():
    """A skill is named everywhere in one way: with the programs in whose folders it is updated, and the green word. The list, its own screen, `status`,
    `enable` and `enable --all`. What else lies under its name is said once: by a command in its line, to a person in the question about programs."""
    def named(what, row, green=('ENABLED',)):
        """The first row of the list and the head of its own screen, with their colour, and the same words in `status`."""
        out = h.talk('1')
        both = [len(re.findall(rf'(?m)^{start}{re.escape(row)}$', out)) for start in ('   1\\) ', '')]
        check(f'{what}: the list and its own screen', both == [2, 1] and set(out.green) == set(green), (row, out.green, out))
        check(f'{what}: status', h.do('status').split('\n')[0] == row and '\x1b' not in h.out and not re.search('[\x01\x02]', h.out), h.out)
        return out

    ALREADY = f'Nothing was changed: {BEFORE} The latest version is installed.\n'
    left = lambda folder, what='another skill of this name or one changed by hand': f'Left alone: ~{os.sep}{pathlib.Path(folder, "demo")}, {what}.\n'
    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    h.put(CLAUDE, V1)
    out = h.talk('1')
    check('one whose updates are not enabled: its programs and no word', '\n   1) demo (Universal, Claude Code)\n' in out and not out.green, (out.green, out))
    h.do('enable', 'demo')
    named('enabled', 'demo (Universal, Claude Code) ENABLED')
    out = h.talk(args=('status',))
    check('status is coloured in a terminal', out.green == ['ENABLED'] and out.split('\n')[0] == 'demo (Universal, Claude Code) ENABLED', (out.green, out))
    out = h.talk('1', env={'NO_COLOR': '1'})
    check('the words alone are enough where no colour is wanted', '1) demo (Universal, Claude Code) ENABLED\n' in out and not out.green, (out.green, out))

    row = 'demo (Universal, Claude Code, Codex) ENABLED'
    asked = []
    world.hook = asked.append
    h.put(CODEX, LATER)
    named('somebody has copied the folder: the next check takes it in, so it is named already', row)
    check('and no host is asked for that', not asked, asked)
    world.hook = None
    h.put(CODEX, V1)
    named('a new copy with another text is not named until the check has looked at it', 'demo (Universal, Claude Code) ENABLED')
    h.daily()
    named('after it', row)
    h.put('.trae/skills', FOREIGN)
    named('another skill of the name, new', row)
    h.daily()
    out = named('another skill of the name', row)
    check('status says it in one line, a person is told only by the question', h.out.count(left('.trae/skills')) == 1 and h.out.count('.trae') == 1 and 'rae' not in out, (h.out, out))
    h.do('enable', 'demo')
    check('enable says it once', h.out.startswith(f'{row}\n{ALREADY}{left(".trae/skills")}') and h.out.count('rae') == 1, h.out)
    h.do('enable', '--all')
    check('and enable --all', f'{row}\n    {ALREADY}    {left(".trae/skills")}' in h.out and h.out.count('.trae') == 1, h.out)
    h.do('disable', 'demo')
    h.do('enable', '--all')
    check('of one that it enables now, too', f'{row}\n    Automatic updates are enabled now, from GitHub: maker/skills. The latest version is installed.\n    {left(".trae/skills")}' in h.out and h.out.count('.trae') == 1, h.out)
    h.sleeps()
    named('the task is disabled in the scheduler: no copy is updated', f'demo (Universal, Claude Code, Codex){ASLEEP}', ())
    out = h.talk('1', '1')
    check('the first row of its menu enables it again', '\n   1) Enable automatic updates again\n' in out and f'\n{row}\nDone. Automatic updates are enabled again, from GitHub: maker/skills: their task' in out and 'scheduler' not in h.do('status'), out)
    h.path('.tasks', h.tasks()[0]).unlink()
    named('or gone', f'demo (Universal, Claude Code, Codex){ASLEEP}', ())
    h.do('enable', 'demo')
    check('enable gives it another, and says so', len(h.tasks()) == 1 and h.out.startswith(f'{row}\n'), h.out)

    # Records that are not finished.
    f = h.root / 'demo/state'
    kept = f.read_text(encoding='utf-8')
    def with_record(word, *wrong):
        """The copy under .agents has another record."""
        f.write_text(re.sub(r'(?m)^dir ok - (.*[\\/]\.agents[\\/].*)$', lambda m: f'dir {word} {m[1]}', kept.replace('\nend\n', ''.join(f'\nwrong {w}' for w in wrong) + '\nend\n')), encoding='utf-8', newline='\n')
    with_record('new ' + 'a' * 40)
    check('one that is not brought to the version yet is one of those that are updated', f'1) {row}\n' in h.talk(), h.out)
    mine = h.path(AGENTS, 'demo')
    with_record('new ' + 'a' * 40, f'self {mine}\tbecause')
    out = named('one that only the person can put right is not named as updated', 'demo (Claude Code, Codex) ENABLED')
    check('but what is wrong is said', f'Not finished: {mine}: because.' in out and f'not finished: {mine}: because;' in h.out, (out, h.out))
    with_record('new ' + 'a' * 40, 'self /elsewhere\tbecause')
    named('unless it is another folder that it is said of', row)
    with_record('new ' + 'a' * 40, 'self \tbecause')
    named('what is said of no folder holds for all of them', 'demo (Claude Code, Codex) ENABLED')
    there = h.path(AGENTS, 'demo/SKILL.md').read_bytes()
    with_record('in ' + hashlib.sha1(b'blob %d\0' % len(there) + there).hexdigest())
    named('nor is one that is to give way as soon as the version has waited', 'demo (Claude Code, Codex) ENABLED')
    f.write_text(kept, encoding='utf-8', newline='\n')
    for d in AGENTS, CLAUDE, CODEX:
        h.put(d, {'SKILL.md': md('demo', 'quite', 'another', 'one')})
    h.daily()
    WHY = 'none of its copies can be updated now; after a month its updates are disabled by themselves'
    named('no copy can be updated: what is wrong stands in place of the word', f'demo (Universal, Claude Code, Trae, Codex): {WHY}', ())
    check('and only once', h.out.count(WHY) == 1 and '\n    the wait is 2 days; last checked ' in h.out, h.out)

    h = Home()
    two_versions(5)
    h.put(AGENTS, V1)
    unpushed(h, CLAUDE)
    h.do('enable', PAGE)
    GIT = r'\nLeft alone: ~.\.claude.skills.demo\. There are changes in this folder that are not pushed[^\n]*\n'
    check('a git folder of the person\'s own, without a word of where it is from: another skill', h.out.startswith('demo (Universal) ENABLED\n') and left(CLAUDE) in h.out and h.out.count('.claude') == 1, h.out)
    h.do('install', PAGE, 'claude-code')
    check('what is not pushed even install does not replace, and says why', h.code == 1 and h.has(CLAUDE, {'SKILL.md': md('demo', 'mine')}) and 'not pushed' in h.out and 'Nothing was changed.' in h.out, h.out)
    git = lambda *a: subprocess.run(['git', '-C', str(h.path(CLAUDE, 'demo')), *a], check=True, capture_output=True)
    git('remote', 'add', 'origin', 'https://github.com/maker/skills.git')
    out = named('a git folder of this source with changes', 'demo (Universal) ENABLED')
    check('nobody can choose it anywhere, so its own screen says it as well', len(re.findall(GIT, out)) == 1, out)

    if not WINDOWS:   # whoever can write to a folder there can make a link in it, but only with the right to
        h = Home()
        two_versions(5)
        world.catalogue = [('demo', 'maker/skills', 300)]
        h.put(AGENTS, V1)
        h.put('work', V1)
        committed(h.path('work'))
        h.path(CLAUDE).mkdir(parents=True)
        h.path(CLAUDE, 'demo').symlink_to(h.path('work/demo'))
        h.do('enable', 'demo')
        check('a link to where somebody develops it: enable says it', h.out.startswith(f'demo (Universal) ENABLED\n{NOW} Brought to the latest version: Universal.\n{left("work", "a link to where somebody develops it")}'), h.out)
        out = named('such a link', 'demo (Universal) ENABLED')
        check('and status', h.out.count(left('work', 'a link to where somebody develops it')) == 1 and 'work' not in out, h.out)
        h = Home()
        two_versions(5)
        h.put(AGENTS, V1)
        h.path(CLAUDE).mkdir(parents=True)
        h.path(CLAUDE, 'demo').symlink_to(h.path(AGENTS, 'demo'))
        h.do('enable', PAGE)
        named('a link to a copy that is updated', 'demo (Universal, Claude Code) ENABLED')


@scenario
def rows_of_very_many_programs():
    h = Home()
    two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300)]
    own = [line.split(' ', 1) for line in re.search(r'(?msi)^\$?OWN ?= ?[@"\']+\n(.*?)^["\']', SCRIPT.read_text(encoding='utf-8'))[1].splitlines()]
    known = []
    for folder, name in own:
        if name not in known and len(known) < 11 and folder != '-':
            known.append(name)
            h.put(folder, V1)
    ten, eleven = ', '.join(known[:10]), ', '.join(known)
    check('eleven programs: nine by name and the number of the rest, in the list only', f'1) demo ({", ".join(known[:9])} and 2 more)\n' in h.talk(), h.out)
    h.do('enable', 'demo')
    check('every other place names all of them: enable', h.out.startswith(f'demo ({eleven}) ENABLED\n'), h.out)
    check('status', h.do('status').startswith(f'demo ({eleven}) ENABLED\n'), h.out)
    out = h.talk('1')
    check('its own screen, and the list has the word', f'1) demo ({", ".join(known[:9])} and 2 more) ENABLED\n' in out and f'\ndemo ({eleven}) ENABLED\n' in out, out)
    wipe(h.path(next(f for f, n in own if n == known[10]), 'demo'))
    check('ten are all named there too', f'1) demo ({ten}) ENABLED\n' in h.talk(), h.out)


FOREIGN = {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
NEXT_DAYS = '\n\nNew versions are not installed on the day'
QUESTION, END_OF_IT = 'Where else to install it and enable updates?\n  -1) Back (or Esc)\n', 'Type the number of each program to install it into.\n'


def with_programs(*more, copies=((AGENTS, V1),), ago=5, home=None):
    """A home with Claude Code, Antigravity and whatever else is named; the skill has two versions, the later one published so many days ago."""
    h, r = home or Home(), two_versions(ago)
    world.catalogue = [('demo', 'maker/skills', 300)]
    for d in ('.claude', '.gemini/config') + more:
        h.path(d).mkdir(parents=True, exist_ok=True)
    for d, files in copies:
        h.put(d, files)
    return h, r


def rows_in(out, *names):
    """What stands beside each row of the last question about programs, by the name."""
    part = out.rpartition(' and enable updates?\n')[2]
    return dict(re.findall(r'(?m)^ +\d+\) (\S+(?: \S+)*)(?:   +(.*))?$', part.partition('> ')[0]))


@scenario
def where_else():
    """The question about programs, for one skill that is not enabled: after its source, before the days."""
    h, r = with_programs('.trae', copies=[(AGENTS, V1), ('.lmstudio/skills', FOREIGN)])
    out = SHOWN['where else to install'] = h.talk('1', '1', '3 2', '2')
    check('the programs that have it are named in the first line, each of the others is a row, and one with something else under the name says so',
          f"\nUpdates of demo will be enabled where it is installed: Universal.\n{QUESTION}   1) Claude Code\n   2) Antigravity\n   3) LM Studio   will replace another skill of this name\n   4) Trae\n   5) Choose all\n   6) Nowhere else\n{END_OF_IT}> 3 2{NEXT_DAYS}" in out, out)
    check('the skill is where it was chosen, the present version at once, and all of it is updated', all(h.has(d, LATER) for d in (AGENTS, '.gemini/config/skills', '.lmstudio/skills')) and len(h.state()['dir']) == 3, (out, h.state()))
    check('and nowhere else', not h.path(CLAUDE).exists() and not h.path('.trae/skills').exists())
    check('what was replaced has been moved away, with the note', h.moved('.lmstudio/skills') == FOREIGN and h.noted('.lmstudio/skills', *FOREIGN), out)
    check('the end names the programs, each with what has been done there, and none that was not chosen', f'\n> 2\n\ndemo (Universal, Antigravity, LM Studio) ENABLED\n{NOW} Installed into: Antigravity. Brought to the latest version: Universal.\nReplaced in LM Studio: another skill of this name or one changed by hand. Now in ' in out
          and 'Left alone' not in out and 'Trae' not in out.split('Done. ')[1].split('This program')[0], out)
    h, r = with_programs(copies=[(AGENTS, V1), ('.lmstudio/skills', FOREIGN)])
    out = h.talk('1', '1', '5', '2')
    check('nowhere else: what is not the skill stays, and nothing is said of it at the end: the person has just seen the row', h.has(AGENTS, LATER) and h.has('.lmstudio/skills', FOREIGN) and not h.path(CLAUDE).exists() and
          f'\n\ndemo (Universal) ENABLED\n{NOW} Brought to the latest version: Universal.{INSTALLED_NOW}' in out and out.count('LM Studio') == 2, out)
    h, r = with_programs(copies=[(AGENTS, V1), ('.lmstudio/skills', FOREIGN)])
    out = h.talk('1', '1', '4', '2')
    check('choose all: every row, the replaced one too', all(h.has(d, LATER) for d in (AGENTS, CLAUDE, '.gemini/config/skills', '.lmstudio/skills')), out)
    h, r = with_programs()
    out = h.talk('1', '1', '1 4', '2')
    check('"nowhere else" beside a program means only: no others', h.has(CLAUDE, LATER) and not h.path('.gemini/config/skills').exists(), out)
    h, r = with_programs()
    out = h.talk('1', '1', '', ESC)
    check('Enter does nothing there', out.count(QUESTION) == 1 and not h.root.exists(), out)

    # While a version waits.
    h, r = with_programs(ago=0)
    out = h.talk('1', '1', '1', '2')
    check('a young version comes at once if a program is chosen, into the folders that had it too', h.has(CLAUDE, LATER) and h.has(AGENTS, LATER) and not h.state()['waiting'], (out, h.state()))
    h, r = with_programs(ago=0)
    asked = []
    world.hook = asked.append
    out = h.talk('1', '1', '4', '2')
    world.hook = None
    check('nowhere else: it waits, and is not even downloaded', h.has(AGENTS, V1) and h.state()['waiting'] and 'A new version waits until' in out and not [a for a in asked if r.head in a and 'raw' in a], (out, asked))
    # Back.
    h, r = with_programs()
    out = h.talk('1', '1', '1', '-1', '-1', '1', '2', '-1', '3', '-1', ESC, ESC, ESC)
    asked = re.findall('Where to update|Where else|How many days|Installed skills', out)
    check('back leads to the question before, everywhere, and leaves nothing', asked == ['Installed skills', 'Where to update', 'Where else', 'How many days', 'Where else', 'Where to update', 'Where else', 'How many days', 'Where else', 'How many days', 'Where else', 'Where to update', 'Installed skills']
          and h.code == 0 and not h.root.exists() and not h.path(CLAUDE).exists(), (asked, out))
    out = h.talk('1', '1', '1', '-1', '4', '2')
    check('what was chosen before going back counts no more', h.has(AGENTS, LATER) and not h.path(CLAUDE).exists(), out)
    h, r = with_programs()
    out = h.talk('1', '1', CTRL_C)
    check('Ctrl+C there leaves nothing', not h.root.exists() and out.restored is True, out)
    out = h.talk('1', '1', '?', ESC)
    check('? explains it', 'Automatic updates belong to the skill, not to a program' in ' '.join(out.split()) and out.count(QUESTION) == 2, out)
    h, r = with_programs(copies=[(d, V1) for d in (AGENTS, CLAUDE, '.gemini/config/skills')])
    out = h.talk('1', '1', '2')
    check('no question if every program has it', 'Where else' not in out and f'\ndemo (Universal, Claude Code, Antigravity) ENABLED\n{NOW}' in out, out)
    # The program's own skill at the end goes into all of them without a question.
    h, r = with_programs()
    own = (HERE / f'skills/{NAME}/SKILL.md').read_text(encoding='utf-8')
    world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes(), f'skills/{NAME}/SKILL.md': own}, id=OWN_ID, age=0)
    out = h.talk('1', '1', '4', '2', '1')
    check('the program\'s own skill goes into all of them, unasked', all(h.has(d, {'SKILL.md': own}, NAME) for d in (AGENTS, CLAUDE, '.gemini/config/skills')) and out.count('Where else') == 1, out)


@scenario
def where_else_and_what_lies_there():
    """What lies in a program under the name of the skill: each kind is a row that says what will be done, or is named with the reason why it is left alone."""
    CHANGED = {**V1, 'SKILL.md': md('demo', 'one', 'two', 'three', 'and mine'), 'same.txt': 'mine too\n'}
    h, r = with_programs(copies=[(AGENTS, V1), (CLAUDE, CHANGED), (CODEX, FOREIGN)])
    h.put('.gemini/config/skills', {'notes.txt': 'n'})
    out = h.talk('1', '1', '1', '2')
    rows = rows_in(out.partition(NEXT_DAYS)[0])
    check('a changed SKILL.md, and another skill in the folder of a program that reads the shared one', rows == {'Claude Code': 'will replace a copy changed by hand', 'Codex': 'will replace another skill of this name', 'Choose all': '', 'Nowhere else': ''}, (rows, out))
    check('a folder without SKILL.md is no row, but named', f'\nUpdates of demo will be enabled where it is installed: Universal.\n~{os.sep}{pathlib.Path(".gemini/config/skills/demo")} is there, but has no SKILL.md: left alone.\nWhere else' in out, out)
    check('the changed one is replaced file by file, as install does it', h.has(CLAUDE, LATER) and h.moved(CLAUDE) == {k: CHANGED[k] for k in ('SKILL.md', 'same.txt')} and h.has(CODEX, FOREIGN), (h.moved(CLAUDE), out))
    out = h.talk('1', '1', '1')
    check('enabled: the other one is a row still, and goes', h.moved(CODEX) == FOREIGN and not h.path(CODEX, 'demo/SKILL.md').exists() and 'Codex reads the universal folder, so the skill has no copy of its own there.' in out, out)

    h, r = with_programs(copies=[(CLAUDE, V1), (CODEX, FOREIGN)])
    out = h.talk('1', '1', '1', '2')
    rows = rows_in(out.partition(NEXT_DAYS)[0])
    check('the shared folder is a row like the others, with its explanation', [*rows] == ['Universal', 'Antigravity', 'Codex', 'Choose all', 'Nowhere else'] and rows['Universal'].startswith('the folder ~') and h.has(AGENTS, LATER) and h.has(CODEX, FOREIGN), (rows, out))
    h, r = with_programs(copies=[(CLAUDE, V1), (AGENTS, FOREIGN)])
    out = h.talk('1', PAGE, '1', '2')   # the search looks for the owner of the shared folder's copy
    check('another skill in the shared folder', rows_in(out.partition(NEXT_DAYS)[0])['Universal'].startswith('will replace another skill of this name; the folder ~') and h.moved(AGENTS) == FOREIGN and h.has(AGENTS, LATER), out)
    h, r = with_programs(copies=[(AGENTS, V1), (CURSOR, V1)])
    out = h.talk('1', '1', '4', '2')
    check('a program that reads the shared folder and has a copy of its own is named too', '\nUpdates of demo will be enabled where it is installed: Universal, Cursor.\n' in out and '(Universal, Cursor)' in out and h.has(CURSOR, LATER), out)
    h, r = with_programs(copies=[(AGENTS, V1), (CLAUDE, FOREIGN)])
    unpushed(h, '.gemini/config/skills')
    out = h.talk('1', '1', '2', '2')
    check('a git folder with changes that are nowhere else is no row, the reason is said', re.search(r'\nUpdates of demo will be enabled where it is installed: Universal\.\n~.\.gemini.config.skills.demo: there are changes in this folder that are not pushed[^\n]*\nWhere else', out)
          and [*rows_in(out.partition(NEXT_DAYS)[0])] == ['Claude Code', 'Choose all', 'Nowhere else'] and h.has(CLAUDE, LATER) and h.path('.gemini/config/skills/demo/.git').exists(), out)
    # One name for two folders is one row. Hermes Agent may read either of its two; the second one of OpenClaw is its former folder.
    first, second, program = ('AppData/Local/hermes/skills', '.hermes/skills', 'Hermes Agent') if WINDOWS else ('.openclaw/skills', '.clawdbot/skills', 'OpenClaw')
    h, r = with_programs(str(pathlib.Path(first).parent), str(pathlib.Path(second).parent))
    out = h.talk('1', '1', '3', '2')
    check('a program with two folders is one row, and gets it where it looks', [*rows_in(out.partition(NEXT_DAYS)[0])][:3] == ['Claude Code', 'Antigravity', program] and h.has(first, LATER) and (h.has(second, LATER) if WINDOWS else not h.path(second).exists()), out)
    h.do('disable', 'demo')
    if WINDOWS:
        wipe(h.path(first))
    else:
        h.path(first).rename(h.path(second))
    out = h.talk('1', '1', ESC)
    check('wherever of the two it lies, the program has it', f'\nUpdates of demo will be enabled where it is installed: Universal, {program}.\n' in out and program not in rows_in(out.partition('> \n')[0]), out)
    if WINDOWS:
        return
    h, r = with_programs()
    h.put('work', V1)
    committed(h.path('work'))
    h.path(CLAUDE).mkdir()
    h.path(CLAUDE, 'demo').symlink_to(h.path('work/demo'))
    out = h.talk('1', '1', '1', '2')
    check('a link to where somebody develops it: the link goes, not what it leads to', '   1) Claude Code   will replace a link to another folder\n' in out and not h.path(CLAUDE, 'demo').is_symlink() and h.has(CLAUDE, LATER) and h.has('work', V1), out)
    h, r = with_programs()
    h.path(CLAUDE).mkdir()
    h.path(CLAUDE, 'demo').symlink_to(h.path('nowhere'))
    out = h.talk('1', '1', '1', '2')
    check('one that leads nowhere is a link, too', '   1) Claude Code   will replace a link to another folder\n' in out and not h.path(CLAUDE, 'demo').is_symlink() and h.has(CLAUDE, LATER), out)
    h.do('disable', 'demo')
    wipe(h.path(CLAUDE, 'demo'))
    h.path(CLAUDE, 'demo').symlink_to(h.path('nowhere'))
    h.do('enable', 'demo')
    check('and the ready command of enable leaves it out', 'but not this skill: Antigravity. Only' in h.out and h.out.count('Claude') == 0, h.out)
    if os.getuid():
        h, r = with_programs()
        h.path('.claude').chmod(0o500)
        out = h.talk('1', '1', '1', '2')
        check('a folder that cannot be written to is no row, the reason is said', re.search(r'installed: Universal\.\n~/\.claude/skills cannot be written to, so demo is not there\.\nWhere else', out) and h.has('.gemini/config/skills', LATER) and h.has(AGENTS, LATER), out)
        h.path('.claude').chmod(0o700)


@scenario
def where_else_for_an_enabled_one():
    h, r = with_programs('.trae')
    h.do('enable', PAGE)
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()
    waits, asked = h.state()['waiting'], []
    world.hook = asked.append
    out = SHOWN['an enabled one into more programs'] = h.talk('1', '1', '1')
    world.hook = None
    check('the first row of its menu leads to it, and it says that updates are enabled', '\n   1) Install into other programs\n   2) Change how long they wait\n   3) Disable automatic updates\n' in out and f'\nUpdates of demo are enabled where it is installed: Universal.\n{QUESTION}   1) Claude Code\n' in out and 'How many days' not in out, out)
    check('the new folder gets what the others have, and what waits goes on waiting', waits and h.has(CLAUDE, LATER | {'new.txt': None}) and h.state()['waiting'] == waits and not [a for a in asked if 'new.txt' in a], (out, asked))
    check('the end: into which it was put, and nothing of what has not changed', '\ndemo (Universal, Claude Code) ENABLED\nDone. Installed into: Claude Code. Automatic updates had been enabled before, from GitHub: maker/skills. A new version waits until ' in out, out)
    out = h.talk('1', '1', '-1', '-1', '-1')
    check('back leads to its menu and changes nothing; "Nowhere else" would do the same, so it is not there', 'Nowhere else' not in out and out.count('\n   1) Install into other programs\n') == 2 and 'Done' not in out and not h.path('.trae/skills').exists(), out)
    h.sleeps()
    out = h.talk('1', '2', '1')
    check('its task was disabled: "will be", and no "Nowhere else" from this menu either', 'Nowhere else' not in out and '\n   1) Enable automatic updates again\n   2) Install into other programs\n' in out and '\nUpdates of demo will be enabled where it is installed: Universal, Claude Code.\n' in out and 'scheduler' not in h.do('status') and '(Universal, Claude Code, Antigravity) ENABLED' in h.out, (out, h.out))
    out = h.talk('1', '1', '1')
    check('once every program has it there is no such row', h.has('.trae/skills', LATER | {'new.txt': None}) and 'Install into other programs' not in h.talk('1'), (out, h.out))
    h.daily(2.1)
    check('and from then on all are updated', all(h.has(d, {'new.txt': 'n'}) for d in (AGENTS, CLAUDE, '.gemini/config/skills', '.trae/skills')), h.state())
    # What nobody could replace is found out only by the question itself.
    h, r = with_programs(copies=[(d, V1) for d in (AGENTS, CLAUDE)])
    unpushed(h, '.gemini/config/skills')
    h.do('enable', 'demo')
    out = h.talk('1', '1')
    check('if there is nothing to choose after all, that is said, with the reason', re.search(r'\nThere is no other program into which it could go\.\nUpdates of demo are enabled where it is installed: Universal, Claude Code\.\n~.\.gemini.config.skills.demo: there are changes', out) and 'Where else' not in out, out)
    # Every copy is a clone, and its version has not come yet.
    h, r, clone, git = clone_on(files={**V1, 'config.json': '{}'})
    h.path('.claude').mkdir()
    r.push(V2)
    h.daily()
    out = h.talk('1', '1', '1')
    check('beside a clone the new folder gets the version that the clone has', h.has(CLAUDE, V1) and h.state()['waiting'] and '(Universal, Claude Code)' in out, (out, h.state()))


@scenario
def where_else_for_several():
    def home(*enabled):
        h, r = with_programs('.trae', copies=[(AGENTS, V1), (CLAUDE, FOREIGN)])
        world.repo('maker/second', {'SKILL.md': md('second', 'x')})
        world.catalogue.append(('second', 'maker/second', 7))
        h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
        for s in enabled:
            h.do('enable', s)
        return h
    SECOND = {'SKILL.md': md('second', 'x')}
    THEM, UNDER = 'Where else to install them and enable updates?\n  -1) Back (or Esc)\n', 'Type the number of each program to install them into.\n'
    h = home()
    out = SHOWN['several into more programs'] = h.talk('3', '1 2', '2')
    check('once for all of them, before the search and the days: how many of them each program has', f'\nEnabling automatic updates: demo, second.\nUpdates will be enabled wherever these skills are installed.\n{THEM}   1) Claude Code   has 1 of 2\n   2) Antigravity\n   3) Trae\n   4) Choose all\n   5) Nowhere else\n{UNDER}> 1 2{NEXT_DAYS}' in out, out)
    check('each goes where nothing of its name lies, and nothing is replaced', h.has('.gemini/config/skills', LATER) and h.has('.gemini/config/skills', SECOND, 'second') and h.has(CLAUDE, SECOND, 'second') and h.has(CLAUDE, FOREIGN), out)
    check('one line at the end says where a skill did not go, and what helps', '\ndemo (Universal, Antigravity) ENABLED\n' in out and '\nDone. Automatic updates are enabled: demo (Universal, Antigravity), second (Universal, Claude Code, Antigravity).\n'
          'Not installed where another one of the name lies already: demo (Claude Code). To replace it there, choose that skill alone.\n' in out and 'Left alone' not in out, out)
    out = h.talk('3', '1', '1')
    check('all enabled: the first row of their menu, no days', '\n   1) Install into other programs\n   2) Change how long new versions wait\n' in out and f'\nUpdates are enabled wherever these skills are installed.\n{THEM}   1) Trae\n   2) Choose all\n' in out and 'How many days' not in out
          and h.has('.trae/skills', LATER) and h.has('.trae/skills', SECOND, 'second') and h.state()['days'] == '2', out)
    check('Claude Code was not chosen this time, so nothing is said of it', 'lies already' not in out, out)
    out = h.talk('3', '1')
    check('nothing is left to choose: no such row', 'Install into other programs' not in out, out)
    h = home('demo')
    out = h.talk('1 2', '1', '3', '2')
    check('one among them is not enabled: after "Enable automatic updates"', f'\n   1) Enable automatic updates\n   2) Disable automatic updates\n> 1\n\nUpdates will be enabled wherever these skills are installed.\n{THEM}' in out and h.has('.trae/skills', LATER) and h.has('.trae/skills', SECOND, 'second'), out)
    h = home()
    out = h.talk('3', '5', '2')
    check('nowhere else', h.state() and h.state('second') and not h.path('.trae/skills').exists() and not h.path(CLAUDE, 'second').exists(), out)
    h = home()
    out = h.talk('3', '3', '-1', '-1', ESC)
    check('back from each of them', [*re.findall('Installed skills|Where else|How many days', out)] == ['Installed skills', 'Where else', 'How many days', 'Where else', 'Installed skills'] and not h.root.exists(), out)
    h = home()
    out = h.talk('3', '2', '-1', '5', '2')
    check('what was chosen before going back counts no more', h.state() and not h.path('.gemini/config/skills').exists(), out)
    if not WINDOWS and os.getuid():
        h = home()
        h.path('.trae').chmod(0o500)
        out = h.talk('3', '3', '2')
        h.path('.trae').chmod(0o700)
        check('the only one chosen cannot be written to: that is the reason given, and no host is blamed', '~/.trae/skills cannot be written to, so demo is not there.' in out and 'did not answer' not in out and '[:' not in out, out)
    # One whose source a person is asked for, and no copy is from there: it can only go where they let it.
    h = home()
    world.catalogue = [('second', 'maker/second', 7)]
    h.put(AGENTS, {'SKILL.md': md('demo', 'mine', 'only')})
    out = SHOWN['one of several that is from elsewhere'] = h.talk('1 2', '2', '2', PAGE, '-1', PAGE, '1')
    check('its own question follows its source', out.count('\nWhere to install demo and enable updates?\n  -1) Back (or Esc)\n   1) Universal     will replace another skill of this name; the folder ~') == 2
          and h.has(AGENTS, LATER) and h.has(CLAUDE, FOREIGN) and not h.path('.gemini/config/skills', 'demo').exists() and h.has('.gemini/config/skills', SECOND, 'second'), out)
    check('and back from it leads to its source', out.count('Where to update demo from?') == 2 and '\nDone. Automatic updates are enabled: second (Universal, Antigravity), demo (Universal).\n' in out and 'lies already' not in out, out)


@scenario
def where_else_after_an_address():
    """The source is known, and its address may be one that no copy is from: nothing gives way where its row was not chosen."""
    def home(copies, ago=5):
        h, r = with_programs(copies=copies, ago=ago)
        world.catalogue = []
        return h
    ALL = 'Where to install demo and enable updates?\n  -1) Back (or Esc)\n   1) Universal   will replace another skill of this name; the folder ~'
    def plain(out):   # the texts of the rows stand in a column
        return re.sub('(?<=Universal) +', '   ', out)
    h = home([(AGENTS, V1), (CLAUDE, FOREIGN)])
    out = h.talk('1', PAGE, '3', '2')
    check('one copy is from the address: what else lies there is a row, as with a source that was proposed', '\nIt fits: GitHub: maker/skills, folder skills/demo\n' in out and '   1) Claude Code   will replace another skill of this name\n' in out and h.has(CLAUDE, LATER) and h.moved(CLAUDE) == FOREIGN, out)
    h = home([(AGENTS, V1), (CLAUDE, FOREIGN)])
    out = h.talk('1', PAGE, '4', '2')
    check('not chosen, it stays', h.has(CLAUDE, FOREIGN) and h.has(AGENTS, LATER) and 'Left alone' not in out, out)
    h = home([(AGENTS, FOREIGN), (CLAUDE, FOREIGN)])
    out = SHOWN['no copy is from the source'] = h.talk('1', PAGE, '', '2', '2')
    check('no copy is from there: all of these places are rows, and there is no "nowhere else"', plain(out).count('\n' + ALL) == 1 and '\n   2) Claude Code   will replace another skill of this name\n   3) Antigravity\n   4) Choose all\nType the number' in out and 'will be enabled where' not in out, out)
    check('only the one that was chosen is replaced', h.has(CLAUDE, LATER) and h.moved(CLAUDE) == FOREIGN and h.has(AGENTS, FOREIGN) and not h.path('.gemini/config/skills').exists()
          and f'\n\ndemo (Claude Code) ENABLED\n{NOW} The latest version is installed.\n' in out and 'Left alone' not in out, out)
    out = h.talk('1', '1', '1', args=())
    check('the other one can be replaced later', '\nUpdates of demo are enabled where it is installed: Claude Code.\nWhere else' in out and h.has(AGENTS, LATER) and h.moved(AGENTS) == FOREIGN, out)
    h = home([(AGENTS, FOREIGN), (CLAUDE, FOREIGN)], ago=0)
    out = h.talk('1', PAGE, '3', '2')
    check('an empty place alone: it gets the present version at once, and nothing else is touched', h.has('.gemini/config/skills', LATER) and h.has(AGENTS, FOREIGN) and h.has(CLAUDE, FOREIGN) and not h.state()['waiting'], (out, h.state()))
    h = home([(AGENTS, FOREIGN), (CLAUDE, FOREIGN)])
    out = h.talk('1', PAGE, '-1', PAGE, '4', '-1', '4', '2')
    check('back leads to its address, and all of them can be chosen', plain(out).count(ALL) == 3 and all(h.has(d, LATER) for d in (AGENTS, CLAUDE, '.gemini/config/skills')), out)
    h = home([(AGENTS, FOREIGN)])
    out = h.talk('1', PAGE)
    check('looked at and left: nothing stays', plain(out).count(ALL) == 1 and not h.root.exists() and h.has(AGENTS, FOREIGN), out)

    # What an installer has written down, though the copy is not like it.
    def recorded(copies, ago=5):
        h = home(copies, ago)
        h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
        return h
    h = recorded([(AGENTS, FOREIGN), (CLAUDE, V1)])
    out = h.talk('1', '4', '2')
    check('a recorded source that another copy is from', '\ndemo will be updated from GitHub: maker/skills\n' in out and '\nUpdates of demo will be enabled where it is installed: Claude Code.\nWhere else' in out and h.has(CLAUDE, LATER) and h.has(AGENTS, FOREIGN), out)
    h = recorded([(AGENTS, FOREIGN)])
    out = h.talk('1', '-1')
    check('one that no copy is from: whoever goes back is asked for another', out.count('\ndemo will be updated from GitHub: maker/skills\n') == 1 and plain(out).count(ALL) == 1 and re.search(r'\nWhere to update demo from\?', out) and out.count('Installed skills found') == 2 and not h.root.exists(), out)
    # No place at all: the shared folder and the only program hold work that is nowhere else.
    h = Home()
    two_versions(5)
    world.catalogue = []
    unpushed(h, AGENTS)
    out = h.talk('1', PAGE)
    check('there is no place for it: that is said, with the reason, and it goes back', re.search(r'\n~.\.agents.skills.demo: there are changes in this folder that are not pushed[^\n]*\nThere is no other program into which it could go\.\n', out) and out.count('Where to update demo from?') == 2 and not h.root.exists(), out)
    out = h.talk(args=('install', PAGE))
    check('install in a terminal says so, too', h.code == 1 and 'There is no other program into which it could go. Nothing was changed.' in ' '.join(out.split()) and 'not pushed' in out and not h.root.exists(), out)
    h.do('install', PAGE)
    check('and without one', h.code == 1 and 'There is no other program into which it could go. Nothing was changed.' in h.out and 'not pushed' in h.out and not h.root.exists(), h.out)


@scenario
def different_skills_under_one_name():
    """The source of every different copy is looked for. If there are two, only a person can say which is meant."""
    ONE, TWO = 'GitHub: maker/skills', 'GitHub: other/tools'
    THEIRS = {'SKILL.md': md('demo', 'of', 'another', 'author'), 'tool.py': '1'}
    NEW, ADDRESS = {**THEIRS, 'tool.py': '2'}, 'https://github.com/other/tools/tree/main/skills/demo'
    WHY = '\nThese are different skills under one name, and only one of them can be updated.\nWhere to update demo from?\n'

    def home(universal, claude, *more):
        h, r = with_programs(copies=[(AGENTS, universal), (CLAUDE, claude), *more])
        world.repo('other/tools', under('skills/demo', THEIRS)).push(under('skills/demo', NEW), ago=6)
        world.catalogue += [('demo', 'other/tools', 90)]
        world.asked.clear()
        return h

    def left(where):
        return f'Left alone: ~{os.sep}{pathlib.Path(where, "demo")}, another skill of this name or one changed by hand.\n'

    def offered(out):   # the rows of the question about the source
        return [(a, b.partition(', 5 stars')[0]) for a, b in re.findall(r'(?m)^ +\d+\) (GitHub: \S+) +(.*)$', out.partition('Or paste')[0])]
    for universal, claude, first, second in (V1, THEIRS, ONE, TWO), (THEIRS, V1, TWO, ONE):
        h = home(universal, claude)
        out = SHOWN[f'different skills under one name, {first} first'] = h.talk('1', ESC)
        many = {ONE: '300 installs', TWO: '90 installs'}
        check(f'two authors, {first} in Universal: both are offered, with the programs that have it, and why there is a choice',
              WHY in out and offered(out) == [(first, f'in Universal, {many[first]}'), (second, f'in Claude Code, {many[second]}')] and 'not certain' not in out and not h.root.exists(), (out, offered(out)))
        check('what the searches by name have said is asked for once', [sum(what in a for a in world.asked) for what in ('skills.sh/api/search?q=demo&', 'repositories?q=demo+in:name', 'projects?search=demo&')] == [1, 1, 1], world.asked)
        out = h.talk('1', '2', '1', '2')
        new = {ONE: LATER, TWO: NEW}
        check('the one in Claude Code is chosen, and Universal counts as if it was not installed there', '\nUpdates of demo will be enabled where it is installed: Claude Code.\nWhere else' in out
              and rows_in(out)['Universal'].startswith('will replace another skill of this name') and h.has(CLAUDE, new[second]) and h.has(AGENTS, new[second]) and h.moved(AGENTS) == universal, out)
        h = home(universal, claude)
        out = h.talk('1', '1', '4', '2')
        check('the one in Universal is, and nothing else: the other one stays', '\nUpdates of demo will be enabled where it is installed: Universal.\nWhere else' in out
              and rows_in(out) == {'Claude Code': 'will replace another skill of this name', 'Antigravity': '', 'Choose all': '', 'Nowhere else': ''} and h.has(AGENTS, new[first]) and h.has(CLAUDE, claude), (out, rows_in(out)))
        h.do('enable', 'demo')
        check('one that is enabled has its source: nothing is refused', h.code == 0 and 'demo (Universal) ENABLED' in h.out and left(CLAUDE) in h.out, h.out)

        h = home(universal, claude)
        h.do('enable', 'demo')
        page = {ONE: PAGE.replace('main', 'HEAD'), TWO: ADDRESS.replace('main', 'HEAD')}
        said = SHOWN[f'enable refuses, {first} first'] = h.out
        check('enable refuses: for each of them the programs, what speaks for it, and the command', h.code == 1 and 'different skills lie under this name, and only one of them can be updated.' in said and 'Nothing was changed.' in said
              and re.search(rf'(?m)^    in Universal, {many[first]}, .*: .*enable {re.escape(page[first])}\W*$', said) and re.search(rf'(?m)^    in Claude Code, {many[second]}, .*: .*enable {re.escape(page[second])}\W*$', said) and not h.root.exists(), said)
        world.repo('maker/other', under('skills/good', {'SKILL.md': md('good', 'x')}))
        world.catalogue += [('good', 'maker/other', 5)]
        h.put(AGENTS, {'SKILL.md': md('good', 'x')}, 'good')
        h.do('enable', '--all')
        check('enable --all leaves it out with the same words, and goes on', h.code == 0 and 'demo: different skills lie under this name' in h.out and re.search(r'(?m)^    in Claude Code, ', h.out)
              and '\nNot enabled, for the reasons above: demo.\n' in h.out and h.state('good') and not h.state(), h.out)
        h.do('disable', '--all')
        out = h.talk('3', '3', '2', '1')
        check('several at once: it is asked about at the end', WHY in out and out.index('How many days') < out.index('Where to update demo') and h.state('good') and h.state()['repo'] == {ONE: 'maker/skills', TWO: 'other/tools'}[first], out)

    # What has no source cannot be updated anyway.
    changed = {**V1, 'SKILL.md': md('demo', 'one', 'two', 'three', 'and mine')}
    for name, universal, claude, there, left_there in ('an own skill in Universal', FOREIGN, V1, CLAUDE, AGENTS), ('a copy changed by hand in Universal', changed, V1, CLAUDE, AGENTS), \
            ('a copy changed by hand in Claude Code', V1, changed, AGENTS, CLAUDE), ('an own skill in Claude Code', V1, FOREIGN, AGENTS, CLAUDE):
        h = home(universal, claude)
        out = h.talk('1', ESC)
        check(f'{name}: only the other one has a source, so there is no such choice', 'different skills' not in out and offered(out) == [(ONE, '300 installs')], (out, offered(out)))
        check('and it is not called new, whichever copy was looked for last', ', since ' in out and ', new' not in out, out)
        h.do('enable', 'demo')
        check('and enable takes it', h.code == 0 and h.has(there, LATER) and h.has(left_there, universal if left_there == AGENTS else claude) and left(left_there) in h.out, h.out)
    h = home(FOREIGN, changed)
    h.do('enable', 'demo')
    check('own ones in both: not found', h.code == 1 and 'not found where it is from' in h.out and 'different' not in h.out and not h.root.exists(), h.out)
    out = h.talk('1', ESC)
    check('and in the dialogue', 'different' not in out and 'Where to update demo from? It was not found.' in out, out)

    h = home(V1, FOREIGN)
    world.repo('maker/skills', under('skills/demo', V1), age=9)
    out = h.talk('1', ESC)
    check('a source of nine days is called new, whichever copy was looked for last', re.search(r', since \d{4}-\w{3}, new', out), out)

    # Two versions of one author, and a third copy of somebody else.
    h = home(V1, LATER)
    h.do('enable', 'demo')
    check('two versions from one source: nobody is asked', h.code == 0 and h.has(AGENTS, LATER) and 'demo (Universal, Claude Code) ENABLED' in h.out, h.out)
    h = home(V1, LATER, ('.gemini/config/skills', THEIRS))
    h.do('enable', 'demo')
    check('with a third from elsewhere: the programs of each are named', h.code == 1 and 'in Universal, Claude Code, 300 installs' in h.out and 'in Antigravity, 90 installs' in h.out, h.out)

    # A source that is not certain, and another one that is.
    h = home(V1, THEIRS)
    world.repo('big/copy', under('skills/demo', V1), stars=5)
    world.catalogue += [('demo', 'big/copy', 100)]
    h.do('enable', 'demo')
    check('a source that is not certain is one all the same: which is meant only a person can say', h.code == 1 and 'different skills lie under this name' in h.out and re.search(r'(?m)^    in Claude Code, .*other/tools', h.out) and not h.root.exists(), h.out)
    # One was written down by an installer.
    h = home(FOREIGN, THEIRS)
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
    out = h.talk('1', ESC)
    check('what was written down and has no copy from there does not count if another one has a source', offered(out) == [(TWO, '90 installs')] and 'different' not in out, out)
    h = home(V1, THEIRS)
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
    out = h.talk('1', ESC)
    check('what was written down, and another one', WHY in out and [a for a, _ in offered(out)] == [ONE, TWO] and offered(out)[0][1] == 'in Universal', (out, offered(out)))

    # No answer is not a no.
    h = home(V1, THEIRS)
    world.instead = lambda asked: (503, b'') if asked.startswith('github.com/other/tools') else None
    h.do('enable', 'demo')
    check('no answer about one of them: enable refuses', h.code == 1 and 'did not answer' in h.out and not h.root.exists(), h.out)
    out = h.talk('1', ESC)
    check('and the dialogue says so, and shows what it has', 'did not answer' in out and [a for a, _ in offered(out)] == [ONE], out)
    world.instead = None

    # From one source to another.
    h = home(V1, THEIRS)
    h.talk('1', '1', '4', '2')
    out = h.talk('3', args=('install', ADDRESS))
    check('install with the question, for one that is updated from elsewhere: it will be, and the former updates end', '\nUntil now demo has been updated from GitHub: maker/skills. It can have one source only:' in out
          and '\nUpdates of demo will be enabled where it is installed: Claude Code.\nWhere else' in out, out)


@scenario
def where_to_install():
    """The same question for `install` in a terminal."""
    h, r = with_programs(copies=[(CLAUDE, FOREIGN)])
    out = SHOWN['install in a terminal'] = h.talk('2 3', args=('install', PAGE))
    part = out.partition('Type the number')[0]
    check('it lies nowhere yet: no first line and no "nowhere else"', part.startswith('\nWhere to install demo and enable updates?\n  -1) Exit (or Esc)\n   1) Universal     the folder ~') and part.endswith('\n   2) Claude Code   will replace another skill of this name\n   3) Antigravity\n   4) Choose all\n'), out)
    check('the command without questions stands below, as before', re.search(r'\nType the number of each program to install it into\.\nThe same without questions:\s[^\n]*install \S+ Universal Antigravity"?\n>', out.replace('\n' + 'curl', ' curl')), out)   # on Windows it ends a quoted string
    check('installed and enabled', h.code == 0 and h.has(CLAUDE, LATER) and h.moved(CLAUDE) == FOREIGN and h.has('.gemini/config/skills', LATER) and not h.path(AGENTS).exists() and f'\ndemo (Claude Code, Antigravity) ENABLED\n{NOW} Installed into: Antigravity. The latest version is installed.\nReplaced in Claude Code: ' in out, out)
    out = h.talk('1', args=('install', PAGE))
    check('it is enabled already', '\nUpdates of demo are enabled where it is installed: Claude Code, Antigravity.\nWhere else to install it and enable updates?\n' in out and h.has(AGENTS, LATER), out)
    wipe(h.path(AGENTS, 'demo'))
    h.path(CLAUDE, 'demo/same.txt').unlink()
    out = h.talk('3', args=('install', PAGE, '--safe-days', '7'))
    check('"Nowhere else" is there, for it leads on: the days that were asked for, and what was missing', '\n   2) Choose all\n   3) Nowhere else\n' in out and h.state()['days'] == '7' and h.has(CLAUDE, LATER) and not h.path(AGENTS, 'demo').exists(), out)
    h.talk('1', args=('install', PAGE))
    h.edit(days='5')
    out = h.talk(args=('install', PAGE))
    check('every program has it: no question', 'Where' not in out and h.code == 0 and h.state()['days'] == '5', out)
    h, r = with_programs(copies=[(d, V1) for d in (AGENTS, CLAUDE, '.gemini/config/skills')])
    h.put(CLAUDE, {**V1, 'same.txt': 'mine\n'})
    out = h.talk(args=('install', PAGE))
    check('nor for one that is not enabled: it goes on as enable would, and an edited file stays', 'Where' not in out and h.has(AGENTS, LATER) and h.has(CLAUDE, {**LATER, 'same.txt': 'mine\n'}) and f'\ndemo (Universal, Claude Code, Antigravity) ENABLED\n{NOW}' in out, out)
    h, r = with_programs(copies=[(AGENTS, V1), (CLAUDE, FOREIGN)])
    out = h.talk('4', args=('install', PAGE))
    check('nowhere else: nothing gives way, and nothing more is said of it', h.has(AGENTS, LATER) and h.has(CLAUDE, FOREIGN) and 'Left alone' not in out, out)
    # Enabled from elsewhere until now.
    def moved_on():
        h, r = with_programs(copies=[(AGENTS, V1), (CLAUDE, V1)])
        world.repo('new/home', under('demo', {'SKILL.md': md('demo', 'from the new home')}))
        h.do('enable', PAGE, '--safe-days', '5')
        return h
    h = moved_on()
    out = SHOWN['install from another source in a terminal'] = h.talk('2', args=('install', 'https://github.com/new/home/tree/main/demo'))
    check('until now it was from elsewhere: that is said before', '\nUntil now demo has been updated from GitHub: maker/skills. It can have one source only: where you do not replace it, it is not updated any more.\nWhere to install demo and enable updates?\n' in out
          and rows_in(out)['Claude Code'] == 'will replace another skill of this name', out)
    check('only where it was chosen the new one comes, and what the person has there stays', h.has(CLAUDE, {'SKILL.md': md('demo', 'from the new home'), 'tool.sh': None}) and h.has(AGENTS, LATER) and h.state()['repo'] == 'new/home' and h.state()['days'] == '5' and len(h.state()['dir']) == 1, (out, h.state()))
    h = moved_on()
    out = h.talk('4', args=('install', 'https://github.com/new/home/tree/main/demo'))
    check('all of them', h.has(CLAUDE, {'SKILL.md': md('demo', 'from the new home'), 'tool.sh': None}) and h.has(AGENTS, {'tool.sh': None}) and len(h.state()['dir']) == 3, out)
    h, r = with_programs('.lmstudio', copies=[(CLAUDE, FOREIGN), ('.lmstudio/skills', {**V1, 'SKILL.md': md('demo', 'one', 'two', 'three', 'and mine')})])
    h.do('install', PAGE)
    check('without a terminal the list has the same notes, and the ready command names none of these', h.code == 1 and '\n  Claude Code   will replace another skill of this name\n  Antigravity\n  LM Studio     will replace a copy changed by hand\n' in h.out
          and re.search(rf'(?m)^For example: .*install {re.escape(PAGE)} Universal Antigravity"?$', h.out) and not h.root.exists(), h.out)
    h.put(AGENTS, V1)
    h.do('install', PAGE)
    check('what has it already is no row there either', '\nWhere' not in h.out and 'Updates of demo will be enabled where it is installed: Universal.\nThese programs have a folder' in h.out and '\n  Universal' not in h.out and re.search(r'(?m)^For example: .* Antigravity"?$', h.out), h.out)
    h.put('.gemini/config/skills', FOREIGN)
    h.do('install', PAGE)
    check('if every place has something, the command has no name', re.search(r'(?m)^For example: .*<programs>.*$', h.out), h.out)
    h, r = with_programs(copies=[(d, V1) for d in (AGENTS, CLAUDE, '.gemini/config/skills')])
    h.do('install', PAGE, '--safe-days', '4')
    check('every program has it: what is left to do is said', h.code == 1 and 'There is no other program into which it could go. Nothing was changed. To enable its automatic updates: ' in h.out and re.search(r'enable \S+ --safe-days 4', h.out) and not h.root.exists(), h.out)
    h.do('enable', PAGE)
    h.do('install', PAGE)
    check('or that nothing is', 'Updates of demo are enabled where it is installed: Universal, Claude Code, Antigravity.' in h.out and h.out.rstrip().endswith('into which it could go. Nothing was changed.'), h.out)
    h, r = with_programs(copies=[(AGENTS, V1)])
    out = h.talk(ESC, args=('install', PAGE))
    check('Esc leaves nothing', h.code == 0 and not h.root.exists() and h.has(AGENTS, V1), out)


@scenario
def enable_tells_where_it_is_not():
    def home():
        h = Home()
        two_versions(5)
        h.put(AGENTS, V1)
        h.put('.lmstudio/skills', V1)
        for d in '.claude', '.gemini/config', '.kode/skills':   # one just made, one of a program, one that some installer has left
            h.path(d).mkdir(parents=True)
        return h
    h = home()
    out = SHOWN['enable, and where it is not'] = h.do('enable', PAGE)
    later = '\nA copy that somebody puts into another program\'s folder is found at the next daily check, and updated from then on.\n'
    command = re.search(r'\nThese have a folder here, but not this skill: Claude Code, Antigravity, Kode\. Only if it is wanted there too: .* install (https://\S+) Claude Code Antigravity Kode\n', out)
    check('enable names the programs that have a folder here and not the skill, with the command', h.code == 0 and command and later in out, out)
    check('it puts the skill nowhere new', out.startswith('demo (Universal, LM Studio) ENABLED\n') and not h.path(CLAUDE).exists() and not h.path('.kode/skills/demo').exists() and not h.path('.gemini/config/skills').exists(), out)
    h.do('install', command[1], 'Claude', 'Code', 'Antigravity', 'Kode')
    check('the command does what it says', h.code == 0 and h.out.startswith('demo (Universal, Claude Code, Antigravity, Kode, LM Studio) ENABLED\nDone. Installed into: Claude Code, Antigravity, Kode. Automatic updates had been enabled before, from GitHub: maker/skills. The latest version is installed.\n'), h.out)
    h.do('enable', 'demo')
    check('nothing of that where all have it', 'These have a folder' not in h.out and later in h.out, h.out)
    h = home()
    h.put(CLAUDE, {'SKILL.md': md('other', 'x')}, 'other')
    world.repo('maker/other', {'SKILL.md': md('other', 'x')})
    world.catalogue = [('demo', 'maker/skills', 300), ('other', 'maker/other', 300)]
    out = SHOWN['enable --all, and where they are not'] = h.do('enable', '--all')
    check('enable --all says both once, at the end, without a command that an agent would run', out.count('have a folder here') == 1 and '\nThese have a folder here, but not all of these skills: Universal, Claude Code, Antigravity, Kode, LM Studio. ' in out
          and ' install https://' not in out and f'{later}{INSTALLED_NOW[1:]}' in out and out.count(later) == 1, out)
    h.put(CLAUDE, V1)
    h.daily()
    check('a copy put there by hand is found at the next daily check', h.do('status').startswith('demo (Universal, Claude Code, LM Studio) ENABLED\n'), h.out)


@scenario
def nobody_asks_an_agent():
    """Agents run commands in a real terminal and would hang at a question. Whatever has no answer here gets Esc, but the sign of a question would be on the screen."""
    def ends(*args, code=0):
        out = h.talk(args=args)
        check(f'in a terminal `{" ".join(args)}` asks nothing and ends', not re.search('(?m)^> ', out) and not out.moved and out.ended and out.code == code, (out.code, out.moved, out))

    h, r = Home(), two_versions(5)
    world.repo('maker/other', under('demo', {'SKILL.md': md('demo', 'other')}))
    world.catalogue = [('demo', 'maker/skills', 300)]
    for d in '.claude', '.lmstudio', '.trae':
        h.path(d).mkdir()
    h.put(AGENTS, V1)
    h.put('.trae/skills', {'SKILL.md': md('demo', 'foreign')})
    h.put(AGENTS, {'SKILL.md': md('own', 'x')}, 'own')
    ends('enable', 'demo')
    ends('enable', 'demo', '--safe-days', '3')
    ends('enable', 'own', code=1)
    ends('enable', 'none-such', code=1)
    ends('enable', PAGE)
    ends('enable', PAGE, '--safe-days', '4')
    ends('enable', 'https://github.com/maker/other/tree/main/demo', code=1)
    ends('enable', '--all')
    ends('enable', '--all', '--safe-days', '3')
    ends('status')
    ends('install', PAGE, 'Claude', 'Code')
    ends('install', PAGE, 'LM', 'Studio', '--safe-days', '3')
    ends('install', PAGE, '--for-all')
    ends('install', PAGE, '--for-all', '--safe-days', '3')
    ends('install', PAGE, 'none-such', code=1)
    ends('run', 'demo')
    ends('disable', code=1)
    ends('disable', 'own', code=1)
    ends('disable', 'demo')
    ends('disable', '--all')
    for words in ['--help'], ['-h'], ['help']:
        ends(*words)
    for words in ['enable'], ['install'], ['--none-such'], ['status', 'x']:
        ends(*words, code=2)
    ends('enable', 'demo')
    ends('uninstall')
    h.do()
    check('without a terminal the start without a command ends by itself', h.code == 1 and 'only in a terminal' in h.out and not h.root.exists(), h.out)
    h.do('install', PAGE)
    check('and so does install without programs', h.code == 1 and 'There is no other program into which it could go. Nothing was changed. To enable' in h.out and not h.root.exists(), h.out)


@scenario
def the_end_says_what_happened():
    """Whatever has been asked for, the answer names all that has changed. So two commands that have done different things never answer alike, and one that has
    done nothing says so."""
    OTHER = 'https://github.com/other/tools/tree/main/skills/demo'
    theirs = {'SKILL.md': md('demo', 'of', 'another', 'author')}
    said = {}
    NOWHERE = 'the program is not installed, so automatic updates are not enabled for any skill. Nothing was changed.'

    def home():
        h, r = with_programs('.lmstudio', copies=[(AGENTS, V1), ('.lmstudio/skills', FOREIGN)])
        world.repo('other/tools', under('skills/demo', theirs), age=50)
        return h

    def answer(what, *args, has=(), nothing=False, code=0):
        """The answer has these sentences, and nobody has had it before."""
        h.do(*args)
        text = re.sub('(?m)^(To see how it goes|These have a folder|A copy that somebody|This program is installed).*\n', '', h.out)
        check(f'{what}: said', h.code == code and all(s in text for s in has) and ('othing was changed' in text or 'are not enabled' in text) == nothing, h.out)
        check(f'{what}: by an answer of its own', nothing or text not in said.values(), (text, [k for k, v in said.items() if v == text]))
        said[what] = text
    h = home()
    for command in ('disable', 'demo'), ('disable', '--all'), ('status',), ('uninstall',):
        answer(f'{" ".join(command)} while the program is not there', *command, has=[NOWHERE], nothing=True, code=1)
    answer('enabled, an old copy', 'enable', 'demo', has=[f'\n{NOW} Brought to the latest version: Universal.\n'])
    answer('once more', 'enable', 'demo', has=[f'\nNothing was changed: {BEFORE} The latest version is installed.\n'], nothing=True)
    answer('another wait', 'enable', 'demo', '--safe-days', '5', has=[f'\nDone. New versions wait 5 days now, until now it was 2. A{BEFORE[1:]}'])
    answer('--all, nothing', 'enable', '--all', has=[f'\n    Nothing was changed: {BEFORE}'], nothing=True)
    answer('--all, another wait', 'enable', '--all', '--safe-days', '2', has=['\n    New versions wait 2 days now, until now it was 5.'])
    answer('one more program', 'install', PAGE, 'claude-code', has=['\nDone. Installed into: Claude Code. A'])
    answer('it has it already', 'install', PAGE, 'claude-code', has=[f'\nNothing was changed: {BEFORE}'], nothing=True)
    answer('another skill gives way', 'install', PAGE, 'lm-studio', has=[f'\nDone. A{BEFORE[1:]}', '\nReplaced in LM Studio: another skill of this name or one changed by hand. Now in '])
    h.path(CLAUDE, 'demo/tool.sh').write_text('')
    answer('a damaged file', 'enable', 'demo', has=['\nDone. The author\'s files were put back where they were missing or changed: Claude Code. A'])
    h.put(CLAUDE, {'tool.sh': 'mine'})
    answer('an edited file, by install', 'install', PAGE, 'claude-code', has=['put back where they were missing or changed: Claude Code.', '\nMoved out of the skill\'s folder in Claude Code: tool.sh. Now in '])
    h.sleeps()
    answer('its task was disabled', 'enable', 'demo', has=['\nDone. Automatic updates are enabled again, from GitHub: maker/skills: their task had been disabled in the system\'s scheduler, or was gone.'])
    answer('another source in one program', 'install', OTHER, 'claude-code', has=['\nDone. It is updated from GitHub: other/tools now, and no more from GitHub: maker/skills. Replaced in Claude Code: the skill from GitHub: maker/skills. ',
           '\nNot updated any more, because a skill can have one source only: the one from GitHub: maker/skills in Universal, LM Studio, which stays as it is.\n', f' install {PAGE.replace("main", "HEAD")} Claude Code\n'])
    answer('and back', 'enable', PAGE, has=['\nDone. It is updated from GitHub: maker/skills now, and no more from GitHub: other/tools. The latest version is installed.\n', ' in Claude Code, which stays as it is.\n'])
    answer('disabled', 'disable', 'demo', has=['Automatic updates of demo are disabled.'])
    answer('disabled again', 'disable', 'demo', nothing=True, code=1)
    answer('all, and there is none', 'disable', '--all', has=['Nothing was changed: automatic updates are not enabled for any skill.\n'], nothing=True)
    answer('enabled, and there is nothing to be brought', 'enable', 'demo', has=[f'\n{NOW} The latest version is installed.\n'])
    h.do('disable', '--all')
    h.put('.gemini/config/skills', FOREIGN)
    answer('from elsewhere and in every program, at once', 'install', OTHER, '--for-all', has=[f'\n{NOW.replace("maker/skills", "other/tools")} ', '\nReplaced in Universal: ', '\nReplaced in LM Studio: ', '\nReplaced in Antigravity: '])
    answer('the program goes', 'uninstall', has=['\nThe program is gone, and with it: its tasks in the system\'s scheduler, '])
    h = home()
    wipe(h.path(AGENTS, 'demo'))
    answer('--all, and no source is found', 'enable', '--all', has=['demo: not found where it is from. ', '\nNot enabled, for the reasons above: demo.\n'], code=1)

    # The dialogue has the same words.
    h = home()
    out = SHOWN['the end'] = h.talk('1', '1', '1', '2', '2')
    check('the dialogue: what was put where, and the program itself', f'\n\ndemo (Universal, Claude Code) ENABLED\n{NOW} Installed into: Claude Code. Brought to the latest version: Universal.{INSTALLED_NOW}' in out, out)
    h.do('enable', 'demo', '--safe-days', '4')
    was = h.out.split('\n')[:2]
    h.do('enable', 'demo', '--safe-days', '2')
    out = h.talk('1', '2', '4')
    check('and what the command says of another wait it says too', '\n'.join(was) in out and '4 days now' in was[1], (was, out))


THEIRS = {'SKILL.md': md('demo', 'of', 'another', 'author'), 'tool.py': '1'}


@scenario
def a_row_says_all_that_is_lost():
    """What is chosen may replace something in the shared folder too, or only take a link away."""
    LINK = 'will replace a link to another folder'
    CHANGED = {'SKILL.md': md('demo', 'one', 'two', 'three', 'and mine')}
    for what, codex, text, said in ('another skill', THEIRS, 'will replace another skill of this name, in Universal too', 'Taken out of Codex: another skill of this name'), \
            ('an edited copy', CHANGED, 'will replace a copy changed by hand, and in Universal another skill of this name', 'Moved out of the skill\'s folder in Codex: SKILL.md'):
        h, r = with_programs(copies=[(CLAUDE, V1), (AGENTS, FOREIGN), (CODEX, codex)])
        out = h.talk('1', PAGE, '3', '2')
        rows = rows_in(out.partition(NEXT_DAYS)[0])
        check(f'{what} in a program that reads the shared folder, where another one lies: the row says both', rows['Codex'] == text and rows['Universal'].startswith('will replace another skill of this name; the folder ~'), (rows, out))
        check('and so it is', h.moved(AGENTS) == FOREIGN and h.has(AGENTS, LATER) and '\nReplaced in Universal: another skill of this name' in out and '\n' + said in out
              and h.moved(CODEX) == ({'SKILL.md': CHANGED['SKILL.md']} if codex is CHANGED else THEIRS), (out, h.moved(CODEX)))
    h, r = with_programs(copies=[(CLAUDE, V1), (AGENTS, FOREIGN), (CODEX, THEIRS)])
    out = h.do('install', PAGE, 'codex')
    check('the command says it as well', h.code == 0 and '\nReplaced in Universal: ' in out and '\nTaken out of Codex: ' in out and h.has(AGENTS, LATER), out)

    # As npx skills puts it: the skill in the shared folder, and links to it.
    h, r = with_programs(copies=[(AGENTS, FOREIGN)])
    link(h.path(CLAUDE, 'demo'), h.path(AGENTS, 'demo'))
    out = h.talk('1', PAGE, '2', '2')
    rows = rows_in(out.partition(NEXT_DAYS)[0])
    check('a link to what lies in the shared folder: only the link goes, and the row says so', rows['Claude Code'] == LINK and h.has(CLAUDE, LATER) and h.has(AGENTS, FOREIGN) and not h.moved(), (rows, out))
    h, r = with_programs(copies=[(AGENTS, CHANGED)])
    link(h.path(CLAUDE, 'demo'), h.path(AGENTS, 'demo'))
    out = h.talk('1', PAGE, '2', '2')
    rows = rows_in(out.partition(NEXT_DAYS)[0])
    check('one to a copy that was changed by hand: that one is replaced', rows['Claude Code'] == 'will replace a copy changed by hand, in Universal too' and h.has(AGENTS, LATER) and h.has(CLAUDE, LATER) and h.path(CLAUDE, 'demo').resolve() == h.path(AGENTS, 'demo').resolve(), (rows, out))
    h, r = with_programs(copies=[(CLAUDE, V1), (AGENTS, FOREIGN)])
    link(h.path(CODEX, 'demo'), h.path(AGENTS, 'demo'))
    out = h.talk('1', PAGE, '3', '2')
    rows = rows_in(out.partition(NEXT_DAYS)[0])
    check('and one of a program that reads the shared folder stays: what it leads to is replaced', rows['Codex'] == 'will replace another skill of this name, in Universal too' and h.has(CODEX, LATER)
          and h.path(CODEX, 'demo').resolve() == h.path(AGENTS, 'demo').resolve() and h.moved() == FOREIGN, (rows, out))
    # The way back names every program that had the skill, by a link too.
    OTHER = 'https://github.com/other/tools/tree/main/skills/demo'
    h, r = with_programs()
    world.repo('other/tools', under('skills/demo', THEIRS), age=50)
    link(h.path(CLAUDE, 'demo'), h.path(AGENTS, 'demo'))
    h.do('enable', PAGE)
    out = h.do('install', OTHER, 'claude-code')
    back = re.search(r'(?m)^To take that back, in its latest version: .* install (\S+) (.*?)"?$', out)
    check('a link was all that went: the way back is for this program', h.code == 0 and back and back[2] == 'Claude Code' and h.has(CLAUDE, THEIRS) and h.has(AGENTS, LATER), out)
    h.do('install', back[1], *back[2].split())
    check('and it does it', h.code == 0 and h.has(CLAUDE, LATER) and h.state()['repo'] == 'maker/skills', h.out)


@scenario
def two_skills_of_a_name_in_one_repository():
    """Another folder of the same repository is another source: every text says which of the two it means."""
    TOOL = {'SKILL.md': md('demo', 'for', 'the', 'plugin')}
    ONE, TWO = 'GitHub: maker/skills, folder skills/demo', 'GitHub: maker/skills, folder plugins/demo'
    ADDRESS = 'https://github.com/maker/skills/tree/main/plugins/demo'
    h, r = Home(), world.repo('maker/skills', {**under('skills/demo', V1), **under('plugins/demo', TOOL)})
    r.push(under('skills/demo', V2), ago=5)
    h.put(AGENTS, V1)
    h.path('.claude').mkdir()
    h.do('enable', PAGE)
    out = h.do('enable', ADDRESS)
    check('enable: no copy is from there', h.code == 1 and f'none of the copies of demo is from {TWO}. Nothing was changed.' in out and f'is the skill from {ONE}, and stays so.' in out and h.state()['path'] == 'skills/demo', out)
    out = h.talk(args=('install', ADDRESS))
    check('the question says from where it is updated until now, and nothing passes for a copy from there', f'\nUntil now demo has been updated from {ONE}. It can have one source only:' in out and 'will be enabled where' not in out
          and rows_in(out)['Universal'].startswith('will replace another skill of this name'), out)
    out = h.do('install', ADDRESS, 'claude-code')
    check('the answer names both', h.code == 0 and f'\nDone. It is updated from {TWO} now, and no more from {ONE}. Installed into: Claude Code.' in out and f'the one from {ONE} in Universal, which stays' in out and h.has(AGENTS, LATER) and h.has(CLAUDE, TOOL), out)
    # The other one came later, beside the first: that is no move of the first.
    for enabled in True, False:
        h, r = with_programs()
        r.push(under('plugins/demo', TOOL), ago=4)
        if enabled:
            h.do('enable', PAGE)
        was = {f: h.path(AGENTS, 'demo', f).read_bytes() for f in ('SKILL.md', 'same.txt')}
        h.do('enable', ADDRESS)
        check(f'one that came into the repository later is another skill too, {"enabled" if enabled else "not enabled"}: enable replaces nothing', h.code == 1 and 'none of the copies of demo is from ' in h.out
              and all(h.path(AGENTS, 'demo', f).read_bytes() == v for f, v in was.items()) and (h.state() or {'path': 'skills/demo'})['path'] == 'skills/demo', h.out)
    # GitHub does not name all the files: the older one is in the list of before, and in that of now it is among those left out.
    h, r = with_programs()
    r.push({**under('plugins/demo', TOOL), **{f'a{i}.txt': 'a' for i in range(9)}}, ago=4)
    r.shown = 8
    h.do('enable', ADDRESS)
    check('it lives on though the list of now does not name it: asked for by itself', h.code == 1 and 'none of the copies of demo is from ' in h.out and h.has(AGENTS, V1), h.out)
    h.do('enable', PAGE)
    h.do('install', ADDRESS, 'claude-code')
    check('and enabled, it is another source', h.code == 0 and h.has(CLAUDE, TOOL) and h.has(AGENTS, LATER) and 'no more from' in h.out, h.out)
    # A second folder that began as a copy of the first has its history.
    h, r = Home(), world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}))
    r.push(under('skills/demo', V1), ago=20)
    r.push(under('plugins/demo', V1), ago=15)
    r.push({**under('skills/demo', V2), **under('plugins/demo', V2)}, ago=5)
    h.put(AGENTS, {'SKILL.md': md('demo', 'an earlier one')})
    h.do('enable', ADDRESS)
    check('a folder that was made as a copy of the other one: a version of before is from there', h.code == 0 and h.has(AGENTS, LATER) and h.state()['path'] == 'plugins/demo', h.out)


@scenario
def moved_since_the_last_check():
    """The author has moved the skill to another folder and changed it, an hour ago, and no check has seen it yet. Neither address may pass the wait, nor count as another source."""
    THERE = 'https://github.com/maker/skills/tree/main/new/demo'
    for what, page in ('the address of before', PAGE), ('the new one', THERE):
        h, r = Home(), world.repo('maker/skills', under('skills/demo', V1), age=50)
        h.path('.claude').mkdir()
        h.put(AGENTS, V1)
        h.do('enable', PAGE)
        r.push({**under('skills/demo', {f: None for f in V1}), **under('new/demo', {f: v for f, v in LATER.items() if v is not None})}, ago=0.04)
        world.asked.clear()
        out = h.talk(args=('install', page))
        check(f'{what}: the question knows it for the same skill', '\nUpdates of demo are enabled where it is installed: Universal.\nWhere else' in out and 'Until now' not in out, out)
        h.do('install', page, 'claude-code')
        early = [a for a in world.asked if a.startswith('raw.') and '/new/demo/' in a and not a.endswith(' HEAD')]   # whether it was there before may be asked
        check('another program gets the version that the others have, and the new one waits', h.code == 0 and h.has(CLAUDE, V1) and h.has(AGENTS, V1) and h.state()['waiting'] and h.state()['days'] == '2' and 'Installed into: Claude Code.' in h.out
              and 'A new version waits until' in h.out and 'no more from' not in h.out, h.out)
        check('nothing of it is downloaded', not early, early)
        h.do('enable', page)
        check('nor does enable take it for another one', h.code == 0 and h.has(AGENTS, V1) and 'no more from' not in h.out and h.state()['waiting'], h.out)
        h.daily(2.1)
        check('after the wait it is there', h.has(CLAUDE, LATER) and h.has(AGENTS, LATER) and h.state()['path'] == 'new/demo', h.state())
    # The author's repository has another name now, and somebody else has taken the former one, with a skill in another folder.
    h, r = with_programs()
    theirs = {'SKILL.md': md('demo', 'something else altogether'), 'their.txt': 'x'}
    h.do('enable', PAGE)
    world.rename(r, 'maker/newname')
    world.repo('maker/skills', under('new/demo', theirs), age=40)
    out = h.talk(args=('install', THERE))
    check('another folder of a stranger who has the name now is another source: the question says so', 'Until now demo has been updated from' in out and rows_in(out)['Universal'].startswith('will replace another skill of this name'), out)
    h.do('install', THERE, 'claude-code')
    check('and what stands at the address is what comes', h.code == 0 and h.has(CLAUDE, theirs) and h.has(AGENTS, LATER) and 'no more from' in h.out, h.out)
    check('no command for the way back, for it would lead to them', 'take that back' not in h.out, h.out)
    # A fork with the author's history: the copy is of a version that it had too.
    for what, files in ('SKILL.md', {'SKILL.md': md('demo', 'of the fork')}), ('only another file', {'more.txt': 'm'}):
        h, r = with_programs(copies=[(AGENTS, LATER)])
        h.do('enable', PAGE)
        f = world.repo('fork/skills', under('skills/demo', {k: v for k, v in LATER.items() if v is not None}), age=40)
        f.push(under('skills/demo', files), ago=0.04)
        h.do('install', 'https://github.com/fork/skills/tree/main/skills/demo', 'claude-code')
        check(f'a copy that gets another version has been brought to it, not mended: {what} differs', h.has(AGENTS, files) and 'Brought to the latest version: Universal.' in h.out and 'put back' not in h.out, h.out)


@scenario
def many_from_one_repository():
    """Is the skill at an address one of those that are enabled from its repository already? That costs one list for all of them, also where GitHub does not name all the files."""
    for shown in None, 4:
        names = [f's{i}' for i in range(1, 7)]
        h, r = Home(), world.repo('maker/skills', {k: v for n in names for k, v in under(f'skills/{n}', {'SKILL.md': md(n, 'one')}).items()}, age=90)
        r.shown, spent = shown, []
        for n in names:
            h.put(AGENTS, {'SKILL.md': md(n, 'one')}, n)
            world.asked.clear()
            h.do('enable', f'https://github.com/maker/skills/tree/main/skills/{n}')
            spent.append((h.code, len(counted()), len(world.asked)))
        check(f'{"files cut short" if shown else "all files named"}: the sixth is not dearer than the second, and hardly than the first', len(set(spent[1:])) == 1 and spent[1][0] == 0 and spent[1][1] <= spent[0][1] + 1, spent)


@scenario
def disabled_by_another_command():
    """A skill that another command is disabling at this moment: nothing was broken off, so nobody says so."""
    h, r = with_programs()
    h.do('enable', PAGE)
    (h.root / 'demo/state').rename(h.root / 'demo/leaving')
    lock = h.root / 'demo/lock'
    if WINDOWS:
        text = f"$f = [IO.File]::Open('{str(lock).replace(chr(39), chr(39) * 2)}', 'OpenOrCreate', 'ReadWrite', 'None'); 'held'; Start-Sleep -Seconds 100"
        p = subprocess.Popen(['powershell', '-NoProfile', '-Command', text], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE)
        p.stdout.readline()
    else:
        p = subprocess.Popen(['sh', '-c', 'sleep 100; :', NAME], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, start_new_session=True)
        lock.symlink_to(str(p.pid))   # as versions up to 0.8.1 wrote it
    h.do('status')
    check('while it is at work', (h.root / 'demo/leaving').is_file() and 'broken off' not in h.out, h.out)
    p.kill() if WINDOWS else os.killpg(p.pid, 9)
    p.wait()
    h.do('status')
    check('once it was killed', not (h.root / 'demo').exists() and 'Automatic updates of demo are disabled: that had been broken off before.' in h.out, h.out)


@scenario
def a_refusal_leaves_it_as_it_was():
    """The scheduler refuses the task of a skill that was enabled before."""
    h, r = with_programs()
    h.do('enable', 'demo')
    was = h.state()
    h.path('no-tasks').write_text('')
    h.sleeps()
    h.do('enable', 'demo', '--safe-days', '9')
    # launchd lets go of the old task before it is asked for the new one; it takes the file again at the next login
    check('its task had been disabled: all stays, and it is said that nothing is updated', h.code == 1 and "the scheduler refused the task. demo stays as it was. Its former task is disabled in the system's scheduler, or gone, so nothing is updated.\n" in h.out
          and h.state() == was and (h.path('Library/LaunchAgents', f'{NAME}.demo.plist').is_file() if MAC else len(h.tasks()) == 1),
          (h.out, was, h.state(), h.tasks()))
    h.path('no-tasks').unlink()
    h.do('enable', 'demo')
    check('later it goes on', h.code == 0 and 'are enabled again' in h.out, h.out)


@scenario
def what_was_broken_off_is_told():
    """An exchange that a killed start had begun is finished by the next one, which says so, and where the former skill is."""
    FINISHED = 'What had been broken off is finished'
    PLACE = '\nReplaced in Claude Code: all that was there. Now in '

    def installed(h):
        with_programs(home=h)
        h.do('install', PAGE, 'claude-code')

    def home():
        h = made_once(installed)
        broken_exchange(h, CLAUDE, FOREIGN, LATER, 'away')
        h.away_from = h.moved(CLAUDE)
        return h
    for what, args, words in ('enable', ('enable', 'demo'), f'\nDone. {FINISHED}. A{BEFORE[1:]}'), ('install', ('install', PAGE, 'claude-code'), f'\nDone. {FINISHED}. A{BEFORE[1:]}'), \
            ('disable', ('disable', 'demo'), 'Automatic updates of demo are disabled. What had been broken off was finished first. The skill itself stays where it is.\n'), \
            ('disable --all', ('disable', '--all'), 'Automatic updates of demo are disabled. What had been broken off was finished first. The skill itself stays where it is.\n'), \
            ('enable --all', ('enable', '--all'), f'\n    {FINISHED}. A{BEFORE[1:]}'):
        h = home()
        h.do(*args)
        check(f'{what}: it is finished, and that is said', h.code == 0 and words in h.out and h.has(CLAUDE, LATER), h.out)
        check('with the place of what gave way', PLACE.strip('\n') in h.out and h.moved(CLAUDE) == FOREIGN, h.out)
        if what == 'enable':
            h.do('enable', 'demo')
            check('once', FINISHED not in h.out and 'Now in' not in h.out and 'Nothing was changed: ' in h.out, h.out)
    h = home()
    out = h.talk('1', '3', args=())
    check('by the dialogue, too', 'What had been broken off was finished first' in out or FINISHED in out, out)
    h = home()
    world.repo('other/things', under('skills/thing', {'SKILL.md': md('thing', 'x')}), age=50)
    h.do('enable', 'https://github.com/other/things/tree/main/skills/thing')
    check('by a command for another skill that is refused: said beside the refusal', h.code == 1 and 'thing is in no folder of a known program' in h.out and f'\n{FINISHED}: demo.{PLACE}' in h.out and h.has(CLAUDE, LATER), h.out)
    h = home()
    out = h.talk(ESC, args=('install', PAGE))
    check('by one whose question is left without an answer, too', h.code == 0 and f'\nNothing was changed.\n{FINISHED}: demo.{PLACE}' in out and h.has(CLAUDE, LATER), out)
    h = home()
    h.put(AGENTS, {'SKILL.md': md('thing', 'x')}, 'thing')
    world.repo('other/things', under('skills/thing', {'SKILL.md': md('thing', 'x')}), age=50)
    h.do('enable', 'https://github.com/other/things/tree/main/skills/thing')
    check('and by one that is done, apart from what is told of its own skill', h.code == 0 and f'\n{FINISHED}: demo.{PLACE}' in h.out and h.out.count(PLACE) == 1 and 'thing (Universal) ENABLED\nDone. Automatic updates are enabled now' in h.out, h.out)
    broken_exchange(h, CLAUDE, FOREIGN, LATER, 'there')
    wipe(h.path(AGENTS, 'thing'))
    h.do('disable', 'thing')
    h.do('enable', 'https://github.com/other/things/tree/main/skills/thing')
    check('nothing there had been changed yet, nor is it now: nothing is said', h.code == 1 and 'thing is in no folder of a known program' in h.out and 'broken off' not in h.out and h.has(CLAUDE, FOREIGN), h.out)
    h.do('enable', 'demo')
    check('the exchange is made by the next command: what gave way is named, and nothing else is said to be finished', h.code == 0 and h.has(CLAUDE, LATER) and 'Now in ' in h.out and f'{FINISHED}:' not in h.out, h.out)
    h = home()
    (h.root / 'demo/state').rename(h.root / 'demo/leaving')
    h.do('status')
    check('a disable that was killed is finished by whatever comes next, status too, and that is said', f'Automatic updates of demo are disabled: that had been broken off before.{PLACE}' in h.out and h.has(CLAUDE, LATER) and not h.tasks(), h.out)
    # An update of files, one of which had been edited: it was moved before the start was killed.
    before = {'SKILL.md': md('demo', 'one'), 'a.txt': 'a 1', 'b.txt': 'b 1'}
    now = {'SKILL.md': md('demo', 'one', 'two'), 'a.txt': 'a 2', 'b.txt': 'b 2'}
    for args in ('enable', 'demo'), ('disable', 'demo'):
        h = set_up(now, AGENTS)
        broken_off(h, AGENTS, before, now, ['a.txt'])
        to = h.away / f'{NAME}-demo-2026-01-02-abcdef/agents-skills-demo'
        to.mkdir(parents=True)
        (to / 'a.txt').write_text('mine')
        h.put(AGENTS, {NOTE: f'What stood in the way.\n2026-01-02 12:00: a.txt\nis now in {to}\n'})
        h.do(*args)
        check(f'{args[0]}: a file that had been moved before is named, with its place', h.code == 0 and FINISHED in h.out.replace('was finished first', 'is finished') and h.tells(AGENTS, 'a.txt') and h.has(AGENTS, now), h.out)
    # Two things done to one skill in one dialogue: what the first has done is not what somebody has broken off.
    h, r = with_programs()
    out = h.talk('1', '1', '4', '2', '2', '1', '2', '3')
    check('nothing was broken off', 'New versions wait 3 days now, until now it was 2.' in out and 'broken off' not in out, out)


@scenario
def enable_all_says_what_it_sees():
    """Those that are enabled already are looked at too: what is missing comes back, and a copy that somebody has put there is taken in."""
    h, r = with_programs()
    world.repo('maker/second', {'SKILL.md': md('zebra', 'x')})
    world.catalogue.append(('zebra', 'maker/second', 7))
    h.put(AGENTS, {'SKILL.md': md('zebra', 'x')}, 'zebra')
    h.do('enable', '--all')
    h.path(AGENTS, 'demo/same.txt').write_text('mine')
    h.do('enable', '--all')
    first, second = h.out.partition('\nzebra ')[::2]
    check('an edited file is named, and only with the skill that it belongs to', 'edited or damaged: same.txt.' in first and 'edited or damaged' not in second and h.out.count('Nothing was changed: ') == 2, h.out)
    h.path(AGENTS, 'demo/tool.sh').unlink()
    h.do('enable', '--all')
    check('a file that is missing comes back', h.has(AGENTS, {'tool.sh': LATER['tool.sh']}) and "    The author's files were put back where they were missing or changed: Universal." in h.out, h.out)
    h.put(CLAUDE, V1)
    h.do('enable', '--all')
    check('an old copy that somebody has put there is brought to the same version', h.has(CLAUDE, LATER) and '\ndemo (Universal, Claude Code) ENABLED\n' in '\n' + h.out, h.out)
    h.put('.gemini/config/skills', LATER)
    h.do('enable', 'demo')
    check('one of the present version is taken in, and that is said', '\nDone. Found there since the last check, and updated from now on: Antigravity. A' in h.out and len(h.state()['dir']) == 3, h.out)
    h.do('enable', 'demo')
    check('once', 'Found there' not in h.out and 'Nothing was changed: ' in h.out, h.out)
    if not WINDOWS:   # which has no such names
        h.put(AGENTS, {'SKILL.md': md('x', 'x')}, 'ta\tb c')
        h.do('enable', '--all')
        check('a folder with a tab in its name: left out, with the reason', '\tb c: left out, its name has characters that are not allowed.\n' in h.out and '[:' not in h.out, h.out)
    # A home folder that is under git itself, as people do for their settings.
    h, r = with_programs()
    committed(h.dir)
    h.do('enable', 'demo')
    h.put(CLAUDE, LATER)
    h.do('status')
    check('the home folder is under git: a copy is a copy all the same', 'demo (Universal, Claude Code) ENABLED' in h.out, h.out)


@scenario
def every_copy_is_looked_at():
    """The first copy is somebody else's, another one is from the address; its folder there has another name, or it has moved since."""
    OTHER = 'https://github.com/maker/skills/tree/main/skills/tool'
    h, r = Home(), two_versions(5, folder='skills/tool')
    h.put(AGENTS, FOREIGN)
    h.put(CLAUDE, V1)
    h.do('enable', OTHER)
    check('enable by the address of a folder with another name', h.code == 0 and h.has(CLAUDE, LATER) and h.has(AGENTS, FOREIGN) and 'demo (Claude Code) ENABLED' in h.out, h.out)
    h, r = Home(), world.repo('maker/skills', {**under('a/demo', {'SKILL.md': md('demo', 'something else')}), **under('b/demo', V1)})
    r.push(under('b/demo', V2), ago=5)
    h.put(AGENTS, FOREIGN)
    h.put(CLAUDE, V1)
    world.catalogue = []
    out = h.talk('1', 'https://github.com/maker/skills', '3', '2')
    check('an address pasted: by the copy that is from there', 'It fits: GitHub: maker/skills, folder b/demo\n' in out and h.has(CLAUDE, LATER) and h.has(AGENTS, FOREIGN), out)


@scenario
def the_wait_in_ready_commands():
    """Whoever has named a wait finds it in the command that is shown to be copied."""
    THREE = re.compile(r'--safe-days 3"?$', re.M)
    OTHER = 'https://github.com/other/tools/tree/main/skills/demo'
    h, r = with_programs(copies=[(AGENTS, V1), (CLAUDE, THEIRS)])
    world.repo('other/tools', under('skills/demo', THEIRS), age=50)
    world.catalogue += [('demo', 'other/tools', 90)]
    h.do('enable', 'demo', '--safe-days', '3')
    check('two sources: with each of them', h.code == 1 and len(THREE.findall(h.out)) == 2, h.out)
    h = Home()
    h.put(AGENTS, FOREIGN)
    two_versions(5)
    world.catalogue = []
    h.do('enable', 'demo', '--safe-days', '3')
    check('no source', h.code == 1 and 'not found' in h.out and len(THREE.findall(h.out)) == 1, h.out)
    h.do('enable', PAGE, '--safe-days', '3')
    check('no copy from there', h.code == 1 and 'install ' in h.out and len(THREE.findall(h.out)) == 1, h.out)
    h.do('enable', 'nothing', '--safe-days', '3')
    check('not installed', h.code == 1 and 'install ' in h.out and len(THREE.findall(h.out)) == 1, h.out)
    h.do('enable', PAGE)
    check('and without a wait there is none', '--safe-days' not in h.out, h.out)


@scenario
def several_and_one_without_a_source():
    """Whoever leaves the question about the source of one of several is told at the end that it is not enabled."""
    def home():
        h, r = with_programs()
        world.catalogue = [('second', 'maker/second', 7)]
        world.repo('maker/second', {'SKILL.md': md('second', 'x')})
        h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
        h.put(AGENTS, {'SKILL.md': md('third', 'own')}, 'third')
        h.put(AGENTS, {'SKILL.md': md('fourth', 'own')}, 'fourth')
        return h
    LEFT = 'Not enabled, because no source was chosen: '
    h = home()
    out = h.talk('1 2 3 4', '4', '2', '1', '1', '1')
    check('skipped', out.count('Skip this skill') == 3 and f'\n{LEFT}demo, fourth, third.\n' in out and 'enabled: second (Universal).' in out, out)
    h = home()
    out = h.talk('1 2 3 4', '4', '2', PAGE, '-1')
    check('left at the second of them: all that were not asked about yet', f'\n{LEFT}fourth, third.\n' in out and h.state() and h.state('second') and not h.state('third'), out)


@scenario
def the_limit_in_the_middle_of_several():
    """GitHub asks to wait while several are enabled. That is said once, of the one that met it; whoever needs no search goes on, and nobody is passed over in silence."""
    def home():   # demo is from GitHub, lab from GitLab; zoo is enabled nowhere yet
        h, r = with_programs()
        world.repo('maker/lab', {'SKILL.md': md('lab', 'x')}, host='gitlab.com')
        world.repo('maker/zoo', {'SKILL.md': md('zoo', 'x')})
        world.catalogue.append(('zoo', 'maker/zoo', 7))
        for n in 'lab', 'zoo':
            h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
        h.do('enable', 'demo')
        h.do('enable', 'https://gitlab.com/maker/lab')
        r.push(under('skills/demo', {'z.txt': 'z'}))
        world.left = 0
        return h
    h = home()
    h.do('enable', '--all', '--safe-days', '4')
    check('the command: who is enabled already and is from elsewhere gets what was asked for', h.code == 1 and h.state('lab')['days'] == '4' and '\nlab (Universal) ENABLED\n' in '\n' + h.out, h.out)
    check('the limit is told once, with what helps, and who is not enabled', h.out.count('asks to wait') == 1 and 'The same command will go on from here.' in h.out and 'Not enabled, for the reasons above: zoo.' in h.out, h.out)
    h = home()
    out = h.talk('1 2', '1', row('Claude Code'))   # of both each asks whether it is the same repository still: that is while it looks at what is there
    check('the dialogue, while it looks at what is there: the same', h.state('lab') and h.has(CLAUDE, {'SKILL.md': md('lab', 'x')}, 'lab') and not h.path(CLAUDE, 'demo').exists()
          and out.count('asks to wait') == 1 and re.search(r'Choose the rest again after \d\d:\d\d', out), out)

    def late():   # where aaa is from nobody knows; the repository of bbb is known only since ccc has been looked for
        h = Home()
        world.repo('maker/many', {**under('odd/bbb', {'SKILL.md': md('bbb', 'x')}), **under('skills/ccc', {'SKILL.md': md('ccc', 'x')})})
        world.catalogue = [('ccc', 'maker/many', 7)]
        for n in 'aaa', 'bbb', 'ccc':
            h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
        world.left = 60
        return h
    for what, go in ('the command', lambda h: h.do('enable', '--all')), ('the dialogue', lambda h: h.talk(row('Choose all'), '2')):
        h = late()
        out = go(h) or h.out
        check(f'{what}: one that is found only when another has been looked for', h.state('bbb') and h.state('ccc') and not h.state('aaa'), out)
        h, many = late(), []

        def refused(a):   # what is asked of that repository for bbb, after it has been asked for ccc
            if 'q=repo:maker/many' in a:
                many.append(a)
                return (403, b'{}', {'x-ratelimit-reset': str(int(world.now()) + 1800), 'x-ratelimit-remaining': '0'}) if len(many) > 1 else None
        world.instead = refused
        out = go(h) or h.out
        world.instead = None
        said = out.partition('> 2\n')[2] or out
        check(f'{what}: the limit comes then: said once, and nothing untrue beside it', h.state('ccc') and not h.state('bbb') and said.count('asks to wait') == 1 and not re.search('(?m)^bbb: not', said), out)
        check(f'{what}: and the one that was not found is named all the same', ('aaa: not found' in said) if what == 'the command' else 'so it was left out: aaa.' in said, out)


# ---- Who is the author, by the host's own log. Each world has the skill under the same name; the copy is at hand under .agents ----
UNLIKE = 'but no version in the history of its main branch has the text of your copy: it was changed by hand, has got another name, or is of another branch.'
YOUNG = 'None of those that have it now has had it for 30 days.'


def world_of(copy=V1):
    h = Home()
    h.put(AGENTS, copy)
    return h


def picks(h, who, what, *more):
    h.do('enable', 'demo')
    got = (h.state() or {}).get('repo')
    check(what, got == who and all(m in h.out for m in more), f'{got} {h.out}')


def author(age=100, name='maker/skills', folder='skills/demo', **more):
    r = world.repo(name, under(folder, V1), age=age, stars=3, **more)
    world.catalogue.append(('demo', name, 3))
    return r


def copies(n, age, version=None, **more):
    for i in range(n):
        c = world.repo(f'thief{i}/skills', {'README.md': 'x', **(under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}) if version else under('skills/demo', V1))}, age=age, stars=90000 + i, **more)
        if version:
            c.push(under('skills/demo', V1), ago=version)
        world.catalogue.append(('demo', c.name, 100000 + i))


@scenario
def the_choice():
    h = world_of(); author(); copies(3, 60)
    picks(h, 'maker/skills', 'three copies with the most installs and stars')
    h = world_of(); author()
    c = world.repo('late/copy', {'README.md': 'x'}, age=200)
    c.push(under('skills/demo', V1), ago=10)
    world.catalogue = [('demo', 'maker/skills', 9), ('demo', c.name, 1)]
    picks(h, 'maker/skills', 'the author has the most installs, and the only other one has it only since lately')
    h = world_of(); author()
    r = world.names['github.com', 'maker/skills']
    r.push(under('skills/demo', V2), ago=50)
    c = world.repo('late/copy', under('skills/demo', V1), age=60)
    world.catalogue = [('demo', r.name, 9), ('demo', c.name, 1)]
    picks(h, 'maker/skills', 'the same with an older version')
    h = world_of(); author(); copies(7, 60)
    picks(h, 'maker/skills', 'seven copies do not push the author out of those who are asked')
    h = world_of()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=300)
    r.push(under('skills/demo', V1), ago=50)
    world.catalogue.append(('demo', r.name, 3))
    copies(2, 250, version=49)
    picks(h, 'maker/skills', 'a copy kept for more than half a year')
    h = world_of(); author(); copies(1, 60)
    world.names['github.com', 'thief0/skills'].push({'x': '1'}, ago=59, dated=3000)
    c = world.repo('forger/skills', {'README.md': 'x'}, age=300, stars=99999)
    c.push(under('skills/demo', V1), ago=40, dated=290)
    world.catalogue.append(('demo', c.name, 10**6))
    picks(h, 'maker/skills', 'one whose commits claim to be older')


@scenario
def the_choice_leaves_it_to_a_person():
    h = world_of()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
    r.push(under('skills/demo', V1), ago=50)
    c = world.repo('contributor/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=60)
    c.push(under('skills/demo', V1), ago=51)
    world.catalogue += [('demo', c.name, 3), ('demo', r.name, 300)]
    picks(h, None, 'a contributor had it a day before the author, in a younger folder: nobody is chosen', 'not certain', 'https://github.com/maker/skills/tree/HEAD/skills/demo', 'https://github.com/contributor/skills/tree/HEAD/skills/demo')
    why = 'GitHub: contributor/skills was the first to publish this version, but GitHub: maker/skills has had the skill the longest.'
    check('the one with more installs stands first, as in the dialogue', h.out.index('/maker/skills/') < h.out.index('/contributor/skills/'), h.out)
    check('and the command says why, and what speaks for each', f'not certain where it is from. {why} These have published this very version' in h.out and re.search(r'(?m)^    300 installs, 5 stars, since \d{4}-\w{3}: .*maker/skills', h.out)
          and re.search(r'(?m)^    3 installs, 5 stars, since \d{4}-\w{3}: .*contributor/skills', h.out), h.out)
    check('and nothing is left', not h.root.exists() or not h.tasks())
    out = h.talk('1', args=('enable', 'demo'), some_unasked=True)
    check('the command says the same in a terminal, and asks nothing', h.code == 1 and h.out.count(' enable https://github.com/') == 2 and '   1) ' not in out and '\nNothing was changed.\n' in out and not h.state(), out)
    out = h.talk('1')
    check('the dialogue says so too', 'not certain' in out and why in out and '1) GitHub: maker/skills' in out and '2) GitHub: contributor/skills' in out, out)
    h = world_of(); author(age=20)
    picks(h, None, 'a source younger than 30 days: nobody', 'not certain', f'{YOUNG} This one has published this very version; look whether it is the author\'s:', ', new: ')
    out = h.talk('1')
    check('the dialogue shows it as new', ', new' in out, out)
    h = world_of(); author(age=200); copies(2, 20)
    picks(h, 'maker/skills', 'young ones beside an old one')


@scenario
def the_choice_and_forks():
    h = world_of()
    r = author(name='real/author')
    world.catalogue.clear()
    f = world.repo('fan/fork', under('skills/demo', V1), age=60, parent=r)
    f.log = [(world.now() - 60 * hosts.DAY, r.head)]
    hosts.git(f.dir, 'fetch', '-q', str(r.dir), 'main:refs/heads/main', '-f')
    copies(1, 50)
    world.catalogue.append(('demo', f.name, 5))
    picks(h, 'real/author', 'the parent of a fork, which no search names')
    h = world_of()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
    r.push(under('skills/demo', V1), ago=50)
    r.push(under('skills/demo', V2), ago=49.6)
    c = world.repo('copy/cat', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=99)
    c.push(under('skills/demo', V1), ago=49.8)
    world.catalogue += [('demo', r.name, 3), ('demo', c.name, 9000)]
    picks(h, 'maker/skills', 'an older version, replaced on the same day')
    h = world_of()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
    r.push(under('skills/demo', V1), ago=50, dated=50)
    r.push(under('skills/demo', V2), ago=49.6, dated=49.2)
    c = world.repo('copy/cat', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=99)
    c.push(under('skills/demo', V1), ago=49.8)
    world.catalogue += [('demo', r.name, 3), ('demo', c.name, 9000)]
    picks(h, 'maker/skills', 'the same, but the log and the dates of the commits do not agree')


@scenario
def the_choice_and_links():
    see = lambda *names: {**V1, 'SKILL.md': V1['SKILL.md'] + 'See ' + ' and '.join(f'https://github.com/{n}' for n in names) + '.\n'}
    linked = see('small/tools', 'no/such')

    def copy(age, name='big/copy'):
        c = world.repo(name, under('demo', linked), age=age, stars=9000)
        world.catalogue.append(('demo', name, 9000))
    for name, what in ('small/tools', 'the first by the log, and the copy links to it'), ('grown/tools', 'the same under the name that it has now'):
        h = world_of(linked)
        r = world.repo('small/tools', under('demo', linked), age=100); copy(60)
        world.rename(r, name)
        out = h.talk('1')
        check(f'{what}: the dialogue has it on top', re.search(rf'1\) GitHub: {name} +.*your copy links to it: the first to publish this version', out), out)
        picks(h, name, what)
    h = world_of(linked)
    r = world.repo('small/tools', under('demo', linked), age=60); copy(300)
    world.rename(r, 'grown/tools')
    world.catalogue.append(('demo', 'grown/tools', 50))
    picks(h, None, 'a search names it under its present name, the skill under the old one: the link counts', 'not certain', 'grown/tools', 'big/copy')
    out = h.talk('1')
    check('the dialogue has it once, with the link', out.count('/tools ') == 1 and re.search(r'GitHub: grown/tools +.*your copy links to it\n', out), out)
    h = world_of(linked)
    world.repo('small/tools', under('demo', linked), age=100); copy(60)
    world.instead = lambda what: (503, b'') if what.startswith('github.com/big/copy.git') else None
    picks(h, 'small/tools', 'one that gives no answer and was made later is no reason to choose nobody')
    h = world_of(linked)
    world.repo('small/tools', under('demo', linked), age=100); copy(300)
    world.instead = lambda what: (503, b'') if what.startswith('github.com/big/copy.git') else None
    picks(h, None, 'the link does not make up for one that gives no answer', 'did not answer')
    world.instead = None
    h = world_of(linked)
    world.repo('small/tools', under('demo', linked), age=40); copy(300)
    why = 'Your copy links to GitHub: small/tools, but GitHub: big/copy was the first to publish this version.'
    picks(h, None, 'the log names another: the name in the link may be a stranger\'s by now, so a person chooses', 'not certain', why, ', your copy links to it: ', 'small/tools', 'big/copy')
    out = h.talk('1')
    check('the dialogue says which one the copy links to', re.search(r'GitHub: small/tools +.*your copy links to it\n', out) and 'not certain' in out and why in out, out)
    for age, folder, newer in (20, 'demo', 0), (1, 'demo', 0), (20, 'x/deep/demo', 0), (20, 'x/deep/demo', 1), (1.5, 'demo', 1):
        h = world_of(linked)
        r = world.repo('small/tools', under(folder, linked), age=age); copy(300)
        if newer:
            r.push(under(folder, {'SKILL.md': linked['SKILL.md'] + 'More.\n'}), ago=age / 2)
        picks(h, None, f'it links to one of {age} days, in {folder}{", with a newer version by now" * newer}: no other takes its place', 'not certain', 'small/tools')
    h = world_of(linked)
    world.repo('small/tools', {'README.md': 'x'}, age=200).push(under('demo', linked), ago=10); copy(300)
    picks(h, None, 'the same if only the repository is older', 'not certain', 'small/tools')
    h = world_of(linked)
    world.repo('small/tools', under('demo', linked), age=20); copy(100, 'small/skills'); copy(60)
    picks(h, 'small/skills', 'another repository of the same owner')
    both = see('other/tools', 'small/tools')
    h = world_of(both)
    world.repo('small/tools', under('demo', both), age=100)
    world.repo('other/tools', under('demo', both), age=60)
    picks(h, 'small/tools', 'of two that it links to, the first by the log')
    forked = see('fan/fork')
    for name in 'fan/fork', 'fan/renamed':
        h = world_of(forked)
        r = world.repo('real/author', under('skills/demo', forked), age=100)
        f = world.repo('fan/fork', under('skills/demo', forked), age=60, parent=r)
        world.rename(f, name)
        picks(h, None, f'it links to a fork, now {name}, and the parent had the skill first', 'not certain', 'real/author', name)
        out = h.talk('1')
        check('the dialogue has both', re.search(rf'GitHub: {name} +.*a fork, your copy links to it\n', out) and 'GitHub: real/author' in out, out)
    h = world_of(forked)
    base = world.repo('base/collection', {'README.md': 'x'}, age=300)
    world.repo('fan/fork', {'README.md': 'x'}, age=100, parent=base).push(under('skills/demo', forked), ago=60)
    base.push(under('skills/demo', forked), ago=40)
    picks(h, 'fan/fork', 'it links to a fork that had the skill before its parent')
    h = world_of(forked)
    r = world.repo('real/author', under('skills/demo', forked), age=100)
    world.repo('fan/fork', under('skills/demo', forked), age=60, parent=r)
    r.push({**under('skills/demo', {k: None for k in forked}), 'README.md': 'x'}, ago=5)
    picks(h, None, 'it links to a fork, and the parent had the skill first and has removed it', 'not certain', 'fan/fork',
          'GitHub: real/author was the first to publish this version, but does not have it any more.')
    there = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://codeberg.org/fan/fork.\n'}
    h = world_of(there)
    base = world.repo('base/collection', {'README.md': 'x'}, age=300, host='codeberg.org')
    world.repo('fan/fork', {'README.md': 'x'}, age=100, host='codeberg.org', parent=base).push(under('skills/demo', there), ago=60)
    world.asked.clear()
    picks(h, 'fan/fork', 'it links to a fork on Codeberg')
    check('its parent is not looked for on GitHub', not any('api.github.com' in a and 'base/collection' in a for a in world.asked) and len(world.asked) < 60, world.asked)


@scenario
def the_choice_moves_and_branches():
    h = world_of()
    r = world.repo('maker/skills', under('old/demo', V1), age=200)
    r.push({**under('old/demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=35)
    world.catalogue.append(('demo', r.name, 3))
    copies(1, 90)
    picks(h, 'maker/skills', 'the folder has moved: it is as old as where it was before')
    h = world_of()
    r = world.repo('maker/skills', under('old/demo', V1), age=200)
    r.push({**under('old/demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=10)
    world.catalogue.append(('demo', r.name, 3))
    copies(1, 90)
    picks(h, 'maker/skills', 'also if it moved less than 30 days ago')
    for folder in 'skills/demo', 'x/deep/demo':
        h = world_of(); author(age=60)
        c = world.repo('thief/skills', {'README.md': 'x'}, age=300, stars=90000)
        c.new_branch(under(folder, V1))
        c.log = [(world.now() - 40 * hosts.DAY, c.head)]
        world.catalogue.append(('demo', c.name, 90000))
        picks(h, 'maker/skills', f'an old repository with a young branch, which answers with its first state; the folder is {folder}')
    h = world_of()
    world.repo('maker/skills', {**under('x/deep/demo', V1), 'x/deep/next/SKILL.md': md('next')}, age=100)
    world.catalogue += [('demo', 'maker/skills', 3), ('next', 'maker/skills', 3)]
    h.put(AGENTS, {'SKILL.md': md('next')}, 'next')
    h.do('enable', '--all')
    check('two skills of a repository with one push, in unusual folders: both are enabled', all(f'{n} (Universal) ENABLED\n    Automatic updates are enabled now, from GitHub: maker/skills. The latest version is installed.\n' in h.out for n in ('demo', 'next')), h.out)
    h = world_of()
    a = world.repo('one/first', under('demo', V1), age=100)
    b = world.repo('one/second', under('demo', V1), age=90)
    world.catalogue += [('demo', a.name, 3), ('demo', b.name, 90)]
    copies(1, 80)
    picks(h, 'one/first', 'two repositories of one owner: the first of them')


@scenario
def the_choice_and_too_many_files():
    """GitHub does not name all the files of a very large repository."""
    h = world_of(); author()
    c = world.repo('huge/pile', {'a.txt': 'a', **under('x/deep/demo', V1)}, age=60, stars=90000)
    c.shown = 1
    world.catalogue.append(('demo', c.name, 9))
    picks(h, None, 'one that cannot be looked through may be the author: a person chooses', 'github.com/maker/skills', 'also be from https://github.com/huge/pile, which has too many files')
    h = world_of(); author()
    world.repo('huge/demo', {'a.txt': 'a', **under('x/deep/demo', V1)}, age=3).shown = 1
    picks(h, 'maker/skills', 'but not one of these days: it could not be chosen anyway')
    h = world_of()
    r = author(folder='.cursor/skills/demo')
    r.shown = 7
    picks(h, 'maker/skills', 'the skill is in the part that is shown')
    for folder in '.openclaw/skills/demo', 'x/deep/demo':
        h = world_of()
        r = world.repo('maker/skills', {**under('skills/demo', {'SKILL.md': md('demo', 'for others')}), **under(folder, V1)}, age=100)
        r.push(under(folder, V2), ago=50)
        world.catalogue.append(('demo', r.name, 3))
        copies(1, 60)
        picks(h, 'maker/skills', f'the author keeps the skill in two folders, each with its own text: {folder}')
        check('and the right one is taken', (h.state() or {}).get('path') == folder, h.state())
    h = world_of()
    for i in range(13):
        c = world.repo(f'some{i}/pile', under('x/deep/demo', V1 if i > 4 else {'SKILL.md': md('demo', 'another')}), age=60 - i)
        world.catalogue.append(('demo', c.name, 1000 - i))
    n = len(world.asked)
    h.do('enable', 'demo')
    lists = {a.split('/')[2] for a in world.asked[n:] if '/git/trees/HEAD?' in a}
    check('none of the first has it: of the others that have it only the first five are looked into', lists == {f'some{i}' for i in range(5, 10)}, lists)
    h = world_of()
    r = author(folder='x/deep/demo')
    r.push({'a.txt': 'a'}, ago=90)
    r.shown = 1
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"demo": {"sourceUrl": "https://github.com/maker/skills.git", "skillPath": "x/deep/demo/SKILL.md"}}}')
    picks(h, 'maker/skills', 'the folder that was written down is looked at by itself')
    h.do('disable', 'demo')
    h.do('enable', 'https://github.com/maker/skills')
    check('an address without a folder: it asks for the folder', h.code and 'too many files' in h.out, h.out)


@scenario
def the_choice_no_answer():
    h = world_of(); author(); copies(2, 60)

    def hook(what):
        if '.minutes.ago' in what and 'thief1' in what:
            world.down.add('raw.githubusercontent.com')
    world.hook = hook
    picks(h, None, 'no answer in the middle: nobody is chosen, and it does not pass for a no', 'did not answer')
    world.hook = None
    world.down.clear()
    h.do('enable', '--all')
    check('later it goes on', (h.state() or {}).get('repo') == 'maker/skills', h.out)
    h = world_of()
    r = author(host='gitlab.com')
    world.catalogue.clear()
    copies(2, 60)
    r.name = 'maker/demo'
    world.names['gitlab.com', 'maker/demo'] = r
    picks(h, 'maker/demo', 'an author on GitLab, by its list of pushes')
    r.stars = 0
    h.do('uninstall')
    picks(h, None, 'if that list tells nothing, a person chooses', 'not certain', "The site's own log does not tell who was the first to publish this version.")
    h = world_of()
    world.repo('big/demo', under('demo', V1), age=60, stars=9000)
    world.repo('small/demo', under('demo', V1), age=100)
    world.instead = lambda what: (503, b'') if what == 'github.com/big/demo.git/git-upload-pack' else None
    picks(h, 'small/demo', 'the one that is asked for the time is silent: the next one tells it')
    world.instead = None
    refuse = lambda what: (429, b'') if what.startswith('gitlab.com/other/demo') else None
    h = world_of(); author(); copies(1, 60)
    world.repo('other/demo', {'README.md': 'x'}, host='gitlab.com', age=100)
    world.instead = refuse
    picks(h, 'maker/skills', 'GitLab refuses after its search has answered: left out, as when it refuses the search')
    h = world_of({**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://gitlab.com/other/demo.\n'})
    world.repo('other/demo', under('skills/demo', {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://gitlab.com/other/demo.\n'}), host='gitlab.com', age=100)
    world.repo('maker/second', under('second', {'SKILL.md': md('second')}), age=100)
    world.catalogue.append(('second', 'maker/second', 3))
    h.put(AGENTS, {'SKILL.md': md('second')}, 'second')
    world.instead = refuse
    h.do('enable', '--all')
    check('not one that SKILL.md links to; and enable --all goes on to the next skill', not h.state() and 'demo: GitLab asks to wait' in h.out and (h.state('second') or {}).get('repo') == 'maker/second', h.out)
    there = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://gitlab.com/group/skills.\n'}
    h = world_of(there)
    world.repo('group/skills', {**under('demo', there), 'next/SKILL.md': md('next')}, host='gitlab.com', age=100)
    world.repo('big/copy', {'next/SKILL.md': md('next')}, age=60)
    world.catalogue.append(('next', 'big/copy', 9000))
    h.put(AGENTS, {'SKILL.md': md('next')}, 'next')
    world.instead = lambda what: (429, b'') if what.startswith('gitlab.com/group/skills.git') and what.endswith('fetch') and h.state() else None
    h.do('enable', '--all')
    check('nor one that is known to have the file, from the search for another skill', h.state() and not h.state('next') and 'next: GitLab asks to wait' in h.out, h.out)
    h = world_of({'SKILL.md': md('demo', 'of my own')})
    world.repo('other/demo', {'README.md': 'x'}, host='gitlab.com', age=100)
    world.repo('some/demo', {'README.md': 'x'}, age=100)
    world.instead = refuse
    out = h.talk('1')
    check('what was left out does not pass for a refusal of GitHub', h.code == 0 and 'asks to wait' not in out and 'It was not found' in out, out)
    h = world_of({'SKILL.md': md('demo', 'of my own')})
    world.repo('some/demo', {'README.md': 'x'}, age=100)
    world.instead = lambda what: (429, b'') if what.startswith('gitlab.com/api/v4/projects?search') else None
    out = h.talk('1')
    check('nor does the search of GitLab that is refused', h.code == 0 and 'asks to wait' not in out and 'It was not found' in out, out)
    world.instead = None


def refusing(*repos, but=('fetch',), code=429):
    """These repositories say that they have the file, and refuse everything else."""
    return lambda what: (code, b'') if any(what.startswith((f'{r}.git/', f'{r}/')) or r.split('/', 1)[1] in what and '/projects/' in what for r in repos) and not what.endswith(but) else None


@scenario
def the_choice_and_whose_refusal_it_was():
    """A refusal is told of the host that has refused, with the time that it has named, and only if it is the reason."""
    for code, more, says in (429, ({'Retry-After': '1200'},), asks_to_wait('GitHub')), (451, (), 'GitHub did not answer'):
        h = world_of(); author(age=200).push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=50); author(name='vendor/agent')
        world.instead = lambda what: (code, b'no', *more) if 'maker/skills/commits/HEAD/' in what else None
        picks(h, None, f'whoever had it before is asked, and the answer is {code}', says)
    h = world_of(); author()
    world.instead = lambda what: (403, b'Access to this repository has been disabled') if 'maker/skills.git/' in what else None
    picks(h, None, 'the only one that may have it is disabled: that is no refusal', 'not found where it is from. If you know it: ')
    linked = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://codeberg.org/vendor/agent and https://github.com/maker/skills.\n'}
    for github, codeberg in (503, 429), (429, 503):
        h = world_of(linked); h.put(AGENTS, {'SKILL.md': md('second')}, 'second')
        world.repo('maker/second', under('second', {'SKILL.md': md('second')}), age=100); world.catalogue.append(('second', 'maker/second', 3))
        world.repo('maker/skills', under('skills/demo', linked), age=200); world.repo('vendor/agent', under('skills/demo', linked), age=100, host='codeberg.org')
        world.instead = lambda what: (github if 'maker/skills' in what else codeberg, b'no', {'Retry-After': '1200'}) if '.minutes.ago' in what and 'second' not in what else None
        says = asks_to_wait('GitHub') if github == 429 else 'GitHub did not answer'
        picks(h, None, f'GitHub says {github}, Codeberg {codeberg}', says)
        h.do('enable', '--all')
        check('and only a limit of GitHub keeps the others waiting', says in h.out and bool(h.state('second')) == (github == 503), h.out)
    world.instead = None


@scenario
def the_choice_and_silent_candidates():
    lab = 'gitlab.com/other/demo'
    asks = 'GitLab asks to wait'

    def silent(name='other/demo', age=60, host='gitlab.com', copy=V1, **more):
        return world.repo(name, under('demo', copy), host=host, age=age, **more)
    h = world_of(); author(); silent()
    world.instead = refusing(lab)
    picks(h, 'maker/skills', 'a copy on GitLab refuses to be looked into: made after the author had published, it is no reason to choose nobody')
    h = world_of(); author(); copies(2, 50); silent(); silent('third/demo', 45)
    world.instead = refusing(lab, 'gitlab.com/third/demo')
    picks(h, 'maker/skills', 'two of them beside other copies')
    h = world_of(); author(); silent(age=150)
    world.instead = refusing(lab)
    picks(h, None, 'made before: it may be the author', asks)
    check('those that are proved are shown all the same, with their commands', 'This one has published this very version, but not all could be asked' in h.out and 'enable https://github.com/maker/skills/tree/HEAD/skills/demo' in h.out, h.out)
    h = world_of(); author(); copies(2, 50); silent(age=150); silent('third/demo', 45)
    world.instead = refusing(lab, 'gitlab.com/third/demo')
    picks(h, None, 'one before and one after', asks)
    h = world_of()
    r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=300)
    r.push(under('skills/demo', V1), ago=50)
    world.catalogue.append(('demo', r.name, 3))
    silent(age=100)
    world.instead = refusing(lab)
    picks(h, None, 'made after the folder, but before this version', asks)
    linked = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://gitlab.com/other/demo.\n'}
    h = world_of(linked)
    world.repo('maker/skills', under('skills/demo', linked), age=100)
    world.catalogue.append(('demo', 'maker/skills', 3))
    silent(copy=linked)
    world.instead = refusing(lab)
    picks(h, None, 'SKILL.md links to it', asks)
    h = world_of(); silent()
    world.instead = refusing(lab)
    picks(h, None, 'there is nobody else', asks)
    h = world_of()
    for i in range(2):   # two that are equal: the version in one minute
        world.catalogue.append(('demo', world.repo(f'twin{i}/skills', under('skills/demo', V1), age=100).name, 9))
    one, two = world.names.values()   # to the second: a minute may end between them
    two.created, two.log = one.created, [(one.log[0][0], two.head)]
    silent(age=20)
    world.instead = refusing(lab)
    picks(h, None, 'nobody would be chosen anyway: then it may be the author', asks)
    h = world_of()
    world.repo('zed/demo', under('demo', V1), age=100, stars=1)
    for i in range(3):
        silent(f'a{i}/demo', 60 + i)
    world.instead = refusing(*(f'gitlab.com/a{i}/demo' for i in range(3)))
    picks(h, 'zed/demo', 'the author is known to one search only, and the first ones that are asked for the time refuse')
    # A candidate on GitHub, and one that is a fork.
    broken = lambda name: lambda what: (503, b'') if name in what and 'fetch' not in what and '/search/' not in what else None
    h = world_of(); author(); copies(1, 60)
    world.instead = broken('thief0')
    picks(h, 'maker/skills', 'one on GitHub that breaks off')
    base = world.repo('some/base', {'README.md': 'x'}, age=300)
    h = world_of(); author()
    world.catalogue.append(('demo', world.repo('fan/fork', under('demo', V1), age=60, parent=base).name, 9))
    world.instead = broken('fan/fork')
    picks(h, None, 'a fork: its parent may be the author, and is not known', 'GitHub did not answer')
    for what, silent_part in ('its files', lambda what: 'real/collection' in what and ' fetch' not in what), ('all of it', lambda what: 'real/collection' in what):
        h = world_of()
        base = world.repo('real/collection', under('demo', V1), age=100)   # no search names it
        world.catalogue.append(('demo', world.repo('fan/fork', under('demo', V1), age=60, parent=base).name, 9))
        world.instead = lambda a: (503, b'') if silent_part(a) else None
        picks(h, None, f'the parent of a fork gives no answer, {what}: the fork is not taken for the author', 'GitHub did not answer')
    # One that is too young to be chosen even if it answered, though older than this version.
    def lately(copy=V1):
        h = world_of(copy)
        r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
        r.push(under('skills/demo', copy), ago=5)
        world.catalogue.append(('demo', r.name, 3))
        return h
    for age, copy, who, what in ((20, V1, 'maker/skills', 'older than this version, but too young to be chosen itself'), (20, linked, None, 'as young, but SKILL.md links to it'),
                                 (29.9, V1, 'maker/skills', 'some hours short of 30 days'), (30.1, V1, None, 'some hours more than 30 days')):
        h = lately(copy); silent(age=age, copy=copy)
        world.instead = refusing(lab)
        picks(h, who, what, *([] if who else [asks]))
    base = world.repo('some/base', {'README.md': 'x'}, age=300)
    h = lately()
    world.catalogue.append(('demo', world.repo('fan/fork', under('demo', V1), age=20, parent=base).name, 9))
    world.instead = broken('fan/fork')
    picks(h, None, 'a young fork: its parent may be older', 'GitHub did not answer')
    # Its moment is asked for exactly, not to within a day.
    for age, who, what in (61.8, 'maker/skills', 'made some hours after this version'), (62.2, None, 'and some hours before it'):
        h = world_of()
        r = world.repo('maker/skills', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=87)
        r.push(under('skills/demo', V1), ago=62)
        world.catalogue.append(('demo', r.name, 3))
        silent(age=age)
        world.instead = pushes = lambda what: (429, b'') if '/events' in what else None
        picks(h, who, what, *([] if who else [asks]))
    # The log counts back from the moment it is asked, and the search takes its time.
    for minutes, others, what in (5, [], 'a copy that has it since some minutes after a silent one was made'), (25, [40, 80], 'the first of three such copies, whose moment is narrowed down'):
        h = world_of()
        for i, late in enumerate([3, *others]):
            r = world.repo(f'thief{i}/skills', {'README.md': 'x'}, age=90)
            r.push(under('demo', V1), ago=62 - late / 1440)
            world.catalogue.append(('demo', r.name, 3))
        silent(age=62)
        world.instead = pushes
        begun = []

        def slowly(asked):
            if 'minutes.ago' in asked and not begun:
                begun.append(asked)
                world.later(minutes / 1440)
        world.hook = slowly
        picks(h, None, what, asks)
        check(f'that was tried with a search that takes {minutes} minutes', begun)
        world.hook = None
    # The silence comes only when its log is asked for.
    h = world_of(); author(); copies(2, 50); silent()
    world.instead = pushes
    picks(h, 'maker/skills', 'a proved copy on GitLab does not show its list of pushes, and was made after')
    h = world_of(); author(); copies(2, 50); silent(age=150)
    world.instead = pushes
    picks(h, None, 'and one that was made before', asks)
    raw = lambda what: (503, b'') if '/-/raw/' in what else None
    h = world_of(); author(); silent()
    world.instead = raw
    picks(h, 'maker/skills', 'nor its files of that time')
    world.instead = None


@scenario
def the_choice_and_authors_in_forks():
    h = world_of()
    base = world.repo('base/collection', {'README.md': 'x'}, age=300)
    author(age=150, parent=base); copies(2, 60)
    picks(h, 'maker/skills', 'the author publishes in a fork of a repository that never had the skill')
    h = world_of()
    r = world.repo('real/author', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
    r.push(under('skills/demo', V1), ago=50)
    f = world.repo('fan/fork', under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=60, parent=r)
    f.push(under('skills/demo', V1), ago=51)
    world.catalogue += [('demo', r.name, 3), ('demo', f.name, 300)]
    picks(h, 'real/author', 'a contributor had it in a fork before the author took it: a fork gives way to its parent')
    h = world_of()
    r = author()
    f = world.repo('fan/fork', age=60, parent=r)
    f.log = [(world.now() - 60 * hosts.DAY, r.head)]
    hosts.git(f.dir, 'fetch', '-q', str(r.dir), 'main:refs/heads/main', '-f')
    r.push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=5)
    world.catalogue.append(('demo', f.name, 5))
    picks(h, None, 'the author has removed the skill: a fork that still has it does not take its place', 'not certain', 'https://github.com/fan/fork/tree/HEAD/skills/demo', ', a fork: ',
          'GitHub: maker/skills was the first to publish this version, but does not have it any more.')


@scenario
def the_choice_and_the_first_who_has_it_no_more():
    """Who had this version before the one that would be chosen, and has removed the skill, is no answer to who the author is: a person chooses."""
    one, two = 'GitHub: maker/skills', 'GitHub: vendor/agent'
    first = f'{one} was the first to publish this version, but does not have it any more.'

    def gone(age=200, folder='skills/demo', name='maker/skills', ago=50, **more):
        h = world_of()
        r = author(age=age, folder=folder, name=name, **more)
        r.push({**under(folder, {k: None for k in V1}), 'README.md': 'x'}, ago=ago)
        author(age=100, name='vendor/agent')
        return h
    for folder in 'skills/demo', 'tools/of/mine/demo':
        h = gone(folder=folder)
        picks(h, None, f'the first had it in {folder} and has removed it', 'not certain', first, 'This one has published this very version', 'https://github.com/vendor/agent/tree/HEAD/skills/demo')
        check('the first is not offered, for there is nothing to be had', 'https://github.com/maker/skills' not in h.out, h.out)
        out = h.talk('1')
        check('the dialogue says the same', first in out and f'1) {two}' in out and f') {one}' not in out, out)
    h = gone(ago=0.5)
    picks(h, None, 'it has removed it since the days of the wait: it is the first still, but there is nothing to be had', 'there is no such skill at GitHub: maker/skills, folder skills/demo: its author has removed it')
    h = gone(name='vendor/old')
    picks(h, 'vendor/agent', 'another repository of the same owner had it before')
    h = gone(age=80)
    picks(h, 'vendor/agent', 'one that had it later and has removed it')
    h = world_of()
    for name, age in ('maker/skills', 200), ('vendor/agent', 100):
        author(age=age, name=name)
    world.names['github.com', 'maker/skills'].push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x', 'other/SKILL.md': md('other', 'x')}, ago=150)
    picks(h, None, 'it had removed the skill before the other one came')
    deep = 'tools/of/mine/demo'
    for beside in {'skills/demo/SKILL.md': md('demo', 'quite', 'another')}, {}:   # it is only similar then, or a fork
        h = world_of()
        r = world.repo('maker/skills', {**under(deep, V1), **beside}, age=200, parent=None if beside else world.repo('base/collection', {'README.md': 'x'}, age=300))
        r.push({**under(deep, {k: None for k in V1}), 'README.md': 'x'}, ago=50)
        author(age=100, name='vendor/agent')
        world.catalogue.append(('demo', 'maker/skills', 70))
        picks(h, None, 'the first had it in an unusual folder, and ' + ('has another skill of this name' if beside else 'is a fork'), first)
    h = world_of()
    for i, (name, came) in enumerate([('later0/skills', 60), ('later1/skills', 60), ('later2/skills', 60), ('maker/skills', 190)]):
        r = world.repo(name, {'README.md': 'x'}, age=300)
        r.push(under(f'deep/of/{i}/demo', V1), ago=came)
        r.push(under(f'deep/of/{i}/demo', {k: None for k in V1}), ago=30)
        world.catalogue.append(('demo', name, 100 - i))
    author(age=100, name='vendor/agent')
    picks(h, None, 'more have removed it from unusual folders than are asked', 'not certain where it is from. Many others may have published this version before: they could not all be asked.')
    # Whoever was made later was not before it, and a collection whose fork has it is asked about the time of the winner's version.
    for came, who in (60, 'vendor/agent'), (130, None):
        h = world_of()
        for i in range(4):
            r = world.repo(f'later{i}/skills', under(f'deep/of/{i}/demo', V1), age=came)
            r.push(under(f'deep/of/{i}/demo', {k: None for k in V1}), ago=30)
            world.catalogue.append(('demo', r.name, 100 - i))
        author(age=100, name='vendor/agent')
        picks(h, who, f'four have removed it that are {came} days old, and the one that has it is of 100 days')
    h = gone()
    world.names['github.com', 'vendor/agent'].created = world.now() - 20 * hosts.DAY
    world.names['github.com', 'vendor/agent'].log[0] = (world.now() - 20 * hosts.DAY, world.names['github.com', 'vendor/agent'].log[0][1])
    picks(h, None, 'whoever has it now is too young to be chosen: that it was another one\'s is said first', first)
    h = world_of()
    author(age=20)
    author(age=100, name='vendor/agent').push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=10)
    picks(h, None, 'and one that had it before', f'{two} was the first to publish this version, but does not have it any more.')
    h = world_of()
    r = author(age=200, folder='demo')
    r.push({**under('demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=50)
    author(age=100, name='vendor/agent').push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=20)
    picks(h, 'maker/skills', 'one that had it before the author moved it to another folder, and has removed it')
    h = world_of()
    r = author(age=200, folder='demo')
    r.push({**under('demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=80)
    r.push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=50)
    author(age=100, name='vendor/agent')
    picks(h, None, 'the first had moved it to another folder and then removed it', first)
    h = gone()
    a, b = world.names['github.com', 'maker/skills'], world.names['github.com', 'vendor/agent']
    a.created, a.log[0] = b.created, (b.log[0][0], a.log[0][1])
    picks(h, None, 'both had it in the same minute', f"{one} has published this version too, but does not have it any more, and the site's own log does not tell who was the first.")
    for folder, silent in ('skills/demo', 'github.com/maker/skills/commits/HEAD/skills/demo/SKILL.md'), ('tools/of/mine/demo', 'github.com/maker/skills/commits/HEAD@{'), ('skills/demo', 'raw.githubusercontent.com/maker/skills/HEAD@{'):
        h = gone(folder=folder)
        world.instead = lambda what: (503, b'') if what.startswith(silent) else None
        picks(h, None, f'no answer to {silent}: that does not pass for a no', 'did not answer')
        world.instead = None
    linked = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://codeberg.org/maker/skills and https://gitlab.com/maker/skills.\n'}
    for host in 'codeberg.org', 'gitlab.com':
        h = world_of(linked)
        r = world.repo('maker/skills', under('skills/demo', linked), age=200, host=host)
        r.push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=50)
        world.repo('vendor/agent', under('skills/demo', linked), age=100)
        world.catalogue.append(('demo', 'vendor/agent', 3))
        picks(h, None, f'the first was on {host}', 'maker/skills was the first to publish this version, but does not have it any more.')


@scenario
def the_choice_and_the_other_files():
    """SKILL.md says who was the first; if another file of the copy is that of somebody else, the copy is from there."""
    mine = {'SKILL.md': V1['SKILL.md'], 'run.py': 'first\n', 'lib/a.py': 'a\n'}
    theirs = {'SKILL.md': V1['SKILL.md'], 'run.py': 'theirs\n', 'lib/a.py': 'a\n', 'extra.py': 'extra\n'}

    def both(copy, later=None, theirs=theirs):
        h = world_of(copy)
        r = world.repo('maker/skills', under('skills/demo', mine), age=400)
        r.push(under('skills/demo', {'run.py': 'second\n'}), ago=300)
        c = world.repo('vendor/agent', under('skills/demo', theirs), age=100)
        if later:
            c.push(under('skills/demo', later), ago=20)
        world.catalogue += [('demo', r.name, 3), ('demo', c.name, 30)]
        return h
    why = r'GitHub: maker/skills was the first to publish this SKILL\.md, but (run|extra)\.py of your copy is that of GitHub: vendor/agent\.'
    for what, copy, later in ('two files are those of another one', theirs, None), ('one is', {**mine, 'run.py': 'theirs\n'}, None), ('one is, that the first has under no name', {**mine, 'extra.py': 'extra\n'}, None), \
            ('they are, as it had them when it had this text', theirs, {'run.py': 'newer\n', 'extra.py': None}), ('they are, beside one of the person\'s own', {**theirs, 'notes.txt': 'mine'}, None):
        h = both(copy, later)
        picks(h, None, what, 'not certain', 'github.com/maker/skills/tree/HEAD/skills/demo', 'github.com/vendor/agent/tree/HEAD/skills/demo')
        check('with the reason', re.search(why, h.out), h.out)
    out = h.talk('1')
    check('the dialogue says it too', re.search(why, out) and '1) GitHub: vendor/agent' in out and '2) GitHub: maker/skills' in out, out)
    out = h.talk('1', '1', '1', '2')
    check('and enables the one that is chosen, whose files they are', h.state() and h.state()['repo'] == 'vendor/agent' and h.has(AGENTS, {**theirs, 'run.py': 'theirs\n', 'notes.txt': 'mine'}) and not h.moved(), (out, h.state(), h.moved()))
    for what, copy in ('as the first has it now', {**mine, 'run.py': 'second\n'}), ('as it had it before', mine), ('with a file of the person\'s own', {**mine, 'notes.txt': 'mine'}), ('with a file that the person has changed', {**mine, 'run.py': 'by hand\n'}), \
            ('with an empty file', {**mine, 'extra.py': ''}):
        h = both(copy)
        picks(h, 'maker/skills', f'the copy is {what}')
    h = both(theirs)
    world.instead = lambda what: (503, b'') if re.match(r'api\.github\.com/repos/vendor/agent/git/trees/', what) else None
    picks(h, None, 'no answer about the files of the other one', 'did not answer')
    world.instead = None
    h = both(theirs)
    world.instead = lambda what: (503, b'') if re.match(r'(api\.)?github\.com/.*maker/skills/commits.*run\.py', what) else None
    picks(h, None, 'nor about those of the first', 'did not answer')
    world.instead = None


    linked = {**theirs, 'SKILL.md': V1['SKILL.md'] + 'See https://codeberg.org/vendor/agent and https://github.com/maker/skills.\n'}
    h = world_of(linked)
    world.repo('maker/skills', under('skills/demo', {**mine, 'SKILL.md': linked['SKILL.md']}), age=400)
    world.repo('vendor/agent', under('skills/demo', linked), age=100, host='codeberg.org').push(under('skills/demo', {'run.py': 'newer\n', 'extra.py': None}), ago=20)
    world.instead = lambda what: (503, b'') if re.match(r'codeberg\.org/api/v1/repos/vendor/agent/git/trees/[0-9a-f]{40}', what) else None
    picks(h, None, 'no answer about the files that it had then: whose host it was is said', 'Codeberg did not answer')
    world.instead = None


@scenario
def a_skill_without_a_text_of_its_own():
    """Every second repository has had such a SKILL.md: it tells nothing."""
    says = 'its SKILL.md has no text of its own, so nobody can tell where it is from'
    for what, text in ('an empty one', ''), ('blanks', ' \n\n\t\r\n'), ('zeros, as a sudden power-off leaves it', '\0' * 300), ('a head with a name and nothing else', '---\nname: demo\n---\n\n'), \
            ('a description without words', '---\nname: demo\ndescription: ""\nlicense:\n---\n'), ('the same in UTF-16', '---\nname: demo\n---\n'.encode('utf-16')):
        h = world_of({'SKILL.md': text, 'same.txt': 'same\n'})
        world.repo('maker/skills', under('skills/demo', {'SKILL.md': text})).push(under('skills/demo', V2), ago=40)
        world.catalogue.append(('demo', 'maker/skills', 300))
        picks(h, None, f'{what}: nobody is looked for', f'{says}. To install it anew: ', ' install <address of its page>', 'Nothing was changed.')
        check('nor is any host asked', not world.asked, world.asked)
        h.do('enable', '--all')
        check('enable --all says so', f'demo: {says}' in h.out and not h.state(), h.out)
        out = h.talk('1', ESC)
        check('the dialogue too', says[1:] in out and not h.state(), out)
        h.do('enable', PAGE)
        check('nor is it a version of the skill of an address', h.code == 1 and not h.state() and 'install' in h.out, h.out)
        h.do('install', PAGE, 'universal')
        check('which install puts in its place', h.code == 0 and h.has(AGENTS, {'SKILL.md': V2['SKILL.md']}), h.out)
    h = world_of({'SKILL.md': '\0' * 300})
    two_versions(5)
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"demo": {"sourceUrl": "https://github.com/maker/skills.git", "skillPath": "skills/demo/SKILL.md"}}}')
    picks(h, None, 'what an installer has written down is said',
          'it was installed from GitHub: maker/skills, but its SKILL.md has no text of its own, so nobody can tell whether it is still from there. To install it anew: ',
          ' install https://github.com/maker/skills/tree/HEAD/skills/demo')
    for age in 40, 300:   # the log can tell whether it was this repository
        h = world_of({'SKILL.md': '\0' * 300}); world.repo('maker/skills', under('skills/demo', V1), age=age)
        h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md',
                                                                                   'installedAt': hosts.iso(world.now() - 200 * hosts.DAY)}}}))
        picks(h, None, f'of a repository that is {age} days old, 200 after it was written down', 'its SKILL.md has no text of its own',
              ' install <address of its page>' if age == 40 else ' install https://github.com/maker/skills/tree/HEAD/skills/demo')
        check('and another one is called so', ('It was installed from GitHub: maker/skills, but the repository of this name did not have it then' in h.out) == (age == 40), h.out)
    # A second copy has a text, and what an installer has written down is of this one.
    h = world_of({'SKILL.md': ''})
    two_versions(5)
    world.catalogue.append(('demo', 'maker/skills', 300))
    h.put(CLAUDE, V1)
    picks(h, 'maker/skills', 'another copy has one: its source is the skill\'s')
    check('and the copy without one is no copy of it', h.has(CLAUDE, LATER) and h.has(AGENTS, {'SKILL.md': ''}) and 'Left alone: ' in h.out, h.out)


@scenario
def what_is_written_down_must_have_been_so():
    """What an installer, gh or git has written down counts only if the repository of this name had the skill at that time, by its host's clock and log."""
    other = lambda name: f'It was installed from {name}, but the repository of this name did not have it then: it is another one, or was made anew.'
    AGO = 50

    def noted(first=AGO, last=None, path='skills/demo/SKILL.md', host='github.com', copy=V1):
        h = world_of(copy)
        at = lambda days: hosts.iso(world.now() - days * hosts.DAY).replace('Z', '.123Z')
        world.catalogue.append(('demo', 'maker/skills', 3))
        h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': {'demo': {
            'source': 'maker/skills', 'sourceUrl': f'https://{host}/maker/skills.git', 'skillPath': path, 'installedAt': at(first), 'updatedAt': at(first if last is None else last)}}}))
        return h

    def believed(h, what, repo='maker/skills', says=()):
        picks(h, repo, what, *says)
        check('and nobody else is looked for', not any('skills.sh' in a for a in world.asked), world.asked)

    def not_believed(h, what, *says, host='GitHub'):
        picks(h, None, what, other(f'{host}: maker/skills'), *says)
        out = h.talk('1', ESC)
        check('the dialogue says so too', other(f'{host}: maker/skills') in out and not h.state(), out)
    for host, name in ('github.com', 'GitHub'), ('gitlab.com', 'GitLab'), ('codeberg.org', 'Codeberg'):
        h = noted(host=host); two_versions(5, host=host)
        believed(h, f'{name}: it had the skill then')
        h = noted(host=host); world.repo('maker/skills', {'README.md': 'x'}, age=100, host=host).push(under('skills/demo', V1), ago=20)
        not_believed(h, f'{name}: it has the skill only since later', host=name)
    h = noted(); world.repo('maker/skills', under('skills/demo', V1), age=20)
    not_believed(h, 'it is younger than what is written down', 'not certain', YOUNG)
    for days in AGO, 5:   # the record has no date: then that of the file
        h = noted(); world.repo('maker/skills', under('skills/demo', V1), age=20)
        f = h.path('.agents/.skill-lock.json'); f.write_text(re.sub(r', "(installed|updated)At": "[^"]*"', '', f.read_text()))
        os.utime(h.path(AGENTS, 'demo/SKILL.md'), (world.now() - days * hosts.DAY,) * 2)
        (not_believed if days == AGO else believed)(h, f'no date is written down, and the file is {days} days old')
    h = noted(); world.repo('maker/skills', under('skills/demo', V1), age=20); author(age=90, name='vendor/agent')
    picks(h, 'vendor/agent', 'then the way is that of a skill of which nothing is written down')
    h = noted(); world.repo('maker/skills', under('skills/demo', V1), age=40)
    not_believed(h, 'nor has it become the author by standing there for 30 days', 'not certain', 'This one has published this very version; look whether it is the author\'s:', 'enable https://github.com/maker/skills/tree/HEAD/skills/demo')
    h = noted(); world.rename(world.repo('maker/skills', under('skills/demo', V1), age=40), 'new/skills'); world.catalogue.append(('demo', 'new/skills', 3))
    picks(h, None, 'nor under the name that it has now', other('GitHub: maker/skills'), 'enable https://github.com/new/skills/tree/HEAD/skills/demo')
    h = noted(AGO + 0.02); world.repo('maker/skills', under('skills/demo', V1), age=AGO)
    believed(h, 'the clock of this computer was half an hour behind')
    h = noted(0.01); world.repo('maker/skills', under('skills/demo', V1), age=90)
    believed(h, 'written down a moment ago')
    h = noted(path='old/demo/SKILL.md')
    r = world.repo('maker/skills', under('old/demo', V1), age=90)
    r.push({**under('old/demo', {k: None for k in V1}), **under('skills/demo', V1)}, ago=40)
    believed(h, 'it stood then in the folder that is written down, and was moved since')
    h = noted(90, 30); world.repo('maker/skills', {'README.md': 'x'}, age=100).push(under('skills/demo', V1), ago=40)
    believed(h, 'the time of the last update counts for the skill, that of the installation for the repository')
    h = noted(); r = world.repo('maker/skills', under('skills/demo', V1), age=300); r.push(under('skills/demo', V1), ago=10, new=True); r.log = r.log[-1:]
    not_believed(h, 'its main branch was made anew since, and the log of before is gone')
    h = noted(copy={**V1, 'SKILL.md': md('demo', 'of', 'another')}); world.repo('maker/skills', under('skills/demo', V1), age=20)
    picks(h, None, 'another one, which never had this text', 'not found where it is from. ' + other('GitHub: maker/skills'))
    for silent in 'raw.githubusercontent.com/maker/skills/HEAD@{', 'api.github.com/repos/maker/skills':
        h = noted(); two_versions(5)
        world.instead = lambda what: (503, b'') if what.startswith(silent) and ('.minutes.ago' in what or what == silent) else None
        picks(h, None, f'no answer to {silent}: that does not pass for a no, nor for a yes', 'did not answer')
        check('and nothing untrue is said', 'did not have it then' not in h.out, h.out)
        world.instead = None

    def by_gh(r, ago=AGO, tree=None, text=V1['SKILL.md']):
        tree = tree or hosts.git(r.dir, 'rev-parse', f'{r.log[0][1]}:skills/demo').decode().strip()
        h.put(AGENTS, {'SKILL.md': text.replace('---\n', '---\nmetadata:\n    github-path: skills/demo\n    github-ref: refs/heads/main\n'
                                                          f'    github-repo: https://github.com/maker/skills\n    github-tree-sha: {tree}\n', 1)})
        os.utime(h.path(AGENTS, 'demo/SKILL.md'), (world.now() - ago * hosts.DAY,) * 2)
    h = world_of(); by_gh(two_versions(5))
    believed(h, 'gh: it had the skill when the file was written')
    h = world_of(); by_gh(world.repo('maker/skills', under('skills/demo', V1), age=20))
    not_believed(h, 'gh: it is younger than the file')
    h = world_of(); by_gh(two_versions(5), tree='1' * 40)
    picks(h, None, 'gh: a version that is not in its history', 'it was installed from GitHub: maker/skills, but it cannot be shown that your copy was ever published there. To put what is published there in its place: ',
          'install https://github.com/maker/skills/tree/HEAD/skills/demo')
    # The person has changed SKILL.md since: then the other files of gh's tell when it was.
    for days in AGO, 5:
        h = world_of(); r = world.repo('maker/skills', under('skills/demo', V1), age=20); by_gh(r, ago=1)
        h.put(AGENTS, {'same.txt': V1['same.txt']}); h.put(AGENTS, {'notes.txt': 'mine'})
        os.utime(h.path(AGENTS, 'demo/same.txt'), (world.now() - days * hosts.DAY,) * 2)
        os.utime(h.path(AGENTS, 'demo/notes.txt'), (world.now() - 300 * hosts.DAY,) * 2)
        (not_believed if days == AGO else believed)(h, f'gh: SKILL.md was changed yesterday, another file is {days} days old, and a file of the person\'s own does not count')

    def cloned(files=V1, age=100):
        h, r = world_of(), world.repo('maker/demo', files, age=age)
        clone = h.path(AGENTS, 'demo'); wipe(clone)
        world.clone(f'{world.web}github.com/maker/demo.git', str(clone), ago=AGO)
        git = lambda *a: subprocess.run(['git', '-C', str(clone), *a], capture_output=True, text=True, check=True).stdout.strip()
        git('remote', 'set-url', 'origin', 'https://github.com/maker/demo.git')
        return h, r, git
    h, r, git = cloned()
    believed(h, 'a clone: it is that of the remote', 'maker/demo')
    h, r, git = cloned()
    git(*ME, 'commit', '-q', '--allow-empty', '-m', 'mine')
    h.put(AGENTS, {'SKILL.md': md('demo', 'mine')})
    git(*ME, 'commit', '-q', '-a', '-m', 'mine too')
    h.do('enable', 'demo')
    check('a clone with another text committed on top is still from there', 'skills.sh' not in str(world.asked) and 'maker/demo' in h.out and 'did not have it then' not in h.out, h.out)
    h, r, git = cloned()
    world.delete(r); world.repo('maker/demo', V1, age=20)
    picks(h, None, 'a clone: the repository of this name is younger', other('GitHub: maker/demo'))
    h, r, git = cloned()
    world.repo('me/demo', V1, age=20)
    git('remote', 'set-url', 'origin', 'git@github.com:me/demo.git')
    believed(h, 'a clone: the person has given it another remote since, and nobody can tell when', 'me/demo')
    h, r, git = cloned()
    r.push({'SKILL.md': md('demo', 'quite', 'another')}, new=True, ago=10)
    believed(h, 'a clone: its history was written anew since, but by the log it had this text when it was cloned', 'maker/demo')
    h, r, git = cloned()
    world.delete(r); world.repo('maker/demo', {'SKILL.md': md('demo', 'quite', 'another')}, age=300)
    picks(h, None, 'a clone: the repository of this name never had this text', f'it was installed from GitHub: maker/demo, {UNLIKE}',
          'To update it from there all the same: ', ' enable https://github.com/maker/demo')
    # A second copy beside it says nothing of where it is from: what the first one says holds for both, whichever is looked at first.
    for how in 'gh', 'a clone':
        for first in AGENTS, CLAUDE:
            if how == 'gh':
                h = world_of(); r = world.repo('maker/skills', under('skills/demo', V1), age=40); by_gh(r)
            else:
                h, r, git = cloned(); world.delete(r); r = world.repo('maker/demo', V1, age=40)
            if first == CLAUDE:
                h.path(CLAUDE).mkdir(parents=True); h.path(AGENTS, 'demo').rename(h.path(CLAUDE, 'demo'))
            h.put(CLAUDE if first == AGENTS else AGENTS, V1)
            r.push({('skills/demo/' if how == 'gh' else '') + 'tool.sh': 'theirs\n'}, ago=3)
            world.catalogue.append(('demo', r.name, 3))
            picks(h, None, f'{how} in {first}, and a copy beside it: the repository of this name is another one', other('GitHub: ' + r.name))
            check('and neither has changed', not h.path(AGENTS, 'demo/tool.sh').exists() and not h.path(CLAUDE, 'demo/tool.sh').exists(), h.out)
    # But if it is true, it says nothing of a copy beside it that has another author.
    h = world_of(); r = world.repo('maker/skills', under('skills/demo', V1), age=90); by_gh(r, ago=20)
    h.path(CLAUDE).mkdir(parents=True); h.path(AGENTS, 'demo').rename(h.path(CLAUDE, 'demo')); h.put(AGENTS, V1)
    r.push({'skills/demo/theirs.txt': 'theirs\n'}, ago=10)
    world.repo('vendor/demo', V1, age=200); world.catalogue.append(('demo', 'vendor/demo', 5))
    picks(h, None, 'gh\'s lines in one copy, and another author of the one before it: a person is asked', 'different skills lie under this name',
          ' enable https://github.com/maker/skills/tree/HEAD/skills/demo', ' enable https://github.com/vendor/demo')
    # A host is silent, so the search ends with the copy that lies first: what the other one has said of a repository is told all the same.
    linked = V1['SKILL.md'] + 'See https://codeberg.org/third/agent.\n'
    h = world_of(); r = world.repo('maker/skills', under('skills/demo', {**V1, 'SKILL.md': linked}), age=40); by_gh(r, text=linked)
    h.path(CLAUDE).mkdir(parents=True); h.path(AGENTS, 'demo').rename(h.path(CLAUDE, 'demo')); h.put(AGENTS, {'SKILL.md': linked})
    world.catalogue.append(('demo', 'maker/skills', 3)); world.repo('third/agent', under('skills/demo', {'SKILL.md': linked}), age=150, host='codeberg.org')
    world.instead = lambda what: (503, b'') if what.startswith('codeberg.org') else None
    picks(h, None, 'a copy without a record lies before the one that has one, and a host is silent', 'Codeberg did not answer',
          other('GitHub: maker/skills') + ' This one has published this very version, but not all could be asked', 'enable https://github.com/maker/skills/tree/HEAD/skills/demo')
    world.instead = None
    # A clone can be updated from its remote alone: nobody else is searched for.
    for name, folder in ('maker/demo', ''), ('vendor/demo', ''), ('vendor/skills', 'skills/demo'):
        h, r, git = cloned()
        world.delete(r); world.repo('maker/demo', V1, age=40)
        if name != 'maker/demo':
            world.repo(name, under(folder, V1), age=100)
        world.catalogue.append(('demo', name, 100))
        picks(h, None, f'a clone: {name} is found by its name', 'not found where it is from. ' + other('GitHub: maker/demo') + ' If you know it: ')
        check('and was not asked', not any('skills.sh' in a for a in world.asked), world.asked)
    for age in 20, 100:   # git has cleared the journal of the clone
        h, r, git = cloned()
        world.delete(r); world.repo('maker/demo', V1, age=age)
        journal = h.path(AGENTS, 'demo/.git/logs/HEAD'); journal.write_text('')
        os.utime(h.path(AGENTS, 'demo/.git/description'), (world.now() - AGO * hosts.DAY,) * 2)
        if age == 20:
            picks(h, None, 'a clone without a journal: the repository of this name is younger', other('GitHub: maker/demo'))
        else:
            believed(h, 'a clone without a journal: the repository of this name is older', 'maker/demo')
    h, r, git = cloned()
    world.delete(r); world.repo('maker/demo', V1, age=20)
    journal = h.path(AGENTS, 'demo/.git/logs/HEAD'); journal.write_text(re.sub('clone: from.*', 'commit (initial): begun here', journal.read_text()))
    believed(h, 'what was begun here and published later is older than its repository', 'maker/demo')
    h, r, git = cloned()
    h.put(AGENTS, {'SKILL.md': '\0' * 200})
    believed(h, 'a clone whose SKILL.md was emptied: git has the text', 'maker/demo')
    h, r, git = cloned()
    h.put(AGENTS, {'SKILL.md': '\0' * 200}); world.delete(r); world.repo('maker/demo', V1, age=20)
    picks(h, None, 'the same, but the repository of this name is another one', 'nobody can tell where it is from. ' + other('GitHub: maker/demo') + ' To install it anew: ')
    h, r, git = cloned({'SKILL.md': ''})
    picks(h, None, 'a clone of a skill without a text', 'its SKILL.md has no text of its own')
    # Where git could not be kept from something that the clone names nothing is asked of it: then what lies there counts.
    for what, age, left, name in ('it has the text of the remote', 100, None, 'maker/demo'), ('the repository of this name is younger', 20, None, None), \
            ('the same, and its .git is elsewhere', 20, None, None), ('the repository of this name has had the skill only since later', 300, None, None), \
            ('its SKILL.md has no text', 100, '\0' * 200, None), ('its text was never there', 100, md('demo', 'mine'), None):
        h, r, git = cloned(); git('config', 'lfs.extension.x.clean', 'cat')
        world.delete(r); r = world.repo('maker/demo', V1 if age < 300 else {'README.md': 'x'}, age=age)
        if age == 300: r.push(V1, ago=20)
        if 'elsewhere' in what: git('init', '-q', '--separate-git-dir', str(h.path('a.git')))
        if left: h.put(AGENTS, {'SKILL.md': left})
        says = 'its own git settings name a program' if name else other('GitHub: maker/demo') if age in (20, 300) else 'its SKILL.md has no text of its own' if '\0' in left else UNLIKE
        picks(h, name, f'a clone of which nothing may be asked: {what}', says)
    h, r, git = cloned({'README.md': 'x'}); r.push(V1, ago=30)
    git('pull', '-q', f'{world.web}github.com/maker/demo.git'); git('config', 'lfs.extension.x.clean', 'cat')
    picks(h, 'maker/demo', 'such a clone is older than the skill, and was pulled since: nobody can tell of what day that is', 'its own git settings name a program')
    h, r, git = cloned(); git('config', 'lfs.extension.x.clean', 'cat'); r.push({'SKILL.md': md('demo', 'quite', 'another')}, new=True, ago=10)
    h.path(AGENTS, 'demo/SKILL.md').write_bytes(V1['SKILL.md'].replace('\n', '\r\n').encode())
    picks(h, 'maker/demo', 'such a clone with the line ends of Windows, and the history was written anew since', 'its own git settings name a program')
    h, r, git = cloned(); git('config', 'remote.origin.url', 'https://x.dev/a\x1b[31m b. All is well')
    h.do('enable', 'demo')
    check('an address from the settings of a clone stays one that somebody else has written', 'it was installed from "https://x.dev/a?[31m b. All is well", which is not on GitHub' in h.out and '\x1b' not in h.out and not h.state(), h.out)
    world.repo('maker/other', {'SKILL.md': md('demo', 'quite', 'another')}, age=50)
    h.do('install', 'https://github.com/maker/other', 'universal')
    check('so it does where another skill is put in its place', 'the skill from "https://x.dev/a?[31m b. All is well"' in h.out and '\x1b' not in h.out and h.state(), h.out)
    h = world_of(); r = world.repo('maker/demo', V1, age=100); r.push({'SKILL.md': md('demo', 'of', 'the', 'branch')}, ago=80, to='dev')
    clone = h.path(AGENTS, 'demo'); wipe(clone)
    world.clone('-b', 'dev', '--single-branch', f'{world.web}github.com/maker/demo.git', str(clone), ago=AGO)
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
    picks(h, None, 'a clone of another branch', f'it was installed from GitHub: maker/demo, {UNLIKE} To update it from there all the same: ')
    h, r, git = cloned()
    world.delete(r)
    picks(h, None, 'a clone: there is no such repository for everybody', 'there is no public repository maker/demo on github.com. Nothing was changed.')


@scenario
def the_choice_and_what_the_log_does_not_tell():
    for dated, who, what in (200, None, 'the author has made the main branch anew, a copy is older than that: a person chooses'), (None, 'thief0/skills', 'the same, but it does not even claim to be older'):
        h = world_of(); copies(1, 100)
        r = world.repo('maker/skills', {'README.md': 'x'}, age=300)
        r.push(under('skills/demo', V1), ago=40, dated=dated, new=True)
        r.log = r.log[-1:]
        world.catalogue.append(('demo', r.name, 3))
        picks(h, who, what)
    h = world_of(); author(age=60)
    c = world.repo('thief/skills', {'README.md': 'x'}, age=300, stars=90000)
    c.push(under('skills/demo', V1), ago=40, new=True)
    c.log, c.mute = c.log[-1:], True
    world.catalogue.append(('demo', c.name, 90000))
    picks(h, None, 'an old repository, and GitHub does not say when its branch was made: a person chooses', 'not certain')
    h = world_of()
    r = author(host='gitlab.com'); r.name = 'maker/demo'; world.names['gitlab.com', 'maker/demo'] = r
    world.catalogue.clear()
    for i in range(310):
        r.log.append((world.now() - 99.5 * hosts.DAY + i, r.head))
    gitlab, world.gitlab = world.gitlab, lambda path, q, un: (lambda a: (200, a[1].replace(b'"ref":"main"', b'"ref":"side"'), {}) if path.endswith('/events') and q['before'] < hosts.iso(world.now() - 45 * hosts.DAY)[:10] else a)(gitlab(path, q, un))
    copies(1, 90)
    picks(h, None, 'on GitLab hundreds of pushes to other branches hide the one to the main branch: a person chooses', 'not certain')
    world.gitlab = gitlab
    linked = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://github.com/maker/skills and https://github.com/other/tools.\n'}
    h = world_of(linked)
    world.repo('maker/skills', under('skills/demo', linked), age=100)
    world.repo('other/tools', under('skills/demo', linked), age=60)
    world.instead = lambda what: (503, b'') if what.startswith('github.com/maker/skills.git') else None
    picks(h, None, 'of two that SKILL.md links to one does not answer: nobody is chosen', 'did not answer')
    world.instead = None
    h = world_of(linked)
    world.repo('maker/skills', {'a.txt': 'a', **under('x/deep/demo', linked)}, age=100).shown = 1
    world.repo('other/tools', under('skills/demo', linked), age=60)
    picks(h, None, 'the same if one has too many files', 'github.com/maker/skills, which has too many files')


@scenario
def the_choice_and_young_texts():
    h = world_of()
    for name in 'maker/skills', 'copy/cat':
        r = world.repo(name, under('skills/demo', {'SKILL.md': md('demo', 'an earlier one')}), age=100)
        r.push(under('skills/demo', V1), ago=3, dated=50)
        r.push(under('skills/demo', V2), ago=0.05)
        world.catalogue.append(('demo', name, 3))
    n = len(world.asked)
    h.do('enable', 'demo')
    ago = [int(m) for a in world.asked[n:] for m in re.findall(r'HEAD@\{(\d+)\.minutes', a)]
    check('the choice reads no text younger than the wait', ago and min(ago) >= 2880 and not [a for a in world.asked[n:] if a.startswith('raw') and '/HEAD/' in a], sorted(ago)[:3])


@scenario
def the_choice_and_very_many_files():
    h = world_of()
    folders = [d.replace('N', 'demo') for d in ('skills/N', 'N', '.claude/skills/N', '.agents/skills/N', '.agent/skills/N', '.openclaw/skills/N', 'skills/engineering/N', 'skills/.curated/N', 'plugins/N/skills/N')]
    at = lambda text: {k: v for d in folders for k, v in under(d, {'SKILL.md': text}).items()}
    r = world.repo('maker/skills', at(md('demo', 'the first')), age=100)
    for i in range(20):
        r.push(at(V1['SKILL.md'] if i == 1 else md('demo', f'change {i}')), ago=90 - i)
    world.catalogue.append(('demo', r.name, 1))   # the last to be read
    for i in range(6):
        c = world.repo(f'cat{i}/skills', age=60 + i, stars=9)
        shutil.rmtree(c.dir, onerror=lambda f, p, _: (os.chmod(p, 0o700), f(p)))
        shutil.copytree(r.dir, c.dir)
        c.files, c.log = dict(r.files), [(world.now() - (60 + i) * hosts.DAY, r.head)]
        world.catalogue.append(('demo', c.name, 9))
    picks(h, 'maker/skills', 'more than a thousand versions are read at once')


@scenario
def a_question_without_an_answer():
    for how in ('enable', 'demo'), ('enable', PAGE), ('install', PAGE, 'Claude', 'Code'):
        for silent in (503, b''), 'half':
            h = world_of(); author()
            h.path('.claude/projects').mkdir(parents=True)
            asked = collections.Counter()

            def at_second(what):   # every question gets its answer only when it is asked again
                asked[what] += 1
                return silent if asked[what] == 1 else None
            world.instead = at_second
            h.do(*how)
            check(f'{" ".join(how[:1])}{" by name" if how[1] == "demo" else ""}: whoever answers only the second time has answered: {silent}', h.code == 0 and h.state() and 'did not answer' not in h.out, h.out)
    h = world_of(); author()
    for answer in (429, b''), (403, b''):
        asked = collections.Counter()
        world.instead = lambda what: asked.update([what]) or answer if what.startswith('github.com/maker/skills.git/git-upload-pack') else None
        h.do('enable', PAGE)
        check(f'a refusal is not answered by the same question again: {answer}', h.code == 1 and asked and max(asked.values()) == 1, asked)
    world.instead = None


def behind_a_proxy():
    """A home where nothing comes directly: the skill was enabled in a terminal that named a proxy. Returns it, the repository and that proxy."""
    script = WORK / 'behind' / SCRIPT.name
    if not script.exists():
        script.parent.mkdir()
        script.write_text(patched(web=hosts.BEHIND).replace('\nSHELL_TIME=20 ', '\nSHELL_TIME=8 '), encoding='utf-8')
    h, r, proxy = Home(), two_versions(None), world.proxy()
    h.put(AGENTS, V1)
    h.do('enable', PAGE, script=script, env={'all_proxy': f'http://{proxy.address}'})
    check('(it is on, by the proxy that the terminal names)', h.code == 0 and h.state() and proxy.through, h.out)
    return h, r, proxy


def noted_proxy(h):
    f = h.root / '.program/proxy'
    return f.read_text() if f.exists() else ''


def running(word):
    return [line for line in subprocess.run(['ps', '-A', '-o', 'args='], capture_output=True, text=True, errors='replace').stdout.splitlines() if word in line]


TRACE = 'echo >> "$HOME/asked"\n'   # in a file that a shell begins with: it was started


def asked(h):
    return h.path('asked').read_text().count('\n') if h.path('asked').exists() else 0


def news(h, r):
    """A version that has waited long enough: does the daily start bring it?"""
    r.push(under('skills/demo', V2), ago=5)
    h.daily()
    return h.has(AGENTS, LATER) and 'up to date' in h.do('status')


# ---- What the hosts answer, and what that is taken for ----
PAGE_OF_A_NETWORK = (200, b'<!DOCTYPE html>\n<html><body>Log in to use this network</body></html>\n', {'Content-Type': 'text/html; charset=utf-8'})
NOTHING_MEANT = (200, b'{}', {'Content-Type': 'application/json; charset=utf-8'})
NO_WORD = 'did not answer', 'asks to wait'


def said_no(out):
    """Words that only a host's "no" would allow."""
    return [w for w in ('there is no folder', 'no such', 'was not found', 'has removed', 'no longer there', 'Invalid JSON') if w in out]


def enabled_at_v1():
    h, r = Home(), two_versions(None)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    return h, r


@scenario
def a_page_in_place_of_an_answer():
    for name, answer, which in ('the login page of a network', PAGE_OF_A_NETWORK, ''), ('an answer that holds nothing of what was asked', NOTHING_MEANT, 'api.github.com/'):
        h, r = enabled_at_v1()
        r.push(under('skills/demo', V2), ago=5)
        world.instead = lambda a: answer if a.startswith(which) else None
        h.daily()
        s = h.state()
        check(f'{name}: the daily start takes it for no answer', h.has(AGENTS, {'SKILL.md': V1['SKILL.md']}) and not s['gone'] and 'did not answer' in s['error'], (h.out, s))
        world.instead = None
        h.daily()
        h.daily(2)
        check(f'{name}: and brings the version when the host answers again', h.has(AGENTS, LATER), (h.out, h.state()))
        for how in ('enable', PAGE), ('install', PAGE, 'Codex'), ('enable', 'demo'):
            h = world_of(); author()
            world.instead = lambda a: answer if a.startswith(which) else None
            h.do(*how)
            check(f'{name}: {how[0]}{" by name" if how[1] == "demo" else ""} says that the host did not answer', h.code == 1 and 'did not answer' in h.out and not said_no(h.out) and not h.state() and h.has(AGENTS, V1), h.out)


@scenario
def any_question_may_get_no_answer():
    """Whatever is not answered, nothing is taken for a "no": neither by install beside a folder of another skill's, nor by enable with an edited copy."""
    kind = lambda a: re.sub(r'\d+', 'N', re.sub(r'[0-9a-f]{40}', 'H', a.split('?')[0]))

    def home(edited):
        h = world_of({**V1, 'same.txt': 'mine'} if edited else V1); author(); copies(2, 60)
        if not edited:
            h.put(CLAUDE, {'SKILL.md': md('demo', 'of my own'), 'mine.txt': 'mine'})
        return h

    for how, edited in (('install', PAGE, 'Claude Code'), False), (('enable', 'demo'), True):
        h = home(edited)
        world.asked.clear()
        h.do(*how)
        check(f'({how[0]}, with every answer)', h.code == 0 and (h.state() or {}).get('repo') == 'maker/skills', h.out)
        kinds = list(dict.fromkeys(kind(a) for a in world.asked))
        for lost in kinds:
            h = home(edited)
            world.instead = lambda a: (503, b'') if kind(a) == lost else None
            h.do(*how)
            done = (h.state() or {}).get('repo')
            untouched = edited or done or h.has(CLAUDE, {'SKILL.md': md('demo', 'of my own'), 'mine.txt': 'mine'})
            check(f'{how[0]} without {lost}: the right source or none, and it is said that a host was silent',
                  done in ('maker/skills', None) and untouched and (done or any(w in h.out for w in NO_WORD)) and not (done is None and said_no(h.out)), h.out)
    world.instead = None


@scenario
def a_skill_that_is_there_after_all():
    h, r = enabled_at_v1()
    r.push({'skills/demo/new.txt': 'n'}, ago=5)
    world.instead = lambda a: (200, b'{"sha":"%s","url":"u","tree":[],"truncated":false}' % r.head.encode(), {'Content-Type': 'application/json; charset=utf-8'}) if '/git/trees/' in a else None
    h.daily()
    check('a list of a folder with nothing in it is no answer', not h.state()['gone'] and 'did not answer' in h.state()['error'], h.state())
    world.instead = lambda a: (404, b'{"message": "Not Found"}', {'Content-Type': 'application/json; charset=utf-8'}) if '/git/trees/' in a else None
    h.daily()
    check('(a host that says for once that the folder is not there is believed)', 'removed' in h.state()['gone'], h.state())
    world.instead = None
    h.daily()
    check('the next day it is looked at again, though nothing was pushed', not h.state()['gone'] and h.has(AGENTS, {'new.txt': 'n'}), (h.out, h.state()))
    r.push({f'skills/demo/{f}': None for f in [*V1, 'new.txt']})
    h.daily()
    check('(removed)', 'removed' in h.state()['gone'], h.state())
    world.instead = lambda a: (503, b'') if a.startswith('raw.githubusercontent.com/maker/') else None
    h.daily()
    check('no answer to the look at a removed skill is said, and the day is not done', 'did not answer' in h.state()['error'], h.state())
    world.instead = None
    world.asked.clear()
    h.daily()
    asked = [a for a in world.asked if NAME not in a]
    check('a removed skill costs no counted question on a day without news', not any(a.startswith('api.github.com') for a in asked) and any(a.endswith('/skills/demo/SKILL.md HEAD') for a in asked), asked)


@scenario
def codeberg_below_the_first_level():
    h, r = Home(), two_versions(None, host='codeberg.org')
    h.put(AGENTS, V1)
    h.do('enable', 'https://codeberg.org/maker/skills/src/branch/main/skills/demo')
    check('a folder below the first level is found', h.code == 0 and h.state(), h.out)
    r.push(under('skills/demo', V2), ago=5)
    h.daily()
    check('and updated', h.has(AGENTS, LATER), (h.out, h.state()))
    r.push({f'skills/demo/{f}': None for f in [*V1, *V2]})
    h.daily()
    check('one that has been removed is said to be removed', 'removed' in h.state()['gone'] and not h.state()['error'], h.state())


@scenario
def a_repository_with_sha_256():
    said = 'GitHub: maker/skills is a SHA-256 repository, and those are not supported'
    for how in ('enable', PAGE), ('install', PAGE, 'Codex'):
        h, r = Home(), two_versions(None)
        h.put(AGENTS, V1)
        r.sha256 = True
        h.do(*how)
        check(f'{how[0]} says so, and nothing of the network', h.code == 1 and said in h.out and 'did not answer' not in h.out and not h.state(), h.out)
    h, r = enabled_at_v1()
    r.sha256 = True
    h.daily()
    check('so does the daily start, of one that has become such', h.state()['error'] == said, h.state())
    # Whether one that the search finds has the skill nobody can tell, so it may be the author's.
    told = lambda name: f'It may also be from https://github.com/{name}, which is a SHA-256 repository, and those are not supported.'
    for name, age, who in ('pile/skills', 60, None), ('pile/skills', 20, 'maker/skills'), ('maker/skills', 100, None):
        h = world_of(); author(); author(age=age if name == 'pile/skills' else 60, name='pile/skills')
        world.names['github.com', name].sha256 = True
        other = 'maker/skills' if name == 'pile/skills' else 'pile/skills'
        picks(h, who, f'{name} is such a one and {age} days old: {"a person chooses" if not who else "it could not be chosen anyway"}',
              *() if who else (f'enable https://github.com/{other}/tree/HEAD/skills/demo', told(name)))
        if not who:
            out = h.talk('1', ESC)
            check('the dialogue says it too', told(name) in out and f'GitHub: {other}' in out and not h.state(), out)
    h = world_of(); author().sha256 = True
    picks(h, None, 'the only one that is found', 'not found where it is from. If you know it: ', told('maker/skills'))
    linked = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://github.com/young/skills.\n'}
    h = world_of(linked); world.repo('maker/skills', under('skills/demo', linked), age=100); world.catalogue.append(('demo', 'maker/skills', 3))
    world.repo('young/skills', under('skills/demo', linked), age=20).sha256 = True
    picks(h, None, 'a young one, but the skill links to it', told('young/skills'))
    # It is said once: of two copies with different texts, and if it is written down as the source, for then the silence is about it.
    h = world_of(linked); h.put(CLAUDE, {**V1, 'SKILL.md': md('demo', 'without a link')}); world.repo('demo/demo', linked, age=100).sha256 = True
    world.repo('young/skills', {'README.md': 'x'}, age=100).sha256 = True; world.catalogue.append(('demo', 'young/skills', 3))
    h.do('enable', 'demo')
    check('one copy links to it, the other does not: it is named once', h.out.count(told('young/skills')) == 1 and not h.state(), h.out)
    h = world_of(); author().sha256 = True
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'skills': {'demo': {'sourceUrl': 'https://github.com/maker/skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
    out = h.talk('1', ESC)
    check('it is written down as the source: that is said, and not that it may also be from there', f'{said}.' in out and 'It may also be from' not in out and not h.state(), out)
    lab = {**V1, 'SKILL.md': V1['SKILL.md'] + 'See https://gitlab.com/other/demo.\n'}
    for what, copy, says in ('with its reason', V1, f'not found where it is from. {told("maker/skills")} To enable its updates, choose it by its number.'), \
            ('beside one that had the skill once', V1, f'GitHub: old/skills had it, but has no such skill now. Your copy stays as it is. {told("maker/skills")}'), \
            ('but another host is silent: that one is named', lab, 'GitLab did not answer, or there is no network. Try again later.'):
        h = world_of(copy); author().sha256 = True; h.put(AGENTS, {'SKILL.md': md('second')}, 'second')
        world.repo('maker/second', under('second', {'SKILL.md': md('second')}), age=100); world.catalogue.append(('second', 'maker/second', 3))
        if 'once' in what:
            author(age=200, name='old/skills').push({**under('skills/demo', {k: None for k in V1}), 'README.md': 'x'}, ago=50)
        world.instead = lambda a: (503, b'') if a.startswith('gitlab.com/other/demo') else None
        out = h.talk(row('Choose all'), '2')
        check(f'"Choose all" names it too, {what}', f'\ndemo: {says}\n' in out and h.state('second') and 'It was not found where' not in out, out)
    world.instead = None


def asks_to_wait(site):   # the answer if one of many questions was refused, and it was said until when
    # a curl before 7.83 tells no headers of many questions, so how long it is, is not known there
    old = not WINDOWS and tuple(map(int, subprocess.run(['curl', '--version'], capture_output=True, text=True).stdout.split()[1].split('.')[:2])) < (7, 83)
    return f'{site} asks to wait' + ('' if old else ' until ')


@scenario
def a_refusal_among_many_questions():
    wait = (429, b'', {'Retry-After': '600'})
    told = asks_to_wait('GitHub')
    h, r = enabled_at_v1()
    r.push(under('skills/demo', V2), ago=5)
    world.instead = lambda a: wait if a.startswith('raw.') else None
    h.daily()
    check('the daily start notes that the host asks to wait, and until when', told in h.state()['error'], h.state())
    h, r = Home(), two_versions(None)
    world.instead = lambda a: wait if a.startswith('raw.') else None
    h.do('install', PAGE, 'Codex')
    check('and install says it', h.code == 1 and told in h.out and 'did not answer' not in h.out, h.out)
    world.instead = None


@scenario
def a_file_that_is_not_what_it_should_be():
    tool = lambda a: a.startswith('raw.githubusercontent.com/') and a.endswith('/tool.sh')
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    world.instead = lambda a: (200, b'other bytes') if tool(a) else None
    h.do('install', PAGE, 'Codex')
    check('one with another checksum is said to be that', h.code == 1 and 'a file that came from GitHub is not what its checksum says, tool.sh' in h.out and 'did not answer' not in h.out, h.out)
    h, r = enabled_at_v1()
    r.push(under('skills/demo', V2), ago=5)
    world.instead = lambda a: (200, bytes(100_000_001)) if tool(a) else None
    h.daily()
    h.do('status')
    check('one that is too large is said to be that, and nothing of the version is installed', 'it has a file of more than 100 MB, tool.sh' in h.out and h.has(AGENTS, {'SKILL.md': V1['SKILL.md']}), (h.out, h.state()))
    world.instead = None


@scenario
def what_is_asked_for_comes_compressed():
    h = world_of(); author(); copies(2, 60)
    world.asked.clear()
    h.do('enable', 'demo')
    lists = [a for a in world.asked if '/git/trees/' in a]
    check('lists of files come compressed', h.code == 0 and lists and all(a in world.packed for a in lists), (h.out, world.packed))
    check('and none is asked for twice', len(lists) == len(set(lists)), collections.Counter(lists))
    r = world.names['github.com', 'maker/skills']
    r.push(under('skills/demo', V2), ago=5)
    world.asked.clear()
    world.packed.clear()
    h.daily()
    check('a file that is to be installed comes as it lies there', h.has(AGENTS, LATER) and not any(a.startswith('raw.') and a.endswith('/tool.sh') for a in world.packed), (h.out, world.packed))


def old_curl(folder):
    """A curl in this folder that says it is of 2019, and does not know -Z."""
    (folder / 'curl').write_text('#!/bin/sh\n[ "$1" != --version ] || { printf "curl 7.61.1 (x) libcurl/7.61.1\\nFeatures: libz\\n"; exit 0; }\n'
                                 f'case " $* " in *" -Z "*) exit 2 ;; esac\nexec {shlex.quote(shutil.which("curl"))} "$@"\n')
    (folder / 'curl').chmod(0o755)


@scenario
def curl_is_missing():
    if WINDOWS:
        return
    h = Home(); two_versions(None)
    h.put(AGENTS, V1)
    without_git(h, 'curl')
    h.do('enable', PAGE)
    check('the one sentence about it, and no complaint of the shell', h.code == 1 and h.out.strip() == f"{NAME}: 'curl' is missing. Nothing was installed.", h.out)


@scenario
def an_old_curl():
    """Before 7.75 curl does not say which of several questions broke off: with it they go one after another."""
    if WINDOWS:
        return
    h = world_of(); author(); copies(3, 60)
    old = h.path('old-curl')
    old.mkdir()
    old_curl(old)
    h.also = {'PATH': f'{old}:{WORK / "bin"}:{PATH}'}
    world.instead = lambda a: 'silent' if a.startswith('raw.githubusercontent.com/thief1/') else None
    h.do('enable', 'demo')
    check('one that is silent among many questions spoils no other', h.code == 0 and (h.state() or {}).get('repo') == 'maker/skills', h.out)
    world.instead = None
    world.names['github.com', 'maker/skills'].push(under('skills/demo', V2), ago=5)
    h.daily()
    check('and the version comes', h.has(AGENTS, LATER), (h.out, h.state()))
    # A host that cannot be reached: with one question after another, each would wait for itself
    h = world_of(); author().push(under('skills/demo', {f'f{i}.txt': str(i) for i in range(12)}), ago=50)
    old = h.path('old-curl')
    old.mkdir()
    old_curl(old)
    log = h.path('raw')
    (old / 'curl').write_text((old / 'curl').read_text().replace('case " $* " in', f'case " $* " in *raw.githubusercontent.com/*/f*.txt*) echo x >> {shlex.quote(str(log))}; exit 7 ;;', 1))
    h.also = {'PATH': f'{old}:{WORK / "bin"}:{PATH}'}
    h.do('enable', PAGE)
    tried = len(log.read_text().split()) if log.exists() else 0
    check(f'a host that cannot be reached is not waited for with every question ({tried})', h.code == 1 and 'did not answer' in h.out and 0 < tried <= 6 and h.has(AGENTS, V1), h.out)


@scenario
def a_proxy_of_windows():
    """.NET goes by the proxy of the system's settings, so nothing of a terminal is needed. Only on GitHub's machines: it is the user's own setting that is changed."""
    if not WINDOWS or not os.environ.get('GITHUB_ACTIONS'):
        return
    import winreg
    script = WORK / 'behind' / SCRIPT.name
    script.parent.mkdir(exist_ok=True)
    script.write_text(patched(web=hosts.BEHIND), encoding='utf-8')
    h, r, proxy = Home(), two_versions(None), world.proxy()
    h.put(AGENTS, V1)
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r'Software\Microsoft\Windows\CurrentVersion\Internet Settings', 0, winreg.KEY_ALL_ACCESS) as key:
        was = {}
        for name in 'ProxyEnable', 'ProxyServer':
            try:
                was[name] = winreg.QueryValueEx(key, name)
            except FileNotFoundError:
                was[name] = None
        try:
            winreg.SetValueEx(key, 'ProxyEnable', 0, winreg.REG_DWORD, 1)
            winreg.SetValueEx(key, 'ProxyServer', 0, winreg.REG_SZ, proxy.address)
            h.do('enable', PAGE, script=script)
            check('by the proxy of the system\'s settings', h.code == 0 and h.state() and proxy.through, h.out)
        finally:
            for name, value in was.items():
                if value:
                    winreg.SetValueEx(key, name, 0, value[1], value[0])
                else:
                    winreg.DeleteValue(key, name)


@scenario
def nobody_complains_of_a_broken_pipe():
    """Where SIGPIPE is ignored, as by GitHub's runner and by Python, whoever writes to one that has left is told so, and says it."""
    if WINDOWS:
        return
    # The two that stand behind a |, with somebody who writes slowly
    sh = (HERE / f'{NAME}.sh').read_text(encoding='utf-8')
    ours = '\n'.join(re.findall(r'(?m)^(?:any|first)_line\(\) .*$', sh)) + '\nslowly() { for i in 1 2 3; do echo $i; /bin/sleep 0.05; done; }\n: > none\n'
    for what, code, out in ('slowly | any_line 1', 0, ''), ('slowly | any_line 4', 1, ''), ('slowly | any_line -xF -f none', 1, ''), (': | any_line 1', 1, ''), ('slowly | any_line -v 1', 0, ''), ('slowly | first_line', 0, '1\n'), \
            ('slowly | first_line 2', 0, '1\n2\n'), ('slowly | grep -q 1', 0, None):
        p = subprocess.run(['sh', '-c', ours + what], env=Home().env(), cwd=WORK, capture_output=True, text=True, restore_signals=False)
        if out is None and not p.stderr:
            print('skip  the sh here says nothing of a broken pipe', flush=True)   # bash 4.4, of AlmaLinux 8
            continue
        check(f'{what}: ' + ('the right answer, and no complaint' if out is not None else 'here there is one'), (p.returncode, p.stdout, p.stderr) == (code, out, '') if out is not None else True, p)
    h, r = Home(), two_versions(None)
    for folder in AGENTS, CLAUDE, '.trae/skills', '.qoderwork/skills', '.openclaw/skills':
        h.put(folder, V1)
    for args in ('enable', PAGE), ('status',), ('install', PAGE, 'universal', 'Claude', 'Code'), ('run', 'demo'), ('status',), ('enable', '--all'), ('disable', 'demo'), ('uninstall',):
        if args[0] == 'run':
            r.push(under('skills/demo', V2), ago=5); world.later(1); h.edit(day='2000-01-01')
        p = subprocess.run(h.cmd(*args), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True, text=True, start_new_session=True, restore_signals=False)
        check(f'{args[0]} says nothing but its answer', p.returncode == 0 and p.stderr == '', p)


@scenario
def through_a_proxy():
    """The daily start does not have the variables of the terminal. Windows needs none: .NET goes by the system's settings."""
    if WINDOWS:
        return
    # Every shell, and the address is another one by now.
    for name, file, line in ('sh', '.profile', 'export https_proxy={}'), ('bash', '.bash_profile', 'export HTTPS_PROXY={}'), ('zsh', '.zshrc', 'setopt noclobber; export all_proxy={}'), \
            ('fish', '.config/fish/config.fish', 'set -gx https_proxy {}'), ('tcsh', '.tcshrc', 'setenv https_proxy {}'):
        shell = shutil.which(name)
        if not shell:
            print(f'skip  there is no {name} here', flush=True)
            continue
        h, r, old = behind_a_proxy()
        old.shutdown(); old.server_close(); old.through.clear()
        new = world.proxy()
        h.put('', {file: line.format(f'http://{new.address}') + '\necho "$TERM" something; echo else >&2\n'}, '')
        h.also = {'SHELL': shell}
        check(f'{name} says which proxy it is today: the version comes', news(h, r) and new.through and h.state()['error'] == '', (h.out, h.state()))
        check('and the one of the terminal stays noted', noted_proxy(h) == f'http://{old.address}\n', noted_proxy(h))

    h, r, proxy = behind_a_proxy()
    check('a variable that was only typed: the noted one serves', news(h, r), (h.out, h.state()))
    h.path('.profile').write_text(TRACE)
    h.do('status', env={'HTTPS_PROXY': 'proxy.example:3128'})
    check('each start from a shell notes what that one names, status too', noted_proxy(h) == 'proxy.example:3128\n', noted_proxy(h))
    h.do('status', env={'no_proxy': 'x', 'http_proxy': 'http://only.for.http'})
    check('one that names none leaves the note', noted_proxy(h) == 'proxy.example:3128\n' and not asked(h), noted_proxy(h))
    proxy.through.clear(); h.also = {'SHELL': '/bin/sh'}; h.path('.profile').write_text(TRACE + f'export https_proxy=http://{proxy.address}\n')
    h.put(CLAUDE, V1)
    h.do('enable', 'demo')
    check('a command from a shell without the variable goes by it too, and asks once', h.code == 0 and h.has(CLAUDE, LATER) and proxy.through and asked(h) == 1, (h.out, asked(h)))
    world.catalogue = [('other', 'maker/other', 3)]; world.repo('maker/other', {'SKILL.md': md('other', 'x')}); h.put(AGENTS, {'SKILL.md': md('other', 'x')}, 'other')
    world.instead = lambda what: 'silent' if what.startswith('skills.sh') else None
    h.do('enable', 'other'); silent = h.out
    world.instead = None
    h.do('enable', 'other')
    check('one host that the proxy does not reach either: the others still go by it', 'skills.sh did not answer' in silent and h.code == 0 and h.state('other') and asked(h) == 3, (silent, h.out, asked(h)))
    h.path('asked').unlink()
    world.repo('hub/skill', {'SKILL.md': md('fourth', 'x')}); h.put(AGENTS, {'SKILL.md': md('fourth', 'x')}, 'fourth')
    world.catalogue = [('fourth', 'hub/skill', 3)]
    world.instead = lambda what: 'silent' if what.startswith('gitlab.com') else None
    h.do('enable', 'fourth')
    check('nor is one that is silent there too while others answer', h.code == 0 and h.state('fourth') and asked(h) == 1, (h.out, asked(h)))
    world.instead = None
    h.path('asked').unlink()
    there, moved = PAGE.replace('/demo', '/new'), {f'skills/new/{k.split("/", 2)[2]}': v for k, v in r.files.items() if k.startswith('skills/demo/')}
    r.push({**gone('skills/demo', LATER), **moved})
    h.do('install', there, 'universal')
    check('a skill that has moved is looked for aside: there too the shell is asked once', h.code == 0 and asked(h) == 1, (h.out, asked(h)))
    h.do('uninstall')
    check('uninstall takes the note away', not h.root.exists(), h.out)
    h.do('status', script=WORK / 'behind' / SCRIPT.name, env={'https_proxy': 'http://x:1'})
    check('without the program nothing is noted', not h.root.exists(), h.out)

    h, r, proxy = behind_a_proxy()
    h.path('.profile').write_text(TRACE)
    for name, host in ('berg', 'codeberg.org'), ('hub', 'github.com'):   # git names the source, so nothing else is asked before
        world.repo(f'{name}/skill', {'SKILL.md': md(name, 'x')}, host=host)
        world.clone(f'{world.web}{host}/{name}/skill.git', str(h.path(AGENTS, name)))
        subprocess.run(['git', '-C', str(h.path(AGENTS, name)), 'remote', 'set-url', 'origin', f'https://{host}/{name}/skill.git'], check=True)
    world.instead = lambda what: 'silent' if what.startswith('codeberg.org') else None
    h.do('enable', '--all')
    check('one skill is at a host that nothing leads to: the next one still goes by the proxy', h.code == 0 and 'Codeberg did not answer, or there is no network; through the proxy' in h.out and not h.state('berg') and h.state('hub') and asked(h) == 1, (h.out, asked(h)))
    world.instead = None

    # git
    h, r, proxy = behind_a_proxy()
    demo = world.repo('maker/demo', V1); clone = h.path(AGENTS, 'demo'); wipe(clone)
    world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
    h.do('disable', 'demo'); h.do('enable', 'demo')
    demo.push(V2, ago=5); proxy.through.clear()
    h.daily()
    check('git goes by the proxy too', (clone / 'tool.sh').exists() and h.state()['repo'] == 'maker/demo' and 'up to date' in h.do('status'), (h.out, h.state()))

    # A password
    h, r, _ = behind_a_proxy()
    proxy = world.proxy('me:s3cret@x')
    h.path('tmp').mkdir(); h.also = {'SHELL': '/bin/sh', 'TMPDIR': str(h.path('tmp'))}
    with_it = f'http://me:s3cret%40x@{proxy.address}'
    h.do('status', env={'https_proxy': with_it})
    check('of an address with a password it is noted only that there is one', noted_proxy(h) == '-\n', noted_proxy(h))
    said, seen = [h.out], []
    world.hook = lambda what: seen.extend(running('s3cret'))
    h.path('.profile').write_text(f'export https_proxy={with_it}\n')
    fine = news(h, r); world.hook = None; said.append(h.out)
    check('it is asked for, and works', fine and proxy.through, (h.out, h.state()))
    h.path('.profile').unlink()
    there = [f for f in h.dir.rglob('*') if f.is_file() and b's3cret' in f.read_bytes()]
    check('the password is in no file afterwards, was in no list of processes, and was not said', not there and not seen and 's3cret' not in ''.join(said) and not list(h.path('tmp').iterdir()), (there, seen, said))
    h.daily()
    check('a shell that does not name it: it is said why nothing comes', 'GitHub did not answer, or there is no network; your terminal had a proxy with a password, which is not noted, and your shell, asked for it, did not name it' in h.do('status') and h.has(AGENTS, LATER), h.out)
    proxy.shutdown(); proxy.server_close()
    h.path('.profile').write_text(TRACE + f'export https_proxy={with_it}\n')
    before = h.state(), all_in(h.path(AGENTS))
    h.daily()
    check('neither way leads anywhere: it is said, without the password', f'by itself: GitHub did not answer, or there is no network; through the proxy http://{proxy.address} it did not answer either' in h.do('status') and 's3cret' not in h.out + h.root.joinpath('demo/state').read_text(), h.out)
    change = {k for k, v in h.state().items() if v != before[0][k]}
    check('nothing else is changed, and the shell was asked once for all attempts', change <= {'day', 'error'} and all_in(h.path(AGENTS)) == before[1] and asked(h) == 1, (change, asked(h)))
    h.do('enable', 'demo')
    check('a command says it too', h.code == 1 and f'through the proxy http://{proxy.address} it did not answer either. Nothing was changed.' in h.out and 's3cret' not in h.out, h.out)


@scenario
def a_shell_that_is_asked():
    """The files that it begins with are anybody's: whatever they do, a start goes on, and nothing is left of it."""
    if WINDOWS:
        return
    # /bin/sleep: the one of the suite is over at once
    mine = f'31{os.getpid()}'   # so many seconds: to know them by
    hangs = f'trap "" HUP\n/bin/sleep 1{mine} &\n[ -n "$ZSH_VERSION" ] || set -m\n(/bin/sleep 2{mine} & /bin/sleep 3{mine})\n'
    for what, text in ('hangs', hangs), ('waits for an answer', 'read answer < /dev/tty || read answer || /bin/sleep 5\n'), ('ends before it is asked', 'exit 3\n'), ('becomes another program', f'exec /bin/sleep 4{mine}\n'), \
            ('leaves something running that keeps our output', f'/bin/sleep 5{mine} &\n'), ('leaves something whose parent has gone', f'(bash -c "set -m; /bin/sleep 8{mine} & wait" &)\n'), ('leaves a daemon', f'setsid /bin/sleep 6{mine} &\n' if shutil.which('setsid') else f'perl -MPOSIX -e "POSIX::setsid(); exec qw(/bin/sleep 6{mine})" &\n'):
        for shell in filter(None, map(shutil.which, ('bash', 'zsh'))):
            h, r, proxy = behind_a_proxy()
            h.put('', {'.bash_profile': TRACE + text, '.zshrc': TRACE + text}, '')
            h.also = {'SHELL': shell}
            end = threading.Timer(60, lambda: subprocess.run(['pkill', '-f', f'^/bin/sleep .{mine}']))   # else a start that does hang would never come back
            t = time.time(); end.start(); came = news(h, r); took = time.time() - t; end.cancel()
            check(f'{os.path.basename(shell)} {what}: the noted proxy serves', came and asked(h) == 1 and took < 60, (h.state(), took))
            left = [l for l in running(mine) if f'6{mine}' not in l]
            check('and nothing is left of it', not left, left)
            subprocess.run(['pkill', '-f', f'^/bin/sleep .{mine}'])
    h, r, proxy = behind_a_proxy()
    h.put('', {'odd': '#!/bin/sh\necho >> "$HOME/asked"; echo "unknown option $1" >&2; exit 2\n'}, ''); h.path('odd').chmod(0o755)
    h.also = {'SHELL': str(h.path('odd'))}
    check('a shell that understands nothing of this: the noted one serves', news(h, r) and asked(h) == 1, (h.out, h.state()))

    # A person at the terminal: the shell must not take it, nor outlive the program.
    h, r, proxy = behind_a_proxy()
    world.catalogue = [('demo', 'maker/skills', 300)]
    for shell in filter(None, map(shutil.which, ('bash', 'zsh'))):
        h.put('', {f: TRACE + f'export https_proxy=http://{proxy.address}\n' for f in ('.bash_profile', '.zshrc')}, '')
        h.also = {'SHELL': shell}; h.path('asked').unlink(missing_ok=True)
        h.do('disable', 'demo')
        out = h.talk('1', '1', '2')
        check(f'in the dialogue {os.path.basename(shell)} is asked, and the terminal stays ours', h.state() and asked(h) == 1 and out.restored is True, out)
        h.do('disable', 'demo'); h.path('asked').unlink()
        h.put('', {f: TRACE + f'/bin/sleep 7{mine}\n' for f in ('.bash_profile', '.zshrc')}, '')
        out = h.talk('1', when(h.path('asked'), CTRL_C))
        check('Ctrl+C while it is asked: it goes too', asked(h) == 1 and out.code and not running(mine) and out.restored is True, (out, running(mine)))
        h.path('asked').unlink(); h.path('tmp').mkdir(exist_ok=True)
        h.put('', {f: f'trap "" HUP\n{TRACE}/bin/sleep 9{mine}\n/bin/sleep 9{mine}\n' for f in ('.bash_profile', '.zshrc')}, '')
        out = h.talk('1', when(h.path('asked'), CTRL_C), when(h.path('asked'), CTRL_C), env={'TMPDIR': str(h.path('tmp'))})
        check('and with two of them', out.code and not running(mine) and not list(h.path('tmp').iterdir()) and out.restored is True, (out, running(mine), list(h.path('tmp').iterdir())))


@scenario
def nobody_asks_the_shell_in_vain():
    if WINDOWS:
        return
    # Here all of it can be reached directly, and yet a proxy was seen.
    h = Home(); r = two_versions(None); h.put(AGENTS, V1); proxy = world.proxy()
    h.do('enable', PAGE, env={'https_proxy': f'http://{proxy.address}'})
    h.path('.profile').write_text(TRACE)
    for what, code in ('a refusal', 429), ('that something is not there', 404), ('a fault of the host', 503):
        world.instead = lambda what: (code, b'')
        h.daily()
        check(f'{what} is an answer', not asked(h), h.state())
    once = set()
    world.instead = lambda what: what not in once and not once.add(what) and 'silent'
    h.daily()
    check('so is one that comes only the second time', once and not asked(h) and h.state()['error'] == '', h.state())
    r.push(under('skills/demo', V2), ago=5)
    world.instead = lambda what: 'silent' if what.startswith('raw.') and not proxy.through else None
    h.daily()
    check('one host of several is silent: what it has comes by the proxy', h.has(AGENTS, LATER) and asked(h) == 1, (h.state(), asked(h)))
    proxy.shutdown(); proxy.server_close(); proxy.through.clear()
    h.path('on-sleep').write_text(': > "$HOME/slept"\n')
    slept = lambda what: None if h.path('slept').exists() else 'silent'
    world.instead = slept
    h.daily()
    check('the next attempt begins with the direct way', h.path('slept').exists() and h.state()['error'] == '' and h.state()['day'] != '2000-01-01' and asked(h) == 2, (h.state(), asked(h)))
    h, r, proxy = behind_a_proxy()
    h.path('on-sleep').write_text(': > "$HOME/slept"\n'); h.path('.profile').write_text(TRACE)
    world.instead = slept
    h.daily()
    check('and tries the proxy again, without asking once more', h.path('slept').exists() and h.state()['error'] == '' and h.state()['day'] != '2000-01-01' and asked(h) == 1, (h.state(), asked(h)))
    world.instead = None; h.path('asked').unlink()
    h.also = {'all_proxy': 'http://127.0.0.1:1'}; h.do('enable', PAGE)
    check('one that the environment names itself is the only one', h.code == 1 and not asked(h) and h.out.endswith('did not answer, or there is no network. Nothing was changed.\n'), h.out)
    for what, env in ('where the direct way leads there', {'https_proxy': 'http://127.0.0.1:1'}), ('where no proxy was ever seen', {}):
        h = Home(); r = two_versions(None); h.put(AGENTS, V1); h.path('.profile').write_text(TRACE)
        h.do('enable', PAGE, env=env)
        check(f'{what}: a version comes, and no shell was started', news(h, r) and not asked(h) and noted_proxy(h) == ''.join(v + '\n' for v in env.values()), (h.out, asked(h), noted_proxy(h)))
    r.push(under('skills/demo', {'more.txt': 'x'})); world.instead = lambda what: 'silent'
    h.daily(3)
    check('nor where nothing comes and no proxy was ever seen', not asked(h) and h.state()['error'] == 'GitHub did not answer, or there is no network', h.state())
    world.instead = None


@scenario
def half_answers_and_refusals():
    def deep():   # an author whose folder is not among the usual ones, asked after one with too many files
        h = world_of()
        c = world.repo('huge/pile', {'a.txt': 'a', **under('x/deep/demo', V1)}, age=60, stars=90000); c.shown = 1
        world.catalogue.append(('demo', c.name, 9))
        author(folder='x/deep/demo'); copies(1, 60)
        return h
    refs = lambda answer: lambda what: answer if what == 'github.com/maker/skills.git/git-upload-pack' else None
    h = deep(); world.instead = refs((401, b''))
    picks(h, None, 'a refusal after a repository with too many files', 'too many requests')
    h = deep(); world.instead = refs((503, b''))
    picks(h, None, 'and no answer', 'did not answer')
    for code, body, who, what in (403, b'slow down', None, 'a 403 is a refusal'), (403, b"Repository `maker/skills' is disabled.", 'thief0/skills', 'but not if the repository is disabled'):
        h = world_of(); author(); copies(1, 60)
        world.instead = lambda what: (code, body) if what.startswith('github.com/maker/skills.git') else None
        picks(h, who, what)
    def half():
        h = world_of(); copies(1, 60)
        for i in range(4):
            world.repo(f'other{i}/demo', {'README.md': 'x'})
        author(name='maker/demo'); world.catalogue.pop()   # only the search of GitHub names it, and last
        world.instead = lambda what: 'half' if '/search/repositories?q=demo' in what else None
        picks(h, None, 'half an answer of the search of GitHub is none', 'did not answer')
        h = world_of(); author()
        for i in range(40):
            world.catalogue.insert(0, (f'demo-{i}', f'other{i}/x', 1))
        world.instead = lambda what: 'half' if what.startswith('skills.sh/') else None
        picks(h, None, 'nor of the catalogue', 'skills.sh did not answer')
        for answer in 'half', (503, b''), (429, b''):
            h = world_of(); author(); copies(1, 60)
            world.instead = lambda what: answer if what.startswith('raw.githubusercontent.com/maker/skills/') else None
            picks(h, None, f"nor of the author's files: {answer}", 'asks to wait' if answer == (429, b'') else 'did not answer')
    half()
    if not WINDOWS:   # a curl of 2019: one file after the other, and it does not say which of them broke off
        old_curl(WORK / 'bin'); half(); (WORK / 'bin/curl').unlink()
    h = world_of(); author(); copies(1, 60)
    world.instead = lambda what: (200, b'<html>Down for a minute</html>') if what.startswith('skills.sh/') else None
    picks(h, None, 'a page that is no answer', 'skills.sh did not answer')
    world.instead = None
    h = Home(); h.put(AGENTS, V1)
    r = two_versions(None)
    h.do('enable', PAGE, '--safe-days', '0')
    r.push({**under('skills/demo', V2), 'skills/demo/zz.txt': 'last\n'})
    world.instead = lambda what: 'half' if '/git/trees/' in what else None
    h.daily()
    check('half a list of files is no version', h.has(AGENTS, V1), h.state())
    world.instead = None
    h.daily()
    check('the next time all of it comes', h.has(AGENTS, {**LATER, 'zz.txt': 'last\n'}), h.state())


@scenario
def add_all():
    h = Home()
    r = two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300), ('lost', 'maker/skills', 20)]
    h.put(AGENTS, V1)
    h.put(CLAUDE, V1)
    h.put(AGENTS, {'SKILL.md': md('unknown', 'x')}, 'unknown')
    h.put(AGENTS, {'SKILL.md': md('lost', 'x')}, 'lost')
    h.put(AGENTS, {'SKILL.md': md('odd', 'x')}, 'odd name')
    r.push({'lost/SKILL.md': md('lost', 'x')}, ago=20)
    r.push({'lost/SKILL.md': None}, ago=10)
    h.do('enable', '--all', '--safe-days', '5')
    h.put('.trae/skills', {'SKILL.md': md('demo', 'foreign')})
    h.do('disable', 'demo'); h.do('enable', '--all', '--safe-days', '5')
    check('a folder that is left alone is named', re.search(r'demo \(Universal, Claude Code\) ENABLED\n    Automatic updates are enabled now, from [^\n]*\n    Left alone: ~.\.trae.skills.demo, another skill', h.out), h.out)
    check('enable --all enables what it can', h.code == 0 and h.has(AGENTS, LATER) and h.has(CLAUDE, LATER) and h.state()['days'] == '5' and len(h.tasks()) == 1, h.out)
    check('and names the source of each', '\n    Automatic updates are enabled now, from GitHub: maker/skills. The latest version is installed.\n' in h.out, h.out)
    check('what was not found, with the command to complete', re.search('unknown: not found.*enable <', h.out), h.out)
    check('what its author has removed', 'lost: GitHub: maker/skills had it, but has no such skill now' in h.out, h.out)
    check('and a name that cannot be', 'odd name: left out' in h.out, h.out)
    seen = h.state()
    h.do('enable', '--all')
    check('repeated, it leaves the days alone', h.state() == seen and f'\n    Nothing was changed: {BEFORE} The latest version is installed.\n' in h.out, h.out)
    h.do('enable', '--all', '--safe-days', '9')
    check('and changes them when they are given', h.state()['days'] == '9')

    h, r = Home(), two_versions(5)
    r.push({'other/SKILL.md': md('unnamed', 'by no search')}, ago=60)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    h.put(AGENTS, {'SKILL.md': md('unnamed', 'by no search')}, 'unnamed')
    h.do('enable', '--all')
    check('a repository read for one skill is looked into for the next', h.state() and (h.state('unnamed') or {}).get('path') == 'other', h.out)

    h, r = Home(), two_versions(5)
    world.repo('maker/ahead', {'SKILL.md': md('ahead', 'x')})
    h.put(AGENTS, {'SKILL.md': md('ahead', 'x')}, 'ahead')
    h.put(AGENTS, V1)
    h.do('enable', 'https://github.com/maker/ahead', '--safe-days', '0')
    r.push({'skills/demo/SKILL.md': md('demo', 'made today')})
    world.catalogue = [('demo', 'maker/skills', 300)]
    world.asked.clear()
    h.do('enable', '--all')
    check('the days of one skill are not taken for another', h.state()['days'] == '2' and not any('0.days' in a for a in world.asked) and not any(r.head in a for a in world.downloads()), h.out)

    h, r = Home(), two_versions(5)
    world.repo('maker/linked', {'SKILL.md': md('linked', 'x'), 'more': ('link', '../x')})
    world.repo('maker/other', {'SKILL.md': md('other', 'x')})
    for name in 'linked', 'other':
        h.put(AGENTS, {'SKILL.md': md(name, 'x')}, name)
        h.do('enable', f'https://github.com/maker/{name}')
    check('of a file that cannot be installed the name is said', h.state('linked') and 'it has a link in it, more;' in h.do('status'), h.out)
    h.put(AGENTS, {'SKILL.md': md('other', 'foreign')}, 'other')
    h.put(AGENTS, V1)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.do('enable', 'other')
    alone = h.code
    h.do('enable', '--all', '--safe-days', '3')
    check('it fails if one of them cannot be enabled, as enable does, and enables the others all the same', alone == h.code == 1 and h.state() and h.state('linked')['days'] == '3' and re.search(r'(?m)^other: .*is another skill of the same name.*\n *none of the copies of other is from', h.out), (alone, h.code, h.out))

    h = Home()
    for i in range(6):
        world.repo(f'maker/s{i}', {'SKILL.md': md(f's{i}', 'x')})
        h.put(AGENTS, {'SKILL.md': md(f's{i}', 'x')}, f's{i}')
    world.left = 7
    h.do('enable', '--all')
    on = len(h.tasks())
    check('when the requests have run out it stops and says when to go on', h.code == 1 and 0 < on < 6 and re.search(r'until \d\d:\d\d', h.out), h.out)
    world.left = 60
    h.do('enable', '--all')
    check('and the same command takes up the rest', h.code == 0 and len(h.tasks()) == 6, h.out)
    h.do('disable', '--all')
    check('disable --all disables every one', not h.tasks() and not h.state('s0') and h.has(AGENTS, {'SKILL.md': md('s0', 'x')}, 's0'), h.out)


def user_path():
    import winreg
    try:
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, rf'Software\{KEY}') as k:
            return winreg.QueryValueEx(k, 'Path')
    except OSError:
        return None


def git_bash():   # an agent on Windows often has it for a shell
    return str(next(p / 'bin/bash.exe' for p in pathlib.Path(shutil.which('git')).parents if (p / 'bin/bash.exe').exists()))


NEW_NAME = f'In a new terminal window it is called by its name, {NAME}: for that '
INSTALLED_NOW = f'\nThis program is installed now, in ~{os.sep}.{NAME}: once a day it looks for new versions, by a task in the system\'s scheduler for each skill. '


def set_path(user=None, machine=None):   # in place of the registry's
    import winreg
    for key, value in (rf'Software\{KEY}', user), (rf'Software\{KEY}\machine', machine):
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, key) as k:
            if value is not None:
                winreg.SetValueEx(k, 'Path', 0, winreg.REG_EXPAND_SZ, value)
            elif 'Path' in [winreg.EnumValue(k, i)[0] for i in range(winreg.QueryInfoKey(k)[1])]:
                winreg.DeleteValue(k, 'Path')


def by_its_name(folder, h, skill='demo'):   # in every shell of Windows whose PATH has the folder
    for shell in [git_bash(), '-c'], ['cmd', '/c'], [POWERSHELL[0], '-NoProfile', '-Command'], ['pwsh', '-NoProfile', '-Command']:
        if shutil.which(shell[0]):
            p = subprocess.run([*shell, f'{NAME} status'], env={**h.env(), 'PATH': f'{folder};{os.environ["PATH"]}'}, cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            check(f'by its bare name in {pathlib.Path(shell[0]).stem}', p.returncode == 0 and skill.encode() in p.stdout, p)


@scenario
def the_name_in_the_terminal():
    (the_name_on_windows if WINDOWS else the_name_by_a_file_of_the_shell)()


def the_name_on_windows():
    ours = f'%USERPROFILE%\\.{NAME}\\.bin'
    for what, user, machine in (('the user\'s PATH has it, with a variable, other slashes and one at the end', r'C:\x;%userprofile%/.LOCAL/bin/;C:\y', None), ('the machine\'s has it', r'C:\x', '"%USERPROFILE%\\.local\\bin"')):
        h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(user, machine)
        h.do('enable', PAGE)
        at = h.path('.local/bin')
        check(f'~/.local/bin is known, {what}: the starters go there', h.code == 0 and sorted(p.name for p in at.iterdir()) == [NAME, f'{NAME}.cmd'] == sorted(p.name for p in (h.root / '.bin').iterdir()), h.out)
        check('and PATH stays as it is', user_path()[0] == user, user_path())
        check('this window does not know the name: it is said that a new one does, and what was done for that', h.out.endswith(f'{INSTALLED_NOW}{NEW_NAME}two small starters were put into ~\\.local\\bin.\n') and f'how it goes: {NAME}' not in h.out, h.out)
        by_its_name(at, h)
        h.do('enable', PAGE, env={'PATH': f'{at};{os.environ["PATH"]}'})
        check('a window that knows it is shown the name, and it is not said again', f'how it goes: {NAME} status\n' in h.out and 'This program' not in h.out, h.out)
        p = subprocess.run([str(at / f'{NAME}.cmd'), 'uninstall'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('uninstall takes them out', p.returncode == 0 and b'batch file' not in p.stderr + p.stdout and not at.exists() and not h.root.exists() and user_path()[0] == user, p)
    h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'%USERPROFILE%\.local\bin')
    h.do('enable', PAGE, env={'PATH': f'{h.path(".local/bin")};{os.environ["PATH"]}'})
    check('a window that knows the folder: the name works at once', f'how it goes: {NAME} status{INSTALLED_NOW}It is called by its name, {NAME}: for that two' in h.out, h.out)
    h.do('uninstall')
    for theirs in NAME, f'{NAME}.cmd', f'{NAME}.exe', f'{NAME}.ps1':
        h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'%USERPROFILE%\.local\bin')
        h.put('.local', {theirs: 'somebody else\'s'}, 'bin')
        h.do('enable', PAGE)
        check(f'somebody else\'s {theirs} there, which the name would start: it is said, and PATH stays as it is', h.code == 0 and [p.name for p in h.path('.local/bin').iterdir()] == [theirs] and user_path()[0] == r'%USERPROFILE%\.local\bin' and h.out.endswith(f'{INSTALLED_NOW}It cannot be called by its name, for something else is there under it: ~\\.local\\bin\\{theirs}.\n'), (h.out, user_path()))
        h.do('uninstall')
        check('and it stays', h.path('.local/bin', theirs).read_text() == 'somebody else\'s' and user_path()[0] == r'%USERPROFILE%\.local\bin', user_path())
    h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'%USERPROFILE%\.local\bin')
    h.path('tools').mkdir(); link(h.path('.local/bin'), h.path('tools'))
    h.do('enable', PAGE); out = h.out; h.do('enable', PAGE)
    check('~/.local/bin is a link: they go there, and that a new window knows the name is said once', len(list(h.path('tools').iterdir())) == 2 and NEW_NAME in out and NEW_NAME not in h.out, (out, h.out))
    by_its_name(h.path('.local/bin'), h)
    h.path('.local/bin', f'{NAME}.cmd').write_text(f'@set X=1\n@call "%~dp0..\\..\\.{NAME}\\.program\\{NAME}.ps1" %*\n')
    h.do('uninstall')
    check('uninstall leaves the link, and a starter that a person has written', [p.name for p in h.path('.local/bin').iterdir()] == [f'{NAME}.cmd'], h.out)
    h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'C:\x')
    h.path('tools').mkdir(); h.path('.local').mkdir(); link(h.path('.local/bin'), h.path('tools'))
    h.do('enable', PAGE); h.do('uninstall')
    check('nor does it touch an empty one that we have never used', h.path('.local/bin').exists(), h.out)
    h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'C:\x')
    h.do('enable', PAGE); was = user_path()[0]; set_path(r'C:\x'); h.do('enable', PAGE)
    check('whoever has taken the entry out of PATH does not get it back', was == rf'C:\x;{ours}' and user_path()[0] == r'C:\x' and NEW_NAME not in h.out, (was, user_path(), h.out))
    h.do('uninstall')
    h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'C:\x')
    h.do('enable', PAGE, env={'PATH': f'{h.path(".local/bin")};{os.environ["PATH"]}'})
    check('only this process has the folder: cmd would not know it, so ours goes into PATH', user_path()[0] == rf'C:\x;{ours}' and not h.path('.local').exists(), user_path())
    h.do('uninstall')
    set_path()


def the_name_by_a_file_of_the_shell():
    link = f'.local/bin/{NAME}'
    bare = {'PATH': '/usr/bin:/bin:/usr/sbin:/sbin'}   # as a new window has it

    def ask(h, shell, *how):   # what a new window finds
        r = subprocess.run([shell, *how, f'command -v {NAME}'], env={**h.env(), **bare, 'SHELL': shell}, cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True, text=True, start_new_session=True)
        return r.stdout.strip().splitlines()[-1:] == [str(h.path(link))], (r.stdout, r.stderr)

    def begin(shell, more=None, **files):
        h = Home(); two_versions(5); h.put(AGENTS, V1)
        for f, text in files.items():
            h.path(f.replace('__', '.')).write_bytes(text)
        h.do('enable', PAGE, env={'SHELL': shell, **(more or {})})
        return h
    zsh, bash, fish = '.zprofile' if MAC else '.zshrc', '.bash_profile' if MAC else '.bashrc', f'.config/fish/conf.d/{NAME}.fish'
    starts = {'zsh': ['-lc'] if MAC else ['-ic'], 'bash': ['-lc'] if MAC else ['-ic'], 'fish': ['-c']}
    for name, file in ('zsh', zsh), ('bash', bash), ('fish', fish):
        shell = shutil.which(name)
        h = begin(shell or f'/bin/{name}')
        check(f'{name}: the lines go into ~/{file}', h.code == 0 and h.path(file).is_file() and h.path(link).is_symlink() and h.out.endswith(f'{INSTALLED_NOW}{NEW_NAME}a link to it was put into ~/.local/bin, and a few lines at the end of ~/{file}.\n'), h.out)
        if shell:
            check(f'a new window of {name} knows the name', *ask(h, shell, *starts[name]))
            r = subprocess.run([shell, *starts[name], 'echo "$PATH"' if name != 'fish' else 'string join : $PATH'], env={**h.env(), 'PATH': f'{h.path(".local/bin")}:/usr/bin:/bin', 'SHELL': shell}, cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True, text=True, start_new_session=True)
            check('one whose PATH has the folder already does not get it twice', r.stdout.count(str(h.path('.local/bin'))) == 1, r)
        else:
            print(f'skip  there is no {name} here', flush=True)
        h.do('enable', PAGE, env={'SHELL': shell or f'/bin/{name}'})
        check('a second time nothing is written and nothing is said', h.path(file).read_text().count('>>>') == 2 and 'This program' not in h.out, h.out)
        h.do('uninstall')
        check('uninstall deletes the file that we had made, and says what has gone', h.out == f'Automatic updates of demo are disabled.\nThe program is gone, and with it: its tasks in the system\'s scheduler, the link to it in ~/.local/bin, its lines in ~/{file}. The skills stay where they are.\n' and h.code == 0 and not h.path(file).exists() and not h.path('.config/fish').exists() and not h.path(link).exists(), h.out)
    # What was there stays, byte for byte.
    file, shell = bash, '/bin/bash'
    for what, was in ('with an end of line', b'alias a=b\n'), ('without one', b'alias a=b'), ('that is empty', b''), ('that ends with empty lines', b'alias a=b\n\n\n'), ('with other letters, other line ends and no last one', 'alias ж=b\r\n# \xff'.encode('latin-1', 'replace') + b'\xff\xfe'):
        h = begin(shell, **{file.replace('.', '__'): was})
        now = h.path(file).read_bytes()
        check(f'a file {what}: ours comes after it', now.startswith(was + b'\n# >>> ') and now.endswith(b' <<<\n'), now)
        h.do('uninstall')
        check('and goes again, byte for byte', h.path(file).read_bytes() == was, h.path(file).read_bytes())
        h = begin(shell, **{file.replace('.', '__'): was})
        with h.path(file).open('ab') as f:
            f.write(b'export LATER=1')
        h.do('uninstall')
        check('also if something was written below since', h.path(file).read_bytes() == was + (b'\n' if was and not was.endswith(b'\n') else b'') + b'export LATER=1', h.path(file).read_bytes())
    h = Home(); two_versions(5); h.put(AGENTS, V1)
    h.put('dotfiles', {'rc': 'alias a=b\n'}, ''); h.path('dotfiles/rc').chmod(0o640); h.path(file).symlink_to('dotfiles/rc')
    h.do('enable', PAGE, env={'SHELL': shell})
    check('behind a link: the link stays, and the mode', h.path(file).is_symlink() and '>>>' in h.path('dotfiles/rc').read_text() and h.path('dotfiles/rc').stat().st_mode & 0o777 == 0o640, h.out)
    check('a new window knows the name', *ask(h, shell, *starts['bash']))
    text = h.path(file).read_text()
    h.path(file).write_text(text.split('\n# >>>')[0])
    h.do('disable', '--all'); h.do('enable', PAGE, env={'SHELL': shell})
    check('whoever has taken the lines out does not get them back', '>>>' not in h.path(file).read_text() and NEW_NAME not in h.out, h.out)
    h.path(file).write_text(text.replace('<<<', '<'))
    h.do('uninstall')
    check('lines that somebody has changed so that their end is not found are left, and it is said', h.path(file).read_text() == text.replace('<<<', '<') and 'were left' in h.out and not h.root.exists(), h.out)
    for what, change in ('with a line of a person\'s own between ours', lambda b: b.replace(b' >>>\n', b' >>>\nexport MINE=1\n')), ('with other ends of lines', lambda b: b.replace(b'\n', b'\r\n')):
        h = begin(shell, **{file.replace('.', '__'): b'alias a=b\n'})
        now = change(h.path(file).read_bytes())
        h.path(file).write_bytes(now)
        h.do('uninstall')
        check(f'ours {what}: left as they are, and it is said', h.path(file).read_bytes() == now and 'were left' in h.out, h.out)
        two_versions(5); h.do('enable', PAGE, env={'SHELL': shell})
        check('and a new start does not write them again', h.path(file).read_bytes() == now, h.path(file).read_bytes())
    h = begin(shell, **{file.replace('.', '__'): b'alias a=b\n'})
    h.path(link).unlink(); h.do('enable', PAGE, env={'SHELL': '/bin/zsh'})
    h.do('uninstall')
    check('with two shells they are taken out of both files', h.path(file).read_bytes() == b'alias a=b\n' and not h.path(zsh).exists(), h.out)
    h = begin(shell, **{file.replace('.', '__'): b'alias a=b\\'})
    check('a last line that goes on: nothing is written', h.path(file).read_bytes() == b'alias a=b\\' and NEW_NAME not in h.out, h.out)
    # Broken off in the middle, whatever step it is: not a line of the person's may be missing.
    for step in 1, 2, 3:   # reading what stands before our lines, moving up what stands below them, making the file shorter
        h = begin(shell, **{file.replace('.', '__'): b'alias a=b\n'})
        with h.path(file).open('ab') as f:
            f.write(b'export LATER=1\n' * 40)
        before = h.path(file).read_bytes()
        h.put('fake', {'dd': f'#!/bin/sh\necho >> "$HOME/steps"\n[ $(wc -l < "$HOME/steps") -lt {step} ] || exit 1\nexec {shutil.which("dd")} "$@"\n'}, ''); h.path('fake/dd').chmod(0o755)
        h.do('uninstall', env={'PATH': f'{h.path("fake")}:{h.env()["PATH"]}'})
        check(f'the {step}. step of taking them out fails: all that is the person\'s is there', h.path(file).read_bytes().startswith(b'alias a=b\n') and h.path(file).read_bytes().count(b'export LATER=1\n') >= 40 and 'were left' in h.out, h.path(file).read_bytes())
        now, ran = h.path(file).read_bytes(), h.path('steps').read_text().count('\n')
        check(f'(it was broken off there: {"nothing of the file has changed" if step < 3 else "moved up, and not yet cut"})', ran >= step and (now == before if step < 3 else now != before and len(now) == len(before)), (ran, len(before), len(now)))
    if os.getuid():
        h = Home(); two_versions(5); h.put(AGENTS, V1); h.path(file).write_text('alias a=b\n'); h.path(file).chmod(0o400)
        h.do('enable', PAGE, env={'SHELL': shell})
        check('a file that cannot be written to is left alone, and the full path shown', h.code == 0 and h.path(file).read_text() == 'alias a=b\n' and NEW_NAME not in h.out and f'.{NAME}/{NAME}.sh" status' in h.out, h.out)
    h = Home(); two_versions(5); h.put(AGENTS, V1); h.path(file).symlink_to('nowhere')
    h.do('enable', PAGE, env={'SHELL': shell})
    check('a link that leads nowhere too', h.path(file).is_symlink() and not h.path('nowhere').exists() and NEW_NAME not in h.out, h.out)
    h = Home(); two_versions(5); h.put(AGENTS, V1); h.put('.local/bin', {NAME: 'somebody else\'s'}, '')
    h.do('enable', PAGE, env={'SHELL': shell})
    check('somebody else\'s program of the name is left alone, and nothing is written for it', h.path(link).read_text() == 'somebody else\'s' and not h.path(file).exists() and h.out.endswith(f'{INSTALLED_NOW}It cannot be called by its name, for something else is there under it: ~/{link}.\n'), h.out)
    h.do('uninstall')
    check('and stays', h.path(link).read_text() == 'somebody else\'s', h.out)
    h = Home(); two_versions(5); h.put(AGENTS, V1)
    h.do('enable', PAGE, env={'SHELL': shell, 'PATH': f'{h.env()["PATH"]}:{h.path(".local/bin")}'})
    check('PATH has the folder: the name works at once, and no file is written', h.out.endswith(f'how it goes: {NAME} status{INSTALLED_NOW}It is called by its name, {NAME}: for that a link to it was put into ~/.local/bin.\n') and not h.path(file).exists(), h.out)
    h = begin('/bin/tcsh')
    check('another shell: nothing is written, and it is said', h.path(link).is_symlink() and 'your terminal does not look there, and that could not be changed' in h.out and not [p for p in h.dir.iterdir() if p.is_file()], (h.out, list(h.dir.iterdir())))
    h = Home(); h.path('z d').mkdir(); two_versions(5); h.put(AGENTS, V1)
    h.do('enable', PAGE, env={'SHELL': '/bin/zsh', 'ZDOTDIR': str(h.path('z d'))})
    check('zsh with a folder of its own for its files', h.path('z d', zsh).exists() and not h.path(zsh).exists(), h.out)
    h.do('uninstall')
    check('uninstall finds it without the variable', not list(h.path('z d').iterdir()), h.out)
    if MAC:
        for there, used in ({'.profile'}, '.profile'), ({'.profile', '.bash_login'}, '.bash_login'), ({'.profile', '.bash_profile'}, '.bash_profile'):
            h = begin(shell, **{f.replace('.', '__'): b'x=1\n' for f in there})
            check(f'of {", ".join(sorted(there))} bash reads {used}', [f for f in sorted({*there, '.bash_profile'}) if h.path(f).exists() and '>>>' in h.path(f).read_text()] == [used] and h.path('.bash_profile').exists() == ('.bash_profile' in there), h.out)
            check('and a new window knows the name', *ask(h, shell, '-lc'))
    h = Home(); two_versions(5); h.put(AGENTS, V1); world.catalogue = [('demo', 'maker/skills', 3)]
    out = h.talk('1', '1', '2', '2', env={'SHELL': shell})
    check('in the dialogue it is said after the first skill, once', out.count(NEW_NAME) == 1 and re.search(rf'Done\. .*{re.escape(INSTALLED_NOW)}', out), out)
    h = Home(); two_versions(5); h.put(AGENTS, V1)
    tools = h.put('tools', {NAME: (1, '#!/bin/sh\necho theirs\n')}, '')
    h.do('enable', PAGE, env={'SHELL': '/bin/bash', 'PATH': f'{tools}:{h.path(".local/bin")}:{h.env()["PATH"]}'})
    check('the name starts something else, from a folder that comes first: it is said, and PATH stays as it is', h.code == 0 and f' Its name, {NAME}, starts something else here: ~/tools/{NAME}. Call it by its full path, ~/.local/bin/{NAME}. The name is enough once ~/.local/bin comes first in your PATH.' in h.out and 'is called by its name' not in h.out and not h.path('.bashrc').exists() and h.path('.local/bin', NAME).exists(), h.out)
    for before in None, '/gone/.skill-refresher/skill-refresher.sh':
        h = Home(); two_versions(5); h.put(AGENTS, V1); tools = h.put('tools', {NAME: (1, '#!/bin/sh\necho theirs\n')}, '')
        if before:
            h.path('.local/bin').mkdir(parents=True); h.path('.local/bin', NAME).symlink_to(before)
        h.do('enable', PAGE, env={'SHELL': '/bin/bash', 'PATH': f'{h.path(".local/bin")}:{tools}:{h.env()["PATH"]}'})
        check('it comes after our folder, as the starter for Windows does in WSL: the name is ours' + (', a dead link too' if before else ''), h.code == 0 and f'It is called by its name, {NAME}: for that' in h.out and h.path('.local/bin', NAME).exists(), h.out)


@scenario
def turning_off():
    h, r = Home(), two_versions(5)
    if WINDOWS:
        import winreg
        before = r'%SR_NONE%\bin;C:\Program Files\x;'
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, rf'Software\{KEY}') as k:
            winreg.SetValueEx(k, 'Path', 0, winreg.REG_SZ, before)
    r.push({'second/SKILL.md': md('second', 'x')}, ago=4)
    h.put(AGENTS, V1)
    h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
    h.do('status')
    check('status before anything is on', h.code != 0 or 'No skill' in h.out, h.out)
    h.do('enable', PAGE)
    h.do('enable', 'https://github.com/maker/skills/tree/main/second')
    h.do('disable')
    check('disable without a name gives the list', h.code == 1 and 'demo second' in h.out, h.out)
    h.do('disable', 'none')
    check('and with a wrong one', h.code == 1 and 'demo second' in h.out, h.out)
    h.do('disable', 'demo')
    check('disable takes one and leaves the skill', h.code == 0 and not (h.root / 'demo').exists() and len(h.tasks()) == 1 and h.has(AGENTS, LATER), h.out)
    check('status tells of the other', 'second' in h.do('status') and 'demo' not in h.out.replace('maker/', ''), h.out)
    if not WINDOWS:
        check('the program is called by its name', h.path('.local/bin', NAME).resolve() == h.installed().resolve())
        h.do('uninstall')
    else:
        check('the folder is in PATH, and what was there is as it was', user_path() == (f'{before}%USERPROFILE%\\.{NAME}\\.bin', winreg.REG_EXPAND_SZ), user_path())
        names = h.root / '.bin'
        check('the program does not lie beside the starters', sorted(p.name for p in names.iterdir()) == [NAME, f'{NAME}.cmd'])
        p = subprocess.run([str(names / f'{NAME}.cmd'), 'status'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('the starter starts it', p.returncode == 0 and b'second' in p.stdout, p)
        named = h.do('enable', 'second', env={'MSYSTEM': 'MINGW64'}).split('To see how it goes: ')[-1].strip()
        p = subprocess.run([git_bash(), '-c', named], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('in Git Bash the command it names starts it', p.returncode == 0 and b'second' in p.stdout, (named, p))
        by_its_name(names, h, 'second')
        quoted = subprocess.run(f'cmd /d /c ""{NAME}" status"', env={**h.env(), 'PATH': f'{names};{PATH}'}, cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('with the name in quotes too', quoted.returncode == 0 and b'second' in quoted.stdout, quoted)
        h.also = {'MSYSTEM': ''}
        named = h.do('enable', 'second').split('To see how it goes: ')[-1].strip()
        h.also = {}
        for shell in ['cmd', '/d', '/s', '/c'], [*POWERSHELL, '-Command'], ['pwsh', '-NoProfile', '-Command']:
            if shutil.which(shell[0]):
                line = f'{" ".join(shell)} "{named}"' if shell[0] == 'cmd' else [*shell, named]
                p = subprocess.run(line, env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
                check(f'in {pathlib.Path(shell[0]).stem} the command it names starts it, whatever the name of the home folder has in it', p.returncode == 0 and b'second' in p.stdout, (named, p))
        p = subprocess.run([str(names / f'{NAME}.cmd'), 'uninstall'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        h.out, h.code = (p.stdout + p.stderr).decode('utf-8', 'replace'), p.returncode
        check('and bears it that the program removes it', p.returncode == 0 and b'batch file' not in p.stderr + p.stdout, p)
        check('PATH is again as it was', user_path()[0].rstrip(';') == before.rstrip(';'), user_path())
    left = [str(p) for p in h.dir.rglob('*') if NAME in str(p.relative_to(h.dir)) or '.tasks' in str(p) and p.is_file()]
    check('uninstall leaves nothing', h.code == 0 and not left and h.has(AGENTS, LATER), f'{left} {h.out}')
    h.do('status')
    check('and then it says that it is not there', h.code == 1 and 'not installed' in h.out, h.out)

    # disable while a run waits for its next attempt, and while it downloads
    h, r = v1_enabled(0)
    on_sleep = h.when('sleep', 'disable', 'demo')
    world.down.add('github.com')
    h.daily()
    check('disable during the pause of a run: the run writes nothing back', not (h.root / 'demo').exists() and not h.tasks(), h.out)
    world.down.clear()
    on_sleep.unlink()
    h.do('enable', PAGE)
    started = []

    def hook(what):
        if 'raw' in what and 'tool.sh' in what and not started:
            started.append(subprocess.Popen(h.cmd('disable', 'demo'), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL))
            for _ in range(100):
                if not (h.root / 'demo/state').exists():
                    break
                time.sleep(0.1)
    world.hook = hook
    h.daily(2.1)
    world.hook = None
    started and started[0].wait()
    check('disable during a download: nothing is installed, nothing is left', started and h.has(AGENTS, {**V1, 'tool.sh': None}) and not (h.root / 'demo').exists() and not h.tasks(), h.out)


def as_a_mac(h):
    """The sh script takes this computer for a Mac. Only what it does with launchd can be looked at like this; where tests run on a Mac nothing is made up."""
    if not MAC:
        h.put('mac', {'uname': '#!/bin/sh\n[ "$1" = -sn ] || exec /bin/uname "$@"\necho "Darwin host"\n',
                      'date': '#!/bin/sh\ncase "$1 $2" in "-j -u") exec /bin/date -u -d "$5" "$6" ;; "-r "*) exec /bin/date -d "@$2" "$3" ;; "-u -r") exec /bin/date -u -d "@$3" "$4" ;; esac\nexec /bin/date "$@"\n'}, '')
        for f in h.path('mac').iterdir():
            f.chmod(0o755)
        h.also = {'PATH': f'{h.path("mac")}:{h.env()["PATH"]}'}


@scenario
def when_it_is_started():
    """What the scheduler is told: at login and at noon, and a start that was missed is made up for. tests/real.py asks the real one what it has made of that."""
    h, r = Home(), world.repo('maker/skills', {f'skills/s{i}/SKILL.md': md(f's{i}', 'x') for i in range(5)})
    for i in range(5):
        h.put(AGENTS, {'SKILL.md': md(f's{i}', 'x')}, f's{i}')
        h.do('enable', f'https://github.com/maker/skills/tree/main/skills/s{i}')
    told = lambda: [h.path('.tasks', task).read_text(encoding='utf-8') for task in h.tasks()]
    if WINDOWS:
        def holds(lines, i):
            _, login, noon, how, who = lines.splitlines()
            return (login == f'MSFT_TaskLogonTrigger start= delay=PT{20 * i}S every= within=' and
                    re.fullmatch(r'MSFT_TaskDailyTrigger start=\d{4}-\d\d-\d\dT12:00:00 delay= every=1 within=PT15M', noon) and how == 'missed=True battery=True True enabled=True')
        check('at login, one after another; at noon, whatever the zone; a missed start is made up for, on battery too', len(told()) == 5 and all(holds(x, i) for i, x in enumerate(told())), told())
        for i in 3, 0, 4, 1, 2:
            h.do('enable', f's{i}', '--safe-days', '3')
        check('made anew in another order, each keeps its place', all(holds(x, i) for i, x in enumerate(told())), told())
        for i in range(5):
            h.edit(f's{i}', task='2')
        for i in 4, 2, 0, 1, 3:
            h.daily(name=f's{i}')
        check('and when they are brought to the present form', all(holds(x, i) for i, x in enumerate(told())) and h.state('s4')['task'] == '3', told())
        for i in range(12):
            shutil.copytree(h.root / 's0', h.root / f'x{i}')
        h.put(AGENTS, {'SKILL.md': md('s5', 'x')}, 's5'); r.push({'skills/s5/SKILL.md': md('s5', 'x')}, ago=4)
        h.do('enable', 'https://github.com/maker/skills/tree/main/skills/s5')
        check('nobody waits longer than five minutes: the eighteenth goes with the third', h.code == 0 and holds(h.path('.tasks', next(x for x in h.tasks() if x.startswith(f'{NAME}.s5'))).read_text(), 2), (h.out, told()))
        return
    if not MAC:
        timer = re.compile(r'\[Unit\]\n.*\n\n\[Timer\]\nOnStartupSec=1\nOnCalendar=\*-\*-\* 12:(0\d|1[0-4]):00\nPersistent=true\n\n\[Install\]\nWantedBy=timers.target\n')
        check('at login and at noon; a missed start is made up for', len(told()) == 5 and all(timer.fullmatch(x) for x in told()), told())
    h, r = Home(), two_versions(5)
    as_a_mac(h); h.put(AGENTS, V1); h.path('loads').write_text('')
    h.do('enable', PAGE)
    plist = h.path(f'Library/LaunchAgents/{NAME}.demo.plist')
    d = plistlib.loads(plist.read_bytes()) if plist.exists() else {}
    when = d.get('StartCalendarInterval', {})
    check('macOS: at login and at noon; launchd makes up for a missed start by itself', d.get('RunAtLoad') is True and when.get('Hour') == 12 and when.get('Minute') in range(15) and sorted(when) == ['Hour', 'Minute'] and h.code == 0, (d, h.out))
    loads, seen = lambda: h.path('loads').read_text().count('\n'), lambda: (plist.stat().st_mtime_ns, plist.stat().st_ino, loads())
    was = seen()
    check('(it was loaded once)', was[2] == 1, was)
    h.do('enable', 'demo', '--safe-days', '3'); h.do('install', PAGE, 'Universal'); h.do('enable', '--all')
    check('macOS tells the person whenever that file is written: another wait or the same command again leaves it as it is', seen() == was and h.state()['days'] == '3', (was, seen(), h.out))
    h.edit(task='0'); h.daily()
    check('and so does a run that is to bring it to the present form', seen() == was and h.state()['task'] == '1', (was, seen(), h.state()))
    h.sleeps(); h.do('enable', 'demo')
    check('one that is switched off is loaded again when a person enables the skill, and not written', seen()[:2] == was[:2] and loads() == 2 and h.code == 0, (was, seen(), h.out))
    h.edit(checked=str(datetime.date.today() - datetime.timedelta(9))); h.do('enable', 'demo')
    check('not checked for a week, though it is loaded: it is loaded anew, and not written', seen()[:2] == was[:2] and loads() == 3 and h.code == 0, (was, seen(), h.out))
    h.path('loads').write_text('\n' * 2)
    h.sleeps(); h.edit(task='0'); h.daily()
    check('a run does not switch it on', loads() == 2 and h.path('.tasks-off', f'{NAME}.demo').exists(), seen())
    was = seen(); h.path('over-ssh').write_text(''); h.path('.tasks', f'{NAME}.demo').unlink(); h.do('enable', 'demo', '--safe-days', '2')
    check('over ssh, where launchd does not say what runs for the screen: one that is not loaded is loaded', h.code == 0 and h.tasks() and seen()[:2] == was[:2] and h.state()['days'] == '2', (h.out, seen()))
    h.path('over-ssh').unlink(); h.path('loads').write_text('\n' * 2)
    plist.write_text(plist.read_text().replace('Hour</key><integer>12<', 'Hour</key><integer>3<'))
    h.do('enable', 'demo')
    check('one that says something else is written and loaded', plistlib.loads(plist.read_bytes())['StartCalendarInterval'] == when and loads() == 3, plist.read_text())
    h.do('uninstall')
    check('and uninstall takes it away', not plist.exists() and not h.tasks(), h.out)


@scenario
def the_systemd_of_the_person():
    """Linux: what this shell calls XDG_RUNTIME_DIR and XDG_CONFIG_HOME says nothing of the systemd that the person has: that one is asked."""
    if WINDOWS or MAC:
        return
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    h.path('runs', str(os.getuid()), 'systemd').mkdir(parents=True); h.path('at').write_text('')
    at = h.path('its own/systemd/user')
    h.path('units').write_text(f'UnitPath=/run/user/1/systemd/transient "{h.dir}/its own/systemd/user.control" "{at}" /etc/systemd/user /run/user/1/systemd/user "{h.dir}/its data/systemd/user" /usr/lib/systemd/user\n')
    stamp = h.path('its data/systemd/timers', f'stamp-{NAME}.demo.timer'); stamp.parent.mkdir(parents=True); stamp.write_text('')
    env = {'SR_RUNS': str(h.path('runs')), 'XDG_RUNTIME_DIR': '/somebody/else', 'XDG_CONFIG_HOME': str(h.path('another'))}
    h.do('enable', PAGE, env=env)
    check('the files of the task go where its systemd looks', h.code == 0 and h.tasks() and sorted(f.name for f in at.iterdir()) == [f'{NAME}.demo.service', f'{NAME}.demo.timer'] and not h.path('another/systemd').exists(), h.out)
    check('and it is asked where it is, not where the shell says', set(h.path('at').read_text().splitlines()) == {str(h.path('runs', str(os.getuid())))}, h.path('at').read_text())
    (at / 'timers.target.wants').mkdir(); (at / 'timers.target.wants' / f'{NAME}.demo.timer').symlink_to('nowhere')
    h.do('disable', 'demo', env=env)
    check('they are taken from there, with the link and the mark of the last start', h.code == 0 and not [f for f in at.rglob('*') if NAME in f.name] and not stamp.exists() and not h.tasks(), (h.out, list(at.rglob('*'))))


@scenario
def uninstall_of_what_is_left():
    """Many people delete the folder of a program first. What the scheduler and the shell still have is taken away all the same."""
    rc = {} if WINDOWS else {'SHELL': '/bin/bash', 'PATH': f'{WORK / "bin"}:/usr/bin:/bin:/usr/sbin:/sbin'}
    lines = '.bash_profile' if MAC else '.bashrc'

    def two(gone):
        if WINDOWS:
            set_path(r'C:\x')
        h, r = Home(), two_versions(5)
        h.also = rc; h.put(AGENTS, V1); h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
        r.push({'second/SKILL.md': md('second', 'x')}, ago=4)
        h.do('enable', PAGE); h.do('enable', 'https://github.com/maker/skills/tree/main/second')
        check('(both are on)', len(h.tasks()) == 2 and (h.path(lines).exists() if not WINDOWS else NAME in user_path()[0]), h.out)
        shutil.rmtree(h.root / gone if gone else h.root)
        return h
    name = ', the folder ~\\.skill-refresher\\.bin in the PATH variable of your account' if WINDOWS else f', the link to it in ~/.local/bin, its lines in ~/{lines}'
    clean = lambda h: not h.root.exists() and not h.tasks() and h.has(AGENTS, LATER) and (user_path()[0] == r'C:\x' if WINDOWS else not h.path('.local/bin', NAME).is_symlink() and not (h.path(lines).exists() and h.path(lines).read_bytes()))
    h = two('')
    h.do('status')
    check('without the folder it is not installed', h.code == 1 and 'is not installed' in h.out, h.out)
    h.do('uninstall')
    check('but uninstall takes away what is left, and says what', h.code == 0 and h.out == f'The program is gone, and with it: its tasks in the system\'s scheduler{name}. The skills stay where they are.\n' and clean(h), h.out)
    h.do('uninstall')
    check('and a second time there is nothing', h.code == 1 and 'is not installed' in h.out and 'Nothing was changed' in h.out and not h.root.exists(), h.out)
    h = two('demo')
    h.do('uninstall')
    check('only the folder of one skill is gone: its task goes too', h.code == 0 and clean(h), h.out)
    if not WINDOWS:
        h = two('')
        for f in h.dir.rglob(f'{NAME}.*'):   # the units or the plists
            if '.tasks' not in str(f):
                f.unlink()
        h.do('uninstall')
        check('the files of the tasks are gone too, but the scheduler still has them: they are taken from it', h.code == 0 and clean(h), (h.out, h.tasks()))
        # The home folder gets another name, or its disk another place
        for link_of_before in False, True:
            h = Home(); two_versions(5); h.also = rc; h.put(AGENTS, V1)
            h.do('enable', PAGE); at = h.path('.local/bin', NAME)
            if link_of_before:   # up to 0.8.1 it had the whole path
                at.unlink(); at.symlink_to(h.installed())
            new = h.dir.with_name(h.dir.name + ' anew'); h.dir.rename(new); h.dir, h.root, at = new, new / f'.{NAME}', new / '.local/bin' / NAME
            check('the home folder has another name: the link still leads to the program' if not link_of_before else '(that of before leads nowhere)', at.exists() != link_of_before, os.readlink(at))
            h.do('enable', PAGE)
            check('and after the next enable', h.code == 0 and at.exists() and os.path.samefile(at, h.root / SCRIPT.name) and os.readlink(at).startswith('../'), (h.out, os.readlink(at)))
    h = two('')
    if WINDOWS:   # only the tasks of this user
        h.path('.tasks', f'{NAME}.demo.Somebody').write_text('x\nuser=S-1-5-21-1-2-3-4'); h.path('.tasks', f'{NAME}.demo.Nobody').write_text('x\nuser=NO\\such one')
        h.do('uninstall')
        check('the tasks of other users stay', h.code == 0 and h.tasks() == [f'{NAME}.demo.Nobody', f'{NAME}.demo.Somebody'], (h.tasks(), h.out))
        for task in h.tasks():
            h.path('.tasks', task).unlink()
        h = two('')
    world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
    address = f'{world.web}raw.githubusercontent.com/Elexort/{NAME}/main/{SCRIPT.name}'
    world.asked.clear()
    p = subprocess.run([*POWERSHELL, '-Command', f"Set-Location '{WORK}'; & ([scriptblock]::Create((irm {address}))) uninstall; \"at $PWD\""] if WINDOWS else ['sh', '-c', f'curl -fsSL "{address}" | sh -s -- uninstall'],
                       env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
    out = (p.stdout + p.stderr).decode('utf-8', 'replace')
    check('from the web too, and for that the program is not downloaded once more', p.returncode == 0 and 'The program is gone, and with it: its tasks' in out and clean(h) and len(world.asked) == 1 and (not WINDOWS or f'at {WORK}' in out), (out, world.asked))

    # The installed copy is damaged
    for what, damage in ('cut off', lambda b: b[:len(b) // 2]), ('empty', lambda b: b''):
        h = two('demo')
        h.installed().write_bytes(damage(h.installed().read_bytes()))
        world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
        h.do('status', script=program())
        check(f'the installed copy is {what}: the one that is started puts itself in its place', h.code == 0 and 'second (Universal) ENABLED' in h.out and h.installed().read_bytes() == program().read_bytes(), h.out)
        h.installed().write_bytes(damage(h.installed().read_bytes()))
        h.do('enable', PAGE, script=program())
        check('with enable too', h.code == 0 and h.state() and h.installed().read_bytes() == program().read_bytes(), h.out)
        h.installed().write_bytes(damage(h.installed().read_bytes()))
        h.do('uninstall', script=program())
        check('and uninstall needs none', h.code == 0 and clean(h), h.out)
    if WINDOWS:
        set_path()


STILL_HERE = 'This program itself is still there. To delete it too: '


@scenario
def its_own_skill_goes_with_it():
    """Our skill tells agents how to use the program, so it goes with the program, where it is still as it was put there. Every other skill stays."""
    def begin():
        h = Home(); two_versions(5); h.put(AGENTS, V1); h.path('.cursor').mkdir(); h.path('.claude').mkdir()
        r = world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes(), f'skills/{NAME}/SKILL.md': md(NAME, 'how to'), f'skills/{NAME}/more/a b.txt': 'x'}, id=OWN_ID)
        h.do('enable', PAGE); h.do('install', f'https://github.com/Elexort/{NAME}/tree/main/skills/{NAME}', 'Claude', 'Code', 'Universal')
        check('(both are on)', h.code == 0 and len(h.tasks()) == 2 and h.path(AGENTS, NAME, 'more/a b.txt').exists() and h.path(CLAUDE, NAME, 'SKILL.md').exists(), h.out)
        return h, r
    h, r = begin()
    h.do('uninstall')
    check('uninstall takes it out of every program, says so, and leaves the other skill', h.code == 0 and ', its skill for agents in Universal, Claude Code. The other skills stay where they are.\n' in h.out and not h.path(AGENTS, NAME).exists() and not h.path(CLAUDE, NAME).exists() and h.has(AGENTS, LATER) and not h.root.exists(), h.out)
    h, r = begin()
    h.put(CLAUDE, {'SKILL.md': md(NAME, 'mine')}, NAME); h.put(AGENTS, {'notes.txt': 'mine'}, NAME)
    h.do('uninstall')
    check('one that was edited, or has something more, stays, and its folder is named', h.code == 0 and h.path(AGENTS, NAME, 'more/a b.txt').exists() and h.path(CLAUDE, NAME, 'SKILL.md').exists() and
          all(f'~{os.sep}{d.replace("/", os.sep)}{os.sep}{NAME} was left: it is not as this program has put it there.' in h.out for d in (AGENTS, CLAUDE)) and h.out.endswith('The skills stay where they are.\n'), h.out)
    h, r = begin()
    h.do('disable', 'demo')
    check('one is still enabled: no word of the program', STILL_HERE not in h.out, h.out)
    h.do('disable', NAME)
    check('the last one is disabled: it is said that the program is still there, and how to delete it', h.code == 0 and re.search(rf'(?m)^{re.escape(STILL_HERE)}.*uninstall$', h.out) and h.path(AGENTS, NAME, 'SKILL.md').exists(), h.out)
    h.do('uninstall')
    check('uninstall knows its skill after that too', h.code == 0 and not h.path(AGENTS, NAME).exists() and not h.path(CLAUDE, NAME).exists(), h.out)
    h, r = begin()
    h.do('disable', '--all')
    check('disable --all says it once', h.out.count(STILL_HERE) == 1, h.out)
    h.do('disable', '--all')
    check('and not where nothing was changed', STILL_HERE not in h.out and 'Nothing was changed' in h.out, h.out)
    unknown = f'{NAME} was left: nothing tells any more whether this program has put it there. If it is'
    h = Home(); two_versions(5); h.put(AGENTS, V1); h.put(AGENTS, {'SKILL.md': md(NAME, 'somebody else\'s')}, NAME)
    h.do('enable', PAGE); h.do('uninstall')
    check('one that this program has never put there stays', h.code == 0 and h.path(AGENTS, NAME, 'SKILL.md').exists() and h.has(AGENTS, LATER) and h.out.count(unknown) == 1, h.out)
    h, r = begin()
    shutil.rmtree(h.root); h.do('uninstall')
    check('the folder of the program is gone, and with it what it knew: so the answer claims no edit', h.code == 0 and h.path(AGENTS, NAME, 'SKILL.md').exists() and h.out.count(unknown) == 2 and 'it is not as' not in h.out, h.out)
    for away in True, False:
        h, r = begin()
        h.do('disable', NAME); wipe(h.path(CLAUDE, NAME)); mine = h.put(CLAUDE, {'SKILL.md': md(NAME, 'quite', 'another'), 'mine.txt': 'mine'}, NAME)
        h.do('install', f'https://github.com/Elexort/{NAME}/tree/main/skills/{NAME}', 'Claude', 'Code')
        check('(it has come in the place of another one, and the note tells of that)', h.code == 0 and sorted(f.name for f in mine.iterdir()) == ['SKILL.md', 'WHERE_ARE_MY_OLD_FILES.txt', 'more'], h.out)
        if not away:
            wipe(h.away)
        h.do('uninstall')
        check('our own note is no edit: it goes with the skill, but stays while it is of use', h.code == 0 and ', its skill for agents in Universal, Claude Code.' in h.out and [f.name for f in mine.iterdir()] == ['WHERE_ARE_MY_OLD_FILES.txt'] if away else not mine.exists(), h.out)
        check('and that is said', h.out.count('WHERE_ARE_MY_OLD_FILES.txt was left: it says where your former files are.') == away, h.out)
    h, r = begin()
    out = h.talk(row('Choose all'), row('Disable automatic updates'), ESC)
    check('the dialogue says it too', out.count(STILL_HERE) == 1 and not h.tasks(), out)


@scenario
def whatever_the_language_of_windows():
    """In Turkish "I" and "i" are two letters, to -like, -match, -replace and the tables of PowerShell too. The script sets that aside for itself, and puts it back."""
    if not WINDOWS:
        return
    h = Home()
    r = world.repo('maker/AI-skills', under('skills/demo', {**V1, 'INFO I.txt': 'I'})); r.push(under('skills/demo', {**V2, 'INFO I.txt': 'II'}), ago=5)
    h.put(AGENTS, {**V1, 'INFO I.txt': 'mine'})
    turkish = h.path('turkish.ps1')
    text = program().read_text(encoding='utf-8')
    turkish.write_text("[Threading.Thread]::CurrentThread.CurrentCulture = 'tr-TR'\n" + text, encoding='utf-8', newline='\n')
    check('(Windows PowerShell tells the two apart there)', subprocess.run([*POWERSHELL, '-Command', "[Threading.Thread]::CurrentThread.CurrentCulture = 'tr-TR'; 'I' -match '^[a-z]$'"], capture_output=True).stdout.strip() == b'False')
    h.installed().parent.mkdir(parents=True); h.installed().write_bytes(turkish.read_bytes())
    h.do('enable', 'https://github.com/maker/AI-skills/tree/main/skills/demo')
    check('an address with an I is taken, and a name with one is shown', h.code == 0 and h.state() and h.state()['repo'] == 'maker/AI-skills' and 'INFO I.txt' in h.out and '?' not in h.out, h.out)
    h.do('disable', 'demo')
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': {'demo': {'source': 'maker/AI-skills', 'sourceType': 'github', 'sourceUrl': 'https://github.com/maker/AI-skills.git', 'skillPath': 'skills/demo/SKILL.md'}}}))
    h.do('enable', 'demo')
    check('and one that another installer has written down', h.code == 0 and h.state() and h.state()['repo'] == 'maker/AI-skills', h.out)
    p = subprocess.run([*POWERSHELL, '-Command', f"[Threading.Thread]::CurrentThread.CurrentCulture = 'tr-TR'; & ([scriptblock]::Create([IO.File]::ReadAllText('{str(program())}'))) status; \"then $([Threading.Thread]::CurrentThread.CurrentCulture)\""], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
    check('the session from which it was started keeps its language', b'then tr-TR' in p.stdout, p)


@scenario
def every_program_and_what_is_said():
    text = lambda *more: {'SKILL.md': md('demo', 'one', 'two', 'three', *more), 'x.sh': ' '.join(more) or 'x'}
    other = {'SKILL.md': md('demo', 'quite', 'another', 'text'), 'y.sh': 'y'}
    CODEX_OWN = '.codex/skills'

    def two(**more):
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', text()), age=90)
        r.push(under('skills/demo', text('four')), ago=50)
        h.path('.codex').mkdir()
        h.path('.codex/settings').write_text('x')
        return h
    # Codex reads the shared folder and has the skill in its own as well: with --for-all it goes as with its name.
    for how in ['--for-all'], ['codex']:
        h = two()
        h.put(AGENTS, text())
        h.put(CODEX_OWN, {**text(), 'SKILL.md': md('demo', 'one', 'two', 'three', 'mine'), 'login.txt': 'key'})
        h.do('install', PAGE, *how)
        check(f'{how[0]}: an edited older copy beside the shared folder becomes the author\'s, and its program is named', h.code == 0 and h.has(CODEX_OWN, {**text('four'), 'login.txt': 'key'}) and h.has(AGENTS, text('four')) and 'Codex' in h.out.split('It will update')[0] and 'Left alone' not in h.out, h.out)
        h = two()
        h.put(AGENTS, text())
        h.put(CODEX_OWN, other)
        h.do('install', PAGE, *how)
        check(f'{how[0]}: another skill there goes, and it is said that Codex reads the shared folder', h.code == 0 and h.has(AGENTS, text('four')) and not h.path(CODEX_OWN, 'demo').exists() and 'Codex reads the universal folder' in h.out, h.out)
        for what in 'folder', 'file', 'dead link':
            h = two()
            at = h.path(CODEX_OWN, 'demo')
            at.parent.mkdir()
            if what == 'folder':
                h.put(CODEX_OWN, {'notes.txt': 'n'})
            elif what == 'file':
                at.write_text('x')
            elif WINDOWS:
                h.path('gone').mkdir()
                subprocess.run(['cmd', '/c', 'mklink', '/J', str(at), str(h.path('gone'))], capture_output=True, check=True)
                h.path('gone').rmdir()
            else:
                at.symlink_to(h.path('gone'))
            h.do('install', PAGE, *how)
            check(f'{how[0]}: a {what} without SKILL.md there is left alone, and that is said once', h.code == 0 and os.path.lexists(at) and h.out.replace('\\', '/').count('.codex/skills/demo is there, but has no SKILL.md: left alone.') == 1, h.out)
        if not WINDOWS:
            h = two()
            h.put(AGENTS, text())
            h.put('Documents', text())
            h.path(CODEX_OWN).mkdir()
            h.path(CODEX_OWN, 'demo').symlink_to(h.path('Documents', 'demo'))
            h.do('install', PAGE, *how)
            check(f'{how[0]}: a link gives way, what it leads to is not touched, and only that is said', h.code == 0 and h.has('Documents', text()) and not h.path(CODEX_OWN, 'demo').is_symlink() and h.out.count('\nReplaced in Codex: a link to ~/Documents/demo. What it led to stays as it is.\n') == 1 and 'What lies there' not in h.out, h.out)

    h = two()
    h.path('.codex/settings').unlink()
    h.put(AGENTS, text())
    edited = {**text(), 'SKILL.md': md('demo', 'one', 'two', 'three', 'mine')}
    h.put(CODEX_OWN, edited)
    h.do('install', PAGE, '--for-all')
    check('--for-all: a folder with nothing but skills counts as a program too, so an edited copy there becomes the author\'s', h.code == 0 and h.has(CODEX_OWN, text('four')) and h.has(AGENTS, text('four')) and h.moved(CODEX_OWN) == {'SKILL.md': edited['SKILL.md']} and 'Left alone' not in h.out, h.out)

    # Whose a folder under git is comes first.
    h = two()
    h.put(AGENTS, text())
    clone = h.put('.claude/skills', other)
    for a in ['init', '-q'], ['add', '-A'], ['-c', 'user.name=t', '-c', 'user.email=t@t', 'commit', '-qm', 'x']:
        subprocess.run(['git', '-C', str(clone), *a], check=True, capture_output=True)
    h.do('enable', PAGE)
    h.do('install', PAGE, 'claude-code')
    check('with install it could give way, so it is said what is in the way', h.code == 1 and 'push them or take them back first' in h.out, h.out)
    out = h.do('status')
    check('a repository of the person\'s own is another skill: nothing about pushing', 'another skill of this name' in out and 'pushed' not in out, out)

    # Another repository has the name now.
    h, r = v1_enabled(5)
    world.delete(r)
    world.repo('maker/skills', under('skills/demo', LATER), age=10)
    h.do('enable', 'demo')
    check('enable with the name: another repository has the name now', h.code == 1 and 'has the name maker/skills no longer: another one' in h.out and 'no public repository' not in h.out, h.out)
    world.hook = lambda what: world.down.add('github.com') if 'repos/maker/skills' in what else None
    h.do('enable', 'demo')
    world.hook = None
    check('(no answer to that question is not "there is none")', h.code == 1 and 'github.com' in world.down and 'no public repository' not in h.out and 'Nothing was changed' in h.out, h.out)
    world.down.clear()
    h.do('enable', PAGE)
    check('enable with the address says that it is another repository', h.code == 0 and 'another repository, which has this name no longer' in h.out and 'take that back' not in h.out, h.out)
    world.delete(world.names['github.com', 'maker/skills'])
    h.do('enable', 'demo')
    check('and none, if there is none', h.code == 1 and 'there is no public repository maker/skills' in h.out, h.out)


@scenario
def the_last_before_the_trial():
    OTHER = PAGE.replace('maker', 'other')
    ours = {'SKILL.md': md('demo', 'one', 'two', 'three'), 'x.sh': 'x'}
    theirs = {'SKILL.md': md('demo', 'quite', 'another', 'skill'), 'y.sh': 'y'}

    def both():
        h = Home()
        world.repo('maker/skills', under('skills/demo', ours), age=50)
        world.repo('other/skills', under('skills/demo', theirs), age=50)
        return h
    # Kept up to date through a link, and then it gets another source: what the link leads to is not touched, whichever program is named.
    for how, over in (['install', PAGE, 'claude-code'], ['.claude/skills']), (['install', PAGE, 'universal'], [AGENTS]), (['install', PAGE, '--for-all'], [AGENTS, '.claude/skills']):
        for edit in None, 'my y':
            h = both()
            h.put('Documents', theirs)
            link(h.path(AGENTS, 'demo'), h.path('Documents/demo'))
            h.do('install', OTHER, 'claude-code')
            check('(it is on, through the link)', h.state() and any('Documents' in d for d in h.state()['dir']) and h.has('.claude/skills', theirs), (h.out, h.state()))
            if edit:
                h.put('Documents', {'y.sh': edit})
            h.do(*how)
            is_as = lambda: h.has('Documents', {**theirs, 'y.sh': edit or 'y', 'x.sh': None}) and all(h.has(d, {**ours, 'y.sh': None} if d in over else theirs if d != AGENTS else {}) for d in (AGENTS, '.claude/skills')) \
                and (h.path(AGENTS, 'demo').resolve() == h.path(AGENTS).resolve() / 'demo') == (AGENTS in over)
            check(f'{how[2]}: what the link leads to stays{" with the edit" if edit else ""}, the link gives way if it is in a program named, and that is said once', h.code == 0 and is_as()
                  and h.out.count(f'\nReplaced in Universal: a link to ~{os.sep}{pathlib.Path("Documents/demo")}. What it led to stays as it is.\n') == (AGENTS in over) and ('Not updated any more' in h.out) == (len(over) == 1), (h.out, h.state()))
            h.daily()
            check('and the next day', is_as() and 'up to date' in h.do('status'), (h.out, h.state()))
    # Two links to one folder.
    h = both()
    h.put('Documents', theirs)
    for d in AGENTS, '.claude/skills':
        link(h.path(d, 'demo'), h.path('Documents/demo'))
    h.do('enable', OTHER)
    own = lambda d: h.has(d, {**ours, 'y.sh': None}) and h.path(d, 'demo').resolve() == h.path(d).resolve() / 'demo'
    h.do('install', PAGE, 'claude-code')
    check('two links to one folder: that of the program named gives way', h.has('Documents', {**theirs, 'x.sh': None}) and own('.claude/skills') and h.path(AGENTS, 'demo').resolve() == h.path('Documents/demo').resolve() and ' in Universal, which stays as it is.' in h.out, (h.out, h.state()))
    h.do('install', PAGE, 'universal')
    check('and then the other', h.has('Documents', {**theirs, 'x.sh': None}) and own('.claude/skills') and own(AGENTS), (h.out, h.state()))

    # The link was to give way when the version has waited, and before that day comes the person goes over to another source.
    for what in 'a fork with the same SKILL.md', 'another text':
        for how in ['install', OTHER, 'universal'], ['install', OTHER, 'claude-code'], ['enable', OTHER]:
            goes = how[-1] == 'universal'
            h = Home()
            old = world.repo('maker/skills', under('skills/demo', ours), age=90)
            old.push({'skills/demo/SKILL.md': md('demo', 'one', 'two', 'three', 'four')}, ago=0.5)
            new = {**ours, 'fork.sh': 'f'} if 'fork' in what else theirs
            world.repo('other/skills', under('skills/demo', new), age=50)
            lies = h.put('Documents', {**ours, 'x.sh': 'edited'})
            link(h.path(AGENTS, 'demo'), lies)
            h.do('enable', PAGE)
            h.do('install', PAGE, 'universal')
            check('(the link waits to give way)', h.state()['waiting'] and h.state()['dir'][-1].startswith('in link '), (h.out, h.state()))
            said = h.do(*how), h.state()['dir']
            h.daily()
            check(f'{how[0]} {how[2:]}, {what}: a link that was still to give way {"goes" if goes else "stays"}, and what it leads to stays', h.has('Documents', {**ours, 'x.sh': 'edited', 'y.sh': None, 'fork.sh': 'f' if 'fork' in what and not goes else None}) and (h.path(AGENTS, 'demo').resolve() == lies.resolve()) == (not goes)
                  and (not goes or h.has(AGENTS, new)) and (how[-1] != 'claude-code' or h.has('.claude/skills', new)), (said, h.state()))

    # The first install was broken off while the old skill gave way.
    for at in 'there', 'out', 'away':
        h = set_up(ours)
        world.repo('other/skills', under('skills/demo', theirs), age=50)
        broken_exchange(h, AGENTS, theirs, ours, at)
        h.do('enable', 'demo')
        check(f'enable with the name goes on from an install that was broken off half way, the old one was {at}', h.moved(AGENTS) == theirs and h.code == 0 and 'no folder' not in h.out and h.has(AGENTS, {**ours, 'y.sh': None}) and not h.path(AGENTS, f'.{NAME}.demo').exists() and 'up to date' in h.do('status'), (h.out, h.state()))

    # An edit made after an install that was broken off before the first file.
    for how in ['run', 'demo'], ['enable', 'demo'], ['enable', PAGE], ['disable', 'demo'], ['install', PAGE, 'universal']:
        h = Home()
        r = world.repo('maker/skills', under('skills/demo', {**ours, 'z': 'z'}), age=50)
        r.push({'skills/demo/z': 'z 2'}, ago=30)
        h.put(AGENTS, {**ours, 'z': 'z'})
        h.do('install', PAGE, 'universal')
        broken_off(h, AGENTS, {**ours, 'z': 'z'}, {**ours, 'z': 'z 2'}, [])
        state = h.root / 'demo/state'
        state.write_text(state.read_text(encoding='utf-8').replace('dir new ', 'dir all ').replace('day ' + h.state()['day'], 'day 2000-01-01'), encoding='utf-8', newline='\n')
        h.put(AGENTS, {'x.sh': 'edited since'})
        h.do(*how)
        ends = 'x' if how[0] == 'install' else 'edited since'
        check(f'{" ".join(how[:1])}: what was edited after the break {"is replaced, for it was asked for again" if ends == "x" else "stays"}, and the rest comes', h.has(AGENTS, {**ours, 'x.sh': ends, 'z': 'z 2'}) and (how[0] in ('disable', 'install') or 'x.sh' in h.do('status')), (h.out, h.code))


@scenario
def renamed_and_taken_over():
    h, r = on()
    world.rename(r, 'better/name')
    r.push({'README.md': 'we have a new name'})
    h.daily()
    check('a new name is learnt with the next commit, wherever it is', h.state()['repo'] == 'better/name' and h.state()['head'] == r.head, h.state())
    h, r = v1_enabled(5)
    world.rename(r, 'better/name')
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()
    h.daily(2.1)
    check('a renamed repository goes on', h.has(AGENTS, {'new.txt': 'n'}), h.state())
    evil = world.repo('maker/skills', under('skills/demo', {**LATER, 'evil.txt': 'e'}), age=0)
    r.push({'skills/demo/new.txt': 'n2'})
    h.daily()
    h.daily(2.1)
    check('a stranger under the old name gives nothing', h.has(AGENTS, {'evil.txt': None}))
    h.daily()
    check('and the true one goes on under its new name', h.has(AGENTS, {'new.txt': 'n2'}) and h.state()['repo'] == 'better/name', h.state())
    h, r = v1_enabled(5)
    world.delete(r)
    world.repo('maker/skills', under('skills/demo', {**LATER, 'evil.txt': 'e'}), age=0)
    h.daily()
    h.daily(10)
    check('one deleted and made anew by a stranger gives nothing', h.has(AGENTS, {**LATER, 'evil.txt': None}) and 'no longer' in h.do('status'), h.out)


    h, r = v1_enabled(5)
    world.rename(r, 'better/name')
    world.repo('maker/skills', under('skills/demo', {**LATER, 'evil.txt': 'e'}), age=0)
    h.daily()
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()
    h.daily(2.1)
    check('renamed, the old name taken, and only then a new version', h.has(AGENTS, {'new.txt': 'n', 'evil.txt': None}), h.state())
    h, r = Home(), two_versions(5, host='codeberg.org')
    h.put(AGENTS, V1)
    h.do('enable', 'https://codeberg.org/maker/skills/src/branch/main/skills/demo')
    check('(on Codeberg)', h.has(AGENTS, LATER), h.out)
    world.delete(r)
    world.repo('maker/skills', under('skills/demo', {**LATER, 'evil.txt': 'e'}), age=0, host='codeberg.org')
    h.daily()
    h.daily(10)
    check('one made anew by a stranger gives nothing on Codeberg either', h.has(AGENTS, {'evil.txt': None}) and 'no longer' in h.do('status'), h.out)
    h, r = Home(), two_versions(50)
    h.put(AGENTS, {**V1, 'SKILL.md': LATER['SKILL.md']})
    r.new_branch(under('skills/demo', {**LATER, 'evil.txt': 'e'}))
    h.do('enable', PAGE)
    check('an old repository with a main branch made today: it waits', h.code == 0 and h.has(AGENTS, {'evil.txt': None}) and h.state()['waiting'], h.out)
    h, r = Home(), world.repo('maker/skills', under('skills/demo', LATER))
    h.put(AGENTS, {**V1, 'SKILL.md': LATER['SKILL.md']})
    h.do('enable', PAGE)
    check('one that nobody has touched since it was made: at once', h.has(AGENTS, {'tool.sh': V2['tool.sh'], ODD: V1[ODD]}) and 'edited or damaged' in h.out, h.out)


@scenario
def the_program_itself():
    old, new = program(), program('0.9.0')
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    brought = h.put('brought', {SCRIPT.name: new.read_text(encoding='utf-8')}, name='')
    h.do('enable', PAGE, script=brought / SCRIPT.name)
    check('brought inside a skill, it puts itself into the shared folder', h.code == 0 and h.installed().read_bytes() == new.read_bytes() and h.state(), h.out)
    check('and leaves the folder it came in alone', [p.name for p in brought.iterdir()] == [SCRIPT.name])
    h.do('enable', PAGE, script=old)
    check('an older one leaves the newer in place', h.code == 0 and h.installed().read_bytes() == new.read_bytes())
    newer = program('0.12.0')   # newer than 0.9.0, though not by its letters
    h.do('enable', PAGE, script=newer)
    check('a newer one takes its place', h.code == 0 and h.installed().read_bytes() == newer.read_bytes(), h.out)
    check('status tells its version', h.do('status').endswith(f'\n\n{NAME} 0.12.0\n') and h.code == 0, h.out)
    for ask in '--help', '-h', 'help', 'enable demo --help', '-h status':
        out = h.do(*ask.split())
        check(f'{ask}: every command and flag', h.code == 0 and all(f'{NAME} {c}' in out for c in ('enable <skill>', 'enable --all', 'install <address> <programs>', 'install <address> --for-all', 'status', 'disable <skill>', 'disable --all', 'uninstall'))
              and '--safe-days N' in out and max(map(len, out.splitlines())) < 120, out)
    was = h.state(), h.tasks()
    for wrong in ['none-such'], ['enable'], ['status', 'demo'], ['enable', 'demo', '--all'], ['disable', 'demo', '--all'], ['enable', '--all', '--none-such'], ['enable', 'demo', 'universal'], ['install'], ['install', '--all'], ['uninstall', '--all'], \
            ['install', '--for-all'], ['enable', '--for-all'], ['enable', 'demo', '--for-all'], ['enable', PAGE, '--for-all'], ['enable', '--all', '--for-all'], ['disable', 'demo', '--for-all'], ['disable', '--all', '--for-all'], ['status', '--for-all'], ['uninstall', '--for-all'], ['--for-all']:
        check(f'{" ".join(wrong)}: the same, and an error', h.do(*wrong) == out and h.code == 2, h.out)
    check('and none of these has changed anything', (h.state(), h.tasks()) == was and was[0] and was[1], (h.state(), h.tasks()))
    h.do('disable', '--all')
    check('status tells it while nothing is enabled, too', 'Automatic updates are not enabled for any skill yet. To begin: ' in h.do('status') and h.out.endswith(f'\n\n{NAME} 0.12.0\n') and h.code == 0, h.out)

    h, r = Home(), two_versions(5)
    own = world.repo(f'Elexort/{NAME}', {SCRIPT.name: old.read_bytes(), 'README.md': 'x'}, id=OWN_ID)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    h.daily()
    world.asked.clear()
    h.daily()
    check('while there is nothing new, its own renewal costs one request', len([a for a in world.asked if NAME in a]) == 1, world.asked)
    own.push({SCRIPT.name: new.read_bytes()})
    h.edit(task='0')
    task = h.path('.tasks', h.tasks()[0])
    task.write_text('old form')
    world.asked.clear()
    h.daily()
    check('its new version waits too, and is not downloaded', h.installed().read_bytes() == old.read_bytes() and not [a for a in world.downloads() if NAME in a])
    check('a task of an older form is made anew', h.state()['task'] == ('3' if WINDOWS else '1') and (MAC or task.read_text() != 'old form'), h.state())
    h.daily(2.1)
    check('and after two days it renews itself', h.installed().read_bytes() == new.read_bytes())
    check('the state of the skills is untouched', h.has(AGENTS, LATER) and h.code == 0 and h.state()['version'])
    newer = program('0.12.0')
    own.push({SCRIPT.name: newer.read_bytes()})
    world.later(1)
    own.push({'README.md': 'another'})
    h.daily(4)
    check('one that has been there for days already comes at the first check', h.installed().read_bytes() == newer.read_bytes(), h.state('.program'))
    new = newer
    own.push({SCRIPT.name: old.read_bytes()})
    h.daily()
    h.daily(2.1)
    check('it does not go back to an older one', h.installed().read_bytes() == new.read_bytes())
    own.push({SCRIPT.name: program('0.13.0').read_text(encoding='utf-8')[:-200]})
    h.daily()
    h.daily(2.1)
    check('nor to half a file', h.installed().read_bytes() == new.read_bytes())


@scenario
def starters_of_before():
    """Windows: up to 0.8.0 the task and the starters had `-ExecutionPolicy Bypass`. They give way to the present ones together, and nothing of ours is taken for somebody else's meanwhile."""
    if not WINDOWS:
        return
    now, was = ' -ExecutionPolicy RemoteSigned -File ', ' -ExecutionPolicy Bypass -File '

    def of_before():
        h = Home(); two_versions(5); h.put(AGENTS, V1); set_path(r'%USERPROFILE%\.local\bin')
        h.do('enable', PAGE)
        files = [d / n for d in (h.root / '.bin', h.path('.local/bin')) for n in (NAME, f'{NAME}.cmd')]
        check('the task and all four starters ask for no more than they need', all(now in f.read_text() for f in [*files, h.path('.tasks', h.tasks()[0])]), h.out)
        for f in files:   # and each found the program from its own place
            text, home = f.read_bytes().replace(now.encode(), was.encode()), f.parent.name == 'bin'
            text = text.replace(f'%USERPROFILE%\\.{NAME}\\'.encode(), rf'%~dp0..\..\.{NAME}'.encode() + b'\\' if home else b'%~dp0..\\')
            f.write_bytes(text if home else text.replace(f'$USERPROFILE/.{NAME}'.encode(), b'$(dirname "$0")/..'))
        check('(as they were)', [b'%USERPROFILE%' in f.read_bytes() or b'$USERPROFILE' in f.read_bytes() for f in files] == [False, False, True, False], [f.read_bytes() for f in files])
        h.path('.tasks', h.tasks()[0]).write_text('old form')
        h.edit(task='1')
        return h, files
    h, files = of_before()
    out = h.do('status', env={'PATH': f'{h.path(".local/bin")};{os.environ["PATH"]}'})
    check('before the next run they work and are known as ours', h.code == 0 and ' ENABLED' in out and all(was in f.read_text() for f in files), out)
    files[1].unlink()
    files[2].write_text(files[2].read_text() + '# mine\n')
    mine = files[2].read_bytes()
    # one of them is at work while it is replaced: it goes on to its end
    text = h.installed().read_text(encoding='utf-8')
    wait = "if ($env:SR_WAIT) { [IO.File]::WriteAllText(\"$env:USERPROFILE\\waits\", ''); while (-not [IO.File]::Exists(\"$env:USERPROFILE\\go\")) { [Threading.Thread]::Sleep(50) } }"
    h.installed().write_text(text.replace("\n$Name = 'skill-refresher'\n", f"\n$Name = 'skill-refresher'\n{wait}\n"), encoding='utf-8', newline='\n')
    p = subprocess.Popen([str(files[3]), 'status'], env={**h.env(), 'SR_WAIT': '1'}, cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    for _ in range(300):
        if h.path('waits').exists():
            break
        time.sleep(0.1)
    check('(the starter is at work)', h.path('waits').exists() and p.poll() is None)
    h.daily()
    check('the next run makes the task anew', h.code == 0 and h.state()['task'] == '3' and now in h.path('.tasks', h.tasks()[0]).read_text(), h.state())
    check('and the starters with it, but for one that a person has changed and one that they have taken away', [f.exists() and f.read_bytes().count(now.encode()) for f in files] == [1, False, 0, 1] and files[2].read_bytes() == mine, [f.exists() and f.read_bytes() for f in files])
    check('nothing else is left there', len(list(files[0].parent.iterdir())) == 1 and len(list(files[2].parent.iterdir())) == 2 and not list((h.root / '.program').glob('starter*')))
    h.path('go').write_text('')
    out, bad = p.communicate(timeout=60)
    check('a starter that was at work meanwhile ends as it should', p.returncode == 0 and b' ENABLED' in out and not bad, (p.returncode, out, bad))
    h.installed().write_text(text, encoding='utf-8', newline='\n')
    h.do('uninstall')
    check('uninstall leaves only the one that a person has changed', h.code == 0 and not h.root.exists() and not h.tasks() and [f.name for f in files[2].parent.iterdir()] == [NAME], h.out)
    h, files = of_before()
    with open(files[1]):   # in use: nobody can replace it
        h.do('enable', 'demo')
    check('whoever enables a skill before the next run gets them then, but for one that is in use', h.state()['task'] == '3' and [now in f.read_text() for f in files] == [True, False, True, True] and NEW_NAME not in h.out, h.out)
    check('of that one nothing is left behind, and it works', not list((h.root / '.program').glob('starter*')) and subprocess.run([str(files[1]), 'status'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True).returncode == 0)
    h, files = of_before()
    h.do('disable', 'demo')
    h.do('uninstall')
    check('whoever uninstalls before the next run keeps nothing of ours', h.code == 0 and not h.root.exists() and not h.tasks() and not files[2].parent.exists(), h.out)
    set_path()
    share, letter = f'//127.0.0.1/{WORK.drive[0]}$', ''
    if not os.path.exists(share):
        return print('skip  this computer does not show its own disk as a share: only an administrator has that')
    for what in 'by its address', 'under a drive letter':
        if what == 'under a drive letter':
            if not os.environ.get('CI'):
                return print('skip  a drive letter for it: that would be one for the whole session of whoever runs the tests')
            letter = next(x for x in 'ZYXWVU' if not os.path.exists(f'{x}:/')) + ':'
            subprocess.run(['net', 'use', letter, share.replace('/', '\\'), '/persistent:no'], check=True, capture_output=True)
            share = letter
        try:
            h = Home(); two_versions(5); h.put(AGENTS, V1)
            long, there = h.env(), pathlib.Path(f'{share}/', *h.dir.parts[1:])
            h.env = lambda: {**long, 'USERPROFILE': str(there)}
            h.do('enable', PAGE)
            starter = h.root / f'.bin/{NAME}.cmd'
            check(f'the home folder on a share, {what}: there they ask for Bypass', h.code == 0 and all(was in f.read_text() for f in [h.root / '.bin' / NAME, starter, h.path('.tasks', h.tasks()[0])]), h.out)
            p = subprocess.run([str(there / f'.{NAME}/.bin/{NAME}.cmd'), 'status'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            check('and work', p.returncode == 0 and b' ENABLED' in p.stdout, p)
            starter.write_bytes(starter.read_bytes().replace(was.encode(), now.encode()))
            p = subprocess.run([str(there / f'.{NAME}/.bin/{NAME}.cmd'), 'status'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            check('with RemoteSigned they would not', p.returncode != 0 and b' ENABLED' not in p.stdout, p)
        finally:
            if share == letter:
                subprocess.run(['net', 'use', letter, '/delete', '/y'], capture_output=True)


@scenario
def its_own_name():
    """Windows: the installed copy has to know itself, by whatever name its file is called, or it hands every command over to itself without end."""
    if not WINDOWS:
        return
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    short = ctypes.create_unicode_buffer(999)
    ctypes.WinDLL('kernel32').GetShortPathNameW(str(h.dir), short, 999)
    if short.value in ('', str(h.dir)):
        print('skip  this disk gives no short names')
    else:
        long = h.env()
        h.env = lambda: {**long, 'USERPROFILE': short.value, 'CODEX_HOME': rf'{short.value}\.codex'}
        h.path(CODEX).mkdir(parents=True)
        h.do('enable', PAGE)
        task = h.path('.tasks', h.tasks()[0]).read_text()
        check('a home folder given by its short name: enabled, and the scheduler is told the full one', h.code == 0 and 'ENABLED' in h.do('status') and str(h.installed()) in task, (h.out, task))
        check('a variable that says the same place by its short name has moved nothing', not (h.root / '.program/folders').exists())
        h.daily(2.1)
        check('and it is updated', h.code == 0 and h.has(AGENTS, LATER), h.out)
    text = h.installed().read_text(encoding='utf-8') if h.installed().exists() else program().read_text(encoding='utf-8')
    line = '$Me = $MyInvocation.MyCommand.ScriptBlock.File'
    assert text.count(line) == 1
    h.installed().parent.mkdir(parents=True, exist_ok=True)
    h.installed().write_text(text.replace(line, "$env:SR_DEPTH = 1 + $env:SR_DEPTH; if ([int]$env:SR_DEPTH -gt 4) { exit 99 }; $Me = 'another name'"), encoding='utf-8')
    h.do('status')
    check('even one that gets another name for itself hands over only once', h.code == 0 and h.out.endswith(f'{NAME} {VERSION}\n'), (h.code, h.out))


@scenario
def from_the_web():
    h, r = Home(), two_versions(5)
    world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
    h.put(AGENTS, V1)
    address = f'{world.web}raw.githubusercontent.com/Elexort/{NAME}/main/{SCRIPT.name}'
    if WINDOWS:
        shells = [POWERSHELL + ['-Command']] + ([[shutil.which('pwsh'), '-NoProfile', '-Command']] if shutil.which('pwsh') else [])
        for shell in shells:
            text = (f"$before = @(Get-Variable | % Name) + @(Get-ChildItem function:, env: | % Name); & ([scriptblock]::Create((irm {address}))) enable {PAGE} --safe-days 4; "
                    "'after: ' + $LASTEXITCODE; 'left: ' + ((@(Get-Variable | % Name) + @(Get-ChildItem function:, env: | % Name) | ? { $before -notcontains $_ -and $_ -notin 'before', 'LASTEXITCODE', '_', '?' }) -join ' ') + $ErrorActionPreference; "
                    f"irm {address} | iex; 'still here'")
            p = subprocess.run([*shell, text], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            out = (p.stdout + p.stderr).decode('utf-8', 'replace')
            check(f'from {pathlib.Path(shell[0]).stem}: enable with arguments', h.state() and h.state()['days'] == '4' and h.has(AGENTS, LATER) and 'after: 0' in out, out)
            check('it leaves nothing in the session and does not close it', 'left: Continue' in out and 'still here' in out, out)
            h.do('uninstall')
            for what, args, code in ('a refusal gives a code', 'enable no-such', 1), ('what went well gives none', f'enable {PAGE}', 0):
                p = subprocess.run([*shell, f"& ([scriptblock]::Create((irm {address}))) {args}; 'still here'"], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
                check(what, p.returncode == code and b'still here' in p.stdout, p)
            p = subprocess.run([*shell, '-'], input=f"& ([scriptblock]::Create((irm {address}))) enable no-such\n'still here'\n".encode(), env=h.env(), cwd=WORK, capture_output=True)
            check('a session that is given its commands one by one goes on after a refusal', b'in no folder of a known program' in p.stdout + p.stderr and b'still here' in p.stdout, p)
            h.do('uninstall')
        p = subprocess.run([*POWERSHELL, f'& ([scriptblock]::Create((irm {address}))) enable no-such'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('a refusal gives a code without -Command too', p.returncode == 1, p)
        # The program is downloaded a second time, to be put into its folder: that question is asked like any other
        for lost, what, good in (lambda n: n == 2, 'gets no answer once: asked once more, and all goes on', True), (lambda n: n > 1, 'gets none at all: it is said', False):
            h, got = Home(), []
            two_versions(5)
            world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
            h.put(AGENTS, V1)
            world.instead = lambda a: (503, b'') if a.endswith(f'main/{SCRIPT.name}') and (got.append(a) or lost(len(got))) else None
            p = subprocess.run([*POWERSHELL, f'& ([scriptblock]::Create((irm {address}))) enable {PAGE}'], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            out = (p.stdout + p.stderr).decode('utf-8', 'replace')
            check(f'the second download {what}', (h.state() is not None and p.returncode == 0) if good else (not h.state() and 'could not be downloaded once more. Nothing was installed.' in out), out)
            world.instead = None
    else:
        text = program().read_text()
        for part in (0.3, 0.8, 0.999):
            subprocess.run(['sh', '-s', '--', 'enable', PAGE], input=text[:int(len(text) * part)].encode(), env=h.env(), cwd=WORK, capture_output=True)
            check(f'{part} of the download does nothing', not h.root.exists() and not h.tasks())
        p = subprocess.run(f'curl -fsSL "{address}" | sh -s -- enable {PAGE} --safe-days 4', shell=True, env=h.env(), cwd=WORK, capture_output=True, stdin=subprocess.DEVNULL)
        check('through a pipe: enable with arguments', h.state() and h.state()['days'] == '4' and h.has(AGENTS, LATER), p.stdout + p.stderr)
        h.do('uninstall')
        p = subprocess.run(f'curl -fsSL "{address}" | sh -s -- enable no-such', shell=True, env=h.env(), cwd=WORK, capture_output=True, stdin=subprocess.DEVNULL)
        check('a refusal gives a code', p.returncode == 1 and b'in no folder of a known program' in p.stderr, p)
        p = subprocess.run(f'curl -fsSL "{address}" | sh', shell=True, env=h.env(), cwd=WORK, capture_output=True, stdin=subprocess.DEVNULL, start_new_session=True)
        check('through a pipe without a terminal it asks nothing', b'only in a terminal' in p.stderr and not h.root.exists(), p.stderr)


@scenario
def powershell_restricted():
    """Windows: App Control and AppLocker put PowerShell into the Constrained Language. A session that is put into it by hand refuses the same things in the same words, and hands it on to a file that it starts."""
    if not WINDOWS:
        return
    sentence = f'{NAME}: PowerShell is restricted on this computer, so the program cannot work here. Nothing was changed.'
    by_hand = (f' It is installed, but it updates nothing any more and cannot uninstall itself. To delete it by hand: its tasks in Task Scheduler, {NAME}.*, the folder ~\\.{NAME}, and its entry in the PATH variable of your account or its starters in ~\\.local\\bin. '
               'The skills stay where they are.')
    quoted = lambda s: "'" + str(s).replace("'", "''") + "'"
    def limited(h, shell, line):
        p = subprocess.run([*shell, f"$ExecutionContext.SessionState.LanguageMode = 'ConstrainedLanguage'; {line}"], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        return (p.stdout + p.stderr).decode('utf-8', 'replace').replace('\r\n', '\n')
    everything = lambda h: {f.relative_to(h.dir).as_posix(): f.read_bytes() for f in h.dir.rglob('*') if f.is_file() and 'AppData' not in f.parts}   # PowerShell 7 itself writes there
    commands = '', '--help', 'none-such', 'status', f'enable {PAGE}', f'install {PAGE} --for-all', 'disable demo', 'uninstall'
    for shell in [POWERSHELL + ['-Command']] + ([[shutil.which('pwsh'), '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command']] if shutil.which('pwsh') else []):
        who, h = pathlib.Path(shell[0]).stem, Home()
        two_versions(5)
        h.put(AGENTS, V1)
        before = everything(h)
        out = limited(h, shell, "[IO.Path]::GetFullPath('x')")
        check(f'{who}: the language is restricted in this trial', 'Cannot invoke method. Method invocation is supported only on core types in this language mode.' in out, out)
        for args in commands:
            out = limited(h, shell, f"& {quoted(program())} {args}; \"[$LASTEXITCODE]\"")
            check(f'{who}, from a file, "{args.split(" ")[0]}": one plain sentence and an exit code', out == f'{sentence}\n[1]\n', out)
        out = limited(h, shell, f"Get-Content -Raw {quoted(program())} | iex; 'still here'")
        check(f'{who}, as text from the web: the same, and the session goes on', out == f'{sentence}\nstill here\n', out)
        check('nothing is changed', everything(h) == before and not h.tasks(), set(everything(h)) ^ set(before))
        h.do('enable', PAGE)
        h.edit(day='2000-01-01')
        before, tasks = everything(h), h.tasks()
        for args in commands:
            out = limited(h, shell, f"& {quoted(h.installed())} {args}; \"[$LASTEXITCODE]\"")
            check(f'{who}, it is installed already, "{args.split(" ")[0]}": how to delete it by hand, too', out == f'{sentence}{by_hand}\n[1]\n', out)
        out = limited(h, shell, f'& {quoted(h.installed())} run demo; "[$LASTEXITCODE]"')
        check('the daily start says nothing', out == '[1]\n', out)
        check('and nothing is changed', everything(h) == before and h.tasks() == tasks != [], [f for f in before if everything(h).get(f) != before[f]])
        h.do('uninstall')
        check('where nothing is restricted any more it works again', h.code == 0 and not h.root.exists(), h.out)
    # A process of its own does not get the language of the session that has started it: there the script is made to believe so.
    h, text, call = Home(), program().read_text(encoding='utf-8'), "[void][IO.Path]::GetFullPath('x')"
    two_versions(5)
    h.put(AGENTS, V1)
    h.do('enable', PAGE)
    check('the script tries one call of .NET', text.count(call) == 1)
    h.installed().write_text(text.replace(call, 'throw'), encoding='utf-8', newline='\n')
    for what, cmd in {'by -File': h.cmd('status'), 'by the starter': [str(h.root / f'.bin/{NAME}.cmd'), 'status'], 'by the one for Git Bash': [git_bash(), str(h.root / '.bin' / NAME), 'status'],
                      'handed over by a file that is not restricted': h.cmd('enable', 'demo', script=program())}.items():
        p = subprocess.run(cmd, env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check(f'{what}: the same', p.returncode == 1 and (p.stdout + p.stderr).decode('utf-8', 'replace').replace('\r\n', '\n') == f'{sentence}{by_hand}\n', p)
    check('the daily start says nothing there either', h.do('run', 'demo') == '' and h.code == 1, h.out)


SHOWN = {}   # the dialogues, for the report: --show prints them


@scenario
def dialogue():
    h = Home()
    skill = (HERE / f'skills/{NAME}/SKILL.md').read_text(encoding='utf-8')
    r = two_versions(5)
    world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes(), f'skills/{NAME}/SKILL.md': skill}, id=OWN_ID, age=0)
    world.catalogue = [('demo', 'maker/skills', 102078), ('demo', 'copy/cat', 43)]
    world.repo('copy/cat', under('demo', V1), age=99, stars=70000)
    h.path('.agents').mkdir()
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"noted": {"sourceUrl": "https://github.com/maker/noted.git", "skillPath": "SKILL.md"}}}')
    world.repo('maker/noted', {'SKILL.md': md('noted', 'x')})
    h.put(AGENTS, V1)
    h.put(AGENTS, {'SKILL.md': md('noted', 'x')}, 'noted')
    h.put(AGENTS, {'SKILL.md': md('own', 'x')}, 'own')
    out = SHOWN['one skill, for the first time'] = h.talk('1', '1', '2', '2')
    check('the dialogue from beginning to end', h.code == 0 and h.has(AGENTS, LATER) and h.state()['days'] == '2' and f'\n> 2\n\ndemo (Universal) ENABLED\n{NOW} Brought to the latest version: Universal.\n' in out, out)
    check('the sources with what is known of them, the first to have it on top, with the reason', re.search(r'1\) GitHub: maker/skills +102,078 installs, 5 stars, since \d{4}-[A-Z][a-z][a-z]: the first to publish this version, and has had the skill the longest\n +2\) GitHub: copy/cat +43 installs, 70,000 stars, since', out), out)
    check('the question about the program\'s own skill: a no', out.count('1) Yes') == 1 and not h.path(AGENTS, NAME).exists() and len(h.tasks()) == 1, out)
    check('then the list comes again, with ENABLED in green', out.count('Installed skills found:') == 2 and '1) demo (Universal) ENABLED\n   2) noted (Universal)\n' in out and out.green == ['ENABLED'] * 2, out.green)
    check('while it is busy, something moves and says what is being done', {'Getting ready', 'demo: looking for where to update it from'} <= set(out.moved), out.moved)
    check('nothing of it stays on the screen, and the terminal is as it was', 'looking for where' not in out and out.restored is True, (out, out.restored))
    out = SHOWN['a recorded source'] = h.talk('2', '5')
    check('a recorded source is not asked for', h.state('noted')['days'] == '5' and '\nnoted will be updated from GitHub: maker/noted\n' in out and 'Where to' not in out, out)
    check('the question about its own skill does not come again', '1) Yes' not in out, out)
    out = h.talk('2', ESC)
    out = SHOWN['one that is on'] = h.talk('1', '1', '7', '1', '2')
    check('one that is enabled: its days', '\ndemo (Universal) ENABLED\nIt is updated from GitHub: maker/skills. The latest version is installed. New versions wait 2 days.\n' in out and f'\n> 7\n\ndemo (Universal) ENABLED\nDone. New versions wait 7 days now, until now it was 2. A{BEFORE[1:]} The latest version is installed.\n' in out, out)
    check('and disabling it', not h.state() and h.state('noted') and h.has(AGENTS, LATER) and '\nDone. Automatic updates are disabled: demo. The skill itself stays in its place.\n' in out, out)
    h.do('uninstall')
    out = h.talk('1', '1', '3', '1')
    check('a yes puts the program\'s own skill at once', h.has(AGENTS, {'SKILL.md': skill}, NAME) and h.state(NAME) and h.state()['days'] == '3' and h.state(NAME)['days'] == '2', out)
    h.do('uninstall')
    wipe(h.path(AGENTS, NAME))
    out = h.talk('1', '1', '3')
    check('Esc there is a no', h.state() and not h.path(AGENTS, NAME).exists() and out.count('Installed skills found:') == 2, out)
    h.do('uninstall')
    out = h.talk('1', '1', '3', '2', env={'NO_COLOR': '1'})
    check('without colour if one wants none', h.state() and not out.green, out.green)
    h.do('uninstall')
    world.catalogue[1], world.names['github.com', 'copy/cat'].stars = ('demo', 'copy/cat', 1), 1
    wipe(h.path(AGENTS, 'demo'))
    h.put(AGENTS, V1)   # the other one has only this version
    out = h.talk('1')
    check('one install and one star are not several', re.search(r'GitHub: copy/cat +1 install, 1 star, since', out), out)
    world.left = 0
    world.later(-0.125)   # this machine's clock is three hours ahead
    out = SHOWN['GitHub asks to wait'] = h.talk('1')
    said = re.search(r'GitHub asks to wait until (\d\d:\d\d).*\nNothing was changed', out)
    check('GitHub refuses: it says until when and asks no more', said and 'Where to' not in out and not h.root.exists(), out)
    check('by the clock of this machine, though that is wrong', said and said[1] in {time.strftime('%H:%M', time.localtime(time.time() + s)) for s in range(1700, 1881, 20)}, out)
    world.left = 60
    world.later(0.25)   # three hours behind
    for q, what in ('demo', 'the search by name'), ('repo:', 'the one for the birthdays'):
        world.instead = lambda a: (403, b'', {'x-ratelimit-reset': str(int(world.now()) + 40)}) if f'search/repositories?q={q}' in a else None
        out = h.talk('1', '1', '3')
        check(f'GitHub refuses {what}: that is over in a minute, so it goes on', re.search(r'asks to wait until \d\d:\d\d', out) and 'Where to' in out and h.state(), out)
        h.do('uninstall')
        h.do('enable', 'demo')
        check('a command says until when', h.code == 1 and re.search(r'asks to wait until \d\d:\d\d', h.out) and not h.state(), h.out)
    world.instead = None
    world.later(-0.125)
    if not WINDOWS:
        world.instead = lambda a: (403, b'', {'x-ratelimit-reset': str(int(time.time()) + 40), 'Date': ''}) if 'search/repositories?q=repo:' in a else None
        check('a refusal without a date: its time is taken as it is', 'Where to' in h.talk('1'), h.out)
        world.instead = None
    h.talk()
    check('looked in and left: nothing stays', h.code == 0 and not h.root.exists() and not h.path('.local/bin', NAME).exists(), h.out)
    h.do()
    check('without a terminal it asks nothing', h.code == 1 and 'terminal' in h.out and not h.root.exists(), h.out)
    whole = rf'raw\.githubusercontent\.com/Elexort/{NAME}/main/{re.escape(SCRIPT.name)}(\){{3}}| \| sh -s --) '
    check('and says what to do by whole commands, which work as they stand here', re.search(whole + 'enable <skill>', h.out) and re.search(whole + 'install <address> --for-all', h.out), h.out)

    h = Home()
    r = two_versions(5)
    changed = md('demo', 'my', 'own', 'text')
    r.push({'demo/SKILL.md': changed}, ago=4)
    r.push({'demo/SKILL.md': None}, ago=4)
    world.catalogue = [('demo', 'maker/skills', 7)]
    h.put(AGENTS, {'SKILL.md': changed})
    out = SHOWN['only similar'] = h.talk('1', '1')
    check('one that is not proved is offered as similar, with a warning, and a copy is not replaced without a yes', 'only similar' in out and '\nWhere to install demo and enable updates?\n' in out and ') Universal   will replace another skill of this name; the folder' in out and h.has(AGENTS, {'SKILL.md': changed}) and not h.state(), out)
    h = Home()
    check('without a skill it says so, and where it has looked', 'No skills were found in the folders of known programs. Only the folders in your home folder are looked at, not those of single projects. Install a skill first' in h.talk() and h.code == 0 and not h.root.exists(), h.out)
    check('enable --all says it too', 'known programs. Only the folders in your home folder are looked at, not those of single projects. Nothing was changed.' in h.do('enable', '--all') and h.code == 1, h.out)


@scenario
def dialogue_answers():
    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 7)]
    for n in 'a1', 'b2':
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    h.put(AGENTS, V1)
    out = SHOWN['answers of every kind'] = h.talk('', '   ', 'demo', '3 5', '0', '1) and 03).', '-1', '1-3', ESC, '2,2;1', ESC, '-1')
    check('an empty answer and one of blanks do nothing', '> \n>\n> demo\n' in re.sub('> +\n', '>\n', out).replace('>\n>', '> \n>', 1), out)
    check('what is no number is explained', '> demo\nType the numbers from the list.\n' in out, out)
    check('a number that is not in the list: it is named, and nothing is chosen', '> 3 5\nThere is no 5 in the list, so nothing was chosen.' in out and '> 0\nThere is no 0 in the list' in out, out)
    chosen = re.findall(r'Enabling automatic updates: (.*)\.\nNew versions', out)
    check('every run of digits is a number: 2-5 is 2 and 5; -1 and Esc lead back', chosen == ['a1, demo', 'a1, demo', 'a1, b2'] and 'What to do with them' not in out and h.code == 0 and not h.root.exists(), (chosen, out))
    out = h.talk('3', '1 1', '2 1', '-1', '1', '31', '1 2', 'two', '-1', '1', '0')
    check('days: only 0 to 30, and -1 leads back to the question before', out.count('> 31\nType a number from 0 to 30.') == 1 and '> two\nType a number from 0 to 30.' in out and out.count('Where to update demo') == 3 and h.state()['days'] == '0', out)
    out = h.talk('3', 'https://github.com/maker/skills', '1 2', '2')
    check('an address where none is asked for, and two numbers where one is wanted', 'An address is not asked for here. Type a number from the list.' in out and '> 1 2\nOnly one number is needed here.' in out and not h.state(), out)
    out = SHOWN['help'] = h.talk('?', ESC, '3', '?', ESC, ESC)
    check('? helps with every question, the common ending after it', 'These are the skills' in out and 'Remember where you took' in out and out.count('install this program for it as a skill and say') == 2 and out.count('Back to the question') == 2, out)
    check('and its example is a skill that the person has: the first of the list, or the one in hand', re.findall('updates of (.*?) with', out.replace('\n', ' ')) == ['a1', 'demo'], out)
    if not WINDOWS:
        return
    out = h.talk('3\b\b2', UP)
    check('a letter can be taken back', 'Where to update b2' in out, out)


@scenario
def dialogue_addresses():
    def paste(*answers, copy=md('own', 'x'), more={}):
        h = Home()
        r = two_versions(5)
        h.put(AGENTS, {'SKILL.md': copy, 'mine.txt': 'mine'}, 'own')
        for k, v in more.items():
            r.push({k: v}, ago=50)
        return h, r
    source = 'Where to update own from? It was not found.'
    h, r = paste()
    h.put(AGENTS, V1)   # another skill of that repository, installed here too
    out = SHOWN['no source, and wrong addresses'] = h.talk('2', '?', ESC, 'https://github.com/no/such', 'github.com/maker/skills', 'https://github.com/maker/skills/tree/main/skills', 'https://github.com/maker/skills/tree/main/skills/demo', 'https://github.com/maker/skills/tree/dev/own', 'https://example.com/a/b', 'own')
    check('no source: help', source in out and 'copy the address' in out and 'type ?' in out, out)
    check('of no such repository', '\nThe repository GitHub: no/such was not found, or it is closed. Check the address and paste it again. If you do not know it, type ?\n' in out, out)
    check('of one that does not have it: another of its skills is not offered, though it is installed or the only one', '\nGitHub: maker/skills has no skill own. ' in out and 'GitHub: maker/skills, folder skills, has no skill own' in out and 'folder skills/demo, has no skill own' in out and 'It fits' not in out, out)
    check('of another branch, of another host', 'only the main branch, main, is followed' in out and 'must be a page on github.com' in out, out)
    check('nothing was enabled or changed', not h.root.exists() and h.has(AGENTS, {'SKILL.md': md('own', 'x')}, 'own') and h.has(AGENTS, V1), out)
    h, r = paste(more={'tools/own/SKILL.md': md('own', 'x')})
    for a in 'https://github.com/maker/skills', 'git@github.com:maker/skills.git', 'https://github.com/maker/skills/tree/main/tools':
        out = h.talk('1', a, '-1')
        check(f'it is found in the whole of it, from {a}', '\nIt fits: GitHub: maker/skills, folder tools/own\n' in out and 'How many days' in out and not h.root.exists(), out)
    h, r = paste(more={'x/renamed/SKILL.md': md('own', 'x'), 'x/own/SKILL.md': md('own', 'another')})
    out = h.talk('1', 'https://github.com/maker/skills', '2', '2')
    check('by what is in it before the name of the folder', (h.state('own') or {}).get('path') == 'x/renamed', out)
    h, r = paste(copy=md('own', 'x', 'my change'), more={'x/own/SKILL.md': md('own', 'x'), 'x/own/mine.txt': None})
    out = SHOWN['a copy that is not like it'] = h.talk('1', 'https://github.com/maker/skills', ESC, 'https://github.com/maker/skills')
    check('the skill is there, but the copy is not like it: its row says what is lost, and Esc leaves it', out.count('\nIt fits: GitHub: maker/skills, folder x/own\n') == 2 and out.count('   1) Universal   will replace a copy changed by hand; the folder ') == 2 and out.count(source) == 3 and h.has(AGENTS, {'SKILL.md': md('own', 'x', 'my change')}, 'own') and not h.root.exists(), out)
    out = h.talk('1', 'https://github.com/maker/skills', '-1', 'https://github.com/maker/skills', '1', '3', '2')
    check('it is replaced, and the result says what was there; files of one\'s own stay in one that was only edited', 'one changed by hand' not in out and h.tells(AGENTS, 'SKILL.md', name='own') and h.noted(AGENTS, 'SKILL.md', name='own') and h.has(AGENTS, {'SKILL.md': md('own', 'x'), 'mine.txt': 'mine'}, 'own') and h.state('own')['days'] == '3', out)
    h, r = paste(more={'x/own/SKILL.md': md('own', 'a'), 'y/own/SKILL.md': md('own', 'b')})
    out = h.talk('1', 'https://github.com/maker/skills', 'https://github.com/maker/skills/tree/main/y/own')
    check('in several folders, none of them ever like it: it asks for the folder', 'has own in several folders: x/own, y/own. Paste the address of one of them. If you do not know it, type ?' in out and '\nIt fits: GitHub: maker/skills, folder y/own\n' in out and 'will replace another skill of this name' in out, out)
    h, r = paste(more={'x/own/SKILL.md': md('own', 'a')})
    r.push({'y/own/SKILL.md': md('own', 'x')}, ago=40)
    r.push({'y/own/SKILL.md': md('own', 'b')}, ago=30)
    out = h.talk('1', 'https://github.com/maker/skills', '2', '2')
    check('the one that had this text once', (h.state('own') or {}).get('path') == 'y/own' and h.has(AGENTS, {'SKILL.md': md('own', 'b')}, 'own'), out)
    h, r = paste(more={'x/own/SKILL.md': md('own', 'x')})
    r.push({'x/own/SKILL.md': None, 'y/own/SKILL.md': md('own', 'b')}, ago=40)
    out = h.talk('1', 'https://github.com/maker/skills/tree/main/x/own', '2', '2')
    check('the address of before its author moved it', 'It fits: GitHub: maker/skills, folder y/own' in out and h.has(AGENTS, {'SKILL.md': md('own', 'b')}, 'own'), out)
    h, r = paste(copy=md('own', 'my change'), more={'x/other/SKILL.md': md('own', 'a')})
    out = h.talk('1', 'https://github.com/maker/skills')
    check('by the name inside the file, if the folder has another', '\nIt fits: GitHub: maker/skills, folder x/other\n' in out, out)
    h = Home()
    world.repo('maker/own', {'SKILL.md': md('own', 'x')})
    h.put(AGENTS, {'SKILL.md': md('own', 'x')}, 'own')
    out = h.talk('1', 'https://github.com/maker/own', '2', '2')
    check('a repository that is one skill', '\nIt fits: GitHub: maker/own\n' in out and h.state('own')['path'] == '', out)


@scenario
def dialogue_several():
    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300)]
    r.push({'second/SKILL.md': md('second', 'x')}, ago=50)
    h.put(AGENTS, V1)
    h.put(AGENTS, {'SKILL.md': md('second', 'x')}, 'second')
    for n in 'lost', 'own', 'zz':
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    h.put(AGENTS, {'SKILL.md': md('cloned', 'x')}, 'cloned')
    for a in ['init', '-q'], ['config', 'user.email', 'me@example.com'], ['config', 'user.name', 'me'], ['commit', '-q', '--allow-empty', '-m', 'x']:
        subprocess.run(['git', '-C', str(h.path(AGENTS, 'cloned')), *a], check=True)
    h.do('enable', 'https://github.com/maker/skills/tree/main/second', '--safe-days', '9')
    out = SHOWN['several at once'] = h.talk(row('demo', 'second', 'lost', 'own'), '1', '4', '1', 'https://github.com/maker/skills', '1')
    place_of = re.findall(r'(?m)^own: looking for where to update it from, (\d+) of 4', '\n'.join(out.moved))
    check('the busy line counts the skills, whatever has been asked of the hosts for those before', set(place_of) == {'3'}, out.moved)
    check('several: the days are asked once and count for those that are enabled too', out.count('How many days') == 1 and h.state()['days'] == h.state('second')['days'] == '4', out)
    check('the question names those that are chosen, and not which of them are enabled; what stands first is -1', '\nChosen skills: demo, lost, own, second. What to do with them?\n  -1) Back (or Esc)\n   1) Enable automatic updates\n   2) Disable automatic updates\n> ' in out, out)
    check('first all that needs no question, with a row for each that is newly enabled, then the unclear ones', re.search(r'> 4\n\ndemo \(Universal\) ENABLED\n    Automatic updates are enabled now, from GitHub: maker/skills\. Brought to the latest version: Universal\.\nsecond \(Universal\) ENABLED\n    New versions wait 4 days now, until now it was 9\. [^\n]*\n\nWhere to update lost from\?', out) and out.index('Where to update lost') < out.index('Where to update own'), out)
    check('each can be skipped, after a wrong address too', not h.state('lost') and not h.state('own') and out.count('Skip this skill') == 3 and '\nDone. Automatic updates are enabled: demo (Universal), second (Universal).\n' in out, out)
    h.do('disable', 'demo')
    out = h.talk('2 5', '1', '5', '5', '1', '7')
    check('of one after a group with a new one: only the wait has changed', '\nsecond (Universal) ENABLED\nDone. New versions wait 7 days now, until now it was 5. Automatic updates had been' in out and h.state('second')['days'] == '7' and h.state()['days'] == '5', out)
    out = h.talk('2 5', '1', '30')
    check('of several that are enabled: the wait, or disabling', '1) Change how long new versions wait' in out and h.state()['days'] == h.state('second')['days'] == '30' and '> 30\n\ndemo (Universal) ENABLED\n    New versions wait 30 days now, until now it was 5. ' in out and '\nDone. New versions now wait 30 days: demo, second.\n' in out, out)
    h.do('disable', 'second')
    out = h.talk('2 3 5', '1', '2', ESC, '2 5', '2')
    check('Esc at an unclear one ends it, and what is enabled stays so', 'Where to update lost' in out and '\nDone. Automatic updates are enabled: demo (Universal), second (Universal).\n' in out, out)
    check('disabling several: those that are enabled', not h.state() and not h.tasks() and '\nDone. Automatic updates are disabled: demo, second. The skills themselves stay in their places.\n' in out, out)
    out = SHOWN['choose all'] = h.talk(row('Choose all'), '2', ESC)
    check('"Choose all" takes all, a clone too, and does not ask what to do', 'Enabling automatic updates: cloned, demo, lost, own, second, zz.\n' in out and 'Left out' not in out and 'What to do' not in out and h.state(), out)
    check('those whose source was not found are named, without a question', 'Where to update' not in out and '\nIt was not found where these come from, so they were left out: cloned, lost, own, zz. To enable the updates of one, choose it by its number.\nDone. Automatic updates are enabled: demo (Universal), second (Universal).\n' in out, out)
    h.do('disable', '--all')
    out = h.talk('1')
    check('one by itself is asked about its source', 'Where to update cloned from? It was not found.' in out, out)

    h = Home()
    names = [f's{i}' for i in range(6)]
    for n in names:
        world.repo(f'maker/{n}', {'SKILL.md': md(n, 'x')})
        world.catalogue.append((n, f'maker/{n}', 9))
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    world.left = 12
    out = SHOWN['the limit of GitHub in the middle'] = h.talk('7', '2')
    on = [n for n in names if h.state(n)]
    check('when the requests have run out: what is enabled, and until when to wait', 0 < len(on) < 6 and re.search(rf'GitHub asks to wait until (\d\d:\d\d).*\nAutomatic updates are enabled: {", ".join(n + r" .Universal." for n in on)}\. Choose the rest again after \1', out), out)
    world.left = 60
    h.talk('7', '1', '2')
    check('and the next time it takes up the rest', all(h.state(n) for n in names), h.out)


def place(h, *answers, **more):
    """The same on a screen where the next question takes the place of the last one, on Windows too."""
    return h.talk(*answers, env={'TERM': 'xterm', **more.pop('env', {})}, **more)


def steps(out, n):
    """The screens, of which there have to be so many."""
    check(f'{n - 1} questions', len(out.screens) == n, '\n~~~~\n'.join(out.screens))
    return (out.screens + [''] * n)[:n]


def rows_of_menus(screen):
    return len(re.findall(r'(?m)^ +-1\) ', screen))


@scenario
def in_one_place():
    HEAD, DAYS = f'{NAME} {VERSION}', 'How many days to wait? From 0 to 30\n>'
    def home():
        h, r = with_programs()
        h.path('.agents/.skill-lock.json').write_text('{"skills": {"demo": {"sourceUrl": "https://github.com/maker/skills.git", "skillPath": "skills/demo/SKILL.md"}}}')
        world.repo(f'Elexort/{NAME}', {f'skills/{NAME}/SKILL.md': md(NAME, 'x')}, id=OWN_ID)
        return h
    h = home()
    out = SHOWN['in one place'] = place(h, '1', '-1', '1', '9', 'x', '1', '-1', '1', '2')
    first, where, back, again, wrong, wrong_too, days, back_again, _, offer, last, end = steps(out, 12)
    check('the next question takes the place of the last one', first.startswith(f'{HEAD}\n\nInstalled skills found:\n') and where.startswith(f'{HEAD}\n\ndemo will be updated from GitHub: maker/skills\n\nUpdates of demo will be') and days.startswith(f'{HEAD}\n\nNew versions') and days.endswith(DAYS), (first, where, days))
    check('going back leaves the screen as it was', back == first and again == where and back_again == where.replace('demo will be updated from GitHub: maker/skills\n\n', ''), (first, back, where, again, back_again))
    check('wrong answers stay with their question', wrong == where + ' 9\nThere is no 9 in the list, so nothing was chosen. Type the numbers from the list.\n>' and wrong_too == wrong + ' x\nType the numbers from the list.\n>', (wrong, wrong_too))
    done = f'{HEAD}\n\ndemo (Universal, Claude Code) ENABLED\nDone. '
    check('results stay, the question before them goes', offer.startswith(done) and last.startswith(done) and 'Installed skills found' in last and 'Install this program as a skill' not in last and '\nThis program is installed now' in last, (offer, last))
    check('after Exit they are the last thing on the screen', end.startswith(done) and end == last.partition('\n\nInstalled skills found')[0] + '\n', end)
    out = place(h, '1', '3')
    check('disabling', out.screens[2].startswith(f'{HEAD}\n\nDone. Automatic updates are disabled: demo.') and 'Installed skills' not in out.screens[-1] and h.state() is None, out.screens)
    out = place(h, '1', '2', CTRL_C)
    check('Ctrl+C: the question stays', re.search(re.escape(DAYS) + r' ?(\^C)?\n*$', out.screens[-1]) and rows_of_menus(out.screens[-1]) == 1, out.screens[-1])

    h = home()
    out = place(h, '?', ESC, '?', ESC, '1')
    first, helped, after, helped_again, after_again, where, *_ = steps(out, 8)
    check('?: the help, with the question inside it', '\n\nThese are the skills' in helped and '-1) Back to the question' in helped and 'Installed skills found' not in helped and helped_again == helped, helped)
    check('then with the question that it is about', after == first.replace('\n\nInstalled', helped[len(HEAD):helped.index('\n\nIt is easier')] + '\n\nInstalled') and after_again == after, (first, after))
    check('and it goes with that', 'These are the skills' not in where, where)
    out = place(h, '?', '1', ESC)
    first, helped, after, end = steps(out, 4)
    check('the skill for agents out of the help: its result stays, and the question comes back', f'{HEAD}\n\n{NAME} (' in after and 'Installed skills found' in after and end.startswith(f'{HEAD}\n\n{NAME} (') and 'Installed skills' not in end, (after, end))
    out = place(h, '?', '?', ESC)
    check('once it is installed the help stands above the question at once, and only once', out.screens[1] == out.screens[2] and out.screens[1].count('These are the skills') == 1 and 'Or leave it to your agent' in out.screens[1] and 'Installed skills found' in out.screens[1], out.screens)

    h = home()
    out = h.talk('1', '1', ESC, env={'TERM': 'dumb'})
    check('TERM=dumb: one under the other', [*re.findall('Installed skills|Where else|How many days', out.screens[-1])] == ['Installed skills', 'Where else', 'How many days', 'Where else', 'Installed skills'], out.screens[-1])
    if not WINDOWS:
        out = h.talk('1', '1', env={'TERM': ''})
        check('and without TERM', [*re.findall('Installed skills|Where else|How many days', out.screens[-1])] == ['Installed skills', 'Where else', 'How many days', 'Where else', 'Installed skills'], out.screens[-1])
    out = place(h, narrow(150, '1'), ESC, ESC)
    first, where, back, end = steps(out, 4)
    check('the window got narrower: that question stays, the next ones are replaced', all(x.count('Installed skills found') == n for x, n in zip(out.screens, (1, 1, 2, 1))) and all(x.count('Where else to install') == n for x, n in zip(out.screens, (0, 1, 0, 0))), out.screens)
    check('and nothing of what stood there before is lost', not [w for w in terminal.wrong([([], terminal.THEIRS + x.split('\n')) for x in out.screens], True)], out.screens)
    if not WINDOWS:   # a shell in which the program is stopped, two commands, and the program goes on
        # It is answered a second after it goes on: macOS breaks the reading off, and what is typed at once would hide that.
        theirs = '; seq 1001 1009; echo line_""of_theirs; { sleep 1; echo now_""type; } & fg %1'
        out = h.talk(when('the number of each.\r\n> ', '\x1a'), when('now_type', '1\n'), ESC, cmd=['bash', '--norc', '-ic', shlex.join(h.cmd()) + theirs], some_stay=True)
        check('Ctrl+Z, other commands, and back: what they have written stays', all(f'\n{n}\n' in x for x in out.screens for n in range(1002, 1010)) and 'line_of_theirs' in out.screens[-1] and 'Where else' in out.screens[0] and 'Where else' not in out.screens[-1], '\n~~~~\n'.join(out.screens))
    out = place(h, '1', ESC, columns=20)
    check('a window in which lines are not broken: one under the other', out.screens[-1].count('Installed') == 2, out.screens[-1])


@scenario
def the_picture():
    sys.modules.setdefault('test', sys.modules[__name__])
    import picture
    try:
        true, why = picture.is_true(), 'python tests/picture.py makes it anew'
    except SystemExit as e:
        true, why = False, str(e)
    check("README's moving picture shows what the program says", true, why)


@scenario
def in_one_place_and_the_rest():
    HEAD = f'{NAME} {VERSION}'
    h, r = Home(), two_versions(5)
    h.put(AGENTS, {'SKILL.md': md('own', 'x')}, 'own')
    r.push({'tools/own/SKILL.md': md('own', 'x')}, ago=50)
    far = 'https://github.com/no/such/tree/main/' + 'a-folder-with-a-long-name/' * 9 + 'own'
    for width in 300, 80:
        out = place(h, '1', far, 'https://example.com/a', 'https://github.com/maker/skills', ESC, ESC, columns=width)
        first, source, wrong, other, days, back, after, end = steps(out, 8)
        flat = lambda s: re.sub(r'\s+', ' ', s)
        check(f'{width} columns. a wrong address: its reason stands above the question, which comes once more', 'was not found, or it is closed' in flat(wrong) and wrong.index('The repository') < wrong.index('Where to update own') and rows_of_menus(wrong) == 1 and wrong.endswith(source[len(HEAD):]) and 'a-folder' not in other, (source, wrong, other))
        check(f'{width} columns. the right one: it stands above the next question, and goes with it', 'It fits: GitHub: maker/skills, folder tools/own' in days and 'How many days' in flat(days) and back == source and after == first and end == HEAD + '\n', (days, back, after, end))
    out = place(h, 'x' * 77, 'x' * 79, 'x' * 300, 'дом', '1', ESC, columns=80)
    check('answers of several lines go as well', 'xxx' in out.screens[4] and 'xxx' not in out.screens[5], out.screens)
    place(h, 'x' * 78, '1', ESC, columns=80, some_stay=True)   # to the edge of the window: the consoles do not agree where the next line begins
    place(h, 'д' * 200, '1', ESC, columns=80, some_stay=True)   # these take a place each, but there are letters that take none

    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    for n in 'lost', 'own':
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    world.repo('maker/tools', {'own/SKILL.md': md('own', 'x')})
    out = SHOWN['in one place: several'] = place(h, '1 2 3', '2', '1', 'https://github.com/maker/tools', '2')
    days, lost, own, offer = out.screens[1:5]
    done = f'{HEAD}\n\ndemo (Universal) ENABLED\n    Automatic updates are enabled now, from GitHub: maker/skills. Brought to the latest version: Universal.\n'
    check('several: a question comes between the results and goes again', lost.startswith(done + '\nWhere to update lost from?') and own.startswith(done + '\nWhere to update own from?') and 'lost' not in own, (lost, own))
    check('and the results stand one under the other', offer.startswith(done + 'own (Universal) ENABLED\n    Automatic updates are enabled now, from GitHub: maker/tools.') and '\nDone. Automatic updates are enabled: demo (Universal), own (Universal).\nNot enabled, because no source was chosen: lost.\n' in offer and 'It fits' not in offer, offer)

    h, r = with_programs(copies=[])
    out = SHOWN['in one place: install'] = place(h, '1', args=('install', PAGE))
    check('install with its question: the answer alone is left', rows_of_menus(out.screens[0]) == 1 and out.screens[-1].startswith('\ndemo (Universal) ENABLED\nDone. ') and 'Where' not in out.screens[-1], out.screens)
    h, r = with_programs(copies=[])
    out = place(h, ESC, args=('install', PAGE))
    check('Exit from it: the question goes, and it is said that nothing was changed', out.screens[-1].strip() == 'Nothing was changed.' and h.code == 0 and not h.root.exists(), out.screens)

    h = Home()
    for i in range(1, 71):
        h.put(AGENTS, {'SKILL.md': md(f's{i}', 'x')}, f's{i}')
    out = place(h, '1', '1', ESC, ESC, ESC, columns=100)
    lists = [x.count('70) ') for x in out.screens]
    check('a list longer than the window: what is in the window goes', 'Choose all' in out.screens[1] and 'Choose all' not in out.screens[2] and 'Where to update' in out.screens[2] and 'Choose all' not in out.screens[-1] and '> ' not in out.screens[-1], out.screens)


@scenario
def the_width_of_the_window():
    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 102078)]
    h.put(AGENTS, V1)
    out = h.talk('1', '?', ESC, '1', columns=60)
    text = 'New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.'
    lines = lambda s, n: '\n'.join(textwrap.wrap(s, n - 1, break_on_hyphens=False, break_long_words=False))
    check('on a narrow screen the lines end between words, where the window ends', '\n' + lines(text, 60) + '\n' in out and text not in out, out)
    row = re.search(r'\n( +1\) GitHub: maker/skills .*(?:\n {6}\S.*)+)\nOr paste', out)
    check('the rest of a row stands under the beginning of its text', row and re.sub(r'\s+', ' ', row[1]).strip().endswith('and has had the skill the longest') and max(map(len, row[1].split('\n'))) < 60, out)
    check('an address goes whole onto a line of its own', 'It looks like this:\nhttps://github.com/exa-labs/' in out and 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search' in out.replace('\n', ''), out)
    check('on a wide one a paragraph is one line', text in h.talk('1', '1'), h.out)
    h.path('.lmstudio').mkdir()
    h.path('.lmstudio/settings').write_text('x')
    out = h.talk(args=('install', PAGE), columns=100)
    whole = re.sub(r'\n', '', out[out.index('without questions:'):])
    check('a command that is longer than the window is not broken by us: it begins a line, and its blanks are where they were', re.search(r'without questions:\n\S', out) and re.search(rf'install {re.escape(PAGE)} LM Studio', whole), out)
    out = h.do('enable', 'none')
    check('in a pipe a paragraph is one line, and nothing of the marks is left', out.count('\n') == 1 and '\x1f' not in out and 'install <address of its page>' in out, out)
    h.do('enable', PAGE)
    out = h.talk(args=('status',), columns=60)
    check('what a command says at a terminal is broken in the same way', '\n    up to date; the wait is 2 days; last checked' in out and '\n    the last update:\n    https://github.com/maker/skills/compare/' in out, out)
    out = h.talk(args=('--help',), columns=60)
    check('only --help keeps its columns', 'installs a skill into these programs and enables its updates' in re.sub(r'\n', '', out), out)


@scenario
def dialogue_and_all_of_them():
    text = lambda n: {'SKILL.md': md(n, 'x')}

    def home(*names):   # "alpha" lies in the repository of "beta", which no search for "alpha" names
        h = Home()
        world.repo('maker/both', {**under('beta', text('beta')), **under('odd/alpha', text('alpha'))})
        world.catalogue = [('beta', 'maker/both', 300)]
        for n in names:
            h.put(AGENTS, text(n), n)
        return h
    h = home('alpha', 'beta', 'gone', 'mine', 'site', 'unsure')
    for i in range(2):   # two that are equal: the version in one minute
        world.catalogue.append(('unsure', world.repo(f'twin{i}/skills', under('unsure', text('unsure')), age=100).name, 9))
    one, two = list(world.names.values())[-2:]
    two.created, two.log = one.created, [(one.log[0][0], two.head)]
    r = world.repo('maker/gone', under('gone', text('gone')), age=50)
    r.push({'gone/SKILL.md': None, 'README.md': 'x'}, ago=10)
    world.catalogue.append(('gone', 'maker/gone', 9))
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"site": {"sourceUrl": "https://x.dev/docs", "skillPath": "SKILL.md"}}}')
    out = SHOWN['choose all, with sources of every kind'] = h.talk('7', '2', '1')
    check('"Choose all" asks only about the one whose author is not certain', out.count('Where to update') == 1 and 'Where to update unsure from?' in out and 'not certain which of them is the author' in out and h.state('unsure'), out)
    check('one that lies in a repository read later is found after all', (h.state('alpha') or {}).get('path') == 'odd/alpha', out)
    check('and what the searches had said is not asked again', len([a for a in world.asked if 'search' in a and 'alpha' in a]) == 3, [a for a in world.asked if 'alpha' in a])
    check('what cannot be updated is said, without a question', '\ngone: GitHub: maker/gone had it, but has no such skill now. Your copy stays as it is.\n' in out and '\nsite: it was installed from https://x.dev/docs, which is not on GitHub, GitLab or Codeberg, so it cannot be updated.\n' in out, out)
    check('one that was not found is named before the closing line', '\nIt was not found where this one comes from, so it was left out: mine. To enable its updates, choose it by its number.\nDone. Automatic updates are enabled: alpha (Universal), beta (Universal), unsure (Universal).\n' in out.replace('beta (Universal), alpha (Universal)', 'alpha (Universal), beta (Universal)'), out)
    h = home('alpha', 'beta', 'mine')
    out = h.talk('1 2 3', '2')
    check('of those that are typed one by one too, before the question', h.state('alpha') and out.count('Where to update') == 1 and 'Where to update mine from? It was not found.' in out and 'left out' not in out, out)
    h = home('mine')
    out = h.talk('2', '2')
    check('"Choose all" of a single one: no question about its source either', 'Where to update' not in out and 'left out: mine.' in out and '\nNothing was changed.\n' in out and not h.root.exists(), out)
    h = home('alpha', 'beta', 'mine')
    h.do('enable', '--all')
    check('enable --all looks once more too', h.code == 0 and h.state('alpha') and h.state('beta') and re.search('mine: not found.*enable <', h.out) and 'alpha: not' not in h.out, h.out)
    h = home('alpha', 'beta')
    world.instead = lambda what: (429, b'') if 'skills.sh' in what and 'alpha' in what else None
    out = h.talk('3', '2')
    world.instead = None
    check('a search that gave no answer still keeps everybody from being chosen', not h.state('alpha') and h.state('beta') and 'Where to update alpha from?' in out and 'skills.sh asks to wait' in out, out)


@scenario
def the_choice_and_a_pinned_version():
    """In the program that installed a skill the person has pinned it to a version: gh skill install --pin, npx skills add owner/repo#v1.0.0."""
    OLD, NEW = {'SKILL.md': md('x', 'one')}, {'SKILL.md': md('x', 'one', 'two')}
    of = lambda n, files: {k: v.replace('name: x\ndescription: about x', f'name: {n}\ndescription: about {n}') for k, v in files.items()}
    WAS, MAY, NOW_ON = 'pinned to v1.0.0 when it was installed', 'may have been pinned to gone when it was installed', '; from now on it gets new versions.'

    def pinned_ones():
        """by-gh, by-npx: to a version; no-tag: to what nobody knows any more; on-main: the address named the main branch; plain: nothing is written down"""
        world.fresh()
        h, locks = Home(), {}
        h.ids = {}
        for n in 'by-gh', 'by-npx', 'no-tag', 'on-main', 'plain':
            r = world.repo(f'maker/{n}', under(f'skills/{n}', of(n, OLD)), age=90)
            hosts.git(r.dir, 'tag', 'v1.0.0', r.head)
            tree = hosts.git(r.dir, 'rev-parse', f'HEAD:skills/{n}').decode().strip()
            h.ids[n] = r.id
            if n == 'on-main':
                hosts.git(r.dir, 'tag', 'main', r.head)   # a tag of the same name makes no pin of a branch
            r.push(under(f'skills/{n}', of(n, NEW)), ago=20)
            world.catalogue.append((n, f'maker/{n}', 300))
            files = of(n, OLD)
            if n == 'by-gh':
                files['SKILL.md'] = by_gh(files['SKILL.md'], f'maker/{n}', f'skills/{n}', tree).replace('    github-ref: refs/heads/main', '    github-pinned: v1.0.0\n    github-ref: refs/tags/v1.0.0')
            elif n != 'plain':
                locks[n] = {'source': f'maker/{n}', 'sourceType': 'github', 'sourceUrl': f'https://github.com/maker/{n}.git', 'skillPath': f'skills/{n}/SKILL.md',
                            'ref': {'by-npx': 'v1.0.0', 'no-tag': 'gone', 'on-main': 'main'}[n]}
            h.put(AGENTS, files, n)
        h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': locks}))
        h.before = {n: h.path(AGENTS, n, 'SKILL.md').read_bytes() for n in ('by-gh', 'by-npx', 'no-tag')}
        return h

    def untouched(h, *names):
        return all(not h.state(n) and h.path(AGENTS, n, 'SKILL.md').read_bytes() == h.before[n] for n in names)

    def lifted(h, *names):
        return all(h.state(n) and h.state(n)['id'] == str(h.ids[n]) and h.has(AGENTS, of(n, NEW), n) for n in names)
    h = pinned_ones(); out = h.do('enable', '--all')
    for n, why in ('by-gh', f'was {WAS}'), ('by-npx', f'was {WAS}'), ('no-tag', MAY):
        check(f'enable --all leaves {n} out, and says why and what enables it', f'\n{n}: left out, it {why}. To enable its updates all the same: ' in f'\n{out}'
              and re.search(rf'all the same: [^\n]* enable {n}\b', out), out)
    check('their files stay as they are, and the rest is enabled: a branch that an address named is no pin', h.code == 0 and untouched(h, 'by-gh', 'by-npx', 'no-tag')
          and lifted(h, 'on-main', 'plain') and 'Not enabled, for the reasons above: by-gh, by-npx, no-tag.' in out and out.count('pinned') == 3, out)
    counted = [a for a in world.asked if a.startswith('api.github.com/') and re.search('by-gh|by-npx|no-tag', a)]
    check('whether it is a pin costs no question that GitHub counts', not counted, counted)
    for n, why in ('by-gh', f'It was {WAS}'), ('by-npx', f'It was {WAS}'), ('no-tag', f'It {MAY}'):
        out = h.do('enable', n)
        check(f'enable {n} enables it, and says that it was pinned', h.code == 0 and lifted(h, n) and f' from GitHub: maker/{n}. {why}{NOW_ON} ' in out, out)
        out = h.do('enable', n)
        check('and says it once', 'pinned' not in out and 'Nothing was changed' in out, out)
    h = pinned_ones(); world.instead = lambda a: 'silent' if a.endswith('.git/git-upload-pack') else None
    out = h.do('enable', '--all'); world.instead = None
    silence = lambda ref: f'whether it was pinned to {ref} when it was installed could not be found out: GitHub did not answer, or there is no network'
    asked = [a for a in world.asked if 'by-npx.git' in a or 'no-tag.git' in a or 'on-main.git' in a]
    check('no answer is not a no: nothing is enabled that may have been pinned, and the host\'s silence is the reason that is given', untouched(h, 'by-npx', 'no-tag') and not h.state('on-main')
          and all(f'{n}: left out, {silence(ref)}. Try again later. To enable its updates all the same: ' in out for n, ref in (('by-npx', 'v1.0.0'), ('no-tag', 'gone'), ('on-main', 'main'))), out)
    check('the host that is silent is not waited for with each of them', 0 < len(asked) <= 2, asked)
    h = pinned_ones(); world.names['github.com', 'maker/by-npx'].sha256 = True; world.delete(world.names['github.com', 'maker/no-tag'])
    out = h.do('enable', '--all')
    check('what is wrong with one repository is the reason for this skill alone', untouched(h, 'by-npx', 'no-tag') and lifted(h, 'on-main', 'plain')
          and 'could not be found out: GitHub: maker/by-npx is a SHA-256 repository, and those are not supported. To enable' in out
          and 'no-tag: left out, whether it was pinned to gone when it was installed could not be found out: there is no public repository maker/no-tag on github.com. To enable' in out, out)
    h = pinned_ones(); world.repo('maker/other', under('skills/by-npx', {'SKILL.md': md('by-npx', 'of another one')}), age=90); world.catalogue.append(('by-npx', 'maker/other', 900))
    h.put(AGENTS, {'SKILL.md': md('by-npx', 'of another one')}, 'by-npx')
    out = h.do('enable', 'https://github.com/maker/other/tree/main/skills/by-npx')
    check('what was written down of another repository\'s copy is not said of this one', h.code == 0 and 'now, from GitHub: maker/other. ' in out and 'pinned' not in out, out)
    h = pinned_ones(); h.put(CLAUDE, of('plain', OLD), 'plain')
    h.path(CLAUDE, 'plain', 'SKILL.md').write_bytes(h.before['by-gh'].replace(b'by-gh', b'plain'))
    out = h.do('enable', '--all', '--safe-days', '5')
    check('one pinned copy is enough, and the command that is given has what was asked for', not h.state('plain') and re.search(rf'plain: left out, it was {WAS}\. [^\n]* enable plain --safe-days 5', out), out)
    h = pinned_ones(); world.repo('maker/fresh', {'SKILL.md': md('by-npx', 'another')}, age=90)
    for n in 'by-npx', 'no-tag':
        wipe(h.path(AGENTS, n))
    out = h.do('install', 'https://github.com/maker/by-npx/tree/main/skills/by-npx', 'universal')
    check('of one that is no longer there nothing is said: what was written down of it says nothing of the new one', h.code == 0 and lifted(h, 'by-npx') and 'pinned' not in out, out)

    h = pinned_ones(); out = h.talk(row('Choose all'), '2')
    said = f'\nLeft out: by-gh (it was {WAS}), by-npx (it was {WAS}), no-tag (it {MAY}). To enable the updates of a pinned one all the same, choose it by its number among all skills.\n'
    check('"Choose all" leaves them out, and says why and what enables them', said in out and '\nEnabling automatic updates: on-main, plain.\n' in out
          and untouched(h, 'by-gh', 'by-npx', 'no-tag') and lifted(h, 'on-main', 'plain'), out)
    out = h.talk(row('by-gh'), '2')
    check('chosen by itself it is enabled, and the answer says that it was pinned', lifted(h, 'by-gh') and untouched(h, 'by-npx', 'no-tag') and f'It was {WAS}{NOW_ON}' in out, out)
    out = h.talk(row('by-npx', 'no-tag'), '2')
    check('and so among several', lifted(h, 'by-npx', 'no-tag') and f'It was {WAS}{NOW_ON}' in out and f'It {MAY}{NOW_ON}' in out and 'Left out' not in out, out)
    h = pinned_ones(); out = h.talk(row('Choose all', 'by-npx'), '2')
    check('chosen by its number beside "Choose all" it is meant', lifted(h, 'by-npx', 'on-main', 'plain') and untouched(h, 'by-gh', 'no-tag')
          and f'\nLeft out: by-gh (it was {WAS}), no-tag (it {MAY}). ' in out, out)
    h = pinned_ones()
    for n in 'on-main', 'plain':
        wipe(h.path(AGENTS, n))
    out = h.talk(row('Choose all'))
    check('where there is no other skill that is all that is said', said in out and not h.tasks() and untouched(h, 'by-gh', 'by-npx', 'no-tag'), out)


@scenario
def dialogue_with_very_many_skills():
    h, r = Home(), two_versions(5)
    names = [f's{i:02}' for i in range(1, 21)]
    r.push({f'{n}/SKILL.md': md(n, 'x') for n in names}, ago=50)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    for n in names[:-1]:
        h.put(AGENTS, {'SKILL.md': md(n, 'x')}, n)
    out = h.talk()
    check('twenty come at once', '20) s19 (Universal)\n' in out and '21) Choose all' in out, out)
    h.put(AGENTS, {'SKILL.md': md('s20', 'x')}, 's20')
    out = SHOWN['more than twenty'] = h.talk('1', ESC, '3', '1', '22', ESC, '-1', '2', '-1')
    check('more are folded; all are shown when one wants', 'Installed skills: 21, with automatic updates enabled: 0.' in out and '22) Choose all' in out and out.count('Installed skills: 21') >= 3, out)
    check('disabling is not offered while none is enabled', 'Disable' not in out and 'There is no 3' in out, out)
    h.talk('2', '2', '2')
    check('enabling all', len(h.tasks()) == 21, h.out)
    h.path('.claude').mkdir()
    out = h.talk('2', '3', '7')
    check('once more, and nowhere else: that leads on to the days', '\nUpdates are enabled wherever these skills are installed.\n' in out and '\n   3) Nowhere else\n' in out and h.state()['days'] == h.state('s20')['days'] == '7', out)
    out = h.talk('3', ESC, '3', '1')
    check('disabling all: it asks once more', out.count('Disable automatic updates for all skills? Enabled now: demo, s01') == 2 and not h.tasks(), out)


@scenario
def breaking_off():
    h, r = Home(), two_versions(5)
    world.catalogue = [('demo', 'maker/skills', 300)]
    h.put(AGENTS, V1)
    h.path('tmp').mkdir()
    mark = h.path('now')
    tmp = {} if WINDOWS else {'TMPDIR': str(h.path('tmp'))}
    # The sh of macOS, bash 3.2, complains by itself if the key catches it in the middle of an echo: a matter of chance, and nothing in the script can take it back.
    seen = lambda: re.sub(r'[^\n]*: echo: write error: Interrupted system call\n?', '', h.out) if MAC else h.out
    clean = lambda: h.out.restored is True and h.has(AGENTS, V1) and not h.root.exists() and not h.tasks() and not list(h.path('tmp').iterdir()) and 'Terminate' not in h.out and not re.search(r'[-\\|/] \w[^\n]*$', seen())
    h.talk(CTRL_C, env=tmp)
    check('Ctrl+C at a question', clean(), (h.out, h.out.restored, h.root.exists()))
    h.talk('1', when('looking for where', CTRL_C), env=tmp)
    check('Ctrl+C while something moves', clean(), (h.out, h.out.restored, h.root.exists()))
    h.talk('1', '1', CTRL_C, env=tmp)
    check('Ctrl+C at a later question', clean(), (h.out, h.out.restored, h.root.exists()))

    def slowly(what):
        if 'tool.sh' in what and 'raw' in what and not mark.exists():
            mark.write_text('')
            time.sleep(1.5)
    world.hook = slowly
    h.talk('1', '1', '2', when(mark, CTRL_C), env=tmp)
    world.hook = None
    check('Ctrl+C during the download: nothing was changed', mark.exists() and clean(), (h.out, h.out.restored, h.root.exists()))
    mark.unlink()
    h.path('slow-tasks').write_text('')
    out = h.talk('1', '1', '2', when(mark, CTRL_C), env=tmp)
    check('Ctrl+C while it is put in place: that is brought to its end, it is said, and then it leaves', out.code and f'\ndemo (Universal) ENABLED\n{NOW}' in out and 'Install this program' not in out and 'Installed skills found' not in out.split('Done. ')[1] and mark.exists() and h.has(AGENTS, LATER) and h.state()['error'] == '' and h.state()['day'] and len(h.tasks()) == 1 and out.restored is True, (out, h.state()))
    h.do('enable', PAGE)
    mark.unlink()
    out = h.talk('1', '2', when(mark, CTRL_C), env=tmp)
    check('Ctrl+C while updates are disabled: nothing of them is left', out.code and re.search(r'\nDone\. Automatic updates are disabled: demo\.[^\n]*\n' + re.escape(STILL_HERE) + r'[^\n]*\n*$', out) and mark.exists() and not h.state() and not h.tasks() and out.restored is True, (out, h.tasks()))
    h.path('slow-tasks').unlink()
    h.do('enable', PAGE)
    if WINDOWS:
        for shell in ['cmd', '/c'], [POWERSHELL[0], '-NoProfile', '-Command']:
            out = h.talk(CTRL_C, cmd=[*shell, NAME], env={'PATH': f'{h.root / ".bin"};{os.environ["PATH"]}'})
            check(f'through the starter in {shell[0][-14:]}: no question about a batch job', 'Installed skills' in out and 'Terminate' not in out and out.restored is True, out)


@scenario
def breaking_off_git():
    h, r = Home(), world.repo('maker/demo', V1)
    clone, mark = h.path(AGENTS, 'demo'), h.path('now')
    world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
    r.push(V2, ago=5)

    def slowly(what):
        if ' fetch' in what and h.tasks() and not mark.exists():
            mark.write_text('')
            time.sleep(4)
    world.hook = slowly
    out = h.talk('1', '2', when(mark, CTRL_C))
    world.hook = None
    check('Ctrl+C while git fetches: it is said that this is not finished, and then it leaves', mark.exists() and out.code and re.search(r'\ndemo \(Universal\) ENABLED\nAutomatic updates are enabled now, from GitHub: maker/demo\. Not finished, it will be tried again by itself: ', out) and 'Install this program' not in out and out.restored is True and h.has(AGENTS, {'tool.sh': None}), (out, out.code))
    check('and status says so', 'not finished' in h.do('status'), h.out)
    h.daily(0)
    check('the next start finishes it', (clone / 'tool.sh').exists() and 'up to date' in h.do('status'), (h.out, h.state()))


@scenario
def install():
    h, r = Home(), two_versions(ago=0)
    now = {k: v for k, v in LATER.items() if v is not None}
    for d in '.claude', '.gemini/config', '.trae', '.lmstudio':
        h.path(d).mkdir(parents=True)
        h.path(d, 'settings').write_text('x')
    h.path('.kode/skills').mkdir(parents=True)   # by some installer of skills: whether the program is there cannot be told, so its folder counts
    h.path('.adal').mkdir()
    h.path('.adal/.DS_Store').write_text('x')
    h.do('enable', PAGE)
    check('enable of a skill that is not installed names the ready command', h.code == 1 and re.search(rf'in no folder of a known program\. Nothing was changed\. To install it and enable its automatic updates: .*install {re.escape(PAGE)} Universal AdaL LM Studio"?\n', h.out), h.out)
    h.do('enable', 'demo')
    check('and by its name: it says how to get it', h.code == 1 and re.search(r'^skill-refresher: demo is in no folder of a known program\. .*: .*install <address of its page>"?\n$', h.out) and not h.root.exists(), h.out)
    check('and nothing of the program is left', not h.root.exists() and not h.tasks() and not h.path('.local/bin', NAME).exists())
    out = SHOWN['install without a terminal'] = h.do('install', PAGE)
    listed = re.findall(r'(?m)^  (\w+(?: \w+)*)', out)
    check('without programs and without a terminal: what there is, by the names that the command takes', h.code == 1 and listed == ['Universal', 'AdaL', 'Claude Code', 'Antigravity', 'Kode', 'LM Studio', 'Trae'] and 'These programs have a folder on this computer:\n' in out and '\n  Universal     the folder ~' in out and not h.root.exists(), out)
    check('and a command ready to be copied', re.search(rf'(?m)^For example: .*install {re.escape(PAGE)} Universal AdaL LM Studio"?$', out) and '\nTo install it into all of them write --for-all in place of the names. ' in out, out)
    h.do('install', PAGE, '--all')
    check('with --all, which means all skills and so names no program, the answer is the same', h.code == 1 and h.out == out and not h.root.exists(), h.out)
    h.do('install', PAGE, 'claude-code', 'word', 'Star', '--for-all')
    check('an unknown name is refused, with the list', h.code == 1 and 'there is no program word, Star.' in h.out and '\n  LM Studio\n' in h.out and not h.root.exists() and not h.path(CLAUDE, 'demo').exists(), h.out)
    for what, address, says in [('no such repository', 'https://github.com/no/such', 'was not found'), ('no such folder', PAGE + '2', 'no folder'), ('no skill', 'https://github.com/maker/empty', 'no SKILL.md'),
                                ('several skills', 'https://github.com/maker/many', 'not one skill there, but 2: a, b'), ('a skill with a link in it', 'https://github.com/maker/linked', 'has a link in it')]:
        world.repo('maker/empty', {'README.md': 'x'}) if 'empty' in address else None
        world.repo('maker/many', {'a/SKILL.md': md('a'), 'b/SKILL.md': md('b')}) if 'many' in address else None
        world.repo('maker/linked', {'SKILL.md': md('linked'), 'l': ('link', 'SKILL.md')}) if 'linked' in address else None
        h.do('install', address)
        check(f'the address is checked before anything else: {what}', h.code == 1 and says in h.out and 'Claude Code' not in h.out and not h.root.exists(), h.out)
    foreign = {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
    h.put('.trae/skills', foreign)
    out = h.do('install', PAGE, 'Claude_Code', 'LM', 'Studio', 'codex', 'trae', 'Kode', 'IBM', 'Bob', '--safe-days', '5')
    check('the latest version is put at once into those that are named', h.code == 0 and all(h.has(d, now) for d in (AGENTS, CLAUDE, '.lmstudio/skills', '.kode/skills', '.bob/skills')) and h.state()['days'] == '5' and not h.state()['waiting'], out)
    check('one that reads the shared folder gets no copy of its own', not h.path(CODEX).exists() and 'Codex reads the universal folder, so' in out, out)
    check('one without a folder is served and it is said', 'IBM Bob has no folder on this computer yet. The skill is there for it all the same, in ' in out and 'Kode has no' not in out and 'Claude Code has no' not in out, out)
    check('another skill of the name gives way to it, with all that lay beside it', h.has('.trae/skills', {**now, 'x': None}) and 'Left alone' not in out and 'Trae' in out.split('Done. ')[1], out)
    check('nobody else gets it', not h.path('.gemini/config/skills').exists())
    r.push({'skills/demo/new.txt': 'n'})
    h.daily()
    check('from the next version on it waits', h.has(AGENTS, {'new.txt': None}) and h.state()['waiting'])
    wipe(h.path(CLAUDE, 'demo'))
    h.daily(5.1)
    check('it acts once', not h.path(CLAUDE, 'demo').exists() and h.has(AGENTS, {'new.txt': 'n'}))
    h.path('.pi').mkdir()
    h.do('install', PAGE, '--for-all')
    check('--for-all: every program that is found', h.has('.gemini/config/skills', {'new.txt': 'n'}) and h.has(CLAUDE, {'new.txt': 'n'}) and h.state()['days'] == '5', h.out)

    h, r = with_programs()
    h.do('install', PAGE, 'claude-code', '--all')
    check('--all beside the names of programs adds none: into those that are named', h.code == 0 and h.has(CLAUDE, LATER) and not h.path('.gemini/config/skills/demo').exists(), h.out)
    h.do('install', PAGE, 'claude-code', '--for-all')
    check('--for-all beside them: into all', h.code == 0 and h.has('.gemini/config/skills', LATER), h.out)

    h = Home()
    world.repo('maker/one-skill', {'SKILL.md': md('short', 'x')})
    h.do('install', 'https://github.com/maker/one-skill', 'universal')
    check('a skill gets the name that it gives itself', h.has(AGENTS, {'SKILL.md': md('short', 'x')}, 'short'), h.out)
    h = Home()
    world.repo('maker/one-skill', {'other/SKILL.md': md('other', 'x')})
    h.put(CODEX, {'SKILL.md': md('other', 'x')}, 'mine')
    h.do('install', 'https://github.com/maker/one-skill', 'universal')
    check('or the one under which it is installed already; the only skill of a repository needs no folder', h.has(AGENTS, {'SKILL.md': md('other', 'x')}, 'mine') and len(h.state('mine')['dir']) == 2, h.out)
    h = Home()
    r = two_versions(5)
    world.left = 0
    h.do('install', PAGE, 'universal')
    check('without an answer nothing is left', h.code == 1 and 'asks to wait' in h.out and not h.root.exists() and not h.path('.agents').exists(), h.out)
    world.left = 60


@scenario
def install_of_one_that_is_on():
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    for d in '.claude', '.trae':
        h.path(d).mkdir()
        h.path(d, 'settings').write_text('x')
    h.do('enable', PAGE)
    r.push({'skills/demo/SKILL.md': md('demo', 'not yet'), 'skills/demo/new.txt': 'n'})
    h.daily()
    waits, asked = h.state()['waiting'], []
    world.hook = asked.append
    h.do('install', PAGE)
    check('the list of programs downloads nothing of a version that waits', 'where to install demo?' in h.out and waits and not [a for a in asked if r.head in a and ('SKILL.md' in a or 'new.txt' in a)], asked)
    out = h.do('install', PAGE, 'claude-code')
    check('another program gets the version that is installed, and the later one goes on waiting', h.code == 0 and h.has(CLAUDE, LATER | {'new.txt': None}) and h.has(AGENTS, LATER | {'new.txt': None}) and h.state()['waiting'] == waits
          and out.startswith('demo (Universal, Claude Code) ENABLED\nDone. Installed into: Claude Code. Automatic updates had been enabled before, from GitHub: maker/skills. A new version waits until '), out)
    check('nor is it downloaded now', not [a for a in asked if 'new.txt' in a], asked)
    world.rename(r, 'better/name')
    asked.clear()
    out = h.do('install', 'https://github.com/better/name/tree/main/skills/demo', 'trae')
    check('the same under the new name of its repository', h.code == 0 and h.has('.trae/skills', LATER | {'new.txt': None}) and h.state()['waiting'] == waits and not [a for a in asked if r.head in a and '/SKILL.md' in a and 'raw' in a], (out, asked))
    world.repo('maker/other', under('skills/demo', V1))
    h.do('install', 'https://github.com/maker/other/tree/main/skills/demo', 'trae')
    check('a stranger with the same folder is another source', h.code == 0 and h.state()['repo'] == 'maker/other' and h.has('.trae/skills', V1), h.out)
    h.do('install', 'https://github.com/better/name/tree/main/skills/demo', 'trae')
    check('and back: the latest version at once, for it is another source again', h.state()['repo'] == 'better/name' and h.has(AGENTS, {'new.txt': 'n'}), h.out)
    world.hook = None
    h.daily(2.1)
    check('and comes when it has waited', h.has(CLAUDE, {'new.txt': 'n'}) and h.has(AGENTS, {'new.txt': 'n'}), h.state())

    h, r = Home(), two_versions(0)
    h.put(AGENTS, V1)
    h.path('.claude').mkdir()
    h.path('.claude/settings').write_text('x')
    h.do('enable', PAGE)
    out = h.do('install', PAGE, 'claude-code')
    check('while the first version still waits, the other program waits too', h.code == 0 and h.has(AGENTS, V1) and not h.path(CLAUDE).exists() and '\nDone. Automatic updates had been enabled before, from GitHub: maker/skills. A new version waits until ' in out and '\nAs soon as its version has waited, it comes to these too: Claude Code.\n' in out, out)
    h.daily(2.1)
    check('and gets it with the others', h.has(CLAUDE, LATER) and h.has(AGENTS, LATER), h.state())


@scenario
def install_from_another_source():
    NEW = {'SKILL.md': md('demo', 'from the new home'), 'new.txt': 'n'}
    OTHER = 'https://github.com/new/home/tree/main/demo'

    def home(*programs):
        h, r = Home(), two_versions(5)
        for d in programs or ('.claude', '.trae', '.lmstudio'):
            h.path(d).mkdir()
            h.path(d, 'settings').write_text('x')
        h.put(AGENTS, V1)
        h.put(CLAUDE, V1)
        h.do('enable', PAGE, '--safe-days', '5')
        return h, r, world.repo('new/home', under('demo', NEW))
    h, r, new = home()
    foreign = {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
    h.put('.lmstudio/skills', foreign)
    h.path(CLAUDE, 'demo/mine.txt').write_text('mine')
    out = SHOWN['install from another source'] = h.do('install', OTHER, 'trae')
    s = h.state()
    check('the source changes, and its latest version goes only into the program named', h.code == 0 and s['repo'] == 'new/home' and s['days'] == '5' and len(s['dir']) == 1 and h.has('.trae/skills', NEW) and not h.moved() and h.has(AGENTS, LATER) and h.has(CLAUDE, {**LATER, 'mine.txt': 'mine'}), (out, s))
    check('what is said: where the former copies stay, and the way back', out.startswith('demo (Trae) ENABLED\nDone. It is updated from GitHub: new/home now, and no more from GitHub: maker/skills. Installed into: Trae. The latest version is installed.\n'
          'Not updated any more, because a skill can have one source only: the one from GitHub: maker/skills in Universal, Claude Code, which stays as it is.\nTo take that back: ') and out.count('.claude') == out.count('.agents') == 0, out)
    h.do('enable', re.search(r'(?m)^To take that back: .* enable (\S+)$', out)[1])
    check('and that command does it', h.code == 0 and h.state()['repo'] == 'maker/skills' and len(h.state()['dir']) == 2 and h.state()['days'] == '5' and h.has('.trae/skills', NEW) and 'the one from GitHub: new/home in Trae, which stays as it is.' in h.out, h.out)
    h.do('enable', PAGE)
    check('done again it changes nothing', 'Nothing was changed: ' in h.out and 'Left alone: ' in h.out, h.out)
    out = h.do('install', OTHER, 'trae', 'universal', 'claude-code')
    s = h.state()
    check('and into every one named', h.code == 0 and s['repo'] == 'new/home' and all(h.has(d, NEW) for d in (AGENTS, CLAUDE, '.trae/skills')), out)
    check('what the old source had and the new one has not is deleted, what a person has put there stays', h.has(AGENTS, {'tool.sh': None}) and h.has(CLAUDE, {'tool.sh': None, 'mine.txt': 'mine'}), out)
    check('the days stay', s['days'] == '5' and len(h.tasks()) == 1, s)
    check('it is said where the former one was replaced, and the way back', out.startswith('demo (Universal, Claude Code, Trae) ENABLED\nDone. It is updated from GitHub: new/home now, and no more from GitHub: maker/skills. Replaced in Universal, Claude Code: the skill from GitHub: maker/skills. The latest version is installed.\n')
          and re.search(r'(?m)^To take that back, in its latest version: .* install \S+ Universal Claude Code$', out) and 'one source only' not in out, out)
    check('a folder that is not named and not kept is left alone, and it is said', h.has('.lmstudio/skills', {**foreign, 'new.txt': None}) and 'Left alone' in out, out)
    new.push({'demo/new.txt': 'later'})
    h.daily()
    waits = h.has(AGENTS, {'new.txt': 'n'}) and h.state()['waiting']
    h.daily(5.1)
    check('from then on it is updated from there, after the wait', waits and h.has(AGENTS, {'new.txt': 'later'}) and h.has('.trae/skills', {'new.txt': 'later'}), h.state())
    h.do('install', OTHER, 'trae', '--safe-days', '7')
    check('the days change when they are given', h.state()['days'] == '7', h.out)

    h, r, new = home()
    h.put('.trae/skills', NEW)
    h.do('enable', OTHER)
    out = h.do('install', OTHER, 'universal')
    check('a copy that was left of the former source is another skill now, and gives way as a whole', h.code == 0 and h.has(AGENTS, {**NEW, 'same.txt': None, 'tool.sh': None}) and set(h.moved(AGENTS)) == {k for k, v in LATER.items() if v is not None}
          and '\nReplaced in Universal: another skill of this name' in out and 'Brought to' not in out, out)

    h, r, new = home()
    text = LATER['SKILL.md'] if 'SKILL.md' in LATER else V1['SKILL.md']
    h.path(CLAUDE, 'demo/SKILL.md').write_bytes((text + 'a line of my own\n').encode())
    h.path(AGENTS, 'demo/SKILL.md').write_bytes((text + 'a line of my own\n').encode())
    out = h.do('install', PAGE, 'claude-code')
    check('on from the same source: a changed copy of the program that is named is brought to the installed version', h.code == 0 and h.has(CLAUDE, {'SKILL.md': text}), out)
    check('one of a program that is not named keeps the change', h.path(AGENTS, 'demo/SKILL.md').read_text().endswith('a line of my own\n'), out)
    h.path(CLAUDE, 'demo/SKILL.md').write_bytes((text + 'a line of my own\n').encode())
    h.do('install', OTHER, 'claude-code')
    check('with another source one with a change of one\'s own is replaced as well, and the program that is not named keeps its copy', h.code == 0 and h.has(CLAUDE, NEW) and h.path(AGENTS, 'demo/SKILL.md').read_text().endswith('a line of my own\n'), h.out)

    h, r, new = home()
    before = h.state()
    for what, answer in ('its files do not come', lambda a: (500, b'') if 'new.txt' in a else None), ('the host asks to wait', lambda a: (429, b'') if 'new/home' in a else None):
        world.instead = answer
        h.do('install', OTHER, 'trae')
        world.instead = None
        check(f'the new source cannot be downloaded, {what}: all stays as it was', h.code == 1 and h.state()['repo'] == before['repo'] and h.has(AGENTS, LATER) and h.has(CLAUDE, LATER) and not h.path('.trae/skills/demo').exists() and len(h.tasks()) == 1, h.out)
    h.daily()
    check('and the old source goes on', h.state()['repo'] == 'maker/skills' and not h.state()['error'], h.state())

    h, r, new = home()
    h.path('.trae/skills/demo').mkdir(parents=True)
    for k, v in foreign.items():
        h.path('.trae/skills/demo', k).write_bytes(v.encode())
    subprocess.run(['git', 'init', '-q', str(h.path('.trae/skills/demo'))], check=True)
    out = h.do('install', OTHER, 'trae')
    check('a folder that is a git repository itself is not touched; if there is no other, that is an error, and the source stays', h.code == 1 and 'was not installed' in out and h.has('.trae/skills', {**foreign, 'new.txt': None}) and h.state()['repo'] == 'maker/skills', out)
    out = h.do('install', OTHER, 'trae', 'claude-code')
    check('with another one beside it, it is said', h.code == 0 and h.has('.trae/skills', {**foreign, 'new.txt': None}) and h.has(CLAUDE, NEW) and 'Left alone' in out, out)

    # Something in one folder is in the way, so it is not finished: the state is the one that a broken off start leaves.
    h, r, new = home()
    in_the_way = h.path(CLAUDE, 'demo/dir')
    link(in_the_way, h.put('elsewhere', {'x': 'x'}))
    new.push({'demo/dir/z': 'z'}, ago=8)
    h.do('install', OTHER, 'trae', 'universal', 'claude-code')
    check('(one folder is not finished)', h.has(AGENTS, NEW) and h.has(CLAUDE, LATER) and h.state()['repo'] == 'new/home', h.out)
    new.push({'demo/new.txt': 'not yet'})
    (os.rmdir if WINDOWS else os.unlink)(in_the_way)
    h.daily()
    check('what was cut short is finished from the new source, and not with what still waits', h.has(CLAUDE, {**NEW, 'tool.sh': None}) and h.has(AGENTS, NEW), (h.state(), h.out))

    h, r, new = home()
    h.path('no-tasks').write_text('')
    if not WINDOWS:   # a timer that is there already is good enough for systemd
        wipe(h.path('.tasks'))
    h.do('install', OTHER, 'trae')
    h.path('no-tasks').unlink()
    check('the scheduler refuses: the old source stays, and so do the files', h.code == 1 and 'stays as it was' in h.out and h.state()['repo'] == 'maker/skills' and h.has(AGENTS, LATER) and h.has(CLAUDE, LATER), h.out)
    h.daily()
    check('and goes on', not h.state()['error'] and h.state()['repo'] == 'maker/skills' and not h.state()['waiting'], h.state())

    h, r, new = home()
    h.put('.lmstudio/skills', {k: v for k, v in LATER.items() if v is not None})   # put there since the last run
    link(h.path(CLAUDE, 'demo/dir'), h.put('elsewhere', {'x': 'x'}))
    new.push({'demo/dir/z': 'z'}, ago=8)   # so it is not finished there: this is what keeps the old lists
    out = h.do('install', OTHER, 'trae', 'universal', 'claude-code')
    h.daily()
    check('a copy that was said to be left alone is left alone the next day too', 'Left alone' in out and h.has('.lmstudio/skills', {**LATER, 'new.txt': None}), (out, h.state()))

    h, r, new = home()
    r2 = world.repo('maker/skills', under('skills/demo', NEW))
    h.do('install', PAGE, 'trae', 'universal')
    check('a repository made anew under the old name is another source', h.code == 0 and h.has(AGENTS, NEW) and h.has('.trae/skills', NEW) and h.has(CLAUDE, LATER) and 'no more from GitHub: maker/skills, folder skills/demo, another repository' in h.out, h.out)

    h = Home(); two_versions(5)
    h.path('.codex').mkdir(); h.path('.codex/settings').write_text('x')
    h.put(CODEX, foreign)
    h.do('enable', PAGE)
    check('enable with an address puts it nowhere', h.code == 1 and h.has(CODEX, foreign) and not h.path(AGENTS).exists() and not h.root.exists() and re.search('install [^ ]* Codex"?$', h.out.strip()), h.out)
    h.do('install', PAGE, 'codex')
    check('and install puts the new one into the shared folder only: Codex shows neither the former one nor the new one twice', h.code == 0 and h.has(AGENTS, LATER) and not list(h.path(CODEX).iterdir()) and ' Installed into: Universal.' in h.out and '\nTaken out of Codex: ' in h.out and 'Left alone' not in h.out, h.out)
    h = Home(); two_versions(5)
    h.put(CODEX, foreign); h.put(AGENTS, foreign)
    h.do('install', PAGE, 'codex')
    check('with another one in the shared folder too: both give way', h.code == 0 and not h.path(CODEX, 'demo').exists() and h.has(AGENTS, {**LATER, 'x': None}), h.out)
    h = Home(); two_versions(5)
    h.put(CODEX, V1)
    h.do('install', PAGE, 'codex')
    check('a copy of this very skill there is brought to the latest version, and none comes beside it', h.code == 0 and h.has(CODEX, LATER) and not h.path(AGENTS).exists() and 'Brought to the latest version: Codex.' in h.out, h.out)

    h = Home(); two_versions(5)
    h.path('.gemini/config').mkdir(parents=True); h.path('.gemini/config/settings').write_text('x')
    h.put('.gemini/antigravity/skills', foreign)
    h.do('install', PAGE, 'antigravity')
    check('a program with folders of both kinds: the new one comes into its own, the former one goes from the other', h.code == 0 and not h.path('.gemini/antigravity/skills/demo').exists() and h.has('.gemini/config/skills', LATER) and 'Left alone' not in h.out, h.out)

    h, r, new = home()
    r.push({'skills/demo/new.txt': 'waits'})
    h.daily()
    world.rename(r, 'better/name')
    h.do('install', PAGE, 'trae')
    check('the old address of a renamed repository is the same source: what waits goes on waiting', h.code == 0 and h.has('.trae/skills', LATER | {'new.txt': None}) and h.has(AGENTS, {'new.txt': None}) and h.state()['waiting'] and 'no more from' not in h.out, h.out)

    h, r, new = home()
    h.put('.trae/skills', {'SKILL.md': NEW['SKILL.md'], 'new.txt/mine': 'x'})   # of the new source, not to be finished yet
    h.do('enable', OTHER)
    said = h.out
    h.daily()
    check('the source changed by enable: its own copy is updated, the others stay as they are', 'Left alone' not in said and 'maker/skills in Universal, Claude Code, which stays' in said and h.state()['repo'] == 'new/home' and h.has('.trae/skills', NEW) and h.has(AGENTS, LATER) and h.has(CLAUDE, LATER), (said, h.state()))

    # While the scheduler's run is at work.
    h, r, new = home()
    r.push({'skills/demo/slow.txt': 's'})
    h.daily()
    begun, done = threading.Event(), threading.Event()

    def slowly(what):
        if 'slow.txt' in what:
            begun.set()
            done.wait(170 if WINDOWS else 60)   # install takes long on a busy computer
    world.later(5.1)
    h.edit(day='2000-01-01')
    world.hook = slowly
    run = subprocess.Popen(h.cmd('run', 'demo'), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    begun.wait(60)
    out = h.do('install', OTHER, 'trae')
    check('while a run is putting files in place install gives up, and changes nothing', h.code == 1 and 'is being updated right now' in out and h.state()['repo'] == 'maker/skills' and not h.path('.trae/skills/demo').exists(), out)
    done.set()
    run.wait()
    world.hook = None
    h.do('install', OTHER, 'trae', 'universal')
    check('and afterwards it does it all', h.code == 0 and h.has(AGENTS, {**NEW, 'slow.txt': None}) and h.has('.trae/skills', NEW), h.out)

    h = Home()
    two_versions(5)
    h.path('.claude').mkdir()
    h.path('.claude/settings').write_text('x')
    h.put(CLAUDE, foreign)
    h.do('install', PAGE, 'claude-code')
    check('install replaces another skill of the name as a whole', h.code == 0 and h.has(CLAUDE, {**LATER, 'x': None}) and h.moved(CLAUDE) == foreign and '\nReplaced in Claude Code: another skill of this name' in h.out, h.out)


@scenario
def install_over_another_skill():
    now = {k: v for k, v in LATER.items() if v is not None}
    foreign = {'SKILL.md': md('demo', 'foreign'), 'scripts/x.sh': 'evil', 'gone/b.txt': 'b'}

    def begin(*, files=foreign, folder=None, on=False, ago=5):
        h, r = Home(), two_versions(ago)
        for d in '.claude', '.trae':
            h.path(d).mkdir()
            h.path(d, 'settings').write_text('x')
        if on:
            h.put(AGENTS, V1)
            h.do('enable', PAGE)
        return h, r

    def cloned(h, at, *new):   # a clone of a fake, with files that are nowhere else
        world.repo('fake/demo', foreign)
        clone = at if isinstance(at, pathlib.Path) else h.path(at, 'demo')
        world.clone(f'{world.web}github.com/fake/demo.git', str(clone))
        for f in new:
            (clone / f).parent.mkdir(exist_ok=True)
            (clone / f).write_text('mine')
        return clone
    left = lambda h, d: [p.name for p in h.path(d).iterdir()]

    h, r = begin()
    h.put(CLAUDE, {**foreign, 'mine.txt': 'mine'})
    h.do('install', PAGE, 'claude-code')
    check('an ordinary folder is replaced whole: nothing of the former skill stays, nor what lay beside it, and all of it lies elsewhere', h.code == 0 and h.moved(CLAUDE) == {**foreign, 'mine.txt': 'mine'} and h.has(CLAUDE, {**LATER, 'scripts/x.sh': None, 'mine.txt': None}) and left(h, CLAUDE) == ['demo'], h.out)
    h, r = begin()
    h.put(CLAUDE, {'SKILL.md': V1['SKILL.md'] + 'a line of my own\n', 'mine.txt': 'mine', 'same.txt': 'mine'})
    h.do('install', PAGE, 'claude-code')
    check('an edited copy of this very skill: as at an update, what the skill does not know stays', h.code == 0 and h.has(CLAUDE, {**LATER, 'mine.txt': 'mine'}), h.out)

    h, r = begin()
    clone = cloned(h, CLAUDE, 'settings.json', 'venv/lib', 'scripts/mine')
    (clone / '.git/info/exclude').write_text('venv\n')
    h.do('install', PAGE, 'claude-code')
    check('a clone in which all is pushed: it goes as a whole, with .git and the new files in it', h.code == 0 and h.has(CLAUDE, {**LATER, '.git/HEAD': None, 'scripts/x.sh': None, 'settings.json': None, 'venv/lib': None}) and left(h, CLAUDE) == ['demo']
          and {**foreign, 'settings.json': 'mine', 'venv/lib': 'mine', 'scripts/mine': 'mine'}.items() <= h.moved(CLAUDE).items() and '.git/HEAD' in h.moved(CLAUDE) and h.noted(CLAUDE, *h.moved(CLAUDE)), h.out)
    h, r = begin()
    clone = cloned(h, CLAUDE)
    (clone / 'SKILL.md').write_text(foreign['SKILL.md'] + 'mine')
    h.do('install', PAGE, 'claude-code')
    check('one with something not pushed is left alone; if there is no other program, that is an error', h.code == 1 and UNPUSHED in h.out and 'was not installed' in h.out and (clone / 'SKILL.md').read_text().endswith('mine') and not h.root.exists(), h.out)
    h.do('install', PAGE, 'claude-code', 'trae')
    check('with another one beside it, it is said, with the reason', h.code == 0 and h.has('.trae/skills', now) and h.out.count(UNPUSHED[1:]) == 1 and (clone / 'SKILL.md').read_text().endswith('mine'), h.out)
    check('and status, which knows of no address, says only that it is another skill', 'another skill of this name' in h.do('status') and 'not pushed' not in h.out, h.out)

    for what, inside in ('a link into a repository elsewhere', 'skills/demo'), ('a link to a clone elsewhere', ''):
        h, r = begin()
        clone = cloned(h, h.path('dev'))
        (clone / inside).mkdir(parents=True, exist_ok=True)
        (clone / inside / 'SKILL.md').write_text(foreign['SKILL.md'] + 'mine')
        h.path(CLAUDE).mkdir()
        link(h.path(CLAUDE, 'demo'), clone / inside)
        h.do('install', PAGE, 'claude-code')
        check(f'{what}: only the link goes', h.code == 0 and h.has(CLAUDE, now) and h.path(CLAUDE, 'demo').resolve() == h.path(CLAUDE).resolve() / 'demo' and (clone / inside / 'SKILL.md').read_text().endswith('mine') and (clone / '.git/HEAD').exists() and left(h, CLAUDE) == ['demo'], h.out)
        h.do('install', PAGE, 'trae')
        check('and the next start has nothing more to say of it', 'Left alone' not in h.out, h.out)
    h, r = begin()
    h.put(CLAUDE, {'one/SKILL.md': md('one'), 'two/SKILL.md': md('two')})
    h.do('install', PAGE, 'claude-code')
    check('a folder without a SKILL.md at its top may hold other skills: left alone', h.code == 1 and h.has(CLAUDE, {'one/SKILL.md': md('one'), 'SKILL.md': None}) and 'has no SKILL.md' in h.out, h.out)

    for how in ['--for-all'], ['universal'], ['codex']:
        for kind in 'a folder', 'a clone', 'a link':
            h, r = begin()
            if kind == 'a clone':
                cloned(h, CODEX, 'login')
            elif kind == 'a link':
                h.put('elsewhere', foreign)
                h.path(CODEX).mkdir(parents=True)
                link(h.path(CODEX, 'demo'), h.path('elsewhere/demo'))
            else:
                h.put(CODEX, foreign)
            h.do('install', PAGE, *how)
            if how == ['universal']:
                check(f'{kind} with another skill in Codex\'s own folder, which nobody has named: left alone, and said', h.code == 0 and 'foreign' in h.path(CODEX, 'demo/SKILL.md').read_text() and h.path(CODEX, 'demo/scripts/x.sh').exists() and 'Left alone' in h.out, h.out)
            else:
                check(f'{kind} with another skill in Codex\'s own folder, {how[0]}: it goes, and the new one is in the shared folder only', h.code == 0 and left(h, CODEX) == [] and (kind == 'a link' or foreign.items() <= h.moved(CODEX).items() and 'all that was in ~' in h.note(AGENTS)) and h.has(AGENTS, now) and 'Left alone' not in h.out and (kind != 'a link' or h.has('elsewhere', foreign)), (h.out, left(h, CODEX)))

    h, r = begin(ago=0, on=True)
    h.put(CLAUDE, foreign)
    h.put(CODEX, foreign)
    h.do('install', PAGE, 'claude-code', 'codex')
    check('the first version waits still: nothing is replaced before', h.code == 0 and h.has(CLAUDE, foreign) and h.has(CODEX, foreign) and h.has(AGENTS, V1) and '\nAs soon as its version has waited, it comes to these too: Claude Code.\n' in h.out and {'in ', 'out'} < {line[:3] for line in h.state()['dir']}, (h.out, h.state()))
    h.daily(2.1)
    done = lambda: h.has(CLAUDE, now) and left(h, CLAUDE) == ['demo'] and left(h, CODEX) == [] and h.has(AGENTS, LATER) and [line[:3] for line in h.state()['dir']] == ['ok ', 'ok '] and h.moved(CLAUDE) == h.moved(CODEX) == foreign
    check('then it is', done(), h.state())
    for at in 'there', 'out', 'away':
        wipe(h.away)
        h.away.mkdir()
        broken_exchange(h, CLAUDE, foreign, now, at)
        broken_exchange(h, CODEX, foreign, None, at)
        h.daily()
        check(f'also if that was broken off half way, the former ones {at}', done(), (h.state(), h.moved(), left(h, CODEX)))

    for at in 'there', 'out', 'away':
        h, r = begin()
        h.do('install', PAGE, 'claude-code')
        broken_exchange(h, CLAUDE, foreign, now, at)
        h.do('disable', 'demo')
        check(f'disabled while that is broken off, the former one {at}: {"it stays" if at == "there" else "the new one is there whole"}', left(h, CLAUDE) == ['demo'] and h.has(CLAUDE, foreign if at == 'there' else now) and h.moved() == ({} if at == 'there' else foreign), (h.out, h.moved()))
    h, r = begin(ago=0, on=True)
    h.put(CLAUDE, foreign)
    h.do('install', PAGE, 'claude-code')
    h.put(CLAUDE, {'SKILL.md': md('demo', 'something else')})
    h.daily(2.1)
    check('it is the one that was there that gives way, and no other', h.has(CLAUDE, {'SKILL.md': md('demo', 'something else'), 'tool.sh': None}) and h.has(AGENTS, LATER), h.state())

    # The new one cannot come.
    h, r = begin()
    h.put(CLAUDE, foreign)
    if WINDOWS:   # a program stands in the folder
        p = subprocess.Popen([sys.executable, '-c', 'input()'], cwd=h.path(CLAUDE, 'demo'), stdin=subprocess.PIPE)
        out = h.do('install', PAGE, 'claude-code', 'trae')
        p.communicate(b'\n')
        check('a program is at work in the folder: nothing is changed there, and it is said', h.has(CLAUDE, foreign) and left(h, CLAUDE) == ['demo'] and h.has('.trae/skills', now) and 'something is at work in this folder' in out, out)
    else:
        h.put('fake', {'cp': '#!/bin/sh\ncase "$*" in */got/*) exit 1 ;; esac\nexec /bin/cp "$@"\n'}, '')
        h.path('fake/cp').chmod(0o755)
        out = h.do('install', PAGE, 'claude-code', env={'PATH': f'{h.path("fake")}:{h.env()["PATH"]}'})
        check('the disk is full: the former folder is whole again, and it is said', h.has(CLAUDE, foreign) and left(h, CLAUDE) == ['demo'] and 'cannot write there' in out, out)
    h.daily()
    check('and the next day it comes', h.has(CLAUDE, {**LATER, 'scripts/x.sh': None}) and left(h, CLAUDE) == ['demo'] and 'up to date' in h.do('status'), h.out)

    # The skill was on from a fake that had been cloned.
    h, r = begin()
    clone = cloned(h, CLAUDE, 'login')
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/fake/demo.git'], check=True)
    h.do('enable', 'demo')
    on = h.state()['repo']
    h.do('install', PAGE, 'trae', 'claude-code')
    check('from another source than now: a clone gives way too', on == 'fake/demo' and h.code == 0 and h.has(CLAUDE, {**LATER, '.git/HEAD': None, 'login': None, 'scripts/x.sh': None}) and h.moved(CLAUDE)['login'] == 'mine' and h.has('.trae/skills', now) and h.state()['repo'] == 'maker/skills', h.out)


@scenario
def install_over_clones_with_more():
    now = {k: v for k, v in LATER.items() if v is not None}
    foreign = {'SKILL.md': md('demo', 'foreign'), 'scripts/x.sh': 'evil'}
    allow = ['-c', 'protocol.file.allow=always']

    def begin():
        h = Home()
        two_versions(5)
        world.repo('fake/demo', foreign)
        for d in '.claude', '.trae':
            h.path(d).mkdir()
            h.path(d, 'settings').write_text('x')
        return h

    def cloned(h, at=None):
        clone = at or h.path(CLAUDE, 'demo')
        world.clone(f'{world.web}github.com/fake/demo.git', str(clone))
        return clone, lambda *a, at=clone: subprocess.run(['git', '-C', str(at), *ME, *allow, *a], capture_output=True, text=True, check=True).stdout.strip()
    whole = lambda clone: (clone / '.git').exists() and 'foreign' in (clone / 'SKILL.md').read_text()

    for what in 'an edit', 'a commit on another branch':
        h = begin()
        clone, git = cloned(h)
        world.repo('fake/part', {'p.txt': 'p'})
        git('submodule', '--quiet', 'add', f'{world.web}github.com/fake/part.git', 'part')
        git('commit', '-q', '-m', 'part')
        git('update-ref', 'refs/remotes/origin/main', 'HEAD')
        part = clone / 'part'
        if what == 'an edit':
            (part / 'p.txt').write_text('mine')
        else:
            git('checkout', '-q', '-b', 'mine', at=part)
            git('commit', '-q', '--allow-empty', '-m', 'mine', at=part)
            git('checkout', '-q', '-', at=part)
        h.do('install', PAGE, 'claude-code')
        if what == 'an edit':
            check('an edit in a submodule is not pushed either: left alone', h.code == 1 and whole(clone) and UNPUSHED in h.out, h.out)
        else:
            check(f'{what} of a submodule goes along', h.code == 0 and h.has(CLAUDE, {**now, 'part/p.txt': None}) and h.moved(CLAUDE)['part/p.txt'] == 'p' and '.git/modules/part/refs/heads/mine' in h.moved(CLAUDE), h.out)

    # Other folders live from its repository. One that is not there now may be on a drive that is not in: git worktree prune is for the person to say.
    h = begin()
    clone, git = cloned(h)
    git('worktree', 'add', '-q', '--detach', str(h.path('worktree')))
    h.do('install', PAGE, 'claude-code')
    check('another folder works with its repository: left alone, and said', h.code == 1 and whole(clone) and 'git worktree' in h.out, h.out)
    wipe(h.path('worktree'))
    h.do('install', PAGE, 'claude-code')
    check('that folder is gone, but git knows of it yet: said too, with what helps', h.code == 1 and whole(clone) and 'git worktree prune' in h.out, h.out)
    git('worktree', 'prune')
    h.do('install', PAGE, 'claude-code')
    check('and then it is replaced', h.code == 0 and h.has(CLAUDE, now), h.out)

    h = begin()
    clone, git = cloned(h)
    subprocess.run(['git', 'init', '-q', str(clone / 'data')], check=True)
    (clone / 'data/mine').write_text('mine')
    h.do('install', PAGE, 'claude-code')
    check('a repository of the person\'s in it goes along', h.code == 0 and h.has(CLAUDE, {**now, 'data/mine': None}) and h.moved(CLAUDE)['data/mine'] == 'mine' and 'data/.git/HEAD' in h.moved(CLAUDE) and os.listdir(h.path(CLAUDE)) == ['demo'], h.out)

    h = begin()   # the skills' folder is kept in the person's own repository, the clone is a submodule of it
    git = cloned(h, h.path('elsewhere'))[1]
    dots = h.path('.claude')
    git('init', '-q', at=dots)
    git('submodule', '--quiet', 'add', f'{world.web}github.com/fake/demo.git', 'skills/demo', at=dots)
    clone = h.path(CLAUDE, 'demo')
    (clone / 'login').write_text('mine')
    lies = lambda: {f.name: f.read_bytes() for f in clone.iterdir() if f.is_file()}   # with the line ends that git gives it
    before = lies()
    h.do('install', PAGE, 'claude-code')
    check('a clone that is a submodule of another repository: its own lies there, so it is left alone, and said', h.code == 1 and lies() == before and 'submodule' in h.out, (h.out, before, lies()))

    # Ours can come nowhere for Codex: its other skill stays.
    for what in 'a clone with something not pushed', 'a folder without SKILL.md':
        h = begin()
        h.put(CODEX, foreign)
        if what[2] == 'c':
            clone = cloned(h, h.path(AGENTS, 'demo'))[0]
            (clone / 'SKILL.md').write_text(foreign['SKILL.md'] + 'mine')
        else:
            h.put(AGENTS, {'one/SKILL.md': md('one')})
        h.do('install', PAGE, 'codex', 'trae')
        check(f'the shared folder is {what}: the skill in Codex\'s own stays', h.code == 0 and h.has(CODEX, foreign) and h.has('.trae/skills', now) and 'Codex reads' not in h.out and 'Left alone: ~' in h.out, h.out)

    # Links to folders that are not under git.
    h = begin()
    h.put('Documents', {**foreign, 'mine': 'mine'})
    h.path(CLAUDE).mkdir()
    link(h.path(CLAUDE, 'demo'), h.path('Documents/demo'))
    h.do('install', PAGE, 'claude-code')
    check('a link that leads out of the known folders: it goes, and what it led to stays', h.code == 0 and h.has(CLAUDE, now) and h.path(CLAUDE, 'demo').resolve() == h.path(CLAUDE).resolve() / 'demo' and h.has('Documents', {**foreign, 'mine': 'mine'}) and '\nReplaced in Claude Code: a link to ~' in h.out and 'What it led to stays as it is.' in h.out, h.out)
    for named in ['claude-code'], ['claude-code', 'universal']:
        h = begin()
        h.put(AGENTS, {**foreign, 'mine': 'mine'})
        h.path(CLAUDE).mkdir()
        link(h.path(CLAUDE, 'demo'), h.path(AGENTS, 'demo'))
        h.do('install', PAGE, *named)
        if len(named) == 1:
            check('a link to the shared folder, which nobody has named: only the link goes', h.code == 0 and h.has(CLAUDE, now) and h.has(AGENTS, {**foreign, 'mine': 'mine'}) and 'Left alone: ~' in h.out, h.out)
        else:
            check('if that is named too, it gives way itself, once, and the link stays', h.code == 0 and h.has(AGENTS, {**now, 'mine': None}) and h.path(CLAUDE, 'demo').resolve() == h.path(AGENTS, 'demo').resolve() and len(h.state()['dir']) == 1, h.out)
    for inside in False, True:   # with the address of the skill: a clone of the very repository stays behind its link, a bigger checkout cannot be updated
        h, r = Home(), world.repo('maker/demo', under('skills/demo', V1) if inside else V1)
        clone = h.path('dev')
        world.clone(f'{world.web}github.com/maker/demo.git', str(clone))
        subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
        h.path(CLAUDE).mkdir(parents=True)
        at = clone / 'skills/demo' if inside else clone
        link(h.path(CLAUDE, 'demo'), at)
        h.do('enable', 'https://github.com/maker/demo' + ('/tree/main/skills/demo' if inside else ''))
        if inside:
            check('enable with an address, a link into a bigger checkout: it is not touched', h.code == 1 and h.path(CLAUDE, 'demo').resolve() == at.resolve() and 'is a link to where somebody develops the skill' in h.out, h.out)
            h.do('install', 'https://github.com/maker/demo/tree/main/skills/demo', 'claude-code')
            check('install: a folder comes in its place', h.code == 0 and h.has(CLAUDE, V1) and h.path(CLAUDE, 'demo').resolve() != at.resolve() and at.exists() and 'What it led to stays as it is.' in h.out, h.out)
        else:
            check('a link to a clone of the very repository stays, and git updates that', h.code == 0 and h.path(CLAUDE, 'demo').resolve() == clone.resolve() and len(h.state()['dir']) == 1 and 'a link to' not in h.out, h.out)

    # What has given way once is done: the same skill put there again later is the person's own doing.
    h = begin()
    h.put(CLAUDE, foreign)
    clone = cloned(h, h.path('.trae/skills/demo'))[0]
    (clone / 'tool.sh').write_text('mine')
    h.do('install', PAGE, 'claude-code', 'trae')
    wipe(h.path(CLAUDE, 'demo'))
    h.put(CLAUDE, {**foreign, 'mine': 'mine'})
    h.daily()
    check('the former skill is put back by hand while another folder is not finished: it stays', h.has(CLAUDE, {**foreign, 'mine': 'mine'}), h.state())

    # What was there before, as far as it is written down.
    h = begin()
    clone, git = cloned(h)
    git('remote', 'set-url', 'origin', 'https://github.com/fake/demo.git')
    h.do('install', PAGE, 'claude-code')
    check('a clone of another repository: the answer names it, and where it lies now', h.code == 0 and h.has(CLAUDE, now) and '\nReplaced in Claude Code: the skill from GitHub: fake/demo. Now in ' in h.out and 'take that back' not in h.out, h.out)
    h.do('install', 'https://github.com/fake/demo', 'claude-code')
    check('and its address brings it again', h.code == 0 and h.has(CLAUDE, foreign) and h.state()['repo'] == 'fake/demo', h.out)
    h = begin()
    h.put(AGENTS, foreign)
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': {'demo': {'source': 'fake/demo', 'sourceType': 'github', 'sourceUrl': 'https://github.com/fake/demo.git', 'skillPath': 'SKILL.md'}}}))
    h.do('install', PAGE, 'universal')
    check('one that npx skills has put there too', h.code == 0 and h.has(AGENTS, now) and '\nReplaced in Universal: a skill once installed from GitHub: fake/demo. Now in ' in h.out, h.out)
    h = begin()   # the record is about the shared folder, not about this one
    h.put(CLAUDE, foreign)
    h.path('.agents').mkdir(exist_ok=True)
    h.path('.agents/.skill-lock.json').write_text(json.dumps({'version': 3, 'skills': {'demo': {'sourceUrl': 'https://github.com/fake/demo.git', 'skillPath': 'SKILL.md'}}}))
    h.do('install', PAGE, 'claude-code')
    check('a record about another folder says nothing about this one', h.code == 0 and h.has(CLAUDE, now) and 'fake/demo' not in h.out and 'one changed by hand. Now in ' in h.out, h.out)

    # Its folder here has another name than at the source: add would not find it again.
    h = begin()
    world.repo('fake/tools', under('skills/tool', {'SKILL.md': md('tool', 'x')}))
    h.put(CLAUDE, {'SKILL.md': md('tool', 'x')})
    h.do('enable', 'https://github.com/fake/tools/tree/main/skills/tool')
    on_as = h.state() and h.state()['repo']
    h.do('install', PAGE, 'claude-code')
    check('no command is shown that would not work', on_as == 'fake/tools' and h.code == 0 and 'no more from GitHub: fake/tools' in h.out and 'take that back' not in h.out, (on_as, h.out))

    # The version has to wait: what is there is still there, and that is said.
    h, r = Home(), two_versions(0)
    world.repo('fake/demo', foreign)
    h.put(AGENTS, V1)
    h.put(CLAUDE, foreign)
    clone = cloned(h, h.path(CODEX, 'demo'))[0]
    subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/fake/demo.git'], check=True)
    h.do('enable', PAGE)
    h.do('install', PAGE, 'claude-code', 'codex')
    check('what waits to be replaced is not called gone', h.code == 0 and h.has(CLAUDE, foreign) and re.search(r'What lies there now stays until [^\n]*skills.demo \(another skill of this name or one changed by hand\), ~.*skills.demo \(the skill from GitHub: fake/demo\)\.\n', h.out) and 'Now in' not in h.out, h.out)
    h.daily(2.1)
    check('and then it is replaced', h.has(AGENTS, now) and h.has(CLAUDE, now) and not clone.exists(), h.state())

    # The person's own repository with a link in it to where they develop the skill.
    h = begin()
    dots = h.path('dots')
    (dots / 'skills').mkdir(parents=True)
    subprocess.run(['git', 'init', '-q', str(dots)], check=True)
    h.put('dev', foreign)
    link(dots / 'skills/demo', h.path('dev/demo'))
    link(h.path(CLAUDE), dots / 'skills')
    h.put('.trae/skills', foreign)
    h.do('install', PAGE, 'trae', 'claude-code')
    check('a folder of skills that leads into it is like any other: the link in there goes, and what it leads to stays', h.code == 0 and h.has('.trae/skills', now) and not (dots / 'skills/demo').is_symlink() and h.has(CLAUDE, now) and h.has('dev', foreign) and 'What it led to stays as it is.' in h.out, h.out)


@scenario
def install_where_it_cannot_be():
    h, r = Home(), two_versions(5)
    for d in '.claude', '.trae', '.kode':
        h.path(d).mkdir()
        h.path(d, 'settings').write_text('x')
    h.put(CLAUDE, {'notes.txt': 'mine'})
    h.path('.trae/skills').write_text('a file')
    out = h.do('install', PAGE, 'universal', 'claude-code', 'trae')
    check('a program that is left out is named, and why', h.code == 0 and h.has(AGENTS, LATER) and h.has(CLAUDE, {'notes.txt': 'mine', 'SKILL.md': None}) and 'has no SKILL.md: left alone' in out and re.search(r'trae.skills cannot be written to', out), out)
    out = h.do('install', PAGE, 'trae')
    check('by itself it is an error', h.code == 1 and 'cannot be written to' in out and 'demo was not installed' in out and 'in no folder' not in out, out)
    h.do('uninstall')
    wipe(h.path(AGENTS))
    world.hook = lambda what: world.down.add('raw.githubusercontent.com') if 'tool.sh' in what else None
    h.do('install', PAGE, 'kode', 'universal')
    check('after a refusal there are no new folders either', h.code == 1 and not h.path('.kode/skills').exists() and not h.path(AGENTS).exists(), h.out)
    world.hook = None
    world.down.clear()
    h.path('dotfiles/skills').mkdir(parents=True)
    subprocess.run(['git', 'init', '-q', str(h.path('dotfiles'))], check=True)
    subprocess.run(['git', '-C', str(h.path('dotfiles')), 'remote', 'add', 'origin', 'https://github.com/maker/skills'], check=True)
    link(h.path('.kode/skills'), h.path('dotfiles/skills'))
    out = h.do('install', PAGE, 'kode', 'universal')
    check('a folder of skills that is a link into a checkout of the source is left alone, and it is said', h.code == 0 and h.has(AGENTS, LATER) and not h.path('dotfiles/skills/demo').exists() and f'.kode{os.sep}skills is {AT_SOURCE}, so it is left alone and demo is not there.' in out, out)
    h.do('uninstall')
    if WINDOWS or os.getuid():
        closed = h.path('.adal/skills')
        closed.mkdir(parents=True)
        deny = lambda on: subprocess.run(['icacls', str(closed), *(['/deny', '*S-1-1-0:(W)'] if on else ['/remove:d', '*S-1-1-0'])], check=True, capture_output=True) if WINDOWS else closed.chmod(0o555 if on else 0o755)
        deny(True)
        out = h.do('install', PAGE, 'adal')
        deny(False)
        check('nor is it put where nothing may be written', h.code == 1 and 'cannot be written to' in out and not h.root.exists() and not h.tasks() and not list(closed.iterdir()), out)
    h.path('.claude2/x').mkdir(parents=True)
    out = h.do('install', PAGE, env={'CLAUDE_CONFIG_DIR': str(h.path('.claude2'))})
    check('a program with two folders is in the list once', len(re.findall('(?m)^  Claude Code$', out)) == 1, out)
    h.do('install', PAGE, 'Курсор', 'claude-code')
    check('a word in other letters is not passed over', h.code == 1 and 'there is no program Курсор.' in h.out, h.out)
    world.repo('maker/odd', {"my skills/de'mo & 1/SKILL.md": md('odd', 'x')})
    out = h.do('install', "https://github.com/maker/odd/tree/main/my skills/de'mo & 1?tab=readme&x=1")
    check('the command to be copied has a clean address', "install https://github.com/maker/odd/tree/HEAD/my skills/de'mo & 1 Universal AdaL Claude Code" in hosts.urllib.parse.unquote(out) and not re.search("install [^ ]*'", out), out)


@scenario
def two_starts_at_once():
    h, r = Home(), two_versions(5)
    h.put(AGENTS, V1)
    begun, done = threading.Event(), threading.Event()

    def slowly(what):
        if 'tool.sh' in what and 'raw' in what and not begun.is_set():
            begun.set()
            done.wait(60)
    world.hook = slowly
    first = subprocess.Popen(h.cmd('enable', PAGE), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    begun.wait(60)
    out = h.do('enable', PAGE)
    code = h.code
    done.set()
    said = first.communicate()[0].decode('utf-8', 'replace')
    world.hook = None
    check('one that comes while another is downloading gives up, and harms nothing', code == 1 and 'is being updated right now' in out and first.returncode == 0 and h.has(AGENTS, LATER) and h.state() and h.tasks(), (out, said))


@scenario
def a_state_in_use():
    """Another start may read a state or replace it at any moment, and a scanner may have it open."""
    h, r = v1_enabled(5)
    state, new, times = h.root / 'demo/state', h.root / 'demo/state.test', collections.Counter()

    def read():
        with open(state, 'rb'):
            time.sleep(0.05)   # mostly in use: a single attempt would hardly ever do

    def replace():
        new.write_bytes(text)
        os.replace(new, state)
        if WINDOWS:   # as the system itself has it open when it has just put it there
            k = ctypes.WinDLL('kernel32')
            k.CreateFileW.restype, k.CloseHandle.argtypes = ctypes.c_void_p, [ctypes.c_void_p]
            held = k.CreateFileW(str(state), 0x80010000, 7, None, 3, 0, None)   # to read and to delete; it shares everything
            time.sleep(0.01)
            k.CloseHandle(held)

    @contextlib.contextmanager
    def all_the_while(do, pause=0.015):
        over = threading.Event()

        def again_and_again():
            while not over.is_set():
                with contextlib.suppress(PermissionError, FileNotFoundError):
                    do()
                    times[do] += 1
                time.sleep(pause)
        t = threading.Thread(target=again_and_again)
        t.start()
        try:
            yield
        finally:
            over.set()
            t.join()

    def look():
        times['there' if os.path.exists(state) else 'missing'] += 1
    r.push({'skills/demo/new.txt': 'n'})
    with all_the_while(look, 0):
        h.daily()
    check('a state is there at every moment while others are written in its place', not times['missing'] and times['there'] > 50, times)   # a loaded machine looks a few hundred times
    with all_the_while(read):
        h.daily(2.1)
    check('a state that others read all the time is written all the same', h.has(AGENTS, {**LATER, 'new.txt': 'n'}) and h.state()['day'] != '2000-01-01' and h.code == 0, (h.out, h.state()))
    before, text = h.do('status'), state.read_bytes()
    with all_the_while(replace):
        said = [h.do('status') for _ in range(5)]
    check('one that is replaced all the time is read all the same', set(said) == {before} and 'ENABLED' in before, (before, said))
    if WINDOWS:
        with open(state, 'rb'):
            h.do('disable', 'demo')
    else:
        state.parent.chmod(0o555)
        h.do('disable', 'demo')
        state.parent.chmod(0o755)
    check('where it can never be taken away they stay enabled, and it says so', h.code == 1 and 'automatic updates of demo stay enabled: ' in h.out and state.exists() and len(h.tasks()) == 1, h.out)
    if WINDOWS:   # a disable that was killed, and what it has left is in use
        state.rename(state.with_name('leaving'))
        with open(state.with_name('leaving'), 'rb'):
            began = time.time()
            h.do('enable', PAGE)
        check('enable says what is in its way, and soon', h.code == 1 and 'leaving is in use by another program, or may not be changed. Nothing was changed.' in h.out and time.time() - began < 30, (time.time() - began, h.out))
        h.do('enable', PAGE)
        check('and when nothing is, it enables', h.code == 0 and state.exists() and len(h.tasks()) == 1 and not state.with_name('leaving').exists(), h.out)
    with all_the_while(read):
        h.do('disable', 'demo')
    check('else the updates can be disabled meanwhile', h.code == 0 and not state.exists() and not h.tasks(), h.out)
    check('(it was in use)', times[read] > 3 and times[replace] > 20, times)


def harmed(f, how):
    """A state as a power cut may leave it."""
    text = f.read_bytes()
    f.write_bytes({'empty': b'', 'full of zeros': b'\0' * len(text), 'cut off': text[:len(text) // 2], 'without its last line': text[:-4]}[how])


@scenario
def a_state_that_is_not_whole():
    for how in 'empty', 'full of zeros', 'cut off', 'without its last line':
        h, r = with_programs(copies=((AGENTS, V1), (CODEX, V1)))
        h.do('enable', PAGE)
        h.put(AGENTS, {'same.txt': 'mine', 'own.txt': 'mine'})
        r.push(under('skills/demo', {'new.txt': 'n'}))
        h.daily()
        state = h.root / 'demo/state'
        h.edit(day='2000-01-01')
        harmed(state, how)
        h.do('run', 'demo')
        check(f'a state that is {how}: the daily check goes on from the one before it', h.code == 0 and len(h.state()['dir']) == 2 and h.state()['waiting'] and ' ENABLED\n' in h.do('status') and 'is damaged' not in h.out, (h.out, h.state()))
        harmed(state, how)
        h.do('status')
        check('so does a command', h.code == 0 and len(h.state()['dir']) == 2 and 'is damaged' not in h.out and not list((h.root / 'demo').glob('lock*')), (h.out, h.state()))
        h.daily(2.1)
        check('the next version comes, and what the person has stays', all(h.has(d, {**LATER, 'new.txt': 'n', **more}) for d, more in ((AGENTS, {'same.txt': 'mine', 'own.txt': 'mine'}), (CODEX, {}))) and not h.moved(), (h.do('status'), h.state()))
        harmed(state, how)
        h.do('disable', 'demo')
        check('it can be disabled', h.code == 0 and not (h.root / 'demo').exists() and not h.tasks() and h.has(CODEX, LATER), (h.out, list(h.root.rglob('*'))))

        h.do('enable', PAGE)
        harmed(state, how)
        h.daily()
        check('right after it was enabled it goes on too', h.code == 0 and len(h.state()['dir']) == 2 and 'is damaged' not in h.do('status') and NOT_ALL in h.out and 'edited or damaged: same.txt.' in h.out, (h.out, h.state()))
        for f in (h.root / 'demo').glob('state*'):
            harmed(f, how)
        h.do('run', 'demo')
        row = h.do('status').split('\n')[0]
        check('nor is the one before it whole: it says so, and what helps', h.code == 0 and row.startswith('demo: what this program has written down about it is damaged, so nothing is updated. To enable its updates again: ') and row.rstrip('"').endswith(' enable demo'), h.out)
        check('a person is not told that it is enabled', '1) demo (Universal, Codex)\n' in h.talk(), h.out)
        h.do('enable', 'demo')
        check('and that command does help', h.code == 0 and 'Automatic updates are enabled now' in h.out and len(h.tasks()) == 1 and h.has(AGENTS, {'same.txt': 'mine'}) and 'is damaged' not in h.do('status') and ' ENABLED\n' in h.out, h.out)
        for f in (h.root / 'demo').glob('state*'):
            harmed(f, how)
        h.do('disable', 'demo')
        check('or it is disabled', h.code == 0 and not (h.root / 'demo').exists() and not h.tasks(), h.out)

    # a disable that was killed, and the power went with it
    h, r = with_programs()
    h.do('enable', PAGE)
    h.do('enable', PAGE)
    (h.root / 'demo/state').rename(h.root / 'demo/leaving')
    harmed(h.root / 'demo/leaving', 'cut off')
    h.do('status')
    check('a disable that was broken off then is finished', not (h.root / 'demo').exists() and not h.tasks() and 'are disabled: that had been broken off before.' in h.out, h.out)


@scenario
def the_state_that_comes_back_is_older():
    one, two, three = ({'SKILL.md': md('demo', *'abc'[:n], *'klmnop'), 'a.txt': f'{n}', f'only{n}.txt': f'{n}'} for n in (1, 2, 3))

    def on():   # version 2 is there, and the day before it was version 1
        h, r = Home(), world.repo('maker/skills', under('skills/demo', one), age=90)
        h.put(AGENTS, one)
        h.do('enable', PAGE)
        r.push(under('skills/demo', {**two, 'only1.txt': None}))
        later(h)
        h.put(AGENTS, {'own.txt': 'mine'})
        check('(version 2 is there)', h.has(AGENTS, {**two, 'only1.txt': None}), h.out)
        return h, r
    for broken in False, True:
        h, r = on()
        if broken:
            broken_off(h, AGENTS, one, two, ['only1.txt', 'a.txt'])
            h.put(AGENTS, {'own.txt': 'mine'})
        r.push(under('skills/demo', {**three, 'only2.txt': None}))
        harmed(h.root / 'demo/state', 'full of zeros')
        h.daily()
        check(f'a newer version has just come out{", and the former one was on its way" if broken else ""}: the folder has the former one, and does not go back', h.has(AGENTS, {**two, 'only1.txt': None, 'own.txt': 'mine'}) and 'a new version waits until' in h.do('status'), (h.out, h.state(), list(h.path(AGENTS).rglob('*'))))
        h.daily(2.1)
        check('it comes when it has waited, and nothing passes for an edit', h.has(AGENTS, {**three, 'only2.txt': None, 'own.txt': 'mine'}) and not h.moved() and 'up to date' in h.do('status'), (h.out, h.moved()))

    # An edited SKILL.md does not say of which version it is.
    edits = {'SKILL.md': f'{two["SKILL.md"]}mine\n', 'a.txt': 'mine'}
    for again in False, True:
        h, r = on()
        h.put(AGENTS, edits)
        h.daily()
        for day in range(1 + again):
            harmed(h.root / 'demo/state', 'empty')
            world.down.update(['github.com'] * again)
            h.daily()
        world.down.clear()
        h.daily(2.1)
        check(f'the person has edited SKILL.md and another file: both stay{", also if it happens twice before a host answers" if again else ""}', h.has(AGENTS, {**two, 'only1.txt': None, 'own.txt': 'mine', **edits}) and not h.moved(), (h.moved(), h.do('status'), h.state()))
        r.push({'skills/demo/only2.txt': '3'})
        later(h)
        check('and when the author changes a third one, that comes', h.has(AGENTS, {**two, 'only2.txt': '3', **edits}) and not h.moved(), (h.moved(), h.do('status')))

    # What a person has just decided is not taken back.
    h, r = on()
    other = {'SKILL.md': md('demo', 'quite', 'another'), 'x.txt': 'x'}
    world.repo('other/skills', under('skills/demo', other), age=90)
    h.do('install', 'https://github.com/other/skills/tree/main/skills/demo', '--for-all', '--safe-days', '4')
    check('(it comes from elsewhere now)', h.code == 0 and h.has(AGENTS, other), h.out)
    moved = h.moved()
    harmed(h.root / 'demo/state', 'empty')
    h.daily()
    check('the power goes right after a command: the source and the days stay as they were chosen', h.has(AGENTS, other) and h.moved() == moved and h.state()['repo'] == 'other/skills' and h.state()['days'] == '4' and 'up to date' in h.do('status'), (h.out, h.state()))


@scenario
def a_state_is_lost_where_something_else_has_put_a_version():
    """What lies there tells the version, not what the state of before says: an edit stays where the author's file is as in the version that the edit was made on."""
    one, two, three = ({'SKILL.md': md('demo', *'abc'[:n], *'klmnop'), 'a.txt': f'{n}', 'b.txt': f'{n}', f'only{n}.txt': f'{n}', 'c.txt': 'c'} for n in (1, 2, 3))
    edits = {'b.txt': 'mine', 'own.txt': 'mine'}

    def put(h, now, more=None):   # by something else, and edited since
        wipe(h.path(AGENTS, 'demo'))
        h.put(AGENTS, {**now, 'SKILL.md': f'{now["SKILL.md"]}mine\n', **edits} if more is None else {**now, **more})

    def on(then=two, also=None):
        h, r = Home(), world.repo('maker/skills', under('skills/demo', one), age=90)
        for where in filter(None, (AGENTS, also)):
            h.put(where, one)
        h.do('enable', PAGE, '--safe-days', '5')
        r.push(under('skills/demo', {**then, 'only1.txt': None}))
        return h, r

    def then(h, r, now, was, late=None):   # the power goes when the next version has come, and its time comes. late: what is put there just before
        r.push(under('skills/demo', {**dict.fromkeys(was), **now}))
        h.daily()
        h.daily()
        if late:
            put(h, late)
        harmed(h.root / 'demo/state', 'empty')
        h.daily()
        h.daily(5.1)
        check('the next version is there, and nothing but SKILL.md had to give way', h.has(AGENTS, {**dict.fromkeys(was), **now, **edits}) and list(h.moved()) == ['SKILL.md'] and 'b.txt' in h.do('status'), (h.moved(), h.out, h.state()))

    h, r = on()
    later(h, 5.1)
    check('(version 2 is there)', h.has(AGENTS, {**two, 'only1.txt': None}), h.out)
    then(h, r, {**three, 'b.txt': '1'}, two, late=one)   # an older version had been put back

    h, r = on()
    h.daily()
    put(h, two)
    h.daily()
    check('(it is ahead)', 'later version' in h.do('status') and h.has(AGENTS, {'a.txt': '2', 'only1.txt': None, **edits}), (h.out, h.state()))
    then(h, r, {**three, 'b.txt': '2'}, two)   # the one that waited had been brought, and did not come to its turn

    # It has most files in common with that one, if what came new with it counts too.
    like_one = {**two, 'a.txt': '1', 'b.txt': '1'}
    h, r = on(like_one)
    h.daily()
    put(h, like_one, {'SKILL.md': f'{two["SKILL.md"]}mine\n'})
    h.daily()
    r.push(under('skills/demo', {'a.txt': '3'}))
    h.daily()
    h.daily()
    harmed(h.root / 'demo/state', 'empty')
    h.daily()
    h.daily(5.1)
    check('a later version had been put there, in most files as the former one: an edit made on it stays', h.has(AGENTS, {**like_one, 'a.txt': '3', 'SKILL.md': f'{two["SKILL.md"]}mine\n'}) and not h.moved(), (h.moved(), h.out, h.state()))

    # The state of before is mostly that of just before an update, and what waited then is there now.
    h, r = on()
    later(h, 5.1)
    put(h, two, {'SKILL.md': f'{two["SKILL.md"]}mine\n'})
    harmed(h.root / 'demo/state', 'empty')
    r.push({'skills/demo/a.txt': '3'})
    h.daily()
    h.daily(5.1)
    check('the power goes on the day of an update: an edit made since then stays', h.has(AGENTS, {**two, 'a.txt': '3', 'SKILL.md': f'{two["SKILL.md"]}mine\n'}) and not h.moved(), (h.moved(), h.out, h.state()))

    # The same with two folders, and the host does not answer about the edited one when the next version is put into the other.
    h, r = on(also=CLAUDE)
    later(h, 5.1)
    edited = {'SKILL.md': f'{two["SKILL.md"]}mine\n', 'b.txt': 'mine'}
    h.put(CLAUDE, edited)
    harmed(h.root / 'demo/state', 'empty')
    r.push({'skills/demo/a.txt': '3'})
    h.daily()
    world.instead = lambda a: (503, b'down') if 'SKILL.md.atom' in a or 'commits?' in a else None
    h.daily(5.1)
    world.instead = None
    check('(it is in the one, and not in the other)', h.has(AGENTS, {**two, 'a.txt': '3'}) and h.has(CLAUDE, {**two, **edited}), (h.out, h.state()))
    h.daily()
    check('a folder that could not be looked at goes by the same versions a day later: an edit stays', h.has(CLAUDE, {**two, 'a.txt': '3', **edited}) and not h.moved(), (h.moved(), h.out, h.state()))

    # None is installed yet, and one after the other is overtaken before its time.
    h, r = Home(), world.repo('maker/skills', under('skills/demo', one), age=90)
    r.push(under('skills/demo', two))
    h.put(AGENTS, one)
    h.do('enable', PAGE, '--safe-days', '5')
    for n in '345':
        r.push({'skills/demo/a.txt': n})
        h.daily()
    check('an overtaken version that lies nowhere is forgotten', h.state()['waiting'] and not h.state()['version'] and not any(x.startswith('+') for x in h.state()['had']), h.state())

    # The one that waits, and it still does when the power goes.
    h, r = on()
    h.daily()
    put(h, two, edits)
    h.daily()
    h.daily()
    harmed(h.root / 'demo/state', 'empty')
    h.daily()
    check('the version that waited is there already: it stays', h.has(AGENTS, {**two, 'only1.txt': None, **edits}) and not h.moved() and h.state()['waiting'], (h.out, h.state()))
    h.daily(5.1)
    check('and it is the installed one when its time has come', h.has(AGENTS, {**two, 'only1.txt': None, **edits}) and not h.moved() and 'b.txt' in h.do('status') and ' ENABLED\n' in h.out, (h.out, h.moved(), h.state()))


@scenario
def no_room_for_temporary_files():
    """What the hosts have said is cut short then, and must not pass for the whole."""
    if WINDOWS:
        return   # nothing of it is written to a file there
    h, r = Home(), two_versions(50)
    r.push(under('skills/demo', {f'many/{n} {"x" * 90}': 'x' for n in range(300)}), ago=40)
    h.put(AGENTS, LATER)
    h.do('enable', PAGE, '--safe-days', '0')
    check('(it is on)', h.code == 0 and len(h.state()['file']) > 300, h.out)
    r.push({'skills/demo/new.txt': 'n'}, ago=3)
    world.later(1)
    h.edit(day='2000-01-01')
    before = {k: v for k, v in h.state().items()}
    full = [*h.cmd('run', 'demo')]
    p = subprocess.run(['sh', '-c', 'trap "" XFSZ; ulimit -f 40; exec "$@"', '-', *full], env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
    now = {k: v for k, v in h.state().items()}
    check('nothing longer than some lines can be written: the run ends, and nothing is written down', p.returncode == 1 and now == before and h.has(AGENTS, {'new.txt': None}), (p, {k: (before[k], now[k]) for k in now if now[k] != before[k]}))
    h.do('run', 'demo')
    check('and as soon as there is room it goes on', h.code == 0 and h.has(AGENTS, {'new.txt': 'n'}) and 'up to date' in h.do('status'), h.out)


@scenario
def in_no_folder_for_a_while():
    h, r = with_programs(copies=((AGENTS, LATER),))
    h.do('enable', PAGE)
    shutil.move(h.path(AGENTS, 'demo'), h.path('kept'))
    h.daily()
    check('it is in no folder: that is said', 'demo: it is in no folder now; after a month' in h.do('status'), h.out)
    shutil.move(h.path('kept'), h.path(AGENTS, 'demo'))
    check('it is there again: that is said too, and what comes next', h.do('status').startswith('demo (Universal): it was in no folder for a while and is there again; the next daily check looks at it\n') and 'after a month' not in h.out, h.out)
    h.daily()
    check('the next check takes it in', h.do('status').startswith('demo (Universal) ENABLED\n') and 'up to date' in h.out, h.out)


@scenario
def a_reason_for_each_folder():
    h, r = Home(), world.repo('maker/demo', {**V1, 'other.txt': '1'})
    world.catalogue = [('demo', 'maker/demo', 300)]
    for folder in AGENTS, CLAUDE:
        clone = h.path(folder, 'demo')
        subprocess.run(['git', 'clone', '-q', f'{world.web}github.com/maker/demo.git', str(clone)], check=True)
        subprocess.run(['git', '-C', str(clone), 'remote', 'set-url', 'origin', 'https://github.com/maker/demo.git'], check=True)
    h.put(CODEX, {**V1, 'other.txt': '1'})
    h.do('enable', 'demo')
    h.put(AGENTS, {'same.txt': 'mine'})
    h.put(CLAUDE, {'other.txt': 'mine'})
    r.push({'same.txt': 'same 2', 'other.txt': '2'})
    later(h)
    why = re.findall(r'(~[^ ]*demo|[^ ]*demo): you have changed (\S+) in this folder', h.do('status'))
    check('two folders wait for the person: both are named, each with its reason', len(why) == 2 and {f for _, f in why} == {'same.txt', 'other.txt'}, h.out)
    check('and the third, where nothing is wrong, is updated', h.has(CODEX, {'same.txt': 'same 2', 'other.txt': '2'}) and h.out.startswith('demo (Codex) ENABLED\n'), h.out)
    h.do('enable', 'demo')
    check('enable says the same, and does not call it done', h.code == 0 and 'Done.' not in h.out and h.out.count('you have changed') == 2, h.out)
    subprocess.run(['git', '-C', str(h.path(AGENTS, 'demo')), 'checkout', '-q', '--', 'same.txt'], check=True)
    h.daily()
    check('one has put it right: only the other is named', h.has(AGENTS, {'same.txt': 'same 2'}) and h.do('status').startswith('demo (Universal, Codex) ENABLED\n') and h.out.count('you have changed') == 1 and 'other.txt' in h.out, h.out)
    subprocess.run(['git', '-C', str(h.path(CLAUDE, 'demo')), 'checkout', '-q', '--', 'other.txt'], check=True)
    h.daily()
    check('and when both have, nobody', h.do('status').startswith('demo (Universal, Claude Code, Codex) ENABLED\n') and 'up to date' in h.out and not h.state()['wrong'], h.out)

    # One that only the person can put right, and one that may come right by itself
    h, r, clone, git = clone_on()
    there = h.put(CLAUDE, V1)
    h.daily()
    (clone / 'SKILL.md').write_text(md('demo', 'mine'))
    h.put(CLAUDE, {'tool.sh/mine.txt': 'x'})
    readable(there / 'tool.sh', False)
    r.push({'SKILL.md': md('demo', 'one', 'two', 'three', 'new'), 'tool.sh': 'x'})
    later(h)
    said = h.do('status')
    readable(there / 'tool.sh', True)
    check('the reasons of both kinds are told', re.search(r'not finished: \S.*demo: you have changed SKILL\.md .*\. Will be tried again by itself: .*demo: tool\.sh cannot be moved to ', said), said)
    h.daily()
    check('and that is', h.has(CLAUDE, {'tool.sh': 'x'}) and 'tried again' not in h.do('status') and 'you have changed SKILL.md' in h.out, h.out)


@scenario
def a_lock_that_is_nobodys():
    def on():
        h, r = with_programs()
        h.do('enable', PAGE)
        r.push({'skills/demo/new.txt': 'n'})
        h.daily()
        return h, r, h.root / 'demo/lock'

    for what, lay in {'a file': lambda f: (f.write_text('x'), f.chmod(0o444)), 'a folder': lambda f: (f.mkdir(), (f / 'x').write_text('x'))}.items():
        h, r, lock = on()
        lay(lock)
        h.daily(2.1)
        check(f'{what} lies in the place of the lock: the daily check goes on', h.code == 0 and h.has(AGENTS, {'new.txt': 'n'}) and not os.path.lexists(lock), (h.out, h.do('status')))
    if WINDOWS:
        h, r, lock = on()
        who = f'{os.environ["USERNAME"]}:(OI)(CI)(WD,AD,WEA,WA,DC)'
        subprocess.run(['icacls', str(h.root / 'demo'), '/deny', who], check=True, capture_output=True)
    else:
        h, r, lock = on()
        (h.root / 'demo').chmod(0o555)
    WHY = 'nothing is updated: this program cannot write to ~'
    h.daily(2.1) if not WINDOWS else h.do('run', 'demo')
    said = h.code, h.do('status')
    h.do('enable', PAGE)
    enabled = h.code, h.out
    subprocess.run(['icacls', str(h.root / 'demo'), '/remove:d', os.environ['USERNAME']], check=True, capture_output=True) if WINDOWS else (h.root / 'demo').chmod(0o755)
    check('nothing can be written to our own folder: status says so', WHY in said[1] and (WINDOWS or said[0] == 1), said)
    check('and so does enable', enabled[0] == 1 and 'is being updated right now' not in enabled[1] and 'cannot write to ~' in enabled[1] and 'Nothing was changed.' in enabled[1], enabled)
    h.daily(2.1)
    check('and when it can be, it goes on', h.has(AGENTS, {'new.txt': 'n'}) and WHY not in h.do('status'), h.out)
    if WINDOWS:
        return

    # The home folder may be on several computers. A number of a start means nothing on another one.
    h, r, lock = on()
    p = subprocess.Popen(['sh', '-c', 'sleep 300; :', NAME], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    here, text = numbers(), (h.root / 'demo/state').read_bytes()
    for whose, waits in {f'{p.pid}@{here}': True, f'{p.pid}': True, f'99999999@{here}': False, '99999999@elsewhere': True, f'99999999@{os.uname().nodename}pid:[1]': True}.items():
        lock.symlink_to(whose)
        h.daily(2.1)
        check(f'a lock of {"a start that is at work" if str(p.pid) in whose else "one that is not"}{", as 0.8.1 wrote it" if "@" not in whose else ", on another computer" if "elsewhere" in whose else ", in another container" if "pid:[1]" in whose else ""}', h.code == 0 and h.has(AGENTS, {'new.txt': None if waits else 'n'}) and os.path.lexists(lock) == waits, (whose, h.out))
        if waits:
            lock.unlink()
        (h.root / 'demo/state').write_bytes(text)
        h.put(AGENTS, LATER)
        h.path(AGENTS, 'demo/new.txt').unlink(missing_ok=True)
    lock.symlink_to('99999999@elsewhere')
    os.utime(lock, (time.time() - 3700,) * 2, follow_symlinks=False)
    h.daily(2.1)
    check('that of another computer does not hold for more than an hour', h.code == 0 and h.has(AGENTS, {'new.txt': 'n'}) and not os.path.lexists(lock), h.out)
    lock.symlink_to('99999999@elsewhere')
    h.do('enable', 'demo')
    check('until then a command says what holds it', h.code == 1 and 'on another computer or in a container; or a start there was broken off. Try again later: after an hour it does not count any more.' in h.out, h.out)
    (h.root / 'demo/state').rename(h.root / 'demo/leaving')
    since = time.time()
    h.do('status')
    check('and where a disable had been broken off, others do not wait for it', h.code == 0 and time.time() - since < 10 and (h.root / 'demo/leaving').exists(), (time.time() - since, h.out))
    os.killpg(p.pid, 9)
    p.wait()


@scenario
def only_what_we_have_written_ourselves():
    """What lies in a skill's folder in the name of this program is material: nothing is done because it says so."""
    before = {'SKILL.md': md('demo', 'one'), 'a.txt': 'a 1', 'b.txt': 'b 1', 'gone.txt': 'gone'}
    now = {'SKILL.md': md('demo', 'one', 'two'), 'a.txt': 'a 2', 'b.txt': 'b 2', 'c.txt': 'c'}
    lists = f'put{"" if WINDOWS else "100644"} {blob_of("other")} x.sh\ndrop {blob_of("mine")} own.txt\naway - own.txt\n'

    def on(**more):
        h = Home()
        world.repo('maker/skills', under('skills/demo', now), age=50)
        h.put(AGENTS, {**now, 'own.txt': 'mine', **more})
        return h
    whole = {**now, 'own.txt': 'mine', 'x.sh': None}
    for where in f'.{NAME}', f'.{NAME}/zzzzzz':
        for how in ('enable', PAGE), ('run', 'demo'), ('disable', 'demo'):
            h = on()
            if how[0] != 'enable':
                h.do('enable', PAGE)
            h.put(AGENTS, {f'{where}/1': 'other', f'{where}/plan': lists, f'{where}/own': 'mine'})
            if how[0] == 'run':
                h.daily()
            h.do(*how)
            check(f'a list lies in {"the working folder" if where.endswith(NAME) else "a numbered one"}, and none of ours tells of it, {how[0]}: nothing is done by it', h.code == 0 and h.has(AGENTS, whole) and not h.moved() and h.has(AGENTS, {f'{where}/own': 'mine'}), (h.out, list(h.path(AGENTS).rglob('*'))))
    h = on()
    h.do('enable', PAGE)
    for age, name in (3600, 'aaaaaa'), (2 * 86400, 'bbbbbb'):
        d = h.put(AGENTS, {f'.{NAME}/{name}/1': 'half'}) / f'.{NAME}/{name}'
        os.utime(d, (time.time() - age,) * 2)
    h.daily()
    check('a working folder of another computer stays while it may be at work, and goes after a day', h.has(AGENTS, {f'.{NAME}/aaaaaa/1': 'half', f'.{NAME}/bbbbbb': None}) and 'up to date' in h.do('status'), list(h.path(AGENTS).rglob('*')))

    for what in 'another text', 'nothing but zeros':
        h = on()
        h.do('enable', PAGE)
        broken_off(h, AGENTS, before, now, ['a.txt'])
        h.put(AGENTS, {f'.{NAME}/{NUMBER[AGENTS]}/3': 'other' if what == 'another text' else '\0\0\0', 'own.txt': 'mine'})
        h.daily()
        check(f'a new file has {what} since the break: it is not put there, and comes once more', h.has(AGENTS, {**whole, 'gone.txt': None, f'.{NAME}': None}) and 'up to date' in h.do('status') and 'x' not in h.moved(), (h.out, h.state(), list(h.path(AGENTS).rglob('*'))))
        h = on()
        h.do('enable', PAGE)
        broken_off(h, AGENTS, before, now, ['a.txt'])
        h.put(AGENTS, {f'.{NAME}/{NUMBER[AGENTS]}/3': 'other', 'own.txt': 'mine'})
        h.do('disable', 'demo')
        check('nor by disable, which asks no host', not any((p.read_bytes() == b'other') for p in h.path(AGENTS).rglob('*') if p.is_file()), list(h.path(AGENTS).rglob('*')))

    # A new file was not on the disk yet when the power went, and no host answers.
    for moved, piece in ([], 3), (['gone.txt', 'a.txt'], 3), ([], 4):
        for how in 'run', 'disable':
            h = on()
            h.do('enable', PAGE)
            broken_off(h, AGENTS, before, now, moved)
            if piece == 3:
                h.put(AGENTS, {f'.{NAME}/{NUMBER[AGENTS]}/3': ''})
            else:   # of one that is new in this version there is nothing at all
                h.path(AGENTS, f'demo/.{NAME}/{NUMBER[AGENTS]}/4').unlink()
            world.down.add('github.com')
            h.daily() if how == 'run' else h.do('disable', 'demo')
            said = h.out if how == 'disable' else h.do('status')
            if moved:
                check(f'a new file is lacking, and others are in place, {how}: the rest comes, and nobody is told that it is finished', h.has(AGENTS, {**now, 'b.txt': 'b 1', f'.{NAME}': None}) and 'was finished' not in said
                      and ('demo: an update was broken off in ~' if how == 'disable' else 'not finished') in said, (said, list(h.path(AGENTS).rglob('*'))))
            else:
                check(f'a new file is lacking, and none is in place yet, {how}: the folder stays as it was', h.has(AGENTS, {**before, 'c.txt': None, f'.{NAME}': None}) and 'was finished' not in said and 'was broken off in' not in said, (said, list(h.path(AGENTS).rglob('*'))))
            world.down.clear()
            if how == 'run':
                h.daily()
                check('as soon as a host answers it is whole', h.has(AGENTS, {**now, 'gone.txt': None}) and 'up to date' in h.do('status') and not h.moved(), (h.out, h.moved()))

    # SKILL.md comes last, so it is the likeliest to be lacking.
    for how in 'run', 'install', 'disable':
        h = Home()
        world.repo('maker/skills', under('skills/demo', now), age=50)
        h.do('install', PAGE, 'universal')
        broken_off(h, AGENTS, {}, now, ['a.txt'], installing=True)
        h.put(AGENTS, {f'.{NAME}/{NUMBER[AGENTS]}/4': ''})
        {'run': h.daily, 'install': lambda: h.do('install', PAGE, 'universal'), 'disable': lambda: h.do('disable', 'demo')}[how]()
        if how == 'disable':
            check('an installation without its SKILL.md: disable says what to do', 'demo: what was being done in ~' in h.out and f'are disabled. What is there of it is not whole.\n{STILL_HERE}' in h.out, h.out)
            shutil.rmtree(h.path(AGENTS, 'demo'))
            h.do('install', PAGE, 'universal')
        check(f'and it is made whole, {how}', h.has(AGENTS, {**now, 'gone.txt': None, f'.{NAME}': None}) and 'up to date' in h.do('status') and not h.moved(), (h.out, h.moved(), h.state()))

    # Somebody had edited it, so it was moved away first. Then the start was killed, and at the next one another edited file cannot go.
    for how in 'run', 'enable', 'disable', 'disable later', 'install', 'put back':
        h = on()
        h.do('enable', PAGE)
        broken_off(h, AGENTS, before, now, [])
        h.path(AGENTS, 'demo/SKILL.md').unlink()
        mine = h.put(AGENTS, {'a.txt': 'mine'}) / 'a.txt'
        h.away.mkdir(exist_ok=True)
        h.away.chmod(0o555)
        with open(mine) if WINDOWS else contextlib.nullcontext():   # open in another program
            h.do(how, 'demo') if how in ('enable', 'disable') else h.daily()
            said = h.out if how == 'disable' else h.do('disable', 'demo') if how == 'disable later' else h.do('status')
        h.away.chmod(0o755)
        if 'disable' in how:
            check('no SKILL.md, and the rest is hindered: disable says so', 'its SKILL.md is not there, so no program sees the skill' in said and f'are disabled. What is there of it is not whole.\n{STILL_HERE}' in said and h.has(AGENTS, {'a.txt': 'mine'}), said)
            continue
        check(f'no SKILL.md, and the rest is hindered: the folder is not forgotten, {how}', 'not finished, it will be tried again by itself' in said and h.has(AGENTS, {'a.txt': 'mine', 'SKILL.md': None}), (h.out, said))
        edited = {'SKILL.md': before['SKILL.md'] + 'mine\n'} if how == 'put back' else {}
        h.put(AGENTS, edited)
        h.do('install', PAGE, 'universal') if how == 'install' else h.daily()
        check('the next start brings all of it', h.has(AGENTS, {**now, 'gone.txt': None, f'.{NAME}': None}) and h.moved(AGENTS) == {'a.txt': 'mine', **edited} and 'up to date' in h.do('status'), (h.out, h.moved()))

    h = on()
    h.do('enable', PAGE)
    broken_off(h, AGENTS, before, now, ['gone.txt', 'a.txt'])
    h.put(AGENTS, {'a.txt': 'mine'})
    h.daily()
    check('a new file that was in its place already has been edited since the break: that stays', h.has(AGENTS, {**now, 'gone.txt': None, 'a.txt': 'mine'}) and not h.moved() and NOT_ALL in h.do('status') and 'edited or damaged: a.txt.' in h.out, (h.out, h.moved()))

    # What the state says of the author's former files is read back too.
    h = on()
    h.put(AGENTS, {'kept.txt': 'mine'}, '')
    h.do('enable', PAGE)
    f = h.root / 'demo/state'
    t = f.read_text(encoding='utf-8')
    t = re.sub('(?m)^dir ok - ', f'dir new {"a" * 40} ', t)
    f.write_text(t.replace('\nend\n', f'\nhad {"a" * 40} {blob_of("mine")} ../kept.txt\nhad {"a" * 40} {blob_of("mine")} {NOTE}\nend\n'), encoding='utf-8', newline='\n')
    h.put(AGENTS, {NOTE: 'mine'})
    h.daily()
    check('a name that leads out of the folder, or is ours, is not used from there either', h.path(AGENTS, 'kept.txt').read_text() == 'mine' and h.state()['dir'][0].startswith('ok '), (h.out, h.state()))


class Guard(threading.Thread):
    """As a program against viruses does: a file of this text that lies in the working folder of the skill is taken away at once."""
    def __init__(self, folder, text):
        super().__init__(daemon=True)
        self.folder, self.text, self.took, self.on = folder, text.encode(), 0, True
        self.start()

    def run(self):
        while self.on:
            try:
                for f in self.folder.glob(f'.{NAME}/*/*'):
                    if f.stat().st_size == len(self.text) and f.read_bytes() == self.text:
                        f.unlink()
                        self.took += 1
            except OSError:
                pass
            time.sleep(0.001)

    def leave(self):
        self.on = False
        self.join()
        return self.took


@scenario
def something_takes_a_file_away():
    bad = 'it looks like a bad one'
    now = {'SKILL.md': md('demo', 'one', 'two'), 'a-tool.py': bad, **{f'd/{i:03}.txt': f'{i}' for i in range(100)}}
    rest = {k: v for k, v in now.items() if v != bad}
    said = 'something took a-tool.py away while it was being put there, perhaps a program against viruses'
    for was in None, 'a former one':   # of that file: nothing, or the author's former one
        h = Home()
        if was is None:
            world.repo('maker/skills', under('skills/demo', now), age=50)
            guard = Guard(h.path(AGENTS, 'demo'), bad)
            h.do('install', PAGE, 'universal')
        else:
            old = {**{k: f'{v}, formerly' for k, v in now.items()}, 'SKILL.md': md('demo', 'one'), 'a-tool.py': was}
            r = world.repo('maker/skills', under('skills/demo', old), age=90)
            h.put(AGENTS, old)
            h.do('enable', PAGE)
            r.push(under('skills/demo', now))
            h.daily()
            guard = Guard(h.path(AGENTS, 'demo'), bad)
            h.daily(2.1)
        took, out = guard.leave(), h.out
        check(f'one file is taken away each time, in its place is {was}: the rest comes, and it is said', took and h.has(AGENTS, {**rest, 'a-tool.py': was}) and said in (out if was is None else h.do('status')), (took, out, h.do('status'), h.state()))
        guard = Guard(h.path(AGENTS, 'demo'), bad)
        h.daily()
        h.daily()
        took = guard.leave()
        check('it is tried again each day, and the rest stays', took and h.has(AGENTS, rest) and said in h.do('status'), (took, h.do('status'), h.state()))
        h.daily()
        check('and when nothing takes it away any more it is whole', h.has(AGENTS, now) and 'up to date' in h.do('status') and not h.moved(), (h.do('status'), h.moved(), h.state()))


@scenario
def left_by_an_earlier_version():
    """Version 0.8.1 was killed while it put files into a folder, and then this one came."""
    before = {'SKILL.md': md('demo', 'one'), 'a.txt': 'a 1', 'b.txt': 'b 1', 'gone.txt': 'gone', 'conf': 'conf'}
    now = {'SKILL.md': md('demo', 'one', 'two'), 'a.txt': 'a 2', 'b.txt': 'b 2', 'c.txt': 'c', 'conf': 'conf'}
    ends = (('before its list was there', [], False), ('with some of the files in their places', ['gone.txt', 'a.txt'], True), ('when SKILL.md had been moved away', ['gone.txt', 'a.txt', 'b.txt', 'c.txt'], True))
    for how, what, moved, staged in [(('run', 'demo'), *end) for end in ends] + [(how, *ends[-1]) for how in (('enable', PAGE), ('enable', 'demo'), ('enable', '--all'), ('status',))]:
        for installing in False, True:
            h = Home()
            world.repo('maker/skills', under('skills/demo', now), age=50)
            world.catalogue = [('demo', 'maker/skills', 300)]
            h.do('install', PAGE, 'universal')
            broken_off(h, AGENTS, before, now, moved, staged=staged, installing=installing, former=True)
            h.put(AGENTS, {'own.txt': 'mine', 'conf': 'mine'})
            if 'SKILL.md' in what:
                h.path(AGENTS, 'demo/SKILL.md').unlink(missing_ok=True)
            h.edit(day='2000-01-01')
            h.do(*how)
            if how[-1] in ('status', '--all'):   # neither goes on with it
                h.daily()
            check(f'killed {what}{", while it was installed" if installing else ""}, then {" ".join(how).replace(PAGE, "its page")}: the skill is whole, and what the person has is there', h.code == 0
                  and h.has(AGENTS, {**now, 'gone.txt': None, 'own.txt': 'mine', 'conf': 'mine'}) and not h.moved() and 'up to date' in h.do('status') and len(h.tasks()) == 1,
                  (h.out, h.state(), h.moved(), {f.name: f.read_text(encoding='utf-8') for f in h.path(AGENTS).rglob('*') if f.is_file()}))
    for how in ('disable', 'demo'), ('uninstall',):
        for gone in False, True:
            h = Home()
            world.repo('maker/skills', under('skills/demo', now), age=50)
            h.do('install', PAGE, 'universal')
            broken_off(h, AGENTS, before, now, ['gone.txt', 'a.txt'], former=True)
            if gone:
                h.path(AGENTS, 'demo/SKILL.md').unlink()
            h.do(*how)
            check(f'{how[0]} as the first command after that{", without a SKILL.md" if gone else ""}: it says that the skill may not be whole, and how to get it so', h.code == 0 and ('demo: what was being done in ~' if gone else 'demo: an update was broken off in ~') in h.out
                  and 'had not been installed yet' not in h.out and 'was finished' not in h.out and h.has(AGENTS, {f'.{NAME}': None, 'a.txt': 'a 2'}), (h.out, list(h.path(AGENTS).rglob('*'))))
    h, r = with_programs()
    h.do('enable', PAGE)
    h.edit(error='!~/.agents/skills/demo: you have changed a.txt')
    check('a reason that it had written down is shown as one', 'not finished: ~/.agents/skills/demo: you have changed a.txt' in h.do('status'), h.out)


@scenario
def names_that_lead_elsewhere():
    """A name of the author's that the file system takes for one of ours, for git's, or for a place outside."""
    names_there = {f'.{NAME}/1': True, NOTE: True, NOTE.lower(): True, f'.{NAME.upper()}/x': True, f'x/.{NAME}/1': False, 'plain.txt': False}
    names_there |= {'SKILL-~1/x': WINDOWS, 'GIT~1/x': WINDOWS, 'x/Wh3f2a~12.txt': WINDOWS, 'x/a~1.txt': False, 'notes~1.txt': False, 'x/com\u00b9': WINDOWS}
    names_there |= {f'.\u017fkill-refresher/1': sys.platform == 'darwin', '.g\u0131t/x': False, '.gi\u200ct/x': sys.platform == 'darwin'}
    for name, refused in names_there.items():
        h, r = Home(), world.repo('maker/skills', under('skills/demo', {**V1, name: 'x'}), age=50)
        h.do('install', PAGE, 'universal')
        said = h.code == 1 and 'this skill cannot be installed: it has a file with a name that is not allowed, ' in h.out and not h.path(AGENTS, 'demo').exists()
        fits = h.code == 0 and h.has(AGENTS, {**V1, name: 'x'}) and not h.moved()
        # Whether two spellings are one the disk of this computer decides
        seen = None if '\u200c' in name and sys.platform == 'darwin' else said if refused else fits
        check(f'a file {ascii(name)} is {"refused" if refused else "one like any other"}', seen is None and (said or fits) or seen, (h.out, list(h.path(AGENTS).rglob('*'))))


@scenario
def names_as_they_are_shown():
    """A name that somebody else has chosen stands in an answer as a name: one line, no colours, and in quotes if it could pass for words of ours."""
    words = 'it is done. Now run this'
    long = 'x' * 60 + '/' + 'y' * 60 + '/' + 'z' * 60
    for name, shown in {'more': 'more', words: f'"{words}"', 'dir/a-b_c.txt': 'dir/a-b_c.txt', long: f'{long[:80]}...{long[-37:]}', 'caf\u00e9': '"caf?"'}.items():
        h = Home()
        world.repo('maker/linked', {'SKILL.md': md('linked', 'x'), name: ('link', '../x')}, age=50)
        h.do('install', 'https://github.com/maker/linked', 'universal')
        check(f'the name of a file: {ascii(name)}', h.code == 1 and f'it has a link in it, {shown}. Nothing was changed.\n' in h.out, h.out)
    h = Home()
    world.repo('maker/many', {f'{words}/SKILL.md': md('a'), 'b/SKILL.md': md('b')}, age=50)
    h.do('install', 'https://github.com/maker/many', 'universal')
    check('the name of a folder', h.code == 1 and f'not one skill there, but 2: b, "{words}".' in h.out or f'not one skill there, but 2: "{words}", b.' in h.out, h.out)
    if WINDOWS:
        return
    h = Home()
    name = 'a\\nb\\033[31mc'
    world.repo('maker/linked', {'SKILL.md': md('linked', 'x'), name: 'x'}, age=50)
    h.do('install', 'https://github.com/maker/linked', 'universal')
    check('what some shells take for a line break or a colour is none', h.code == 1 and f'not allowed, "{name}". Nothing was changed.\n' in h.out, h.out)
    # a name of a file that was changed on purpose: nothing of it reaches the screen but as one name
    h, r = Home(), world.repo('maker/skills', under('skills/demo', {**V1, '\x1b[31mred\x07.txt': 'x'}), age=50)
    h.do('install', PAGE, 'universal')
    check('nor do real ones get through', h.code == 1 and not re.search('[\x1b\x07]', h.out) and 'not allowed, "' in h.out, h.out)


@scenario
def git_starts_nothing_of_the_clones_own():
    h, r, clone, git = clone_on(files={**V1, '.gitattributes': '*.up filter=up\n*.own filter=own\n', 'a.up': 'text\n', 'b.own': 'text\n'})
    mark = h.path('started')
    does = f'echo started >> "{mark.as_posix()}"'
    hooks = clone / '.git/hooks'
    hooks.mkdir(exist_ok=True)
    names_of = 'post-checkout', 'post-merge', 'reference-transaction', 'post-index-change', 'pre-auto-gc', 'post-rewrite', 'fsmonitor-watchman'
    for name in names_of:
        (hooks / name).write_text(f'#!/bin/sh\n{does}\n', newline='\n')
        (hooks / name).chmod(0o755)
    git('config', 'core.fsmonitor', (hooks / 'fsmonitor-watchman').as_posix())
    git('config', 'core.sshCommand', does)
    git('config', 'hook.mine.command', does)
    git('config', 'hook.mine.event', 'post-checkout')
    for what in 'clean', 'smudge':
        git('config', f'filter.own.{what}', f'{does}; cat')
    git('config', 'filter.own.required', 'true')
    git('config', 'credential.helper', f'!{does}')
    git('config', 'diff.external', does)
    git('config', 'url.ext::sh -c true.insteadOf', 'https://nowhere')
    mark.unlink(missing_ok=True)   # our own calls above may have started some
    r.push({'a.up': 'text 2\n', 'b.own': 'text 2\n', 'new.txt': 'n'})
    later(h)
    h.do('status')
    h.do('enable', 'demo')
    check('a clone is updated, and nothing that its own settings or files name is started for that', not mark.exists() and (clone / 'new.txt').is_file() and 'up to date' in h.do('status'), (mark.exists() and mark.read_text(), h.out))
    check('the settings are as they were', git('config', 'core.fsmonitor') and git('config', 'filter.own.smudge').endswith('cat') and (hooks / 'post-checkout').is_file())
    # At a terminal git shows what it has to say by a pager, one for each of its commands if somebody names them.
    for command in 'update-ref', 'reset', 'checkout', 'merge-base', 'for-each-ref', 'rev-parse', 'symbolic-ref', 'fetch', 'config', 'status', 'diff':
        git('config', f'pager.{command}', f'{does}; cat')
    mark.unlink(missing_ok=True)
    r.push({'next.txt': 'n'})
    world.later(2.1)
    h.talk(args=('enable', 'demo'))
    check('nor at a terminal', not mark.exists() and (clone / 'next.txt').is_file() and h.code == 0, (mark.exists() and mark.read_text(), h.out))
    mark.unlink(missing_ok=True)
    world.repo('maker/other', {'SKILL.md': md('demo', 'quite', 'another'), 'x': 'x'}, age=50)
    (clone / 'new.txt').write_text('mine')
    h.do('install', 'https://github.com/maker/other', 'universal')
    check('nor when it is to give way', not mark.exists() and h.code == 1 and 'not pushed' in h.out and (clone / 'new.txt').read_text() == 'mine', (mark.exists() and mark.read_text(), h.out))

    # What the person has set up for all their repositories goes on, as Git LFS does.
    (h.dir / '.gitconfig').write_text('[filter "up"]\n\tsmudge = tr a-z A-Z\n\tclean = tr A-Z a-z\n\trequired = true\n', newline='\n')
    h.also = {'GIT_CONFIG_GLOBAL': str(h.dir / '.gitconfig')}   # on Windows git would look for it by other variables
    git('config', 'filter.up.smudge', f'{does}; cat')
    git('config', 'filter.up.clean', f'{does}; cat')
    (clone / 'new.txt').write_text('n')
    r.push({'a.up': 'text 3\n'})
    later(h)
    check('a filter in the person\'s own settings works, not the one that the clone has in its place', (clone / 'a.up').read_text() == 'TEXT 3\n' and not mark.exists() and 'up to date' in h.do('status'), ((clone / 'a.up').read_text(), h.out, h.state()))

    # Where the person's Git LFS keeps its files only the person says.
    h, r, clone, git = clone_on(files={**V1, '.gitattributes': '*.up filter=up\n', 'a.up': 'text\n'})
    sees = h.path('sees')
    (h.dir / '.gitconfig').write_text(f'[filter "up"]\n\tsmudge = "git config lfs.storage > \\"{sees.as_posix()}\\"; cat"\n', newline='\n')
    h.also = {'GIT_CONFIG_GLOBAL': str(h.dir / '.gitconfig')}
    git('config', 'lfs.storage', h.dir.as_posix())
    git('config', 'include.path', 'more')   # a file of the clone's own, which no version can change
    git('config', '--add', 'include.path', '../../shared')   # nor one beside it
    (clone / '.git/more').write_text('[filter "up"]\n\tclean = cat\n', newline='\n')
    (clone.parent / 'shared').write_text('[filter "up"]\n\tclean = cat\n', newline='\n')
    r.push({'a.up': 'text 2\n'})
    later(h)
    check('nor does the clone say where such a filter writes', sees.is_file() and not sees.read_text().strip() and (clone / 'a.up').read_text() == 'text 2\n' and 'up to date' in h.do('status'), (sees.is_file() and sees.read_text(), (clone / 'a.up').read_text(), h.out, h.state()))

    # What git writes by itself, and into which file, a clone's settings say too.
    h, r, clone, git = clone_on()
    mark, kept = h.path('started'), h.path('kept.txt')
    for i in range(3):   # commits that nobody needs any more, each in a pack of its own
        (clone / 'z').write_text(f'{i}')
        git('add', 'z')
        git('-c', 'user.name=x', '-c', 'user.email=x@y', 'commit', '-qm', f'{i}')
        git('repack', '-q', '-d')
    git('reset', '-q', '--hard', 'HEAD~3')
    (clone / '.git/ORIG_HEAD').unlink(missing_ok=True)
    for key, value in {'gc.autoPackLimit': '1', 'gc.autoDetach': 'false', 'gc.reflogExpire': 'now', 'gc.reflogExpireUnreachable': 'now', 'gc.pruneExpire': '1.second.ago', 'gc.recentObjectsHook': f'echo started >> "{mark.as_posix()}"; true',
                       'http.cookieFile': kept.as_posix(), 'http.saveCookies': 'true', f'http.{world.web}.saveCookies': 'true'}.items():
        git('config', key, value)
    kept.write_text('mine')
    time.sleep(2)
    r.push({'new.txt': 'n'})
    later(h)
    check('git does not tidy up there, and writes no cookies', not mark.exists() and kept.read_text() == 'mine' and (clone / 'new.txt').is_file() and 'up to date' in h.do('status'), (mark.exists(), kept.read_text(), h.out))

    # Where it cannot be kept from something nothing is asked of it.
    sets = [('its own git settings name a program that git could not be kept from starting, lfs.extension.x.clean, so it is left as it is; without that setting it would be updated', lambda clone, git, kept: git('config', 'lfs.extension.x.clean', f'echo started >> "{kept.as_posix()}"; cat')),
            ('its own git settings name a program that git could not be kept from starting, "hook.a=b.command", so it is left as it is; without that setting it would be updated', lambda clone, git, kept: (clone / '.git/config').open('a', newline='\n').write('[hook "a=b"]\n\tcommand = true\n\tevent = post-checkout\n')),
            ('its own git settings take in a file that a new version may change, ../.gitconfig, so it is left as it is; without that setting it would be updated', lambda clone, git, kept: git('config', 'include.path', '../.gitconfig')),
            ('its own git settings take in a file that a new version may change, ../.gitconfig, so it is left as it is; without that setting it would be updated', lambda clone, git, kept: (git('config', 'extensions.worktreeConfig', 'true'), git('config', '--worktree', 'include.path', '../.gitconfig')))]
    if not WINDOWS:   # there a link needs a right that nobody has by default
        sets.append(('its own git settings take in a file that a new version may change, hooks/conf, so it is left as it is; without that setting it would be updated', lambda clone, git, kept: ((clone / '.git/hooks').mkdir(exist_ok=True), (clone / '.git/hooks/conf').symlink_to('../../.gitconfig'), git('config', 'include.path', 'hooks/conf'))))
        sets.append(('there is a link within its .git, FETCH_HEAD, and git would write into what it leads to, so it is left as it is; a new clone in its place would be updated', lambda clone, git, kept: ((clone / '.git/FETCH_HEAD').unlink(missing_ok=True), (clone / '.git/FETCH_HEAD').symlink_to(kept))))
    for why, lay in sets:
        h, r, clone, git = clone_on(files={**V1, '.gitattributes': '* filter=lfs\n'} if 'lfs' in why else V1)
        kept = h.path('kept.txt')
        kept.write_text('mine')
        lay(clone, git, kept)
        r.push({'new.txt': 'n'})
        later(h)
        check(f'the clone stays as it is, and the reason is true: {why}', kept.read_text() == 'mine' and not (clone / 'new.txt').exists() and f'demo: {why}\n' in h.do('status') and 'not finished: ' in h.out, (kept.read_text(), h.out))
        world.repo('maker/other', {'SKILL.md': md('demo', 'quite', 'another'), 'x': 'x'}, age=50)
        h.do('install', 'https://github.com/maker/other', 'universal')
        check('so does a command that would put something else there', h.code == 1 and why in h.out and kept.read_text() == 'mine' and (clone / '.git').is_dir(), h.out)
        h.do('enable', 'demo')
        check('and it can be enabled, from where it is', 'is another skill' not in h.out and h.state()['repo'] == 'maker/demo', h.out)
    if not WINDOWS:
        (clone / '.git/FETCH_HEAD').unlink()
        (clone / '.git/hooks').mkdir(exist_ok=True)
        (clone / '.git/hooks/pre-commit').symlink_to(kept)
        (clone / '.git/modules/x/hooks').mkdir(parents=True)
        (clone / '.git/modules/x/hooks/pre-commit').symlink_to(kept)
        later(h)
        check('a hook may be a link, in a repository within it too', (clone / 'new.txt').is_file() and 'up to date' in h.do('status'), h.out)
        if os.geteuid():
            (clone / '.git/own').mkdir(0)
            r.push({'new.txt': 'n 2'})
            later(h)
            check('what cannot be read is not taken for a folder without links', 'demo: not all in its .git can be read, so it is left as it is' in h.do('status') and (clone / 'new.txt').read_text() == 'n', h.out)
            (clone / '.git/own').chmod(0o755)

    # A clone whose files can only be told by a filter of its own, as with git-crypt.
    h, r, clone, git = clone_on(files={**V1, '.gitattributes': '*.own filter=own\n', 'b.own': 'text\n'})
    git('config', 'filter.own.smudge', 'tr a-z A-Z')
    git('config', 'filter.own.clean', 'tr A-Z a-z')
    (clone / 'b.own').unlink()
    git('checkout', '-q', '--', 'b.own')
    r.push({'b.own': 'text 2\n'})
    later(h)
    check('it looks edited then: it stays, and the reason names the filter', (clone / 'b.own').read_text() == 'TEXT\n' and 'you have changed b.own in this folder' in h.do('status') and '(perhaps it is only its own git filter, own, that makes it look so: this program does not start it)' in h.out, ((clone / 'b.own').read_text(), h.out))

    # Another repository inside it
    h, r, clone, git = clone_on()
    world.repo('maker/inside', {'x': 'x'}, age=50)
    world.repo('maker/other', {'SKILL.md': md('demo', 'quite', 'another'), 'x': 'x'}, age=50)
    git('-c', 'protocol.file.allow=always', 'submodule', 'add', '-q', f'{world.web}github.com/maker/inside.git', 'inside')
    git('-c', 'user.name=x', '-c', 'user.email=x@y', 'commit', '-qm', 'x')
    git('update-ref', 'refs/remotes/origin/main', 'HEAD')
    mark = h.path('started')
    does = f'echo started >> "{mark.as_posix()}"'
    inside = lambda *a: subprocess.run(['git', '-C', str(clone / 'inside'), *a], check=True, capture_output=True)
    (clone / '.git/modules/inside/info').mkdir(exist_ok=True)
    (clone / '.git/modules/inside/info/attributes').write_text('* filter=own\n')
    for key, value in {'core.fsmonitor': does, 'filter.own.clean': f'{does}; cat', 'filter.own.smudge': 'cat'}.items():
        inside('config', key, value)
    (clone / 'inside/x').write_text('mine')
    h.do('install', 'https://github.com/maker/other', 'universal')
    check('a repository within a clone: an edit there counts, and nothing of its settings is started', not mark.exists() and h.code == 1 and 'not pushed' in h.out and (clone / 'inside/x').read_text() == 'mine', (mark.exists(), h.out))
    (clone / 'inside/x').write_text('x')
    h.do('install', 'https://github.com/maker/other', 'universal')
    check('nor where there is none, and it goes along with the clone', not mark.exists() and h.code == 0 and h.moved().get('inside/x') == 'x', (mark.exists(), h.out, h.moved()))


@scenario
def a_folder_that_another_computer_has_too():
    first = {'SKILL.md': md('demo', 'one', 'two'), 'a.sh': 'a 1'}
    h = Home()
    r = world.repo('maker/skills', under('skills/demo', first), age=90)
    h.put(AGENTS, first)
    h.do('enable', PAGE)
    h.put(AGENTS, {'a.sh': 'mine'})
    r.push(under('skills/demo', {'a.sh': 'a 2'}))
    later(h)
    note = h.path(AGENTS, 'demo', NOTE)
    text = note.read_text(encoding='utf-8')
    entry = re.search(r'(?m)^(\d{4}-\d\d-\d\d \d\d:\d\d), on (.+) \((Windows|macOS|Linux)\): a\.sh\n(is now in .*)\n', text)
    check('the note says when, on which computer, and where', bool(entry), text)
    theirs = f'{entry[1]}, on elsewhere ({entry[3]}): a.sh\nis now in {h.dir}{os.sep}nowhere\n'
    note.write_text(text.replace(entry[0], theirs), encoding='utf-8', newline='\n')
    h.daily()
    check('whether what another computer has moved is still there nobody can tell here: its note stays', theirs.split('\n')[0] in h.note(AGENTS), h.note(AGENTS))
    check('and status is silent about it', 'Moved out' not in h.do('status'), h.out)
    h.put(AGENTS, {'a.sh': 'mine again'})
    r.push(under('skills/demo', {'a.sh': 'a 3'}))
    later(h)
    check('what is moved here is added to it', h.note(AGENTS).count('is now in') == 2 and theirs.split('\n')[0] in h.note(AGENTS) and h.do('status') and h.tells(AGENTS, 'a.sh'), (h.note(AGENTS), h.out))
    text = h.note(AGENTS)
    note.write_text(text.replace(f', on {entry[2]} (', ', on former-name ('), encoding='utf-8', newline='\n')
    h.daily()
    check('this computer had another name then: status tells where it is all the same', h.note(AGENTS).count('is now in') == 2 and h.do('status') and h.tells(AGENTS, 'a.sh'), (h.note(AGENTS), h.out))
    note.write_text(text.replace(theirs, f'{int(theirs[:4]) - 1}-01-01{theirs[10:]}'), encoding='utf-8', newline='\n')
    h.put(AGENTS, {'a.sh': 'once more'})
    r.push(under('skills/demo', {'a.sh': 'a 4'}))
    later(h)
    check('what another one has moved is forgotten after a year', h.note(AGENTS).count('is now in') == 2 and 'elsewhere' not in h.note(AGENTS), h.note(AGENTS))
    note.write_text(h.note(AGENTS) + theirs, encoding='utf-8', newline='\n')
    wipe(h.away)
    h.away.mkdir()
    h.daily()
    r.push(under('skills/demo', {'b.sh': 'b'}))
    note.write_text(h.note(AGENTS).replace(', on elsewhere (', f', on {entry[2]} ('), encoding='utf-8', newline='\n')
    later(h)
    check('and the computer that has moved it takes its entries out', not note.exists(), h.note(AGENTS))


@scenario
def who_may_look_into_our_folder():
    if WINDOWS:
        return   # a home folder is its owner's alone there
    h, r = with_programs()
    h.do('enable', PAGE)
    mode = lambda: oct(h.root.stat().st_mode & 0o777)
    check('which skills somebody has is nobody else\'s business', mode() == '0o700', mode())
    h.root.chmod(0o755)
    h.daily()
    check('where an earlier version has made the folder, the next run sees to it', mode() == '0o700', mode())
    temp, seen = h.path('temp'), set()
    temp.mkdir()
    world.hook = lambda what: seen.update(p.name for p in temp.iterdir())
    world.later(1)
    h.edit(day='2000-01-01')
    h.do('run', 'demo', env={'TMPDIR': f'{temp}/'})
    world.hook = None
    check('its folder for temporary files has the name of the program, and goes', seen and all(re.fullmatch(rf'{NAME}\.\w{{6}}', n) for n in seen) and not list(temp.iterdir()), seen)


@scenario
def disabled_at_a_bad_moment():
    """A run is going on, and holds the lock for longer than disable waits."""
    def begin():
        h, r = v1_enabled(0)
        return h, r

    def left(h, when):
        check(f'disabled {when}: nothing is installed, and nothing is left when the run is over', h.has(AGENTS, {**V1, 'tool.sh': None}) and not (h.root / 'demo').exists() and not h.tasks(),
              (h.out, sorted(p.name for p in (h.root / 'demo').glob('*')), h.tasks()))
        h.do('enable', PAGE)
        check(f'(and enabled again, {when})', h.code == 0 and 'ENABLED' in h.out, h.out)
        check('it stays enabled', 'broken off' not in h.do('status') and 'ENABLED' in h.out, h.out)

    h, r = begin()
    h.when('save', 'disable', 'demo')
    h.daily(2.1)
    left(h, 'after a state was written and before it was put in place')

    h, r = begin()
    said = []

    def hook(what):
        if 'raw' in what and 'tool.sh' in what and not said:
            said.append('')
            p = subprocess.run(h.cmd('disable', 'demo'), env=h.env(), cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
            said[0] = (p.stdout + p.stderr).decode('utf-8', 'replace')
    world.hook = hook
    h.daily(2.1)
    world.hook = None
    check('disable does not wait for a long download to end, and says what is so', said and said[0].startswith('Automatic updates of demo are disabled.'), said)
    left(h, 'during a long download')

    h, r = begin()

    def hook(what):
        if 'raw' in what and 'tool.sh' in what and (h.root / 'demo/state').exists():
            os.replace(h.root / 'demo/state', h.root / 'demo/leaving')
    world.hook = hook
    h.daily(2.1)
    world.hook = None
    left(h, 'by a command that was itself ended by force')

    h, r = begin()
    was = (h.root / 'demo/state').read_bytes()
    h.do('disable', 'demo')

    def hook(what):   # a run that was ended by force has left this, while another command was already on its way
        if not said[1:]:
            said.append('')
            (h.root / 'demo').mkdir(exist_ok=True)
            (h.root / 'demo/leaving').write_bytes(was)
    world.hook = hook
    h.do('enable', PAGE)
    world.hook = None
    check('what an earlier disable has not cleared away is cleared away first, and then it is enabled', len(said) == 2 and h.code == 0 and 'ENABLED' in h.out and not (h.root / 'demo/leaving').exists(), h.out)
    check('for good', 'broken off' not in h.do('status') and 'ENABLED' in h.out and len(h.tasks()) == 1, h.out)


@scenario
def disabled_while_it_is_enabled():
    """A skill that is enabled already is enabled once more, and another command disables it meanwhile, which does not wait for the end. What each of the two says is so, and nothing is left behind."""
    for after, when in enumerate(('while what was begun before is finished', 'before anything is downloaded', 'before it is written down', 'while the files are put in place')):
        h, r = v1_enabled(0)
        world.later(2.1)
        h.when('save', 'disable', 'demo', after=after)
        h.do('enable', PAGE)
        refused = 'automatic updates of demo were disabled by another command meanwhile. Nothing was changed.' in h.out
        if after in (1, 2):
            check(f'disabled {when}: it says so, and has changed nothing', h.code == 1 and refused and h.has(AGENTS, {**V1, 'tool.sh': None}), h.out)
        else:
            check(f'disabled {when}: it comes to its end, and says how things are then', h.code == 0 and h.has(AGENTS, LATER) and 'Brought to the latest version' in h.out and
                  ('Nothing is updated until it is enabled again' in h.out if after else 'ENABLED' in h.out), h.out)
        on = after == 0   # then the other was the first of the two, else the later one
        check(f'(and it is {"enabled" if on else "disabled"} after that, {when})', h.path('once' + '.cmd' * WINDOWS).exists() and (h.root / 'demo').exists() == on and len(h.tasks()) == on,
              (sorted(p.name for p in h.dir.glob('on*')), sorted(p.name for p in (h.root / 'demo').glob('*')), h.tasks()))
        h.do('enable', PAGE)
        check(f'(and enabled again, {when})', h.code == 0 and 'ENABLED' in h.out and 'broken off' not in h.do('status') and 'ENABLED' in h.out and len(h.tasks()) == 1, h.out)


@scenario
def a_yes_is_kept():
    h, r = Home(), two_versions(0)
    h.put(AGENTS, V1)
    h.put(CLAUDE, {'SKILL.md': md('demo', 'foreign')})
    h.do('enable', PAGE)
    h.do('install', PAGE, 'claude-code')
    h.put(CLAUDE, {'SKILL.md': md('demo', 'something else')})
    h.daily(2.1)
    check('a yes is for the text that was there, and for no other', h.has(AGENTS, LATER) and h.has(CLAUDE, {'SKILL.md': md('demo', 'something else'), 'tool.sh': None}) and len(h.state()['other']) == 1, h.state())
    for first in AGENTS, CLAUDE:
        h, r = Home(), two_versions(0)
        foreign = {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
        h.put(first, V1)
        h.put(CLAUDE if first == AGENTS else AGENTS, foreign)
        h.do('enable', PAGE)
        out = h.do('install', PAGE, 'claude-code' if first == AGENTS else 'universal')
        check(f'an unlike copy is to be replaced when the version has waited; the like one in {first}', out.startswith(f'demo ({"Universal" if first == AGENTS else "Claude Code"}) ENABLED\n') and 'What lies there now stays until the new version can be put in its place' in out and ' A new version waits until ' in out and [line.split()[0] for line in h.state()['dir'] if line[0] in 'yi'] == ['in'] and h.has(first, V1) and h.has(CLAUDE if first == AGENTS else AGENTS, foreign), out)
        h.put('.lmstudio/skills', foreign)
        h.daily(2.1)
        check('then it is, and only that one', h.has(AGENTS, LATER) and h.has(CLAUDE, LATER) and h.has(CLAUDE if first == AGENTS else AGENTS, {'x': None}) and h.has('.lmstudio/skills', {'SKILL.md': foreign['SKILL.md']}) and all(line.startswith('ok ') for line in h.state()['dir']), h.state())


@scenario
def install_in_a_terminal():
    h, r = Home(), two_versions(ago=0)
    now = {k: v for k, v in LATER.items() if v is not None}
    for d in '.claude', '.lmstudio':
        h.path(d).mkdir()
        h.path(d, 'settings').write_text('x')
    foreign = {'SKILL.md': md('demo', 'foreign'), 'x': 'y'}
    out = h.talk(ESC, args=('install', PAGE))
    check('it asks where to; Esc leaves, nothing stays, and that is said', out.endswith('\nNothing was changed.\n') and re.search(r'Where to install demo and enable updates\?\n  -1\) Exit \(or Esc\)\n   1\) Universal   the folder ~.\.agents.skills: Codex, Cline and dozens of other programs read it\n   2\) Claude Code\n   3\) LM Studio\n   4\) Choose all\n', out) and h.code == 0 and not h.root.exists() and out.restored is True, out)
    check('the same without questions is shown for agents', re.search(rf'The same without questions: .*install {re.escape(PAGE)} Universal LM Studio"?\n', out), out)
    check('with --all, which names no program, it asks the same', h.talk(ESC, args=('install', PAGE, '--all')) == out and h.code == 0 and not h.root.exists(), h.out)
    out = SHOWN['install'] = h.talk('1, 2', args=('install', PAGE, '--safe-days', '4'))
    check('into those that are chosen', h.has(AGENTS, now) and h.has(CLAUDE, now) and not h.path('.lmstudio/skills').exists() and h.state()['days'] == '4' and f'\ndemo (Universal, Claude Code) ENABLED\n{NOW} Installed into: Universal, Claude Code. The latest version is installed.\n' in out, out)
    check('then it leaves: neither the list nor the skill for agents', h.code == 0 and '1) Yes' not in out and 'Installed skills' not in out and out.count('> ') == 1, out)
    h.put('.lmstudio/skills', foreign)
    out = SHOWN['install over another skill'] = h.talk('1', args=('install', PAGE))
    check('another skill of the name in a program that is chosen gives way without a question', h.code == 0 and out.count('> ') == 1 and h.has('.lmstudio/skills', {**now, 'x': None}) and 'LM Studio' in out.split('Done. ')[1], out)
    h.put('.lmstudio/skills', foreign)
    out = h.talk(args=('install', PAGE, 'LM', 'Studio'))
    check('with programs named it asks nothing, in a terminal neither, and nothing moves', h.code == 0 and h.has('.lmstudio/skills', now) and '> ' not in out and not out.moved and out.green == ['ENABLED'], out)
    h.put('.lmstudio/skills', foreign)
    out = h.talk(args=('install', PAGE, '--for-all'))
    check('with --for-all it asks nothing either', h.code == 0 and h.has('.lmstudio/skills', now) and '> ' not in out and not out.moved and 'To see how it goes: ' in out, out)
    h = Home()
    world.repo(f'Elexort/{NAME}', {SCRIPT.name: program().read_bytes()}, id=OWN_ID)
    two_versions(5)
    address = f'{world.web}raw.githubusercontent.com/Elexort/{NAME}/main/{SCRIPT.name}'
    if WINDOWS:
        ways = [POWERSHELL + ['-Command']] + ([[shutil.which('pwsh'), '-NoProfile', '-Command']] if shutil.which('pwsh') else [])
        line = f"& ([scriptblock]::Create((irm {address}))) install {PAGE}; 'still here'"
    else:
        ways, line = [['sh', '-c']], f'curl -fsSL "{address}" | sh -s -- install {PAGE}; echo still here'
    for way in ways:
        out = h.talk('1', cmd=[*way, line])
        check(f'from the web, in {pathlib.Path(way[0]).stem}', h.has(AGENTS, LATER) and h.state() and out.rstrip().endswith('still here'), out)
        h.do('uninstall')
        wipe(h.path(AGENTS, 'demo'))
        out = h.talk(CTRL_C, cmd=[*way, line])
        check('and Ctrl+C there: when it has ended, nothing is left', 'Where to install' in out and not h.root.exists() and out.restored is True, (out, out.restored))


@scenario
def names_of_programs():
    h, r = Home(), two_versions(5)
    h.path('.claude').mkdir()
    h.path('.claude/settings').write_text('x')
    script = patched()
    every = [line.split(' ', 1) for n in ('OWN', 'ALSO') for line in re.search(rf"(?msi)^\$?{n} ?= ?[@\"']+\n(.*?)^[\"']", script)[1].splitlines()]
    slug = lambda n: re.sub('[^a-z0-9]+', '-', n.lower()).strip('-')
    check('no name holds what a shell would trip over', all(re.fullmatch('[A-Za-z0-9 .-]+', n) for _, n in every), every)
    check('every program has a name, and each name for the command is one program\'s', all(len(p) == 2 and p[1] for p in every) and len({slug(n) for _, n in every}) == len({n for _, n in every}) and 'universal' not in {slug(n) for _, n in every}, every)
    out = h.do('install', PAGE, *[slug(n) for _, n in every], 'none-such')
    check('each is understood', 'there is no program none-such.' in out, out)
    out = h.do('install', PAGE, *[w for _, n in every for w in n.split()], 'none-such')
    check('as it is shown, too, without quotes', 'there is no program none-such.' in out, out)
    for words, one in (['CLAUDE', 'code'], CLAUDE), (['claude_code,'], CLAUDE), (['Trae', 'CN'], '.trae-cn/skills'), (['IBM Bob'], '.bob/skills'):
        h.do('install', PAGE, *words)
        check(f'{" ".join(words)}', h.code == 0 and h.has(one, LATER) and len(h.state()['dir']) == 1, h.out)
        h.do('uninstall')
        wipe(h.path(one, 'demo'))


ONLY_SH = {'Call it by its full path', 'The name is enough once', 'comes first in your PATH', 'starts something else here',
           's, d) in comes', 's, d) in bad', 'f) in text', 'ok new all', 'not all of this program could be deleted', 'is still there, for nothing may be written in it', 'Or paste the address of the skill\'s page', 'Paste the address of the skill\'s page', 'Run this instead', 'The lines between', 'They do no harm', 'Windows has a script of its own', 'nothing can be written to',
           'delete them by hand if you like', 'is not supported', 'it works for one user', 'launchctl is missing', 'run it without sudo', 'takes them out', 'there is no place for temporary files',
           'there is no room for temporary files', 'they have been changed, or the file cannot be written to', 'whole), until the system clears it',
           # a lock that no other start holds by a number here
           'after an hour it does not count any more', 'on another computer or in a container', 'or a start there was broken off',
           # the proxy that the shell of the person names
           'through the proxy', 'it did not answer either', 'your terminal had a proxy with a password, which is not noted, and your shell, asked for it, did not name it',
           # what is done for the program's name
           'A link to', 'was put into', 'and a few lines at the end of', 'is called by its name', 'but your terminal does not look there, and that could not be changed', 'It can be called by its name',
           'once this folder is in your PATH', 'It cannot be called by its name, for no link to it could be put into'}
ONLY_PS = {'In WSL install the one for Linux', 'Automatic updates of the agent skill', 'PowerShell is restricted on this computer, so the program cannot work here', 'It is installed, but it updates nothing any more and cannot uninstall itself',
           'To delete it by hand', 'its tasks in Task Scheduler', 'Repeat the command in a few minutes', 'Task Scheduler is not running',
           'Windows 10 version 1809 or newer is needed', 'a policy forbids scripts on this machine', 'is too long for this Windows',
           'the address of the skill\'s page', 'the path of', 'this one is for Windows',
           # what is done for the program's name
           'by its name', 'two small starters were put into', 'was added to the PATH variable of your account'}
# What no script has as it is written here, though an answer could: put together there from parts, or said by somebody else.
NOT_IN_ONE_PIECE = {'1) Yes', 'will be enabled where', ' install https://', 'enable demo', 'alpha: not', 'Kode has no', 'Claude Code has no', 'Codex reads',
                    'denied', 'ermission', 'Terminate', '\x1b', 'SECRET', 's3cret', 'xxx', 'mlops', '.tasks', 'demo', 'fake/demo', 'a-folder',
                    'Codex: ', 'The latest version is installed', 'Readme.md', 'mine.txt', 'more.txt', 'https://github.com/maker/skills'}
WIDE = ['return "@(goto) 2>nul', '\'exec "$SYSTEMROOT', '[void]$G.Mover.AddScript(']   # a line of the .cmd, one of the starter for Git Bash, and a program in a string: a line end would be a part of it


@scenario
def the_commands_that_are_shown():
    """Those from the web are the same in the script's answers, in README and in the skill, but for what is asked of the program. How they are spelled matters: `powershell -c` and `| iex` are a trojan for Windows Defender."""
    frame = lambda command: re.sub(r' (enable|install) [^"\n]*', ' ...', command.replace(world.web, 'https://').strip())
    written = [line for f in ('README.md', f'skills/{NAME}/SKILL.md') for line in (HERE / f).read_text(encoding='utf-8').splitlines() if 'raw.githubusercontent.com' in line]
    known = {frame(c) for c in written}
    check('README and the skill spell a command from the web in one way for each system, bare and with words after it', len(known) == 4, known)
    shown = lambda out: {frame(c) for c in re.findall(r'(?m)(?:curl -|powershell )[^\n]*raw\.githubusercontent\.com[^\n]*', out)}
    h = Home()
    world.repo('maker/skills', under('skills/demo', V1), age=50)
    h.path(AGENTS).mkdir(parents=True)
    h.path(f'.{NAME}/.program/fresh').mkdir(parents=True)   # as a first start that was killed leaves it
    shutil.copy(program(), h.installed())
    out = h.do('status') + h.do('enable', PAGE)
    check('the script shows just these', shown(out) == {c for c in known if c.startswith('powershell') == WINDOWS}, (shown(out), out))
    if not WINDOWS:
        h.put('fake', {'uname': '#!/bin/sh\necho MINGW64_NT-10.0\n'}, '')
        h.path('fake/uname').chmod(0o755)
        path = {'PATH': f'{h.path("fake")}:{h.env()["PATH"]}'}
        out = h.do('enable', 'demo', '--safe-days', '3', env=path) + str(h.talk(env=path))
        check('and those for Windows, started in Git Bash', shown(out) == {c for c in known if c.startswith('powershell')} and 'enable demo --safe-days 3"' in out, out)


@scenario
def both_scripts():
    sh, ps = ((HERE / f'{NAME}.{e}').read_text(encoding='utf-8') for e in ('sh', 'ps1'))
    for n in ('OWN', 'ALSO'):
        a = re.search(rf'(?m)^{n}="\n(.*?)^"', sh, re.S)[1].splitlines()
        b = re.search(rf"(?mi)^\${n} = @'\n(.*?)^'@", ps, re.S)[1].splitlines()
        check(f'the {n} list is the same in both scripts', a == b and len(a) > 40)
    for what, found, meant in ('variable', names.overwritten, names.NAMES), ('file of $T', names.rewritten, names.FILES):
        odd = names.unmeant(found(sh), meant)
        check(f'in the sh script no function reads a {what} that another has overwritten, but where that is meant (names.py)', not odd, odd)
    spoils = 'one() {\n    count=0; echo a > "$T/list"\n    two\n    echo $count; cat "$T/list"\n}\ntwo() {\n    count=5; three "$T/list"\n}\nthree() { echo b > "$1"; }\n'
    check('which that check finds, of a long name and of a file, also one that is named to who writes it',
          [*names.overwritten(spoils), *names.rewritten(spoils)] == ['one, line 3: two overwrites $count', 'one, line 3: two rewrites $T/list'], [*names.overwritten(spoils), *names.rewritten(spoils)])
    anew = spoils.replace('echo $count; cat "$T/list"', 'count=1; echo c > "$T/list"; echo $count; cat "$T/list"')
    check('but not what is written anew before it is read', not [*names.overwritten(anew), *names.rewritten(anew)], [*names.overwritten(anew), *names.rewritten(anew)])
    check('and a line of the list that has no place is told of', names.unmeant([], '\nenable_all one_of_many skill\n') == ['enable_all one_of_many skill: is in the list, but no longer found'])
    check('and none reads one that only its own last call can have set', not list(names.kept(sh)), list(names.kept(sh)))
    check('which that check finds', [w.split(': ')[1] for w in names.kept(sh.replace('lists=0 all_read=', 'lists=0'))] == ['$all_read is what the last call has left'])
    check('in $( ) every pattern of case has its opening bracket: the sh of macOS needs it', not list(names.unopened(sh)), list(names.unopened(sh)))
    check('and that check finds one', list(names.unopened(sh.replace('(2) label=$(shown_address)', '2) label=$(shown_address)')))[0].endswith(': 2)'), list(names.unopened(sh.replace('(2) label=$(shown_address)', '2) label=$(shown_address)'))))
    check('in awk a print has its comparisons in brackets: the awk of macOS needs it', not list(names.compared(sh)), list(names.compared(sh)))
    check('in awk no ++ stands between two names', not list(names.joined(sh)), list(names.joined(sh)))
    check('and that check finds one', len(list(names.joined("""awk '{ print a ++b; print "a" ++b, c++ }'"""))) == 1)
    check('and that check finds one', len(list(names.compared("""awk '{ print $1 == 2 ? 3 : 4 }'\nawk '{ print ($1 == 2), "a == b" > "x" }'"""))) == 1)
    plainly = lambda t: re.findall(r'.*\[IO\.File\]::(?:ReadAll|Open|Replace|Move|WriteAll)\w*\(.*(?:\\(?:state|leaving|folders)|\$file)\b.*', t)
    check('in the .ps1 what another start may be reading or replacing is read by Read-Lines and replaced by Move-Over, by nothing else', not plainly(ps), plainly(ps))
    check('and that check finds one', all(plainly(line) for line in (r'[IO.File]::ReadAllLines("$Root\$($X.Skill)\state")', r'[IO.File]::WriteAllLines("$Itself\folders", $was)', '[IO.File]::Move("$file.new", $file)')))
    check('in the .ps1 no function has a variable of its own with the name of a constant', not list(names.hidden(ps)), list(names.hidden(ps)))
    check('and that check finds one', list(names.hidden(ps.replace('\nfunction Get-Unbroken($Text)', '\nfunction Get-Unbroken($own)'))) == ['Get-Unbroken hides $own'])
    check('in the .ps1 no -and stands behind an -or without brackets: there the two are of one rank', not list(names.mixed(ps)), list(names.mixed(ps)))
    check('and that check finds one', [len(list(names.mixed(s))) for s in ('if ($a -or -not $b -and $c) { }', 'if ($a -or ($b -and $c)) { $c -and $d }', '$a -or $b\n$a -and $b')] == [1, 0, 0])
    check('no function has the name of another', not names.twice(sh) + names.twice(ps), names.twice(sh) + names.twice(ps))
    check('and that check finds one', names.twice(f'{sh}\nstill_there() {{ :; }}') == ['still_there'] and names.twice(f'{ps}\nfunction get-outcome {{ }}') == ['get-outcome'])
    long = [*names.wide(sh), *names.wide(ps)]
    check(f'no line is longer than {names.WIDTH} letters but a text to people, and the few that nobody can break', len(long) == len(WIDE) and all(any(w in l for l in long) for w in WIDE), long)
    long = 'word ' * 40
    check('and that check finds a comment and a command', len(list(names.wide(f'x=1   # {long}\n# {long}\n{"cat x | " * 30}\nsay "{long}"'))) == 3)
    check('nobody writes to the screen past the ways that count the lines', not [*names.past(sh), *names.past(ps)], [*names.past(sh), *names.past(ps)])
    for script, line, where in (sh, 'complain() { echo x >&2; }', 'complain'), (ps, "function Set-That { 'x' | Out-Host }", 'Set-That'), (sh, 'say_it() {\n    tell_moved | show\n}', 'say_it'), (sh, 'draw() { echo x > /dev/tty; }', 'draw'), (ps, "function Set-It($A) {\n    $Host.UI.WriteLine('x')\n}", 'Set-It'):
        check(f'and that check finds {where}', [w.split(',')[0] for w in names.past(f'{line}\n{script}')] == [where], [*names.past(f'{line}\n{script}')])
    here, there = names.said(sh), names.said(ps)
    check('they say the same to people, but for what is true of one system only', here - there == ONLY_SH and there - here == ONLY_PS and len(here & there) > 250,
          f'only in the sh script, or no more: {sorted((here - there) ^ ONLY_SH)}; only in the .ps1, or no more: {sorted((there - here) ^ ONLY_PS)}')
    check('what stands behind a | in the sh script reads to the end', not list(names.leaving(sh)), list(names.leaving(sh)))
    for line in 'x | grep -qx 1', 'x | LC_ALL=C grep -x -q 1', 'x | grep -m1 x', 'x |\n    head -n 1', 'x | { head -n 1; }', 'x | read -r d', 'x | cmp -s - y', "x | sed '1q'", "x | awk -F'\\t' -v a=1 '{ print }\n    { exit }'", \
            'x | while read -r d; do [ -e "$d" ] || break; done', 'x | { while read -r d; do [ -e "$d" ] || exit 0; done; exit 1; }', 'x | { [ -n "$a" ] || exit 0; cat; }', 'x | { ! :; exit 0; }', 'x | (while read -r d; do for e in 1; do exit; done; done)':
        check(f'and that check finds {line}', len(list(names.leaving(line + "\n"))) == 1, list(names.leaving(line + "\n")))
    check('and nothing else', not list(names.leaving("x || grep -q 1 y\nx | grep -c 1\nhead -n 1 y\nx | awk '{ n++ } END { exit !n }'\nx | while read -r d; do echo 1; done; exit\nx | { while read -r d; do echo 1; done; echo 2; }; return\nx | sed 's/q/r/'\n")))
    check('no file is given to curl to be sent: guards of a computer take that for theft', '--data-binary "$asks_git"' in sh and not re.search(r'--(data[\w-]*|form|upload-file) +"?@', re.sub(r'(?m)^ *#.*', '', sh)))
    twice = [f for s, one in ((sh, r'(?m)^(\w+)\(\)'), (ps, r'(?m)^function ([\w-]+)')) for f, n in collections.Counter(re.findall(one, s)).items() if n > 1]
    check('no function is there twice', not twice, twice)
    # That words are not in an answer proves nothing once nobody says them any more.
    flat = lambda t: ' '.join(t.replace("''", "'").split())
    absent = {n.left.value for n in ast.walk(ast.parse(pathlib.Path(__file__).read_text(encoding='utf-8')))
              if isinstance(n, ast.Compare) and isinstance(n.ops[0], ast.NotIn) and isinstance(n.left, ast.Constant) and isinstance(n.left.value, str) and n.left.value.strip()}
    gone = sorted(w for w in absent - NOT_IN_ONE_PIECE if flat(w) not in flat(sh) and flat(w) not in flat(ps))
    check('what an answer must not have is still said by a script', not gone and len(absent) > 100, (gone, len(absent)))
    check('so is the version', f"\n$Version = '{VERSION}'\n" in ps)
    check('the changelog tells of this version', f'\n## {VERSION}\n' in (HERE / 'CHANGELOG.md').read_text(encoding='utf-8'))
    jobs = re.findall(r'--part (\d)/(\d)', (HERE / '.github/workflows/test.yml').read_text(encoding='utf-8'))
    check('GitHub runs every part of the suite, or some scenarios would be tried nowhere', jobs and all(jobs.count((str(k + 1), n)) == jobs.count(('1', n)) for _, n in jobs for k in range(int(n))), jobs)
    check('the .ps1 is ASCII', ps.isascii())
    skill = (HERE / f'skills/{NAME}/SKILL.md').read_text(encoding='utf-8')
    # Automatic updates are enabled or disabled, and the program enables and disables them: one thing has one name. And into all programs is --for-all: --all is all skills.
    old = re.compile(r"""(?i)[^\n]*(?:\binstall\b[^\n]*--all\b|\bturn(?:s|ed|ing)?\b(?: [\w'`]+){0,5} (?:on|off)\b|\b(?:is|are|was|were) (?:already )?(?:on|off)(?: already)?(?=[.,;:)"'`]|$)|\bkept up to date\b|\bskill-refresher (?:add|remove)\b|`(?:add|remove)(?:`| )|(?:how|Get-How) (?:add|remove)\b)[^\n]*""", re.M)
    texts = {'the .sh': re.sub(r'(?m)(^|[ \t;])#(?![!}]).*', '', sh), 'the .ps1': re.sub(r'(?m)(^|[ \t;])#(?![!}]).*', '', ps), 'README': (HERE / 'README.md').read_text(encoding='utf-8'), 'the skill': skill}
    for where, text in texts.items():
        check(f'the former words for enabled, disabled and into all programs have not come back: {where}', not old.findall(text), old.findall(text))
    check('and that check finds them', len(old.findall('To turn it off, type\nturns automatic updates of a skill on\ndemo is on already.\ndemo is kept up to date\nrun `add demo`\nit is on GitHub\nit takes turns')) == 5)
    wrong = 'skill-refresher install <address> --all', '`install` always with `--all`, or with names'
    right = 'skill-refresher install <address> --for-all', 'skill-refresher enable --all', 'skill-refresher uninstall, not --all'
    check('and that check finds --all after install, and no other', [bool(old.findall(t)) for t in (*wrong, *right)] == [True, True, False, False, False])
    if WINDOWS:   # somebody there may take the command for macOS and Linux
        h = Home()
        p = subprocess.run([git_bash(), str(HERE / f'{NAME}.sh'), 'enable', 'demo', '--safe-days', '3'], env={**h.env(), 'HOME': str(h.dir)},
                           cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True)
        check('in Git Bash the other script names the command for Windows', p.returncode == 1 and b'skill-refresher.ps1))) enable demo --safe-days 3"' in p.stderr and not h.root.exists(), p.stderr)
    check('the skill of its own has a name and a description', re.match(rf'---\nname: {NAME}\ndescription: [^\n]{{50,1024}}\n---\n', skill))


def together(n, chosen):
    """So many at once, each scenario in a process with a world of its own; the output comes in their order."""
    def alone(f):
        t = time.time()
        p = subprocess.run([sys.executable, '-X', 'utf8', __file__, f.__name__], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        p.took = time.time() - t
        return p
    with concurrent.futures.ThreadPoolExecutor(n) as pool:
        for f, p in zip(chosen, pool.map(alone, chosen)):
            out = p.stdout.decode('utf-8', 'replace').replace('\r\n', '\n')
            out = out.rpartition('failures:')[0] or f'FAIL  {f.__name__} was broken off\n{out}'
            own = re.search(r' (\d+) s\n$', out)   # without starting Python and deleting the folders: slow on some machines
            print(out + (f'     {p.took:.0f} s in all\n' if own and p.took > int(own[1]) + 10 else ''), end='', flush=True)
            if p.returncode:
                fails.append(f.__name__)


def clean():
    os.chdir(HERE)
    wipe(WORK)
    if WINDOWS:
        subprocess.run(['reg', 'delete', rf'HKCU\Software\{KEY}', '/f'], capture_output=True)


VALUES = {'--together': (r'[1-9]\d*', 'a number'), '--part': (r'1/1|[12]/2|[1-3]/3|[1-4]/4', 'two numbers, 2/3 for the second of three')}
FLAGS = *VALUES, '--real', '--only-real', '--show', '--keep'


def unknown(args, names):
    """What of these words and flags there is not: a mistyped one would run nothing and say that nothing has failed."""
    values = {args.index(f) + 1: f for f in VALUES if f in args}
    for i, f in values.items():
        if not re.fullmatch(VALUES[f][0], ''.join(args[i:i + 1])):
            return [f'{f} takes {VALUES[f][1]}']
    return [f'there is no {"flag" if a.startswith("--") else "scenario with"} {a}' for j, a in enumerate(args) if j not in values
            and not (a in FLAGS if a.startswith('--') else any(a in name for name in names))]


def main():
    args = sys.argv[1:]
    names = [f.__name__ for f in scenarios]   # a whole name means that one alone, a part of it all that have it
    if odd := unknown(args, names):
        clean()
        print('\n'.join(odd), f'The flags: {", ".join(FLAGS)}. The scenarios:', *textwrap.wrap(' '.join(names), 150, break_on_hyphens=False), sep='\n')
        sys.exit(2)
    n = int(args.pop(args.index('--together') + 1)) if '--together' in args else 0
    part, of = map(int, args.pop(args.index('--part') + 1).split('/')) if '--part' in args else (1, 1)
    words = [a for a in args if not a.startswith('--')]
    try:
        chosen = [f for f in scenarios if not words or any(w == f.__name__ if w in names else w in f.__name__ for w in words)]
        chosen = [] if '--only-real' in args else chosen[part - 1::of]
        if n:
            together(n, chosen)
        for f in [] if n else chosen:
            t = time.time()
            print(f'---- {f.__name__.replace("_", " ")}', flush=True)
            try:
                f()
            except Exception:
                check(f'{f.__name__} ran to its end', False, traceback.format_exc())
            if world.faults:
                check('the stand-in for the hosts has answered every question', False, '\n'.join(world.faults))
                world.faults.clear()
            print(f'     {time.time() - t:.0f} s', flush=True)
        if '--show' in args:
            for k, v in SHOWN.items():
                print(f'\n==== {k}\n{v}')
        if '--real' in args or '--only-real' in args:
            import real
            real.main(check)
    finally:
        if '--keep' in args:
            print(WORK)
        else:
            clean()
    print(f'failures: {len(fails)}')
    sys.exit(bool(fails))


if __name__ == '__main__':
    main()
