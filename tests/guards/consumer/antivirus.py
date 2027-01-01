# What Huorong has written into its own log since the last question, its open windows, and a picture of the screen
import ctypes, ctypes.wintypes as w, json, pathlib, shutil, sqlite3, subprocess, tempfile, time
DATA = pathlib.Path(r'C:\ProgramData\Huorong\Sysdiag'); last = 0; seen = set()
def rows():
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        for f in DATA.glob('log.db*'):
            try: shutil.copy(f, d)
            except OSError as e: print('log:', e)
        c = sqlite3.connect(pathlib.Path(d) / 'log.db')
        try: return c.execute('select id, fname, detail from HrLogV3_60 order by id').fetchall()
        except sqlite3.Error as e: return [(0, 'log', str(e))]
        finally: c.close()
def windows():
    u, k, out = ctypes.windll.user32, ctypes.windll.kernel32, []
    def each(h, _):
        if u.IsWindowVisible(h):
            pid = w.DWORD(); u.GetWindowThreadProcessId(h, ctypes.byref(pid)); p = k.OpenProcess(0x1000, False, pid.value); b = ctypes.create_unicode_buffer(600); n = w.DWORD(600)
            if p: k.QueryFullProcessImageNameW(p, 0, b, ctypes.byref(n)); k.CloseHandle(p)
            if 'huorong' in b.value.lower() or b.value.lower().endswith(r'\d\hr.exe'):
                s = ctypes.create_unicode_buffer(300); u.GetWindowTextW(h, s, 300); r = w.RECT(); u.GetWindowRect(h, ctypes.byref(r)); out.append(f'window {pathlib.Path(b.value).name} "{s.value}" {r.left},{r.top},{r.right},{r.bottom}')
        return True
    u.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, w.HWND, w.LPARAM)(each), 0); return out
def news():
    global last
    out = []
    for i, kind, detail in rows():
        if i <= last and i: continue
        last = max(last, i)
        try: whole = json.loads(detail); d = whole.get('detail', {}); out.append(f"{kind} (signatures {time.strftime('%Y-%m-%d %H:%M', time.gmtime(whole.get('version', {}).get('dbtime', 0)))} UTC) " + json.dumps({k: v for k, v in d.items() if k in ('recname', 'pathname', 'procname', 'cmdline', 'treatment', 'result', 'clsname', 'rule', 'action', 'res_path', 'name', 'valuename', 'data')} or d, ensure_ascii=False)[:900])
        except ValueError: out.append(f'{kind} {detail[:600]}')
    for x in windows():
        if x not in seen: seen.add(x); out.append(x)
    return ' ## '.join(out)
def picture(name):
    subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', f". .\\.github\\workflows\\ui.ps1; Shot '{name.replace(' ', '-')}'"], capture_output=True)
def front(exe):   # its windows above all others, in their own order
    u = ctypes.windll.user32; k = ctypes.windll.kernel32; u.SetWindowPos.argtypes = [w.HWND, ctypes.c_void_p] + [ctypes.c_int] * 4 + [w.UINT]; mine = []
    def each(h, _):
        pid = w.DWORD(); u.GetWindowThreadProcessId(h, ctypes.byref(pid)); p = k.OpenProcess(0x1000, False, pid.value); b = ctypes.create_unicode_buffer(600); n = w.DWORD(600)
        if p: k.QueryFullProcessImageNameW(p, 0, b, ctypes.byref(n)); k.CloseHandle(p)
        if u.IsWindowVisible(h) and b.value.lower().endswith('\\' + exe.lower()): mine.append(h)
        return True
    u.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, w.HWND, w.LPARAM)(each), 0)
    for h in reversed(mine): u.SetWindowPos(h, -1, 0, 0, 0, 0, 0x13)
    time.sleep(.5)
def click(exe, size, x, y):   # a place in the biggest window of that program, counted from its corner; what covers it is closed first
    subprocess.run('taskkill /f /im wsl.exe & taskkill /f /im WindowsTerminal.exe', shell=True, capture_output=True); time.sleep(1); u = ctypes.windll.user32; found = []
    for s in windows():
        name, box = s.split()[1], [int(n) for n in s.split()[-1].split(',')]
        if name.lower() == exe.lower(): found.append((box[2] - box[0], box[3] - box[1], box[0], box[1]))
    print('click', exe, found)
    for W, H, left, top in found:
        if abs(W - size) < 40: front(exe); u.SetCursorPos(left + x, top + y); time.sleep(.3); u.mouse_event(2, 0, 0, 0, 0); time.sleep(.1); u.mouse_event(4, 0, 0, 0, 0); return
    print('no such window')
if __name__ == '__main__':
    import sys
    ctypes.windll.user32.SetProcessDPIAware()
    if sys.argv[1:2] == ['click']: click(sys.argv[2], *map(int, sys.argv[3:6]))
    else: print('\n'.join(windows())); print(news() or 'silent')
