"""For a while: the real scheduler with one line of the script taken out at a time. Each has to be seen."""
import pathlib, re, shutil, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent.parent
cases = {'darwin': ('skill-refresher.sh', [('as it is', None, None), ('noon', r'(?m)^<key>StartCalendarInterval.*\n', ''), ('login', r'(?m)^<key>RunAtLoad.*\n', '')]),
         'win32': ('skill-refresher.ps1', [('as it is', None, None), ('noon', r'-Trigger \$logon, \$daily', '-Trigger $logon'), ('login', r'-Trigger \$logon, \$daily', '-Trigger $daily'), ('missed', ' -StartWhenAvailable', ''),
                                           ('battery', ' -AllowStartIfOnBatteries', ''), ('going on battery', ' -DontStopIfGoingOnBatteries', ''), ('zone', r'(?m)^    \$daily\.StartBoundary.*\n', '')])}
script, all_of_them = cases[sys.platform]
bad = 0
for what, sign, other in all_of_them:
    if what not in ('as it is', 'login'): continue   # the others have been seen
    w = pathlib.Path(tempfile.mkdtemp(prefix='sr-out-')) / 'copy'
    shutil.copytree(here, w, ignore=shutil.ignore_patterns('.git', 'work', 'local'))
    f = w / 'tests/real.py'; f.write_text(f.read_text(encoding='utf-8').replace('(the_readme, the_hosts, the_renewal, the_scheduler)', '(the_scheduler,)'), encoding='utf-8', newline='\n')
    if sign:
        t, n = re.subn(sign, lambda m: other, (w / script).read_text(encoding='utf-8')); assert n == 1, what
        (w / script).write_text(t, encoding='utf-8', newline='\n')
    p = subprocess.run([sys.executable, '-X', 'utf8', str(w / 'tests/test.py'), '--only-real'], capture_output=True, text=True, encoding='utf-8')
    fails = re.findall('(?m)^FAIL.*', p.stdout)
    print(f'== {what}: code {p.returncode}, {len(re.findall("(?m)^ok", p.stdout))} ok'); print('\n'.join(fails) or 'nothing failed', flush=True)
    if bool(fails) != bool(sign):
        bad = 1; print(p.stdout[-6000:], p.stderr[-2000:])
sys.exit(bad)
