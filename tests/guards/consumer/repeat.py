# How often PowerShell itself breaks down, and in which module: our program and harmless scripts that are not ours, each many times. repeat.py LABEL
import collections, pathlib, subprocess, sys, tempfile, urllib.request
label = sys.argv[1]; d = pathlib.Path(tempfile.mkdtemp()); ps = ['powershell', '-NoProfile', '-NonInteractive']
raw = 'https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1'; page = 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'
ours = d / 'ours.ps1'; ours.write_bytes(urllib.request.urlopen(raw).read())
small = d / 'small.ps1'; small.write_text('function A($x) { $x + 1 }; $s = 0; foreach ($i in 1..2000) { $s = A $s }; "done $s"')
big = d / 'big.ps1'; big.write_text('\n'.join(f'function Get-Part{i}($First, $Second) {{ # part {i} adds two numbers and returns the sum\n    $sum = $First + $Second; if ($sum -gt {i}) {{ "more than {i}" }} else {{ "no more than {i}" }}\n}}' for i in range(2000)) + '\nforeach ($i in 1..1999) { $r = & "Get-Part$i" $i 1 }; "done $r"')
blocks = d / 'blocks.ps1'; blocks.write_text('foreach ($i in 1..300) { $r = & ([scriptblock]::Create("`$a = $i; `$a + 1")) }; "done $r"')
pool = d / 'pool.ps1'; pool.write_text('$p = [runspacefactory]::CreateRunspacePool(1, 8); $p.Open(); $w = foreach ($i in 1..40) { $s = [powershell]::Create(); $s.RunspacePool = $p; $null = $s.AddScript("$i + 1; Start-Sleep -Milliseconds 20"); @{ S = $s; H = $s.BeginInvoke() } }; $r = foreach ($x in $w) { $x.S.EndInvoke($x.H) }; "done $($r.Count)"')
f = lambda p: ps + ['-ExecutionPolicy', 'Bypass', '-File', str(p)]
def harmless(size):   # a script of about so many letters that is not ours
    p, parts, n = d / f'harmless{size}.ps1', [], 0
    while n < size:
        i = len(parts); parts.append(f'function Get-Part{i}($First, $Second) {{ # part {i} adds two numbers and returns the sum\n    $sum = $First + $Second; if ($sum -gt {i}) {{ "more than {i}" }} else {{ "no more than {i}" }}\n}}'); n += len(parts[-1]) + 1
    p.write_text('\n'.join(parts) + '\n"done"'); return f(p)
if len(sys.argv) > 2:   # which trait of a script it hangs on
    n = int(sys.argv[2]); cases = [('ours, a list', f(ours) + ['list'], n)] + [(f'harmless, {s} letters', harmless(s), n) for s in (326000, 1000000, 100000, 20000)]
else: cases = (('nothing but "1"', ps + ['-Command', '1'], 20), ('small, not ours', f(small), 20), ('big (400 KB), not ours', f(big), 12), ('many small blocks, not ours', f(blocks), 12), ('eight threads, not ours', f(pool), 12),
         ('ours, a list', f(ours) + ['list'], 15), ("README's command", ps + ['-Command', f'& ([scriptblock]::Create((irm {raw}))) list'], 15), ('ours installs, then uninstalls', None, 5))
for what, line, times in cases:
    ends = collections.Counter(); first = ''
    for _ in range(times):
        for l in ([line] if line else [f(ours) + ['install', page, '--for-all'], f(ours) + ['uninstall']]):
            try: p = subprocess.run(l, capture_output=True, stdin=subprocess.DEVNULL, timeout=150); out = (p.stdout + p.stderr).decode('utf-8', 'replace'); code = p.returncode
            except subprocess.TimeoutExpired: out, code = '', 'over 150 s'
            broken = code in ('over 150 s',) or (isinstance(code, int) and (code & 0xffffffff) >= 0xC0000000) or '   at System.' in out
            ends['BROKE DOWN' if broken else f'exit {code}'] += 1
            if broken and not first: first = f'exit {code}: ' + out.strip()[:700]
            elif code and not first: first = f'exit {code}: ' + out.strip()[-250:]
    print(f'REPEAT\t{label}\t{what}\t{dict(ends)}\t{first!r}', flush=True)
