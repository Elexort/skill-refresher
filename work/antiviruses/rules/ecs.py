# Sysmon .evtx of a scene -> ECS-like events, held against Elastic's rules. python3 ecs.py SCENES_DIR
import sys, json, subprocess, re, pathlib, tomllib, collections, datetime, shlex
sys.path[:0] = ['/tmp/av/pylib', '/tmp/av/rules/detection-rules/lib/kql', '/tmp/av/root/usr/lib/python3/dist-packages']
import eql, eql.engine, eql.schema
SEP = '|~|'
LIT = r'"(?:[^"\\\\]|\\\\.)*"'
def argsfix(q):   # a list in ECS, any of whose elements may match: here one string with marks between them
    def one(m):
        op, val = m[3], m[4]
        lits = [l[1:-1] for l in re.findall(LIT, val)]
        if op.startswith('regex'): return m[0]
        r = m[1] + ' : (' + ', '.join('"*' + SEP + l + SEP + '*"' for l in lits) + ')'
        return 'not ' + r if op == '!=' else r
    q = re.sub(r'(?m)//.*$', lambda m: m[0] if '"' in m[0] else '', q)
    return re.sub(r'\b((?:process|Effective_process)(\.parent)?\.args)\s*(:|==|!=|in~?|like~?|regex~?)\s*(\((?:\s|,|/\*.*?\*/|' + LIT + r')*\)|' + LIT + ')', one, q, flags=re.S)
def args(c):
    out, cur, q, any_ = [], '', False, False
    for ch in c or '':
        if ch == '"': q = not q; any_ = True
        elif ch in ' \t' and not q:
            if cur or any_: out.append(cur)
            cur, any_ = '', False
        else: cur += ch
    if cur or any_: out.append(cur)
    return out
name = lambda p: (p or '').replace('/', '\\').rsplit('\\', 1)[-1]
def proc(d, pre=''):
    img, cl = d.get(pre + 'Image') or '', d.get(pre + 'CommandLine') or ''
    p = {'executable': img, 'name': name(img), 'command_line': cl, 'args': SEP + SEP.join(args(cl)) + SEP, 'args_count': len(args(cl)), 'pid': int(d.get(pre + 'ProcessId') or 0), 'entity_id': d.get(pre + 'ProcessGuid') or ''}
    if not pre:
        p['working_directory'] = d.get('CurrentDirectory'); p['pe'] = {'original_file_name': d.get('OriginalFileName')}; p['hash'] = {'sha256': (d.get('Hashes') or '').replace('SHA256=', '').lower()}
        ms = '\\windows\\' in img.lower(); p['code_signature'] = {'trusted': ms, 'exists': ms, 'status': 'trusted' if ms else 'noSignature', 'subject_name': 'Microsoft Windows' if ms else ''}
    return p
def ecs(ev):
    s, d = ev['Event']['System'], ev['Event'].get('EventData') or {}; i = s['EventID']; i = int(i if not isinstance(i, dict) else i['#text'])
    t = s['TimeCreated']['#attributes']['SystemTime']; base = {'host': {'os': {'type': 'windows'}, 'id': 'h'}, 'user': {'name': name(d.get('User')), 'id': 'S-1-5-18' if 'SYSTEM' in str(d.get('User')) else 'S-1-5-21-1-2-3-1001', 'domain': 'pc'}}
    if i == 1: base |= {'event': {'category': 'process', 'type': 'start', 'action': 'start'}, 'process': proc(d) | {'parent': proc(d, 'Parent')}}; k = 'process'
    elif i == 3: base |= {'event': {'category': 'network', 'type': 'start', 'action': 'connection_attempted'}, 'process': proc(d), 'destination': {'ip': d.get('DestinationIp'), 'port': int(d.get('DestinationPort') or 0), 'domain': d.get('DestinationHostname')}, 'network': {'direction': 'egress', 'transport': d.get('Protocol'), 'protocol': ''}, 'source': {'ip': d.get('SourceIp'), 'port': int(d.get('SourcePort') or 0)}}; k = 'network'
    elif i == 7: f = d.get('ImageLoaded'); base |= {'event': {'category': 'library', 'type': 'start', 'action': 'load'}, 'process': proc(d), 'dll': {'path': f, 'name': name(f), 'code_signature': {'trusted': d.get('SignatureStatus') == 'Valid', 'subject_name': d.get('Signature'), 'status': 'trusted' if d.get('SignatureStatus') == 'Valid' else 'noSignature', 'exists': d.get('Signed') in ('true', True)}}, 'file': {'name': name(f), 'path': f}}; k = 'library'
    elif i in (11, 23, 26): f = d.get('TargetFilename') or ''; base |= {'event': {'category': 'file', 'type': 'creation' if i == 11 else 'deletion', 'action': 'creation' if i == 11 else 'deletion'}, 'process': proc(d), 'file': {'path': f, 'name': name(f), 'extension': name(f).rsplit('.', 1)[-1].lower() if '.' in name(f) else '', 'directory': f.rsplit('\\', 1)[0]}}; k = 'file'
    elif i in (12, 13, 14): r = d.get('TargetObject') or ''; base |= {'event': {'category': 'registry', 'type': 'change' if i == 13 else 'creation', 'action': 'modification'}, 'process': proc(d), 'registry': {'path': r, 'value': name(r), 'key': r.rsplit('\\', 1)[0], 'data': {'strings': [str(d.get('Details'))]}}}; k = 'registry'
    elif i == 22: base |= {'event': {'category': 'dns', 'type': 'start', 'action': 'lookup_requested'}, 'process': proc(d), 'dns': {'question': {'name': d.get('QueryName')}}}; k = 'dns'
    else: return
    ts = datetime.datetime.fromisoformat(t.replace('Z', '+00:00')); return eql.Event(k, int(ts.timestamp() * 1e7) + 116444736000000000, base)
def events(f):
    for l in subprocess.run(['/tmp/av/evtx_dump', '-o', 'jsonl', '--dont-show-record-number', str(f)], capture_output=True, text=True, errors='replace').stdout.splitlines():
        try: e = ecs(json.loads(l))
        except (ValueError, KeyError): continue
        if e: yield e
def rules():
    for base in 'detection-rules/rules/windows', 'detection-rules/rules/cross-platform', 'protections-artifacts/behavior/rules/windows', 'protections-artifacts/behavior/rules/cross-platform':
        for f in sorted(pathlib.Path('/tmp/av/rules', base).rglob('*.toml')):
            d = tomllib.load(open(f, 'rb')); r = d['rule']; yield ('endpoint' if 'protections' in base else 'siem'), f.name, r, d
if __name__ == '__main__':
    cfg = {'allow_any': True}; ok, bad, kq = [], collections.Counter(), []
    import kql
    for src, f, r, d in rules():
        q, lang = r.get('query'), r.get('language', 'eql')
        if not q: continue
        if lang == 'kuery':
            try: kq.append((src, f, r, kql.get_evaluator(q.strip())))
            except Exception as e: bad['kuery ' + type(e).__name__] += 1
            continue
        if lang != 'eql': bad[lang] += 1; continue
        q = re.sub(r'\?(?=[a-zA-Z_])', '', q)   # optional fields
        q = argsfix(q)
        try:
            with eql.parser.elasticsearch_syntax, eql.parser.ignore_missing_functions: p = eql.parse_query(q)
            eng = eql.PythonEngine(); ok.append((src, f, r, p))
        except Exception as e: bad['eql ' + type(e).__name__] += 1; bad_ex = (f, str(e)[:200])
    [print('not parsed:', x, file=sys.stderr) for x in []]; print('rules', len(ok), 'kuery', len(kq), 'left out', dict(bad), file=sys.stderr)
    for scene in sorted(pathlib.Path(sys.argv[1]).iterdir()):
        ev = list(events(scene / 'sysmon.evtx')); print(f'\n== {scene.name}: {len(ev)} events', flush=True); hits = collections.defaultdict(list)
        for src, f, r, p in ok:
            eng = eql.PythonEngine(); got = []
            try: eng.add_query(p); eng.add_output_hook(lambda o, got=got: got.append(o)); eng.stream_events(ev)
            except Exception as e: continue
            if got: hits[(src, r.get('severity', '-'), r['name'])] = got
        for src, f, r, e in kq:
            got = [x for x in ev if e(x.data)]
            if got: hits[(src + ' ' + r.get('type', ''), r.get('severity', '-'), r['name'])] = got
        for k, g in sorted(hits.items()):
            o = g[0]; x = (o.events[-1] if hasattr(o, 'events') else o).data; print('  ', *k, len(g), '|', (x['process'].get('command_line') or x['process']['executable'])[:150], '|', (x.get('file') or x.get('registry') or x.get('destination') or {}).get('path', ''))
