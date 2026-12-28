"""A console of its own without a window, so it cannot take the keyboard from anybody: keys go in as from a keyboard, and Ctrl+C as the console sends it."""
import ctypes, subprocess, sys, time, os
from ctypes import wintypes as w
k = ctypes.WinDLL('kernel32', use_last_error=True)
class Key(ctypes.Structure): _fields_ = [('down', w.BOOL), ('times', w.WORD), ('code', w.WORD), ('scan', w.WORD), ('char', w.WCHAR), ('state', w.DWORD)]
class Record(ctypes.Structure): _fields_ = [('kind', w.WORD), ('key', Key)]
k.CreateFileW.restype = w.HANDLE; k.WriteConsoleInputW.argtypes = [w.HANDLE, ctypes.POINTER(Record), w.DWORD, ctypes.POINTER(w.DWORD)]
p = subprocess.Popen(sys.argv[1:], creationflags=0x08000000)
time.sleep(2.5); k.FreeConsole()
assert k.AttachConsole(p.pid), ctypes.get_last_error()
h = k.CreateFileW('CONIN$', 0xC0000000, 3, None, 3, 0, None)
def key(c, code=0):
    for down in (1, 0): k.WriteConsoleInputW(h, Record(1, Key(down, 1, code, 0, c, 0)), 1, w.DWORD())
for c in '1 3x': key(c)
key('\b', 8); key('\r', 13); time.sleep(.3)
key('\x1b', 27); time.sleep(.3)
key('\x00', 38)                       # the arrow up: nothing
for c in 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search': key(c)
key('\r', 13); time.sleep(.3)
for c in '12': key(c)
key('\x1b', 27)
print('exit', p.wait(15))
