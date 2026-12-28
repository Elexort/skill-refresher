# The 202 cases of mechanisms/measure as input for run.py: python -X utf8 cases.py > FILE, in local/measure of the main checkout.
import json, os, sys
OUT = sys.stdout; sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../mechanisms/measure')); sys.argv = ['x', 'ways9.json', 'ways10.json']
import choose as c
def agree(P, k): P = c.month(P); a, b = c.oldest(P, 'l', k), c.oldest(P, 'L', k); return a if c.same(a, b) else None
R = []
for k in (0, -1):
    for x in c.R:
        if k and len(x['hashes']) < 2: continue
        a = c.run(agree, x, k); near, P = c.pool(x, k)
        R.append(dict(name=x['name'], k=k, home=x['home'], hash=x['hashes'][k], right=sorted(c.right(x)), expected=a and a['repo'], linked=[y['repo'] for y in near],
                      proved=[dict(repo=y['repo'], path=y['path'], fork=y['fork'], L=round(y['age']['L'], 2), l=y['age']['l'][k] and round(y['age']['l'][k], 2), born=round(y['age']['repo'], 1), old=y['old'], installs=y['installs'], stars=y['stars'])
                              for y in sorted(P, key=lambda y: -(y['age']['L'] or 0))]))
json.dump(R, OUT, indent=1)
