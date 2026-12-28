"""The sh script has no local variables. Finds every function that sets a one-letter name, calls another that sets it too, and reads
it afterwards: it reads what the other has left there. A rough reading of the text, enough for the manner this script is written in."""
import re


def blank(text):
    return re.sub(r'[^\n]', ' ', text)


def read(s):
    """The text twice, in the same length: without comments and what stands between single quotes, which is awk; and only the
    commands of the shell itself: without what is quoted at all, and what stands in $( ), where nothing changes anything outside."""
    whole, outer, i = [], [], 0
    levels = [[False, 0, []]]   # one for each open $( ): between double quotes?, open brackets, those at which a case began
    while i < len(s):
        top = levels[-1]
        double, inside = top[0], len(levels) > 1
        j, keep = i + 1, True
        if s[i] == '\\':
            j, keep = i + 2, False
        elif s[i] == '"':
            top[0], keep = not double, False
        elif s.startswith('$(', i):
            levels.append([False, 1, []])
            j, inside = i + 2, True
        elif double:
            pass
        elif s[i] == "'":
            j, keep = s.index("'", i + 1) + 1, False
        elif s[i] == '#' and s[i - 1] in ' \t\n;':
            j, keep = s.index('\n', i), False
        elif s[i] == '(':
            top[1] += 1
        elif s[i] == ')' and not (top[2] and top[2][-1] == top[1]):   # else it ends a pattern of case
            top[1] -= 1
            if inside and not top[1]:
                levels.pop()
        elif m := re.compile(r'(?<![\w$./{-])\w+').match(s, i):
            j = m.end()
            if m[0] == 'case':
                top[2].append(top[1])
            elif m[0] == 'esac':
                top[2].pop()
        whole.append(s[i:j] if keep else blank(s[i:j]))
        outer.append(s[i:j] if keep and not inside and not double else blank(s[i:j]))
        i = j
    return ''.join(whole), ''.join(outer)


def overwritten(text):
    whole, outer = read(text)
    bodies = {m[1]: m.span(2) for m in re.finditer(r'(?m)^([a-z_]\w*)\(\) ([{(](?:.*[})] *$|[\s\S]*?^[})]))', outer)}
    sets, calls = {}, {}
    for f, span in bodies.items():
        sets[f] = [(m.start(), v) for m in re.compile(r'(?<![\w$./{-])(?<!-v )([a-z])=|\bread -r ([\w ]+)|\bfor ([a-z]) in\b').finditer(outer, *span)
                   for v in (m[1] or m[3] or m[2]).split() if len(v) == 1 and v != '_']
        calls[f] = [(m.start(1), m[1]) for m in re.compile(r'(?:[;&|{!\n]|\b(?:do|then|else|if|while|until))\s*([a-z_]\w*)(?=[\s;])').finditer(outer, *span)
                    if m[1] in bodies and m[1] != f]

    def every(f, seen):
        return {v for _, v in sets[f]}.union(*(every(g, seen | {g}) for _, g in calls[f] if g not in seen))
    for f, (_, end) in bodies.items():
        for at, g in calls[f]:
            for v in sorted(every(g, {f, g}) & {v for p, v in sets[f] if p < at}):
                after = re.compile(r'[;&|\n]').search(outer, at).start()   # its own arguments are read before it runs
                if re.compile(rf'\$\{{?{v}\b').search(whole, after, min((p for p, w in sets[f] if w == v and p > after), default=max(end, after))):
                    yield f'{f}, line {outer.count(chr(10), 0, at) + 1}: {g} overwrites ${v}'


if __name__ == '__main__':
    import sys
    print('\n'.join(overwritten(open(sys.argv[1], encoding='utf-8').read())))
