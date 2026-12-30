"""The tables of this folder, from what tests/paths.py has seen (its --out), so that they need not be written by hand.

    python work/second-version/paths/table.py HEAD.md SEEN.json > config.md               HEAD.md is what stands above the rows
    python work/second-version/paths/table.py HEAD.md SEEN.json SEEN.json… > table.md     of tests/paths_folders.py, a file for each part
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


# ---- table.md: whatever lies there and happens ----
LIES = {
    'through a link': 'the folder of all skills there is a link to the shared one', 'old by gh': 'the skill, older, put there by `gh skill`', 'old with linked part': 'the skill, older, its folder `lib` is a link of the person\'s',
    'nothing': 'nothing', 'newest': 'the skill, newest', 'old': 'the skill, older', 'old with own': 'the skill, older, with files of the person\'s', 'old edited with own': 'the skill, older, a line of the person\'s in SKILL.md, with files of theirs',
    'far behind': 'the skill, long out of date', 'far behind edited': 'the skill, long out of date, a line of the person\'s in SKILL.md', 'far behind with own': 'the skill, long out of date, with files of the person\'s', 'far behind edited with own': 'the skill, long out of date, a line of the person\'s in SKILL.md, with files of theirs',
    'other': 'another skill of the name', 'other with own': 'another skill of the name, with a file of the person\'s', 'unknown': 'a skill the person has written', 'empty': 'an empty folder', 'notes': 'a folder with a file, no SKILL.md', 'skills inside': 'a folder with two skills in it', 'file': 'a file',
    'link to shared': 'a link to the shared folder', 'link to old': 'a link to a folder outside with the skill, older', 'link to other': 'a link to a folder outside with another skill', 'link to nothing': 'a link that leads nowhere', 'link into checkout': 'a link into a bigger checkout, the skill',
    'link into other checkout': 'a link into a bigger checkout, another skill', 'link to its clone': 'a link to a clone of the skill', 'link to other clone': 'a link to a clone of another repository',
    'its clone': 'a clone of the skill, behind', 'its clone newest': 'a clone of the skill, newest', 'its clone with own': 'a clone of the skill, behind, with a new file', 'its clone far behind with own': 'a clone of the skill, long out of date, with a new file',
    'its clone far behind edited with own': 'a clone of the skill, long out of date, SKILL.md edited, with a new file', 'its worktree': 'a worktree of a clone of the skill', 'fork': 'a clone of a fork', 'fork that knows ours': 'a clone of a fork, the source its second remote',
    'other worktree': 'a worktree of a clone of another repository', 'other worktree commit': 'the same worktree with a commit of the person\'s', 'own repository': 'a repository of the person\'s own', 'own repository nothing committed': 'a repository of the person\'s own, nothing committed'}
CLONE = {'': '', 'new file': 'with new files', 'file in the way': 'with a new file where the skill has one', 'file for a folder': 'with a new file where the skill has a folder', 'ignored file': 'with ignored files', 'edited': 'edited', 'staged': 'edited, `git add`', 'new file staged': 'a new file, `git add`',
         'hidden edit': 'an edit hidden from git', 'commit': 'with a commit', 'commit pushed': 'with a commit that is pushed', 'branch': 'with a commit on another branch', 'stash': 'with a stash', 'loose commit': 'on a commit that is on no branch', 'detached': 'on no branch', 'tag only': 'with a commit that only a tag has',
         'tag here': 'on a commit that only a tag has', 'short': '`--depth 1`', 'merging': 'in the middle of a merge', 'rebasing': 'in the middle of a rebase', 'lock': 'with git\'s lock left', 'with worktree': 'whose repository another folder uses'}
PLACES = {'shared': 'shared', 'claude': 'Claude Code', 'codex': 'Codex', 'second': 'the other skill'}
DOES = {**SAYS, 'disk full': 'no room on the disk', 'disk has room': 'there is room again', 'no scheduler': 'the scheduler refuses', 'scheduler is back': 'the scheduler works again', 'unfit version': 'a version that may not be installed (with a link in it)',
        'edits': 'the person edits a file that the next version changes and one that it does not', 'puts mine there': 'the person puts a skill of the name there that they have written', 'clones there': 'the person puts a clone of another repository there, with a commit and a new file', 'adds there': 'the person adds a file to what is there', 'commits there': 'the person commits in the clone', 'links parts': 'the person puts links to files of their own in the place of two files of the skill',
        'renames by case': 'a new version, a file has its name in other letters (`Table.txt`)', 'adds next by case': 'the person adds a file of the name of one that comes next, in other letters', 'adds next': 'the person adds a file of the name of one that comes next', 'new version': 'a new version', 'on': '**`add NAME`**', 'on by address': '**`add ADDRESS`**', 'other by address': '**`add` with the address of another source**', 'again': '**the same once more**', 'second on': '**`add` of the other skill**', 'off': '**`remove`**', 'off all': '**`remove-all`**',
        'install': '**`install`** (shared, Claude Code)', 'install shared': '**`install`** (shared)', 'install claude': '**`install`** (Claude Code)', 'install codex': '**`install`** (Codex)', 'install all': '**`install --all`**', 'install other': '**`install` from another source**', 'install other claude': '**`install` from another source** (Claude Code)',
        'take that back': '**the command that the answer shows for going back**', 'new other version': 'a new version of the other source', 'new second': 'a new version of the other skill', 'files do not come': 'the site does not give the files', 'files come': 'the site gives them again', 'no network': 'no network', 'network': 'the network is back',
        'no git': 'git is gone', 'git is back': 'git is back', 'in use': 'nothing may be written in the folder, or (Windows) a program is at work in it', 'set free': 'that is over', 'month': 'a month passes', 'removes': 'the author removes the skill', 'puts back': 'the author puts it back', 'moves and changes': 'the author moves and changes it',
        'moves near another': 'the author moves it and puts another skill in its old folder', 'replaced by another': 'the author replaces it by another skill in the same folder', 'repository deleted': 'the author deletes the repository', 'made anew the same': 'the repository is deleted, and somebody makes one of the name with the same skill',
        'renamed and taken': 'the repository is renamed, and somebody makes another of the old name', 'goes back': 'the author undoes the last version with a new one', 'adds file': 'the person puts a file into the folder', 'deletes folder': 'the person deletes the folder', 'puts other there': 'the person puts another skill of the name there',
        'puts unknown in claude': 'the person puts a skill of their own into Claude Code\'s folder', 'moves to claude': 'the person moves the folder to Claude Code', 'copies to claude': 'the person copies the folder to Claude Code'}
ODD = [   # number, what tests/paths_folders.py has noted, the chain
    (21, r'given way, and the answer|shell complains|yet something has changed', r'clone.*(codex|in use)|codex.*clone|clone'),
    (43, r'not concerned.*Documents/demo|behind the link, but by', 'link to other: install other claude, install'), (44, r'LOST data/same', r'install.* broken .*edits'), (45, r'files of the other', 'puts other there'), (46, r'left behind|left half done|in no folder', r'install.* broken .*, on$'), (47, r'my\.sh', '^unknown'),
    (39, r'codex \(.*(by the promises|nobody says so)|does not name Codex', 'install (all|codex)'), (40, r'only a link in', ''), (41, r'the reason told is another|yet "the version comes"', ''), (42, r'another (one of the name|repository of the same name)', ''),
    (38, r'an empty folder is left', ''), (37, r'holds neither this skill|left half done|is nowhere', 'broken .*(by address|install other)'), (32, r'says "up to date", but in \w+ there is \(.folder|but by the promises: ours', 'made anew the same'), (35, r'LOST', 'puts mine there'), (35, r'says "up to date", but', 'puts mine there'), (36, r'is not kept up to date, and nobody says so', 'puts mine there'), (28, r'will give way later', ''), (30, r'on already", and it is half done', ''), (31, r'"in no folder", and it is half done', ''), (27, r'given way, and the answer', 'broken'), (24, r'says "up to date", but in \w+ there is \(.nothing', '')]
KNOWN = [(26, r'moves near another')]


def lies_there(kind):
    found = []
    for part in kind.split(', '):
        first, _, rest = part.partition(' ')
        place, lies = (first, rest) if first in PLACES and rest else ('shared', part)
        words = LIES.get(lies) or ', '.join(x for x in ('a clone of another repository', CLONE[lies[11:].strip()]) if x)
        found.append((place, words))
    return '; '.join(w if p == 'shared' and len(found) == 1 else f'{PLACES[p]}: {w}' for p, w in found)


def steps_in_words(steps):
    words = []
    for s in steps.split(', '):
        m = re.fullmatch(r'(.*) broken (anywhere|at \d+)', s)
        words.append(DOES[m[1]] + (', **broken off** before ' + ('each of its changes to files in turn' if m[2] == 'anywhere' else 'one of its changes')) if m else DOES[s])
    return ', '.join(words)


def version(who, n):
    return {'ours': f'version {n}', 'second': f'version {n}', 'theirs': f'version {n} of the other source', 'stranger': 'the stranger\'s'}[who]


def told_of_places(r):
    step = [s for s in r['seen'][:r['ended']] if s['at'] == r['seen'][r['ended'] - 1]['at']]
    did, lies = [], []
    for p, last in step[-1]['places'].items():
        was, now = step[0]['places'][p]['was'], last['now']
        if was[0] == now[0] == 'nothing':
            continue
        what = {'nothing': 'nothing', 'file': 'the file', 'folder': '', 'git': 'under git: ', 'link': 'behind the link: '}[now[0]]
        besides = [x for x in now[3] if x not in ('README.md', '.git') and not x.startswith('tools/')]
        if now[1]:
            what += version(now[1], now[2]) + (f', besides {", ".join(besides)}' if besides else '')
        elif now[0] not in ('nothing', 'file'):
            what += 'what was there' if was[:1] + was[3:] == now[:1] + now[3:] else (', '.join(besides[:4]) or 'empty')
        lies.append(f'{PLACES[p]}: {what}')
        if any(s['places'][p]['changed'] for s in step):
            did.append(f'{PLACES[p]}: ' + ('deleted' if now[0] == 'nothing' else f'brought {version(now[1], now[2])}' if now[1] and (was[1:3] != now[1:3]) else 'put right'))
    return '; '.join(did) or 'nothing', '; '.join(lies) or 'nothing', told(step[-1]['said'] or step[-1]['status'])


def told(said):
    said = re.sub(r'"~/\.skill-refresher/skill-refresher\.sh"|curl -fsSL \S+ \| sh( -s --)?', '`skill-refresher`', said)
    said = re.sub(r'(demo|second)   (\S+ [^|]*)\| |; the wait is .*?last checked (DATE|never)', lambda m: f'{m[1]}: ' if m[1] == 'second' else '', said)
    said = re.sub(r'(^| \| )neighbour: not found where[^|]*', '', said) or ('(only a line about the neighbour, which belongs to the test: not found where it is from)' if 'neighbour: ' in said else '')
    return re.sub(r'^ \| ', '', said).replace(' | ', ' / ').replace('|', '/')


def folders(files):
    number = count = 0
    for f in files:
        rows, table = json.load(open(f, encoding='utf-8')), {}
        for r in rows:
            kind, _, steps = r['chain'].partition(': ')
            did, lies, said = told_of_places(r)
            see = {n for n, odd, chain in ODD if any(re.search(odd, o) for o in r['odd']) and re.search(chain, r['chain'])} | {n for n, chain in KNOWN if re.search(chain, r['chain'])}
            if 27 in see:
                see -= {21}
            verdict = f'{"yes, but" if see <= {26, 32} else "no, small" if see <= {21, 23, 24, 25, 26, 27, 28, 29, 30, 33, 34, 36, 38, 40, 41, 42, 47} else "no"}: see {" and ".join(map(str, sorted(see)))}' if see else 'yes' if not r['odd'] else '**?** ' + ' / '.join(r['odd'])[:300]
            if 'ends' in r:
                said = f'({r["changes"]} places to break it off) ' + ' **or** '.join(dict.fromkeys(told(x) or 'nothing' for x in r['says']))
                did, lies = 'after every one of them, in the end', ' **or** '.join(sorted({'; '.join(f'{PLACES[x.split(": ", 1)[0]]}: ' + re.sub(r'(ours|theirs|second|stranger) (\d+)', lambda m: version(m[1], m[2]), {'folder': 'no version of either skill'}.get(x.split(': ', 1)[1], x.split(': ', 1)[1])) for x in e.split('; ') if x) for e in r['ends']}))
            table.setdefault((steps, did, lies, said, verdict), []).append(lies_there(kind))
        name = re.sub(r'.*[/\\]|\.json$', '', f)
        print(f'\n## {PARTS[name.removesuffix('-git')] + ', under git' if name.endswith('-git') and name not in PARTS else PARTS[name]}\n\n`--group {name}`, {len(rows)} chains.\n\n| | What happened, in order | What had been there | What the program did | In the folders afterwards | What it said | As promised? |\n|---|---|---|---|---|---|---|')
        for (steps, did, lies, said, verdict), kinds in table.items():
            number += 1
            count += len(kinds)
            print(f'| {number} | {steps_in_words(steps)} | {" **or** ".join(dict.fromkeys(kinds))} | {did} | {lies} | {said} | {verdict} |')
    return number, count


PARTS = {'lies': 'Whatever lies there, not under git, and each command', 'lies-git': 'Whatever lies there, under git, and each command', 'sources': 'From one source to another and back', 'person': 'What the person does while the skill is on', 'author': 'What the author does',
         'several': 'Several skills, and turning off', 'hindered': 'What keeps it from its work', 'broken-day': 'Broken off, and then the next day', 'broken-again': 'Broken off, and then a command', 'broken-off': 'Broken off, and then turned off', 'broken-own': 'Broken off beside files of the skill that the person has edited, or has one of the same name of', 'broken-person': 'Broken off, and the person comes before the program', 'broken-twice': 'Broken off, and once more; a folder that is there twice'}


def main():
    head, rows = open(sys.argv[1], encoding='utf-8').read(), json.load(open(sys.argv[2], encoding='utf-8'))
    if 'places' in rows[0]['seen'][0]:
        print(head.rstrip())
        return folders(sys.argv[2:])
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


if __name__ == "__main__":
    main()
