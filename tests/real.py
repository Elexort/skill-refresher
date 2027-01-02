"""What the stand-in cannot show: the commands of README from the public address, the real hosts, the program's own renewal from its
real repository, and the real scheduler with the real home folder.

GitHub allows 60 questions an hour to an internet address, and its machines share theirs with many. So where GITHUB_TOKEN is set (test.yml), the copies of
the program that ask the real hosts send it with their questions to api.github.com. Not tried with it: that those are answered to one who has none. The
commands of README are typed as they stand, and what they download asks without it. On GitHub's machines a part that GitHub has left out fails the run.

The scheduler works for one skill, test-skill, whose repository is the stand-in's, and everything is taken away
afterwards. The user's real PATH is touched only on GitHub's machines (the variable CI).
"""
import json, os, pathlib, re, shutil, subprocess, time, urllib.error, urllib.request
import __main__ as t

HOME = pathlib.Path.home()
SKILL = 'test-skill'
PLACES = [('github.com', 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search', 'exa-search'),
          ('gitlab.com', 'https://gitlab.com/gitlab-org/cli/-/tree/main/internal/commands/skills/bundled/assets/glab', 'glab'),
          ('codeberg.org', 'https://codeberg.org/caution/agentic-skills/src/branch/main/fj-codeberg', 'fj-codeberg')]


def skip(what, why):
    """A part that cannot be tried: a host does not answer. On GitHub's machines that must not pass for a run in which all was tried, where it is GitHub."""
    print(f'skip  {what}: {why.strip()}')
    if os.environ.get('CI') and ('github.com' in what or 'GitHub' in why):
        t.check(f'{what}: GitHub has answered', False, why)


def token():
    """What the copies of the program need to send GitHub's token of this run: variables for h.also."""
    it = os.environ.get('GITHUB_TOKEN')
    if not it:
        return {}
    if t.WINDOWS:
        return {'SR_TOKEN': it}
    netrc = t.WORK / 'netrc'
    netrc.write_text(f'machine api.github.com login x-access-token password {it}\n')
    netrc.chmod(0o600)
    return {'SR_NETRC': str(netrc)}


def program(name, web, stubs, **changes):
    p = t.WORK / name / t.SCRIPT.name
    p.parent.mkdir()
    p.write_text(t.patched(web=web, stubs=stubs, **changes), encoding='utf-8', newline='\n')
    return p


def asked(h, *args, script=None):
    """Runs the command; false if the host would not answer: the machines of GitHub share their addresses with others,
    and Codeberg is often overloaded. That is said, not passed over. One that takes its time is not asked again: it could use up the hour of the job."""
    start = time.time()
    for _ in range(3):
        h.do(*args, script=script)
        if 'too many requests' not in h.out and 'did not answer' not in h.out:
            return True
        if 'too many' in h.out or time.time() - start > 60:
            break
    skip(args[1], h.out)
    return False


def the_readme(check):
    """Its commands word for word, in each shell they may be pasted into. What is on main answers, not what is being tested."""
    commands = [*dict.fromkeys(c.strip() for c in re.findall(r'```\n(.*?)```', (t.HERE / 'README.md').read_text(encoding='utf-8'), re.S)
                               if 'raw.githubusercontent.com' in c and ('powershell' in c) == t.WINDOWS)]
    check('README has a command for a person, two for an agent, with an address and with a name, and two for authors, one with a question and one for a skill that is there',
          [re.findall(r' (install|enable) | (--for-all)', c) for c in commands] == [[], [('install', ''), ('', '--for-all')], [('enable', '')], [('install', '')], [('enable', '')]], commands)
    nowhere = 'exa-search is in no folder of a known'
    for command, answer in zip(commands, ('only in a terminal', r'exa-search (is installed: |\()Universal', nowhere, r'where to install exa-search\?', nowhere)):   # main may be older
        if ' --for-all' in command and t.WINDOWS and not os.environ.get('CI'):   # what is on main knows nothing of tests: it makes a real task there
            continue
        # ['cmd'] alone: typed into its window. An antivirus judges that, `cmd /c` and Git Bash each in another way.
        for shell in ([['cmd', '/c'], ['cmd'], ['powershell', '-c'], ['pwsh', '-c'], [t.git_bash(), '-c']] if t.WINDOWS else [['sh', '-c'], ['bash', '-c'], ['zsh', '-c']]):
            if shutil.which(shell[0]):
                h = t.Home()
                name = f"the command for {('a person', 'an agent', 'an agent with a name', 'authors', 'authors whose skill is there')[commands.index(command)]}, in {pathlib.Path(shell[0]).stem}{' /c' if shell == ['cmd', '/c'] else ''}"
                line = shell[0] if len(shell) == 1 else f'cmd /c {command}' if shell[0] == 'cmd' else [*shell, command]   # a list would be quoted once more
                typed = {'input': f'{command}\r\n'.encode()} if len(shell) == 1 else {'stdin': subprocess.DEVNULL}
                try:
                    p = subprocess.run(line, env=h.env(), cwd=t.WORK, capture_output=True, start_new_session=True, **typed)
                except OSError as e:
                    check(f'{name}: the system lets it start', False, e)
                    continue
                out = (p.stdout + p.stderr).decode('utf-8', 'replace')
                # A command written wrongly is answered by the list of commands. One that lacks a flag of this command is of a program that does not know it yet.
                # cmd, typed into its window, repeats the command.
                if 'keeps the skills of AI agents' in out and any(flag not in out.replace(command, '') for flag in re.findall(r' (--[a-z][a-z-]*)', command)):
                    print('skip  the program on main does not know this command yet')
                    break
                if 'too many requests' in out or 'did not answer' in out:
                    skip(command, out)
                    continue
                check(name, re.search(answer, out) and h.root.exists() == (' --for-all' in command), p)
                if h.root.exists():
                    h.do('uninstall')
                    check(f'{name}: it can be taken back', h.code == 0 and not h.root.exists() and h.path(t.AGENTS, 'exa-search', 'SKILL.md').exists(), h.out)


def the_hosts(check):
    script = program('real-hosts', 'https://', True, token=True)

    def home():
        h = t.Home()
        h.also = token()
        return h
    if token():   # what every part below counts on: asked as the program asks, for a token that is refused would look like a host that does not answer
        if t.WINDOWS:
            with urllib.request.urlopen(asking('https://api.github.com/rate_limit'), timeout=30) as a:
                said = a.read()
        else:
            said = subprocess.run(['curl', '-s', '--netrc-file', token()['SR_NETRC'], 'https://api.github.com/rate_limit'], capture_output=True).stdout
        allowed = json.loads(said or b'{}').get('resources', {}).get('core', {}).get('limit', 0)
        check('GitHub takes the token of this run: it allows more than to anybody', allowed > 60, said[:200])
    for host, page, name in PLACES:
        h = home()
        if not asked(h, 'install', page, 'universal', script=script):
            continue
        s = h.state(name)
        check(f'{host}: the latest version is installed from nothing', h.code == 0 and s and s['version'] and not s['error']
              and f'name: {name}' in h.path(t.AGENTS, name, 'SKILL.md').read_text(encoding='utf-8'), h.out)
        if not s:
            continue
        for main in 'another branch', s['main']:   # as if it were another version: one that is there because another branch is the main one now, then one of the same branch
            h.edit(name, day='2000-01-01', version='0' * 40, head='', touched='', main=main, waiting='', waiting_at='', seen='')
            h.do('run', name)
            now = h.state(name)
            if 'too many requests' in now['error'] or 'did not answer' in now['error']:
                skip(page, now['error'])
            elif main != s['main']:
                check(f'{host}: a version of another main branch waits', h.code == 0 and now['waiting'] == s['version'] and abs(int(now['seen']) - time.time()) < 600, now)
            else:
                check(f'{host}: one that has been there for long by its own log does not (unless the author changed the skill in the last two days)', h.code == 0 and now['version'] == s['version'] and not now['waiting'], now)
        h = home()
        h.put(t.AGENTS, {'SKILL.md': 'x', 'own.txt': 'x'}, name)
        if asked(h, 'install', page, 'universal', script=script):
            check(f'{host}: the address replaces another skill of this name', h.code == 0 and h.has(t.AGENTS, {'own.txt': None}, name) and h.path(t.AGENTS, name, 'SKILL.md').read_bytes() != b'x'
                  and 'Replaced in Universal: another skill of this name' in h.out and len(list(h.away.rglob('own.txt'))) == 1, h.out)
    # The search, with a copy that is as published: of a skill that few have, and of one with dozens of copies.
    for page, name in (PLACES[0][1], 'exa-search'), ('https://github.com/remotion-dev/skills/tree/main/skills/remotion-render', 'remotion-render'):
        h = home()
        if not asked(h, 'install', page, 'universal', script=script):
            continue
        check(f'{name} is installed, to search for its author', h.state(name), h.out)
        if h.state(name):
            h.do('disable', name)
            start = time.time()
            if asked(h, 'enable', name):
                owner = page.split('/')[3]
                check(f'the real search finds the author of {name}, in {time.time() - start:.0f} s', h.code == 0 and h.state(name)['repo'].split('/')[0] == owner, h.out)


def asking(address):
    """The request for one of GitHub's addresses, with the token of this run where there is one."""
    it = os.environ.get('GITHUB_TOKEN')
    return urllib.request.Request(address, headers={'Authorization': f'Bearer {it}'} if it and address.startswith('https://api.github.com/') else {})


def refusal(*addresses):
    """Why GitHub would not answer the program just now; nothing if it does. The program itself never says so of its own renewal. The first question is not
    counted. That to git, which GitHub may refuse alone, the clone of the_renewal has asked."""
    try:
        with urllib.request.urlopen(asking('https://api.github.com/rate_limit'), timeout=30) as a:
            if not json.load(a)['resources']['core']['remaining']:
                return 'too many requests'
        for address in addresses:
            urllib.request.urlopen(asking(address), timeout=30).close()
    except urllib.error.HTTPError as e:
        return f'{e.code} from {e.url}' if e.code in (401, 403, 429) or e.code >= 500 else ''
    except OSError as e:
        return str(e)
    return ''


def the_renewal(check):
    """The daily start of an old copy puts what is on main in its own place. That one is the real program, with the real scheduler: it is only looked at."""
    old, (_, page, name) = program('old', 'https://', True, version='0.0.1', wait=0, token=True), PLACES[0]
    h = t.Home()
    h.also = token()
    if not asked(h, 'install', page, 'universal', script=old):
        return
    check('an old copy is there, and a skill is enabled', h.code == 0 and h.state(name) and h.installed().read_bytes() == old.read_bytes(), h.out)
    if not h.state(name):
        return
    main = t.WORK / 'main'
    # git asks nobody for a password if GitHub refuses, in a window neither
    git = lambda *a: subprocess.run(['git', '-c', 'credential.helper=', *a], capture_output=True, stdin=subprocess.DEVNULL, env={**os.environ, 'GIT_TERMINAL_PROMPT': '0', 'GCM_INTERACTIVE': 'never'})
    for _ in range(2):   # once more if an answer was missing: of its own renewal it does not say so
        h.edit(name, day='2000-01-01')
        h.do('run', name, script=old)
        if h.installed().read_bytes() != old.read_bytes():
            break
    git('clone', '-q', '--depth', '1', '--no-checkout', f'https://github.com/Elexort/{t.NAME}', str(main))
    there = git('-C', str(main), 'show', f'HEAD:{t.SCRIPT.name}')   # as it lies there, whatever ends its lines here
    if there.returncode or not there.stdout:
        skip('the renewal from github.com', f'main cannot be fetched: {there.stderr.decode("utf-8", "replace")}')
    elif h.installed().read_bytes() != there.stdout and (why := refusal(f'https://api.github.com/repositories/{t.OWN_ID}', f'https://raw.githubusercontent.com/Elexort/{t.NAME}/main/{t.SCRIPT.name}')):
        skip('the renewal from github.com', why)
    else:
        now = h.state('.program')
        check('its daily start puts the program that is on main in its place, byte for byte', h.installed().read_bytes() == there.stdout and now and not now['waiting'] and not now['refused'], (h.out, now, len(there.stdout), h.installed().stat().st_size))


def quiet(*args):
    return subprocess.run(args, capture_output=True, text=True, errors='replace')


def task(start=False):
    """Is the task there? With start: has it started by its own means?"""
    if t.WINDOWS:
        name = f'{t.NAME}.{SKILL}.{os.environ["USERNAME"]}'
        verb = 'Start-ScheduledTask' if start else 'Get-ScheduledTask'
        return quiet(*t.POWERSHELL, '-Command', f"$ErrorActionPreference = 'Stop'; {verb} -TaskName '{name}'").returncode == 0
    if t.MAC:
        label = f'{t.NAME}.{SKILL}'
        return quiet('launchctl', *(['kickstart', f'gui/{os.getuid()}/{label}'] if start else ['list', label])).returncode == 0
    unit = f'{t.NAME}.{SKILL}'
    return quiet('systemctl', '--user', *(['start', f'{unit}.service'] if start else ['is-active', f'{unit}.timer'])).returncode == 0


def planned(check):
    """When will the real scheduler start it? At login, at noon, and does it make up for a start that was missed? In its own words, not in those we gave it."""
    if t.WINDOWS:
        name = f'{t.NAME}.{SKILL}.{os.environ["USERNAME"]}'
        p = quiet(*t.POWERSHELL, '-Command', f"""$t = Get-ScheduledTask -TaskName '{name}'; $next = ($t | Get-ScheduledTaskInfo).NextRunTime
            foreach ($x in $t.Triggers) {{ "$($x.CimClass.CimClassName) enabled=$($x.Enabled) delay=$($x.Delay) start=$($x.StartBoundary) every=$($x.DaysInterval) within=$($x.RandomDelay)" }}
            "missed=$($t.Settings.StartWhenAvailable) no battery=$($t.Settings.DisallowStartIfOnBatteries) stop on battery=$($t.Settings.StopIfGoingOnBatteries) enabled=$($t.Settings.Enabled)"
            "next=$($next.ToString('HH:mm'))"
            """)
        checks = {'at login': r'(?m)^MSFT_TaskLogonTrigger enabled=True delay=(PT\d+S)? ', 'at noon': r'(?m)^MSFT_TaskDailyTrigger enabled=True delay= start=\d{4}-\d\d-\d\dT12:00:00 every=1 within=PT15M',
                  'next at noon by the clock of this place': r'(?m)^next=12:(0\d|1[0-5])', 'and makes up for a missed start': '(?m)^missed=True ', 'on battery too': 'no battery=False stop on battery=False enabled=True'}
    elif t.MAC:
        p = quiet('launchctl', 'print', f'gui/{os.getuid()}/{t.NAME}.{SKILL}')
        # A start that was missed in sleep launchd makes up for by itself, one while the computer was off comes at login.
        checks = {'at login': r'(?m)^\s*properties = .*\brunatload\b', 'at noon': r'(?s)calendarinterval.*"Hour" => 12\b', 'within the first quarter of it': r'(?s)calendarinterval.*"Minute" => (\d|1[0-4])\b'}
    else:
        p = quiet('systemctl', '--user', 'show', f'{t.NAME}.{SKILL}.timer', '-p', 'TimersCalendar', '-p', 'TimersMonotonic', '-p', 'Persistent', '-p', 'NextElapseUSecRealtime', '-p', 'UnitFileState')
        checks = {'at login': r'(?m)^TimersMonotonic=.*OnStartupUSec=1s\b', 'at noon': r'(?m)^TimersCalendar=.*OnCalendar=\*-\*-\* 12:(0\d|1[0-4]):00 ', 'next at noon by the clock of this place': r'(?m)^NextElapseUSecRealtime=.* 12:(0\d|1[0-4]):00\b',
                  'and makes up for a missed start': '(?m)^Persistent=yes$', 'after the next login too': '(?m)^UnitFileState=enabled$'}
    for what, sign in checks.items():
        check(f'the scheduler starts it {what}' if what[:3] != 'and' else f'the scheduler starts it at these times, {what}', bool(re.search(sign, p.stdout)), p.stdout + p.stderr)


def left():
    """What the program could leave behind."""
    p = [HOME / f'.{t.NAME}']
    if t.MAC:
        p += list((HOME / 'Library/LaunchAgents').glob(f'{t.NAME}*'))
    elif not t.WINDOWS:
        p += [*(HOME / '.config/systemd/user').glob(f'**/{t.NAME}*'), *(HOME / '.local/share/systemd/timers').glob(f'*{t.NAME}*')]
    if not t.WINDOWS:
        p.append(HOME / '.local/bin' / t.NAME)
    return [str(x) for x in p if x.exists() or x.is_symlink()] + (['the task'] if task() else [])


def real_path():
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, 'Environment') as k:
        try:
            return winreg.QueryValueEx(k, 'Path')
        except OSError:
            return None


def the_scheduler(check):
    skill = HOME / t.AGENTS / SKILL
    if left() or skill.exists():
        check('the real home has nothing of the program', False, f'{left()} {skill}: the scheduler is not tried here')
        return
    ci = bool(os.environ.get('CI'))
    script = program('real-home', t.world.web, False)
    before = real_path() if t.WINDOWS else None
    made = [p for p in (HOME / '.agents/skills', HOME / '.agents') if not p.exists()]
    h = t.Home()   # only for the words of the script; the home is the real one
    h.dir, h.root = HOME, HOME / f'.{t.NAME}'
    # The files of the person's shell are edited only on GitHub's machines, whose PATH may have the folder of the name already.
    shell, names = ('/bin/zsh' if t.MAC else '/bin/bash') if ci else '/bin/sh', HOME / '.local/bin'
    bare = {} if t.WINDOWS else {'SHELL': shell, 'PATH': ':'.join(p for p in os.environ['PATH'].split(':') if p.rstrip('/') != str(names))}
    profile = HOME / ('.zprofile' if t.MAC else '.bashrc')
    profile_was = profile.read_bytes() if profile.exists() else None
    # Linux: as in a shell after su, which does not know where the person's systemd is, or takes another place for it
    nowhere = {} if t.WINDOWS or t.MAC else {'XDG_RUNTIME_DIR': None, 'DBUS_SESSION_BUS_ADDRESS': None, 'XDG_CONFIG_HOME': '/nowhere/config', 'XDG_DATA_HOME': '/nowhere/data'}
    h.env = lambda: {k: v for k, v in {**os.environ, **bare, **nowhere}.items() if v is not None}
    r = t.world.repo('maker/skills', t.under(f'skills/{SKILL}', {**t.V1, 'SKILL.md': t.md(SKILL, 'one')}))
    r.push(t.under(f'skills/{SKILL}', {**t.V2, 'SKILL.md': t.md(SKILL, 'one', 'two')}))
    try:
        h.put(t.AGENTS, {**t.V1, 'SKILL.md': t.md(SKILL, 'one')}, SKILL)
        h.do('enable', f'https://github.com/maker/skills/tree/main/skills/{SKILL}', script=script)
        check('the scheduler has taken the task', h.code == 0 and task(), h.out)
        planned(check)
        time.sleep(3)
        t.world.later(4)
        h.edit(SKILL, day='2000-01-01')
        check('it starts', task(start=True))
        for _ in range(60):   # the version is written down before the files are put in place, the day when all is done
            if (h.state(SKILL) or {}).get('day', '2000-01-01') != '2000-01-01':
                break
            time.sleep(1)
        check('and its own start updates the skill', h.has(t.AGENTS, {**t.V2, 'SKILL.md': t.md(SKILL, 'one', 'two')}, SKILL), h.state(SKILL))
        if t.WINDOWS and ci:
            now = real_path()
            check('the real PATH has the folder, or had ~/.local/bin', (names / f'{t.NAME}.cmd').exists() or now and now[0].endswith(rf'%USERPROFILE%\.{t.NAME}\.bin') and now[0].startswith((before or ('',))[0].rstrip(';')), now)
            code = quiet(*t.POWERSHELL, '-Command', "$env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine'); " + f'{t.NAME} status')
            check('and the name works in a new terminal', SKILL in code.stdout, code)
        elif not t.WINDOWS:
            check('the name works', SKILL in quiet(str(names / t.NAME), 'status').stdout)
            if ci:
                window = subprocess.run([shell, '-lc' if t.MAC else '-ic', f'command -v {t.NAME}'], capture_output=True, text=True, env=h.env(), stdin=subprocess.DEVNULL)
                check('a new window knows it', str(names / t.NAME) in window.stdout, window)
            # Nothing comes directly any more. On GitHub's machines only the shell knows the proxy, elsewhere its files are not touched, and the noted one serves.
            # The scheduler gives the shell of the account, whatever SHELL says here, and each begins with files of its own.
            import pwd
            proxy, own = t.world.proxy(), pwd.getpwuid(os.getuid()).pw_shell
            files = {'zsh': ['.zprofile'], 'bash': ['.bash_profile', '.bash_login', '.profile']}.get(pathlib.Path(own).name, ['.profile'])
            file = next((HOME / f for f in files if (HOME / f).exists()), HOME / files[-1])
            was = file.read_bytes() if file.exists() else None
            (h.root / '.program/proxy').write_text('http://127.0.0.1:1\n' if ci else f'http://{proxy.address}\n')
            if ci:
                file.write_bytes((was or b'') + f'\nexport https_proxy=http://{proxy.address} all_proxy=http://{proxy.address}\n'.encode())
            r.push({f'skills/{SKILL}/more.txt': 'more'}, ago=3)
            t.world.instead = lambda what: None if proxy.through else 'silent'
            h.edit(SKILL, day='2000-01-01')
            task(start=True)
            for _ in range(90):
                if h.state(SKILL)['day'] != '2000-01-01' or h.state(SKILL)['error']:
                    break
                time.sleep(1)
            check('its own start gets through by the proxy that the shell of the person names', h.has(t.AGENTS, {'more.txt': 'more'}, SKILL) and proxy.through,
                  (h.state(SKILL), own, file, ci and quiet(own, '-ilc', 'echo "it names: $https_proxy"')))
            t.world.instead = None
            if ci:
                file.unlink() if was is None else file.write_bytes(was)
        # what a disable that was killed has left; the task that is taken off is the one that has started this very run
        mine = h.root / SKILL
        (mine / 'state').rename(mine / 'leaving')
        task(start=True)
        for _ in range(60):
            if not mine.exists() and not task():
                break
            time.sleep(1)
        check('a disabling that was broken off is finished by the next start of the scheduler', not mine.exists() and not task(), (list(mine.glob('*')), task()))
        h.do('enable', f'https://github.com/maker/skills/tree/main/skills/{SKILL}', script=script)
        check('after that it can be enabled anew', h.code == 0 and task(), h.out)
        time.sleep(3)
    finally:
        h.do('uninstall')
        t.wipe(skill)
        for p in made:
            p.rmdir()
    time.sleep(1)
    check('uninstall leaves nothing', h.code == 0 and not left(), f'{h.out} {left()}')
    check('and the file of the shell is as it was', (profile.read_bytes() if profile.exists() else None) == profile_was)
    if t.WINDOWS and ci:
        now = real_path()
        check('and PATH is as it was', now is None and not before or now[0].rstrip(';') == (before or ('',))[0].rstrip(';'), now)


def main(check):
    for f in (the_readme, the_hosts, the_renewal, the_scheduler):
        print(f'---- {f.__name__.replace("_", " ")}, for real', flush=True)
        f(check)
