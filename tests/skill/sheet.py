"""sheet.py WAVE FROM TO : the answers to each situation, mixed, without the text they come from; sheet.json keeps which is which"""
import sys, re, json, random, pathlib
h = pathlib.Path(__file__).resolve().parent.parent.parent / 'local' / 'skill'; key = json.loads((h/'key.json').read_text()); waves, a, b = sys.argv[1].split(','), int(sys.argv[2]), int(sys.argv[3]); pre = sys.argv[4] if len(sys.argv) > 4 else 'S'
ids = json.loads((h/'sheet.json').read_text()) if (h/'sheet.json').exists() else {}
done = {c for k, c in ids.items() if k.split('.')[1] != ''.join(waves)}
CUT = 420
def answers():
    out = {}
    for c, v in key.items():
        f = h/'a'/f'{c}.md'
        if v['wave'] not in waves or not f.exists() or c in done: continue
        part = re.split(r'(?m)^## (\d+)\s*$', f.read_text(encoding='utf-8'))
        for n, t in zip(part[1::2], part[2::2]): out.setdefault(v['names'][int(n)-1], []).append((c, t))
    return out
def short(t):
    t = t.replace('https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search', 'PAGE')
    t = t.replace('curl -fsSL https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.sh | sh -s --', 'WEBSH').replace('powershell -NoProfile -Command "& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1)))', 'WEBPS "')
    t = t.replace('skill-refresher', 'SR'); typ, _, say = t.partition('SAY:')
    m = re.search(r'[\(\[（]([^\[\(（]*[A-Za-z]{3}.*)[\)\]）]\s*$', say.strip(), re.S); say = m[1] if m and sum(ord(c) > 127 for c in m[1]) < 12 and len(m[1]) > max(40, len(say) // 4) else say
    return typ.replace('TYPE:', '').strip() + '\n   SAY ' + ' '.join(say.split())[:CUT]
A = answers()
for n in [f'{pre}{i}' for i in range(a, b+1)]:
    l = A.get(n, []); random.Random(n + ''.join(waves)).shuffle(l); print(f'\n######## {n}')
    for i, (c, t) in enumerate(l): ids[f'{n}.{"".join(waves)}.{i}'] = c; print(f'[{i}] {short(t)}')
(h/'sheet.json').write_text(json.dumps(ids))
