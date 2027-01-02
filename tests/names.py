"""Names of variables and of files that one function spoils for another.

The sh script has no local variables. overwritten finds every function that reads a name after calling another that sets it: it reads what the other
has left there. Of a one-letter name that is always so, for a result goes from one function to another under a longer name only. Of a longer name it is
so where the function has set it itself before the call, unless the other one is there to set it: those places stand in NAMES. rewritten does the same
for the files of $T, by which the functions hand lists to each other, and FILES has the meant places. A new place is a fault of that kind until somebody
has looked: then the name gets another one, or the place a line in the list. A rough reading of the text, enough for the manner this script is written
in; it does not see a name that is set anew only sometimes, nor that the parts of a pipe are processes of their own, nor a file whose name is a value:
load writes the lists of a state, dir and had among them, as "$T/$k".

In PowerShell whatever a function calls sees the function's own variables before those of the script, whatever the case of the letters. hidden finds
every function that has a parameter or sets a variable with the name of a constant, or of what the start of the script sets for the functions. It
takes an apostrophe inside double quotes for the beginning of a string, so what follows it on the line may escape it.
And -and does not bind more than -or there: "a -or b -and c" is "(a -or b) -and c". mixed finds an -and behind an -or without brackets between them.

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
# The places that are so on purpose, "function callee name ...". What is more than that is looked at: the name gets another one, or the place its line
# here. A loop over the skills or their sources, and a callee whose job it is to set the name or to write the file. In two the callee stands in a pipe, and
# so in a process of its own, which the reading does not see: go_on's "at" with clear_beside and write_note.
NAMES = """
by_log pass_over tries
candidates web limit
carry_out can why
choose by_log fork_won untold
deleted find_now cut_short
enable_all as_it_was skill
enable_all enable_for_all failed result skill
enable_all one_of_many skill
enable_all take_up skill
enable_it change_source until_now was_days
enable_it ready refused
enable_many enable_one_of_many stopped_by
enable_many one_of_many skill
enable_many sort_unclear stopped_by
enable_many take_up skill
exchange go_on by
files_of_rivals just_so file
find_given moved there
find_sources from_record elsewhere gone_from other_one
find_sources from_search doubt gone_from
find_sources went_silent silent_at silent_why
go_on clear_beside at
go_on move_away at why
go_on write_note at
go_on_all go_on came
gone_before unusual_places not_asked
in_place make_known lines_in
learn find_now commit entry
learn lain commit
learn touch_of entry
move_away send_away said
name_new enabled_from skill
name_new enabled_there skill
name_new moved there
name_new moved_to_it skill
name_new under_another_name path
moment list fetched
pull go_to again why
renew current commit
renew lain commit
reply read_line line
set_source find_given wrong
set_source offers found
settled about repo
settled take born repo
sift hush limit
sift in_past hit
sift locate limit path
sift other_folders limit path
sift proved limit
sort_unclear enable_one_of_many result
sort_unclear offers found
sort_unclear take_up skill
survey yields real
talk enable_many count
talk name_left left_out
talk one_enabled skill
what_it_has author_ever from in
what_it_has from_gh its_base
what_it_has proved from
"""
FILES = """
ask_where under under
by_log first_fork proved
by_log gone_before pool
by_log pass_over pool
by_log young_branch pool remade
change_source goes_over over
enable_it first_look dir not_sure
enable_it learn dir
enable_it settle dir
find_given moved ranked
first_look strayed edit in_use
first_look what_it_has edit
go_on_all finish did mixed
go_on_all mend did mixed
goes_over lets_go over
gone_before join_gone joint
had_it other_format sha256
look_again find_sources own_copies
moved by_name both
moved equals both
moved newcomers both
name_new enabled_there now
name_new goes_by_folder now
name_new moved now
name_new moved_to_it now
search had_it maybe
search read_ahead maybe
set_source row rows
settle prepare had
several_picked where_else wanted
strayed never_had edits_here
survey yields gives
talk everyone picked
targets copies_beside copies notes
to_choose_from enabled_from_here names
what_it_has spans spans
what_it_has try try
"""


def unmeant(found, meant):
    """What of the places found has no line in the list, and what the list has that is not found any more: a line that stays would hide the next fault."""
    listed = {f'{f} {g} {v}' for f, g, *of in map(str.split, meant.strip().split('\n')) for v in of}
    there = {' '.join(re.fullmatch(r'(\w+), line \d+: (\w+) \w+ \$(?:T/)?(\w+)', w).groups()): w for w in found}
    return [w for k, w in there.items() if k not in listed] + [f'{k}: is in the list, but no longer found' for k in sorted(listed - set(there))]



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


FUNCTION = r'(?m)^([a-z_]\w*)\(\) ([{(](?:.*[})] *$|[\s\S]*?^[})]))'
CALL = r'(?:[;&|{!)\n]|\b(?:do|then|else|if|elif|while|until))\s*(?:\w+=\S*\s+)*(?!(?:if|elif|while|until|then|do|else)\b)([a-z_]\w*)(?=[\s;])'
INNER = r'\$\(\s*(?:\w+=\S*\s+)*([a-z_]\w*)(?=[\s;)])'   # the first in $( ), whatever it does to files stays


def around(text, span):
    """The loops in this stretch of the text: (where one begins, where it ends)"""
    loops, begun = [], []
    for m in re.compile(r'(?:[;&|{!)\n]|\b(?:do|then|else))\s*(while|until|for)\b|\bdone\b').finditer(text, *span):
        if m[1]:
            begun.append(m.start(1))
        else:
            loops.append((begun.pop(), m.start()))
    return loops


def spoiled(text, shown, bodies, calls, loops, changes, reads, first):
    """Where a function calls another that changes something of its own, and reads it after that, or in the next round of a loop. changes: {function:
    [(where, what)]}. reads(what, start, end): is it read there before it is set anew? first(what): is it only then the function's own, if it has set
    it before the call or in the loop around it?"""
    def every(f, seen):
        return {v for _, v in changes[f]}.union(*(every(g, seen | {g}) for _, g in calls[f] if g not in seen))
    for f, (_, end) in bodies.items():
        for at, g in calls[f]:
            for v in sorted(every(g, {f, g})):
                inside = [(a, z) for a, z in loops[f] if a < at < z]
                if first(v) and not any(w == v and (p < at or any(a < p < z for a, z in inside)) for p, w in changes[f]):
                    continue
                found = reads(v, re.compile(r'[;&|\n]').search(shown, at).start(), end)   # not its own arguments: they are read before it runs
                for a, z in inside:   # and in the next round
                    if not found and not any(w == v and at < p < z for p, w in changes[f]):
                        found = reads(v, a, at)
                if found:
                    yield f, text.count('\n', 0, at) + 1, g, v


def overwritten(text):
    whole, outer, *_ = read(text)
    outer = re.sub(r'\bdd [^;&|)\n]*', lambda m: blank(m[0]), outer)   # count=1 there is no variable
    bodies = {m[1]: m.span(2) for m in re.finditer(FUNCTION, outer)}
    sets, calls, loops = {}, {}, {}
    for f, span in bodies.items():
        sets[f] = [(m.start(), v) for m in re.compile(r'(?<![\w$./{-])(?<!-v )([a-z]\w*)=|\bread -r ([\w ]+)|\bfor (\w+) in\b').finditer(outer, *span)
                   for v in (m[1] or m[3] or m[2]).split() if v != '_']
        calls[f] = [(m.start(1), m[1]) for m in re.compile(CALL).finditer(outer, *span)
                    if m[1] in bodies and m[1] != f and outer[bodies[m[1]][0]] != '(']   # one in ( ) is a process of its own
        loops[f] = around(outer, span)

    def reads(v, start, end):   # what it is set to may read it too
        again = re.compile(rf'(?<![\w$./{{-])(?<!-v ){v}=|\bread -r [\w ]*(?<!\w){v}\b|\bfor {v} in\b').search(whole, start, end)
        if again:
            own = outer[again.start()] == v[0]   # "n=$((n + 1))", and not in $( )
            end = re.compile(r'\S*').match(outer, again.start()).end() if own else again.end()
        part = whole[start:end]
        return re.search(rf'\$\{{?{v}\b', part) or any(re.search(rf'(?<![\w$]){v}\b', m[1]) for m in re.finditer(r'\$\(\((.*?)\)\)', part))
    for f, line, g, v in spoiled(text, outer, bodies, calls, loops, sets, reads, lambda v: len(v) > 1):
        yield f'{f}, line {line}: {g} overwrites ${v}'


def rewritten(text):
    """The same for the files of $T. A function writes one by > or >>, as the goal of mv, cp or curl, or by naming it to another where that one writes
    to what it is told, under the name $1 or under one that it has given to it."""
    whole, outer, *_ = read(text)
    bodies = {m[1]: m.span(2) for m in re.finditer(FUNCTION, outer)}
    calls = {f: sorted((m.start(1), m[1]) for one in (CALL, INNER) for m in re.compile(one).finditer(whole, *span) if m[1] in bodies and m[1] != f)
             for f, span in bodies.items()}
    loops = {f: around(outer, span) for f, span in bodies.items()}
    name = r'\$T/(\w+)(?![\w.$/])'   # a name that has more to it, by a value, is one file for each: not looked at
    goal = rf'(?<![<0-9&])>\s*"?TO|\b(?:mv|cp)(?: -\w+)* [^\n;&|]*? "?TO"? *(?=$|[;&|\n)}}>])|-[oD] +"?TO'
    told = {}   # for each function the arguments that it writes to: {which: is what was there lost?}
    for f, span in bodies.items():
        told[f] = {}
        of = {m[1]: m[2] for m in re.compile(r'(?<![\w$])([a-z]\w*)=\$(\d)(?!\w)').finditer(whole, *span)}   # under what name it has an argument
        for m in re.compile(goal.replace('TO', r'\$(\d|(?:%s)\b)' % '|'.join(of or ['(?!)'])), re.M).finditer(whole, *span):
            to = next(n for n in m.groups() if n)
            n = int(of.get(to, to))
            first = re.compile(rf'\${to}\b').search(whole, *span)   # lost, if that is where it is written over
            told[f][n] = m.start() <= first.start() < m.end() and not whole[:m.start()].endswith('>') or told[f].get(n, False)
    writes, anew = {}, set()   # anew: where a file is named to be written from its beginning
    for f, span in bodies.items():
        writes[f] = []
        for m in re.compile(goal.replace('TO', name), re.M).finditer(whole, *span):
            i = next(i for i in range(1, 4) if m[i])
            writes[f].append((m.start(), m[i]))
            if not whole[:m.start(i)].rstrip('"').removesuffix('$T/').rstrip(' "').endswith('>>'):
                anew.add(m.start(i) - 3)
        for at, g in calls[f]:
            words = [(w[0], at + w.start()) for w in re.finditer(r'"[^"\n]*"|\'[^\'\n]*\'|[^\s;&|()<>]+', re.match(r'[^;&|\n<>]*', whole[at:])[0])]
            for n, lost in told[g].items():
                if n < len(words) and (m := re.fullmatch(f'"?{name}"?', words[n][0])):
                    writes[f].append((at, m[1]))
                    if lost:
                        anew.add(words[n][1] + words[n][0].index('$'))

    def reads(v, start, end):   # is it read there before it is written anew?
        m = re.compile(rf'\$T/{v}(?![\w.$/])').search(whole, start, end)
        return m and m.start() not in anew
    for f, line, g, v in spoiled(text, whole, bodies, calls, loops, writes, reads, lambda v: True):
        yield f'{f}, line {line}: {g} rewrites $T/{v}'


def kept(text):
    """What a function has left for itself: a variable that it reads before it sets it, and that nobody else ever sets. So nobody clears it either, and
    the second attempt of a run, in the same process, finds what the first has left. What belongs to the state is cleared by load, by the list of its names."""
    whole, outer, *_ = read(text)
    state = re.search(r'^KEYS="(.*)"', text, re.M)
    bodies = {m[1]: m.span(2) for m in re.finditer(FUNCTION, outer)}
    sets = {}
    for m in re.finditer(r'(?<![\w$./{-])(?<!-v )([a-z]\w*)=|\bread -r ([\w ]+)|\bfor (\w+) in\b', whole):
        for v in (m[1] or m[2] or m[3]).split():
            sets.setdefault(v, []).append(m.start())
    for v, places in sets.items():
        if state and v in state[1].split():
            continue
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


def mixed(text):
    """An -and behind an -or at the same depth of brackets, in one command."""
    text = re.sub(r"(?m)@'\n[\s\S]*?^'@|'[^'\n]*'|(?:(?<=\s)|^)#.*", lambda m: blank(m[0]), text)
    text = re.sub(r'"(?:[^"`$\n]|`.|\$(?!\())*"', lambda m: blank(m[0]), text.lower())
    after_or = [False]
    for m in re.finditer(r'[({\[]|[)}\]]|;|(?<!-and)(?<!-or)(?<!`)(?<! )\s*\n|-x?or\b|-and\b', text):
        what = m[0].strip()
        if what in ('(', '{', '['):
            after_or.append(False)
        elif what in (')', '}', ']'):
            del after_or[max(1, len(after_or) - 1):]
        elif what == '-and':
            if after_or[-1]:
                n = text.count('\n', 0, m.start()) + 1
                yield f'line {n}: an -and behind an -or'
        else:
            after_or[-1] = what in ('-or', '-xor')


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
        sh = [] if script.endswith('.ps1') else [*unmeant(overwritten(text), NAMES), *unmeant(rewritten(text), FILES), *kept(text), *unopened(text), *compared(text), *joined(text)]
        own = [*hidden(text), *mixed(text)] if script.endswith('.ps1') else sh
        print('\n'.join([*own, *(f'{n} is there twice' for n in twice(text)), *wide(text), *past(text)]))
