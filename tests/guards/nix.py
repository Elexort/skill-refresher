# programs started on Linux (audit.log) or macOS (eslogger's jsonl.gz), held against Sigma's and Elastic's rules. python3 nix.py linux|macos FILE
import sys, json, re, gzip, pathlib, collections, binascii
sys.path[:0] = ['/tmp/av/pylib', '/tmp/av/rules/detection-rules/lib/kql', '/tmp/av/root/usr/lib/python3/dist-packages']
import yaml, eql, tomllib, kql
from ecs import argsfix, SEP
osname, f = sys.argv[1:3]
def hexed(v):
    if v.startswith('"'): return v[1:-1]
    try: return binascii.unhexlify(v).decode('utf-8', 'replace').replace('\0', ' ') if re.fullmatch(r'(?:[0-9A-F]{2})+', v) else v
    except ValueError: return v
def linux():
    ev = collections.OrderedDict()
    for l in open(f, encoding='utf-8', errors='replace'):
        m = re.match(r'type=(\S+) msg=audit\((\d+\.\d+):(\d+)\): ?(.*)', l)
        if m and m[1] in ('SYSCALL', 'EXECVE', 'CWD', 'PATH'): ev.setdefault(m[3], {'t': float(m[2]), 'PATH': []}); kv = dict(re.findall(r'(\w+)=("[^"]*"|\S+)', m[4])); (ev[m[3]]['PATH'].append(kv) if m[1] == 'PATH' else ev[m[3]].__setitem__(m[1], kv))
    seen = {}
    for e in ev.values():
        s = e.get('SYSCALL')
        if not s: continue
        if 'EXECVE' in e and s.get('success') == 'yes':
            a = [hexed(e['EXECVE'].get(f'a{i}', '')) for i in range(int(e['EXECVE']['argc']))]; par = seen.get(s['ppid'], {'exe': '', 'args': []}); me = {'exe': hexed(s['exe']), 'args': a, 'ppid': s['ppid']}; seen[s['pid']] = me
            yield 'exec', e['t'], me, par, hexed(e.get('CWD', {}).get('cwd', '""'))
        elif s.get('key') == '"file"':
            for p in e['PATH']:
                if p.get('nametype') in ('CREATE', 'NORMAL', 'DELETE') and 'name' in p: yield 'file', e['t'], seen.get(s['pid'], {'exe': hexed(s['exe']), 'args': []}), p['nametype'], hexed(p['name'])
def macos():
    for l in gzip.open(f, 'rt', errors='replace'):
        try: d = json.loads(l)
        except ValueError: continue
        e, t = d['event'], __import__('datetime').datetime.fromisoformat(d['time'][:26].rstrip('Z') + '+00:00').timestamp()
        pid = lambda x: x['audit_token']['pid']
        if 'exec' in e:
            x = e['exec']; me = {'exe': x['target']['executable']['path'], 'args': x['args'], 'signer': x['target'].get('signing_id'), 'team': x['target'].get('team_id'), 'platform': x['target'].get('is_platform_binary')}
            par = macos.seen.get(x['target']['ppid'], {'exe': '', 'args': []}); macos.seen[pid(x['target'])] = me; yield 'exec', t, me, par, (x.get('cwd') or {}).get('path', '')
        elif 'create' in e:
            x = e['create']['destination']; p = x['existing_file']['path'] if 'existing_file' in x else x['new_path']['dir']['path'] + '/' + x['new_path']['filename']; yield 'file', t, macos.seen.get(pid(d['process']), {'exe': d['process']['executable']['path'], 'args': []}), 'CREATE', p
        elif 'rename' in e:
            x = e['rename']['destination']; p = x['existing_file']['path'] if 'existing_file' in x else x['new_path']['dir']['path'] + '/' + x['new_path']['filename']; yield 'file', t, macos.seen.get(pid(d['process']), {'exe': d['process']['executable']['path'], 'args': []}), 'CREATE', p
        elif 'btm_launch_item_add' in e or 'xp_malware_detected' in e: print('!!', json.dumps(e)[:600])
macos.seen = {}
# --- a small reader of Sigma: selections, their modifiers, conditions
def val(v, pat, mods):
    v = '' if v is None else str(v); p = str(pat)
    if 're' in mods: return re.search(p, v) is not None
    if '\\' not in p and not any(c in p for c in '*?'): q = re.escape(p)
    else: q = ''.join('.*' if c == '*' else '.' if c == '?' else re.escape(c) for c in p)
    q = f'.*{q}.*' if 'contains' in mods else f'{q}.*' if 'startswith' in mods else f'.*{q}' if 'endswith' in mods else q
    return re.fullmatch(q, v, re.I | re.S) is not None
def sel(s, e):
    if isinstance(s, list): return any(sel(x, e) for x in s)
    if isinstance(s, str): return any(s.lower() in str(v).lower() for v in e.values())
    for k, pats in s.items():
        k, *mods = k.split('|'); pats = pats if isinstance(pats, list) else [pats]
        if pats == [None]: ok = not e.get(k)
        elif 'exists' in mods: ok = (k in e) == pats[0]
        else: ok = (all if 'all' in mods else any)(val(e.get(k), p, mods) for p in pats)
        if not ok: return False
    return True
def cond(r, e):
    d = {k: v for k, v in r.items() if k != 'condition'}; c = r['condition'] if isinstance(r['condition'], str) else ' or '.join(f'({x})' for x in r['condition'])
    c = re.sub(r'\b(1|all|any) of (them|[\w*]+)', lambda m: '(' + (' and ' if m[1] == 'all' else ' or ').join(f'S({k!r})' for k in d if m[2] == 'them' or re.fullmatch(m[2].replace('*', '.*'), k)) + ')', c)
    c = re.sub(r"(?<![\w'(])(?<!S\()\b(?!and\b|or\b|not\b|S\()([A-Za-z_]\w*)\b(?!['(])", lambda m: f'S({m[1]!r})' if m[1] in d else m[0], c)
    c = re.sub(r"\(([A-Za-z_]\w*)\b(?!['(])", lambda m: f'(S({m[1]!r})' if m[1] in d else m[0], c)
    return eval(c, {'S': lambda k: sel(d[k], e)})
name = lambda p: p.rsplit('/', 1)[-1]
sig = []
for p in pathlib.Path('/tmp/av/rules/sigma').rglob('*.yml'):
    if not str(p.relative_to('/tmp/av/rules/sigma')).startswith('rules'): continue
    try: r = yaml.safe_load(open(p))
    except yaml.YAMLError: continue
    ls = r.get('logsource') or {}
    if ls.get('product') == osname and ls.get('category') in ('process_creation', 'file_event'): sig.append((ls['category'], r))
el = []; bad = 0
for base in f'detection-rules/rules/{osname}', 'detection-rules/rules/cross-platform', f'protections-artifacts/behavior/rules/{osname}', 'protections-artifacts/behavior/rules/cross-platform':
    for p in sorted(pathlib.Path('/tmp/av/rules', base).rglob('*.toml')):
        r = tomllib.load(open(p, 'rb'))['rule']; q = r.get('query'); src = 'endpoint' if 'protections' in base else 'siem'
        if not q: continue
        try:
            if r.get('language', 'eql') == 'kuery': el.append((src, r, 'k', kql.get_evaluator(q.strip())))
            elif r.get('language', 'eql') == 'eql':
                with eql.parser.elasticsearch_syntax, eql.parser.ignore_missing_functions: el.append((src, r, 'e', eql.parse_query(argsfix(re.sub(r'\?(?=[a-zA-Z_])', '', q)))))
            else: bad += 1
        except Exception: bad += 1
print(f'Sigma {len(sig)} rules; Elastic {len(el)}, left out {bad}')
scene, sc, lists = 'before', collections.OrderedDict(), collections.defaultdict(collections.Counter)
def pr(x, cwd=''):
    d = {'executable': x['exe'], 'name': name(x['exe']), 'args': SEP + SEP.join(x['args']) + SEP, 'args_count': len(x['args']), 'command_line': ' '.join(x['args']), 'working_directory': cwd}
    if osname == 'macos': d['code_signature'] = {'exists': True, 'trusted': True, 'signing_id': x.get('signer'), 'team_id': x.get('team')}
    return d
for kind, t, me, a, b in (linux() if osname == 'linux' else macos()):
    if kind == 'exec':
        cl = ' '.join(me['args'])
        if re.match(r'\S*echo SCENE ', cl): scene = cl.split()[-1]; continue
        s = {'Image': me['exe'], 'CommandLine': cl, 'ParentImage': a['exe'], 'ParentCommandLine': ' '.join(a['args']), 'CurrentDirectory': b, 'User': 'me'}
        x = {'host': {'os': {'type': osname}, 'id': 'h'}, 'user': {'id': '501', 'name': 'me'}, 'event': {'category': 'process', 'type': 'start', 'action': 'exec'}, 'process': pr(me, b) | {'parent': pr(a)}}; lists[scene][me['exe']] += 1; k = 'process'
    else:
        s = {'TargetFilename': b, 'Image': me['exe']}; x = {'host': {'os': {'type': osname}, 'id': 'h'}, 'user': {'id': '501', 'name': 'me'}, 'event': {'category': 'file', 'type': 'creation' if a == 'CREATE' else 'change', 'action': 'creation' if a == 'CREATE' else 'modification'}, 'process': pr(me), 'file': {'path': b, 'name': name(b), 'extension': b.rsplit('.', 1)[-1] if '.' in name(b) else ''}}; k = 'file'
    sc.setdefault(scene, []).append((kind, s, eql.Event(k, int(t * 1e7) + 116444736000000000, x)))
for scene, evs in sc.items():
    print(f'\n== {scene}: {len(evs)} events; started: ' + ' '.join(f'{name(k)}:{n}' for k, n in lists[scene].most_common(45)))
    for cat, r in sig:
        try: h = [s for kind, s, _ in evs if (kind == 'exec') == (cat == 'process_creation') and cond(r['detection'], s)]
        except Exception as e: print('  ?', r['title'], e); continue
        if h: print(f"   sigma {r['level']} {r['title']} {len(h)} | {h[0].get('CommandLine', h[0].get('TargetFilename', ''))[:170]!r} < {h[0].get('ParentCommandLine', '')[:90]!r}")
    for src, r, kind, q in el:
        if kind == 'k': g = [e.data for _, _, e in evs if q(e.data)]
        else:
            g = []; en = eql.PythonEngine()
            try: en.add_query(q); en.add_output_hook(lambda o: g.append(o.events[-1].data)); en.stream_events([e for _, _, e in evs])
            except Exception: continue
        if g: print(f"   elastic-{src} {r.get('severity', '-')} {r.get('type', '')} {r['name']} {len(g)} | {g[0]['process']['command_line'][:170]!r} {g[0].get('file', {}).get('path', '')} < {g[0]['process'].get('parent', {}).get('command_line', '')[:80]!r}")
