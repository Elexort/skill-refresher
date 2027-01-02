"""The second part of the chains of paths.py, which starts them: whatever can lie in the place of a skill, and what becomes of it.

A chain is "LIES, claude LIES, codex LIES, second LIES: step, step": what lies in the shared folder, in that of Claude Code, in Codex's own, and as another skill called "second" in the shared folder; what is not named is not there.
What can lie there is the functions of Folders beginning with lay_, with a blank for the underscore. A step "install broken at 7" is killed before the seventh change it makes to files; "install broken anywhere" is tried anew for every one of them.
"install silent at 7": the seventh question of that start gets no answer, nor does the same one again within some seconds; "refused at 7": it gets a 429; "cut off at 7": nothing is answered from that question on, until the program pauses or ends. "anywhere" as above, and each such run is held against the chain with all answers.
Whatever the person had and the program replaces has to lie in the folder for temporary files, whole, and the note in the skill's folder has to say so: Case.moved, for both parts. "temp on another disk" puts that folder elsewhere, "temp refuses" forbids it, "temp cleared" empties it.
What else has to come of a step is worked out in Folders.may from README and the decisions, not from the script.
"""
import hashlib, json, os, pathlib, random, re, shutil, signal, subprocess, threading, time
import paths, test
from paths import Case, Place, called, data, is_link
from test import AGENTS, CLAUDE, CODEX, ME, WINDOWS, WORK, by_gh, link, md, world
from hosts import git as at_host, wipe

NAMES = {'shared': (AGENTS, 'demo'), 'claude': (CLAUDE, 'demo'), 'codex': (CODEX, 'demo'), 'second': (AGENTS, 'second')}
OURS, THEIRS, FORK = 'maker/skills', 'other/demo', 'fan/demo'
LONG_AGO = [f'line {i} as it was long ago, in other words altogether' for i in range(12)]
LONG = [f'line {i} of the skill, as its author wrote it' for i in range(12)]


def ours(n, name='demo', far=False):
    """far: of the text less than half is still in the next version"""
    return {'SKILL.md': md(name, *(LONG[:3] + LONG_AGO[3:] if far else LONG), f'version {n}'), 'tool.sh': ('run', f'echo ours, the tool of version {n}\n'), 'lib/table.txt': f'the table of version {n}\n', f'lib/part{n}.txt': f'only version {n} has this\n', 'data/same.txt': 'same\n'}


def blob(content):
    return hashlib.sha1(b'blob %d\0' % len(content) + content).hexdigest()


def theirs(n):
    return {'SKILL.md': md('demo', *[f'quite another text {i}' for i in range(12)], f'number {n}'), 'tool.sh': ('run', f'echo other, the tool of version {n}\n'), 'scripts/x.sh': ('run', f'echo x, the script of version {n}\n'), f'gone/b{n}.txt': 'b\n'}


# ---- The kill: every change to a file outside the temporary folder is counted, and before the one asked for, by its number or by the file that it makes, everything is ended ----
COUNTED = r'''#!/bin/sh
case " $* " in *" $HOME/tmp/"*" $HOME/tmp/"*|*" $HOME/tmp/"*) mine=1; for a; do case $a in "$HOME/tmp/"*|-*) ;; "$HOME"/*|[!/]*) mine= ;; esac; done ;; *) mine= ;; esac
case "NAME $*" in "git "*) case " $* " in *" update-ref "*|*" reset "*|*" checkout "*|*" merge "*|*" fetch "*|*" clone "*|*" stash "*|*" worktree "*) ;; *) mine=1 ;; esac ;; esac   # git that only looks is no change
if [ -z "$mine" ]; then
    echo "NAME $*" >> "$SR_KILL/done"; n=$(wc -l < "$SR_KILL/done")
    [ $((n)) != "$SR_AT" ] || kill -9 0
    for to; do :; done; [ "$to" != "$SR_AT" ] || kill -9 0
    # git writes a clone's files one after the other: it can be broken off with half of one there.
    case "$SR_HALF NAME $*" in "1 git "*" checkout "*)
        echo "NAME, broken off in the middle, or right after it if it writes none of these files: $*" >> "$SR_KILL/done"; n=$(wc -l < "$SR_KILL/done")
        if [ $((n)) = "$SR_AT" ]; then
            d= was=; for a; do [ "$was" != -C ] || d=$a; was=$a; done
            g=$(REAL -C "$d" rev-parse --absolute-git-dir); top=$(REAL -C "$d" rev-parse --show-toplevel); at=$SR_KILL/at
            /bin/mkdir -p "$g/info"; printf '**/%s filter=stop\n' data/same.txt/in.txt data/same.txt tool.sh > "$g/info/attributes"
            REAL -C "$d" config filter.stop.smudge "head -c 3 > $SR_KILL/half; echo %f > $at; sleep 20"
            REAL "$@" & p=$!
            until [ -s "$at" ] || ! kill -0 $p 2>/dev/null; do sleep .1; done
            if [ -s "$at" ]; then kill -9 $p; f=$top/$(cat "$at"); /bin/mkdir -p "$(dirname "$f")"; cat "$SR_KILL/half" > "$f"; fi
            REAL -C "$d" config --remove-section filter.stop; /bin/rm -f "$g/info/attributes" "$g/index.lock"; kill -9 0
        fi ;; esac
    # What goes to another disk is copied and then deleted: it can be broken off in the middle of either, with these files there or with those.
    if [ -n "$SR_FAR" ] && case "NAME $1" in "cp -RPp") : ;; "rm -rf") [ -d "$2" ] ;; *) false ;; esac; then
        for end in head tail; do
            [ -d "$2" ] || [ $end = head ] || continue
            echo "NAME, broken off in the middle ($end): $*" >> "$SR_KILL/done"; n=$(wc -l < "$SR_KILL/done")
            [ $((n)) = "$SR_AT" ] || continue
            if [ NAME = cp ] && [ ! -d "$2" ]; then head -c 3 "$2" > "$to"; kill -9 0; fi
            if [ NAME = cp ]; then /bin/cp -RPp "$2" "$to"; half=$to; else half=$2; fi
            find "$half" -type f | LC_ALL=C sort | $end -n 2 | while read -r x; do /bin/rm -f "$x"; done; kill -9 0
        done
    fi
fi
exec REAL "$@"
'''
FAR_COPY = r'''#!/bin/sh
# cp to another disk: that is full, or what comes out is not the same
if [ "$1" = -RPp ]; then case $3 in "$SR_AWAY"*)
    if [ -e "$HOME/other-disk-is-full" ]; then
        if [ -d "$2" ]; then mkdir -p "$3"; f=$(cd "$2" && find . -type f | head -n 1); mkdir -p "$(dirname "$3/$f")"; head -c 3 "$2/$f" > "$3/$f"; else head -c 3 "$2" > "$3"; fi
        echo "cp: error writing '$3': No space left on device" >&2; exit 1
    elif [ -e "$HOME/copies-differ" ]; then
        /bin/cp "$@" || exit; find "$3" -type f | tail -n 1 | while IFS= read -r x; do chmod u+w "$x"; printf '~' | dd of="$x" conv=notrunc 2>/dev/null; done; exit 0
    fi ;; esac
fi
exec "$0.suite" "$@"
'''
CLASS = r'''
using System; using System.IO; using System.Text;
public static class SrStep { public static void Go(string what) { var home = Environment.GetEnvironmentVariable("USERPROFILE"); if (what.StartsWith(home + "\\tmp\\", StringComparison.OrdinalIgnoreCase)) return;
    var log = Environment.GetEnvironmentVariable("SR_KILL") + "\\done"; File.AppendAllText(log, what + "\n"); var at = Environment.GetEnvironmentVariable("SR_AT"); if (File.ReadAllLines(log).Length.ToString() == at || string.Equals(what, at, StringComparison.OrdinalIgnoreCase)) System.Diagnostics.Process.GetCurrentProcess().Kill(); } }
public static class SrFile {
    public static void Delete(string a) { SrStep.Go(a); File.Delete(a); }
    public static void Move(string a, string b) { SrStep.Go(b); File.Move(a, b); }
    public static void Replace(string a, string b, string c, bool d) { SrStep.Go(b); File.Replace(a, b, string.IsNullOrEmpty(c) ? null : c, d); }
    public static void MoveFile(string a, string b, bool c) { SrStep.Go(b); Microsoft.VisualBasic.FileIO.FileSystem.MoveFile(a, b, c); }
    public static void Copy(string a, string b) { SrStep.Go(b); File.Copy(a, b); }
    public static void Copy(string a, string b, bool c) { SrStep.Go(b); File.Copy(a, b, c); }
    public static void WriteAllText(string a, string b) { SrStep.Go(a); File.WriteAllText(a, b); }
    public static void WriteAllText(string a, string b, Encoding c) { SrStep.Go(a); File.WriteAllText(a, b, c); }
    public static void WriteAllLines(string a, string[] b) { SrStep.Go(a); File.WriteAllLines(a, b); }
    public static void WriteAllLines(string a, string[] b, Encoding c) { SrStep.Go(a); File.WriteAllLines(a, b, c); }
    public static void WriteAllBytes(string a, byte[] b) { SrStep.Go(a); File.WriteAllBytes(a, b); }
    public static void SetAttributes(string a, FileAttributes b) { SrStep.Go(a); File.SetAttributes(a, b); } }
public static class SrFolder {
    public static DirectoryInfo CreateDirectory(string a) { if (!Directory.Exists(a)) SrStep.Go(a); return Directory.CreateDirectory(a); }
    public static void Delete(string a) { SrStep.Go(a); Directory.Delete(a); }
    public static void Delete(string a, bool b) { SrStep.Go(a); Directory.Delete(a, b); }
    public static void Move(string a, string b) { SrStep.Go(b); Directory.Move(a, b); } }
'''


def killing():
    """The script, or the tools it is given, with a counter of changes; made once"""
    where = WORK / 'killing'
    if where.exists():
        return where
    where.mkdir()
    if WINDOWS:
        def counted(t):
            t = re.sub(r'\[(?:IO\.File|Microsoft\.VisualBasic\.FileIO\.FileSystem)\]::(Delete|Move|MoveFile|Replace|Copy|WriteAllText|WriteAllLines|WriteAllBytes|SetAttributes)\(', r'[SrFile]::\1(', t)
            t = re.sub(r'\[IO\.Directory\]::(CreateDirectory|Delete|Move)\(', r'[SrFolder]::\1(', t)
            t = re.sub(r'(\$(?:i|folder))\.Delete\(\)', r'[SrStep]::Go(\1.FullName); \1.Delete()', t)
            return t.replace('(Get-Item -LiteralPath $Path -Force).Delete()', '[SrStep]::Go($Path); (Get-Item -LiteralPath $Path -Force).Delete()')
        harmless = {'Exists', 'Open', 'GetAttributes', 'GetFiles', 'GetDirectories', 'GetFileSystemEntries', 'GetLastWriteTimeUtc', 'GetCreationTimeUtc', 'SetLastAccessTimeUtc', 'ReadAllLines', 'ReadAllText', 'ReadAllBytes',
                    'Create'}   # of a file that another step puts in place
        uncounted = set(re.findall(r'\[(?:IO\.File|IO\.Directory|Microsoft\.VisualBasic\.[\w.]+)\]::(\w+)', counted(test.SCRIPT.read_text(encoding='utf-8')))) - harmless
        assert not uncounted, f'no chain would end the program before {uncounted}'
        t = counted(test.patched())
        at = re.search(r"(?m)^\s*\$Web = '", t).start()
        (where / 'steps.cs').write_text(CLASS, encoding='utf-8')   # built once, beforehand: the compiler cannot do with the letters in the made-up home
        subprocess.run(['powershell', '-NoProfile', '-Command', f"Add-Type -Path '{where}\\steps.cs' -OutputAssembly '{where}\\steps.dll' -ReferencedAssemblies Microsoft.VisualBasic"], check=True, capture_output=True)
        (where / test.SCRIPT.name).write_text(t[:at] + f"Add-Type -Path '{where}\\steps.dll'\n" + t[at:], encoding='utf-8', newline='\n')
    else:
        for tool in 'mv', 'rm', 'rmdir', 'mkdir', 'ln', 'cp', 'chmod', 'git':
            under = WORK / 'bin' / tool   # the suite has a cp of its own there
            real = str(under) if under.exists() else shutil.which(tool)
            (where / tool).write_text(COUNTED.replace('NAME', tool).replace('REAL', real))
            (where / tool).chmod(0o755)
    return where


def kill(h, args, at=None, file=None, half=False):
    """The program with these arguments is ended before its change number `at`, or the first that makes `file`: (the changes that it came to, was it ended)"""
    d, log = killing(), WORK / f'kill{test.Home.count}'
    wipe(log)
    log.mkdir()
    (log / 'done').write_text('')
    env = {**h.env(), 'SR_KILL': str(log), 'SR_AT': str(file or at), 'SR_HALF': '1' if half else ''}
    cmd = h.cmd(*args)
    if WINDOWS:
        script = d / test.SCRIPT.name
        if h.installed().exists():
            shutil.copy(script, h.installed())
        else:
            cmd[cmd.index(str(test.program()))] = str(script)
    else:
        env['PATH'] = f'{d}:{env["PATH"]}'
    r = subprocess.run(cmd, env=env, cwd=WORK, stdin=subprocess.DEVNULL, capture_output=True, **({} if WINDOWS else {'start_new_session': True}))
    done = (log / 'done').read_text(encoding='utf-8', errors='replace').splitlines()
    ended = r.returncode not in (0, 1) if file else len(done) >= at
    h.out, h.code = '' if ended else (r.stdout + r.stderr).decode('utf-8', 'replace').replace('\r\n', '\n'), r.returncode
    if WINDOWS and h.installed().exists():
        h.installed().write_bytes(test.program().read_bytes())
    wipe(h.temp)
    h.temp.mkdir()
    return done, ended


class Silence:
    """The host does not answer one question of a start, the at-th that comes: no connection, or with `refused` a 429. Nor does it if the same is asked again at once; after some seconds, or once the program has paused, it does.
    With `for_good` the network is gone: from that question on none gets an answer, until the program has paused."""
    SECONDS = 5

    def __init__(self, at, kind, before):
        self.at, self.refused, self.for_good, self.before = at, kind == 'refused', kind == 'cut off', before   # before: what else is wrong with the hosts
        self.asked, self.unanswered, self.question, self.since, self.lock = [], [], None, 0, threading.Lock()
        self.paused = WORK / f'paused{test.Home.count}'
        self.paused.unlink(missing_ok=True)

    def __call__(self, asked):
        with self.lock:   # many come at once
            self.asked.append(asked)
            if len(self.asked) == self.at:
                self.question, self.since = asked, time.time()
            if self.question and (self.for_good or asked == self.question and time.time() - self.since < self.SECONDS) and not self.paused.exists():
                self.unanswered.append(asked)
                return (429, b'Too many requests') if self.refused else 'silent'
        return self.before and self.before(asked)


class Folders(Case):
    git_kind, half, hand, mine, hidden = False, {}, [], None, False
    kill_at = steps_done = None; unreached = ()   # unreached: steps that came to their end before the place at which they were to be broken off
    halves = False   # may git be broken off with half of a file there?
    muted, silence = False, None   # one question of the next start gets no answer
    after_break, gone = False, None   # gone: what has become of the author's

    def __init__(self, text):
        self.text = text
        self.kind, _, steps = text.partition(': ')
        self.steps = steps.split(', ')
        self.odd, self.seen = [], []
        self.h = h = Place()
        if Place.lines:
            Place.lines.write_text('')
        self.slots, self.lies, self.before_gh = {}, {}, {}   # before_gh: {what `gh skill` has made of a SKILL.md: the author's}
        for part in self.kind.split(', '):
            first, _, rest = part.partition(' ')
            place, kind = (first, rest) if first in NAMES and rest else ('shared', part)
            self.lies[place] = kind
        root = any(k.startswith(('its clone', 'link to its clone', 'fork', 'its worktree')) for k in self.lies.values())
        self.under = '' if root else 'skills/demo/'
        self.under_at_first = self.under
        self.repos, self.pushed, self.all = {}, {}, {}   # pushed: the commits of the versions
        self.in_the_way = set()   # files of the person's own where a file or a folder of a later version has no room beside them
        self.lies_in_folder = set()   # theirs in a folder that a later version may make a file of
        self.ours_name = 'maker/demo' if root else OURS
        self.installed = {}   # {file: hash} of the version that the program has put there
        self.page = {'ours': f'https://github.com/{self.ours_name}' + ('' if root else '/tree/main/skills/demo'), 'theirs': f'https://github.com/{THEIRS}', 'second': f'https://github.com/{OURS}/tree/main/skills/second'}
        self.r = self.repos['ours'] = world.repo(self.ours_name, age=100)
        self.n = {'ours': 0, 'theirs': 0, 'second': 0}
        self.versions = {'ours': [], 'theirs': [], 'second': []}   # [files, when], the newest last
        self.publish('ours', ago=90, files=ours(1, far=True) if 'far behind' in self.kind else None)
        if 'second' in self.lies:   # in the order of the days, as a log is
            self.repos['second'] = world.repo(OURS, age=100) if root else self.r
            self.publish('second', ago=90)
        self.publish('ours', ago=20)
        self.repos['theirs'] = world.repo(THEIRS, age=100)
        self.publish('theirs', ago=80)
        world.catalogue.append(('demo', self.ours_name, 5))
        if 'second' in self.lies:
            self.publish('second', ago=20)
            world.catalogue.append(('second', OURS, 5))
        for d in '.claude', '.codex':
            h.path(d).mkdir()
            h.path(d, 'settings').write_text('x')
        self.linked = None   # a part of the skill that is a link, and where it leads
        self.precious, self.commits, self.links = {}, {}, {}   # what is nowhere else: {text: where}, {commit: what}
        for place, kind in self.lies.items():
            folder, name = NAMES[place]
            self.at = h.path(folder, name)
            self.slots[place] = self.at
            self.at.parent.mkdir(parents=True, exist_ok=True)
            self.place_name = place
            getattr(self, 'lay_' + kind.replace(' ', '_'))()
        for place in NAMES:
            if place != 'second' or 'second' in self.lies:
                self.slots.setdefault(place, h.path(*NAMES[place]))
        self.copies = {p: 'plain' for p in self.slots.values()}
        self.turned, self.is_on, self.said_before = None, None, ''
        self.obstacle = bool(self.linked)   # only the person can take the link away
        self.owed, self.told_lost, self.knew = {}, set(), set()
        self.half_done = set()
        self.unsure, self.leftover = {}, {}   # folders whose version nobody could tell when they were taken on, until one has been put there; what lay in such a one, for older files of the author's stay in it
        self.besides = {}   # what lay in a folder besides the files of the version there
        self.came_from = {}   # whose skill a folder that is updated had from the program
        self.at_kill, self.on_before, self.broken_target = {}, {}, None   # what lay there when a start was killed, what was on before it, whose skill it was to bring
        self.refuses = False   # nothing can be put into the folder for temporary files
        self.seen_away, self.unnoted, self.former = set(), set(), {}   # former: {place: what lay there when it was last moved away whole}
        self.stays = {}   # {place: what nothing may change there}
        self.unanswered = []
        self.gone_again = set()   # numbers of the author's versions that they have taken back
        self.touched = set()   # files of the version that the person has edited, or has one of the same name of
        h.put(AGENTS, {'SKILL.md': md('neighbour', 'not concerned'), 'config.json': 'x'}, name='neighbour')
        h.put(AGENTS, {'loose.txt': 'x'}, name=None)
        self.beside = self.outside()

    # ---- the authors ----
    def publish(self, who, ago=0, new=False, files=None):
        self.n[who] += 1
        n = self.n[who]
        files = files or {'ours': ours, 'theirs': theirs, 'second': lambda n: ours(n, 'second')}[who](n)
        r = self.repos[who]
        under = {'ours': self.under, 'theirs': '', 'second': 'skills/second/'}[who]
        was = {k: None for k in r.files if k.startswith(under) and k != 'README.md'}
        c = r.push({**was, **{under + k: v for k, v in files.items()}, **({} if who == 'theirs' or who == 'ours' and not under else {'README.md': 'x'})}, ago=ago, new=new)
        self.versions[who].append((files, world.now() - ago * 86400))
        self.pushed.setdefault(who, []).append(c)
        self.all[c] = files
        if who == 'ours' and 'data/same.txt' in files:
            self.in_the_way |= self.lies_in_folder
        return c

    def new_version(self):
        self.publish('ours')

    def renames_by_case(self):
        """a new version, one of its files has the same name in other letters"""
        files = ours(self.n['ours'] + 1)
        files['lib/Table.txt'] = files.pop('lib/table.txt')
        self.publish('ours', files=files)

    def changes_tool(self):
        """a new version whose SKILL.md is that of the one before"""
        self.publish('ours', files={**self.versions['ours'][-1][0], 'tool.sh': ('run', f'echo ours, a better tool {self.n["ours"] + 1}\n')})

    def brings_folder(self):
        """a new version with a folder that the skill has not had"""
        n = self.n['ours'] + 1
        self.publish('ours', files={**ours(n), 'extra/deep.txt': f'in a folder that came with {n}\n'})

    def turns_file_into_folder(self):
        """a new version; `new version` after it makes a file of the folder again"""
        n = self.n['ours'] + 1
        files = ours(n)
        del files['data/same.txt']
        self.publish('ours', files={**files, 'data/same.txt/in.txt': f'version {n} has this where a file was\n', 'data/same.txt/more.txt': f'and version {n} has this\n'})

    def git_stops_halfway(self):
        """from now on the places where a start can be broken off have those in which git has half of a file there (not on Windows: there `wait broken off halfway` of paths.py does it)"""
        self.halves = True

    def new_second(self):
        self.publish('second')

    def new_other_version(self):
        self.publish('theirs')

    def unfit_version(self):
        """with a link in it, which is never installed"""
        self.r.push({self.under + 'more': ('link', '../../../secret'), self.under + 'tool.sh': ('run', 'echo unfit\n')})

    def removes(self):
        self.r.push({k: None for k in self.r.files if k.startswith(self.under)} | {'README.md': 'nothing here'})
        self.gone = 'removed'

    def puts_back(self):
        files = self.versions['ours'][-1][0]
        self.r.push({self.under + k: v for k, v in files.items()})
        self.gone = None

    def moves(self):
        files = self.versions['ours'][-1][0]
        was, self.under = self.under, 'tools/new-place/'
        self.r.push({**{was + k: None for k in files}, **{self.under + k: v for k, v in files.items()}, 'README.md': 'x'})

    def moves_and_changes(self):
        self.moves()
        self.publish('ours')

    def moves_near_another(self):
        """and another skill of the name is put in the former place"""
        was = self.under
        self.moves()
        self.r.push({was + k: v for k, v in theirs(7).items()})
        self.comes_as_ours(theirs(7))   # what the author puts in the recorded folder is the next version

    def comes_as_ours(self, files):
        self.versions['ours'].append((files, world.now()))
        self.pushed['ours'].append(self.r.log[-1][1])

    def replaced_by_another(self):
        """in the very folder: another skill, all of it"""
        self.r.push({**{k: None for k in self.r.files if k.startswith(self.under) and k != 'README.md'}, **{self.under + k: v for k, v in theirs(8).items()}})
        self.comes_as_ours(theirs(8))

    def repository_renamed(self):
        world.rename(self.r, 'maker/new-name')

    def repository_deleted(self):
        world.delete(self.r)
        self.gone = 'deleted'

    def made_anew_the_same(self):
        """deleted, and somebody makes one of the name with the same files and a new version"""
        files = {self.under + k: v for k, v in ours(9).items()}
        world.delete(self.r)
        self.taken_by({**files, **({'README.md': 'x'} if self.under else {})}, ours(9))
        self.gone = 'anew'

    def taken_by(self, files, version):
        self.stranger = world.repo(self.ours_name, files, age=1)
        self.versions['stranger'] = [[version, world.now() - 86400]]
        self.pushed['stranger'] = [self.stranger.log[-1][1]]

    def renamed_and_taken(self):
        """renamed, and a stranger takes the former name"""
        self.repository_renamed()
        self.taken_by({self.under + k: v for k, v in theirs(9).items()}, theirs(9))

    def rewrites(self):
        self.publish('ours', new=True)

    def goes_back(self):
        """a new version with the files of the one before"""
        self.publish('ours', files=self.versions['ours'][-2][0])

    def withdrawn(self):
        """main is set back by force to the version before"""
        self.taken_back = self.pushed['ours'][-1], self.versions['ours'][-1][0]
        self.gone_again.add(len(self.versions['ours']))
        self.main_is(self.pushed['ours'][-2], self.versions['ours'][-2][0])

    def undone(self):
        """the same by a commit"""
        self.taken_back = None, self.versions['ours'][-1][0]
        self.gone_again.add(len(self.versions['ours']))
        self.goes_back()

    def published_again(self):
        c, files = self.taken_back
        self.main_is(c, files) if c else self.publish('ours', files=files)

    def main_is(self, c, files):
        at_host(self.r.dir, 'update-ref', f'refs/heads/{self.r.main}', c)
        self.r.files = {**{k: v for k, v in self.r.files.items() if not k.startswith(self.under)}, **{self.under + k: v for k, v in files.items()}}
        self.r.log.append((world.now(), c))
        self.versions['ours'].append((files, world.now()))
        self.pushed['ours'].append(c)

    def one_day(self):
        world.later(1)

    def half_a_day(self):
        world.later(.5)

    def look(self):
        """the daily start, now"""
        self.program(daily=0, name='day')

    # ---- what can lie there ----
    def write(self, files, at=None):
        at = at or self.at
        for f, v in files.items():
            (at / f).parent.mkdir(parents=True, exist_ok=True)
            (at / f).write_bytes(data(v))
            if isinstance(v, tuple):
                (at / f).chmod(0o755)

    def own(self, name, at=None, text=None):
        """a file that is nowhere else"""
        at = at or self.at
        text = (text or f'only here: {self.place_name} {name}\n').encode()
        (at / name).parent.mkdir(parents=True, exist_ok=True)
        (at / name).write_bytes(text)
        self.precious = {t: w for t, w in self.precious.items() if w != (self.place_name, name)}   # they have overwritten it themselves
        self.precious[text] = (self.place_name, name)

    def lay_nothing(self):
        pass

    def lay_newest(self):
        self.write(self.versions['second' if self.place_name == 'second' else 'ours'][1][0])

    def lay_old(self):
        self.write(self.versions['second' if self.place_name == 'second' else 'ours'][0][0])

    def lay_old_with_own(self):
        self.lay_old()
        self.own('login.txt')
        self.own('notes/mine.txt')

    def edited(self):
        """a line of the person's in SKILL.md"""
        with open(self.at / 'SKILL.md', 'ab') as f:
            f.write(b'a line of mine\n')

    def lay_old_edited_with_own(self):
        self.lay_old_with_own()
        self.edited()

    lay_far_behind = lay_old
    lay_far_behind_with_own = lay_old_with_own
    lay_far_behind_edited_with_own = lay_old_edited_with_own

    def lay_far_behind_edited(self):
        self.lay_old()
        self.edited()

    def lay_old_by_gh(self):
        """put there by `gh skill`, which writes into SKILL.md where it is from"""
        self.lay_old()
        p = self.at / 'SKILL.md'
        tree = at_host(self.r.dir, 'rev-parse', f'{self.pushed["ours"][0]}:{self.under.rstrip("/")}').decode().strip()
        its = by_gh(p.read_text(encoding='utf-8'), 'maker/skills', 'skills/demo', tree).encode()
        self.before_gh[its] = p.read_bytes()
        p.write_bytes(its)
        for f in self.at.rglob('*'):   # the oldest of its files says when gh has put it there
            os.utime(f, (world.now(),) * 2)

    def lay_old_with_linked_part(self):
        """one of its folders is a link to a folder outside"""
        self.lay_old()
        outside = self.h.path('Documents/lib')
        outside.parent.mkdir(exist_ok=True)
        shutil.move(self.at / 'lib', outside)
        link(self.at / 'lib', outside)
        self.linked = self.at / 'lib', outside

    def lay_other(self):
        self.write(self.versions['theirs'][0][0])
        if self.at.name != 'demo':
            self.write({'SKILL.md': md(self.at.name, *[f'one more text {i}' for i in range(12)])})

    def lay_other_with_own(self):
        self.lay_other()
        self.own('login.txt')

    def lay_unknown(self):
        """a skill that the person has written, nowhere published"""
        self.write({'SKILL.md': md(self.at.name, *[f'my own words {i}' for i in range(12)]), 'my.sh': 'echo mine\n'})
        self.precious[(self.at / 'SKILL.md').read_bytes()] = (self.place_name, 'SKILL.md')

    def lay_empty(self):
        self.at.mkdir()

    def lay_notes(self):
        """no SKILL.md"""
        self.own('mine.txt')

    def lay_skills_inside(self):
        self.write({'one/SKILL.md': md('one', 'x'), 'two/SKILL.md': md('two', 'y')})
        self.precious.update({(self.at / f'{k}/SKILL.md').read_bytes(): (self.place_name, f'{k}/SKILL.md') for k in ('one', 'two')})

    def lay_file(self):
        self.at.write_bytes(b'only here: a file\n')
        self.precious[b'only here: a file\n'] = (self.place_name, '')

    # -- links --
    def lay_link_to_shared(self):
        link(self.at, self.h.path(AGENTS, self.at.name))

    def lay_through_a_link(self):
        """the program's whole folder of skills is a link to the shared one, so what lies there is there twice"""
        shared = self.h.path(AGENTS)
        shared.mkdir(parents=True, exist_ok=True)
        if self.at.parent.exists():
            self.at.parent.rmdir()
        link(self.at.parent, shared)

    def away(self, files, name='Documents/demo'):
        d = self.h.path(name)
        self.write(files, d)
        link(self.at, d)
        return d

    def lay_link_to_old(self):
        self.away(self.versions['ours'][0][0])

    def lay_link_to_other(self):
        self.away(self.versions['theirs'][0][0])

    def lay_link_to_nothing(self):
        d = self.away({'x': 'x'})
        wipe(d)

    def lay_link_into_checkout(self):
        self.checkout(self.versions['ours'][0][0])

    def lay_link_into_other_checkout(self):
        self.checkout(self.versions['theirs'][0][0])

    def checkout(self, files):
        self.write(files, self.h.path('dev/skills/demo'))
        self.write({'README.md': 'dev'}, self.h.path('dev'))
        dev = self.h.path('dev')
        for a in ['init', '-q', '-b', 'main'], ['add', '-A'], [*ME, 'commit', '-q', '-m', 'all']:
            self.git(*a, where=dev)
        link(self.at, dev / 'skills/demo')

    def lay_link_to_its_clone(self):
        self.clone('ours', self.h.path('dev/demo'), back=1)
        link(self.at, self.h.path('dev/demo'))

    def lay_link_to_other_clone(self):
        self.clone('theirs', self.h.path('dev/demo'))
        link(self.at, self.h.path('dev/demo'))

    # -- under git --
    def clone(self, who, at=None, back=0, more=()):
        at, r = at or self.at, self.repos[who]
        at.parent.mkdir(parents=True, exist_ok=True)
        world.clone('-c', 'core.autocrlf=false', *more, f'{world.web}github.com/{r.name}.git', str(at))
        g = lambda *a: self.git(*a, where=at)
        g('remote', 'set-url', 'origin', f'https://github.com/{r.name}.git')
        if back:
            g('reset', '-q', '--hard', f'HEAD~{back}')
            g('update-ref', 'refs/remotes/origin/main', 'HEAD')
        return g

    def lay_its_clone(self):
        self.clone('ours', back=1)

    def lay_its_clone_newest(self):
        self.clone('ours')

    def lay_its_clone_with_own(self):
        self.lay_its_clone()
        self.own('login.txt')

    def lay_its_clone_far_behind_with_own(self):
        self.lay_its_clone_with_own()

    def lay_its_clone_far_behind_edited_with_own(self):
        self.lay_its_clone_with_own()
        self.edited()

    def for_worktree(self, whose):
        """the clone that a worktree belongs to, another one for each folder"""
        return self.clone(whose, next(f for f in map(self.h.path, ('dev/main', 'dev/main2')) if not f.exists()))

    def lay_its_worktree(self):
        self.for_worktree('ours')('worktree', 'add', '-q', '-b', 'here', str(self.at))
        self.git('reset', '-q', '--hard', 'HEAD~1', where=self.at)

    def fork(self):
        """somebody's fork of ours, one commit further"""
        r = self.repos.get('fork')
        if not r:
            r = self.repos['fork'] = world.repo(FORK, age=50, parent=self.r)
            at_host(self.r.dir, 'push', '-q', str(r.dir), 'main:main')
            r.files, r.log = dict(self.r.files), list(self.r.log)
            r.push({'fork.txt': 'by the fork\n'}, ago=10)
        return r

    def lay_fork(self):
        self.fork()
        self.clone('fork')

    def lay_fork_that_knows_ours(self):
        self.lay_fork()
        self.git('remote', 'add', 'upstream', f'https://github.com/{self.ours_name}.git', where=self.at)

    def lay_other_clone(self):
        self.clone('theirs')

    def lay_other_clone_new_file(self):
        self.clone('theirs')
        self.own('login.txt')
        self.own('scripts/mine.txt')

    def lay_other_clone_file_in_the_way(self):
        """new files of theirs, one where ours has a file, one where ours has a folder"""
        self.clone('theirs')
        self.own('lib/table.txt')

    def lay_other_clone_file_for_a_folder(self):
        self.clone('theirs')
        self.own('lib')

    def lay_other_clone_ignored_file(self):
        self.clone('theirs')
        (self.at / '.git/info/exclude').write_text('.env\nvenv/\n')
        self.own('.env')
        self.own('venv/lib/x.py')

    def lay_other_clone_edited(self):
        self.clone('theirs')
        self.own('scripts/x.sh')

    def lay_other_clone_staged(self):
        self.lay_other_clone_edited()
        self.git('add', '-A', where=self.at)

    def lay_other_clone_new_file_staged(self):
        self.clone('theirs')
        self.own('mine.txt')
        self.git('add', '-A', where=self.at)

    def lay_other_clone_hidden_edit(self):
        self.lay_other_clone_edited()
        self.git('update-index', '--skip-worktree', 'scripts/x.sh', where=self.at)

    def committed(self, what='a commit'):
        (self.at / 'mine.txt').write_text('committed only here\n')
        self.git('add', '-A', where=self.at)
        self.git(*ME, 'commit', '-q', '-m', 'mine', where=self.at)
        c = self.git('rev-parse', 'HEAD', where=self.at)
        self.commits[c] = (self.place_name, what)
        return c

    def lay_other_clone_commit(self):
        self.clone('theirs')
        self.committed()

    def lay_other_clone_commit_pushed(self):
        """to a repository of the person's own"""
        self.clone('theirs')
        c = self.committed()
        mine = world.repo('me/mine', {'x': 'x'})
        self.git('push', '-q', str(mine.dir), 'HEAD:refs/heads/mine', where=self.at)
        self.git('update-ref', 'refs/remotes/mine/mine', c, where=self.at)

    def lay_other_clone_branch(self):
        self.clone('theirs')
        self.git('checkout', '-q', '-b', 'own', where=self.at)
        self.committed('a commit on another branch')
        self.git('checkout', '-q', 'main', where=self.at)

    def lay_other_clone_stash(self):
        self.clone('theirs')
        (self.at / 'scripts/x.sh').write_text('stashed\n')
        self.git(*ME, 'stash', '-q', where=self.at)
        self.commits[self.git('rev-parse', 'refs/stash', where=self.at)] = (self.place_name, 'a stash')

    def lay_other_clone_loose_commit(self):
        self.clone('theirs')
        self.git('checkout', '-q', '--detach', where=self.at)
        self.committed('a commit on no branch')

    def lay_other_clone_detached(self):
        self.clone('theirs')
        self.git('checkout', '-q', '--detach', where=self.at)

    def lay_other_clone_tag_only(self):
        """a commit that only a tag made here has"""
        self.lay_other_clone_loose_commit()
        self.git('tag', 'mine', where=self.at)
        self.git('checkout', '-q', 'main', where=self.at)

    def lay_other_clone_tag_here(self):
        """the same, and the folder stands on it"""
        self.lay_other_clone_loose_commit()
        self.git('tag', 'mine', where=self.at)

    def lay_other_clone_short(self):
        self.clone('theirs', more=['--depth', '1', '--no-local'])

    def lay_other_clone_merging(self):
        self.clone('theirs')
        self.git('checkout', '-q', '-b', 'own', where=self.at)
        (self.at / 'tool.sh').write_text('one way\n')
        self.git(*ME, 'commit', '-q', '-am', 'one', where=self.at)
        self.commits[self.git('rev-parse', 'HEAD', where=self.at)] = (self.place_name, 'a commit on another branch')
        self.git('checkout', '-q', 'main', where=self.at)
        (self.at / 'tool.sh').write_text('another way\n')
        self.git(*ME, 'commit', '-q', '-am', 'two', where=self.at)
        self.commits[self.git('rev-parse', 'HEAD', where=self.at)] = (self.place_name, 'a commit')
        self.git(*ME, 'merge', '-q', 'own', where=self.at, ok=False)

    def lay_other_clone_rebasing(self):
        self.lay_other_clone_merging()
        self.git('merge', '--abort', where=self.at)
        self.git(*ME, 'rebase', '-q', 'own', where=self.at, ok=False)

    def lay_other_clone_lock(self):
        self.clone('theirs')
        (self.at / '.git/index.lock').write_text('')

    def lay_other_clone_with_worktree(self):
        g = self.clone('theirs')
        g('worktree', 'add', '-q', '-b', 'there', str(self.h.path('dev/there' if self.place_name == 'shared' else 'dev/there-too')))

    def lay_other_worktree(self):
        self.for_worktree('theirs')('worktree', 'add', '-q', '-b', 'here', str(self.at))

    def lay_other_worktree_commit(self):
        self.lay_other_worktree()
        self.committed()

    def lay_own_repository(self):
        """made with git init, all of it committed, nowhere pushed"""
        self.lay_unknown()
        self.git('init', '-q', '-b', 'main', where=self.at)
        self.committed()

    def lay_own_repository_nothing_committed(self):
        self.lay_unknown()
        self.git('init', '-q', '-b', 'main', where=self.at)

    # ---- the person ----
    def adds_file(self):
        self.place_name, self.at = self.first()
        self.own('added.txt')

    def first(self):
        return next((k, v) for k, v in self.slots.items() if (v / 'SKILL.md').exists())

    def edits(self):
        """a file that the next version leaves alone, and one that it changes"""
        self.place_name, self.at = self.first()
        self.edited_times = getattr(self, 'edited_times', 0) + 1   # another text each time, or one that is lost would be found where the former lies
        if (self.at / 'data/same.txt').is_dir():
            self.edits_in_folder()
        else:
            self.own('data/same.txt', text=f'only here: {self.place_name} data/same.txt {self.edited_times}\n')
            self.touched.add('data/same.txt')
        if (self.at / 'lib').is_dir():
            (self.at / 'lib/table.txt').write_text(f'mine too {self.edited_times}\n')
        self.touched.add('lib/table.txt')

    def edits_in_folder(self):
        """a file of the author's in the folder of `turns file into folder`"""
        self.place_name, self.at = self.first()
        name = 'data/same.txt/in.txt'
        if (self.at / name).is_file():
            self.edited_times = getattr(self, 'edited_times', 0) + 1
            self.own(name, text=f'only here: {self.place_name} {name} {self.edited_times}\n')
            self.touched.add(name)
            self.in_folder(name)

    def adds_in_folder(self):
        """one of their own there"""
        self.place_name, self.at = self.first()
        if (self.at / 'data/same.txt').is_dir():
            self.own('data/same.txt/own.txt')
            self.in_folder('data/same.txt/own.txt')

    def in_folder(self, name):
        """It has to give way only once a file is to be there again: with a later version (publish), or because a break is taken back"""
        self.lies_in_folder.add(name)
        if self.after_break:
            self.in_the_way.add(name)

    def adds_next(self):
        """a file of their own, named like one that the next version brings"""
        self.place_name, self.at = self.first()
        if (self.at / 'lib').is_file() or (self.at / f'lib/part{self.n["ours"] + 1}.txt').is_dir():
            return   # another step has been there
        self.own(f'lib/part{self.n["ours"] + 1}.txt')
        self.touched.add(f'lib/part{self.n["ours"] + 1}.txt')

    def adds_folder_next(self):
        """a folder of their own, named like a file that the next version brings"""
        self.place_name, self.at = self.first()
        if (self.at / 'lib').is_file() or (self.at / f'lib/part{self.n["ours"] + 1}.txt').is_file():
            return
        self.own(f'lib/part{self.n["ours"] + 1}.txt/mine.txt')
        self.in_the_way.add(f'lib/part{self.n["ours"] + 1}.txt/mine.txt')

    def adds_extra(self):
        """a file of their own, named like the folder of `brings folder`"""
        self.place_name, self.at = self.first()
        self.own('extra')
        self.in_the_way.add('extra')

    def adds_next_by_case(self):
        """the same in other letters"""
        self.place_name, self.at = self.first()
        self.own(f'lib/PART{self.n["ours"] + 1}.txt')
        if WINDOWS:
            self.touched.add(f'lib/part{self.n["ours"] + 1}.txt')

    def deletes_folder(self):
        for place, p in self.slots.items():
            if place != 'second' and os.path.lexists(p):
                if is_link(p):
                    p.rmdir() if WINDOWS else p.unlink()
                elif p.is_file():
                    p.unlink()
                else:
                    wipe(p)
        self.precious = {t: w for t, w in self.precious.items() if w[0] == 'second'}
        self.commits, self.stays, self.lies = {}, {}, {}
        if self.after_break:
            self.whole_before = {p: v if p == 'second' else ('nothing', {}) for p, v in self.whole_before.items()}
            self.at_kill = {}
        self.person_took_the_note()

    def take_away(self, p):
        if is_link(p):
            p.rmdir() if WINDOWS else p.unlink()
        elif p.is_file():
            p.unlink()
        else:
            wipe(p)
        p.parent.mkdir(exist_ok=True)
        self.person_took_the_note()

    def copies_to_claude(self):
        self.take_away(self.slots['claude'])
        shutil.copytree(self.first()[1], self.slots['claude'])

    def puts_other_there(self):
        """another skill of the name, by hand, in place of what is there"""
        self.place_name, self.at = self.first()
        self.take_away(self.at)
        self.precious = {t: w for t, w in self.precious.items() if w[0] != self.place_name}
        self.commits = {c: w for c, w in self.commits.items() if w[0] != self.place_name}
        self.lies[self.place_name] = 'other with own'
        self.lay_other_with_own()

    # What a person does who finds a folder half done: whatever an address was given for before, nobody has agreed that this may go
    def in_its_place(self):
        self.at_kill = {}
        self.place_name, self.at = 'shared', self.slots['shared']
        if os.path.lexists(self.at):
            self.take_away(self.at)
        self.precious = {t: w for t, w in self.precious.items() if w[0] != 'shared'}
        self.commits = {c: w for c, w in self.commits.items() if w[0] != 'shared'}
        self.stays = {}

    def puts_mine_there(self):
        """a skill of the name that the person has written"""
        self.in_its_place()
        self.lies['shared'] = 'unknown'
        self.lay_unknown()
        self.own('key.txt')
        self.whole_before = {**self.snapshot(), **{p: v for p, v in getattr(self, 'whole_before', {}).items() if p != self.place_name and v[0] == 'nothing' and self.after_break}}   # where nothing was, the break may have left an empty folder of ours
        self.version_before = {**getattr(self, 'version_before', {}), 'shared': self.told('shared', self.whole_before['shared'])[2]}

    def clones_there(self):
        """the clone of another repository, with a commit and a new file"""
        self.in_its_place()
        self.lies['shared'] = 'other clone commit'
        self.lay_other_clone_commit()
        self.own('key.txt')
        self.whole_before = {**self.snapshot(), **{p: v for p, v in getattr(self, 'whole_before', {}).items() if p != self.place_name and v[0] == 'nothing' and self.after_break}}   # where nothing was, the break may have left an empty folder of ours
        self.version_before = {**getattr(self, 'version_before', {}), 'shared': self.told('shared', self.whole_before['shared'])[2]}
        self.stays = {'shared': self.whole_before['shared'][-1]}

    def commits_there(self):
        """into the clone that lies there"""
        self.place_name, self.at = 'shared', self.slots['shared']
        if (self.at / '.git').exists():   # where the break has left none, there is nothing to commit
            self.git('reset', '-q', where=self.at, ok=False)
            self.committed()

    def links_parts(self):
        """two files of the skill are links to files of the person's elsewhere, one that the next version changes and one that it does not"""
        self.place_name, self.at = self.first()
        for f in 'data/same.txt', 'lib/table.txt':
            to = self.h.path('Documents/dotfiles') / f.replace('/', '-')
            to.parent.mkdir(parents=True, exist_ok=True)
            to.write_text(f'linked {f}\n')
            (self.at / f).unlink()
            (self.at / f).symlink_to(to)
            self.touched.add(f)
        self.beside = self.outside()

    def adds_there(self):
        """a file into whatever lies there"""
        self.place_name, self.at = 'shared', self.slots['shared']
        self.own('added.txt')
        self.at_kill = {}

    def puts_former_in_claude(self):
        """the version before the newest, from somewhere else"""
        self.place_name, self.at = 'claude', self.slots['claude']
        self.write(self.versions['ours'][-2][0])
        self.beside = self.outside()

    def old_put_back(self):
        """Something else, git or a backup, puts the version before the one that lies there back, wherever the skill is updated; what the person has edited is not in its way"""
        self.put_there(lambda n: n - 1)

    def newest_from_elsewhere(self):
        """something else, an installer or another computer, brings the author's newest version, though it still waits here"""
        self.put_there(lambda n: len(self.versions['ours']))

    def put_there(self, which):
        done = set()
        for place, d in self.slots.items():
            real, here = os.path.realpath(d), self.snapshot()[place]
            _, who, n, _ = self.told(place, here)
            if place == 'second' or real in done or not self.h.state() or not self.is_kept(place, self.h.state(), 'ours') or who != 'ours' or b'a line of mine' in here[-1].get('SKILL.md', b'') and not (d / '.git').exists():
                continue
            done.add(real)
            to = which(n)
            if to in (0, n):
                continue
            if (d / '.git').exists():
                self.git('fetch', '-q', f'{world.web}github.com/{self.r.name}.git', self.r.main, where=d, ok=False)
                self.git('reset', '-q', '--keep', self.pushed['ours'][to - 1], where=d, ok=False)
                if self.lies.get(place, '').startswith('fork') and self.git('rev-parse', 'HEAD', where=d) == self.pushed['ours'][to - 1]:
                    self.lies[place] = 'its clone'   # nothing of the fork is in it any more
                continue
            for k, v in self.versions['ours'][n - 1][0].items():
                if (d / k).is_file() and self.before_gh.get((d / k).read_bytes(), (d / k).read_bytes()) == data(v):
                    (d / k).unlink()
            for k in sorted({k.rpartition('/')[0] for k in self.versions['ours'][n - 1][0]} - {''}, reverse=True):
                if (d / k).is_dir() and not os.listdir(d / k):
                    (d / k).rmdir()
            self.write({k: v for k, v in self.versions['ours'][to - 1][0].items() if not os.path.lexists(d / k) and not any((d / p).is_file() for p in map(str, pathlib.PurePosixPath(k).parents))}, d)
        self.beside = self.outside()
        if done and not self.after_break and not self.h.no_git:
            self.h.do('status')
            self.stands('something else', self.snapshot(), self.clean(self.h.out), '')

    def switches_off(self):
        """somebody, or a manager of skills, gives every SKILL.md another name: no program sees the skill then"""
        for place, d in self.slots.items():
            if place != 'second' and (d / 'SKILL.md').is_file():
                (d / 'SKILL.md').rename(d / 'SKILL.md.disabled')
        self.beside = self.outside()

    def switches_on(self):
        """and back"""
        for place, d in self.slots.items():
            if place != 'second' and (d / 'SKILL.md.disabled').is_file() and not (d / 'SKILL.md').exists():
                (d / 'SKILL.md.disabled').rename(d / 'SKILL.md')
        self.beside = self.outside()

    def stands(self, name, after, status, said):
        """The installed version by its own list: `status` calls nothing up to date that is not so, a check leaves nothing there as in an older version, and a later one stays until the wait is over"""
        state = self.h.state()
        if not state or not state['version'] or state['repo'] != self.ours_name:
            return
        files = self.installed
        of = lambda tree: {k: blob(v) for k, v in tree.items() if isinstance(v, bytes)}
        versions = [{k: blob(data(v)) for k, v in x[0].items()} for x in self.versions['ours']]
        at = versions.index(files) if files in versions else None
        for place, a in after.items():
            here = os.path.normcase(os.path.realpath(self.slots[place]))
            if place == 'second' or 'SKILL.md' not in a[-1] or not any(f == here and word == 'ok' for word, f in self.dirs(state)):
                continue
            its = of(a[-1])
            bad = [k for k, h in files.items() if its.get(k) != h]
            if bad and 'up to date;' in self.line(status, 'demo'):
                self.note(f'{name}: says "up to date", but in {place} these are not as in the installed version: {bad}')
            if at is None or self.gone or 'your copies stay as they are' in status or self.obstacle or self.refuses or self.muted or self.unfinished(re.sub('a new version waits until', '', status), said):
                continue
            n = self.told(place, a)[2]
            later = {(h, k) for _, h, k in (x.split(' ', 2) for x in state['now'] + [x for x in state['had'] if x.startswith('+')])}   # what the program knows of them
            if n and versions[n - 1] != files and bad and {(h, k) for k, h in versions[n - 1].items()} <= later:
                if 'a later version than the installed one' not in status:
                    self.note(f'{name}: in {place} there is the later version {n}, and `status` does not say so')
            elif name in ('day', 'wait', 'month') and (old := [k for k in {**files, **its} if its.get(k) != files.get(k) and k not in self.touched and any(v.get(k, 0) == its.get(k) for v in versions[:at])]) and (a[0] == 'folder' or n and n - 1 < at) and place not in self.leftover:
                self.note(f'{name}: {place} still has these as in an older version: {old}')

    def puts_unknown_in_claude(self):
        self.place_name, self.at = 'claude', self.slots['claude']
        self.take_away(self.at)
        self.lay_unknown()

    def moves_to_claude(self):
        self.take_away(self.slots['claude'])
        self.first()[1].rename(self.slots['claude'])

    # ---- the program ----
    def snapshot(self):
        """{place: what is there}"""
        found = {}
        for place, p in self.slots.items():
            if not os.path.lexists(p):
                found[place] = ('nothing', {})
            elif is_link(p):
                found[place] = ('link', {'to': os.path.realpath(p)}, self.tree(os.path.realpath(p)))
            elif p.is_file():
                found[place] = ('file', {'': p.read_bytes()})
            else:
                found[place] = ('git' if (p / '.git').exists() else 'folder', self.tree(p))
        return found

    def refs(self, p):
        return self.git('for-each-ref', '--format=%(objectname)', where=p, ok=False)[1].split() + self.git('rev-parse', 'HEAD', where=p, ok=False)[1].split() if (p / '.git').exists() else []

    def program(self, *args, daily=None, name=None, about='demo', ask=True):
        before, text = self.snapshot(), self.h.root / 'demo/SKILL.md'
        self.text_kept = text.read_bytes().replace(b'\r\n', b'\n') if text.is_file() else b''
        world.asked.clear()
        self.started = world.now()
        self.changed_there = {p for p, d in self.slots.items() if (d / '.git').is_dir() and self.git('diff', '--quiet', 'HEAD', where=d, ok=False)[0] == 1}
        silence, self.silence = self.silence, None
        if silence:
            self.hush(silence)
            if self.h.state():
                self.h.edit(checked='2000-01-01')   # does it say that it has looked today?
        was_on = {k: self.h.state(k) for k in ('demo', 'second')}
        self.knew = {self.slots[p] for p in self.slots if self.is_kept(p, (self.on_at_first if self.after_break else was_on)['second' if p == 'second' else 'demo']) and p not in self.unsure}   # after a break: before it (the first of several), for since then the state names folders whose version nobody knows
        if daily is not None:
            world.later(daily)
            ran = False
            for k in 'demo', 'second':
                if k in self.tasks():
                    self.h.daily(0, name=k) if was_on[k] else self.h.do('run', k)   # a break may leave a task without a state
                    ran = True
            if not ran:
                self.h.out, self.h.code = '', 0
        elif self.kill_at is not None:
            self.killed(*args)
        else:
            self.h.do(*args)
        said, code, raw = self.clean(self.h.out), self.h.code, self.h.out
        after = self.snapshot()
        if silence:
            world.instead = silence.before
            self.sleeper.unlink()
            self.steps_done, self.step_name, self.unanswered = silence.asked, silence.question or '', silence.unanswered
        self.muted = bool(silence)
        self.h.do('status')
        status = self.clean(self.h.out)
        self.says_new = [k for k in ('demo', 'second') if silence and 'up to date;' in self.line(status, k) and 'last checked 2000-01-01' not in self.h.out]
        self.judge(name or called(args), args, before, after, said, code, status, was_on)
        at_home = {self.slots[p]: self.at_home(self.slots[p], before[p][-1], after[p][-1]) for p in self.slots if before[p][0] in ('folder', 'git', 'link')}
        kept = [f for _, f in self.dirs(self.h.state())]
        self.moved(name or called(args), {**{p: {} for p in self.folders()}, **at_home}, raw, self.h.out, daily is None and args[0] != 'run' and not self.after_break, broken=getattr(self, 'broken', False), told=all(os.path.normcase(os.path.realpath(p)) in kept for p in self.folders() if (p / paths.NOTE).is_file()))
        self.muted = False
        if not getattr(self, 'broken', False):
            self.after_break = self.after_break and 'it was broken off' in status

    def hush(self, silence):
        """The stand-in for `sleep` starts a file of the home folder in place of a long pause: it says that there was one."""
        world.instead, self.sleeper = silence, self.h.path('on-sleep.cmd' if WINDOWS else 'on-sleep')
        self.sleeper.write_text(f'@echo x > "{silence.paused}"\n' if WINDOWS else f'echo x > "{silence.paused}"\n')

    def folders(self):
        return [p for p in self.slots.values() if p.is_dir()]   # behind a link too: the skill is updated there

    def at_home(self, c, b, a):
        """As there; the author is any of the sources, `gh skill` has written into a SKILL.md, a fork has a file more"""
        here = self.all_here()
        return {k: v for k, v in b.items() if k != '.git' and (not k.startswith('.skill-refresher/') or v in self.precious or v.startswith(b'mine too')) and a.get(k) != v and v.strip(b'\0') and v not in here and not self.is_theirs(k, v)}

    def is_theirs(self, k, v):
        known = {data(x) for files in self.all.values() for x in files.values()} | {data(x) for vs in self.versions.values() for files, _ in vs for x in files.values()} | {b'by the fork\n'}
        return self.before_gh.get(v, v) in known

    def all_here(self):
        return {v for t in self.snapshot().values() for v in t[-1].values() if isinstance(v, bytes)} | set(self.beside.values())

    @staticmethod
    def put_aside(at, text):
        """Is it in the hidden folder in which one skill gives way to another? What stays there for good is looked for elsewhere."""
        return any(f.is_file() and f.read_bytes() == text for p in at.parent.glob('.skill-refresher*') if p.is_dir() for f in p.rglob('*'))

    def killed(self, *args, daily=False):
        """What it had to do is ended before the change number kill_at. If it comes to its end before that, it was the last."""
        self.steps_done, ended = kill(self.h, args, at=self.kill_at, half=self.halves)
        self.whole = not ended
        self.step_name = self.steps_name(self.steps_done[-1]) if self.steps_done else ''
        self.broken = not self.whole

    def steps_name(self, t):
        return self.clean(t.replace('\\', '/').replace(str(self.h.dir).replace('\\', '/'), '~'))[:200]

    def on(self, *args):
        self.turned = args or ('enable', 'demo')
        self.program(*self.turned)

    def on_by_address(self):
        self.on('enable', self.page['ours'])

    def other_by_address(self):
        self.on('enable', self.page['theirs'])

    def fork_by_address(self):
        self.on('enable', f'https://github.com/{FORK}')

    def second_on(self):
        self.on('enable', 'second')

    def on_by_all(self):
        self.on('enable', '--all')

    def install(self):
        self.on('install', self.page['ours'], 'universal', 'claude-code')

    def install_shared(self):
        self.on('install', self.page['ours'], 'universal')

    def install_claude(self):
        self.on('install', self.page['ours'], 'claude-code')

    def install_codex(self):
        self.on('install', self.page['ours'], 'codex')

    def install_all(self):
        self.on('install', self.page['ours'], '--for-all')

    def install_other(self):
        self.on('install', self.page['theirs'], 'universal', 'claude-code')

    def install_other_claude(self):
        self.on('install', self.page['theirs'], 'claude-code')

    def again(self):
        self.program(*self.turned)

    def take_that_back(self):
        """by hand: the folder that the note names is put where it was"""
        for place, was in self.former.items():
            p = self.slots[place]
            for _, where in self.note_in(p):
                if where.is_dir() and self.files_in(where) == was[-1]:
                    wipe(p)
                    shutil.copytree(where, p, symlinks=True)
                    self.person_took_the_note()
                    self.precious.update({v: (place, k) for k, v in was[-1].items() if v in self.precious})
                    if self.snapshot()[place] != was:
                        self.note(f'{place}: what was moved away is not what it was, once it is back')
                    break
        self.former = {}
        self.beside = self.outside()

    def off(self):
        self.program('disable', 'demo')

    def off_all(self):
        self.program('disable', '--all')

    def uninstall(self):
        self.program('uninstall')

    def day(self):
        self.program(daily=1, name='day')

    def wait(self):
        self.program(daily=2.1, name='wait')

    def comes(self):
        self.program(daily=1, name='day')
        self.wait()

    def month(self):
        self.program(daily=1, name='day')
        self.program(daily=31, name='month')

    def days_pass(self):
        world.later(5)

    def no_network(self):
        world.down = {'github.com', 'api.github.com', 'raw.githubusercontent.com'}
        self.obstacle = True

    def network(self):
        world.down = set()
        self.obstacle = False

    def files_do_not_come(self):
        """the host answers all but the files of the skill"""
        world.instead = lambda a: (500, b'') if re.search('raw.githubusercontent.com/.*(tool.sh|lib/)| fetch$', a) else None
        self.obstacle = True

    def files_come(self):
        world.instead = None
        self.obstacle = False

    def disk_full(self):
        self.h.path('disk-is-full').write_text('')
        self.beside = self.outside()
        self.obstacle = True

    def disk_has_room(self):
        self.h.path('disk-is-full').unlink()
        self.beside = self.outside()
        self.obstacle = False

    def temp_on_another_disk(self):
        self.h.to_another_disk()

    def temp_refuses(self):
        """nothing can be made in the folder for temporary files: there is a file in its place"""
        self.h.away = self.h.near.with_name(self.h.near.name + '-no')
        self.h.away.write_text('')
        self.obstacle = self.refuses = True

    def far_fault(self, what):
        cp = WORK / 'bin/cp'
        if not cp.with_name('cp.suite').exists():
            cp.rename(cp.with_name('cp.suite'))
            cp.write_text(FAR_COPY)
            cp.chmod(0o755)
        self.h.path(what).write_text('')
        self.beside = self.outside()
        self.obstacle = self.refuses = True

    def other_disk_full(self):
        """the one with the folder for temporary files (sh only)"""
        self.far_fault('other-disk-is-full')

    def copies_differ(self):
        """what is copied to the other disk is not the same there, and cp says nothing (sh only)"""
        self.far_fault('copies-differ')

    def temp_is_back(self):
        faults = [f for f in (self.h.path('other-disk-is-full'), self.h.path('copies-differ')) if f.exists()]
        if faults:
            for f in faults:
                f.unlink()
            self.beside = self.outside()
            self.obstacle = self.refuses = False
            return
        self.h.away.unlink()
        self.h.away = self.h.near
        self.obstacle = self.refuses = False

    def temp_cleared(self):
        """by the system, or by the person"""
        gone = set(self.in_away().values())
        for d in self.h.away.iterdir():
            wipe(d)
        self.cleared, self.seen_away, self.unnoted = True, set(), set()
        here = {v for t in self.snapshot().values() for v in t[-1].values()}
        self.precious = {t: w for t, w in self.precious.items() if t not in gone or t in here}
        self.owed = {t: w for t, w in self.owed.items() if t not in gone}
        self.commits = {}

    def no_scheduler(self):
        self.h.path('no-tasks').write_text('')
        self.beside = self.outside()
        self.obstacle = True

    def scheduler_is_back(self):
        self.h.path('no-tasks').unlink()
        self.beside = self.outside()
        self.obstacle = False

    def no_git(self):
        self.h.no_git = True
        self.obstacle = True

    def git_is_back(self):
        self.h.no_git = False
        self.obstacle = False

    def in_use(self):
        """a program stands in the folder (Windows), or nothing may be written in it and beside it"""
        self.obstacle = True
        self.held = []
        for place, p in self.slots.items():
            if place != 'second' and os.path.lexists(p) and not is_link(p) and p.is_dir():
                if WINDOWS:
                    self.held.append(subprocess.Popen([test.sys.executable, '-c', 'input()'], cwd=p, stdin=subprocess.PIPE))
                else:
                    self.held.append((p, p.stat().st_mode))
                    p.chmod(0o555)
        time.sleep(.5 if WINDOWS else 0)

    def writable(self):
        """wherever the folders have been put meanwhile"""
        for d, _, _ in os.walk(self.h.dir) if not WINDOWS else ():
            os.chmod(d, os.stat(d).st_mode | 0o700)

    def set_free(self):
        for x in self.held:
            if WINDOWS:
                x.communicate(b'\n')
        self.obstacle, self.held = False, []
        self.writable()

    # ---- what may come of it ----
    def is_version(self, tree, who):
        """Which version of theirs is there, whole: (number, what is there besides)"""
        for i in reversed(range(len(self.versions[who]))):
            files = {k: data(v) for k, v in self.versions[who][i][0].items()}
            tree = {k: self.before_gh.get(v, v) for k, v in tree.items()}
            if all(tree.get(k) == v or k in self.touched and k in tree for k, v in files.items()):
                return i + 1, sorted(k for k in tree if k not in files or tree[k] != files[k])
        return None, []

    def told(self, place, there):
        """What lies there, in words, and by what it is known: (kind, who, version, besides)"""
        what, tree = there[0], there[-1]
        if what in ('nothing', 'file'):
            return what, None, None, []
        who = 'second' if place == 'second' else None
        for w in [who] if who else [w for w in ('ours', 'theirs', 'stranger') if w in self.versions]:
            n, more = self.is_version(tree, w)
            if n:
                return what, w, n, more
        if what == 'git' or what == 'link' and (self.slots[place] / '.git').exists():   # with something edited: by its commit
            for w in [who] if who else ['ours', 'theirs']:
                for i, c in reversed(list(enumerate(self.pushed.get(w, []), 1))):
                    if self.git('merge-base', '--is-ancestor', c, 'HEAD', where=self.slots[place], ok=False)[0] == 0:
                        files = self.versions[w][i - 1][0]
                        return what, w, i, sorted(k for k in tree if k not in files or tree[k] != data(files[k]))
        if 'a line of mine' in tree.get('SKILL.md', b'').decode(errors='replace'):   # an old copy with a line of the person's is still a copy
            files = self.versions['ours'][0][0]
            return what, 'ours', 1, sorted(k for k in tree if k not in files or tree[k] != data(files[k]))
        return what, None, None, sorted(tree)

    def judge(self, name, args, before, after, said, code, status, was_on):
        self.row_before = before
        self.last_seen, self.now_seen = getattr(self, 'now_seen', {}), after
        self.last_told, self.now_told = getattr(self, 'now_told', {}), {}   # what lay there after the last start, told then: a clone cannot be asked once it is gone
        now = {k: self.h.state(k) for k in ('demo', 'second')}
        was_installed = self.installed
        self.installed = {k: h for _, h, k in (x.split(' ', 2) for x in now['demo']['file'])} if now['demo'] and now['demo']['repo'] == self.ours_name else {}
        row = dict(step=name, muted=self.muted, says_new=getattr(self, 'says_new', []), at=getattr(self, 'at_step', 0), said=said, code=code, status=status, places={}, copies=[])
        broken = getattr(self, 'broken', False)
        if broken and not self.after_break:
            self.on_at_first, self.away_at_first = was_on, self.seen_away
        if broken or not self.after_break:   # what a break has left in the middle of the work is no skill of anybody's that could go as a whole
            self.half_done = {p for p, b in before.items() if self.after_break and self.at_kill.get(p) == b and b[0] == 'folder' and not self.told(p, b)[1] and b != self.whole_before.get(p)}
        if broken and (not self.after_break or self.target_of(args, was_on) != self.broken_target):
            self.on_before, self.broken_target, self.whole_before = was_on, self.target_of(args, was_on if was_on['demo'] else now), before   # `on` without an address: the source that it has found
        for p, b in before.items():   # taken on now: is its version told by SKILL.md?
            if not self.is_kept(p, was_on['second' if p == 'second' else 'demo']):
                self.unsure.pop(p, None)
                if b[0] == 'folder' and 'SKILL.md' in b[-1] and not self.is_theirs('SKILL.md', b[-1]['SKILL.md']):
                    self.unsure[p] = set(b[-1])
                    self.leftover[p] = self.leftover.get(p, set()) | set(b[-1])
        for place in self.slots:
            b, a = before[place], after[place]
            tb, ta = self.told(place, b), self.now_told.setdefault(place, self.told(place, a))
            skill = 'second' if place == 'second' else 'demo'
            row['places'][place] = dict(was=list(tb), now=list(ta), changed=a != b, files=sorted(a[-1]) if ta[1] is None else [], sums=[digest(b), digest(a)],
                                        only_more=a != b and a[0] == b[0] == 'folder' and all(a[-1].get(k) == v for k, v in b[-1].items()))
            if broken:
                if 'SKILL.md.disabled' in b[-1] and 'SKILL.md' not in b[-1] and not self.after_break and {k: v for k, v in a[-1].items() if not k.startswith('.skill-refresher')} != b[-1]:
                    self.note(f'{name}: the skill in {place} was switched off, and something was begun there')
                self.half_way(name, args, place, b, a, tb, ta, was_on)
                self.at_kill[place] = a
                continue
            real = os.path.realpath(self.slots[place])
            off = False   # switched off, and that is said, and but for the name it is one version
            if 'SKILL.md.disabled' in a[-1] and 'SKILL.md' not in a[-1] and f'{skill}: it is in no folder now' in status:
                off = a[0] == 'git' or bool(self.told(place, (*a[:-1], {k.removesuffix('.disabled'): v for k, v in a[-1].items()}))[1])
            if (a != b or self.after_break) and a[0] in ('git', 'link') and ta[1] in self.versions and not self.muted:   # a clone is told by its commit, and has to have the files too
                files = {k: data(v) for k, v in self.versions[ta[1]][ta[2] - 1][0].items()}
                half = [k for k, v in files.items() if a[-1].get(k) != v and k not in self.touched and a[-1].get(k) not in self.precious and (k in a[-1] or k in b[-1] or self.after_break and k in self.whole_before[place][-1]) and b'a line of mine' not in (a[-1].get(k) or b'')]
                if self.after_break and self.version_before.get(place) == ta[2]:   # the same commit as before the break: what differed then is the person's
                    half = [k for k in half if a[-1].get(k) != self.whole_before[place][-1].get(k)]
                if half and not self.unfinished(status, said) and not (off and half == ['SKILL.md']):
                    self.note(f'{name}: {place} is at version {ta[2]} by its commit, but these are not as in it: {half}')
            kept = row['places'][place]['kept'] = [word for word, f in self.dirs(now[skill]) if f == os.path.normcase(real)]
            # A folder is one skill, whole, or it is not finished and that is said.
            changed = a != b
            if changed and 'SKILL.md.disabled' in b[-1] and 'SKILL.md' not in b[-1] and not self.after_break:
                self.note(f'{name}: the skill in {place} was switched off, and something was done there')
            if changed and ta[1] is None and a[0] not in ('nothing',) and not all(v in self.precious for v in a[-1].values()) and not (self.after_break and (off or a == self.whole_before[place])) and not self.unfinished(status, said):
                self.note(f'{name}: {place} holds neither this skill nor what was there: {sorted(a[-1])[:8]}')
            if kept and not self.muted and 'up to date;' in self.line(status, skill) and kept[0] == 'ok' and not (a[0] == 'nothing' and 'are missing or empty' in status) and not (place in self.last_seen and a == b != self.last_seen[place] and re.search(r'edited or damaged: [^|]*SKILL\.md', status)):   # the person has put something else there since the last check: until the next one all of it is named as missing or edited
                if ta[1] is None or b'a line of mine' in a[-1].get('SKILL.md', b'') and (place in self.addressed(name, args) or not was_on[skill]) or ta[3] and a[0] == 'folder' and [x for x in ta[3] if a[-1][x] not in self.precious and x not in self.known_besides(place, b) and not (x == 'fork.txt' and (now[skill] or {}).get('repo') == 'fan/demo')]:   # that comes with the fork's version
                    self.note(f'{name}: says "up to date", but in {place} there is {ta[:3]} and besides {ta[3]}')
            may = None if self.after_break else self.may(name, args, place, b, tb, now, was_on)   # what is begun is finished or put back, whatever is asked for next
            did = 'left' if not changed else f'{ta[1]} {ta[2]}' + (' under git' if a[0] == 'git' else ' behind the link' if a[0] == 'link' else '') if ta[1] else a[0]
            row['places'][place]['did'] = did
            others = {k: data(v) for w in ('ours', 'theirs') if w != ta[1] for files, _ in self.versions[w] for k, v in files.items() if k != 'SKILL.md'}
            if changed and ta[1] in ('ours', 'theirs') and place != 'second' and not self.unfinished(status, said) and (mixed := [k for k in ta[3] if a[-1][k] == others.get(k) and a[-1][k] not in self.precious and k not in self.besides.get(place, ()) and k not in self.leftover.get(place, ())]):   # what was there besides already may be left over from an older version, and stays
                self.note(f'{name}: {place} has the skill of one source and files of the other: {mixed}')
            if place in self.stays and a[-1] != self.stays[place]:
                self.note(f'{name}: the clone with a commit that the person has put into {place} is changed')
            if self.after_break and ta[1] is None and a[0] != 'nothing' and a[-1] != self.whole_before[place][-1] and not off and not self.unfinished(status, said):
                self.note(f'{name}: {place} is left half done, and nobody says so')
            was = self.whole_before[place] if self.after_break and self.at_kill.get(place, ' ')[0] == 'nothing' else ' '
            files = {k: v for k, v in a[-1].items() if not k.endswith('/')} if was[0] in ('folder', 'git') else {}
            if files and ta[1] != self.target_of(args, was_on) and (a[0] != was[0] or len(files) < len([k for k in was[-1] if not k.endswith('/')])) and all(was[-1].get(k) == v for k, v in files.items()):   # said or not
                self.note(f'{name}: only a part of what was in {place} has come back: {sorted(files)[:8]}')
            if self.after_break and a[0] == 'nothing' and self.whole_before[place][0] not in ('nothing', 'link') and self.whole_before[place][-1] and place != 'codex' and not self.unfinished(status, said):
                self.note(f'{name}: {place} is empty since the break, and ours has not come')
            if self.after_break and (place not in self.at_kill or self.target_of(args, was_on) != self.broken_target):
                pass   # the person has been at it since, or wants another skill now: the state before the break says nothing any more
            elif self.after_break:
                was = self.whole_before[place]
                bare = lambda x: (x[0], {k: v for k, v in x[-1].items() if not k.startswith('.skill-refresher')})   # while the new files are only prepared, nothing has begun
                if place in self.at_kill and bare(self.at_kill[place]) != bare(was) and bare(a) == bare(was) and not self.obstacle and a[0] not in ('link', 'nothing') and not (a[0] == 'git' and self.told(place, was)[1] == self.broken_target and 'fork' not in self.lies.get(place, '')):   # its own clone git brings back to where it was, and then on
                    self.note(f'{name}: {place} has gone back to what was there before the break')
                self.whole_or_not(name, args, place, was, a, self.told(place, was), ta, self.on_before, status, said)
            else:
                self.whole_or_not(name, args, place, b, a, tb, ta, was_on, status, said)
            files, since = (self.versions.get(ta[1]) or [({}, 0)])[-1]
            # something else had put another one there, and the program brings back the one that it has installed
            installed_already = ta[1] == 'ours' and was_installed and was_installed == {k: blob(data(v)) for k, v in self.versions['ours'][ta[2] - 1][0].items()}
            if changed and name in ('day', 'wait', 'month') and not self.after_break and self.slots[place] in self.knew and ta[1] and ta[1] == tb[1] and ta[2] == len(self.versions[ta[1]]) != tb[2] and world.now() - since < paths.WAIT and self.versions[ta[1]][-2][0] != files and not installed_already:
                self.note(f'{name}: version {ta[2]} was put into {place} before its time')
            if changed and name in ('day', 'wait', 'month') and not self.after_break and ta[1] in ('ours', 'theirs') and place != 'second' and (ta[1], ta[2]) != (tb[1], tb[2]) and self.slots[place] in self.knew and not installed_already and (self.gone or self.versions[ta[1]][ta[2] - 1][0] != files):
                self.note(f'{name}: version {ta[2]} was put into {place}, but the author has {"none" if self.gone else "another one"} there now')
            if self.refuses and place != 'second' and 'SKILL.md' in b[-1]:
                mine = [k for k in b[-1] if k in self.touched | self.in_the_way] or self.goes_whole(name, args, place, b, tb, ta[1] if changed else 'ours', was_on)   # something would have to be moved
                if changed and mine and b[0] != 'link':
                    self.note(f'{name}: nothing can be moved away from {place}, and yet something was replaced there')
                elif not changed and mine and name in ('wait', 'enable', 'install') and tb[1] == 'ours' and tb[2] < len(self.versions['ours']) and place in self.lies and re.search(r'up to date;', self.line(status, 'demo')) and '~/' + '/'.join(NAMES[place]) not in said + status:
                    self.note(f'{name}: nothing can be moved away from {place}, so it was left alone, and nobody says so')
            if b[0] == 'git' and a[0] == 'folder' and tb[1] and tb[1] == ta[1] and not re.search('fork|commit pushed', self.lies.get(place, '')):
                self.note(f'{name}: {place} was a clone of this very repository, now it is an ordinary folder')
            waits = did == 'left' and 'waits until' in said and any(word != 'ok' and f == os.path.normcase(real) for word, f in self.dirs(now[skill]))   # it comes with the version
            refused = waits or did == 'left' and place not in self.addressed(name, args) and (code and 'Nothing was changed' in said or self.after_break and 'Left alone: ~/' + '/'.join(NAMES[place]) in said)   # where nothing could be put into the places asked for, the others stay too
            there = did == 'left' and 'fork' in self.lies.get(place, '') and b[0] == 'git' and tb[1] in self.versions and tb[2] == len(self.versions[tb[1]])   # a clone of a fork that has the newest version already
            if may is not None and did not in may and not refused and not there and not (self.unfinished(status, said) and (did == 'left' or ta[1] is None)) and not self.obstacle and not self.muted:   # a silent start is held against one that is not, in together_silent
                self.note(f'{name}: {place} ({self.lies.get(place, "nothing")}): {did}, but by the promises: {" or ".join(may)}')
        self.lost(name, after, row)
        self.beyond(name, row, now)
        if not broken:   # a kill may have left something of another skill there
            self.besides |= {p: a[3] for p in self.slots if (a := self.told(p, after[p]))[1]}
            for p in [p for p in self.unsure if self.is_theirs('SKILL.md', after[p][-1].get('SKILL.md', b''))]:
                files = self.versions['ours'][-1][0]
                self.leftover[p] = {k for k in self.leftover.get(p, ()) if k not in files}
                del self.unsure[p]   # the program has put a version there, and knows it from now on
        self.came_from = self.came_from if broken else {p: a[1] for p in self.slots if (a := self.told(p, after[p]))[1] and self.is_kept(p, now['demo'], but=('in', 'out')) and (self.is_kept(p, now['demo'], a[1]) or self.came_from.get(p) == a[1])}
        row['on'] = {k: dict(repo=v.get('repo'), waiting=bool(v.get('waiting')), dirs=len(v['dir']), begun=self.begun(v)) for k, v in now.items() if v}
        row['said'], row['status'] = said, status
        if not broken:
            self.true(name, args, before, after, said, code, status, now, was_on['demo'])
            if not self.after_break:
                self.stands(name, after, status, said)
        row['lines'] = self.read_lines()
        self.seen.append(row)

    def begun(self, state):
        """Is there anything left to do of what was asked for?"""
        return bool((state or {}).get('way')) or any(word != 'ok' for word, _ in self.dirs(state))

    def is_kept(self, place, was, who='any', but=()):
        """Was this folder updated, and with that skill in it? but: not with one of these words in the state"""
        here = os.path.normcase(os.path.realpath(self.slots[place]))
        return any(f == here and word not in but for word, f in self.dirs(was)) and who in ('any', 'theirs' if was['repo'] == THEIRS else 'ours')

    def beside_unedited(self, place):
        """Does the first version lie unedited in another program? Then an edited copy of it is known by that"""
        first = {k: data(v) for k, v in self.versions['ours'][0][0].items()}
        return any(p != place and p != 'second' and all(v[-1].get(k) == x for k, x in first.items()) for p, v in (self.whole_before if self.after_break else self.row_before).items() if v[0] in ('folder', 'git'))   # a link is only on the way to a copy, and may give way itself

    def either_way(self, place, b):
        """An old copy that the person has edited may go as a whole as well as file by file, if the same old version is in another program only through a link, or
        if its text is the one that the program has kept: a clone that was brought up since, or a start that was killed at its very end, leaves it so"""
        text = b[-1].get('SKILL.md', b'') if b[0] == 'folder' else b''
        first = data(self.versions['ours'][0][0]['SKILL.md'])
        return b'a line of mine' in text and first in text and (self.text_kept == first or any(v[0] == 'link' and v[-1].get('SKILL.md') == first for p, v in (self.whole_before if self.after_break else self.row_before).items() if p not in (place, 'second')))

    def hardly_ours(self, place, b):
        """An old version that the person has edited, with hardly anything in common with the ones to be installed: it counts as another skill"""
        text = b[-1].get('SKILL.md', b'') if b[0] == 'folder' else b''
        first = self.versions['ours'][0][0]['SKILL.md']
        return 'far behind' in self.kind and not self.beside_unedited(place) and b'a line of mine' in text and data(first) in text and self.versions['ours'][-1][0]['SKILL.md'] != first

    @staticmethod
    def target_of(args, was_on):
        """Whose skill does this start bring? By the address, else by the source that is noted"""
        address = ''.join(args[1:2])
        return ('theirs' if THEIRS in address else 'ours') if '://' in address else 'theirs' if (was_on['demo'] or {}).get('repo') == THEIRS else 'ours'

    def goes_whole(self, name, args, place, b, tb, target, was_on):
        """Is it moved away as a whole, if it gives way at all? Another skill, a clone; not a copy of this very one, nor one that was updated from another source: of that only the skill's files go"""
        if place == 'second' or b[0] not in ('folder', 'git') or 'SKILL.md' not in b[-1] or place in self.half_done and b is self.whole_before.get(place):
            return False
        if b[0] == 'git':
            return True
        if target == 'stranger' and self.gone == 'anew':
            target = 'ours'   # another repository, but the same text
        give_way = 'in', 'out'   # it has been written down that this one goes as a whole
        if self.is_kept(place, was_on['demo'], tb[1], give_way) or self.is_kept(place, was_on['demo'], but=give_way) and tb[1] and self.came_from.get(place) == tb[1]:   # or the new version of the other source has to wait
            return False
        return tb[1] != target or self.hardly_ours(place, b)

    def whole_or_not(self, name, args, place, b, a, tb, ta, was_on, status, said):
        """Another skill goes with all that lies in its folder; in a copy of this one, what is the person's own stays"""
        if a == b or ta[1] is None and self.unfinished(status, said) or a[0] == 'link' or b[0] == 'git' == a[0]:
            return
        whole = self.goes_whole(name, args, place, b, tb, ta[1], was_on) or place == 'codex' and a[0] == 'nothing' and b[0] in ('folder', 'git')
        wrong = self.went(place, b, a, ta, whole)
        if wrong and tb[1] == ta[1] and self.either_way(place, b) and not self.went(place, b, a, ta, not whole):
            whole, wrong = not whole, []
        if whole:
            self.former[place] = b
        for w in wrong:
            self.note(f'{name}: {w}')

    def went(self, place, b, a, ta, whole):
        """What is wrong with the way in which it has gone: as a whole, or file by file"""
        if whole:
            files = {k: v for k, v in b[-1].items() if not k.endswith('/') and k != '.git'}
            tops = {p for f in set(self.in_away()) - (self.away_at_first if self.after_break else self.seen_away) for p in f.parents if any(d in p.parents for d in (self.h.near, self.h.far))}   # no further up: the folders are read whole
            unedited = not self.at_home(self.slots[place], b[-1], {})
            there = any(self.files_in(p) == files and (p / '.git').exists() == (b[0] == 'git') for p in tops) or place == 'codex' and unedited   # a second copy, exactly the author's, may be deleted
            return [f'another skill has come to {place}, and beside it there lies still {ta[3]}'] * bool(ta[3]) + [f'what was in {place} is not in the folder for temporary files as a whole'] * (not there)
        return [f'{what} is the person\'s own, in nobody\'s way, and it has gone from {place}' for text, (_, what) in self.precious.items() if b[0] == 'folder' and ta[1] and b[-1].get(what) == text != a[-1].get(what) and what not in self.touched | self.in_the_way]

    def half_way(self, name, args, place, b, a, tb, ta, was_on):
        """The start was killed: a folder that gives way is there whole, or ours is, or none. Only an update goes file by file, and what comes to an empty place: there SKILL.md is the last"""
        if (self.whole_before[place] if self.after_break else b)[0] == 'nothing' and ('SKILL.md' not in a[-1] or ta[1] and all(k.startswith('.skill-refresher/') for k in ta[3])):
            return
        if a == b or a[0] in ('nothing', 'link') or all(k.startswith('.skill-refresher/') for k in a[-1]) or self.after_break and a == self.whole_before[place]:
            return
        target = self.target_of(args, was_on)
        if self.after_break:   # the second in a row: what was there before the first, if that was to bring the same skill
            b, was_on = self.whole_before[place], self.on_before
            tb = self.told(place, b)
        if tb[1] == target and self.either_way(place, b):
            return
        if (b[0] == 'nothing' or self.goes_whole(name, args, place, b, tb, target, was_on)) and not (b[0] == 'git' and tb[1] == target and 'fork' not in self.lies.get(place, '')) and (ta[1] is None or ta[3]):
            self.note(f'{name}: broken off, and {place} is neither what it was nor ours, nor empty')

    def addressed(self, name, args):
        """The places that a command with an address is about"""
        if name != 'install':   # `enable` replaces nothing, with an address either
            return []
        return [p for p, w in (('shared', 'universal'), ('claude', 'claude-code'), ('codex', 'codex')) if w in args or '--for-all' in args]

    def known_besides(self, place, b):
        return set(b[-1])

    def unfinished(self, status, said):
        return bool(re.search('ot finished|still has|stays until|could not be|cannot be|As soon as its version has waited', status + said))

    def line(self, status, skill):
        return next((x for x in status.split(' | ') if x.startswith(skill + ' ')), '') + ' ' + status.partition(skill + ' ')[2].split(' | second ')[0]

    def newest(self, who, name):
        """The numbers of the versions that a command may put there: the latest, or the one before while that waits"""
        v = self.versions[who]
        old = [i + 1 for i, x in enumerate(v) if world.now() - x[1] >= paths.WAIT and not (who == 'ours' and i + 1 in self.gone_again)]
        return sorted({len(v), *(old[-1:])})

    def may(self, name, args, place, b, tb, now, was_on):
        """What README and the decisions allow to come of a place, as judge writes it; None: they say nothing"""
        may = self.may_be(name, args, place, b, tb, now, was_on)
        was = was_on['demo'] or {}
        if may and ('://' not in ''.join(args[1:2]) or place not in self.addressed(name, args) and self.target_of(args, was_on) == self.target_of((), was_on)) and name not in ('disable', 'disable-all', 'uninstall') and self.begun(was):   # what was agreed to before is done now
            target = 'theirs' if was.get('repo') == THEIRS else 'ours'
            may = [*may, 'left', *[f'{target} {i}{e}' for i in self.newest(target, name) for e in ('', ' under git', ' behind the link')], *(['nothing', 'folder'] if place == 'codex' else [])]
        if may and 'stranger' in self.versions and len(may) > ('left' in may):   # who has the name now is the source, once their address has been given
            may = [*may, 'left', *['stranger 1' + e for e in ('', ' under git', ' behind the link')]]
        return may

    def may_be(self, name, args, place, b, tb, now, was_on):
        what, who, n, more = tb
        if who is None and what == 'git' and self.last_seen.get(place) == b and self.last_told.get(place):
            who, n = self.last_told[place][1:3]   # it has been moved away, and cannot be asked for its commits any more
        if place == 'second':
            if name in ('enable', 'install') and args[1:2] != ('second',):
                return ['left']
            return None
        if name in ('disable', 'disable-all', 'uninstall'):
            was = was_on['demo'] or {}
            if self.begun(was):   # it finishes what was begun
                return ['left', *[f'{who} {i}' for who in ['theirs' if was['repo'] == THEIRS else 'ours'] for i in self.newest(who, name)]]
            return ['left']
        if name == 'enable' and args[1] == 'second':
            return ['left']
        lies = b[0]
        if '--for-all' in args:   # every program, with the outcome that it has named by itself
            args = [*args[:2], 'universal', 'claude-code', 'codex']
        if name in ('enable', 'install') and '://' in args[1]:
            target = 'theirs' if THEIRS in args[1] else 'fork' if FORK in args[1] else 'ours'
            if target == 'ours' and (self.gone or self.under != self.under_at_first) and not getattr(self, 'stranger', None):
                return ['left', *[x + e for x in [f'ours {i}' for i in self.newest('ours', name)] for e in ('', ' under git', ' behind the link')]]
            if target == 'fork':
                return None
            if name == 'enable':
                return self.of_the_source(name, place, b, who, target, was_on)
            named = {'universal': 'shared', 'claude-code': 'claude', 'codex': 'codex'}
            meant = {named[x] for x in args[2:] if x in named}
            if 'codex' in args:
                meant |= {'shared'}
            if self.lies.get('claude') == 'through a link' and meant & {'shared', 'claude'}:
                meant |= {'shared', 'claude'}   # one folder, whichever of its names is given
            led = b[1]['to'] if lies == 'link' else os.path.realpath(self.slots[place])   # a link may have given way meanwhile
            kept = any(f == os.path.normcase(led) and word not in ('in', 'out') for word, f in self.dirs(was_on['demo']))
            new = [f'{target} {i}' for i in self.newest(target, name)]
            behind = [x + e for x in new for e in ('', ' under git', ' behind the link')]
            if place == 'shared' and args[2:] == ('codex',) and self.told('codex', self.row_before['codex'])[1] == target:
                return ['left', *behind]   # Codex has a copy of its own already
            kind = self.lies.get(place, '')
            if place == 'codex' and 'codex' in args and who == target and lies != 'nothing':
                if lies == 'link' and 'its clone' not in kind and 'to shared' not in kind:
                    return ['nothing', *new]
                return ['nothing', *behind, *(['left'] if n in self.newest(target, name) and 'fork' not in kind or lies == 'git' and self.unpushed(place) or 'to shared' in kind else [])]
            if place == 'codex' and who == target and lies != 'nothing':
                return ['left', 'nothing', *behind]
            if place == 'codex' and lies == 'link' and not b[-1]:
                return ['left', 'nothing', *new]
            if place not in meant:   # only what is from there is updated there; with another source than before the former one stays
                goes_on = self.target_of(args, was_on) == self.target_of((), was_on) and (kept or lies == 'nothing')   # what the person has deleted does not have to come back
                return ['left', *(behind if who == target or goes_on else [])]
            if lies == 'nothing':
                return ['left'] if place == 'codex' else new
            if lies == 'link' and not b[-1]:
                return ['left', *new]   # it leads nowhere
            if lies == 'file' or not any(k == 'SKILL.md' for k in b[-1]):
                return ['left', *(new if not b[-1] else [])] if lies != 'link' else new
            if place == 'codex' and who != target:
                return ['nothing', 'left']
            kind = self.lies.get(place, '')
            if lies == 'link':
                if 'its clone' in kind and target == 'ours' or 'other clone' in kind and target == 'theirs':
                    return [x + ' behind the link' for x in new] + ['left']
                if 'to shared' in kind:
                    return None
                return [*new, *(['left'] if kept and who == target and n in self.newest(target, name) else [])]
            if lies == 'git':
                if self.unpushed(place) or 'with worktree' in kind or 'other worktree' in kind or 'its worktree' in kind and target != 'ours':
                    if who == target and place in self.changed_there and not re.search('edited|staged', kind):
                        return ['left', *[x + ' under git' for x in new]]   # git brings what does not touch the edit
                    return ['left'] if not re.search('tag only|lock|hidden', kind) else ['left', *new]   # git's own lock, a commit that only a tag has, an edit that git was told to pass over: what git does not tell by itself is not asked about, and goes along
                if kind.startswith('fork') and target == 'ours':
                    return new   # commits of another branch or of the person's own, pushed: moved away as a whole
                if who == target and 'commit pushed' in kind:
                    return new   # a commit that the main branch of the source never had, and that is pushed somewhere: moved away as a whole
                if who == target or target == 'ours' and kind.startswith(('its clone', 'its worktree')):
                    return [x + ' under git' for x in new] + (['left'] if n in self.newest(target, name) else [])
                return new + (['left'] if 'nothing committed' in kind else [])
            if who == target and n in self.newest(target, name):
                return ['left', *new]
            return new
        # No address: only copies of the source that it is kept from.
        repo = (now['demo'] or was_on['demo'] or {}).get('repo')
        if not repo:
            return ['left']
        return self.of_the_source(name, place, b, who, 'theirs' if repo == THEIRS else 'ours', was_on)

    def of_the_source(self, name, place, b, who, target, was_on):
        """Where nothing is replaced: only copies of the source that it is updated from"""
        lies = b[0]
        if lies in ('nothing', 'file') or not any(k == 'SKILL.md' for k in b[-1]):
            return ['left', *([f'{target} {i}' for i in self.newest(target, name)] if self.begun(was_on['demo']) else [])]
        if who != target:
            return ['left', *([f'{target} {i}' for i in self.newest(target, name)] if self.begun(was_on['demo']) else [])]
        if lies == 'link' and 'checkout' in self.lies.get(place, ''):
            return ['left']
        if self.hardly_ours(place, b) and name in ('enable', 'enable-all') and not was_on['demo']:
            return ['left']
        end = {'git': ' under git', 'link': ' behind the link'}.get(lies, '')
        return ['left'] + [f'{target} {i}{end}' for i in self.newest(target, name)]

    def unpushed(self, place):
        kind = self.lies.get(place, '')
        if place in self.changed_there:
            return True   # edited later on
        return bool(re.search(r'edited|staged|hidden|commit$|branch|stash|tag only|tag here|merging|rebasing|lock|own repository$', kind)) and self.slots[place].exists()

    def lost(self, name, after, row):
        """What was only here must be here still, or in the folder for temporary files; `moved` looks whether that is said"""
        everything = {v for a in after.values() for v in a[-1].values() if isinstance(v, bytes)} | set(self.in_away().values())
        for text, (place, what) in list(self.precious.items()):
            if text in everything or text in self.beside.values():
                continue
            if self.put_aside(self.slots[place], text):
                continue
            row.setdefault('gone', []).append([place, what or 'the file'])
            self.note(f'{name}: LOST {what or "the file"} in {place}')
            self.told_lost.add(text)
            del self.precious[text]
        repositories = [p.parent for d in {self.h.near, self.h.far} - {None} for p in d.rglob('.git')]
        for c, (place, what) in list(self.commits.items()):
            there = [p for p in [*self.slots.values(), self.h.path('dev/main'), self.h.path('dev/main2')] if (p / '.git').exists() and self.git('cat-file', '-e', c, where=p, ok=False)[0] == 0]
            at = self.slots[place]
            aside = [p for p in [*repositories, *[g.parent for d in at.parent.glob('.skill-refresher*') if d.is_dir() for g in d.rglob('.git')]] if self.git('cat-file', '-e', c, where=p, ok=False)[0] == 0]
            pushed = any(r.has(c) for r in world.names.values())
            if not there and not aside:
                row.setdefault('gone', []).append([place, what, pushed])
                if not pushed:
                    self.note(f'{name}: LOST {what} in {place}')
                del self.commits[c]

    def beyond(self, name, row, now):
        """Nothing left behind, nothing else touched"""
        if not getattr(self, 'broken', False):
            left = [str(p.relative_to(self.h.dir)).replace(os.sep, '/') for p in self.h.dir.rglob('.skill-refresher*') if p != self.h.root and '.program' not in p.relative_to(self.h.dir).parts]
            if left and not self.obstacle and not self.unfinished(row['status'], row['said']):
                self.note(f'{name}: left behind {left}')
            for place, p in self.slots.items():
                if self.lies.get(place, 'nothing') == 'nothing' and p.is_dir() and not p.is_symlink() and not os.listdir(p) and not self.obstacle and not self.unfinished(row['status'], row['said']):
                    self.note(f'{name}: an empty folder is left in {place}')
            if os.listdir(self.h.temp):
                self.note(f'{name}: left in the temporary folder {os.listdir(self.h.temp)[:4]}')
                wipe(self.h.temp); self.h.temp.mkdir()
            if not WINDOWS and ' broken ' not in self.text and any(os.path.lexists(self.h.root / x / 'lock') for x in ('demo', 'second', '.program')):
                self.note(f'{name}: a lock is left')
            for s, t in now.items():
                if (t is not None) != (s in self.tasks()) and not (t and 'its task is disabled in the system\'s scheduler, or gone' in self.line(row['status'], s)):
                    self.note(f'{name}: {s} is {"on" if t else "off"}, but of tasks there are {self.tasks()}')
        places = [p.parent.relative_to(self.h.dir).as_posix() + '/' for p in self.slots.values()]
        outside, beside = ({k: v for k, v in x.items() if '.skill-refresher' not in k and k not in places} for x in (self.outside(), self.beside))
        if outside != beside:
            k = sorted(k for k in {**outside, **beside} if outside.get(k) != beside.get(k))
            theirs_on, may = (now['demo'] or {}).get('repo') == THEIRS, []
            if 'link to its clone' in self.kind or 'link to other clone' in self.kind and theirs_on:   # git updates that clone
                may.append('dev/demo/')
            if 'link to other' in self.kind and theirs_on:   # a copy of the enabled skill, behind a link
                may.append('Documents/demo/')
            if 'worktree' in self.kind:
                may += ['dev/main/.git/', 'dev/main2/.git/']
            if 'link to other clone' in self.kind:   # git was asked there, and has written down that
                may.append('dev/demo/.git/FETCH_HEAD')
            if not all(x.startswith(tuple(may)) for x in k) and not (self.kind.startswith('link to old') or 'link to old' in self.kind) or not k:
                self.note(f'{name}: changed what is not concerned: {k[:6]}')
            row['elsewhere'] = k[:6]
            self.beside = outside

    def tasks(self):
        return [re.sub(r'^skill-refresher[-. ]([^.]*).*', r'\1', x) for x in self.h.tasks()]

    def true(self, name, args, before, after, said, code, status, now, was=None):
        """What is said fits what there is"""
        text = said + ' | ' + status
        short = lambda place: '~/' + '/'.join(NAMES[place])
        on = now['demo']
        called = {'shared': 'Universal', 'claude': 'Claude Code', 'codex': 'Codex'}
        for place in self.slots:
            if place == 'second' or not on or name in ('disable', 'disable-all', 'uninstall'):
                continue
            b, a = before[place], after[place]
            ta = self.told(place, a)
            here = os.path.realpath(self.slots[place])
            kept = any(f == os.path.normcase(here) for _, f in self.dirs(on))
            meant = place in self.lies and place in self.addressed(name, args)
            leads = self.clean(str(here)).replace('\\', '/')
            if a[0] != 'nothing' and not kept and short(place) not in text and leads not in text.replace('\\', '/') and ('SKILL.md' in a[-1] or meant and (a[-1] or a[0] == 'link')):
                self.unfinished(status, said) or 'disabled in the system' in status or 'a new version waits' in status and any(word == 'add' for word, _ in self.dirs(on)) or self.note(f'{name}: {place} ({self.lies.get(place, "nothing")}) is not updated, and nobody says so')
            if self.after_break and place in self.at_kill:   # by now it may be a mixture; where the person has been at it since, what was there before the break is theirs to replace
                b = self.whole_before[place]
            other = self.told(place, b)[1]
            if name == 'install' and b[0] in ('folder', 'git') and a != b and other != ta[1] and ta[1] and (other or self.at_home(self.slots[place], b[-1], a[-1])) and 'SKILL.md' in b[-1] and not (self.after_break and (self.note_in(self.slots[place]) or self.is_kept(place, self.on_before['demo'], other))) and not re.search('(Replaced in|Taken out of|Moved out of the skill\'s folder in) [^|:]*' + called[place], said):
                self.note(f'{name}: what was in {place} has given way, and the answer does not say so')
            if b[0] == 'link' != a[0] and re.search(f'(Replaced in|Taken out of) ([^|:]*, )?{called[place]}(, [^|:]*)?: (?!a link{"|the skill from" if self.after_break and self.broken_target != ta[1] else ""})', said):   # unless that start, or the one before, had put the other one there
                self.note(f'{name}: what was only a link in {place} is called another skill')
            why = re.search(r'(?:^|Left alone: |\| )' + re.escape(short(place)) + r'[.:] ([^|]*)', text)
            if why and '://' not in ''.join(args[1:2]) and re.search('push them or take|the version comes', why[1]) and (other not in (None, 'theirs' if on['repo'] == THEIRS else 'ours') or self.lies.get(place) == 'own repository'):
                self.note(f'{name}: {place} is not of this source, but the reason told is another: {why[1]}')
            if name == 'install' and place == 'codex' and set(args) & {'codex', '--for-all'} and a != b and ta[1] == ('theirs' if THEIRS in args[1] else 'ours') and 'Codex' not in said:
                self.note(f'{name}: the copy in codex was updated, and the answer does not name Codex')
        if 'Nothing was changed' in said and 'and the version comes' in said:
            self.note(f'{name}: "Nothing was changed", and yet "the version comes"')
        if 'stranger' in self.versions and name == 'enable' and args[1] == 'demo' and 'there is no public repository' in said:
            self.note(f'{name}: "there is no public repository", but there is another one of the name')
        if 'stranger' in self.versions and name in ('enable', 'install') and '://' in args[1] and not code and was and on and was['repo'] == on['repo'] and was.get('id') != on.get('id') and not re.search('another repository|other repository', said):
            self.note(f'{name}: nobody says that this is another repository of the same name')
        if name in ('enable', 'install') and '://' in args[1]:
            target = 'theirs' if THEIRS in args[1] else 'ours'
            done = [p for p in self.slots if p != 'second' and self.told(p, after[p])[1] in (target, 'stranger')]
            if FORK not in args[1] and code == 0 and not done and not self.unfinished(status, said):
                self.note(f'{name}: exit code 0, but the skill is nowhere')
            if code and not self.after_break and any(before[p] != after[p] for p in self.slots) and not self.unfinished(status, said):
                self.note(f'{name}: exit code {code}, and yet something has changed')
        # A refusal that changes nothing makes no check either: status goes on saying what the last one has found.
        for d in re.findall(r'\d{4}-\d\d-\d\d', self.h.out):
            if 'waits until ' + d in self.h.out and not self.muted and not (code and 'Nothing was changed' in said) and time.mktime(time.strptime(d, '%Y-%m-%d')) + 86400 < world.now():
                self.note(f'{name}: "waits until" a day that has passed')
        if re.search(r'the skill from *[.,|]', said):
            self.note(f'{name}: the source of the former skill has no name')
        if self.after_break and 'is in no folder of a known program' in said and any(after[p][-1] != self.whole_before[p][-1] and after[p][-1] and not self.told(p, after[p])[1] for p in self.slots):
            self.note(f'{name}: "in no folder", and it is half done')
        if 'Nothing was changed: automatic updates had been enabled' in said and 'it was broken off' in status:
            self.note(f'{name}: "nothing was changed", and it is half done')
        if name in ('enable', 'install') and '://' in args[1] and on and on['repo'] != (was or {}).get('repo'):
            for place, b in before.items():
                other = self.told(place, b)[1]
                if b[0] in ('folder', 'git') and 'SKILL.md' in b[-1] and b == after[place] and other != ('theirs' if THEIRS in args[1] else 'ours') and not (was and other == ('theirs' if was['repo'] == THEIRS else 'ours')) and any(f == os.path.normcase(os.path.realpath(self.slots[place])) and word in ('in', 'out', 'yes') for word, f in self.dirs(on)) and not re.search('What lies there now stays|still has', said) and self.clean(str(self.slots[place])).replace('\\', '/') not in said.replace('\\', '/'):
                    self.note(f'{name}: another skill in {place} will give way later, and the answer does not say so')
        if re.search(r'not found in|Traceback|Exception|: line \d+:', text):
            self.note(f'{name}: an error on the screen: {said[:200]}')

    # ---- the end ----
    def settle(self):
        if not self.tasks() and (self.steps[-1] in ('off', 'off all', 'uninstall') or not (self.h.state() or self.h.state('second'))):
            return
        if self.obstacle:
            for undo in 'network', 'files_come', 'git_is_back':
                getattr(self, undo)()
            if self.refuses:
                self.temp_is_back()
            for f in 'no-tasks', 'disk-is-full':
                self.h.path(f).unlink(missing_ok=True)
            self.beside = self.outside()
            if self.linked and is_link(self.linked[0]):
                self.linked[0].rmdir() if WINDOWS else self.linked[0].unlink()
                shutil.copytree(self.linked[1], self.linked[0])
            if getattr(self, 'held', None):
                self.set_free()
        was, seen = self.snapshot(), self.seen[-1]['status']
        self.at_step = len(self.steps) + 1
        waiting = lambda: {k for k in ('demo', 'second') if (self.h.state(k) or {}).get('waiting')}
        waited = waiting()
        self.day()
        self.after_break = self.after_break and 'it was broken off' in self.seen[-1]['status']
        calm = lambda t: re.sub(r'last checked \S+', '', t)
        waits = waiting()
        hindered = self.steps[-1] in ('install', 'on', 'other by address', 'on by address', 'day', 'wait', 'comes', 'again', 'install other') and any(s in ('no network', 'files do not come', 'no git', 'in use') for s in self.steps) or re.search(' (broken|silent|refused|cut off) at', self.text)
        self.steps.append('(day)')
        came = waited - waits if paths.BY_LOG else set()
        now = self.snapshot()
        others = [p for p in was if was[p] != now[p] and ('second' if p == 'second' else 'demo') not in came]
        promised = 'The next check' in seen or 'missing or empty' in seen   # something else has been at it after the last check, and status has said what comes of it
        if others and not hindered and not promised and not self.linked and 'deletes folder' not in self.text:
            self.note(f'the next day changes the folders although nothing has happened: {others}')
        if waits:
            self.steps.append('(wait)')
            self.wait()
        was, seen = self.snapshot(), self.seen[-1]['status']
        self.day()
        self.steps.append('(day)')
        if self.snapshot() != was:
            self.note('the day after that changes the folders once more')
        in_order = lambda t: ' | '.join(sorted(calm(t).split(' | ')))   # two notes of folders may change places
        if not paths.still_true(calm(seen), calm(self.seen[-1]['status'])) and in_order(seen) != in_order(self.seen[-1]['status']):
            self.note(f'the day after that says something else: {seen} >> {self.seen[-1]["status"]}')
        for place, was in self.now_seen.items():
            n = self.told(place, was)[2]
            if was[0] == 'folder' and self.told(place, was)[1] == 'ours' and self.is_kept(place, self.h.state(), 'ours') and not self.gone and 'stranger' not in self.versions and n < len(self.versions['ours']) and self.versions['ours'][n - 1][0] != self.versions['ours'][-1][0] and '~/' + '/'.join(NAMES[place]) not in self.seen[-1]['status'] and not re.search('copies stay|disabled in the system', self.seen[-1]['status']) and 'unfit version' not in self.text and 'theirs' not in str(self.told(place, was)):
                self.note(f'in the end there is still version {n} in {place}, and nobody says why')
        nobody = re.fullmatch('its clone( with own)?(, claude nothing)?', self.kind) and all(re.sub(' broken at .*', '', s) in ('git stops halfway', 'on', 'on by address', 'install', 'comes', 'day', 'wait', 'days pass', 'new version', 'turns file into folder', '(day)', '(wait)') for s in self.steps)   # has changed anything
        its_reason = not nobody and (re.search('clone|repository|worktree|fork', self.kind) or 'clones there' in self.text)   # git's own, or a person's change there: it is said, and waits for them. But what is tried again by itself has to succeed one day
        if ('will be tried again by itself' if its_reason else 'ot finished') in self.seen[-1]['status']:
            self.note(f'it does not come to an end: {self.seen[-1]["status"]}')

    def step(self, s):
        m = re.fullmatch(r'(.*) (silent|refused|cut off) at (\d+)', s)
        if m:
            s = m[1]
            if s == 'comes':
                self.day()
                s = 'wait'
            self.silence = Silence(int(m[3]), m[2], world.instead)
        m = re.fullmatch(r'(.*) broken at (\d+)', s)
        self.broken = False
        if not m:
            if s in WITH_A_SKILL and not any((p / 'SKILL.md').exists() for p in self.slots.values()):
                return   # in a chain put together at random there may be none by now
            there = self.snapshot() if s in WITH_A_SKILL and self.after_break else {}
            getattr(self, s.replace(' ', '_'))()
            now = self.snapshot() if there else {}
            self.at_kill = {p: v for p, v in self.at_kill.items() if not there or there[p] == now[p]}   # where the person has been at it, what the break left says nothing any more
            for p, v in there.items():
                if v == self.whole_before[p]:   # what the break has not touched is as the person leaves it now
                    self.whole_before[p] = self.snapshot()[p]
            if s in WITH_A_SKILL:
                self.beside = self.outside()   # they may have written behind a link
                self.stays = {p: self.snapshot()[p][-1] for p in self.stays if p != self.place_name or s != 'puts other there'}
            self.after_break = self.after_break and 'it was broken off' in self.seen[-1]['status']
            return
        self.kill_at = int(m[2])
        there = self.snapshot()   # after two breaks in a row it is held against what was there before the first, but for what the person has done since
        theirs = lambda p: {k: x for k, x in there[p][-1].items() if isinstance(x, bytes) and x in self.precious}
        self.whole_before = there if not self.after_break else {p: v if p in self.at_kill else there[p] if self.told(p, there[p])[1] else (*v[:-1], {**v[-1], **theirs(p)}) if v[0] == 'folder' else v for p, v in self.whole_before.items()}
        if not self.after_break:
            self.version_before = {p: self.told(p, v)[2] for p, v in there.items()}   # a clone is told by its HEAD, which the break may move
        if m[1] in ('comes', 'wait', 'day') and not self.h.state():   # in a chain put together at random it may be off by now
            self.kill_at = None
            return getattr(self, m[1])()
        if m[1] in ('comes', 'wait', 'day'):
            if m[1] == 'comes':
                self.day_alone()
            world.later(1 if m[1] == 'day' else 2.1)
            self.h.edit(day='2000-01-01')
            self.program('run', 'demo', name=m[1])
        else:
            getattr(self, m[1].replace(' ', '_'))()
        if not self.broken and self.kill_at < 9999:
            self.unreached += s,
        self.kill_at, self.after_break = None, self.broken
        self.broken = False

    def day_alone(self):
        at, self.kill_at = self.kill_at, None
        self.day()
        self.kill_at = at

    def run(self):
        try:
            for i, s in enumerate(list(self.steps)):
                self.at_step = i + 1
                self.step(s)
            self.ended = len(self.seen)
            self.settle()
        except Exception:
            self.note('broken off: ' + paths.traceback.format_exc()[-900:])
        if test.fails:
            self.note(f'the shell complains: {test.fails}')
            test.fails.clear()
        self.heed_the_host()
        world.down, world.instead = set(), None
        self.writable()
        self.h.gone()
        return dict(chain=self.text, unreached=self.unreached, rested=self.steps, ended=getattr(self, 'ended', 0), seen=self.seen, odd=self.odd, leftover=None, rest=self.read_lines(),
                    **({'changes': len(self.steps_done), 'last': self.step_name} if self.steps_done is not None else {}), **({'asked': self.steps_done, 'unanswered': self.unanswered} if re.search(' (silent|refused|cut off) at', self.text) else {}))


AT_RANDOM = ['adds file', 'edits', 'adds next', 'adds folder next', 'adds extra', 'puts other there']   # not to be changed, or the chains of a seed are others
FROM_ELSEWHERE = ['old put back', 'newest from elsewhere']
WITH_A_SKILL = [*AT_RANDOM, 'edits in folder', 'adds in folder', *FROM_ELSEWHERE]


def at_random(n, seed, elsewhere=False):
    """Chains that nobody has thought of: two folders, two to four steps with two sources, half of the commands broken off at a place taken at random (beyond the last one: not at all), some with a host that is silent at one question or from one on, in one chain of five the folder for temporary files on another disk; a last command; settle lets two days pass.
    Chain i of a seed is always the same, however many are asked for. elsewhere: something else works on the folders too."""
    commands = ['on', 'on by address', 'other by address', 'install', 'install shared', 'install claude', 'install other', 'install other claude', 'off']
    doings = ['new version', 'new other version', 'days pass', 'day', 'puts mine there', 'clones there', 'deletes folder', *AT_RANDOM, *(FROM_ELSEWHERE * 4 if elsewhere else [])]
    chains = []
    for i in range(n):
        r = random.Random(f'{seed} {i}')
        lies = [r.choice(r.choice([PLAIN, PLAIN, LINKS, CLONES + MINE])) for _ in range(2)]
        if 'link' in lies[0] and 'link' in lies[1]:   # they would lead to the same place
            lies[1] = r.choice(PLAIN)
        steps = []
        for _ in range(r.randint(2, 4)):
            if steps and r.random() < 0.4:
                steps.append(r.choice(doings))
            elif r.random() < 0.2:
                steps += ['in use', r.choice(commands), 'set free']
            else:
                steps.append(r.choice(commands) + (f' broken at {r.randint(1, 50)}' if r.random() < 0.5 else f' {r.choice(["silent", "refused", "cut off"])} at {r.randint(1, 30)}' if r.random() < 0.3 else ''))
        if r.random() < 0.2:
            steps.insert(0, 'temp on another disk')
        chains.append(f'{lies[0]}, claude {lies[1]}: ' + ', '.join([*steps, r.choice(commands)]))
    return chains


def at_random_with_turns(n, seed):
    """The same about versions that turn a file into a folder and back, for clones above all; git may be broken off with half of a file there"""
    chains = []
    for i in range(n):
        r = random.Random(f'turns {seed} {i}')
        lies = [r.choice(['its clone', 'its clone', 'its clone with own', 'its clone with own', 'old', 'old with own', 'old edited with own']), r.choice(['nothing', 'nothing', 'nothing', 'old', 'its clone', 'other'])]
        steps, turned = [r.choice(['on', 'on', 'on by address', 'install'])], False
        for _ in range(r.randint(1, 3)):
            steps.append('new version' if turned and r.random() < 0.7 else 'turns file into folder')
            turned = steps[-1] != 'new version'
            steps.append('comes' + (f' broken at {r.randint(5, 14)}' if r.random() < 0.7 else ''))   # git, in the middle too, comes among the first
            if r.random() < 0.5:
                steps.append(r.choice(['edits in folder', 'edits in folder', 'adds in folder', 'edits', 'adds file']))
            if r.random() < 0.3:
                steps.append(r.choice(['day', 'on by address', 'install', 'off', 'other by address', 'on']) + (f' broken at {r.randint(1, 45)}' if r.random() < 0.3 else ''))
        chains.append(f'{lies[0]}, claude {lies[1]}: ' + ', '.join(['git stops halfway', *steps, r.choice(['day', 'day', 'on by address', 'install', 'off', 'other by address'])]))
    return chains


def together(whole, broken):
    """One row for a chain that was broken off before each of its changes: that of the whole one, with all that was odd in the others and what they came to"""
    odd, ends, says = {}, {}, {}
    for r in broken:
        n = int(re.findall(r' broken at (\d+)', r['chain'])[-1])
        for o in r['odd']:
            odd.setdefault(re.sub(r'\d+', 'N', o), []).append((n, r['last'], o))
        if r['seen']:
            last = r['seen'][max(r['ended'], 1) - 1]
            p = last['places']
            says.setdefault(last['said'] or last['status'], []).append(n)
            ends.setdefault('; '.join(f'{k}: ' + (f'{v["now"][1]} {v["now"][2]}' if v['now'][1] else 'an empty folder' if v['now'][0] == 'folder' and not v['now'][3] else v['now'][0]) + (f' and {v["now"][3]}' if v['now'][1] and v['now'][3] else '') for k, v in p.items() if v['now'][0] != 'nothing'), []).append(n)
    return {**whole, 'chain': whole['chain'].replace(' broken at 9999', ' broken anywhere'), 'ends': ends, 'says': says,
            'odd': whole['odd'] + [f'broken at {[x[0] for x in v][:12]}, the first before "{v[0][1]}": {v[0][2]}' for v in odd.values()]}


def digest(what):
    """What lies in a place, in short: two runs of a chain can be compared by it"""
    return hashlib.md5(repr([what[0], sorted(what[-1].items()) if what[0] != 'link' else sorted(what[2].items())]).encode()).hexdigest()[:12]


NOT_SO = re.compile(r"no longer|there is no |never published|none of the copies|in no folder|another skill|no SKILL\.md|not as the author|count as your own|perhaps left over|not in this version|is gone|not found|taken away|removed", re.I)   # what may be said only if it was answered
plainly = lambda question: re.sub(r'[0-9a-f]{40}', 'HASH', re.sub(r'repositories/\d+|projects/\d+', 'NUMBER', question))
calm = lambda t: re.sub(r'last checked \S+', '', t)


def together_silent(whole, silent):
    """One row for a chain in which each question of a start got no answer in turn, held against the same chain with all answers:
    at that start a folder stays as it was or comes to the same, and nothing is said to be so that nobody has answered; in the end all is the same."""
    odd, never = {}, {plainly(q) for q in whole['asked']}
    whole_said = lambda row: re.split(r' \| |(?<=\.) ', re.sub('did not answer, or there is no network', 'did not answer', row['said'] + ' | ' + row['status']))
    edited = lambda x: (lambda m: (m[1], set(m[2].split(', '))) if m else ('', set()))(re.fullmatch(r'(In .* edited or damaged): (.*)\.', x))
    part_of = lambda x, them: any(edited(x)[1] and edited(x)[0] == edited(o)[0] and edited(x)[1] < edited(o)[1] for o in them)   # about these files there was an answer
    for r in silent:
        n, notes = int(re.findall(r' (?:silent|refused|cut off) at (\d+)', r['chain'])[-1]), list(r['odd'])
        never -= {plainly(q) for q in r['unanswered']}
        i = next((i for i, s in enumerate(r['seen']) if s['muted']), None)
        if i is not None and len(whole['seen']) > i:
            s, w = r['seen'][i], whole['seen'][i]
            for p, v in s['places'].items():
                if v['sums'][1] not in w['places'][p]['sums'] and not v['only_more']:   # what was missing comes whatever else is there
                    notes.append(f'{s["step"]}: {p} is neither as it was nor as with an answer: {v["now"]}')
            notes += [f'{s["step"]}: says so without an answer: {x}' for x in whole_said(s) if NOT_SO.search(x) and not part_of(x, whole_said(w)) and x not in whole_said(w) + (whole_said(whole['seen'][i - 1]) if i else [])]   # or it was so before
            if any(k not in w['says_new'] or any(v['was'][:3] == v['now'][:3] != w['places'][p]['now'][:3] for p, v in s['places'].items() if (p == 'second') == (k == 'second')) for k in s['says_new']):   # it has looked today, it says, and yet a folder has not what it has with all answers
                notes.append(f'{s["step"]}: says "up to date" without an answer: {s["status"][:200]}')
            a, b = r['seen'][-1], whole['seen'][-1]
            notes += [f'in the end {p} is another than with all answers: {v["now"]}, not {b["places"][p]["now"]}' for p, v in a['places'].items() if v['sums'][1] != b['places'][p]['sums'][1]]
            if calm(a['status']) != calm(b['status']):
                notes.append(f'in the end it says something else than with all answers: {calm(a["status"])} >> {calm(b["status"])}')
        for o in dict.fromkeys(notes):
            if o not in whole['odd']:
                odd.setdefault(re.sub(r'\d+', 'N', o), []).append((n, plainly(r['last']), o))
    return {**whole, 'chain': re.sub(r' (silent|refused|cut off) at 9999', r' \1 anywhere', whole['chain']), 'never': sorted(never),
            'odd': whole['odd'] + [f'no answer to {[x[0] for x in v][:12]}, {"; ".join(list(dict.fromkeys(x[1] for x in v))[:4])}: {v[0][2]}' for v in odd.values()]}


def outcome(row):
    """The end of a step, without what differs from chain to chain only by its number"""
    words = re.sub(r'part\d+|<\d+>', 'N', row['said'] + ' >> ' + row['status'])
    return row['step'], row['code'], words, tuple((p, v.get('did'), tuple(v.get('kept', ())), v['now'][0], bool(v['now'][3])) for p, v in row['places'].items()), str(row.get('gone'))


def unique(rows):
    """{chain: the others that came to the same by the same lines}, like the one of paths.py: a chain is taken if one of its steps went another way through the script or ended otherwise than every step of a shorter one"""
    steps = []
    for r in rows:
        kind, _, names = r['chain'].partition(': ')
        for s in r['seen'][:r['ended']]:
            done = names.split(', ')[:s['at']]
            steps.append((len(done) + kind.count(','), len(kind), f'{kind}: {", ".join(done)}', s))
    steps.sort(key=lambda x: x[:3])
    first, count = {}, {}
    for _, _, chain, s in steps:
        key = outcome(s), tuple(s['lines'])
        first.setdefault(key, chain)
        count.setdefault(first[key], set()).add(chain)
    return {c: len(v) - 1 for c, v in count.items()}


# ---- The chains ----
CLONES = ['other clone', 'other clone new file', 'other clone file in the way', 'other clone file for a folder', 'other clone ignored file', 'other clone edited', 'other clone staged', 'other clone new file staged', 'other clone hidden edit', 'other clone commit',
          'other clone commit pushed', 'other clone branch', 'other clone stash', 'other clone loose commit', 'other clone detached', 'other clone tag only', 'other clone tag here', 'other clone short', 'other clone merging', 'other clone rebasing', 'other clone lock',
          'other clone with worktree', 'other worktree', 'other worktree commit', 'own repository', 'own repository nothing committed']
MINE = ['its clone', 'its clone newest', 'its clone with own', 'its clone far behind with own', 'its clone far behind edited with own', 'its worktree', 'fork', 'fork that knows ours', 'link to its clone']
PLAIN = ['nothing', 'newest', 'old', 'old with own', 'old edited with own', 'far behind', 'far behind edited', 'far behind with own', 'far behind edited with own', 'other', 'other with own', 'unknown', 'empty', 'notes', 'skills inside', 'file']
LINKS = ['link to old', 'link to other', 'link to nothing', 'link into checkout', 'link into other checkout', 'link to other clone']
ALL = PLAIN + LINKS + CLONES + MINE


def groups():
    """All that was thought of, in parts that can be started by name"""
    rows, found = [], {}

    def done(name):
        found[name] = list(dict.fromkeys(rows))
        rows.clear()
    # Whatever lies there, and each command that may replace it; alone, and beside a copy that is kept
    for k in ALL:
        rows.extend([f'{k}: install, again', f'{k}: on by address, again', f'{k}: on', f'{k}: on by all', f'{k}: install claude', f'claude {k}: install claude, day', f'old, claude {k}: on by address', f'old, claude {k}: on, new version, comes',
                 f'old, claude {k}: on, install', f'old, claude {k}: on, install claude', f'old, claude {k}: on, other by address', f'claude {k}: install, off', f'old, codex {k}: install codex', f'codex {k}: install codex', f'old, codex {k}: install all',
                 f'{k}: other by address', f'{k}: install other, install, install other'])
    done('lies')
    # From one source to another, and back
    rows.extend([f'{k}: {c}' for k in ('old', 'old with own', 'its clone', 'its clone with own', 'its worktree', 'link to old', 'old, claude old', 'old, claude other with own', 'old, claude unknown', 'old, claude link to shared', 'its clone, claude old', 'old, claude other clone')
             for c in ('on, other by address, take that back', 'on, install other, take that back', 'on by address, new other version, other by address, day', 'on by address, new version, day, other by address, day', 'on by address, other by address, new version, comes, new other version, comes',
                       'on by address, install other claude, on by address', 'install, install other, install', 'on by address, files do not come, other by address, day, files come, day')])
    done('sources')
    # The person, while it is on
    for k in 'old', 'old, claude old', 'its clone', 'link to its clone', 'link to old', 'old, claude link to shared':
        rows.extend([f'{k}: on, {c}' for c in ('adds file, new version, comes', 'deletes folder, day, new version, comes', 'deletes folder, month', 'deletes folder, again', 'deletes folder, install', 'puts other there, new version, comes', 'puts other there, again',
                                           'puts other there, on by address', 'puts other there, install', 'puts other there, off', 'puts unknown in claude, new version, comes', 'puts unknown in claude, install', 'puts unknown in claude, install shared',
                                           'moves to claude, new version, comes', 'copies to claude, new version, comes', 'copies to claude, puts other there, day')])
    done('person')
    # The author
    for k in 'old', 'its clone', 'old, claude old with own', 'link to its clone':
        rows.extend([f'{k}: on, {c}' for c in ('removes, day, day', 'removes, comes, puts back, comes', 'moves, day', 'moves, comes, new version, comes', 'moves and changes, day, comes', 'moves near another, comes', 'replaced by another, comes', 'repository renamed, new version, comes',
                                           'repository renamed, again', 'repository renamed, on by address', 'repository deleted, comes', 'repository deleted, again', 'repository deleted, on by address', 'repository deleted, install', 'made anew the same, comes', 'made anew the same, on',
                                           'made anew the same, on by address', 'renamed and taken, new version, comes', 'renamed and taken, on by address', 'new version, day, new version, comes', 'new version, new version, comes', 'rewrites, comes', 'goes back, comes', 'new version, day, removes, wait',
                                           'new version, day, moves, wait', 'new version, day, repository deleted, wait', 'removes, on by address', 'removes, install', 'removes, off', 'new version, day, install', 'new version, day, again')])
        rows.extend([f'{k}: {c}' for c in ('removes, on', 'removes, on by address', 'moves, on', 'moves, on by address', 'repository deleted, on', 'repository renamed, on', 'repository renamed, on by address', 'made anew the same, on by address', 'replaced by another, days pass, on', 'replaced by another, days pass, on by address')])
    done('author')
    # Several skills, and turning off
    rows.extend([f'{k}: {c}' for k in ('old, second old', 'old, claude other with own, second old', 'its clone, second unknown', 'old, second other', 'old, claude old, second notes')
             for c in ('on by all', 'on by all, again', 'on by all, new version, new second, comes', 'on by all, off', 'on by all, off all', 'on by all, uninstall', 'on by all, off, new version, new second, comes', 'on, second on, off all, on by all', 'on, uninstall, on', 'on by all, uninstall, on by all',
                       'on, on by all, off all', 'on by all, other by address, off all', 'on by all, new version, day, off', 'on by all, new version, day, off all', 'on by all, new version, day, uninstall', 'off', 'off all', 'uninstall')])
    done('several')
    # What keeps it from its work
    for k in 'old', 'old, claude other with own', 'other with own', 'its clone', 'other clone new file', 'old, claude other clone new file':
        rows.extend([f'{k}: {c}' for no, yes in (('no network', 'network'), ('files do not come', 'files come'), ('no git', 'git is back'), ('in use', 'set free'))
                 for c in (f'{no}, install, {yes}, day', f'{no}, on by address, {yes}, day', f'on, {no}, install, {yes}, day', f'on, {no}, new version, comes, {yes}, day', f'on, {no}, other by address, {yes}, day', f'on, {no}, off, {yes}', f'on, {no}, uninstall')])
    rows.extend([f'{k}: {c}' for k in ('old', 'old, claude other with own', 'other with own', 'other clone new file', 'its clone', 'link to other', 'old, claude link to other')
                 for no, yes in (('disk full', 'disk has room'), ('no scheduler', 'scheduler is back')) for c in (f'{no}, install, {yes}, day', f'on, {no}, install, {yes}, day', f'on, {no}, new version, comes, {yes}, day', f'on, {no}, other by address, {yes}, day')])
    rows.extend([f'{k}: disk full, on by address, {c}' for k in ('other with own', 'other clone new file', 'link to other', 'codex other with own', 'far behind edited with own') for c in ('disk has room, day', 'off')])
    rows.extend([f'{k}: {no}, install codex, {yes}, day' for k in ('codex other with own', 'codex other clone new file') for no, yes in (('disk full', 'disk has room'), ('in use', 'set free'), ('no scheduler', 'scheduler is back'))])
    rows.extend([f'{k}: {c}' for k in ('old by gh', 'old with linked part', 'old, claude old by gh', 'old, claude old with linked part') for c in ('on', 'on by address', 'install', 'on, new version, comes', 'other by address', 'on, other by address, take that back')])
    rows.extend([f'{k}: {c}' for k in ('old', 'its clone') for c in ('on, unfit version, comes', 'on, unfit version, comes, new version, comes', 'unfit version, days pass, on', 'unfit version, days pass, install', 'on, unfit version, comes, again')])
    done('hindered')
    for part, chains in BROKEN.items():
        rows.extend(chains)
        done(part)
    return found


def begun(at):
    return [f'{k}: {c}' for k, cs in at.items() for c in cs]


BROKEN = {
    'broken-day': begun({
        'old': ['on by address broken anywhere, day', 'on, new version, comes broken anywhere, day', 'on, other by address broken anywhere, day'],
        'other with own': ['install broken anywhere, day'],
        'old, claude other with own': ['on, install broken anywhere, day'],
        'other clone new file': ['install broken anywhere, day'],
        'other clone ignored file': ['install broken anywhere, day'],
        'its clone with own': ['on, new version, comes broken anywhere, day', 'on, other by address broken anywhere, day'],
        'link to other': ['install broken anywhere, day'],
        'link into checkout': ['on by address broken anywhere, day'],
        'codex other with own': ['install codex broken anywhere, day']}),
    'broken-own': begun({   # a file of the version that the person has edited, or has one of the same name of
        'old': ['on, edits, new version, comes broken anywhere, day', 'on, adds next, new version, comes broken anywhere, day', 'install broken anywhere, edits, day', 'install broken anywhere, edits, on']}),
    'broken-person': begun({   # the person comes before the program
        'old': ['on, new version, comes broken anywhere, puts mine there, day', 'on, new version, comes broken anywhere, adds there, day', 'on, other by address broken anywhere, puts mine there, day'],
        'other with own': ['install broken anywhere, puts mine there, day', 'install broken anywhere, adds there, day', 'install broken anywhere, puts mine there, off', 'install broken anywhere, clones there, day'],
        'other': ['on by address broken anywhere, puts other there, on'],
        'other clone new file': ['install broken anywhere, puts mine there, day'],
        'its clone with own': ['on, other by address broken anywhere, clones there, day', 'on, new version, comes broken anywhere, commits there, day', 'on, other by address broken anywhere, commits there, day']}),
    'broken-twice': begun({
        'other with own': ['install broken at 25, day broken anywhere, day', 'install broken at 35, day broken anywhere, day'],
        'other clone new file': ['install broken at 25, day broken anywhere, day'],
        'old': ['on, other by address broken anywhere, install', 'on, other by address broken anywhere, on', 'on, new version, comes broken anywhere, other by address'],   # whichever way the person goes afterwards
        'old, claude through a link': ['on, new version, comes broken anywhere, day'],
        'other with own, claude through a link': ['install broken anywhere, day', 'install broken anywhere, off']}),
    'broken-again': begun({
        'nothing': ['install broken anywhere, install other'],
        'old': ['install broken anywhere, install', 'install other broken anywhere, on', 'on, other by address broken anywhere, other by address'],
        'unknown': ['on by address broken anywhere, other by address'],
        'old with own': ['on, other by address broken anywhere, on by address'],
        'other with own': ['install broken anywhere, install', 'on, on by address broken anywhere, new version, day, wait'],
        'old, claude other with own': ['on, install broken anywhere, other by address'],
        'other clone new file': ['install broken anywhere, install'],
        'other clone': ['install broken anywhere, install other'],
        'its clone with own': ['on, other by address broken anywhere, on by address'],
        'old, second old': ['on by all broken anywhere, on by all']}),
    'broken-off': begun({
        'old': ['on, off broken anywhere, off', 'on, new version, comes broken anywhere, off', 'on, new version, comes broken anywhere, uninstall'],
        'old with own': ['on by address broken anywhere, off'],
        'other with own': ['on by address broken anywhere, off', 'on by address broken at 8, off broken anywhere, install', 'on by address broken at 8, off broken anywhere, day'],
        'old, claude other with own': ['on, install broken anywhere, off'],
        'other clone new file': ['install broken anywhere, off', 'install broken anywhere, uninstall'],
        'its clone with own': ['on, new version, comes broken anywhere, off'],
        'link to other': ['install broken anywhere, off'],
        'codex other with own': ['install codex broken anywhere, off'],
        'old, second old': ['on by all, off all broken anywhere, off all', 'on by all, uninstall broken anywhere, uninstall']}),
}
for name in list(BROKEN):   # too many for ten minutes at once
    git = [c for c in BROKEN[name] if 'clone' in c]
    if git:
        BROKEN[name], BROKEN[name + '-git'] = [c for c in BROKEN[name] if c not in git], git


MOVED = begun({   # what is moved away into the folder for temporary files, and the note about it
    'old': ['on, edits, new version, comes, new version, comes', 'on, edits, new version, comes, edits, new version, comes', 'on, edits, new version, comes, install', 'on, edits, new version, comes, off, on', 'on, edits, new version, comes, copies to claude, new version, comes',
            'on, edits, new version, comes, temp cleared, day', 'on, edits, new version, comes, temp cleared, edits, new version, comes', 'on, edits, new version, comes, other by address', 'on, edits, new version, comes, uninstall',
            'on, adds next, new version, comes, new version, comes', 'on, adds folder next, new version, comes', 'on, adds extra, brings folder, comes', 'adds folder next, new version, days pass, on', 'adds extra, brings folder, days pass, install',
            'temp on another disk, on, edits, new version, comes', 'temp on another disk, on, edits, other by address',
            'on, edits, temp refuses, new version, comes, temp is back, day', 'on, edits, temp refuses, install, temp is back, again', 'on, temp refuses, new version, comes'],
    'old edited with own': ['on by address', 'on', 'install', 'temp on another disk, install'],
    'far behind edited with own': ['on by address', 'install', 'temp on another disk, on by address', 'temp refuses, on by address, temp is back, again'],
    'other with own': ['install, take that back, day', 'install, take that back, install', 'install, install other, install', 'temp on another disk, install, take that back, day', 'temp refuses, install, temp is back, again', 'install, temp cleared, day', 'install, new version, comes'],
    'old, claude other with own': ['on, install, take that back, day', 'temp on another disk, on, install', 'on, temp refuses, install, temp is back, again'],
    'unknown': ['install, take that back, day', 'temp on another disk, on by address'],
    'codex old with own': ['install codex', 'temp on another disk, install codex', 'temp refuses, install codex, temp is back, again'],
    'codex other with own': ['install codex', 'temp on another disk, install codex'],
    'other clone new file': ['install, take that back, day', 'temp on another disk, install, take that back, day', 'temp refuses, install, temp is back, again'],
    'other clone commit pushed': ['install, take that back, day', 'temp on another disk, install'],
    'other clone ignored file': ['install', 'temp on another disk, install'],
    'fork': ['on by address', 'install, take that back, day', 'temp on another disk, on by address', 'temp refuses, on by address, temp is back, again'],
    'fork that knows ours': ['on by address'],
    'old, claude fork': ['on, install']})
FAR = begun({   # and that broken off: file by file, whole, by copying and deleting
    'old': ['on, edits, new version, comes broken anywhere, day', 'temp on another disk, on, edits, new version, comes broken anywhere, day', 'on, adds folder next, new version, comes broken anywhere, day', 'on, edits, new version, comes broken anywhere, edits, day', 'on, edits, new version, comes broken anywhere, off'],
    'other with own': ['temp on another disk, install broken anywhere, day', 'temp on another disk, install broken anywhere, off', 'temp on another disk, install broken anywhere, puts mine there, day'],
    'far behind edited with own': ['on by address broken anywhere, day', 'temp on another disk, on by address broken anywhere, install other'],
    'codex other with own': ['temp on another disk, install codex broken anywhere, day'],
    'other clone new file': ['temp on another disk, install broken anywhere, day'],
    'fork': ['on by address broken anywhere, day', 'temp on another disk, on by address broken anywhere, day']})
BROKEN['moved'] = MOVED
FAULTS = 'other disk full', 'copies differ'
BROKEN['far'] = begun({} if WINDOWS else {   # the copying to another disk goes wrong
    'old': [f'temp on another disk, on, edits, new version, {x}, comes, temp is back, day' for x in FAULTS] + [f'temp on another disk, on, edits, {x}, other by address, temp is back, again' for x in FAULTS],
    'other with own': [f'temp on another disk, {x}, install, temp is back, again' for x in FAULTS], 'far behind edited with own': [f'temp on another disk, {x}, on by address, temp is back, again' for x in FAULTS],
    'old, claude other with own': [f'temp on another disk, on, {x}, install, temp is back, day' for x in FAULTS], 'codex other with own': [f'temp on another disk, {x}, install codex, temp is back, again' for x in FAULTS],
    'other clone new file': [f'temp on another disk, {x}, install, temp is back, day' for x in FAULTS], 'fork': [f'temp on another disk, {x}, on by address, temp is back, again' for x in FAULTS]})
BROKEN['broken-far'] = begun({} if WINDOWS else {
    'old': [f'temp on another disk, on, edits, new version, {x}, comes broken anywhere, temp is back, day' for x in FAULTS],
    'other with own': [f'temp on another disk, {x}, install broken anywhere, temp is back, day' for x in FAULTS] + [f'temp on another disk, install broken anywhere, {x}, day, temp is back, day' for x in FAULTS],
    'other clone new file': [f'temp on another disk, install broken anywhere, {x}, day, temp is back, day' for x in FAULTS]})
BROKEN['broken-moved'], BROKEN['broken-moved-git'] = [c for c in FAR if 'clone' not in c and 'fork' not in c], [c for c in FAR if 'clone' in c or 'fork' in c]


SILENT = begun({   # each question of that start in turn gets no answer
    # the first turning on
    'nothing': ['install silent anywhere, again'],
    'old': ['on by address silent anywhere, again', 'install silent anywhere, again', 'changes tool, days pass, on by address silent anywhere, again',
            # an update, by the daily run
            'on, new version, day silent anywhere, wait', 'on, new version, comes silent anywhere', 'on, edits, new version, comes silent anywhere', 'on, copies to claude, new version, comes silent anywhere',
            'on, unfit version, comes silent anywhere', 'on, day silent anywhere',
            'changes tool, changes tool, days pass, on by address, moves, comes, puts former in claude, day silent anywhere',   # what a new folder has: its version is older than the move
            # moved, renamed, gone
            'on, moves, comes silent anywhere', 'on, moves and changes, comes silent anywhere', 'on, moves near another, comes silent anywhere', 'on, repository renamed, new version, comes silent anywhere', 'on, removes, comes silent anywhere',
            'on, repository deleted, comes silent anywhere', 'on, rewrites, comes silent anywhere',
            *[f'on, {what}, day silent anywhere, wait' for what in ('moves', 'moves and changes', 'moves near another', 'repository renamed, new version', 'removes', 'repository deleted', 'renamed and taken', 'made anew the same', 'replaced by another', 'rewrites', 'unfit version')],   # the day on which it is seen
            # another source, and none given
            'on, other by address silent anywhere, again', 'on silent anywhere, again', 'moves, days pass, on silent anywhere, again', 'rewrites, days pass, on silent anywhere, again'],
    'old edited with own': ['on by address silent anywhere, again', 'on silent anywhere, again', 'install silent anywhere, again'],
    'far behind with own': ['on by address silent anywhere, again'],
    'far behind edited with own': ['on by address silent anywhere, again', 'install silent anywhere, again'],
    'other with own': ['on by address silent anywhere, again', 'install silent anywhere, again', 'on silent anywhere, again'],
    'unknown': ['on by address silent anywhere, again', 'on silent anywhere, again'],
    'old, claude other with own': ['on silent anywhere, again', 'on, install silent anywhere, again'],
    'old, claude far behind edited with own': ['on, install claude silent anywhere, again'],
    'old, second old': ['on by all silent anywhere, on by all'],
    # clones
    'its clone': ['on silent anywhere, again'],
    'its clone with own': ['on, new version, day silent anywhere, wait', 'on, new version, comes silent anywhere', 'on, other by address silent anywhere, again', 'on, rewrites, comes silent anywhere'],
    'its clone, claude old': ['on, rewrites, day silent anywhere, wait', 'on, new version, comes silent anywhere'],
    'other clone': ['on by address silent anywhere, again', 'install silent anywhere, again', 'on silent anywhere, again'],
    'other clone commit pushed': ['on by address silent anywhere, again'],
    'fork': ['on silent anywhere, again', 'on by address silent anywhere, again']})
AGAIN = ['days pass, withdrawn, one day, published again, half a day', 'days pass, undone, one day, published again, half a day']   # a version that is an hour old, and yet was there two days ago
LOG = begun({   # the questions to the site's own log: since when has this version been there
    'old': ['on, new version, days pass, day silent anywhere, wait', 'on, new version, one day, day silent anywhere, wait', 'new version, one day, on by address silent anywhere, again, wait', 'new version, days pass, on by address silent anywhere, again, wait',
            *[f'on, new version, {x}, look silent anywhere, wait' for x in AGAIN], *[f'new version, {x}, on by address silent anywhere, again, wait' for x in AGAIN],
            'on, new version, day, moves, day silent anywhere, wait', 'on, new version, day, moves and changes, day silent anywhere, wait', 'on, new version, day, moves near another, day silent anywhere, wait', 'on, new version, days pass, moves, day silent anywhere, wait'],
    'its clone with own': ['on, new version, days pass, day silent anywhere, wait', *[f'on, new version, {x}, look silent anywhere, wait' for x in AGAIN], 'on, new version, day, moves, day silent anywhere, wait']})
for name, chains in (('log', LOG), ('log-refused', [c.replace(' silent ', ' refused ') for c in LOG]), ('log-cut-off', [c.replace(' silent ', ' cut off ') for c in LOG])):
    BROKEN[name] = chains
BROKEN['late'] = begun({   # a version that waits meets something else; and a clone whose update was broken off, and then something else
    'old': [f'on, edits, new version, day, {x}, day, wait' for x in ('moves', 'moves and changes', 'moves near another', 'withdrawn', 'undone', 'removes', 'repository renamed')],
    'its clone with own': [f'on, new version, day, {x}, day, wait' for x in ('moves', 'moves and changes', 'withdrawn', 'undone', 'removes', 'repository renamed')]})
BROKEN['broken-late'] = begun({
    'old': ['on, edits, new version, day, moves, wait broken anywhere, day', 'on, new version, days pass, day broken anywhere, day', 'on, edits, new version, comes broken anywhere, withdrawn, day', 'on, edits, new version, comes broken anywhere, moves, day']})
BROKEN['broken-late-git'] = begun({
    'its clone with own': [f'on, new version, comes broken anywhere, {x}' for x in ('on by address', 'install', 'other by address', 'off', 'day', 'withdrawn, day', 'moves, day', 'edits, day', 'adds file, on by address')],
    'its clone far behind edited with own': ['on broken anywhere, on by address'],
    'fork': ['on by address broken anywhere, off'], 'other clone new file': ['install broken anywhere, off', 'install broken anywhere, install other']})
BROKEN['turns'] = begun({   # a file of the skill becomes a folder, and a folder a file
    x: ['on, turns file into folder, comes, new version, comes', 'on, turns file into folder, comes, edits in folder, adds in folder, new version, comes', 'on, edits, turns file into folder, comes', 'on, turns file into folder, comes, edits in folder, turns file into folder, comes']
    for x in ('old', 'its clone', 'its clone with own')})
BROKEN['broken-turns'] = begun({'old': ['on, turns file into folder, comes broken anywhere, day', 'on, turns file into folder, comes, adds in folder, new version, comes broken anywhere, day', 'on, turns file into folder, comes broken anywhere, edits in folder, day']})
BROKEN['broken-turns-git'] = begun({'its clone with own': [f'git stops halfway, on, turns file into folder, comes broken anywhere, {x}' for x in ('day', 'edits in folder, day', 'adds in folder, day', 'off', 'on by address', 'edits in folder, other by address', 'edits in folder, off', 'new version, comes')]
    + ['git stops halfway, on, turns file into folder, comes, adds in folder, new version, comes broken anywhere, day']})
PUT_BACK = [f'on, {x}' for x in (   # something else works on the folder: an older version comes back
    'old put back, day', 'old put back, on', 'old put back, on by address', 'old put back, install', 'old put back, off', 'old put back, uninstall', 'old put back, other by address, take that back', 'old put back, off, on',
    'edits, old put back, day', 'adds file, old put back, day', 'old put back, edits, day', 'old put back, deletes folder, day', 'old put back, puts other there, day',
    'new version, comes, old put back, day', 'new version, comes, edits, old put back, day', 'new version, comes, old put back, day, old put back, day', 'new version, comes, old put back, old put back, day', 'changes tool, comes, old put back, day',
    'new version, old put back, day, wait', 'new version, day, old put back, day, wait', 'new version, day, old put back, wait', 'new version, day, edits, old put back, wait', 'new version, comes, withdrawn, comes, old put back, day',
    'old put back, removes, day', 'old put back, moves, day', 'old put back, moves and changes, comes', 'old put back, rewrites, comes', 'old put back, repository renamed, day', 'old put back, repository deleted, day', 'old put back, unfit version, day',
    'old put back, no network, day, network, day', 'old put back, files do not come, day, files come, day', 'old put back, in use, day, set free, day', 'turns file into folder, comes, old put back, day', 'turns file into folder, comes, new version, comes, old put back, day')]
AHEAD = [f'on, new version, day, newest from elsewhere, {x}' for x in (   # or the one that waits is there before its time
    'day, wait', 'wait', 'edits, day, wait', 'on, wait', 'on by address, wait', 'install, wait', 'off', 'off, on, day, wait', 'uninstall', 'other by address, take that back', 'again, wait', 'adds file, day, wait', 'puts other there, day, wait',
    'new version, day, wait', 'day, new version, day, wait', 'new version, newest from elsewhere, day, wait', 'withdrawn, day, wait', 'undone, day, wait', 'withdrawn, day, published again, day, wait', 'removes, day, wait', 'moves, day, wait', 'moves and changes, day, wait',
    'rewrites, day, wait', 'repository renamed, day, wait', 'repository deleted, day, wait', 'unfit version, day, wait', 'day, old put back, day, wait', 'old put back, day, wait', 'no network, day, network, day, wait', 'in use, wait, set free, day')] + [
    'on, new version, newest from elsewhere, day, wait', 'on, edits, new version, day, newest from elsewhere, day, wait', 'on, changes tool, day, newest from elsewhere, day, wait', 'on, turns file into folder, day, newest from elsewhere, day, wait',
    'on, days pass, new version, new version, newest from elsewhere, day, wait', 'on, new version, one day, newest from elsewhere, day, wait']
BROKEN['elsewhere'] = begun({x: PUT_BACK + AHEAD for x in ('old', 'old with own', 'old, claude old')} | {'old, claude link to shared': PUT_BACK[:10] + AHEAD[:10], 'old by gh': PUT_BACK[:10] + AHEAD[:10], 'old, second old': ['on by all, old put back, day', 'on by all, new version, new second, day, newest from elsewhere, day, wait']})
BROKEN['elsewhere-git'] = begun({x: PUT_BACK + AHEAD + ['on, old put back, no git, day, git is back, day', 'on, new version, day, newest from elsewhere, no git, day, git is back, wait'] for x in ('its clone', 'its clone with own')}
    | {x: PUT_BACK[:10] + AHEAD[:10] for x in ('its clone, claude old', 'link to its clone', 'its worktree')})
BROKEN['broken-elsewhere'] = begun({'old with own': ['on, old put back, day broken anywhere, day', 'on, edits, old put back, day broken anywhere, old put back, day', 'on, new version, comes broken anywhere, old put back, day', 'on, new version, day, newest from elsewhere, wait broken anywhere, day']})
BROKEN['broken-elsewhere-git'] = begun({'its clone with own': ['on, old put back, day broken anywhere, day', 'on, new version, comes broken anywhere, old put back, day', 'on, new version, day, newest from elsewhere, wait broken anywhere, day']})
BROKEN['switched'] = begun({x: [f'on, {y}' for y in (   # the skill is switched off by another name for its SKILL.md, and on again
    'switches off, day', 'switches off, day, switches on, day', 'switches off, switches on, day', 'switches off, on', 'switches off, on by address', 'switches off, install', 'switches off, off, switches on, on', 'switches off, uninstall',
    'switches off, day, off', 'switches off, other by address', 'switches off, new version, comes, switches on, day', 'switches off, new version, comes, new version, comes, switches on, day', 'new version, day, switches off, wait, switches on, day',
    'switches off, new version, comes, switches on, on', 'switches off, new version, comes, switches on, install', 'edits, switches off, new version, comes, switches on, day', 'switches off, edits, day, switches on, day', 'switches off, adds file, day, switches on, day',
    'switches off, removes, comes, switches on, day', 'switches off, moves, comes, switches on, day', 'switches off, no network, day, network, switches on, day', 'switches off, day, old put back, day', 'new version, comes, switches off, day, switches on, old put back, day')]
    for x in ('old', 'old with own', 'old by gh', 'old, claude old', 'its clone', 'its clone with own')})
OFF_AND_ON = ['on, new version, comes broken anywhere, switches off, day, switches on, day', 'on, switches off, new version, comes broken anywhere, switches on, day']
BROKEN['broken-switched'], BROKEN['broken-switched-git'] = begun({'old with own': OFF_AND_ON}), begun({'its clone with own': OFF_AND_ON})
SILENT += begun({'old': ['on, old put back, day silent anywhere, day', 'on, edits, old put back, day silent anywhere, day', 'on, new version, day, newest from elsewhere, edits, day silent anywhere, wait', 'on, new version, day, newest from elsewhere, withdrawn, day silent anywhere, wait'],
    'old edited with own': ['install, old put back, on silent anywhere, day', 'install, edits, old put back, day silent anywhere, day'],   # a version that is not known from before
    'old by gh': ['on silent anywhere, again'], 'its clone with own': ['on, old put back, day silent anywhere, day', 'on, new version, day, newest from elsewhere, day silent anywhere, wait']})
for name, chains in (('silent', SILENT), ('refused', [c.replace(' silent ', ' refused ') for c in SILENT]), ('cut-off', [c.replace(' silent ', ' cut off ') for c in SILENT])):
    BROKEN[name], BROKEN[name + '-git'] = [c for c in chains if 'clone' not in c and 'fork' not in c], [c for c in chains if 'clone' in c or 'fork' in c]


CHAINS = {   # of all that groups() makes, the fewest that reach every line of the sh script that any of them reaches, and every end; "steps: lies | lies"
    'lies': '''
        on, new version, comes: old, claude through a link | its clone with own, claude through a link
        install: old, claude through a link | other with own, claude through a link | other clone new file, claude through a link | nothing, claude through a link
        install claude: old, claude through a link | other with own, claude through a link | other clone new file, claude through a link
        install, install other, install: other with own, claude through a link
        on, other by address, take that back: old, claude through a link | its clone with own, claude through a link
        on, off: old, claude through a link
        on, copies to claude, new version, comes: old
        on: nothing | unknown | empty | notes | file | link to other | link to nothing | link into checkout | link to other clone | own repository | its clone far behind edited with own | fork
        on by all: nothing | old | old with own | other | other with own | unknown | empty | notes | file | link to old | link to other | link to nothing | link into checkout | link to other clone | other clone | other worktree | own repository | its clone | its clone far behind edited with own | its worktree | fork
        install claude: nothing | other | unknown | notes | file | link to other | link to nothing | link into checkout | link into other checkout | link to other clone | other clone | other worktree | fork
        install codex: codex nothing | codex newest | codex old | codex old with own | codex old edited with own | codex far behind | old, codex far behind edited | codex far behind edited | codex far behind with own | old, codex far behind edited with own | codex far behind edited with own | codex other | codex other with own | codex unknown | codex empty | codex notes | codex file | codex link to old | codex link to other | old, codex link to nothing | codex link to nothing | old, codex link into checkout | codex link into checkout | codex link to other clone | codex other clone | old, codex other clone new file | codex other clone new file | old, codex other clone file in the way | codex other clone file in the way | old, codex other clone file for a folder | codex other clone file for a folder | old, codex other clone ignored file | codex other clone ignored file | codex other clone commit pushed | codex other clone stash | old, codex other clone tag only | codex other clone tag only | codex other clone merging | codex other clone lock | codex other clone with worktree | codex own repository | codex own repository nothing committed | codex its clone | codex its clone newest | codex its clone with own | codex its clone far behind with own | codex its clone far behind edited with own | codex its worktree | codex fork | codex fork that knows ours | codex link to its clone
        other by address: nothing | old | old with own | unknown | empty | notes | file | link to old | link to other | link to nothing | link to other clone | other clone commit pushed | own repository | own repository nothing committed | its clone with own | fork | link to its clone
        install, off: claude newest | claude old edited with own | claude far behind edited with own | claude other with own | claude unknown | claude file | claude other clone file in the way | claude other clone commit pushed | claude other clone tag only | claude its clone | claude its worktree | claude fork that knows ours | claude link to its clone
        on, new version, comes: old, claude old | old, claude other | old, claude empty | old, claude notes | old, claude file | old, claude link to old | old, claude link to other | old, claude link to nothing | old, claude link into checkout | old, claude link into other checkout | old, claude link to other clone | old, claude other clone | old, claude other clone stash | old, claude other clone merging | old, claude other clone lock | old, claude own repository | old, claude own repository nothing committed | old, claude its clone | old, claude its clone far behind edited with own | old, claude its worktree | old, claude fork
        install all: old, codex old | old, codex old with own | old, codex old edited with own | old, codex far behind edited with own | old, codex other | old, codex other with own | old, codex unknown | old, codex empty | old, codex notes | old, codex file | old, codex link to old | old, codex link to other | old, codex link to nothing | old, codex link to other clone | old, codex other clone | old, codex other clone new file | old, codex other clone file in the way | old, codex other clone file for a folder | old, codex other clone ignored file | old, codex other clone commit pushed | old, codex other clone stash | old, codex other clone tag only | old, codex other clone merging | old, codex other clone lock | old, codex other clone with worktree | old, codex own repository | old, codex own repository nothing committed | old, codex its clone | old, codex its clone newest | old, codex its clone with own | old, codex its clone far behind with own | old, codex its clone far behind edited with own | old, codex its worktree | old, codex fork | old, codex link to its clone
        install other, install, install other: old | old with own | other | other with own | unknown | empty | notes | file | link to old | link to other | link to other clone | other clone new file | other clone file in the way | other clone file for a folder | other clone ignored file | other clone edited | other clone commit pushed | other clone stash | other clone tag only | other clone merging | other clone lock | other clone with worktree | own repository | own repository nothing committed | its clone with own | its clone far behind edited with own | fork | link to its clone
        install, again: old with own | far behind edited with own | other | other with own | unknown | notes | file | link to old | link to other | link to other clone | other clone | other clone new file | other clone file in the way | other clone file for a folder | other clone commit pushed | other clone stash | other clone tag only | other clone merging | other clone lock | other clone with worktree | own repository | own repository nothing committed | its clone far behind edited with own | fork | link to its clone
        on, other by address: old, claude old with own | old, claude old edited with own | old, claude far behind edited | old, claude other with own | old, claude unknown | old, claude empty | old, claude notes | old, claude file | old, claude link to old | old, claude link to other | old, claude link into checkout | old, claude link into other checkout | old, claude link to other clone | old, claude other clone | old, claude other clone commit pushed | old, claude own repository | old, claude own repository nothing committed | old, claude its clone with own | old, claude link to its clone
        on by address, again: old edited with own | far behind edited with own | other | other with own | unknown | link to other | link to nothing | link into checkout | link to other clone | other clone | other clone new file | other clone file in the way | other clone file for a folder | other clone commit pushed | other clone stash | other clone tag only | other clone merging | other clone lock | other clone with worktree | fork
        on by address: old, claude old edited with own | old, claude other | old, claude other with own | old, claude notes | old, claude file | old, claude link to old | old, claude link to other | old, claude link to other clone | old, claude other clone new file | old, claude other clone file in the way | old, claude other clone file for a folder | old, claude other clone commit pushed | old, claude other clone tag only | old, claude other clone with worktree | old, claude its clone newest | old, claude fork
        on, install: old, claude old edited with own | old, claude far behind edited with own | old, claude other | old, claude other with own | old, claude unknown | old, claude link to old | old, claude link to other | old, claude link to nothing | old, claude link into checkout | old, claude link into other checkout | old, claude link to other clone | old, claude other clone | old, claude other clone new file | old, claude other clone file in the way | old, claude other clone file for a folder | old, claude other clone commit pushed | old, claude other clone tag only | old, claude its worktree | old, claude fork
        install claude, day: claude far behind edited with own | claude other | claude other with own | claude unknown | claude notes | claude file | claude link to other | claude link to other clone | claude other clone | claude other clone new file | claude other clone file in the way | claude other clone file for a folder | claude other clone commit pushed | claude other clone stash | claude other clone tag only | claude other clone merging | claude other clone lock | claude other clone with worktree | claude own repository | claude own repository nothing committed | claude its clone far behind edited with own | claude fork | claude link to its clone
        on, install claude: old, claude far behind edited with own | old, claude notes | old, claude file | old, claude link to other | old, claude link into checkout | old, claude link into other checkout | old, claude link to other clone | old, claude other clone file in the way | old, claude other clone file for a folder | old, claude other clone stash | old, claude other clone tag only | old, claude other clone merging | old, claude other clone lock | old, claude other clone with worktree | old, claude own repository | old, claude own repository nothing committed | old, claude its clone far behind edited with own''',
    'sources': '''
        install other claude, install claude: link to other | old, claude old | link to other clone
        on by address, other by address, new version, comes, new other version, comes: old | its clone with own | old, claude old | old, claude link to shared
        install, install other, install: old | its clone with own | old, claude link to shared
        on, other by address, take that back: old with own | its clone with own | link to old
        on, install other, take that back: old with own | its clone with own | link to old | old, claude other with own | old, claude unknown | old, claude link to shared
        on by address, new other version, other by address, day: old with own | its clone with own | link to old | old, claude unknown | old, claude link to shared
        on by address, install other claude, on by address: old with own
        on by address, files do not come, other by address, day, files come, day: old, claude link to shared | its clone, claude old | old, claude other clone''',
    'person': '''
        disk full, on by address, puts mine there, disk has room, day: other with own | other clone new file
        disk full, on by address, clones there, disk has room, day: other with own
        disk full, on by address, adds there, disk has room, day: other with own
        on, new version, day, puts mine there, wait: old
        on, new version, day, clones there, wait: old
        on, new version, day, install, puts unknown in claude, wait: old, claude other with own
        on, off, puts mine there, on: old
        on, removes, day, puts mine there, puts back, day: old
        on, moves and changes, day, puts mine there, wait: old
        on, links parts, new version, comes: old | its clone
        on, links parts, other by address: old
        on, links parts, again: old
        links parts, install: old
        on, adds next by case, new version, comes: old
        on, adds file, new version, comes: old | its clone | link to old | old, claude link to shared
        on, deletes folder, day, new version, comes: old
        on, deletes folder, month: old
        on, deletes folder, again: old | old, claude old | its clone | old, claude link to shared
        on, puts other there, new version, comes: old | old, claude link to shared
        on, puts other there, again: old | old, claude old | its clone | old, claude link to shared
        on, puts other there, off: old | old, claude link to shared
        on, puts unknown in claude, install shared: old | its clone | link to its clone | link to old
        on, puts other there, on by address: old, claude old | old, claude link to shared
        on, puts other there, install: old, claude old | old, claude link to shared
        on, puts unknown in claude, new version, comes: its clone | link to old
        on, puts unknown in claude, install: its clone | link to its clone | link to old
        on, copies to claude, new version, comes: its clone | link to its clone
        on, copies to claude, puts other there, day: its clone''',
    'author': '''
        on, renames by case, comes, new version, comes: old | its clone
        on, moves and changes, day, comes: old
        on, repository deleted, comes: old | its clone | old, claude old with own | link to its clone
        on, repository deleted, on by address: old | its clone | old, claude old with own | link to its clone
        on, repository deleted, install: old | its clone | old, claude old with own | link to its clone
        on, made anew the same, on: old | its clone | old, claude old with own | link to its clone
        on, made anew the same, on by address: old | old, claude old with own | link to its clone
        on, renamed and taken, on by address: old | its clone | old, claude old with own | link to its clone
        on, new version, new version, comes: old | its clone | old, claude old with own | link to its clone
        on, rewrites, comes: old | its clone | old, claude old with own | link to its clone
        on, new version, day, moves, wait: old
        on, removes, on by address: old | its clone | old, claude old with own | link to its clone
        on, removes, install: old | its clone | old, claude old with own | link to its clone
        on, removes, off: old | its clone | link to its clone
        on, new version, day, install: old | its clone | old, claude old with own | link to its clone
        on, new version, day, again: old | old, claude old with own
        moves, on: old | its clone | old, claude old with own | link to its clone
        moves, on by address: old
        repository deleted, on: old | its clone | old, claude old with own | link to its clone
        repository renamed, on: old
        made anew the same, on by address: old | its clone | old, claude old with own | link to its clone
        replaced by another, days pass, on: old | its clone | old, claude old with own | link to its clone
        on, removes, comes, puts back, comes: its clone | old, claude old with own | link to its clone
        on, repository renamed, again: old, claude old with own''',
    'several': '''
        on by all, again: old, second old | old, claude other with own, second old | its clone, second unknown | old, second other | old, claude old, second notes
        on by all, new version, new second, comes: old, second old | old, claude other with own, second old | its clone, second unknown | old, second other | old, claude old, second notes
        on by all, uninstall: old, second old
        on by all, off, new version, new second, comes: old, second old | old, claude other with own, second old | its clone, second unknown | old, second other | old, claude old, second notes
        on, second on, off all, on by all: old, second old | old, claude other with own, second old | its clone, second unknown | old, second other | old, claude old, second notes
        on, uninstall, on: old, second old | old, claude other with own, second old | its clone, second unknown | old, second other | old, claude old, second notes
        on, on by all, off all: old, second old | old, claude other with own, second old
        on by all, other by address, off all: old, second old | old, claude other with own, second old | old, second other | old, claude old, second notes
        on by all, new version, day, uninstall: old, second old | old, claude other with own, second old
        off: old, second old | its clone, second unknown | old, second other | old, claude old, second notes
        off all: old, second old | its clone, second unknown | old, second other | old, claude old, second notes
        uninstall: old, second old | its clone, second unknown | old, second other | old, claude old, second notes''',
    'hindered': '''
        disk full, on by address, disk has room, day: other with own | other clone new file | link to other | codex other with own | far behind edited with own
        disk full, on by address, off: other with own | other clone new file
        disk full, install, disk has room, day: old | old, claude other with own | other with own | other clone new file | its clone | link to other | old, claude link to other
        on, disk full, install, disk has room, day: old | old, claude other with own | other with own | other clone new file | its clone | old, claude link to other
        on, disk full, new version, comes, disk has room, day: old | old, claude other with own | link to other | old, claude link to other
        on, disk full, other by address, disk has room, day: old | old, claude other with own | its clone | link to other | old, claude link to other
        no scheduler, install, scheduler is back, day: old | old, claude other with own | other with own | other clone new file | its clone | link to other | old, claude link to other
        on, no scheduler, install, scheduler is back, day: link to other
        on, no scheduler, new version, comes, scheduler is back, day: old, claude link to other
        disk full, install codex, disk has room, day: codex other with own | codex other clone new file
        in use, install codex, set free, day: codex other clone new file
        other by address: old by gh | old, claude old by gh | old, claude old with linked part
        install: old with linked part
        on, new version, comes: old with linked part | old, claude old with linked part
        unfit version, days pass, install: old | its clone
        on, unfit version, comes, again: old | its clone
        no network, install, network, day: old | old, claude other with own | other with own | its clone | other clone new file | old, claude other clone new file
        no network, on by address, network, day: old | old, claude other with own | other with own | its clone | old, claude other clone new file
        on, no network, install, network, day: old | old, claude other with own | other with own | its clone | other clone new file | old, claude other clone new file
        on, no network, new version, comes, network, day: old | old, claude other with own | other with own | its clone | other clone new file | old, claude other clone new file
        on, no network, other by address, network, day: old | old, claude other with own | other with own | its clone | other clone new file | old, claude other clone new file
        files do not come, on by address, files come, day: old
        on, files do not come, new version, comes, files come, day: old | old, claude other with own | its clone | old, claude other clone new file
        on, no git, uninstall: old | old, claude other with own | other with own | its clone | other clone new file | old, claude other clone new file
        on, in use, new version, comes, set free, day: old, claude other with own | its clone | other clone new file | old, claude other clone new file
        no git, install, git is back, day: its clone | other clone new file
        no git, on by address, git is back, day: its clone | other clone new file | old, claude other clone new file
        on, no git, new version, comes, git is back, day: its clone | other clone new file | old, claude other clone new file
        on, no git, other by address, git is back, day: its clone | other clone new file | old, claude other clone new file
        in use, install, set free, day: its clone | other clone new file | old, claude other clone new file
        in use, on by address, set free, day: its clone | other clone new file | old, claude other clone new file
        on, in use, install, set free, day: its clone | other clone new file | old, claude other clone new file
        on, in use, other by address, set free, day: its clone | old, claude other clone new file
        on, no git, install, git is back, day: other clone new file | old, claude other clone new file
        on, in use, off, set free: other clone new file
        in use, install claude, set free, install: old edited with own, claude other clone lock
        on by address, install: far behind edited, claude its clone with own
        on broken at 20, puts other there, days pass, install claude: old, claude nothing''',
}


def listed():
    """The chains that are run when nothing else is asked for, by the parts"""
    parts = {}
    for name, text in CHAINS.items():
        rows = [row.strip().split(': ') for row in text.strip().splitlines()]
        parts[name] = [f'{lies}: {steps}' for steps, kinds in rows for lies in kinds.split(' | ') if not (test.WINDOWS and ('disk full' in steps or 'links parts' in steps))]   # only the stand-in of `cp` can be full; a link to a file needs an administrator there
    lies = parts.pop('lies')   # too many for ten minutes at once
    return {'lies': [c for c in lies if 'clone' not in c and 'repository' not in c and 'worktree' not in c and 'fork' not in c.partition(': ')[0]],
            'lies-git': [c for c in lies if 'clone' in c or 'repository' in c or 'worktree' in c or 'fork' in c.partition(': ')[0]], **parts, **BROKEN}
