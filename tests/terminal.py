"""A terminal with somebody at it: starts a program in it, types the answers when it asks, and returns what is on the screen at the end.

On macOS and Linux it is a pseudo terminal. On Windows it is a real console without a window: this file is started once more inside it,
types into it as a keyboard does and reads the screen back.

An answer is what is typed (ESC, CTRL_C and UP are keys), row() by the text of the rows, when() or narrow().

The program puts each question in the place of the last one. What it has written altogether is .text on macOS and Linux; a console of Windows only has what
is left, so there TERM=dumb goes with whatever reads whole dialogues. .screens is the screen itself, each time it waits for an answer and at the end.
"""
import json, os, re, subprocess, sys, tempfile, time

ESC, CTRL_C, UP = '\x1b', '\x03', '\x1b[A'   # keys, not followed by Enter
LIMIT = 170   # seconds
ROWS = 50   # of the window, on macOS and Linux
THEIRS = ['$ ls', 'somebody else has', 'written this', '', '$ skill-refresher']   # what stands on the screen before the program starts: none of it may go


class Screen(str):
    """The text on the screen. moved: what was written beside the moving sign; green: what is painted; restored: is the terminal as it was? code.
    screens: without THEIRS; wrong: what is on one of them and should not be; ended: by itself, and not killed after LIMIT seconds; unasked: the
    answers that no question has come for; unfound: rows that row() has not found"""


def when(text, keys, count=1):
    """In place of an answer: does not wait for a question, but for this text to be seen, or for this file to be there, and presses the keys."""
    return {'when': text if isinstance(text, str) else '', 'file': '' if isinstance(text, str) else str(text), 'keys': keys, 'count': count}


def narrow(columns, answer):
    """In place of an answer: the window gets another width while the question waits, and then this is typed."""
    return {'columns': columns, 'answer': answer}


def row(*pieces):
    """In place of an answer: the numbers of those rows of the question that have these pieces of text, one row for each piece. So a dialogue does not
    depend on how many rows stand before them."""
    return {'row': pieces}


def numbers(pieces, lines):
    """What is typed for these rows of the question that stands at the end of these lines; None if a piece does not name just one of them."""
    after = max((i for i, x in enumerate(lines[:-1]) if x.startswith('>')), default=-1) + 1   # behind the last answer
    rows = []
    for x in lines[after:]:
        if m := re.match(r' {0,3}(-?\d+)\) (.*)', x.rstrip()):
            rows.append([m[1], m[2]])
        elif rows and x.startswith('      '):   # the row goes on on the next line
            rows[-1][1] += ' ' + x.strip()
    found = []
    for piece in pieces:
        for fits in (lambda t: t == piece, lambda t: t.startswith(piece + ' '), lambda t: piece in t):
            if those := [n for n, t in rows if fits(t)]:
                break
        if len(those) != 1:
            return None
        found += those
    return ' '.join(found)


def come(a, text):
    return os.path.exists(a['file']) if a['file'] else text.count(a['when']) >= a['count']


def play(cmd, answers, env, cwd, columns=300):
    """A question that is left without an answer gets Esc: so every way through the dialogue comes to its end."""
    r = (console if os.name == 'nt' else pseudo)([str(c) for c in cmd], list(answers), env, str(cwd), columns)
    s = Screen(r.pop('text'))
    r['wrong'] = [] if columns <= 20 or env.get('TERM', '') in ('dumb', *([] if os.name == 'nt' else [''])) else wrong(r['screens'], any(a == CTRL_C or isinstance(a, dict) and ('columns' in a or CTRL_C in a.get('keys', '')) for a in answers))
    r['screens'] = ['\n'.join(above + there)[len('\n'.join(THEIRS)) + 1:] for above, there in r['screens']]
    s.__dict__.update(r)
    return s


def wrong(screens, broken_off):
    """What the dialogue promises of every screen, "above the window, in it"."""
    found = []
    for i, (above, there) in enumerate(screens, 1):
        if (above + there)[:len(THEIRS)] != THEIRS:
            found.append((i, 'what stood there before has been touched', '\n'.join(above + there)))
        ours = there[max(0, len(THEIRS) - len(above)):]
        if broken_off:   # a question may stay
            continue
        if sum(bool(re.match(r' +-1\) ', x)) for x in ours) > (i < len(screens)):
            found.append((i, 'a question has stayed', '\n'.join(there)))
        if any(x == y == '' for x, y in zip(ours, ours[1:-1])):   # each question begins with an empty line: one of the last has stayed
            found.append((i, 'two empty lines', '\n'.join(there)))
        if i == len(screens) and any(x.startswith('> ') for x in ours):
            found.append((i, 'an answer has stayed', '\n'.join(there)))
    return found


class Terminal:
    """As much of one as the program uses. In a window that gets narrower the lines stay as they are."""
    def __init__(self, columns):
        self.columns, self.lines, self.y, self.x, self.top = columns, [list(x) for x in THEIRS] + [[]], len(THEIRS), 0, 0   # top: the first line of the window

    def down(self):
        self.y += 1
        if self.y == len(self.lines):
            self.lines.append([])
        self.top = max(self.top, self.y - ROWS + 1)

    def feed(self, raw):
        for m in re.finditer(r'\x1b\[(\d*)([A-Za-z])|(.)', raw, re.S):
            n, k, c = m[1], m[2], m[3]
            if k == 'A':
                self.y = max(self.top, self.y - int(n or 1))
            elif k == 'J':
                self.lines[self.y][self.x:], self.lines[self.y + 1:] = [], []
            elif k == 'K':
                self.lines[self.y][self.x:] = []
            elif k:
                assert k == 'm', m[0]
            elif c == '\n':
                self.down()
            elif c == '\r':
                self.x = 0
            elif c == '\b':
                self.x = max(0, min(self.x, self.columns - 1) - 1)
            else:
                if self.x >= self.columns:   # a full line goes on only with the next letter
                    self.down()
                    self.x = 0
                line = self.lines[self.y]
                line += [' '] * (self.x + 1 - len(line))
                line[self.x] = c
                self.x += 1

    def screen(self):
        t = [''.join(x).rstrip() for x in self.lines]
        return t[:self.top], t[self.top:]


def drawn(raw):
    """The lines as they look after \\r, \\b and "clear to the end of the line"; and what of them is green."""
    lines, green = [], []
    for line in raw.split('\n'):
        cells, x, colour = [], 0, False
        for m in re.finditer(r'\x1b\[(\d*)([A-Za-z])|(.)', line, re.S):
            if m[2] == 'm':
                colour = m[1] == '32'
            elif m[2] == 'K':
                del cells[x:]
            elif m[3] == '\r':
                x = 0
            elif m[3] == '\b':
                x = max(x - 1, 0)
            elif m[3]:
                cells += [(' ', False)] * (x + 1 - len(cells))
                cells[x] = m[3], colour
                x += 1
        lines.append(''.join(c for c, _ in cells).rstrip() if ''.join(c for c, _ in cells) != '> ' else '> ')
        green += [g for g in re.split('\0+', ''.join(c if on else '\0' for c, on in cells)) if g]
    return '\n'.join(lines), green


def pseudo(cmd, answers, env, cwd, columns):
    import fcntl, pty, select, signal, struct, termios
    pid, fd = pty.fork()
    if not pid:
        signal.signal(signal.SIGPIPE, signal.SIG_DFL)   # as in a person's terminal; Python has it ignored, and then `cat` complains when `grep -q` leaves early
        time.sleep(0.1)   # until the width is set
        os.chdir(cwd)
        os.execvpe(cmd[0], cmd, env)
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', ROWS, columns, 0, 0))
    unfound, ended = [], True
    before, raw, end, stops = termios.tcgetattr(fd), b'', time.time() + LIMIT, []   # stops: where it waited for an answer, and how wide the window was from then on
    after = before
    while True:
        if time.time() > end:
            os.kill(pid, signal.SIGKILL)
            ended = False
            break
        ready = select.select([fd], [], [], 0.1)[0]
        try:
            part = os.read(fd, 65536) if ready else None
        except OSError:
            break
        if part == b'':
            break
        raw += part or b''
        text = raw.decode('utf-8', 'replace')
        if answers and isinstance(answers[0], dict) and 'keys' in answers[0]:
            if come(answers[0], text):
                os.write(fd, answers.pop(0)['keys'].encode())
            continue
        if part and re.search(r'(^|\n|\x1b\[K)> $', text):
            a, now = answers.pop(0) if answers else ESC, columns
            if isinstance(a, dict) and 'columns' in a:
                a, now = a['answer'], a['columns']
                fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', ROWS, now, 0, 0))
            if isinstance(a, dict):   # row()
                shown = drawn(text.replace('\r\n', '\n'))[0].split('\n')
                if (typed := numbers(a['row'], shown)) is None:
                    unfound.append((a['row'], '\n'.join(shown[-30:])))
                a = ESC if typed is None else typed
            stops.append((len(raw), now))
            time.sleep(0.2 if a == CTRL_C else 0)   # a shell that is just starting `dd` would hear of it only after `dd`
            os.write(fd, a.encode() if a.startswith((ESC, CTRL_C)) else a.encode() + b'\n')
        try:
            after = termios.tcgetattr(fd)
        except termios.error:
            pass
    code = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
    try:
        after = termios.tcgetattr(fd)
    except termios.error:
        pass
    os.close(fd)
    screen, screens, at = Terminal(columns), [], 0
    for stop, now in stops + [(len(raw), columns)]:
        screen.feed(raw[at:stop].decode('utf-8', 'replace'))
        screens.append(screen.screen())
        at, screen.columns = stop, now
    raw = raw.decode('utf-8', 'replace').replace('\r\n', '\n')
    text, green = drawn(raw)
    return {'code': code, 'text': text, 'green': green, 'moved': re.findall(r'\r[-\\|/] ([^\x1b]*)', raw), 'restored': after == before, 'screens': screens, 'unfound': unfound, 'ended': ended, 'unasked': answers}


# ---- Windows ----
def console(cmd, answers, env, cwd, columns):
    order = json.dumps({'cmd': cmd, 'answers': answers, 'cwd': cwd, 'columns': columns, 'limit': LIMIT})
    with tempfile.TemporaryDirectory(prefix='sr-') as d:   # the copy of the script writes a mark there for each question: two may look the same and stand in the same line
        open(os.path.join(d, 'asked'), 'w').close()
        p = subprocess.run([sys.executable, '-X', 'utf8', os.path.abspath(__file__)], input=order.encode(), env={**env, 'SR_ASKED': os.path.join(d, 'asked')}, capture_output=True, creationflags=subprocess.CREATE_NO_WINDOW)
    if not p.stdout:
        raise RuntimeError(f'the console ended with {p.returncode}: ' + p.stderr.decode('utf-8', 'replace'))
    return json.loads(p.stdout)


def inside():   # in the console: the program has it for its own, this process keeps its pipes to the tests
    import ctypes, msvcrt
    from ctypes import wintypes as w

    class Key(ctypes.Structure):
        _fields_ = [('down', w.BOOL), ('times', w.WORD), ('code', w.WORD), ('scan', w.WORD), ('char', w.WCHAR), ('state', w.DWORD)]

    class Record(ctypes.Structure):
        _fields_ = [('kind', w.WORD), ('key', Key)]

    class Info(ctypes.Structure):
        _fields_ = [('size', w._COORD), ('cursor', w._COORD), ('colour', w.WORD), ('window', w.SMALL_RECT), ('most', w._COORD)]

    class Cursor(ctypes.Structure):
        _fields_ = [('size', w.DWORD), ('visible', w.BOOL)]

    k = ctypes.WinDLL('kernel32', use_last_error=True)
    k.CreateFileW.restype = w.HANDLE
    for f in 'ReadConsoleOutputCharacterW', 'ReadConsoleOutputAttribute':
        getattr(k, f).argtypes = [w.HANDLE, ctypes.c_void_p, w.DWORD, w._COORD, ctypes.POINTER(w.DWORD)]
    k.WriteConsoleInputW.argtypes = [w.HANDLE, ctypes.POINTER(Record), w.DWORD, ctypes.POINTER(w.DWORD)]
    k.SetConsoleScreenBufferSize.argtypes = [w.HANDLE, w._COORD]
    k.WriteConsoleW.argtypes = [w.HANDLE, w.LPCWSTR, w.DWORD, ctypes.POINTER(w.DWORD), w.LPVOID]
    k.GetConsoleScreenBufferInfo.argtypes = [w.HANDLE, ctypes.POINTER(Info)]
    k.GetConsoleMode.argtypes = [w.HANDLE, ctypes.POINTER(w.DWORD)]
    k.GetConsoleCursorInfo.argtypes = [w.HANDLE, ctypes.POINTER(Cursor)]

    class Security(ctypes.Structure):
        _fields_ = [('length', w.DWORD), ('descriptor', w.LPVOID), ('inherit', w.BOOL)]
    k.CreateFileW.argtypes = [w.LPCWSTR, w.DWORD, w.DWORD, ctypes.POINTER(Security), w.DWORD, w.DWORD, w.HANDLE]
    inherit = Security(ctypes.sizeof(Security), None, True)
    keyboard, screen = (k.CreateFileW(n, 0xC0000000, 3, ctypes.byref(inherit), 3, 0, None) for n in ('CONIN$', 'CONOUT$'))
    order = json.loads(sys.stdin.buffer.read())
    answers, columns = order['answers'], order['columns']

    def width(columns):
        k.SetConsoleScreenBufferSize(screen, w._COORD(max(columns, 120), 2000))
        if columns < 120:   # the window first: the buffer cannot be narrower than it
            top = info().window.Top
            k.SetConsoleWindowInfo(screen, True, ctypes.byref(w.SMALL_RECT(0, top, columns - 1, top + 20)))
            k.SetConsoleScreenBufferSize(screen, w._COORD(columns, 2000))   # one without a window may refuse to have less than 120

    def info():
        i = Info()
        k.GetConsoleScreenBufferInfo(screen, ctypes.byref(i))
        return i

    def state():
        modes, cursor = [], Cursor()
        for h in keyboard, screen:
            m = w.DWORD()
            k.GetConsoleMode(h, ctypes.byref(m))
            modes.append(m.value | (4 if h == screen else 16))   # PowerShell itself leaves the escape sequences on, and cmd the mouse off
        k.GetConsoleCursorInfo(screen, ctypes.byref(cursor))
        return modes, info().colour, cursor.visible

    def lines(first=0, i=None):
        i = i or info()
        first = i.cursor.Y if first is None else first
        n, width = i.cursor.Y + 1 - first, i.size.X
        text, got = ctypes.create_unicode_buffer(n * width + 1), w.DWORD()
        k.ReadConsoleOutputCharacterW(screen, text, n * width, w._COORD(0, first), ctypes.byref(got))
        return i, [text[j * width:(j + 1) * width] for j in range(n)]

    def look():
        return [], [x.rstrip() for x in lines()[1]]

    def press(keys):
        for c in keys:
            code = {'\r': 13, '\x1b': 27, '\x08': 8, '\x00': 38}.get(c, 0)
            for down in 1, 0:
                k.WriteConsoleInputW(keyboard, Record(1, Key(down, 1, code, 0, c, 0)), 1, w.DWORD())

    def give(a, enter=True):
        if a == CTRL_C and state()[0][0] & 1:   # as the console itself does with this key: a signal, unless the program wants it for a key
            k.GenerateConsoleCtrlEvent(0, 0)
        elif a == UP:
            press('\0')
        else:
            press(a if a == ESC or not enter else a + '\r')
    # Ctrl+C is for the program. Whether it is passed over is inherited, and a background job of a shell passes it over.
    ours = ctypes.WINFUNCTYPE(w.BOOL, w.DWORD)(lambda event: True)
    k.SetConsoleCtrlHandler(None, False)
    k.SetConsoleCtrlHandler(ours, True)
    width(columns)
    theirs = '\r\n'.join(THEIRS) + '\r\n'
    k.WriteConsoleW(screen, theirs, len(theirs), ctypes.byref(w.DWORD()), None)
    before, screens, unfound = state(), [], []
    p = subprocess.Popen(order['cmd'], cwd=order['cwd'], stdin=msvcrt.open_osfhandle(keyboard, 0), stdout=msvcrt.open_osfhandle(screen, 0), stderr=msvcrt.open_osfhandle(screen, 0))
    moved, answered, ended, end = [], 0, True, time.time() + order['limit']
    while p.poll() is None:
        time.sleep(0.02)
        if time.time() > end:
            subprocess.run(['taskkill', '/f', '/t', '/pid', str(p.pid)], capture_output=True)
            ended = False
            break
        i, (last,) = lines(None)
        m = re.match(r'[-\\|/] (\S.*?) *$', last)
        if m and (not moved or moved[-1] != m[1]):
            moved.append(m[1])
        if answers and isinstance(answers[0], dict) and 'keys' in answers[0]:
            if come(answers[0], ''.join(moved if m else []) + ''.join(lines()[1])):
                give(answers.pop(0)['keys'])
            continue
        asked = os.path.getsize(os.environ['SR_ASKED'])
        if asked > answered and last.rstrip() == '>' and i.cursor.X == 2:
            a = answers.pop(0) if answers else ESC
            screens.append(look())
            if isinstance(a, dict) and 'columns' in a:
                width(a['columns'])
                a = a['answer']
            if isinstance(a, dict):   # row()
                shown = [x.rstrip() for x in lines(len(THEIRS))[1]]
                if (typed := numbers(a['row'], shown)) is None:
                    unfound.append((a['row'], '\n'.join(shown[-30:])))
                a = ESC if typed is None else typed
            answered = asked if a != UP else asked - 1   # it changes nothing on the screen: the next one follows
            give(a)
            time.sleep(0.1 if a == UP else 0)
    time.sleep(0.05)
    screens.append(look())
    i, all_lines = lines(len(THEIRS))
    text, width = '\n'.join(x.rstrip() if x.rstrip() != '>' else '> ' for x in all_lines), i.size.X
    colours, got = (w.WORD * (width * len(all_lines)))(), w.DWORD()
    k.ReadConsoleOutputAttribute(screen, colours, len(colours), w._COORD(0, len(THEIRS)), ctypes.byref(got))
    green = [g for g in re.split('\0+', ''.join(c if colours[j] & 15 == 2 else '\0' for j, c in enumerate(''.join(all_lines)))) if g.strip()]
    sys.stdout.buffer.write(json.dumps({'code': p.returncode, 'text': text, 'green': green, 'moved': moved, 'restored': state() == before or [before, state()], 'screens': screens, 'unfound': unfound, 'ended': ended, 'unasked': answers}).encode())


if __name__ == '__main__':
    inside()
