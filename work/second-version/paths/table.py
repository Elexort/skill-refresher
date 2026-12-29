"""The tables of this folder, from what tests/paths.py has seen (its --out), so that they need not be written by hand.

    python work/second-version/paths/table.py SEEN.json HEAD.md > config.md      HEAD.md is what stands above the rows
"""
import json, re, sys

KINDS = {'plain': 'An ordinary folder', 'clone': 'A folder under git (a clone)', 'linked clone': 'A clone elsewhere, a link to it in the folder of skills', 'two plain': 'Ordinary folders in two programs, the config edited in the first',
         'plain and clone': 'A clone in the shared folder and an ordinary folder in Claude Code, the config edited in both', 'windows clone': 'A clone with Windows line ends'}
# By what a finding is recognised: number, kinds, chain, what is said, what is in the folder
FINDINGS = [
    (1, 'plain', r'own file', '', r'\*\*gone'),
    (2, 'clone', r'broken off', 'you have changed|up to date', r'missing'),
    (3, 'clone', r'commit, push, (wait|day)$', 'up to date', 'version 1'),
    (4, 'clone', r'rewrites, days pass, on', 'never published|What was there', ''),
    (5, 'plain', r'days pass, on', '', r'part1'),
    (5, 'plain', r'^edit skill, folder there', '', ''),
    (6, 'plain', r'^on, (?!rewrite).*(again|install|off, on)$|^edit, (own file, |no run bit, )?(on|install|on by all|on by name)$', 'installed', 'version 1, the config as it came'),
    (7, 'plain', r'copy there, day$', '', ''),
    (8, 'clone', r'', r'Done.*not pushed', ''),
    (9, 'clone', r'commit, push, .*(comes|on|day|wait)$', '', r'version [23], (the config as it came|no config)'),
    (11, 'clone', r'(?<!commit, )rewrites', 'not pushed', ''),
    (12, 'clone', r'edit(?!.*(broken off|\bdelete\b)).*(theirs|config alone|folder there|deletes)', 'you have changed config.json', ''),
    (13, 'clone', r'\bdelete\b', 'you have changed config.json|a new file of yours', ''),
    (14, '', r'(rewrite skill, .*(comes|wait)|lose folder, .*|without git)$', 'waits until', ''),
    (16, 'clone', r'\bdelete\b.*folder there|folder there.*\bdelete\b', 'could not be replaced', ''),
    (15, 'clone', r'comes, withdrawn, comes$', 'up to date', r'version 2'),
]


VERDICTS = {**dict.fromkeys(range(1, 6), 'no'), 16: 'no', 6: 'not clear', 7: 'README does not say', 8: 'but for what it said', 13: 'but for what it said'}   # else: yes, but

SAYS = {   # the steps in words
    'edit': 'the config is edited', 'edit more': 'it is edited once more', 'edit skill': 'a line is added to SKILL.md', 'rewrite skill': 'SKILL.md is rewritten', 'delete': 'the config is deleted', 'line ends': 'an editor changes the line ends of the config',
    'take back': 'the edit is taken back', 'own file': 'the person adds a file of their own, named like the one that the next version brings', 'own file gone': 'that new file is deleted', 'as theirs': 'the person writes what the author has',
    'stage': '`git add`', 'commit': '`git commit`', 'push': 'pushed to a fork of their own', 'commit elsewhere': 'committed on another branch', 'stash': '`git stash`', 'pop': '`git stash pop`', 'hide': 'hidden from git (`--skip-worktree`)',
    'assume': 'hidden from git (`--assume-unchanged`)', 'pull': '`git pull` by hand', 'pull with stash': 'stash, `git pull`, stash pop by hand', 'fetch': '`git fetch` by hand', 'merge': 'the author\'s version merged by hand',
    'merge halfway': 'a merge by hand that stops at a conflict', 'copy there': 'the folder is copied into another program', 'lose folder': 'the folder is deleted', 'days pass': 'five days pass',
    'new version': 'a version that leaves the config alone', 'theirs': 'a version that changes the config too', 'same as mine': 'a version with the very same change', 'deletes': 'a version without the config', 'renames': 'a version where the config has another name',
    'folder there': 'a version with a folder in its place', 'config alone': 'a version that changes only the config', 'rewrites': 'a version with the history rewritten', 'rewrites theirs': 'the history rewritten and the config changed',
    'undone': 'the author undoes it with a new version', 'withdrawn': 'the author withdraws it by force', 'moves': 'the author moves the skill to another folder', 'repository renamed': 'the author renames the repository',
    'on': '**turned on**', 'on by name': '**turned on** by name', 'on by address': '**turned on** by address', 'on by all': '**`add-all`**', 'install': '**`install`**', 'again': '**turned on once more**', 'off': '**turned off**', 'uninstall': '**`uninstall`**',
    'day': 'a day passes', 'wait': 'its days are over', 'comes': 'its days pass', 'no run bit': 'a tool may not be started any more', 'wait without answer to git': 'its days are over, but the site does not answer git', 'day without network': 'days without network', 'wait without git': 'its days are over, but git is not there', 'wait while in use': 'its days are over, but the file is in use (Windows) or the folder may not be written into',
    'wait broken off': 'the update is broken off half way', 'lock left': 'git\'s lock is left', 'lock deleted': 'the lock is deleted by hand'}


def told(r):
    """What the last step of a chain did ("its days pass" is two runs), what lies there, what was said"""
    step = [s for s in r['seen'][:r['ended']] if s['at'] == r['seen'][r['ended'] - 1]['at']]
    row, many = step[-1], len(step[-1]['copies']) > 1
    did, lies = [], []
    for i, x in enumerate(row['copies']):
        place = f' (in the {("first", "second")[i]})' if many else ''
        was = step[0]['copies'][i]['before'] if i < len(step[0]['copies']) else x['before']
        moved, version = x['version'] != was, f'version {x["version"]}'
        did.append((f'brought {version}' if moved else 'put files right' if any(s['copies'][i]['changed'] for s in step) else 'nothing') + place)
        if x['version'] is None:
            lies.append('the folder is not there' + place)
            continue
        config = {'mine': 'the person\'s config', 'as it came': 'the config as it came', 'gone': 'no config', 'other': 'a config of both'}[x['config']]
        half = x['half'] if x['missing'] else []
        edited, besides = ([e for e in x[k] if e != 'config.json' and e not in half and e not in x['missing']] for k in ('edits', 'extra'))
        lies.append(f'{version}, {config}' + (f'; edited: {", ".join(edited)}' if edited else '') + (f'; besides: {", ".join(besides)}' if besides else '') + (f'; already of the next version: {", ".join(half)}' if half else '')
                    + (f'; **missing:** {", ".join(x["missing"])}' if x['missing'] else '')
                    + (f'; the person\'s own {x["lost"]} is **gone**' if 'lost' in x else '') + place)
    said = row['said'] or row['status']
    said = re.sub(r'^demo   \S+ [^|]*\| |; the wait is .*? last checked (DATE|never)|~/\.agents/skills/demo: |, folder skills/demo', '', said)
    said = re.sub(r' \| other: not found where.*', '', said)   # a neighbour that belongs to the test
    return '; '.join(did), '; '.join(lies), said.replace(' | ', ' / ').replace('|', '/')


def main():
    rows, head = json.load(open(sys.argv[1], encoding='utf-8')), open(sys.argv[2], encoding='utf-8').read()
    print(head.rstrip().replace('NUMBER', str(len(rows))))
    number, last = 0, None
    for r in rows:
        kind, _, chain = r['chain'].partition(': ')
        if kind != last:
            print(f'\n## {KINDS[kind]}\n\n| | What happened, in order | What the program did | In the folder afterwards | What it said | As promised? |\n|---|---|---|---|---|---|')
            last = kind
        number += 1
        did, lies, said = told(r)
        see = sorted({n for n, k, c, s, f in FINDINGS if (not k or k in kind.split(' and ') or k == kind.split()[-1]) and re.search(c, chain) and re.search(s, said) and re.search(f, lies)})
        verdict = f'{VERDICTS.get(see[0], "yes, but")}: see {" and ".join(map(str, see))}' if see else 'yes'
        if not see and any(o.startswith('once all is pushed') for o in r['odd']):
            verdict = 'yes; once it is pushed: see 3'
        print(f'| {number} | {", ".join(SAYS[s] for s in chain.split(", "))} | {did} | {lies} | {said} | {verdict} |')


main()
