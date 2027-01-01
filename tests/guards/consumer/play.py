# The program's whole life, step by step, beside a resident antivirus: first as it is on `main` (-ExecutionPolicy Bypass), then from a file with RemoteSigned in every place.
# After each step: what is left of our files, what the antivirus has written since and which of its windows are open (antivirus.py). The outcome: the lines RESULT and SAID.
import hashlib, os, pathlib, re, subprocess, sys, time
HOME, HERE = pathlib.Path.home(), pathlib.Path.cwd()
bash, ps = r'C:\Program Files\Git\bin\bash.exe', r'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'
raw, page = 'https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1', 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'
root, form = HOME / '.skill-refresher', ''
script = root / '.program' / 'skill-refresher.ps1'
web = lambda words='': f'powershell -NoProfile -Command "& ([scriptblock]::Create((irm {raw}))){words}"'
def run(line, typed=None, t=240):
    try:
        p = subprocess.run(line, capture_output=True, timeout=t, **({'input': (typed + '\r\n').encode()} if typed else {'stdin': subprocess.DEVNULL}))
        return p.returncode, (p.stdout + p.stderr).decode('utf-8', 'replace')
    except (OSError, subprocess.TimeoutExpired) as e: return -1, str(e)
import antivirus
def said(what):
    time.sleep(4); print(f'SAID\t{form}\t{what}\t{antivirus.news() or "silent"}', flush=True); antivirus.picture(f'{form}-{what}')
def result(what, good, out=''): print(f'RESULT\t{form}\t{what}\t{"passes" if good else "REFUSED " + repr(out.strip()[-500:])}', flush=True)
def starter(words):
    p = next((p for p in (root / '.bin/skill-refresher.cmd', HOME / '.local/bin/skill-refresher.cmd') if p.exists()), None)
    return run(f'cmd /c ""{p}" {words}"') if p else (-1, 'no starter')
def text(p):   # the program may just be putting another one in its place
    for _ in range(50):
        try: return p.read_text('utf-8')
        except OSError: time.sleep(0.2)
    return ''
def files():   # is everything there and readable
    want = [script, root / '.bin/skill-refresher.cmd', root / '.bin/skill-refresher', root / 'exa-search/state', root / 'exa-search/SKILL.md']
    gone = [str(p.relative_to(root)) for p in want if not p.exists() or not text(p)]
    result('files are there and can be read', not gone, str(gone))
def task():
    state = root / 'exa-search' / 'state'
    if not state.exists(): return False, 'no state'
    state.write_text(re.sub(r'(?m)^day .*$', 'day 2000-01-01', text(state)), 'utf-8', newline='\n')
    out = run(['schtasks', '/run', '/tn', f'skill-refresher.exa-search.{os.environ["USERNAME"]}'])[1]
    for _ in range(90):
        if 'day 2000-01-01' not in text(state): return True, ''
        time.sleep(1)
    return False, out + text(state)
version = lambda: (re.search(r"(?m)^\$Version = '(.*?)'", text(script)) or [0, '?'])[1] if script.exists() else 'none'
gone = lambda: not root.exists() and run(['schtasks', '/query', '/tn', f'skill-refresher.exa-search.{os.environ["USERNAME"]}'])[0] != 0
(HOME / '.claude').mkdir(exist_ok=True)
t = (HERE / 'skill-refresher.ps1').read_text('utf-8'); signed = HERE / 'remote-signed.ps1'
print('places changed:', t.count('-ExecutionPolicy Bypass') + t.count("'-ExecutionPolicy', 'Bypass'"))
signed.write_text(t.replace('-ExecutionPolicy Bypass', '-ExecutionPolicy RemoteSigned').replace("'-ExecutionPolicy', 'Bypass'", "'-ExecutionPolicy', 'RemoteSigned'"), 'utf-8', newline='\n')
for form in 'Bypass', 'RemoteSigned':
    print(f'\n######## {form}', flush=True); person = web()
    if form == 'Bypass':
        for how, line, typed in (('cmd /c', f'cmd /c {person}', None), ('as Node starts it', f'cmd.exe /d /s /c "{person}"', None), ('typed into cmd', 'cmd', person), ('Git Bash', [bash, '-c', person], None), ('no shell', person, None), ('PowerShell', [ps, '-c', person], None)):
            out = run(line, typed)[1]; result(f'command, {how}', 'only in a terminal' in out, out)
        said('the command')
        code, out = run('cmd /c ' + web(f' install {page} --for-all')); result('command installs', code == 0, out); files(); said('the command installs')
    else:
        code, out = run([ps, '-NoProfile', '-ExecutionPolicy', 'RemoteSigned', '-File', str(signed), 'install', page, '--for-all']); result('install from the file', code == 0, out); files(); said('install from the file')
    print(run([ps, '-NoProfile', '-Command', f"(Get-ScheduledTask 'skill-refresher.exa-search.*').Actions | ForEach-Object {{ $_.Execute + ' ' + $_.Arguments }}"])[1].strip())
    code, out = starter('status'); result('starter', code == 0 and 'up to date' in out, out)
    code, out = run([bash, '-c', f'"{(root / ".bin/skill-refresher").as_posix()}" status']); result('starter for Git Bash', code == 0 and 'up to date' in out, out); said('starters')
    good, out = task(); result('task', good, out); said('task')
    if script.exists():
        s = text(script); s = re.sub(r"(?m)^\$Version = '.*?'", "$Version = '0.0.1'", s, count=1); script.write_text(re.sub(r'(?m)^\$Wait = 2 ', '$Wait = 0 ', s, count=1), 'utf-8', newline='\n')
        (root / '.program' / 'state').unlink(missing_ok=True); good, out = task(); result(f'renewal (now {version()})', version() not in ('0.0.1', 'none', '?'), out); files(); said('renewal')
    time.sleep(20); files()
    code, out = starter('uninstall'); time.sleep(2); result('uninstall', code == 0 and gone(), out); said('uninstall')
