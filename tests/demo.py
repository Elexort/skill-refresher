"""The dialogue by hand: the real program, started by the command from README, with made-up skills, a made-up home folder,
hosts and scheduler. Nothing outside a temporary folder is changed.

    python tests/demo.py
    python tests/demo.py --answers "1,1,,n"    types the answers into the console by itself (Windows)
    python tests/demo.py --shell pwsh          in another PowerShell than the built-in one
"""
import subprocess, sys, threading, time
sys.dont_write_bytecode = True
import test as t


def skills(h):
    own = {t.SCRIPT.name: t.program().read_bytes(), f'skills/{t.NAME}/SKILL.md': (t.HERE / f'skills/{t.NAME}/SKILL.md').read_text(encoding='utf-8')}
    t.world.repo(f'Elexort/{t.NAME}', own, id=t.OWN_ID, age=300)
    was, now = {'SKILL.md': t.md('exa-search', 'Search the web with Exa.')}, {'SKILL.md': t.md('exa-search', 'Search the web with Exa.', 'Now with filters.')}
    author = t.world.repo('exa-labs/agent-skills', t.under('skills/exa-search', was), age=200, stars=900)
    author.push(t.under('skills/exa-search', now), ago=5)
    t.world.repo('stars-for-sale/skills', t.under('exa-search', was), age=60, stars=70000)
    t.world.catalogue = [('exa-search', 'stars-for-sale/skills', 250000), ('exa-search', 'exa-labs/agent-skills', 10200)]
    pdf = {'SKILL.md': t.md('pdf', 'Read and fill PDF files.')}
    t.world.repo('anthropics/skills', t.under('skills/pdf', pdf), age=400, stars=60000)
    h.put(t.AGENTS, was, 'exa-search')
    h.put(t.CLAUDE, was, 'exa-search')
    h.put(t.AGENTS, pdf, 'pdf')
    h.put(t.AGENTS, {'SKILL.md': t.md('my-notes', 'Written by hand.')}, 'my-notes')
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"pdf": {"sourceUrl": "https://github.com/anthropics/skills.git", "skillPath": "skills/pdf/SKILL.md"}}}')


def typed(answers, pause=5):   # key by key into the console that this and the program share
    import ctypes
    from ctypes import wintypes as w

    class Key(ctypes.Structure):
        _fields_ = [('down', w.BOOL), ('times', w.WORD), ('code', w.WORD), ('scan', w.WORD), ('char', w.WCHAR), ('state', w.DWORD)]

    class Record(ctypes.Structure):
        _fields_ = [('kind', w.WORD), ('key', Key)]

    k = ctypes.windll.kernel32
    k.GetStdHandle.restype = w.HANDLE
    k.WriteConsoleInputW.argtypes = [w.HANDLE, ctypes.POINTER(Record), w.DWORD, ctypes.POINTER(w.DWORD)]
    for a in answers:
        time.sleep(pause)
        for c in a + '\r':
            for down in (1, 0):
                k.WriteConsoleInputW(k.GetStdHandle(-10), Record(1, Key(down, 1, 13 if c == '\r' else 0, 0, c, 0)), 1, w.DWORD())


def main():
    option = lambda name: sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None
    h = t.Home()
    try:
        skills(h)
        page = f'{t.world.web}raw.githubusercontent.com/Elexort/{t.NAME}/main/{t.SCRIPT.name}'
        shell = [option('--shell') or t.POWERSHELL[0], '-NoProfile', '-Command', f'irm {page} | iex'] if t.WINDOWS else ['sh', '-c', f'curl -fsSL {page} | sh']
        if option('--answers') is not None:
            threading.Thread(target=typed, args=(option('--answers').split(','),), daemon=True).start()
        subprocess.call(shell, env=h.env(), cwd=h.dir)
        if h.installed().exists():
            print('\n---- skill-refresher status')
            subprocess.call(h.cmd('status'), env=h.env(), cwd=h.dir)
        print('\nThis was a made-up home folder, now deleted. Nothing on this computer has changed.')
    finally:
        t.clean()


if __name__ == '__main__':
    main()
