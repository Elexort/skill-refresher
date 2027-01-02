"""A version younger than the wait lies at the host when the skill is enabled. Then, in the dialogue, it goes into two more programs: which version do they get?"""
# From the root of the checkout: python -X utf8 work/critics/mending/answers/which-version-comes.py ["whole V2" ...]
import sys; sys.path.insert(0, 'tests')
which = sys.argv[1:]; sys.argv = sys.argv[:1]
import test as t
from terminal import row
LM = '.lmstudio/skills'
md = lambda *more: {'SKILL.md': t.md('demo', 'x', *more), 'a.txt': ' '.join(more) or 'first'}
V1, V2, V3 = md(), md('second'), md('second', 'third')
COPIES = {'whole V2': V2, 'whole V1': V1, 'V2 with an edit in SKILL.md': {**V2, 'SKILL.md': V2['SKILL.md'] + 'mine\n'}, 'V2 with an edit in a.txt': {**V2, 'a.txt': 'mine'}, 'only similar': {'SKILL.md': t.md('demo', 'my', 'own', 'text')}}
try:
    for how in which or COPIES:
        for way in 'enabled before', 'all in one':
            h = t.Home()
            r = t.world.repo('maker/skills', t.under('skills/demo', V1), age=100)
            r.push(t.under('skills/demo', V2), ago=40); r.push(t.under('skills/demo', V3), ago=0.5)
            t.world.catalogue = [('demo', 'maker/skills', 7)]
            h.put(t.AGENTS, COPIES[how], 'demo')
            for p in '.claude', '.lmstudio': h.path(p).mkdir()
            if way == 'enabled before':
                out1 = h.do('enable', 'demo') if how != 'only similar' else h.do('enable', 'https://github.com/maker/skills/tree/main/skills/demo')
                out = h.talk('1', row('Install into other'), '1 2', some_unasked=True)
            else:
                out1 = ''
                out = h.talk('1', '1', '1 2', '2', '2', some_unasked=True)
            name = lambda p: next((n for n, v in (('V1', V1), ('V2', V2), ('V3', V3)) if h.has(p, v)), 'none' if not h.path(p, 'demo/SKILL.md').exists() else 'a mix')
            print('=====', how, '|', way, '| code', h.code, '|', {p: name(p) for p in (t.AGENTS, t.CLAUDE, LM)})
            if out1: print('enable said:', out1.strip()[:420])
            tail = str(out).splitlines(); i = max([k for k, l in enumerate(tail) if 'ENABLED' in l and not l.startswith(' ')] or [0])
            print('\n'.join(tail[i:i+4])[:900])
finally:
    t.clean()
