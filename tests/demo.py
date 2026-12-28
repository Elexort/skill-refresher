"""The dialogue by hand: the real program, started by the command from README, with made-up skills, a made-up home folder,
hosts and scheduler. Nothing outside a temporary folder is changed.

    python tests/demo.py               some skills: one that is on, one of two possible authors, one without a known source
    python tests/demo.py --first       as at the very first start: nothing is on yet
    python tests/demo.py --many        more than twenty skills
    python tests/demo.py --install     the command `install` for a new skill
    ... --shell pwsh                   in another PowerShell than the built-in one
    ... --answers "2,1,2"              types the answers by itself, Esc for whatever is not answered, and prints the screen
"""
import subprocess, sys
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
    for program in '.claude', '.gemini/config', '.lmstudio':
        h.put(program, {'settings.json': '{}'}, name='')
    if install:
        h.put('.lmstudio/skills', {'SKILL.md': t.md('exa-search', 'Something else under this name.')}, 'exa-search')
        return
    h.put(t.AGENTS, was, 'exa-search')
    h.put(t.CLAUDE, was, 'exa-search')
    h.put(t.AGENTS, pdf, 'pdf')
    h.put(t.AGENTS, design, 'frontend-design')
    h.put(t.AGENTS, {'SKILL.md': t.md('my-notes', 'Written by hand.')}, 'my-notes')
    for n in names:
        h.put(t.AGENTS, {'SKILL.md': t.md(n, 'x')}, n)
    h.path('.agents/.skill-lock.json').write_text('{"skills": {"pdf": {"sourceUrl": "https://github.com/anthropics/skills.git", "skillPath": "skills/pdf/SKILL.md"}}}')


def main():
    option = lambda name: sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None
    h = t.Home()
    try:
        skills(h, '--many' in sys.argv, '--install' in sys.argv)
        if not {'--first', '--install'} & set(sys.argv):
            h.do('add', 'https://github.com/anthropics/skills/tree/main/skills/frontend-design')
        page, what = f'{t.world.web}raw.githubusercontent.com/Elexort/{t.NAME}/main/{t.SCRIPT.name}', f'install {PAGE}' if '--install' in sys.argv else ''
        if t.WINDOWS:
            shell = [option('--shell') or t.POWERSHELL[0], '-NoProfile', '-Command', f'& ([scriptblock]::Create((irm {page}))) {what}' if what else f'irm {page} | iex']
        else:
            shell = ['sh', '-c', f'curl -fsSL {page} | sh' + (f' -s -- {what}' if what else '')]
        if option('--answers') is not None:
            print(terminal.play(shell, option('--answers').split(','), h.env(), h.dir, 200), flush=True)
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
