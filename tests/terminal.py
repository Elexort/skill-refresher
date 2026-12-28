"""A terminal with somebody at it: starts a program in it, types the answers when it asks, and returns what is on the screen at the end.

On macOS and Linux it is a pseudo terminal. On Windows it is a real console without a window: this file is started once more inside it,
types into it as a keyboard does and reads the screen back.
"""
import json, os, re, subprocess, sys, time

ESC, CTRL_C, UP = '\x1b', '\x03', '\x1b[A'   # keys, not followed by Enter
LIMIT = 170   # seconds


class Screen(str):
    """The text on the screen. moved: what was written beside the moving sign; green: what is painted; restored: is the terminal as it was? code"""


def when(text, keys, count=1):
    """In place of an answer: does not wait for a question, but for this text to be seen, or for this file to be there, and presses the keys."""
    return {'when': text if isinstance(text, str) else '', 'file': '' if isinstance(text, str) else str(text), 'keys': keys, 'count': count}


def come(a, text):
    return os.path.exists(a['file']) if a['file'] else text.count(a['when']) >= a['count']


def play(cmd, answers, env, cwd, columns=300):
    """What is left unanswered gets Esc: so every way through the dialogue comes to its end."""
    r = (console if os.name == 'nt' else pseudo)([str(c) for c in cmd], list(answers), env, str(cwd), columns)
    s = Screen(r.pop('text'))
    s.__dict__.update(r)
    return s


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
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 50, columns, 0, 0))
    before, raw, end = termios.tcgetattr(fd), b'', time.time() + LIMIT
    after = before
    while True:
        if time.time() > end:
            os.kill(pid, signal.SIGKILL)
            raw += b'\n(it did not end)'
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
        if answers and isinstance(answers[0], dict):
            if come(answers[0], text):
                os.write(fd, answers.pop(0)['keys'].encode())
            continue
        if part and re.search(r'(^|\n|\x1b\[K)> $', text):
            a = answers.pop(0) if answers else ESC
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
    raw = raw.decode('utf-8', 'replace').replace('\r\n', '\n')
    text, green = drawn(raw)
    return {'code': code, 'text': text, 'green': green, 'moved': re.findall(r'\r[-\\|/] ([^\x1b]*)', raw), 'restored': after == before}


# ---- Windows ----
def console(cmd, answers, env, cwd, columns):
    order = json.dumps({'cmd': cmd, 'answers': answers, 'cwd': cwd, 'columns': columns, 'limit': LIMIT})
    p = subprocess.run([sys.executable, '-X', 'utf8', os.path.abspath(__file__)], input=order.encode(), env=env, capture_output=True, creationflags=subprocess.CREATE_NO_WINDOW)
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
    k.SetConsoleScreenBufferSize(screen, w._COORD(max(columns, 120), 2000))
    if columns < 120:   # the window first: the buffer cannot be narrower than it
        k.SetConsoleWindowInfo(screen, True, ctypes.byref(w.SMALL_RECT(0, 0, columns - 1, 20)))
        k.SetConsoleScreenBufferSize(screen, w._COORD(columns, 2000))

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
    before = state()
    p = subprocess.Popen(order['cmd'], cwd=order['cwd'], stdin=msvcrt.open_osfhandle(keyboard, 0), stdout=msvcrt.open_osfhandle(screen, 0), stderr=msvcrt.open_osfhandle(screen, 0))
    moved, answered, end = [], -1, time.time() + order['limit']
    while p.poll() is None:
        time.sleep(0.02)
        if time.time() > end:
            subprocess.run(['taskkill', '/f', '/t', '/pid', str(p.pid)], capture_output=True)
            print('(it did not end)', file=sys.stderr)
            break
        i, (last,) = lines(None)
        m = re.match(r'[-\\|/] (\S.*?) *$', last)
        if m and (not moved or moved[-1] != m[1]):
            moved.append(m[1])
        if answers and isinstance(answers[0], dict):
            if come(answers[0], ''.join(moved if m else []) + ''.join(lines()[1])):
                give(answers.pop(0)['keys'])
            continue
        if last.rstrip() == '>' and i.cursor.X == 2 and i.cursor.Y != answered:
            a = answers.pop(0) if answers else ESC
            answered = i.cursor.Y if a != UP else -1   # it changes nothing on the screen: the next one follows
            give(a)
            time.sleep(0.1 if a == UP else 0)
    time.sleep(0.05)
    i, all_lines = lines()
    text, width = '\n'.join(x.rstrip() if x.rstrip() != '>' else '> ' for x in all_lines), i.size.X
    colours, got = (w.WORD * (width * len(all_lines)))(), w.DWORD()
    k.ReadConsoleOutputAttribute(screen, colours, len(colours), w._COORD(0, 0), ctypes.byref(got))
    green = [g for g in re.split('\0+', ''.join(c if colours[j] & 15 == 2 else '\0' for j, c in enumerate(''.join(all_lines)))) if g.strip()]
    sys.stdout.buffer.write(json.dumps({'code': p.returncode, 'text': text, 'green': green, 'moved': moved, 'restored': state() == before or [before, state()]}).encode())


if __name__ == '__main__':
    inside()
