"""Names of variables that one function spoils for another.

The sh script has no local variables. overwritten finds every function that reads a one-letter name after calling another that sets it: it reads
what the other has left there. So a result goes from one function to another under a longer name only, and those are not looked at. A
rough reading of the text, enough for the manner this script is written in; it does not see a name that is set anew only sometimes.

In PowerShell whatever a function calls sees the function's own variables before those of the script, whatever the case of the letters. hidden finds
every function that has a parameter or sets a variable with the name of a constant, or of what the start of the script sets for the functions. It
takes an apostrophe inside double quotes for the beginning of a string, so what follows it on the line may escape it.

The sh of macOS, bash 3.2, takes the ) of a pattern of case for the end of $( ), unless the pattern has its opening bracket too. unopened finds those.
Its awk takes no comparison in a print but between brackets, for there a > is where to print to. compared finds those.
And every awk takes a ++ between two names for the first one's: print n ++i is n++ i. joined finds those.

wide finds the lines that are too long to be read.

leaving finds what stands behind a | in sh and may leave before it has read all: grep -q, head, cmp, read, an awk with an exit, a loop or a block with a break,
a return or an exit. It does not look into the functions that stand there.
Whoever still writes to it complains, where SIGPIPE is ignored.

past finds what writes to the screen by a way of its own: whatever the dialogue has not counted spoils the erasing of the question before. A plain
echo in sh it cannot tell from one whose words are caught: that one spoils the screens that terminal.py looks at."""
import re

WIDTH = 160


def blank(text):
    return re.sub(r'[^\n]', ' ', text)


def read(s):
    """The text twice, in the same length: without comments and what stands between single quotes, which is awk; and only the
    commands of the shell itself: without what is quoted at all, and what stands in $( ), where nothing changes anything outside. And
    where in $( ) a pattern of case has no opening bracket, and what stands between single quotes."""
    whole, outer, bare, quoted, i = [], [], [], [], 0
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
            quoted.append((i + 1, j - 1))
        elif s[i] == '#' and s[i - 1] in ' \t\n;':
            j, keep = s.index('\n', i), False
        elif s[i] == '(':
            top[1] += 1
        elif s[i] == ')' and top[2] and top[2][-1] == top[1]:   # it ends a pattern of case
            if inside:
                bare.append(i)
        elif s[i] == ')':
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
        outer.append(s[i:j] if keep and not inside and not double else re.sub(r'[^\n]', '\1', s[i:j]) if keep or s[i] == '"' else blank(s[i:j]))
        i = j
    return ''.join(whole), ''.join(outer), bare, quoted


def overwritten(text):
    whole, outer, *_ = read(text)
    bodies = {m[1]: m.span(2) for m in re.finditer(r'(?m)^([a-z_]\w*)\(\) ([{(](?:.*[})] *$|[\s\S]*?^[})]))', outer)}
    sets, calls, loops = {}, {}, {}
    for f, span in bodies.items():
        sets[f] = [(m.start(), v) for m in re.compile(r'(?<![\w$./{-])(?<!-v )([a-z])=|\bread -r ([\w ]+)|\bfor ([a-z]) in\b').finditer(outer, *span)
                   for v in (m[1] or m[3] or m[2]).split() if len(v) == 1 and v != '_']
        calls[f] = [(m.start(1), m[1]) for m in re.compile(r'(?:[;&|{!)\n]|\b(?:do|then|else|if|elif|while|until))\s*(?:\w+=\S*\s+)*(?!(?:if|elif|while|until|then|do|else)\b)([a-z_]\w*)(?=[\s;])').finditer(outer, *span)
                    if m[1] in bodies and m[1] != f and outer[bodies[m[1]][0]] != '(']   # one in ( ) is a process of its own
        loops[f], begun = [], []
        for m in re.compile(r'(?:[;&|{!)\n]|\b(?:do|then|else))\s*(while|until|for)\b|\bdone\b').finditer(outer, *span):
            if m[1]:
                begun.append(m.start(1))
            else:
                loops[f].append((begun.pop(), m.start()))

    def every(f, seen):
        return {v for _, v in sets[f]}.union(*(every(g, seen | {g}) for _, g in calls[f] if g not in seen))

    def reads(v, start, end):   # is it read there before it is set anew? What it is set to may read it too
        again = re.compile(rf'(?<![\w$./{{-])(?<!-v ){v}=|\bread -r [\w ]*(?<!\w){v}\b|\bfor {v} in\b').search(whole, start, end)
        if again:
            own = outer[again.start()] == v   # "n=$((n + 1))", and not in $( )
            end = re.compile(r'\S*').match(outer, again.start()).end() if own else again.end()
        part = whole[start:end]
        return re.search(rf'\$\{{?{v}\b', part) or any(re.search(rf'(?<![\w$]){v}\b', m[1]) for m in re.finditer(r'\$\(\((.*?)\)\)', part))
    for f, (_, end) in bodies.items():
        for at, g in calls[f]:
            for v in sorted(every(g, {f, g})):
                found = reads(v, re.compile(r'[;&|\n]').search(outer, at).start(), end)   # not its own arguments: they are read before it runs
                for a, z in loops[f]:   # and in the next round
                    if a < at < z and not found and not any(w == v and at < p < z for p, w in sets[f]):
                        found = reads(v, a, at)
                if found:
                    yield f'{f}, line {outer.count(chr(10), 0, at) + 1}: {g} overwrites ${v}'


def kept(text):
    """What a function has left for itself: a variable that it reads before it sets it, and that nobody else ever sets. So nobody clears it either, and
    the second attempt of a run, in the same process, finds what the first has left."""
    whole, outer, *_ = read(text)
    bodies = {m[1]: m.span(2) for m in re.finditer(r'(?m)^([a-z_]\w*)\(\) ([{(](?:.*[})] *$|[\s\S]*?^[})]))', outer)}
    sets = {}
    for m in re.finditer(r'(?<![\w$./{-])(?<!-v )([a-z]\w*)=|\bread -r ([\w ]+)|\bfor (\w+) in\b', whole):
        for v in (m[1] or m[2] or m[3]).split():
            sets.setdefault(v, []).append(m.start())
    for v, places in sets.items():
        for f, (start, end) in bodies.items():
            if all(start < p < end for p in places) and (m := re.search(rf'\$\{{?{v}\b', whole[start:places[0]])):
                yield f'{f}, line {text.count(chr(10), 0, start + m.start()) + 1}: ${v} is what the last call has left'


def unopened(text):
    for at in read(text)[2]:
        yield f'line {text.count(chr(10), 0, at) + 1}: {text[text.rfind(chr(10), 0, at) + 1:at + 1].strip()}'


def leaving(text):
    whole, _, _, quoted = read(text)
    goes = r'\b(break|return|exit)\b'
    for m in re.finditer(r'(?<!\|)\|(?!\|)\s*((?:[({]\s*|\w+=\S*\s+)*)(\w*)', whole):
        at, word, rest = m.start(), m[2], whole[m.end():]
        command = re.match(r'(?:\\\n|[^|;&)\n])*', rest)[0]   # with what it is told, up to the next one
        if '{' in m[1] or '(' in m[1]:   # a block: up to its end
            depth, end = 1, 0
            for b in re.finditer(r'[(){}]', rest):
                depth += 1 if b[0] in '({' else -1
                if not depth:
                    end = b.start()
                    break
            left = word in ('head', 'cmp', 'read') or bool(re.search(goes, rest[:end]))
        elif word == 'while':
            depth, left = 1, False
            for w in re.finditer(r'\b(while|until|for (?=\w+(?: in\b|; *do))|done)', rest):
                depth += -1 if w[1] == 'done' else 1
                if not depth:
                    left = bool(re.search(goes, rest[:w.start()]))
                    break
        elif word == 'grep':
            left = bool(re.search(r' (-[a-zA-Z]*[qlm]|--(quiet|silent|max))', command))
        elif word in ('awk', 'sed'):   # what it is told in quotes. An exit at the END of awk does no harm: by then it has read all
            said = next((text[x:y] for x, y in quoted if x > m.end() and not re.search(r'(-F|-v \w+=) *$', whole[m.end():x - 1])), '')
            left = bool(re.search(r'\bexit\b', re.split(r'\bEND\b', said)[0]) if word == 'awk' else re.search(r'(^|[0-9$/;{]) *q *($|[;}])', said))
        else:
            left = word in ('head', 'cmp', 'read')
        if left:
            yield f'line {text.count(chr(10), 0, at) + 1}: {text[at:text.index(chr(10), at)][:80]}'


def compared(text):
    for start, end in read(text)[3]:
        awk = re.sub(r'"(?:[^"\\]|\\.)*"|(?<=[(,~!&|{;])( *)/(?:[^/\\\n]|\\.)+/', lambda m: blank(m[0]), text[start:end])   # without its strings and patterns
        for m in re.finditer(r'\bprintf?\b', awk):
            depth = 0
            for sign in re.finditer(r'[()\[\];}\n]|[=!<>]=|<', awk[m.end():]):
                if sign[0] in '([':
                    depth += 1
                elif sign[0] in ')]':
                    depth -= 1
                elif not depth and sign[0] in ';}\n':
                    break
                elif not depth:
                    n = text.count('\n', 0, start + m.start()) + 1
                    yield f'line {n}: {text.split(chr(10))[n - 1].strip()[:120]}'
                    break
                if depth < 0:
                    break


def joined(text):
    for start, end in read(text)[3]:
        awk = re.sub(r'"(?:[^"\\]|\\.)*"', lambda m: '"' * len(m[0]), text[start:end])
        for m in re.finditer(r'[\w\])] +\+\+[A-Za-z_]', awk):
            n = text.count('\n', 0, start + m.start()) + 1
            yield f'line {n}: {text.split(chr(10))[n - 1].strip()[:120]}'


def wide(text):
    """Lines of more letters than that. A text to people is one line, however long: it is known by four plain words in a row. A comment is none, it
    belongs above the line."""
    for n, line in enumerate(text.split('\n'), 1):
        code = re.sub(r'(^|\s)#(?!!) .*', '', line)
        if len(line) > WIDTH and (len(code) <= WIDTH or not re.search(r"[a-z']+(?: [a-z']+){3}", code)):
            yield f'line {n}, {len(line)} letters: {line.strip()[:60]}'


# who may write to the screen itself; everybody else says, notes or asks
WRITERS = {'say', 'show', 'ask', 'remark', 'screen_off', 'busy', 'calm', 'wipe', 'read_line',
           'Write-Out', 'Write-Screen', 'Write-Remark', 'Show-Question', 'Show-Busy', 'Hide-Busy', 'Stop-Screen', 'Clear-Question', 'Read-Keys',
           'copy_away', 'Get-Starter'}   # the words of the one are caught, the other writes a script of its own


def twice(text):
    """Of two functions with one name the later takes the place of the other, and nobody says so."""
    names = re.findall(r'(?m)^ *(\w+)\(\) *[{(]', text) or [n.lower() for n in re.findall(r'(?m)^ *function ([\w-]+)', text)]   # "function" is awk's in sh
    return sorted({n for n in names if names.count(n) > 1})


def past(text):
    text = re.sub(r'(?m)(^|[ \t;])#(?![!}]).*', '', text)
    f = ''
    for n, line in enumerate(text.split('\n'), 1):
        if m := re.match(r'(?:function )?([\w-]+)(?:\(\))? *(?:\(.*\) *)?[{(]', line):
            f = m[1]
        if f not in WRITERS and re.search(r'(?:^|[|;&{(]|\b(?:then|do|else)\b) *show\b|> ?/dev/(?:tty|stdout|stderr)|(?:^|[|;&{(]|\b(?:then|do|else)\b) *(?:echo|cat|printf|note)\b[^|]*>&2'
                                             r'|\[Console\]::(?:Out\.|Error\.)?Write|\$Host\.UI\.Write|\bWrite-(?:Host|Screen|Warning|Output|Error)\b|\bOut-(?:Host|Default)\b|\s-OfQ', line) \
                and not line.startswith('$Frame =') and ': PowerShell is restricted' not in line:   # what Show-Busy draws, and what is said where nothing else of the script can be used
            yield f'{f}, line {n}: {line.strip()[:120]}'
        if re.match(r'[})]', line) or re.search(r'[})] *$', line) and not line.startswith(' '):
            f = ''


def hidden(text):
    text = re.sub(r"(?m)@'\n[\s\S]*?^'@|'[^'\n]*'|(?:(?<=\s)|^)#.*", lambda m: blank(m[0]), text)
    functions = list(re.finditer(r'(?m)^function ([\w-]+)(.*\{.*\} *$|[\s\S]*?^\})', text))
    rest = ''.join(text[a:b] for a, b in zip([0] + [f.end() for f in functions], [f.start() for f in functions] + [len(text)]))

    def sets(part):
        of_lists = re.finditer(r'((?:\$\w+, *)+\$\w+) *=(?!=)', part)
        return {v.lower() for v in re.findall(r'(?<![\w`])\$(\w+) *(?:[-+*/]?=|\+\+|--)', part) + re.findall(r'\bforeach *\(\$(\w+) in\b', part)
                + [v for m in of_lists for v in re.findall(r'\w+', m[1])]
                + [v for m in re.finditer(r'(?i:\bparam\s*|\bfunction [\w-]+ *)\(((?:[^()]|\([^()]*\))*)\)', part) for v in re.findall(r'(?:^|[,\]])\s*\$(\w+)', m[1])]}
    own = []
    for f in functions:
        head = re.match(r' *\(((?:[^()]|\([^()]*\))*)\) *\{', f[2])
        own.append((f[1], sets(f[2]) | {v.lower() for v in re.findall(r'(?:^|[,\]]) *\$(\w+)', head[1] if head else '')}, {v.lower() for v in re.findall(r'\$\{?(\w+)', f[2])}))
    shared = {v.lower() for v in re.findall(r'(?m)^\$(\w+) *=', rest)} | {v for v in sets(rest) if any(v in read and v not in has for _, has, read in own)}
    for f, has, _ in own:
        for v in sorted(has & shared - {'erroractionpreference'}):   # that one is meant for what is called
            yield f'{f} hides ${v}'
    keys = {}   # a hashtable does not tell NowHere from Nowhere
    for table, key in re.findall(r'\$([GX])\.(\w+)', text):
        keys.setdefault((table, key.lower()), set()).add(key)
    for (table, _), written in keys.items():
        if len(written) > 1:
            yield f'${table} has one key for {" and ".join(sorted(written))}'


def said(text):
    """What a script says to people: every stretch of plain words that no value interrupts, sentence by sentence, from three words on. A rough reading of
    either script, enough to hold one against the other: a piece of code that passes for words stands in the list of those that differ."""
    text = re.sub(r'(?m)(^|[ \t;])#(?![!}]).*', '', text).replace("''", "'").replace('`n', '\n')
    text = re.sub(r"""@'\n[\s\S]*?\n'@|@"\n[\s\S]*?\n"@|<<END[\s\S]*?\nEND\n|(?m:^(?:OWN|ALSO)="$)[\s\S]*?\n"\n""", '\n', text)
    found = set()
    for t in re.split(r"""\$?{|["\n}|\\`\[\]]|\$\((?:[\w-]+\)?)?|\$(?:\d|[\w.]+)|\w+:[-+]|\)\)+|(?<!\w)'|'(?!\w)|;;|&&|(?<=[.:;?]) """, text):
        t = re.sub(r'^\w+\) ', '', ' '.join(t.split())).strip(' ,.:;()')
        if len(re.findall(r"(?:^| )[A-Za-z'][a-z']*(?=[ ,:)]|$)", t)) > 2 and re.fullmatch(r"[\w ,.:;()'/?!-]+", t) \
                and not re.search(r'(^| )(-[a-z]\w*|in|do|done|fi|then|cp|trap|for \w|\?)$|^(for|while|until|if|elif|else|foreach|do|then|read|print|case|return|dir|cat|local|many|echo|[A-Z]\w+-[A-Z]\w+|(?:[a-z]+ )?in|function|name|stty|\w+:\w*\)) ', t):
            found.add(t)
    return found


if __name__ == '__main__':
    import sys
    for script in sys.argv[1:]:
        text = open(script, encoding='utf-8').read()
        print('\n'.join([*(hidden(text) if script.endswith('.ps1') else [*overwritten(text), *kept(text), *unopened(text), *compared(text), *joined(text)]), *wide(text), *past(text)]))
