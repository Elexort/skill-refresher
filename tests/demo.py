"""The dialogue by hand: the real program, started by the command from README, with made-up skills, a made-up home folder,
hosts and scheduler. Nothing outside a temporary folder is changed.

    python tests/demo.py               some skills, see below
    python tests/demo.py --first       as at the very first start: nothing is enabled yet
    python tests/demo.py --many        more than twenty skills, one of them in the folders of over forty programs
    python tests/demo.py --install     the command `install` for a new skill, in a terminal
    ... --shell pwsh                   in another PowerShell than the built-in one
    ... --answers "2,1,2"              types the answers by itself, Esc for whatever is not answered, and prints the screen at each question
    ... --columns 100                  the width of the window for that
    ... --command "enable pdf"         another command, as an agent runs it, without a terminal; then --answers is not needed

In the made-up home are: exa-search, with two possible authors, and another skill of this name in LM Studio; frontend-design, whose updates are
enabled, with a copy in LM Studio that somebody has edited; pdf, enabled too, and its task is disabled in the scheduler; my-notes, which is from nowhere. Kode has been left as a folder with
nothing but `skills` in it, by some installer; OpenClaw, Antigravity and Kode have none of the skills. Cursor reads the shared folder and has a copy of its own.
"""
import re, subprocess, sys
sys.dont_write_bytecode = True
import terminal, test as t

PAGE = 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'


def skills(h, many, install):
    own = {t.SCRIPT.name: t.program().read_bytes(), f'skills/{t.NAME}/SKILL.md': (t.HERE / f'skills/{t.NAME}/SKILL.md').read_text(encoding='utf-8')}
    t.world.repo(f'Elexort/{t.NAME}', own, id=t.OWN_ID, age=300)
    was, now = {'SKILL.md': t.md('exa-search', 'Search the web with Exa.')}, {'SKILL.md': t.md('exa-search', 'Search the web with Exa.', 'Now with filters.')}
    author = t.world.repo('exa-labs/agent-skills', t.under('skills/exa-search', was), age=200, stars=900)
    author.push(t.under('skills/exa-search', now), ago=5)
    t.world.repo('stars-for-sale/skills', t.under('exa-search', was), age=60, stars=70000)
    t.world.catalogue = [('exa-search', 'stars-for-sale/skills', 250000), ('exa-search', 'exa-labs/agent-skills', 10200)]
    pdf, design = {'SKILL.md': t.md('pdf', 'Read and fill PDF files.')}, {'SKILL.md': t.md('frontend-design', 'Make it look good.')}
    names = [f'tool-{i:02}' for i in range(1, 23)] if many else []
    pile = {f'skills/{n}/SKILL.md': t.md(n, 'x') for n in names}
    t.world.repo('anthropics/skills', {**t.under('skills/pdf', pdf), **t.under('skills/frontend-design', design), **pile}, age=400, stars=60000)
    for program in '.claude', '.gemini/config', '.lmstudio', '.openclaw', '.cursor':
        h.put(program, {'settings.json': '{}'}, name='')
    h.path('.kode/skills').mkdir(parents=True)
    h.put('.lmstudio/skills', {'SKILL.md': t.md('exa-search', 'Something else under this name.')}, 'exa-search')
    if install:
        return
    for folder in t.AGENTS, t.CLAUDE, t.CURSOR:
        h.put(folder, was, 'exa-search')
    h.put(t.AGENTS, pdf, 'pdf')
    for folder in t.AGENTS, t.CLAUDE:
        h.put(folder, design, 'frontend-design')
    h.put(t.AGENTS, {'SKILL.md': t.md('my-notes', 'Written by hand.')}, 'my-notes')
    for n in names:
        h.put(t.AGENTS, {'SKILL.md': t.md(n, 'x')}, n)
    if many:
        for folder in re.findall(r"(?m)^(\.\S+) ", re.search(r"(?s)\$Own = @'(.*?)'@" if t.WINDOWS else r'(?s)\nOWN="(.*?)"', t.SCRIPT.read_text(encoding='utf-8'))[1]):
            h.put(folder, {'SKILL.md': t.md('tool-01', 'x')}, 'tool-01')
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"pdf": {"sourceUrl": "https://github.com/anthropics/skills.git", "skillPath": "skills/pdf/SKILL.md"}}}')


def main():
    option = lambda name: sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None
    h = t.Home()
    try:
        skills(h, '--many' in sys.argv, '--install' in sys.argv)
        if not {'--first', '--install'} & set(sys.argv):
            h.do('enable', 'https://github.com/anthropics/skills/tree/main/skills/frontend-design')
            h.do('enable', 'pdf')
            h.put('.lmstudio/skills', {'SKILL.md': t.md('frontend-design', 'My own way to make it look good.')}, 'frontend-design')
            h.daily(name='frontend-design')
            h.sleeps('pdf')
        page, what = f'{t.world.web}raw.githubusercontent.com/Elexort/{t.NAME}/main/{t.SCRIPT.name}', f'install {PAGE}' if '--install' in sys.argv else ''
        if t.WINDOWS:
            shell = [option('--shell') or t.POWERSHELL[0], '-NoProfile', '-Command', f'& ([scriptblock]::Create((irm {page}))) {what}' if what else f'irm {page} | iex']
        else:
            shell = ['sh', '-c', f'curl -fsSL {page} | sh' + (f' -s -- {what}' if what else '')]
        if option('--command'):
            print(h.do(*option('--command').split()), flush=True)
            return
        if option('--answers') is not None:
            given = option('--answers').split(',')
            for i, s in enumerate(terminal.play(shell, [terminal.ESC if a == 'Esc' else a for a in given], {**h.env(), 'TERM': 'xterm'}, h.dir, int(option('--columns') or 200)).screens):
                print(f'~~~~~~~~ after {given[i - 1] if 0 < i <= len(given) else "Esc" if i else "the start"}\n{s}', flush=True)
        else:
            subprocess.call(shell, env=h.env(), cwd=h.dir)
        if h.installed().exists():
            print('\n---- skill-refresher status', flush=True)
            subprocess.call(h.cmd('status'), env=h.env(), cwd=h.dir)
        print('\nThis was a made-up home folder, now deleted. Nothing on this computer has changed.')
    finally:
        t.clean()


if __name__ == '__main__':
    main()
