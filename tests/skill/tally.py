import json, re, sys, collections, pathlib
h = pathlib.Path(__file__).resolve().parent.parent.parent / 'local' / 'skill'; key = json.loads((h/'key.json').read_text()); ids = json.loads((h/'sheet.json').read_text()); marks = json.loads((h/'marks.json').read_text())
T = collections.defaultdict(collections.Counter); odd = []; look = collections.Counter()
for k, c in ids.items():
    sit, wave, i = k.split('.'); v = key[c]; m = marks.get(f'{sit}.{wave}', {}).get(i, 'R')
    if f'{sit}.{wave}' not in marks and len(sys.argv) < 2: pass
    T[v['text'], v['model']][m] += 1; T[v['text'], 'all'][m] += 1
    if m != 'R': odd.append((v['text'], v['model'], sit, m, c))
for k in sorted(T): print(k, dict(T[k]), 'of', sum(T[k].values()))
for o in sorted(odd): print(*o)
