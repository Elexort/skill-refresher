#!/bin/sh
# skill-refresher: keeps the skills of AI agents up to date in the folders of all their programs, in the background.
# What it does to the computer, only when a command has asked for it: it copies itself into ~/.skill-refresher, makes its name known to the terminal (a link
# in ~/.local/bin and, if need be, marked lines in the shell's file) and gives the system a task for each skill, at login and at noon. It needs no root. It
# asks GitHub, GitLab, Codeberg and skills.sh and puts files of skills, checked by their hashes, into folders of skills; it never starts them. What gives way
# there is moved to /var/tmp, with a note. "skill-refresher uninstall" takes all of it back but the skills. More: SECURITY.md.
# macOS and Linux. Windows has its twin, skill-refresher.ps1: change both together. How it works: ARCHITECTURE.md.
# VERSION stays within the first nine lines: copies that are installed look for it there.
VERSION=0.8.1
{ # Read whole before anything runs: half a download does nothing, and the file may be replaced while it runs.
NAME=skill-refresher
OWNER=Elexort NUMBER=1513520631   # the repository the program renews itself from; the number outlives a renaming
WEB=https://
TASK=1                            # the form of the scheduler's task; another number has every task made anew
WAIT=2                            # days, if nobody says otherwise
SECOND_TRY=2                      # seconds until a question that got no answer is asked once more
SHELL_TIME=20                     # seconds that the person's shell has to say which proxy it names
PAUSES="60 600"                   # seconds before the second and the third attempt of a background run
AWAY=/var/tmp                     # where things of the person's go that stand in the way: kept over a restart, unlike /tmp and $TMPDIR
NOTE=WHERE_ARE_MY_OLD_FILES.txt   # says so in the skill's folder

# The programs, a line for each: its folder of skills, relative to the home folder, and its name as people know it. The same in both
# scripts. Of two folders of one program the first is taken if neither is there.
SHARED=.agents/skills   # Universal on the screen
# Not known to read the shared folder: to have a skill in the program it has to lie here.
OWN="
.adal/skills AdaL
.aider-desk/skills AiderDesk
.astrbot/data/skills AstrBot
.bob/skills IBM Bob
.claude/skills Claude Code
.codeartsdoer/skills CodeArts Agent
.codebuddy/skills CodeBuddy
.codemaker/skills Codemaker
.codewhale/skills Codewhale
.comate/skills Baidu Comate
.continue/skills Continue
.cuga/skills CUGA
.dsh/skills DeepSeek Harness
.easyclaw/skills EasyClaw
.gemini/config/skills Antigravity
.gitlab/duo/skills GitLab Duo
AppData/Local/hermes/skills Hermes Agent
.hermes/skills Hermes Agent
.iflow/skills iFlow CLI
.inferencesh/skills inference.sh
.jcode/skills jcode
.kode/skills Kode
.letta/skills Letta Code
.lingma/skills Lingma
.lmstudio/skills LM Studio
.moxby/skills Moxby
.neovate/skills Neovate
.omp/agent/skills Oh My Pi
.ona/skills Ona
.openclaude/skills OpenClaude
.openclaw-autoclaw/skills AutoClaw
.openclaw/skills OpenClaw
.purecode/skills PureCode AI
.qclaw/skills QClaw
.qoderwork/skills QoderWork
.snowflake/cortex/skills Cortex Code
.studio/skills WordPress Studio
.terramind/skills Terramind
.tinycloud/skills Tinycloud
.tirion/user/skills Tirion
.trae-cn/skills Trae CN
.trae/skills Trae
.verdent/skills Verdent
.workbuddy-ai/skills WorkBuddy AI
.workbuddy/skills WorkBuddy
"
# These read the shared folder as well, or are older places: a skill put here too would show up twice. "-": it has no folder of its own.
ALSO="
.augment/skills Augment
.autohand/skills Autohand Code CLI
.clawdbot/skills OpenClaw
.cline/skills Cline
.codeium/windsurf/skills Windsurf
.codestudio/skills Code Studio
.codex/skills Codex
.commandcode/skills Command Code
.config/agents/skills Amp
.config/amp/skills Amp
.config/crush/skills Crush
.config/devin/skills Devin for Terminal
.config/goose/skills Goose
.config/kimchi/harness/skills Kimchi
.config/opencode/skills OpenCode
.copilot/skills GitHub Copilot
.cursor/skills Cursor
.deepagents/agent/skills Deep Agents
.devin/skills Devin for Terminal
.factory/skills Droid
.firebender/skills Firebender
.forge/skills ForgeCode
.fx/skills fx
.gemini/antigravity-cli/skills Antigravity CLI
.gemini/antigravity/skills Antigravity
.gemini/skills Gemini CLI
.grok/skills Grok Build
.jazz/skills Jazz
.junie/skills Junie
.kilo/skills Kilo Code
.kilocode/skills Kilo Code
.kimi-code/skills Kimi Code CLI
.kimi/skills Kimi Code CLI
.kiro/skills Kiro CLI
.mcpjam/skills MCPJam
.minimax/skills MiniMax Code
.moltbot/skills OpenClaw
.mux/skills Mux
.opencode/skills OpenCode
.openhands/skills OpenHands
.pi/agent/skills Pi
.pochi/skills Pochi
.posit/assistant/skills Posit Assistant
.qoder-cn/skills Qoder CN
.qoder/skills Qoder
.qwen/skills Qwen Code
AppData/Roaming/reasonix/skills Reasonix
.reasonix/skills Reasonix
.roo/skills Roo Code
.rovo/skills Rovo Dev
.rovodev/skills Rovo Dev
.tabnine/agent/skills Tabnine CLI
.vibe/skills Mistral Vibe
.warp/skills Warp
.windsurf/skills Windsurf
.zcode/skills ZCode
.zencoder/skills Zencoder
forge/skills ForgeCode
- Dexto
- Loaf
- Sarvam Code
- Zed
- Zenflow
"
# A variable that puts the first part of the folder's path elsewhere.
MOVED="CLAUDE_CONFIG_DIR=.claude CODEX_HOME=.codex XDG_CONFIG_HOME=.config AUTOHAND_HOME=.autohand GROK_HOME=.grok HERMES_HOME=.hermes
OPENCLAW_STATE_DIR=.openclaw QWEN_HOME=.qwen REASONIX_HOME=.reasonix VIBE_HOME=.vibe"
OWN_AT=$(printf %s "$OWN" | sed '/^AppData/d; s/ .*//') ALSO_AT=$(printf %s "$ALSO" | sed '/^AppData/d; /^-/d; s/ .*//')   # the folders alone

export LC_ALL=C   # names are bytes here: whatever letters they have, they come through as they are
ROOT=$HOME/.$NAME
SELF=$ROOT/$NAME.sh
ITSELF=$ROOT/.program            # the program's own state; no skill has a name that begins with a dot
LINK=$HOME/.local/bin/$NAME
AGENTS=$HOME/Library/LaunchAgents
OS=$(uname -sn) HOST=${OS#* } OS=${OS%% *}   # the system, and the computer's name: another one may have this home folder, or a folder of skills, too
# This start, in a lock. In a container or a sandbox the processes have numbers of their own, often under the same name of the computer.
NUMBERS=$HOST$(readlink /proc/self/ns/pid 2>/dev/null) ME=$$@$NUMBERS
MONTH=2592000
# The person's own systemd is asked where it is, whatever this shell says: after su or in cron it says nothing, or names somebody else's.
RUNS=/run/user
[ ! -d "$RUNS/$(id -u)/systemd" ] || export XDG_RUNTIME_DIR="$RUNS/$(id -u)"
if command -v sha1sum >/dev/null; then SHA1=sha1sum; elif command -v openssl >/dev/null; then SHA1='openssl sha1 -r'; else SHA1=shasum; fi
# Several questions at once only from curl 7.75 on: an older one does not say which of them broke off, so with it they go one after another.
curl_is=$(curl --version 2>/dev/null)
case $curl_is in ''|'curl '[0-6].*|'curl 7.'[0-9].*|'curl 7.'[0-6][0-9].*|'curl 7.7'[0-4].*) TOGETHER= ;; *) TOGETHER='-Z --parallel-max' ;; esac
# The curl of macOS hangs over HTTP/2 when it asks for many files at once: on some machines every time.
case $curl_is in 'curl 8.6.'*|'curl 8.7.'*) TOGETHER="--http1.1 $TOGETHER" ;; esac
case $curl_is in *' libz'*) PACKED=--compressed ;; *) PACKED= ;; esac

# Whatever is told is written as whole paragraphs: only show breaks a line, and only on a screen, between words, where the window ends.
# note: a text that is still to be told, for a file or a variable. In a process whose words are told by another one (inner), say is the same.
note() { printf '%s\n' "$@"; }
echo() { printf '%s\n' "$*"; }   # that of some shells takes \n or \033 in a name for a break of the line or a colour
# What stands behind a | reads to the end. grep -q and head leave before it, and where SIGPIPE is ignored, as GitHub's runner does for all that it starts,
# whoever is still writing complains of a "Broken pipe" between our lines. So here are both, patient; tests/names.py looks for the others.
any_line() { grep -q "$@"; any_found=$?; cat > /dev/null; return $any_found; }   # as grep -q
first_line() { sed -n "1,${1:-1}p"; }   # as head -n: first_line [HOW_MANY]
# What is said stays on the screen for good, in the dialogue too, where the answered question goes first. What belongs to a question: notice and remark.
say() {
    if [ -n "$inner" ]; then note "$@"; return; fi
    [ -z "$asking" ] || { wipe; : > "$T/notices"; [ -z "$blank_first" ] || set -- "" "$@"; blank_first=; }
    note "$@" | show
}
say_all() { told=$(cat); [ -z "$told" ] || say "$told"; }   # what comes in, if there is anything
# show [counted]: what comes in, for a person; only say, ask and remark write by it. counted: it goes with the question. The rest of a row goes on
# under the beginning of its text
show() (
    trap '' HUP INT TERM   # these are moments, and after a Ctrl+C it is still to be said how it went
    if [ -n "$inner" ]; then exec cat; fi
    width=0; [ ! -t 1 ] || width=$(wide)
    if [ "$width" -le 20 ]; then [ -z "$1" ] || took 0 1; exec tr '\037' ' '; fi
    awk -v width=$((width - 1)) -v wide="$width" -v drawn="${1:+$DRAWN}" '{
        match($0, /^ *(-?[0-9]+\) )?/); hang = RLENGTH; if (hang < 0 || hang * 2 > width) hang = 0
        under = ""; while (length(under) < hang) under = under " "
        rest = $0; out = ""; at = 0
        while (match(rest, /^ *[^ ]+/)) {
            word = substr(rest, 1, RLENGTH); rest = substr(rest, RLENGTH + 1)
            gap = word; sub(/[^ ].*/, "", gap); word = substr(word, length(gap) + 1)
            # colours take no room, nor does what follows the first byte of a letter
            seen = word; gsub(/\033\[[0-9]*m/, "", seen); gsub(/[\200-\277]/, "", seen)
            if (at > hang && at + length(gap) + length(seen) > width) { gap = ""; at = hang; out = out "\n" under }
            out = out gap word; at += length(gap) + length(seen)
        }
        gsub(/\037/, " ", out); print out
        # how many lines of the screen that is, as took counts them
        gsub(/\033\[[0-9]*m/, "", out); gsub(/[\200-\377]/, "", out); n = split(out, piece, "\n"); if (n == 0) lines++
        for (i = 1; i <= n; i++) lines += 1 + int((length(piece[i]) - 1) / wide)
    }
    END { if (drawn != "") print wide, lines + 0 >> drawn }'
)
wide() { k=$({ stty size < /dev/tty; } 2>/dev/null | cut -d' ' -f2); echo "${k:-0}"; }   # the columns of the window, 0 if nobody knows
whole() { tr ' ' '\037'; }   # what must not be broken: a command to be copied, a path. Its blanks are marked until show
die() { calm; say "$NAME: $*" >&2; done_before >&2; exit 1; }
unchanged() { die "$1. Nothing was changed."; }   # unchanged WHY
terminal() { [ -t 1 ] && (: < /dev/tty) 2>/dev/null; }   # an agent's shell may well have /dev/tty, but not the first
how() {   # how [ARGUMENTS]: the command to be typed here. It is the one from the web while the program is not in its folder, or goes away when it ends
    if [ -d "$ITSELF/fresh" ] || [ ! -f "$SELF" ]; then c="curl -fsSL ${WEB}raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.sh | sh${*:+ -s --}"
    elif c=$(command -v "$NAME") && [ "$c" -ef "$SELF" ]; then c=$NAME
    else c="\"$SELF\""; fi
    echo "$c${*:+ $*}" | whole
}
how_again() { how "$@" ${want_days:+--safe-days $want_days}; }   # how_again enable|install …: a command to be given in place of this one, with the same wait
short() { case $1 in "$HOME"/*) echo "~${1#"$HOME"}" ;; *) echo "$1" ;; esac | whole; }   # a path as people write it
# What must not stop halfway: a Ctrl+C is passed over, and so is the end of the session. They may stand one in the other.
hold() { holds=$((${holds:-0} + 1)); trap '' HUP INT TERM; }
release() { holds=$((holds - 1)); [ $holds -gt 0 ] || trap 'exit 1' HUP INT TERM; }
date_of() {   # date_of SECONDS FORMAT
    if [ "$OS" = Darwin ]; then date $3 -r "$1" "$2"; else date $3 -d "@$1" "$2"; fi
}
seconds_of() {   # "Sun, 27 Dec 2026 08:09:20 GMT"; nothing for nothing, which GNU date takes for midnight
    [ -n "$1" ] || return 1
    if [ "$OS" = Darwin ]; then date -j -u -f '%a, %d %b %Y %H:%M:%S GMT' "$1" +%s; else date -u -d "$1" +%s; fi 2>/dev/null
}
# git's hash of a file; if it cannot be read, that of something else
blob() { { printf 'blob %s\0' "$(wc -c < "$1" | tr -d ' ')"; cat "$1"; } 2>/dev/null | $SHA1 | cut -c1-40; }
hashes() {   # "hash", or "hash|hash": a clone made on Windows has other line ends than the repository
    blob "$1"
    ! grep -q "$(printf '\r')" "$1" 2>/dev/null || { tr -d '\r' < "$1" > "$T/lf"; blob "$T/lf"; }
}
same() { hashes "$1" | any_line -xF "$2"; }
flat() { printf %s "$1" | tr / _; }   # flat NAME: for the name of a file that keeps what was asked about it
encode() {   # for an address; slashes stay
    case $1 in
        *[!A-Za-z0-9._/-]*) printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g; s/%2f/\//g' ;;
        *) printf %s "$1" ;;
    esac
}
decode() {   # an address as the browser gives it
    printf %b "$(printf %s "$1" | awk '{ while (match($0, /%[0-9A-Fa-f][0-9A-Fa-f]/)) {
        h = tolower(substr($0, RSTART + 1, 2)); d = "0123456789abcdef"; n = (index(d, substr(h, 1, 1)) - 1) * 16 + index(d, substr(h, 2)) - 1
        printf "%s\\0%o", substr($0, 1, RSTART - 1), n; $0 = substr($0, RSTART + 3) } printf "%s", $0 }')"
}

# json 'KEY KEY': for each object that has all these keys a line of their values, with tabs between; @ is the key
# that the object itself stands under. Works on JSON in one piece too. Whatever is escaped and is not a plain letter
# keeps its backslash, and a name with a backslash is refused later on.
json() {
    awk -v keys="$1" '
    function put(v) { if (key[d] != "") { val[d, key[d]] = v; has[d, key[d]] = 1; key[d] = "" } }
    function plain(v,  c) {
        if (v !~ /\\/) return v
        gsub(/\\\\/, "\001", v); gsub(/\\"/, "\"", v); gsub(/\\\//, "/", v)
        while (match(v, /\\u00[2-7][0-9A-Fa-f]/)) {
            c = tolower(substr(v, RSTART + 4, 2))
            v = substr(v, 1, RSTART - 1) \
                sprintf("%c", index("01234567", substr(c, 1, 1)) * 16 - 16 + index("0123456789abcdef", substr(c, 2)) - 1) \
                substr(v, RSTART + 6)
        }
        gsub(/\001/, "\\", v); return v
    }
    BEGIN { RS = "\""; n = split(keys, want, " ") }
    inside {
        text = text $0
        if (match($0, /\\+$/) && RLENGTH % 2) { text = text "\""; next }
        inside = 0; ended = 1; next
    }
    {
        s = $0; inside = 1
        if (ended && s ~ /^[ \t\r\n]*:/) { key[d] = text; sub(/:/, "", s) } else if (ended) put(text)
        ended = 0; text = ""
        while (match(s, /[][{},]|[-+.0-9A-Za-z]+/)) {
            t = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
            if (t == "{" || t == "[") { up = key[d]; d++; key[d] = ""; for (i = 1; i <= n; i++) delete has[d, want[i]]; val[d, "@"] = up; has[d, "@"] = 1 }
            else if (t == "}" || t == "]") {
                for (i = 1; i <= n && has[d, want[i]]; i++);
                if (t == "}" && i > n) for (i = 1; i <= n; i++) printf "%s%s", plain(val[d, want[i]]), (i < n ? "\t" : "\n")
                d--
            }
            else if (t == ",") key[d] = ""
            else put(t)
        }
    }'
}

# ---- State: "key value" lines in one file for each skill; the first line is the number of the format ----
# version, waiting: the version is the hash of the list of the skill's files; _at is a commit to take it from, the
# latest one known to have it. waiting_at is empty if the latest version is the installed one, and is left as it was if
# what is there now has no SKILL.md: the one of the two that is asked first is where the skill was last seen in its place.
# seen: since when the version that waits has been there without a break, in whole days before we first saw it, by the host's clock and log:
# this machine's clock may be wrong, and the date in a commit is set by its author. 0: it is to be installed at once. day: when we last
# asked, by this machine's clock; it only decides when to ask.
# main: the main branch when we last saw what is there. Another one may have had for long what is new to us.
# file: the version's files, now: those of the one that waits. former: the version before the installed one, or what a copy had when the skill was enabled.
# changed: the commits before and after the last update, for people.
# path: the folder of the version that is installed; there: that of the latest one. Empty: the root of the repository. They differ only while a skill
# that its author has moved and changed waits: until then unfinished copies are completed from the old folder.
# moved_from: "commit folder", where the installed version, or the one before it, lay until its author moved the skill.
# touched: the last commit that touched the folder there, by GitHub's feed; empty if it is not known.
# dir: a folder that is ours, "word with folder", one line for each. The words:
#   ok -        it is updated and has the version
#   new BASE    it is to be brought to the version. BASE is the version that it has, a hash that had knows; - if that was not found; ? if nobody has looked
#               yet; ?BASE the same, and that is the one it had before the state was lost: it counts if looking finds none
#   all BASE    the same, but edited files too are to be the author's: the person has said so
#   add -       there is nothing yet
#   yes HASH    it has another text, and a person has agreed that this skill comes over it, file by file. HASH: of its SKILL.md; with
#               another one nobody has agreed
#   in HASH     quite another skill, which gives way as a whole to this one; HASH as before, or "link" if only a link goes
#   out HASH    the same, but nothing comes in its place
# had: what the author is known to have had, "version hash file"; the version is - where it is not known. With ~ before it, it is of the source that the
# skill had before; with + it came after the installed one, but something later waits by now, or it was withdrawn. By it an edit of the person's is told from a
# change of the author's. Kept while a folder is not ok, or has a version with +; that of the former version always.
# edit: "version hash file", a text that lies somewhere and that the author never had, as the host said when this version was the installed one; with + before
# the version: nobody can tell while that one waits.
# other: a folder left alone, with the hash of its SKILL.md, or with why somebody develops the skill there: "link", "source", "unsure" (why_apart).
# wrong: why a folder has not got the version yet, "word folder<TAB>why". The word: again, if trying again may help, else self: only the person can put it
# right. Without a folder it holds for all of them.
LISTS="dir other file now had edit wrong"
# id: the repository's number at the host, by which one that was renamed is known again. renamed_from: its former names, as far as we have seen. days: how
# long a version waits. task: the form of the scheduler's task that this skill has. head: the latest commit when we last asked. refused: why the version that
# waits cannot be installed. gone: why there is none any more. missing: since when the skill is in no folder, in seconds of the host's clock; after a month
# its updates are disabled. error: why the host gave no answer. checked: when we last got one.
KEYS="host repo id renamed_from path there moved_from touched days task day main head version version_at waiting waiting_at seen refused former gone missing error changed checked"
# Is it a state as save writes it, from the first line to the last? The power may have gone while it was written. Whoever reads one without load looks for
# its last line too.
whole_state() { awk 'NR == 1 { form = $0 } { last = $0 } END { exit !(form == "2" && last == "end") }' "$1" 2>/dev/null; }
# restore FOLDER: a state that is not whole gives way to the one beside it. That one may be older, and what has been done since nobody knows any more: so it
# tells only where the skill comes from, where it is and what its author had before. Which version the folders have is asked anew, as if they had just been
# enabled: by the version of then they would be taken back to it. Only where that cannot be found, for the person has edited SKILL.md, the one of then is their
# base. If that state is not whole either, the skill counts as not enabled, and status says so
restore() {
    for f in state leaving; do
        [ -f "$1/$f" ] && ! whole_state "$1/$f" && whole_state "$1/state.before" || continue
        awk '
            $1 == "version" { v = $2 } $1 == "waiting" { w = $2 }
            /^(version|version_at|waiting|waiting_at|seen|refused|former|gone|error|changed|head|touched|day) / { print $1 " "; next }
            /^(edit|wrong) / { next }
            /^now / { sub(/^now [^ ]* /, ""); print "had +" w " " $0; next }   # it may have been installed since then
            /^file / { sub(/^file [^ ]* /, ""); print "had " v " " $0; print "had - " $0; next }
            /^dir (ok|new|all) / {
                base = $2 == "ok" ? v : $3; sub(/^[?]/, "", base); if (base !~ /^[+]?[0-9a-f]+$/) base = ""
                sub(/^dir [^ ]* [^ ]* /, ""); print "dir new ?" base " " $0; next
            }
            { print }' "$1/state.before" > "$1/state.new" 2>/dev/null
        ! whole_state "$1/state.new" || mv -f "$1/state.new" "$1/$f"
    done
}
# decided FILE: what a person has decided, of a state: where the skill comes from, how long a version waits, and which folders are ours
decided() { awk '/^(host|repo|path|days) / { print } /^dir / { sub(/^dir [^ ]* [^ ]* /, "dir "); print }' "$1" 2>/dev/null | sort; }
load() {   # load FOLDER [FILE]. 1: there is no state, or not a whole one
    S=$1
    for k in $KEYS; do eval "$k="; done
    for k in $LISTS; do : > "$T/$k"; done
    # Read once: another start may be putting a newer one in its place, or taking it away.
    kept_state=$T/kept; cat "$S/${2:-state}" > "$kept_state" 2>/dev/null && whole_state "$kept_state" || { [ ! -f "$S/${2:-state}" ] || need_room; return 1; }
    while IFS= read -r line; do
        k=${line%% *} v=${line#* }
        case " $KEYS " in *" $k "*) eval "$k=\$v" ;; esac
    done < "$kept_state"
    for k in $LISTS; do sed -n "s/^$k //p" "$kept_state" > "$T/$k"; done
    # Up to 0.8.1 the reasons stood in error, behind a mark: these two are not the host's.
    case $error in '!'*) echo "self $TAB${error#!}" ;; ' '*) echo "again $TAB${error# }" ;; *) false ;; esac >> "$T/wrong" && error=
    return 0
}
new_skill() { load /nowhere; skill=$1 created= gone_from= elsewhere= ref= branch= proof= away_to= fresh=; rm -f "$T/not_as"; }
# record_of FILE FOLDER: "word with", nothing if it has none
record_of() { D=$2 awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p == ENVIRON["D"] { print $1, $2; exit }' "$1"; }
put_down() {   # put_down FILE WORD WITH FOLDER: a folder has one record
    D=$4 awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p != ENVIRON["D"]' "$1" > "$T/part"; echo "$2 $3 $4" >> "$T/part"; mv "$T/part" "$1"
}
folders_of() { sed 's/^[^ ]* [^ ]* //' ${1+"$1"}; }   # folders_of [FILE of records]
# What is asked about a folder's word, each question with the words for which the answer is yes: does this very skill lie there, and is it updated?
# has a person agreed that what lies there gives way? is the skill still to come there? does what lies there give way as a whole?
HOLDS="ok new all" AGREED="yes in out" TO_COME="add in" GIVING="in out"
is() { case " $2 " in *" $1 "*) ;; *) return 1 ;; esac; }   # is WORD WORDS: one of them
those() { W=$1 awk 'index(" " ENVIRON["W"] " ", " " $1 " ")' "$2"; }   # those WORDS FILE: the records with one of them
unlooked() { case $with in '?'*) ;; *) return 1 ;; esac; }   # has nobody looked yet which version the folder of this record has?
# had the folder of this record, where the skill is still to be put, the version that it names? Then an update of it was given up when its SKILL.md had been
# moved away already. Else nothing of the skill has been there yet
half_updated() { [ "$was" = add ] && case $with in ''|*[!0-9a-f]*) false ;; esac; }
# is there a folder of which only the state of before tells the version? All that is known is still needed then
some_unlooked() { grep -q '^[a-z]* ?[^ ]' "$T/dir"; }
ok_ones() { sed -n 's/^ok - //p' "$T/dir"; }
unfinished() { grep -qv '^ok ' "$T/dir"; }
remember() { grep -q "^$1 " "$T/had" || sed "s/^[^ ]*/$1/" "$2" >> "$T/had"; }   # remember VERSION LIST
still_ours() { [ -f "$S/state" ] && locked; }   # or was the skill disabled meanwhile, and perhaps enabled anew?
# If it was, a run ends. A command that enables it goes on to its end and only writes no state any more: it came first, and what it says has to be whole
go_ahead() { still_ours || [ -n "$adding" ] || exit 0; }
# need_room: what the hosts have said lies in $T, and of a file that had no room there nobody could tell it from a short answer
need_room() {
    [ "$({ head -c 200000 /dev/zero > "$T/room"; wc -c < "$T/room"; } 2>/dev/null)" -eq 200000 ] 2>/dev/null; has_room=$?
    rm -f "${T:?}/room"; [ $has_room = 0 ] || die "there is no room for temporary files."
}
save() {
    need_room
    [ "$1" = first ] || { go_ahead; still_ours || return 0; }
    # What this start has found is kept beside it: that has been on the disk for long, and what is written now may not be there yet when the power goes.
    # What waits of the program itself the host can tell again.
    [ "$S" = "$ITSELF" ] || [ -f "$TOP/entered.${S##*/}" ] || { : > "$TOP/entered.${S##*/}"
        ! whole_state "$S/state" || ln -f "$S/state" "$S/state.before" 2>/dev/null || cp "$S/state" "$S/state.before" 2>/dev/null; }
    { echo 2
      for k in $KEYS; do eval "printf '%s %s\n' $k \"\$$k\""; done
      for k in $LISTS; do sed "s/^/$k /" "$T/$k"; done; echo end; } > "$S/state.new" 2>/dev/null
    # The disk may be full: half a state is worse than the one there was.
    [ "$(tail -n 1 "$S/state.new" 2>/dev/null)" = end ] && mv -f "$S/state.new" "$S/state" || { rm -f "${S:?}/state.new"; die "cannot write to $S."; }
    # By the one beside it nothing may come back that a person has just decided otherwise.
    [ -n "$a_run" ] || [ "$S" = "$ITSELF" ] || [ "$(decided "$S/state")" = "$(decided "$S/state.before")" ] ||
        { cp "$S/state" "$S/state.new" && mv -f "$S/state.new" "$S/state.before"; } 2>/dev/null
    # If it was disabled between the two, it stays so.
    [ ! -f "$S/leaving" ] || {
        rm -f "${S:?}/state"; go_ahead
        [ "$1" != first ] || unchanged "automatic updates of $skill were disabled by another command meanwhile"
    }
}

# lock FOLDER: a link is made in one step together with what it says, "number@computer". It may be locked by this start already. 1: somebody else has it, and
# nobody_knows if nobody can tell from here whether that start still lives; or the folder is gone. 2: nothing can be written there
lock() {
    nobody_knows=
    [ -L "$1/lock" ] || [ ! -d "$1/lock" ] || rm -rf "${1:?}/lock" 2>/dev/null   # a link would be made within it
    ln -s "$ME" "$1/lock" 2>/dev/null || [ "$(readlink "$1/lock")" = "$ME" ] && return 0
    [ -d "$1" ] || return 1
    [ -w "$1" ] || return 2
    p=$(readlink "$1/lock")   # one that is no link is nobody's
    case ${p#*@} in
        "$p"|"$NUMBERS") p=${p%%@*}   # up to 0.8.1 it was the number alone
            if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then   # after a restart it may be another program's
                case $(ps -p "$p" -o args= 2>/dev/null) in *"$NAME"*|'') return 1 ;; esac
            fi ;;
        # A start on another computer that has this folder too, or in another container. None takes an hour.
        *) [ -n "$(find "$1/lock" -prune -mmin +60 2>/dev/null)" ] || { nobody_knows=1; return 1; } ;;
    esac
    mv "$1/lock" "$1/lock.$$" 2>/dev/null && rm -f "${1:?}/lock.$$"
    ln -s "$ME" "$1/lock" 2>/dev/null || { [ -L "$1/lock" ] && return 1; return 2; }
}
locked() { [ "$(readlink "$S/lock")" = "$ME" ]; }   # by this start?
unlock() { ! locked || rm -f "${S:?}/lock"; }
# The end of a start that has worked on a skill. If that was disabled meanwhile, whoever did it may not have waited: then the rest of it is done here
let_go() {
    if ! locked; then rmdir "$S" 2>/dev/null   # another start is at work there
    elif [ -f "$S/leaving" ]; then disable_it "$skill" begun
    elif [ -f "$S/state" ]; then unlock
    else clear_up; fi
}
# Our own folder of a skill that is not enabled, or no longer. "leaving" goes last, and only then the lock: else another start, which has just
# enabled the skill anew, could lose its state
clear_up() {
    for f in "$S"/* "$S"/.[!.]*; do case ${f##*/} in lock|leaving) ;; *) rm -rf "${f:?}" ;; esac; done
    rm -f "${S:?}/leaving"; unlock; rmdir "$S" "$ROOT" 2>/dev/null
}

# ---- The hosts ----
# The daily start does not have the variables of the person's shell, and by one of them curl may get through where there is no other way. That a shell
# has named a proxy is noted. Where it is, and nothing came directly, the shell is asked for the address of today (docs/hosts.md).
# In $TOP: proxy, the address, there once it has been asked for; way.now, whether all goes by it now, or neither way has led anywhere.
PROXY_NAMED='${https_proxy:-${HTTPS_PROXY:-${all_proxy:-$ALL_PROXY}}}'   # as curl looks for it, for an address with https
note_proxy() {   # a name or a password is never written down, only that there is a proxy: -
    eval "proxy_now=\"$PROXY_NAMED\""
    case $proxy_now in '') return ;; *@*) proxy_now=- ;; esac
    [ "$(cat "$ITSELF/proxy" 2>/dev/null)" = "$proxy_now" ] || { note "$proxy_now" > "$ITSELF/proxy"; } 2>/dev/null
}
# once_more TRY SILENT: is a question to be asked now, for the first time, once more after two seconds, and once by the proxy? SILENT: how many have
# got no answer at all; an error of the host's is one
once_more() {
    case $1 in
        0) ;;
        1) sleep $SECOND_TRY ;;
        2) were_silent=$2; [ "$2" -gt 0 ] && take_proxy ;;
        *) [ "$2" -lt "$were_silent" ] || echo neither > "$TOP/way.now"; return 1 ;;
    esac
}
take_proxy() {   # from here on all goes by the proxy. 1: there is none, or that has been tried
    eval "proxy_now=\"$PROXY_NAMED\""   # by that one curl has gone already
    [ -z "$proxy_now" ] && [ ! -f "$TOP/way.now" ] && [ -s "$ITSELF/proxy" ] || return 1
    [ -f "$TOP/proxy" ] || ask_shell
    echo neither > "$TOP/way.now"; [ -s "$TOP/proxy" ] && echo proxy > "$TOP/way.now"
}
by_proxy() { [ "$(cat "$TOP/way.now" 2>/dev/null)" != proxy ] || export all_proxy="$(cat "$TOP/proxy")"; }   # for curl and git, in a process of its own
# The files that a shell begins with are anybody's: they print, ask, hang, or leave something running. So it gets no terminal, for it would take it
# from us, no output of ours, which a daemon could keep open, and a limit of time; and a sh of ours, started by it, writes the answer into a file.
ask_shell() {
    : > "$TOP/proxy"; rm -f "$TOP/has_told"
    case ${SHELL##*/} in csh|tcsh) how_asked=-ic ;; *) how_asked=-ilc ;; esac
    if command -v setsid >/dev/null; then set -- setsid; else set -- perl -MPOSIX -e 'POSIX::setsid(); exec @ARGV'; fi   # macOS has no setsid
    (
        trap - HUP INT TERM; unset LC_ALL; cd "$HOME"
        # The first is for such a file, to see what is going on; the others keep oh-my-zsh from asking and from starting tmux.
        export SKILL_REFRESHER_ASKS="$TOP/proxy" DISABLE_AUTO_UPDATE=true ZSH_TMUX_AUTOSTARTED=true ZSH_TMUX_AUTOSTART=false
        exec "$@" /bin/sh -c '"$SHELL" "$1" "$2"; : > "$3"' "$NAME" $how_asked \
            "/bin/sh -c 'printf \"%s\\n\" \"$PROXY_NAMED\" > \"\$SKILL_REFRESHER_ASKS\"'" "$TOP/has_told"
    ) </dev/null >/dev/null 2>&1 &
    echo $! > "$TOP/asks"
    waited=0; until [ -f "$TOP/has_told" ] || [ $waited -ge $SHELL_TIME ]; do sleep 1; waited=$((waited + 1)); done
    end_shell
    # what it names, or else what was noted
    grep -q . "$TOP/proxy" || grep -vx -e - "$ITSELF/proxy" > "$TOP/proxy"
}
# The shell that is being asked ends, with all that it has started; only what has made itself independent of it stays
end_shell() {
    [ -s "$TOP/asks" ] || return 0
    began=$(cat "$TOP/asks")
    all_of_it=$(ps -A -o pid= -o ppid= -o pgid= | awk -v top="$began" '
        { above[$1] = $2; if ($3 == top) its[$1] }
        END {
            do { more = 0; for (p in above) if (!(p in its) && above[p] in its) { its[p]; more = 1 } } while (more)
            for (p in its) print p
        }')
    # Itself and its group by their number too: there may be no ps
    { kill -HUP $began -$began $all_of_it; sleep 1; kill -KILL $began -$began $all_of_it; wait "$began"; } 2>/dev/null
    rm -f "${TOP:?}/asks"   # not before: if this is broken off, leave does it again
}
fetch() (   # fetch OPTION…: what is silent for half a minute is given up. What is asked for comes compressed where curl and the host can
    by_proxy
    case " $* " in *' -I '*) ;; *) set -- $PACKED "$@" ;; esac   # without the file, the headers say its size and hash as it lies there
    exec curl -sL --proto "=${WEB%%:*}" --proto-redir "=${WEB%%:*}" \
        --connect-timeout 20 --speed-limit 1 --speed-time 30 --max-filesize 100000000 -A "$NAME" "$@"
)
# A 200 that holds another thing than was asked for is no answer: the login page of a network, say. No host gives a file or an answer as a
# web page, and each answer but a file has a form of its own, also where there is nothing to tell.
shaped() {   # shaped ADDRESS TYPE FILE: is this what was asked for?
    case $2 in text/html*) return 1 ;; esac
    case $1 in
        */repository/files/*) ;;   # asked for the headers alone
        *.git/git-upload-pack) grep -aq -e PACK -e ' HEAD' -e 'not our ref' -e '^0000' "$3" ;;
        skills.sh/*) grep -q '"skills" *:' "$3" ;;
        api.github.com/search/*) grep -q '"items" *:' "$3" ;;
        api.github.com/*/git/trees/*|codeberg.org/api/*/git/trees/*) grep -q '"truncated" *:' "$3" ;;
        api.github.com/*\?*|gitlab.com/api/v4/*\?*|codeberg.org/api/*\?*) [ "$(head -c 1 "$3")" = '[' ] ;;
        api.github.com/*|gitlab.com/api/v4/*|codeberg.org/api/*) grep -q -e '"full_name" *:' -e '"path_with_namespace" *:' "$3" ;;
        github.com/*.atom) grep -q '<feed' "$3" ;;
    esac
}
# The one place that notes a refusal for too many questions. Of a 403 or 429, sets limit: until when, by this machine's clock, for a person
# looks at that one, right or wrong; 0 if the host does not say.
refusal_of() {   # refusal_of CODE RETRY-AFTER X-RATELIMIT-RESET DATE
    case $1 in 403|429) ;; *) return ;; esac
    told_wait=$2 told_until=$3
    case $told_wait in *[!0-9]*) told_wait= ;; esac
    case $told_until in *[!0-9]*) told_until= ;; esac
    if [ -n "$told_wait" ]; then limit=$(($(date +%s) + told_wait))
    elif [ -n "$told_until" ]; then told_at=$(seconds_of "$4"); limit=$((told_until - ${told_at:-$(date +%s)} + $(date +%s)))
    else limit=0; fi
}
web() {   # web FILE ADDRESS [OPTION…]: sets code; true if it is 200. No answer, or an error of the host's: once more
    f=$1 u=$2 attempt=0 unheard=0; shift 2
    while once_more $attempt $unheard; do
        attempt=$((attempt + 1)); : > "$f"
        got=$(fetch --max-time 120 -D "$T/headers" -o "$f" -w '%{http_code}|%{content_type}' "$@" "$WEB$u" 2>/dev/null); broke=$?
        code=${got%%|*}
        case $broke in   # half an answer is none
            0) [ "$code" != 200 ] || shaped "$u" "${got#*|}" "$f" || code=001 ;;
            63) code=413 ;;
            *) code=000 ;;
        esac
        case $code in 00?) unheard=1 ;; 5??) unheard=0 ;; *) break ;; esac
    done
    limit= cannot=
    case $code in 403|429) refusal_of "$code" "$(header retry-after)" "$(header x-ratelimit-reset)" "$(header date)" ;; esac
    [ "$code" = 200 ]
}
header() { tr -d '\r' < "$T/headers" | awk -v h="$1:" 'tolower($1) == h { sub(/^[^ ]* */, ""); v = $0 } END { print v }'; }
# for each "ADDRESS FILE" of $T/list: "code|FILE|type|retry-after|x-ratelimit-reset|date|curl's result". A curl before 7.83 gives no headers
ANSWER='%{http_code}|%{filename_effective}|%{content_type}|%header{retry-after}|%header{x-ratelimit-reset}|%header{date}|'
asked_for() {   # asked_for AT_ONCE [OPTION…]: takes them into $T
    at_once=$1; shift
    if [ -n "$TOGETHER" ]; then
        awk -v w="$WEB" '{ printf "url = \"%s%s\"\noutput = \"%s\"\n", w, $1, $2 }' "$T/list" > "$T/config"
        (cd "$T" && fetch --max-time 300 $TOGETHER "$at_once" "$@" -w "$ANSWER%{exitcode}\n" -K config 2>/dev/null)
    else
        # A host that has let three in a row go unmet (6, 7: not found, refused; 28: too long) is not waited for with the rest of them.
        (cd "$T" && unmet=0 met_at= && while read -r ask_at ask_into <&9; do
            [ "${ask_at%%/*}" = "$met_at" ] || unmet=0 met_at=${ask_at%%/*}
            [ $unmet -lt 3 ] || { echo "000|$ask_into|||||7"; continue; }
            said=$(fetch --max-time 300 "$@" -o "$ask_into" -w "$ANSWER" "$WEB$ask_at" 2>/dev/null); broke=$?
            case $broke in 6|7|28) unmet=$((unmet + 1)) ;; *) unmet=0 ;; esac
            echo "$said$broke"
        done 9< list)
    fi
}
# many AT_ONCE [OPTION…]: takes every "FILE ADDRESS" of $T/get into $T, and into $T/codes "code FILE ADDRESS": 000 for no answer or half of
# one, 001 for an answer with another thing than was asked for, 413 for a file that is too large. Files are left only of code 200. Sets limit
many() {
    n=$1; shift; sed 's/^/000 /' "$T/get" > "$T/codes"
    [ ! -s "$T/codes" ] || { limit= cannot=; : > "$T/limits"; }
    attempt=0
    while   # as in web, whatever has got no answer is asked for once more
        awk '/^(00|5)/ { print $3, $2 }' "$T/codes" > "$T/list"
        [ -s "$T/list" ] && once_more $attempt "$(grep -c '^00' "$T/codes")"
    do
        attempt=$((attempt + 1))
        asked_for "$n" "$@" > "$T/part"
        awk -v limits="$T/limits" 'FILENAME == ARGV[1] { split($0, a, "|")
                code[a[2]] = a[7] == 0 ? a[1] : a[7] == 63 ? 413 : "000"; type[a[2]] = a[3]
                if (a[1] == 403 || a[1] == 429) print a[2] "|" a[4] "|" a[5] "|" a[6] >> limits; next }
            /^(00|5)/ { f = $2; $0 = ((f in code) ? code[f] : "000") substr($0, 4) " " type[f] } { print }' "$T/part" "$T/codes" > "$T/answered"
        while read -r answer_code answer_file answer_at answer_type; do
            [ "$answer_code" != 200 ] || shaped "$answer_at" "$answer_type" "$T/$answer_file" || answer_code=001
            echo "$answer_code $answer_file $answer_at"
        done < "$T/answered" > "$T/codes"
    done
    first_no=$(first_bad | awk '$1 == 403 || $1 == 429 { print $2 }')
    [ -z "$first_no" ] || limit_of "$first_no"
    (cd "$T" && awk '$1 != 200 { print $2 }' codes | xargs rm -f)
}
limit_of() {   # limit_of FILE: sets limit to what was told when this one of the questions of many was refused; 0 if nothing was
    limit=0; grep "^$1|" "$T/limits" > "$T/limit" || return 0
    IFS='|' read -r _ first_wait first_until first_date < "$T/limit"; refusal_of 429 "$first_wait" "$first_until" "$first_date"
}
unanswered() { awk '$1 != 200 && $1 != 404' "$T/codes"; }
# Of these the one to be told of, for limit is that of its host: the first that was refused, else the first.
first_bad() { unanswered | awk '!any { any = $0 } !no && ($1 == 403 || $1 == 429) { no = $0 } END { if (any) print no ? no : any }'; }
site() { case $host in github.com) echo GitHub ;; gitlab.com) echo GitLab ;; codeberg.org) echo Codeberg ;; *) echo "$host" ;; esac; }
label() { echo "$(site): $repo"; }   # GitHub: exa-labs/agent-skills
nor_by_proxy() {   # what is to be said if the proxy did not help either; a name and a password in its address are left out
    [ "$(cat "$TOP/way.now" 2>/dev/null)" = neither ] || return 0
    proxy_now=$(cat "$TOP/proxy") begins=
    case $proxy_now in *://*@*) begins=${proxy_now%%://*}:// ;; esac
    if [ -n "$proxy_now" ]; then echo "; through the proxy $begins${proxy_now##*@} it did not answer either"
    else echo "; your terminal had a proxy with a password, which is not noted, and your shell, asked for it, did not name it"; fi
}
why_not() {   # why did the host not answer? Or cannot, if it did and that is of no use: a sentence
    [ -z "$cannot" ] || { echo "$cannot"; return; }
    case $limit in
        '') echo "$(site) did not answer, or there is no network$(nor_by_proxy)" ;;
        0) echo "$(site) asks to wait: too many requests from this internet address; try again in an hour" ;;
        *) echo "$(site) asks to wait until $(date_of "$limit" +%H:%M): too many requests from this internet address" ;;
    esac
}
api() {   # by the repository's number where the host can: a renamed one goes on, a stranger's under the old name does not
    case $host in
        github.com) if [ -n "$id" ]; then echo "api.github.com/repositories/$id"; else echo "api.github.com/repos/$repo"; fi ;;
        gitlab.com) echo "gitlab.com/api/v4/projects/${id:-$(printf %s "$repo" | sed 's,/,%2F,g')}" ;;
        *) echo "$host/api/v1/repos/$repo" ;;
    esac
}
raw() {   # raw COMMIT FILE: the address of one file
    case $host in
        github.com) echo "raw.githubusercontent.com/$repo/$1/$(encode "$2")" ;;
        gitlab.com) echo "gitlab.com/$repo/-/raw/$1/$(encode "$2")" ;;
        *) echo "$host/$repo/raw/commit/$1/$(encode "$2")" ;;
    esac
}
no_repository() {   # no_repository HOST/REPOSITORY: is it so? After too many questions GitHub says 401 to all of them, but not to this one
    case $(fetch --max-time 60 -H 'Git-Protocol: version=2' -o "$T/no" -w '%{http_code}' "$WEB$1.git/info/refs?service=git-upload-pack") in
        401|404|451) ;; 403) grep -qi disabled "$T/no" ;; *) return 1 ;;   # any other 403 is a refusal
    esac
}
OTHER_FORMAT="is a SHA-256 repository, and those are not supported"
other_format() {   # other_format HOST/REPOSITORY: does it keep its files under SHA-256? git says so itself. Those that do are noted in $T/sha256
    grep -qxF "$1" "$T/sha256" 2>/dev/null || {
        fetch --max-time 60 -H 'Git-Protocol: version=2' -o "$T/format" "$WEB$1.git/info/refs?service=git-upload-pack" 2>/dev/null &&
            grep -aq 'object-format=sha256' "$T/format" && echo "$1" >> "$T/sha256"
    }
}
# ask_git QUESTION FILE: of the repository in hand, which is not limited. 1: there is no such repository, 2: no answer
# The question stands in curl's command and not in a file: for guards of a computer "--data-binary @FILE" is a file that is being sent away. It
# must not begin with @, nor end with the end of a line, for $( ) drops that.
ask_git() {
    web "$2" "$host/$repo.git/git-upload-pack" -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' --data-binary "$1"
    case $code in
        200) ;;
        401|404) ! no_repository "$host/$repo" || return 1; code=429 limit=0; return 2 ;;
        # such a repository answers with nothing
        001) ! other_format "$host/$repo" || cannot="$(label) $OTHER_FORMAT"; return 2 ;;
        *) return 2 ;;
    esac
}
refs() {   # sets commit, the latest one, branch, the main one, and host_now. 1: there is no such repository, 2: no answer
    ask_git "$(printf '0014command=ls-refs\n00010009peel\n000csymrefs\n0014ref-prefix HEAD\n0000')" "$T/refs"; git_said=$?
    host_now=$(seconds_of "$(header date)")
    [ $git_said = 0 ] || return $git_said
    commit=$(sed -n 's/^....\([0-9a-f]\{40\}\) HEAD.*/\1/p' "$T/refs" | tr -d '\0')
    branch=$(sed -n 's/.* HEAD symref-target:refs\/heads\/\([^ ]*\).*/\1/p' "$T/refs")
    [ -n "$commit" ] && [ -n "$host_now" ] || return 2
}
# branch_or_tag NAME: what has this name in the repository in hand? Asked once in a start. 0: a branch, be there a tag too, 1: only a tag, 2: no answer,
# 3: neither
branch_or_tag() {
    told_of_ref=$T/ref.$(echo "$host/$repo $1" | $SHA1 | cut -c1-40)
    [ ! -s "$told_of_ref" ] || return "$(cat "$told_of_ref")"
    ask_git "$(printf '0014command=ls-refs\n0001'
        for k in heads tags; do k="ref-prefix refs/$k/$1"; printf '%04x%s\n' $(($(printf %s "$k" | wc -c) + 5)) "$k"; done; printf 0000)" "$T/named_ref"
    case $? in 1) cannot="there is no public repository $repo on $host"; return 2 ;; 2) return 2 ;; esac
    N=$1 awk '{ sub(/^[^ ]* /, ""); has[$0] } END { n = ENVIRON["N"]; print (("refs/heads/" n) in has) ? 0 : (("refs/tags/" n) in has) ? 1 : 3 }' \
        "$T/named_ref" > "$told_of_ref"
    return "$(cat "$told_of_ref")"
}
# about [KNOWN]: sets id, repo, its present name, created, and on GitHub forked, true or false; KNOWN: what was asked before will do.
# 1: there is no such repository, 2: no answer
about() {
    number=$id name_then=$repo
    told_before=$T/repo.$(flat "$host/$repo" | tr A-Z a-z)
    if [ -z "$1" ] || [ ! -s "$told_before" ]; then
        web "$T/about" "$(api)" || { [ "$code" = 404 ] && return 1; return 2; }
        case $host in
            github.com) keys='id full_name created_at fork' ;;
            gitlab.com) keys='id path_with_namespace created_at' ;;
            *) keys='id full_name created_at' ;;
        esac
        json "$keys" < "$T/about" | tail -n 1 > "$told_before"
    fi
    read -r id repo created forked < "$told_before"
    # Codeberg cannot be asked by number: another repository may stand under the name by now.
    [ -z "$number" ] || [ "$id" = "$number" ] || { id=$number code=404; return 1; }
    [ -z "$number" ] || alike_names "$name_then" "$repo" || is "$name_then" "$renamed_from" || renamed_from="${renamed_from:+$renamed_from }$name_then"
}
renamed() { was=$repo; about && [ "$repo" != "$was" ]; }

# The files of a folder with git's hash of each, "mode hash name" on a line. 1: there is no such folder, 2: no answer.
# cut_short: GitHub had too many files to name them all, those in FILE are only a part; it returns 2 then.
list() {   # list COMMIT FOLDER FILE
    cut_short= whole=$T/tree.$(flat "$host/$repo@$1")
    # What has been asked for in this start is not asked for again: a list may have tens of megabytes. Those of HEAD: see moment.
    list_cache=$whole; [ -z "$2" ] || list_cache=$whole.in.$(printf %s "$2" | $SHA1 | cut -c1-40)
    if [ -s "$whole" ]; then
        awk -v d="$2" '{ p = substr($0, 49) } d == "" { print; next } index(p, d "/") == 1 { print substr($0, 1, 48) substr(p, length(d) + 2) }' "$whole" > "$3"
        [ -s "$3" ]; return $?
    fi
    [ ! -f "$list_cache.cut" ] || { cp "$list_cache.cut" "$3"; cut_short=1; return 2; }
    [ ! -f "$list_cache" ] || { cp "$list_cache" "$3"; [ -s "$3" ]; return $?; }
    fetched=1 page=1; : > "$T/parts"
    while :; do
        d=$(encode "$2") k=sha per=0
        case $host in
            github.com) u="git/trees/$1${2:+:$d}?recursive=1" ;;
            gitlab.com) k=id per=100; u="repository/tree?path=$d&ref=$1&recursive=true&per_page=100&page=$page" ;;
            # Codeberg takes a folder below the first level only with its slashes escaped, and says 400 of one that is not there.
            *) per=1000 d=$(echo "$d" | sed 's,/,%2F,g'); u="git/trees/$1${2:+:$d}?recursive=true&per_page=1000&page=$page" ;;
        esac
        web "$T/page" "$(api)/$u" || { case $host/$code in */404|*/422|codeberg.org/400) : > "$list_cache"; : > "$3"; return 1 ;; esac; return 2; }
        json "mode type $k path" < "$T/page" > "$T/part"; cat "$T/part" >> "$T/parts"
        [ $per -gt 0 ] && [ "$(wc -l < "$T/part")" -ge $per ] || break
        page=$((page + 1)); [ $page -lt 40 ] || return 2
    done
    [ "$host" != github.com ] || ! grep -q '"truncated": *true' "$T/page" || cut_short=1
    cut="$2/"; [ "$host" = gitlab.com ] && [ -n "$2" ] || cut=
    awk -F'\t' -v cut="${#cut}" '$2 != "tree" { print $1, $3, substr($4, cut + 1) }' "$T/parts" | sort -k3 > "$3"
    [ -z "$cut_short" ] || { cp "$3" "$list_cache.cut"; return 2; }
    [ -s "$3" ] || [ -z "$2" ] || return 2   # a folder that is there has files, and of one that is not the host says so
    cp "$3" "$list_cache"
    [ -s "$3" ]
}
# What the main branch has now, as one moment: the author may push between two requests. Sets commit and host_now.
moment() {   # moment FOLDER FILE; answers as list does
    cut_short=   # it may be left from another repository
    for try in 1 2 3; do
        refs || return $?
        at=$commit tree=$T/tree.$(flat "$host/$repo@HEAD") fetched=
        # What was listed when HEAD was another commit is thrown away.
        [ "$(cat "$tree.of" 2>/dev/null)" = "$at" ] || { rm -f "${tree:?}" "${tree:?}".*; echo "$at" > "$tree.of"; }
        # For many skills at once the whole repository is asked for: one request serves all that it has.
        [ -z "$patient" ] || [ "$host" != github.com ] || [ -z "$1" ] || [ -f "$tree.big" ] || [ -s "$tree" ] || list HEAD '' "$T/all" || : > "$tree.big"
        list HEAD "$1" "$2"; listed=$?
        # Was the author pushing while it was asked for?
        [ -z "$fetched" ] || { [ $listed != 2 ] && refs || return 2; }
        [ "$commit" != "$at" ] || { [ ! -s "$tree" ] || echo "$at $host $repo" > "$tree.at"; return $listed; }
    done
    rm -f "${tree:?}" "${tree:?}".*; return 2
}
current() {   # the same of the very repository that was chosen, whatever its name is now. 3: it is gone
    about known; case $? in 1) return 3 ;; 2) return 2 ;; esac
    moment "$1" "$2"
}
version_of() { $SHA1 < "$1" | cut -c1-40; }

# ---- Where a copy comes from: the history of its SKILL.md ----
# history COMMIT FILE [more]: the commits that changed it, "commit seconds", the newest first, into $T/changes; sets
# rest, where to go on. 2: no answer
history() {
    f=$(encode "$2") page=1 rest=; : > "$T/changes"
    if [ "$host" = github.com ] && [ -z "$3" ] && web "$T/feed" "github.com/$repo/commits/$1/$f.atom"; then   # not counted, 20 changes
        feed "$T/feed" > "$T/changes"
        [ "$(wc -l < "$T/changes")" -lt 20 ] || rest=$(tail -n 1 "$T/changes" | cut -d' ' -f1)
        return 0
    fi
    while [ $page -le 10 ]; do
        f=$(encode "$2") per=100
        case $host in
            github.com) k='comments_url sha' u="commits?sha=$1&path=$f&per_page=100&page=$page" ;;
            gitlab.com) k='short_id id' u="repository/commits?ref_name=$1&path=$f&per_page=100&page=$page" ;;
            *) k='html_url sha' per=50 u="commits?sha=$1&path=$f&limit=50&page=$page&stat=false&files=false&verification=false" ;;
        esac
        # Of a file that has no commits Codeberg says 404, and says why: that is an empty history.
        web "$T/page" "$(api)/$u" || { [ "$host/$code" = codeberg.org/404 ] && grep -q FileCommitsCount "$T/page" && return 0; return 2; }
        json "$k" < "$T/page" | cut -f2 > "$T/part"
        if [ "$host" = gitlab.com ]; then json committed_date < "$T/page"; else json '@ date' < "$T/page" | sed -n 's/^committer	//p'; fi |
            awk "$SECS"'{ print secs($0) }' | paste -d' ' "$T/part" - >> "$T/changes"
        [ "$(wc -l < "$T/part")" -ge $per ] || return 0
        page=$((page + 1))
    done
}
SECS='function secs(s,  p, y, m, z) {   # of 2026-12-27T10:00:00Z, or with +01:00 at the end
    if (match(s, /[-+][0-9][0-9]:[0-9][0-9]$/)) {
        z = substr(s, RSTART + 1, 2) * 3600 + substr(s, RSTART + 4, 2) * 60
        if (substr(s, RSTART, 1) == "-") z = -z
        s = substr(s, 1, RSTART - 1)
    }
    if (split(s, p, /[-T:Z.]/) < 6) return 0
    y = p[1]; m = p[2]; if (m <= 2) { y--; m += 12 }
    return (365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * (m - 3) + 2) / 5) + p[3] - 719469) * 86400 + p[4] * 3600 + p[5] * 60 + p[6] - z }'
feed() {   # the same from the Atom feed
    grep -o -e 'Commit/[0-9a-f]\{40\}' -e '<updated>[^<]*' "$1" |
        awk "$SECS"' /^Commit/ { c = substr($0, 8); next } c != "" { print c, secs(substr($0, 10)); c = "" }'
}
# before [free [DAYS]]: sets old, the latest commit that is as old as the wait, or as DAYS, by the host's own log; empty if it does not
# tell, or if with "free" it would cost a counted request. 2: no answer
before() {
    n=${2:-${days:-${want_days:-$WAIT}}}; old=; logged "$n" || return 2
    # A branch younger than that answers with its oldest state, like one that nobody has touched since. GitLab's log is a real list.
    old=$logged; [ -n "$old" ] && [ "$host" != gitlab.com ] || return 0
    logged 9999 || { old=; return 2; }
    [ "$logged" = "$old" ] || return 0
    [ -z "$1" ] || { old=; return 0; }
    branch_old_enough; case $? in 1) old= ;; 2) old=; return 2 ;; esac
}
logged() {   # logged DAYS: sets logged, the commit of so many days ago; empty if the host does not tell. 2: no answer
    log_kept=$T/log.$(flat "$host/$repo@$1"); [ ! -f "$log_kept" ] || { read -r logged < "$log_kept"; return 0; }
    logged= at=HEAD%40%7B$1.days.ago%7D
    case $host in
        github.com) web "$T/feed" "github.com/$repo/commits/$at.atom" && logged=$(first_commit "$T/feed") ;;
        gitlab.com) [ -n "$host_now" ] || refs || return 2; pushed $((host_now - $1 * 86400)); return $? ;;
        *) web "$T/page" "$(api)/commits?sha=$at&limit=1&stat=false&files=false&verification=false" &&
            logged=$(json 'html_url sha' < "$T/page" | cut -f2 | first_line) ;;
    esac
    case $code in 200|404|422) ;; *) return 2 ;; esac
    echo "$logged" > "$log_kept"
}
# pushed SECONDS: sets logged, what GitLab's main branch had at that time, by its list of pushes; empty if they do not tell; gave_up: the
# list goes on. 2: no answer
pushed() {
    logged= gave_up= part_of=1 pushed_to=$T/main.$(flat "$repo")
    [ -s "$pushed_to" ] || { refs || return 2; echo "$branch" > "$pushed_to"; }
    while [ $part_of -le 3 ]; do
        events="events?action=pushed&per_page=100&before=$(date_of $(($1 + 86400)) +%Y-%m-%d -u)&page=$part_of"
        pushes=$T/pushes.$(printf %s "$repo/$events" | tr '/?&=' ____)
        if [ ! -f "$pushes" ]; then
            web "$T/page" "$(api)/$events" || { case $code in 404) return 0 ;; esac; return 2; }
            json 'target_type created_at' < "$T/page" | cut -f2 | awk "$SECS"'{ print secs($0) }' > "$T/times"
            json 'commit_to ref' < "$T/page" | tr '\t' ' ' | paste -d' ' "$T/times" - > "$pushes"
        fi
        logged=$(B=$(cat "$pushed_to") awk -v t="$1" '$1 <= t && $2 != "null" && $3 == ENVIRON["B"] { print $2; exit }' "$pushes")
        [ -z "$logged" ] && [ "$(wc -l < "$pushes")" -ge 100 ] || return 0
        part_of=$((part_of + 1))
    done
    gave_up=1
}
branch_born() {   # sets branch_since, when the main branch was made, in seconds; empty if the host does not tell. 2: no answer
    branch_since=; [ "$host" = github.com ] || return 0
    [ -n "$branch" ] || refs || return 2
    # the choice asks, and enabling does too
    born_in=$T/branch.$(flat "$repo" | tr A-Z a-z); [ ! -f "$born_in" ] || { branch_since=$(cat "$born_in"); return 0; }
    web "$T/page" "$(api)/activity?ref=refs/heads/$(encode "$branch")&activity_type=branch_creation" || { case $code in 404|422) return 0 ;; esac; return 2; }
    branch_since=$(json 'timestamp activity_type' < "$T/page" | cut -f1 | awk "$SECS"'{ t = secs($0); if (t > m) m = t } END { if (m) print m }')
    echo "$branch_since" > "$born_in"
}
branch_old_enough() {   # was the main branch made before the last n days? 1: no, or the host does not tell; 2: no answer
    branch_born || return 2
    [ -n "$branch_since" ] && [ "$branch_since" -lt $((host_now - n * 86400)) ]
}
blobs() {   # "name hash" for each file $T/v1…: git's hash of all of them at once
    (
        cd "$T" && rm -f b1* && wc -c v1* 2>/dev/null | while read -r size v; do
            case $v in v1*) { printf 'blob %s\0' "$size"; cat "$v"; } > "b${v#v}" ;; esac
        done
        $SHA1 b1* 2>/dev/null | awk '{ sub(/^\*/, "", $2); print "v" substr($2, 2), $1 }')
}
# by_size FOLDER FILE: of what is in $T/get only a version of the size of the file at hand can be the same, as it lies there or without its
# CRs. GitHub tells the size without the file; of a large one the list of that commit has the hash. The rest is left empty. 2: no answer
by_size() {
    sizes="|$(($(wc -c < "$it/$2")))|$(($(tr -d '\r' < "$it/$2" | wc -c)))|"; large=; case $sizes in *[0-9][0-9][0-9][0-9][0-9][0-9][0-9]\|) large=1 ;; esac
    many 20 -I; [ -z "$(unanswered)" ] || return 2
    cp "$T/codes" "$T/codes.sizes"; : > "$T/of_size"
    while read -r reply v page; do [ "$reply" = 200 ] || continue
        size=$(tr -d '\r' < "$T/$v" | awk 'tolower($1) == "content-length:" { v = $2 } END { print v }'); : > "$T/$v"
        case $sizes in *"|$size|"*) echo "$v $page" >> "$T/of_size" ;; esac
    done < "$T/codes.sizes"
    if [ -z "$large" ]; then cp "$T/of_size" "$T/get"; many 20; [ -z "$(unanswered)" ] || return 2; return 0; fi
    : > "$T/by_list"
    while read -r v _ <&6; do
        listed_at=$(sed -n "$((${v#v} - 100000))p" "$T/changes" | cut -d' ' -f1)
        : > "$T/of_commit"; list "$listed_at" "$1" "$T/of_commit"; [ $? != 2 ] || return 2
        echo "$v $(F=$2 awk 'substr($0, 49) == ENVIRON["F"] { print $2 }' "$T/of_commit")" >> "$T/by_list"
    done 6< "$T/of_size"
}
# versions FOLDER [FILE]: "hash commit seconds folder" of SKILL.md, or of another file, for each commit of $T/changes, "-" where there was
# no such file. 2: no answer
versions() {
    n=100000; rm -f "${T:?}"/v1* "${T:?}/by_list"; m=${1:+$1/}${2:-SKILL.md}
    while read -r at _; do n=$((n + 1))
        case $host in gitlab.com) echo "v$n $(api)/repository/files/$(encode "$m" | sed 's,/,%2F,g')?ref=$at" ;; *) echo "v$n $(raw "$at" "$m")" ;; esac
    done < "$T/changes" > "$T/get"
    # these two tell the hash without the file
    case $host in github.com) if [ -n "$2" ]; then by_size "$1" "$2" || return 2; else many 20; fi ;; gitlab.com) many 20 -I ;; *) many 4 -I ;; esac
    [ -z "$(unanswered)" ] || return 2
    if [ "$host" = github.com ]; then blobs; [ -z "$2" ] || cat "$T/by_list" 2>/dev/null
    else for f in "$T"/v1*; do
        [ ! -f "$f" ] ||
            echo "${f##*/} $(tr -d '\r"' < "$f" | awk 'tolower($1) ~ /^(x-gitlab-blob-id|etag):$/ && length($2) == 40 { v = $2 } END { print v ? v : "-" }')"
    done; fi > "$T/blobs"
    F=$1 awk 'FILENAME == ARGV[1] { h[$1] = $2; next } { k = "v" (100000 + FNR); print ((k in h) ? h[k] : "-"), $1, $2, ENVIRON["F"] }' "$T/blobs" "$T/changes"
}
past_of() { echo "$T/past.$(flat "$host/$repo/$path")"; }
# What is known of the history: $past, lines "hash commit seconds folder", the newest first. What is still to be read:
# $past.next, "- or more, commit, folder", then $past.first, the first change, before which the folder may have been elsewhere.
further() {   # further HASHES: reads one part more. 1: there is no more, 2: no answer
    if [ -s "$past.next" ]; then
        read -r how from folder < "$past.next"
        history "$from" "${folder:+$folder/}SKILL.md" "${how#-}" || return 2
        versions "$folder" > "$T/more" || return 2
        cat "$T/more" >> "$past"; [ ! -s "$T/more" ] || tail -n 1 "$T/more" > "$past.first"
        [ -z "$rest" ] || echo "more $rest $folder"
    elif [ -s "$past.first" ]; then   # where was it before its first change here?
        read -r oldest from _ folder < "$past.first"
        list "$from%5E" '' "$T/then"; case $? in 1) : > "$past.first"; return 1 ;; 2) [ -n "$cut_short" ] || return 2 ;; esac
        then_cut=$cut_short its_texts="$1|$oldest"
        # Only if there was one that it can have been, the host is asked what became of it. cut: perhaps it was there, and was not named
        likeliest "$T/then" "$its_texts" '' "/$folder" && given_up "$oldest" &&
            likeliest "$T/then" "$its_texts" '' "/$folder" && has_gone "$likely" "$oldest" || {
            [ $? != 2 ] || return 2; [ -z "$then_cut" ] || : > "$past.cut"; : > "$past.first"; return 1; }
        : > "$past.first"; echo "- $from%5E $likely"
    else return 1; fi > "$T/next"
    mv "$T/next" "$past.next"
}
# given_up HASH: leaves in the list $T/then only the skills that can have been this one, which began here with that text: those with the same text, and
# those whose folder has none now. One that lives on beside it with another text is another skill, whatever its name. 2: no answer
given_up() {
    now_cut=; list HEAD '' "$T/since"; case $? in 0|1) ;; *) now_cut=$cut_short; [ -n "$now_cut" ] || return 2 ;; esac
    awk -v h="$1" 'FILENAME == ARGV[1] { here[substr($0, 49)]; next }
        { p = substr($0, 49) } p !~ /(^|\/)SKILL\.md$/ || $2 == h || !(p in here)' "$T/since" "$T/then" > "$T/part"; mv "$T/part" "$T/then"
}
has_gone() {   # has_gone FOLDER HASH: the same for one that a list cut short did not name. 1: it lives on, 2: no answer
    [ -n "$now_cut" ] && ! grep -qxF -e "100644 $2 ${1:+$1/}SKILL.md" -e "100755 $2 ${1:+$1/}SKILL.md" "$T/then" || return 0
    list HEAD "$1" "$T/since"; case $? in 0) ! is_skill "$T/since" ;; 2) [ -n "$cut_short" ] || return 2 ;; esac
}
begin() {   # 2: no answer
    before || return 2
    : > "$past"
    # A version younger than the wait is not downloaded here either.
    if [ -n "$old" ]; then echo "- $old $path"; elif [ "$host" != github.com ]; then echo "- HEAD $path"; fi > "$past.next"
}
# Is one of these hashes a version that SKILL.md ever had in the source? Follows the folder where it moved. Sets
# hit, "commit folder". 1: no, 2: no answer. What was read stays in $T/past.* for the next copy.
proved() {   # proved HASHES, with | between, or none
    [ "$1" != none ] || return 1
    past=$(past_of); [ -f "$past" ] || begin || return 2
    while ! in_past "$1"; do
        further "$1"; case $? in 1) break ;; 2) return 2 ;; esac
    done
    [ -z "$hit" ] || return 0
    # What came out within the days of the wait: ask for the hashes alone. At GitHub each costs one of the 60 requests.
    [ ! -f "$past.young" ] || return 1
    history HEAD "${path:+$path/}SKILL.md" || return 2
    while read -r at when; do grep -q " $at " "$past" || echo "$at $when"; done < "$T/changes" | first_line 5 > "$past.young"
    while read -r at when; do
        list "$at" "$path" "$T/then"; case $? in 1) continue ;; 2) rm -f "${past:?}.young"; return 2 ;; esac
        echo "$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/then") $at $when $path"
    done < "$past.young" > "$T/fresh"
    cat "$past" >> "$T/fresh"; cp "$T/fresh" "$past"
    in_past "$1"
}
in_past() { hit=$(grep -E "^($1) " "$past" | first_line | cut -d' ' -f2,4-); [ -n "$hit" ]; }
# The one way to find the skill in the list of a whole repository. Into $T/ranked the folders with a SKILL.md, the likeliest first, "rank length /folder":
# 0, THIS ONE; 1, the same file in a folder of the skill's name, for the root that of the repository; 2, the same file; 3, a folder of its name; 4, any other.
# What is taken of several that fit equally well, or whether any is, is for whoever asks.
ranked() {   # ranked LIST HASHES [/THIS ONE [/NOT THIS ONE]]
    FIRST=$3 NOT=$4 awk -v h="|$2|" -v n="$skill" -v top="${repo##*/}" '
        { d = "/" substr($0, 49); if (d !~ /\/SKILL\.md$/) next
          sub(/\/SKILL\.md$/, "", d); if (d == "") d = "/"; if (d == ENVIRON["NOT"]) next
          b = d == "/" ? top : d; sub(/.*\//, "", b); named = tolower(b) == tolower(n); same = index(h, "|" $2 "|") > 0
          print (d == ENVIRON["FIRST"] ? 0 : same ? 2 - named : 4 - named), length(d), d }' "$1" | sort -k1,1n -k2,2n
}
equals() { grep "^$1 " "$T/ranked" | cut -d' ' -f3- | cut -c2- > "$T/both"; }   # equals RANK: the folders of this rank
likeliest() {   # likeliest, with the words of ranked: sets likely, of those that fit equally well the one with the shortest path. 1: none fits
    ranked "$@" > "$T/ranked"; read -r rank _ likely < "$T/ranked" || return 1
    likely=${likely#/}; [ "$rank" != 4 ] || { [ -z "$likely" ] && [ -z "$4" ] && ! several "$T/ranked"; }   # the whole repository is one skill
}
locate() {   # locate HASHES [FOLDER]: sets path to where the skill is now. 1: it is not there, 2: no answer, 3: it was not found among too many files
    moment '' "$T/all"; case $? in 1) return 1 ;; 2) [ -n "$cut_short" ] || return 2 ;; esac
    if likeliest "$T/all" "$1" ${2:+"/$2"}; then path=$likely; return 0; fi
    if [ -n "$cut_short" ]; then
        [ -n "$2" ] || return 3
        list HEAD "$2" "$T/then"; case $? in 0) grep -q ' SKILL\.md$' "$T/then" && path=$2 || return 3 ;; 1) return 3 ;; *) return 2 ;; esac
        return 0
    fi
    # The folder may have another name than the skill: look inside, but not into what is younger than the wait.
    by_name || return 2
    [ -s "$T/both" ] || return 1
    IFS= read -r path < "$T/both"
}
by_name() {   # by_name [free]: those folders of $T/all into $T/both whose SKILL.md had the skill's name inside before the days of the wait. 2: no answer
    : > "$T/both"; before "$1" || return 2; [ -n "$old" ] || return 0
    grep -E '[ /]SKILL\.md$' "$T/all" | cut -c49- > "$T/names"
    n=100000; rm -f "${T:?}"/v1*; while IFS= read -r p; do n=$((n + 1)); echo "v$n $(raw "$old" "$p")"; done < "$T/names" > "$T/get"
    many 20; [ -z "$(unanswered)" ] || return 2
    n=100000 in_small=$(printf %s "$skill" | tr A-Z a-z)
    while IFS= read -r p; do
        n=$((n + 1)); [ "$(inner_name "$T/v$n" | tr A-Z a-z)" = "$in_small" ] || continue
        p=${p%SKILL.md}; printf '%s\n' "${p%/}"
    done < "$T/names" > "$T/both"
}
# inner_name FILE: the name in the head of a SKILL.md, the whole of it: whether it can be the name of a folder is for whoever asks (named)
inner_name() {
    tr -d '\r' 2>/dev/null < "$1" | sed -n '1,30s/^name:[[:blank:]]*//p' | first_line |
        sed -e "s/^\([\"']\)\([^\"']*\)\1[[:blank:]]*\(#.*\)\{0,1\}$/\2/" -e t -e 's/[[:blank:]]#.*//' -e 's/[[:blank:]]*$//'
}

understand() {   # understand ADDRESS: sets host, repo and ref, "branch/folder"; says what is wrong with it
    a=${1%%[?#]*}; a=${a#*://}; host=${a%%/*}; a=${host##*@}${a#"$host"}; a=${a#www.}; while [ "$a" != "${a%/}" ]; do a=${a%/}; done
    host=$(printf %s "${a%%/*}" | tr A-Z a-z); a=${a#*/} ref= id=
    case $host in
        github.com) cut=/tree/ page=/blob/ ;;
        gitlab.com) cut=/-/tree/ page=/-/blob/ ;;
        codeberg.org) cut=/src/branch/ page=$cut ;;
        *) echo "the address must be a page on github.com, gitlab.com or codeberg.org: $1"; return 1 ;;
    esac
    repo=${a%%"$page"*} ref=${a%%"$cut"*}; [ ${#repo} -ge ${#ref} ] || cut=$page; ref=   # the first of the two; the other may be a folder's name
    case $a in *"$cut"*) ref=$(decode "${a#*"$cut"}") a=${a%%"$cut"*} ;; esac
    repo=${a%.git}
    case $repo in *[!A-Za-z0-9._/-]*|/*|*//*|*/../*|../*|*/..|*/-/*) false ;; */*/*) [ "$host" = gitlab.com ] ;; */*) ;; *) false ;; esac ||
        { echo "this is not the page of a repository or of a folder in it: $1"; return 1; }
    case /$ref/ in *[\\[:cntrl:]]*|*/../*) echo "this address cannot be read: $1"; return 1 ;; esac
}

# What the program that installed the skill wrote down: sets host, repo and path. 1: nothing, 2: it is from a place that
# is not one of the three hosts, elsewhere.
as_page() { sed 's,^git@\([^:]*\):,https://\1/,; s,^ssh://,https://,'; }   # the address of a git remote as that of a page
recorded() {   # recorded FOLDER
    path= from_gh= elsewhere=; e=$(record "$1" github-repo)
    if [ -n "$e" ]; then path=$(record "$1" github-path) from_gh=1
    elif [ -e "$1/.git" ]; then
        ! git_works || e=$(clone_git "$1" config remote.origin.url)
    else
        e=$(installer_says sourceUrl) path=$(installer_says skillPath); path=${path%SKILL.md}; path=${path%/}
    fi
    [ -n "$e" ] || return 1
    e=$(printf %s "$e" | sed 's,^\([a-z]*://\)[^/@]*@,\1,')   # there may be a password in it, and it is shown
    understand "$(printf %s "$e" | as_page)" >/dev/null || { elsewhere=$e; return 2; }
}
installer_says() {   # installer_says KEY: what npx skills has written down of the skill in hand; nothing if it has not
    json "@ $1" 2>/dev/null < "$HOME/.agents/.skill-lock.json" | awk -F'\t' -v n="$skill" '$1 == n && !found++ { print $2 }'
}
record() { sed -n "2,/^---/s/^ *$2: *//p" "$1/SKILL.md" 2>/dev/null | tr -d "\r\"'" | first_line; }
# pinned FILE [HOST/REPOSITORY…]: has the person pinned the skill in hand to a version, in the program that installed it into one of these folders? gh skill
# writes that into the head (--pin). npx skills writes down what stood behind the # of an address, but the branch in the address of a page too, and a branch
# is no pin. With repositories only what is written down of one of these counts: npx goes by the name of the skill, and its record may be of another copy, which
# lay there before. Sets pin; unsure, if it is neither a branch nor a tag; silence, why the host did not say which, and try_later, if that may help
pinned() {
    pin= unsure= silence= try_later=; pinned_in=$1; shift
    while IFS= read -r d <&8; do
        by_npx=
        if [ -n "$(record "$d" github-repo)" ]; then named_ref=$(record "$d" github-pinned)
        elif [ -e "$d/.git" ] || [ ! -f "$d/SKILL.md" ]; then continue
        else named_ref=$(installer_says ref) by_npx=1; fi
        [ -n "$named_ref" ] || continue
        (   # the source in hand stays as it is
            recorded "$d" || exit 0   # what is from none of the three hosts cannot be updated anyway
            [ $# = 0 ] || printf '%s\n' "$@" | any_line -ixF "$host/$repo" || exit 0
            id= renamed_from=; ! lies_apart "$d" "$skill" || exit 0   # it is left alone for that, pinned or not
            [ -n "$by_npx" ] || exit 1
            [ ! -s "$T/unheard.$host" ] || { cp "$T/unheard.$host" "$T/unheard"; exit 2; }   # it is not waited for with each skill
            branch_or_tag "$named_ref"; ref_is=$?
            if [ $ref_is = 2 ]; then
                { why_not; [ -n "$limit$cannot" ] || echo "Try again later."; } > "$T/unheard"
                # what is wrong with one repository says nothing of the host
                [ -n "$cannot" ] || case $code in 0*|5*|429) cp "$T/unheard" "$T/unheard.$host" ;; esac
            fi
            exit $ref_is
        ); ref_is=$?
        [ $ref_is != 0 ] || continue
        pin=$named_ref unsure= silence= try_later=
        case $ref_is in 1) break ;; 2) silence=$(sed -n 1p "$T/unheard") try_later=$(sed -n 2p "$T/unheard") ;; *) unsure=1 ;; esac
    done 8< "$pinned_in"
    [ -n "$pin" ]
}
pin_told() {
    if [ -n "$silence" ]; then echo "whether it was pinned to $(shown "$pin") when it was installed could not be found out: $silence"
    else echo "it $([ -n "$unsure" ] && echo "may have been" || echo was) pinned to $(shown "$pin") when it was installed"; fi
}

# ---- The search. A row: "later installs stars born fork link host repo folder": later, 1 if it is asked only when nobody
# of the first is proved; born, the birthday in seconds, 0 if not known; link, 1 if SKILL.md itself links to it. ----
# where skills mostly are
USUAL="skills/N N . .claude/skills/N .agents/skills/N .agent/skills/N .openclaw/skills/N skills/engineering/N skills/.curated/N plugins/N/skills/N"
# the same for the skill in hand, a folder on a line, the root empty
usual_folders() { for d in $USUAL; do [ "$d" = . ] && echo || echo "$d"; done | sed "s/N/$skill/g"; }

# Asks everyone at once who may have the skill, keeps those that ever had this very file, and proves them by their
# history. Leaves rows in $T/proved, $T/similar (had it, not proved), $T/lost (had it, but have no such skill now) and $T/unseen
# (nobody can look into it: too many files, or they are kept under SHA-256).
# silent: a search gave no answer. $T/muted: a candidate gave none. 2: no answer, GitHub's limit of requests stopped it.
search() {   # search FILE
    silent=; for f in proved similar lost unseen muted; do : > "$T/$f"; done
    [ -r "$1" ] && ! textless "$1" || return 0   # nobody can be proved for a text that cannot be read, or that is none
    wanted=$(hashes "$1" | paste -sd'|' -); cp "$1" "$T/want.a"; tr -d '\r' < "$1" > "$T/want.b"
    candidates "$1"
    for later in 0 1; do
        grep "^$later " "$T/named" > "$T/found"
        had_it || return 2
        # there may be dozens, and each can cost several of the 60 requests
        [ $later = 0 ] || { first_five < "$T/maybe" > "$T/part"; mv "$T/part" "$T/maybe"; }
        read_ahead && sift || return 2
        [ ! -s "$T/proved" ] || break
    done
}
# No answer is not a no. Whoever has the file, by the quick question, leaves the search only as proved, similar, lost, unseen or muted.
mute() { [ -n "$silent" ] || { silent=1 silent_host=$host silent_limit=$limit; }; }   # a search: whoever it knows is not known here, so nobody can be chosen
hush() { echo "${limit:--} $1" >> "$T/muted"; limit=; }   # hush ROW: this candidate alone. Whether it matters is for the choice to say (in_the_way)
# in_the_way [MINUTES|all]: may one of those that gave no answer be the author? With MINUTES not if it is too young to be chosen, answer or
# not, nor if its host made it after the chosen one had both the version and the folder, so many minutes ago; an hour is left, because the
# log counts back from the moment it is asked, which is later than now. A fork's parent is not known, and a link counts for itself. Sets
# host and limit. 1: none
in_the_way() {
    awk -v s="$1" -v now="$now" -v month=$MONTH '
        s == "all" || $7 || $6 || !$5 || (s != "" && $5 < now - month && (now - $5) / 60 >= s - 60) { print; exit }
    ' "$T/muted" > "$T/part"
    [ -s "$T/part" ] && read -r limit _ _ _ _ _ _ host _ < "$T/part" || return 1
    [ "$limit" != - ] || limit=
}
candidates() {   # into $T/named, whoever may have it: three searches by name, the links in FILE, the repositories at hand
    # What the searches by name have said of this skill is not asked again, for another copy of it neither.
    [ -z "$now" ] || last_now=$now
    now= asked=$T/asked.$skill; mkdir -p "$asked"; [ -f "$asked/codes" ] && known_already=1 || known_already=
    rm -f "$T/cat" "$T/gh" "$T/gl"; for f in cat gh gl codes; do [ ! -f "$asked/$f" ] || cp "$asked/$f" "$T/$f"; done
    for try in 1 2; do
        [ -z "$known_already" ] || break
        rm -f "$T/cat" "$T/gh" "$T/gl"
        echo "cat skills.sh/api/search?q=$skill&limit=100
gh api.github.com/search/repositories?q=$skill+in:name&per_page=30
gl gitlab.com/api/v4/projects?search=$skill&per_page=30&order_by=star_count" > "$T/get"
        # GitHub takes ten searches a minute: a place that refused may know the skill. GitLab is left out if it does not answer: it
        # refuses whole networks for hours, and few skills are there.
        many 3 -m 20; grep -v ' gl ' "$T/codes" | any_line -e '^403' -e '^429' && [ -n "$patient" ] && [ $try = 1 ] || break
        sleep 61
    done
    limit=   # whose refusal counts is said below: that of GitLab, which is left out, does not
    for f in cat gh gl codes; do [ ! -f "$T/$f" ] || cp "$T/$f" "$asked/$f"; done
    [ -f "$T/gl" ] || : > "$T/gl"
    while read -r f host until; do
        [ ! -f "$T/$f" ] || continue
        : > "$T/$f"; limit=; ! grep " $f " "$T/codes" | any_line -e '^403' -e '^429' || limit=$until; mute
    done <<END
cat skills.sh 0
gh github.com $(($(date +%s) + 60))
END
    json 'name installs source' < "$T/cat" | awk -F'\t' -v n="$skill" 'tolower($1) == tolower(n) { print $2 + 0, $3 }' | sort -k1,1nr > "$T/by.cat"
    json 'stargazers_count created_at fork full_name' < "$T/gh" | born > "$T/by.gh"
    json 'star_count created_at path_with_namespace' < "$T/gl" | awk -F'\t' '{ print $1 "\t" $2 "\tfalse\t" $3 }' | born > "$T/by.gl"
    grep -oE 'https?://(www\.)?(github\.com|gitlab\.com|codeberg\.org)/[A-Za-z0-9._/-]+' "$1" | sed 's,^[a-z]*://,,; s,^www\.,,; s,/-/.*,,' |
        awk -F/ 'NF > 2 {
            r = $2 "/" $3
            if ($1 == "gitlab.com") for (i = 4; i <= NF; i++) if ($i != "") r = r "/" $i
            sub(/\.+$/, "", r); sub(/\.git$/, "", r); print $1, r
        }' | awk '!was[$0]++' | first_line 20 > "$T/by.link"
    # A repository read for another skill may have this very file: no search names it, but it is at hand.
    at_hand > "$T/by.hand"; cp "$T/by.hand" "$asked/hand.${wanted%%|*}"
    # The stars and the birthday of those that are not known yet, up to 40 with one request, which is not one of the 60.
    { grep -h '^github.com ' "$T/by.link" "$T/by.hand" | cut -d' ' -f2; cut -d' ' -f2 "$T/by.cat"; } | grep -E '^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$' |
        awk 'FILENAME == ARGV[1] { was[tolower($4)] = 1; next } !was[tolower($1)]++' "$T/by.gh" - | first_line 40 > "$T/ask"
    : > "$T/by.more"; ! cmp -s "$T/ask" "$asked/ask" || cp "$asked/more" "$T/by.more"
    for try in 1 2; do
        [ -s "$T/ask" ] && [ ! -s "$T/by.more" ] || break
        web "$T/page" "api.github.com/search/repositories?q=$(sed 's/^/repo:/' "$T/ask" | paste -sd+ -)+fork:true&per_page=100"
        now=$(seconds_of "$(header date)") now_here=$(date +%s)
        case $code in
            200) json 'stargazers_count created_at fork full_name' < "$T/page" | born > "$T/by.more"
                cp "$T/by.more" "$asked/more"; cp "$T/ask" "$asked/ask"; break ;;
            422) break ;;
        esac
        [ -n "$limit" ] && [ -n "$patient" ] && [ $try = 1 ] || { host=github.com; mute; break; }
        sleep 61
    done
    awk '
        function add(h, r, i, link, first) {
            k = tolower(h "/" r); if (r !~ /^[A-Za-z0-9._-]+\/[A-Za-z0-9._\/-]*[A-Za-z0-9._-]$/) return
            if (!(k in repo)) { host[k] = h; repo[k] = r; order[++n] = k }
            installs[k] += i; if (link) linked[k] = 1; if (first) now[k] = 1
        }
        function learn(h, r) { k = tolower(h "/" r); stars[k] = $1; born[k] = $2; fork[k] = $3 }
        kind == "more" { learn("github.com", $4) }
        kind == "gh" { learn("github.com", $4); add("github.com", $4, 0, 0, FNR <= 5) }
        kind == "gl" { learn("gitlab.com", $4); add("gitlab.com", $4, 0, 0, FNR <= 5) }
        kind == "link" { add($1, $2, 0, 1, 1) }
        kind == "hand" { add($1, $2, 0, 0, 1) }
        kind == "cat" { add("github.com", $2, $1, 0, 0) }
        END {
            for (j = 1; j <= n; j++) {
                k = order[j]
                print !(k in now), installs[k] + 0, stars[k] + 0, born[k] + 0, fork[k] + 0, linked[k] + 0, host[k], repo[k]
            }
        }' kind=more "$T/by.more" kind=gh "$T/by.gh" kind=gl "$T/by.gl" kind=link "$T/by.link" kind=hand "$T/by.hand" kind=cat "$T/by.cat" |
        sort -k2,2nr -k8 > "$T/part"
    awk '$2 > 0' "$T/part" | first_five | awk 'FILENAME == ARGV[1] { front[$7, $8] = 1; next } ($7, $8) in front { $1 = 0 } { print }' - "$T/part" > "$T/named"
}
# the repositories read so far that have the wanted file
at_hand() { for f in "$T"/tree.*.at; do [ ! -f "$f" ] || ! grep -qE "^[0-9]+ ($wanted) (.*/)?SKILL\.md$" "${f%.at}" || cut -d' ' -f2- "$f"; done; }
# of the rows read in the first five by installs, by stars and by age: by installs alone, five copies with bought installs would push the
# author out before any comparison
first_five() {
    awk 'function worth(v, i) { return v == 1 ? installs[i] : v == 2 ? stars[i] : born[i] ? 9999999999 - born[i] : 0 }
        { row[NR] = $0; installs[NR] = $2; stars[NR] = $3; born[NR] = $4 }
        END {
            for (v = 1; v <= 3; v++) {
                split("", taken)
                for (j = 0; j < 5; j++) {
                    b = 0; for (i = 1; i <= NR; i++) if (!(i in taken) && (!b || worth(v, i) > worth(v, b))) b = i
                    if (!b) break
                    taken[b] = chosen[b] = 1
                }
            }
            for (i = 1; i <= NR; i++) if (i in chosen) print row[i]
        }'
}
born() { awk -F'\t' "$SECS"'{ print $1 + 0, secs($2), ($3 == "true") + 0, $4 }'; }
had_it() {   # which of $T/found have a file that is wanted? Into $T/maybe. 2: no answer, GitHub refuses
    # The no is certain, the yes is not: GitHub keeps a repository's files together with those of its forks.
    : > "$T/yes"; : >> "$T/sha256"
    printf '%s\n' "$wanted" | tr '|' '\n' > "$T/hashes"
    while read -r h <&6; do
        asks_git=$(printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$h")   # not in a file: see ask_git
        n=100000; rm -f "${T:?}"/v1*
        while read -r _ _ _ _ _ _ host repo; do n=$((n + 1)); echo "v$n $host/$repo.git/git-upload-pack"; done < "$T/found" > "$T/get"
        many 20 -m 30 -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' --data-binary "$asks_git"
        n=100000; while read -r row; do n=$((n + 1)); head -c 64 "$T/v$n" 2>/dev/null | any_line -a PACK && echo "$row"; done < "$T/found" >> "$T/yes"
        grep '^4' "$T/codes" > "$T/refused"
        while read -r code v u; do
            u=${u%.git/*}; ! grep -qxF "$u" "$T/sha256" || continue
            [ "$code" = 429 ] || ! no_repository "$u" || continue
            limit_of "$v"; host=${u%%/*}; u=${u#*/}; [ "$host" != github.com ] || return 2
            # Left out, as GitLab's search is; but not one that SKILL.md links to, or that is known to have the file.
            ! grep -qixF "$host $u" "$T/by.link" "$T/by.hand" || hush "$(grep -F " $host $u" "$T/found" | R=$u awk '$8 == ENVIRON["R"]')"; limit=
        done < "$T/refused"
        # One that keeps its files under SHA-256 answers with nothing: it cannot be asked for a hash of ours. See below.
        grep '^001' "$T/codes" | while read -r _ _ u; do other_format "${u%.git/*}"; done
        awk 'FILENAME == ARGV[1] { not_ours[$0]; next }
            FILENAME == ARGV[2] { if ($1 !~ /^[24]/) { sub(/\.git\/git-upload-pack$/, "", $3); if (!($3 in not_ours)) no[$3] = 1 } next }
            ($7 "/" $8) in no' "$T/sha256" "$T/codes" "$T/found" > "$T/still"
        while read -r row; do limit=; hush "$row"; done < "$T/still"
    done 6< "$T/hashes"
    limit=   # whoever refused and is not there, or is left out, is no reason for anything
    # Whether one under SHA-256 has the file nobody can tell: it may be the author's.
    awk 'FILENAME == ARGV[1] { its[$0]; next } ($7 "/" $8) in its' "$T/sha256" "$T/found" >> "$T/unseen"
    sort -u "$T/yes" | sort -k2,2nr -k8 > "$T/maybe"
}
# Reads the first part of the history of all of $T/maybe at once, where the skill is in a usual folder: so nothing of it is
# counted, and it takes seconds. Whoever is left out here is asked one by one by locate and proved. Of a branch made anew it may read
# texts younger than the wait: they are hashed and thrown away.
read_ahead() {
    : > "$T/places"; n=${want_days:-$WAIT} at=HEAD; [ "$n" -eq 0 ] || at=HEAD%40%7B$n.days.ago%7D
    clock "$T/maybe" || {   # nobody tells the time, so none of them can be looked into
        asked_last=$host limit_there=$limit
        while read -r row; do
            take "$row"; limit=; [ "$host" = github.com ] || [ "$host" != "$asked_last" ] || limit=$limit_there; hush "$row"
        done < "$T/maybe"
        : > "$T/maybe"; return 0
    }
    awk -v t=$((now - n * 86400 - 3600)) '$7 == "github.com" && $4 && $4 < t { print 1000 + NR, $8 }' "$T/maybe" > "$T/ahead"
    k=100000; rm -f "${T:?}"/v1* "${T:?}"/a1*; : > "$T/map"; usual_folders > "$T/usual"
    while read -r i repo; do while IFS= read -r d; do
        k=$((k + 1))
        echo "v$k raw.githubusercontent.com/$repo/$at/${d:+$d/}SKILL.md"; echo "v$k $i $repo $d" >> "$T/map"
    done < "$T/usual"; done < "$T/ahead" > "$T/get"
    many 20; blobs > "$T/blobs"
    # The very file, wherever it is; else every folder of the skill's name: there may be several, each with its own text.
    awk -v w="|$wanted|" 'FILENAME == ARGV[1] { h[$1] = $2; next } !($1 in h) { next } { exact = index(w, "|" h[$1] "|") > 0; if (!exact && $4 == "") next }
        exact { if (!sure[$2]++) row[$2] = $2 " " $3 " " $4 "\n"; next }
        !sure[$2] { row[$2] = row[$2] $2 " " $3 " " $4 "\n" }
        END { for (i in row) printf "%s", row[i] }' "$T/blobs" "$T/map" |
        awk '{ i = $1; sub(/^[^ ]* /, ""); print i "_" NR, $0 }' > "$T/ahead"
    while read -r i repo d; do echo "a$i github.com/$repo/commits/$at/${d:+$d/}SKILL.md.atom"; done < "$T/ahead" > "$T/get"
    many 10
    k=100000; rm -f "${T:?}"/v1*; : > "$T/map"
    while read -r i repo d; do
        [ -f "$T/a$i" ] || continue
        feed "$T/a$i" > "$T/a$i.c"
        while read -r at when; do
            k=$((k + 1)); echo "v$k raw.githubusercontent.com/$repo/$at/${d:+$d/}SKILL.md"; echo "v$k $i $at $when" >> "$T/map"
        done < "$T/a$i.c"
    done < "$T/ahead" > "$T/get"
    many 20; unanswered | awk '{ split($3, p, "/"); print p[2] "/" p[3] }' > "$T/bad"; blobs > "$T/blobs"
    host=github.com
    while read -r i repo path; do
        [ -s "$T/a$i.c" ] && ! grep -qxF "$repo" "$T/bad" || continue
        echo "$repo $path" >> "$T/places"; past=$(past_of); [ ! -f "$past" ] || continue
        F=$path awk -v i="$i" 'FILENAME == ARGV[1] { h[$1] = $2; next }
            $2 == i { print (($1 in h) ? h[$1] : "-"), $3, $4, ENVIRON["F"] }' "$T/blobs" "$T/map" > "$past"
        tail -n 1 "$past" > "$past.first"
        [ "$(wc -l < "$past")" -lt 20 ] || echo "more $(tail -n 1 "$past" | cut -d' ' -f2) $path" > "$past.next"
    done < "$T/ahead"
    limit=   # whoever was refused here is asked again one by one
}
sift() {   # proves those of $T/maybe. 2: no answer, GitHub's limit of requests stopped it; that of another host silences the one that was asked
    while read -r row <&3; do
        take "$row"; limit=
        hit=; while [ "$host" = github.com ] && [ -z "$hit" ] && read -r r path <&7; do
            [ "$r" != "$repo" ] || { past=$(past_of); in_past "$wanted"; }
        done 7< "$T/places"
        [ -z "$hit" ] || { echo "$row $path" >> "$T/proved"; continue; }
        path=; locate "$wanted"
        case $? in
            1) echo "$row" >> "$T/lost"; continue ;;
            2) [ -z "$limit" ] || [ "$host" != github.com ] || return 2; hush "$row"; continue ;;
            3) echo "$row" >> "$T/unseen"; continue ;;
        esac
        if [ "$born" -gt $((now - MONTH)) ]; then   # too young to be chosen, so its history is not worth counted requests: is the file there now?
            # One that SKILL.md links to is not passed over, even if it may only have had the file: it keeps others from being chosen.
            if [ "$link" = 1 ] || P="${path:+$path/}SKILL.md" awk -v w="|$wanted|" '
                substr($0, 49) == ENVIRON["P"] && index(w, "|" $2 "|") { yes = 1 } END { exit !yes }' "$T/all"
            then
                f=proved
            else
                f=similar
            fi
            echo "$row $path" >> "$T/$f"; continue
        fi
        proved "$wanted"; proof_is=$?; [ $proof_is != 1 ] || { other_folders "$wanted"; proof_is=$?; }
        case $proof_is in
            0) echo "$row $path" >> "$T/proved" ;;
            1) echo "$row $path" >> "$T/similar" ;;
            2) [ -z "$limit" ] || [ "$host" != github.com ] || return 2; hush "$row" ;;
        esac
    done 3< "$T/maybe"
}
# other_folders HASHES: does the repository of $T/all keep the skill in other folders of its name too, or is it at the root, whose name is the
# repository's, and had one of them this text? Sets path and hit. 1: no, 2: no answer
other_folders() {
    main_folder=$path
    ranked "$T/all" "$1" '' "/$path" > "$T/ranked"
    { grep '^[13] ' "$T/ranked" | first_line 5; grep '^4 1 /$' "$T/ranked"; } | cut -d' ' -f3- | cut -c2- > "$T/others"
    while IFS= read -r path <&7; do
        past=$(past_of); [ -f "$past" ] || { begin && further "$1"; [ $? != 2 ] || return 2; }
        ! in_past "$1" || return 0
    done 7< "$T/others"
    path=$main_folder; return 1
}
clock() {   # clock FILE of rows: sets now, by the clock of a host: this machine's may be wrong. 1: none of the first three answers
    [ -z "$now" ] && [ -s "$1" ] || return 0
    { grep ' github\.com ' "$1"; grep -v ' github\.com ' "$1"; } | first_line 3 > "$T/clocks"   # GitLab may refuse for hours
    while read -r row <&8; do take "$row"; ! refs || { now=$host_now now_here=$(date +%s); return 0; }; done 8< "$T/clocks"
    return 1
}
take() {   # take ROW: makes it the source
    read -r _ installs stars born fork link host repo path <<END
$1
END
    id= created= branch= commit= host_now=
}

# ---- The choice among the proved sources. Whoever was the first to show this very version of SKILL.md, if the same
# owner has the oldest folder of the skill too and has had it for 30 days, all by the host's own log. Installs, stars and the
# dates of commits decide nothing: they are bought or written at will. What SKILL.md links to does not decide either: the author
# may have another name now, and the old one be a stranger's. But if that is somebody else, nobody is chosen.
# Works on the lines of $T/pool, by their numbers. Whatever keeps it from choosing says so in doubt, a sentence for whoever has to
# choose then. ----
choose() {   # sets the source and reason. 1: nobody, a person has to choose, doubt says why, 2: no answer
    reason= forks=0
    while :; do
        untold= fork_won=; by_log; case $? in 0) return 0 ;; 2) [ -n "$untold" ] || { doubt=; return 2; } ;; esac
        # A fork gives way to its parent: one that would be chosen, and those that may keep the others from it.
        [ -n "$fork_won" ] || [ -s "$T/hidden" ] || [ $forks -ge 5 ] || fork_won=$(awk -v t=$((${now:-0} - MONTH)) '$5 == 1 && $4 < t' "$T/proved" | first_line)
        [ -n "$fork_won" ] || { ! in_the_way all || return 2; had_first; return 1; }   # then whoever gave no answer may be the author
        forks=$((forks + 1)); give_way "$fork_won" || return 2
    done
}
by_log() {
    doubt=
    [ -z "$silent" ] || { host=$silent_host limit=$silent_limit; return 2; }
    ! in_the_way || return 2
    awk -v t=$((${now:-0} - MONTH)) '$6 || $4 < t' "$T/unseen" > "$T/hidden"   # those that may be the source
    [ -s "$T/proved" ] && [ ! -s "$T/hidden" ] || return 1
    settled "$T/proved" || return $?
    for try in 1 2 3; do first_fork; case $? in 0) settled "$T/proved" || return $? ;; 1) break ;; *) return 2 ;; esac; done
    cp "$T/proved" "$T/pool"; clock "$T/pool" || return 2
    awk -v t=$((now - MONTH)) '$4 < t' "$T/pool" > "$T/part"; mv "$T/part" "$T/pool"
    : > "$T/followed"; : > "$T/branches"; : > "$T/remade"
    tries=0; while [ $tries -lt 6 ]; do tries=$((tries + 1))
        doubt="None of those that have it now has had it for 30 days."
        [ -s "$T/pool" ] || return 1
        # Had they the folder 30 days ago, and is it in the first state that the log knows?
        awk '{ print NR, 43200, "month"; print NR, 14398560, "start" }' "$T/pool" > "$T/questions"
        had_then || { pass_over && continue; untold_by_log; return 2; }
        awk '$2 == "month" && $3 { print $1 }' "$T/told" > "$T/month"; grep ' start ' "$T/told" > "$T/start"
        a= b= since_a=0
        if [ "$(wc -l < "$T/month")" -eq 1 ] && [ "$(wc -l < "$T/pool")" -eq 1 ] && [ ! -s "$T/remade" ] && [ ! -s "$T/muted" ]; then a=1 b=1
        elif [ -s "$T/month" ]; then
            untold_by_log
            first_of version; case $? in 0) a=$held since_a=$since ;; 2) pass_over && continue; return 2 ;; esac
            first_of folder; case $? in 0) b=$held since_b=$since ;; 2) pass_over && continue; return 2 ;; esac
            [ -n "$a" ] && [ -n "$b" ] || return 1
        fi
        follow; case $? in 0) continue ;; 2) return 2 ;; esac
        [ -n "$a" ] || return 1
        untold_by_log
        fork_won=$(sed -n "${a}p;${b}p" "$T/pool" | awk '$5 == 1' | first_line)
        [ -z "$fork_won" ] || return 1
        young_branch "$a" 2 || { [ $? = 1 ] && continue; return 2; }
        young_branch "$b" 1 || { [ $? = 1 ] && continue; return 2; }
        [ "$(owner_of "$a")" = "$(owner_of "$b")" ] ||
            { doubt="$(named_in "$a") was the first to publish this version, but $(named_in "$b") has had the skill the longest."; return 1; }
        # Of all, the young ones too: they are not in the pool.
        awk '$6' "$T/proved" > "$T/part"; owners < "$T/part" > "$T/linked"; [ ! -s "$T/linked" ] || owner_of "$a" | any_line -xFf "$T/linked" ||
            { doubt="Your copy links to $(take "$(head -n 1 "$T/part")"; label), but $(named_in "$a") was the first to publish this version."; return 1; }
        # Whose main branch was made anew may be the author: of the time before it the log does not tell.
        O=$(owner_of "$a") awk -v s="$since_a" '$1 > s && $2 != ENVIRON["O"] { yes = 1 } END { exit yes }' "$T/remade" ||
            { doubt="One of them has begun its history anew, so nobody can tell who was the first to publish this version."; return 1; }
        if [ -s "$T/muted" ]; then
            ! in_the_way || return 2
            [ "$since_a" -lt "$since_b" ] || since_a=$since_b   # the later of the two
            # the computer may have slept meanwhile
            { ! in_the_way "$since_a" || was_before "$a" "$b"; } && now_holds || { in_the_way "$since_a" || in_the_way all; return 2; }
        fi
        winner=$(sed -n "${a}p" "$T/pool")
        echo "$winner" > "$T/those"; gone_before "$T/those" "$since_a"; case $? in 0) ;; 2) return 2 ;; *) return 1 ;; esac
        take "$winner"; reason="the first to publish this version, and has had the skill the longest"; return 0
    done
    return 1
}
untold_by_log() { doubt="The site's own log does not tell who was the first to publish this version."; }
named_in() { (take "$(sed -n "${1}p" "$T/pool")"; label); }   # named_in NUMBER, of $T/pool
# Nobody is chosen. If somebody had this version before all of them and has it no more, that is what a person has to know first
had_first() {
    [ -s "$T/proved" ] && [ -n "$now" ] || return 0
    doubt_before=$doubt; gone_before "$T/proved"; [ $? = 1 ] || doubt=$doubt_before limit=
}
# gone_before ROWS [MINUTES]: had somebody else this very version before those of ROWS, a file: the one that would be chosen, or all that are proved, and
# has it no more? Its author may have removed the skill or moved it to another repository, and whoever has it now may be anybody: then a person chooses.
# Asked are those that had the file by the quick question but are not proved, in the folders where skills mostly are and in those of the proved ones,
# which is not counted. MINUTES: for so long the chosen one has had the version, 0 if that was not asked; without it, if nobody is chosen, no counted
# question is asked only to name somebody. 1: yes, 2: no answer, 3: nobody can tell. doubt says it
gone_before() {
    owners < "$1" > "$T/its_owner"; those=$(wc -l < "$1") not_asked= has_had=${2:-0}
    cut -d' ' -f1-8 "$T/lost" "$T/similar" | awk 'FILENAME == ARGV[1] { its[$0]; next }
        { o = $8; sub(/\/.*/, "", o) } !(tolower($7 "/" o) in its)' "$T/its_owner" - > "$T/gone.all"
    [ -s "$T/gone.all" ] || return 0
    if [ "$2" = 0 ]; then   # whoever was made later was not before it
        cp "$1" "$T/pool"; echo 1 > "$T/month"; first_of version && has_had=$since || has_had=0; untold= limit=
    fi
    awk -v s="$has_had" -v now="$now" '!s || !$4 || (now - $4) / 60 > s' "$T/gone.all" > "$T/part"; mv "$T/part" "$T/gone.all"
    [ -s "$T/gone.all" ] || return 0
    first_five < "$T/gone.all" > "$T/gone"; ! more_than "$T/gone" "$T/gone.all" || not_asked=1
    { usual_folders; cut -d' ' -f9- "$T/proved"; } | awk '!was[$0]++' > "$T/usual"
    n=100000; rm -f "${T:?}"/v1*; : > "$T/map"
    while read -r row <&3; do
        take "$row"
        while IFS= read -r path; do n=$((n + 1)); echo "v$n $(changes_page "${path:+$path/}SKILL.md")"; echo "v$n $row $path" >> "$T/map"; done < "$T/usual"
    done 3< "$T/gone" > "$T/get"
    many 10; bad=$(first_bad)
    if [ -n "$bad" ]; then
        host=${bad##* }; host=${host%%/*}; return 2
    fi
    while read -r v row; do ! has_changes "$T/$v" || echo "$row"; done < "$T/map" > "$T/gone_from"
    cat "$1" > "$T/joint"
    join_gone || return 2
    [ -z "$2" ] || { unusual_places "$1" && join_gone; } || return 2
    settled "$T/joint" || return 2
    if [ "$(wc -l < "$T/joint")" -gt "$those" ]; then
        cp "$T/joint" "$T/pool"; seq_of "$T/pool" > "$T/month"
        b=; follow; [ $? != 2 ] || return 2   # where the folder was before counts for all of them, as above
        first_of version; case $? in 2) return 2 ;; 0) [ "$held" -le "$those" ] || {
            doubt="$(named_in "$held") was the first to publish this version, but does not have it any more."; return 1; } ;;
        *) doubt="$(named_in $((those + 1))) has published this version too, but does not have it any more, and the site's own log does not tell who was the first."
            return 3 ;; esac
    fi
    [ -n "$not_asked" ] || return 0
    doubt="Many others may have published this version before: they could not all be asked."; return 3
}
more_than() {   # more_than FILE FILE of rows: has the second one more, that is no fork?
    awk 'FILENAME == ARGV[1] { in_it[$0]; next } !($0 in in_it) && !$5 { yes = 1 } END { exit !yes }' "$1" "$2"
}
join_gone() {   # those of $T/gone_from that had it there, to $T/joint, each repository once. 2: no answer
    while read -r row <&3; do
        take "$row"; ! grep -qF " $host $repo " "$T/joint" || continue
        had_there "$wanted"; case $? in 0) echo "$row" >> "$T/joint" ;; 2) return 2 ;; esac
    done 3< "$T/gone_from"
}
changes_page() {   # changes_page FILE: the address that tells whether there has ever been such a file in the source. At GitHub it is not counted
    f=$(encode "$1"); case $host in
        github.com) echo "github.com/$repo/commits/HEAD/$f.atom" ;;
        gitlab.com) echo "$(api)/repository/commits?ref_name=HEAD&path=$f&per_page=1&page=1" ;;
        *) echo "$(api)/commits?sha=HEAD&path=$f&limit=1&page=1&stat=false&files=false&verification=false" ;;
    esac
}
has_changes() { grep -qE 'Commit/|"(sha|id)"' "$1" 2>/dev/null; }   # has_changes ANSWER to that
# unusual_places ROWS: of those that are asked and are not in $T/joint yet, where was it when the first of ROWS got it? Into $T/gone_from. A
# counted question for each, so only three are asked, and forks last: they pass for having it if a relative has. not_asked: another one has not been
# asked. 2: no answer
unusual_places() {
    cp "$1" "$T/pool"; minutes_then=$(seq_of "$T/pool" | claims version | cut -d' ' -f2 | sort -rn | first_line)
    awk 'FILENAME == ARGV[1] { had[$7, $8]; next } !(($7, $8) in had)' "$T/joint" "$T/gone" > "$T/part"
    { awk '$7 == "github.com" && !$5' "$T/part"; awk '$7 == "github.com" && $5' "$T/part"; } | first_line 3 > "$T/elsewhere"
    ! more_than "$T/elsewhere" "$T/part" || not_asked=1
    while read -r row <&3; do
        take "$row"; web "$T/feed" "github.com/$repo/commits/HEAD%40%7B${minutes_then:-0}.minutes.ago%7D.atom" || { [ "$code" = 404 ] && continue; return 2; }
        commit_then=$(first_commit "$T/feed"); [ -n "$commit_then" ] || continue
        list "$commit_then" '' "$T/then"; case $? in 1) continue ;; 2) [ -n "$cut_short" ] || return 2 ;; esac
        ! likeliest "$T/then" "$wanted" || echo "$row $likely"
    done 3< "$T/elsewhere" > "$T/gone_from"
}
had_there() {   # had_there HASHES: as proved, but only in this very folder, which may be gone
    past=$(past_of); [ -f "$past" ] || begin || return 2
    while ! in_past "$1" && [ -s "$past.next" ]; do further "$1"; [ $? != 2 ] || return 2; done
    [ -n "$hit" ]
}
pass_over() {   # one of $T/pool on another host than GitHub gave no answer, shy: it goes over to those that gave none. 1: it was not so
    [ -n "$shy" ] && [ -z "$untold" ] || return 1
    hush "$(sed -n "${shy}p" "$T/pool")"; sed "${shy}d" "$T/pool" > "$T/part"; mv "$T/part" "$T/pool"; tries=$((tries - 1))
}
owners() { awk '{ sub(/\/.*/, "", $8); print tolower($7 "/" $8) }'; }
owner_of() { sed -n "${1}p" "$T/pool" | owners; }
settled() {   # settled FILE of rows: gives those without a birthday theirs, and each repository one row. 2: no answer
    : > "$T/part"
    while read -r row <&4; do
        take "$row"
        if [ "$born" = 0 ]; then
            old_name=$repo; about known; case $? in 1) continue ;; 2) return 2 ;; esac
            new=$(past_of)   # it may have another name now, and what was read of it stands under the old one
            born=$(echo "$created" | awk "$SECS"'{ print secs($0) }')
            row=$(echo "$row" | B=$born R=$repo F=$forked awk '{ $4 = ENVIRON["B"]; $8 = ENVIRON["R"]; if (ENVIRON["F"] == "true" && !$5) $5 = 1; print }')
            [ "$old_name" = "$repo" ] || { repo=$old_name; for x in '' .next .first .young; do [ ! -f "$(past_of)$x" ] || cp "$(past_of)$x" "$new$x"; done; }
        fi
        echo "$row" >> "$T/part"
    done 4< "$1"
    # A repository may be there under its old name too, which SKILL.md links to: the link counts for the row that is left.
    awk '{ k = tolower($7 "/" $8) } NR == FNR { linked[k] += $6; next } !was[k]++ { if (linked[k] && !$6) $6 = 1; print }' "$T/part" "$T/part" > "$1"
}
# claims version|folder: for each number read in, "number since until last", minutes ago, by the dates of commits; last: it
# is so from the first change on
claims() {
    while read -r i; do
        take "$(sed -n "${i}p" "$T/pool")"; past=$(past_of); more=; [ ! -s "$past.next" ] || more=1
        [ -f "$past" ] || { echo "$i $(((now - born) / 60)) 0 1"; continue; }   # too young to be read
        awk -v i="$i" -v w="|$wanted|" -v kind="$1" -v now="$now" -v born="$born" -v more="$more" '
            { t[NR] = $3; good[NR] = kind == "folder" || index(w, "|" $1 "|") }
            END {
                for (j = NR; j > 0 && !good[j]; j--); if (!j) exit
                s = t[j]; last = j == NR; if (last && more || s < born) s = born   # nobody can have had it before
                if (kind == "folder") j = 1; else while (j > 1 && good[j - 1]) j--
                printf "%d %d %d %d\n", i, (now - s) / 60, (j > 1 ? (now - t[j - 1]) / 60 + 2 : 0), last
            }' "$past"
    done
}
now_holds() { this_time=$(date +%s); [ $((this_time - now_here)) -lt 1800 ]; }   # is it still about now? By this machine's clock, which is good enough for that
# was_before NUMBER NUMBER, of $T/pool: had the first the version and the second the folder before any of those that gave no answer was
# made? first_of tells the moment only to within a day
was_before() {
    oldest=$(awk -v now="$now" '{ m = int((now - $5) / 60) + 60; if (m > s) s = m } END { print s }' "$T/muted")
    printf '%s %s version\n%s %s folder\n' "$1" "$oldest" "$2" "$oldest" > "$T/questions"
    had_then && awk '$3 >= ($2 == "version" ? 2 : 1) { n++ } END { exit n != 2 }' "$T/told"
}
# Sets held, a number, and since, for how many minutes it has had it at least. The dates of commits say where to look, the log
# whether it is true: all are asked at a day after the oldest claim, then that day is narrowed down among those who had it.
# "This version or a later one" is not enough, it can be forged: so a version is asked for while it was the present one.
first_of() {   # first_of version|folder, among $T/month. 1: the log confirms nobody, or two are equal, 2: no answer
    claims "$1" < "$T/month" > "$T/claims"; need=1 sure=44640; [ "$1" = folder ] || need=2 sure=0   # at the last they had it for certain
    # Nothing younger than the wait is read, unless the copy at hand is itself so young.
    least=$(awk -v w=$((${want_days:-$WAIT} * 1440)) '$2 < w { w = 0 } END { print w }' "$T/claims"); [ $sure -gt "$least" ] || sure=$least
    held= hi= ; : > "$T/held"
    for t in $({ cut -d' ' -f2 "$T/claims"; echo $sure; } | sort -rnu); do
        lo=$((t - 1440)); [ $lo -gt "$least" ] || lo=$least; [ -z "$hi" ] || [ $lo -lt "$hi" ] || continue
        awk -v lo=$lo '{ print $1, (lo > $3 ? lo : $3), lo }' "$T/claims" > "$T/questions"; had_then || return 2
        awk -v need=$need '$3 >= need { print $1 }' "$T/told" > "$T/held"
        # One that was replaced may have stood there at another time than between the dates of the two commits, as after a rewritten history.
        awk -v lo=$lo -v hi="$hi" 'FILENAME == ARGV[1] { had[$1] = 1; next }
            !($1 in had) && $3 > lo && $2 >= lo && (hi == "" || $2 < hi) {
                for (j = 1; j < 8; j++) { p = $3 + int(($2 - $3) * j / 8); if (p > $3) print $1, p, p }
            }' "$T/held" "$T/claims" > "$T/questions"
        if [ -s "$T/questions" ]; then had_then || return 2; awk -v need=$need '$3 >= need && !was[$1]++ { print $1 }' "$T/told" >> "$T/held"; fi
        [ ! -s "$T/held" ] || break
        hi=$lo
    done
    [ -s "$T/held" ] || return 1
    hi=${hi:-$((t + 144))}
    while [ "$(while read -r i; do if [ "$1" = folder ]; then owner_of "$i"; else echo "$i"; fi; done < "$T/held" | sort -u | wc -l)" -gt 1 ]; do
        # Two repositories of one owner may well get it at the same minute.
        [ $((hi - lo)) -gt 2 ] || { [ "$(while read -r i; do owner_of "$i"; done < "$T/held" | sort -u | wc -l)" -eq 1 ] && break; return 1; }
        awk -v lo=$lo -v hi="$hi" 'NR == FNR { in_it[$1] = 1; next }
            $1 in in_it {
                was = -1
                for (j = 1; j < 8; j++) { p = lo + int((hi - lo) * j / 8); if (p > lo && p != was) print $1, (p > $3 ? p : $3), p; was = p }
            }' "$T/held" "$T/claims" > "$T/questions"
        had_then || return 2
        best=$(awk -v need=$need '$3 >= need && $2 > m { m = $2 } END { print m + 0 }' "$T/told")
        if [ "$best" -gt 0 ]; then awk -v need=$need -v m="$best" '$3 >= need && $2 == m { print $1 }' "$T/told" > "$T/held"; fi
        next=$(cut -d' ' -f3 "$T/questions" | sort -nu | awk -v m="$best" '$1 > m && !found++')
        hi=${next:-$hi}; [ "$best" -eq 0 ] || lo=$best
    done
    held=$(head -n 1 "$T/held") since=$lo
}
# for each line "number minutes point" of $T/questions "number point state" into $T/told: 2, it had this very version so many minutes ago;
# 1, another one; 0, none. 2: no answer; shy: its number, if it was not GitHub
had_then() {
    shy=; awk 'NR == FNR { row[FNR] = $0; next } { split(row[$1], r, " "); print $1, $2, $3, r[4], r[7], r[8] }' "$T/pool" "$T/questions" > "$T/asked"
    n=100000; : > "$T/map"
    while read -r i m p born host repo <&5; do
        at=HEAD%40%7B$m.minutes.ago%7D; [ "$m" -gt 0 ] || at=HEAD
        # Before its birthday a repository answers with its first state.
        if [ "$p" != start ]; then [ $((now - m * 60)) -gt "$born" ] || continue; elif [ "$host" = gitlab.com ]; then continue; fi
        if [ "$host" = gitlab.com ]; then id= branch=
            # its list of pushes tells nothing
            if [ "$p" = month ]; then pushed "$now" || { shy=$i; return 2; }; [ -n "$logged" ] || { untold=1; return 2; }; fi
            pushed $((now - m * 60)) || { shy=$i; return 2; }; at=$logged; [ -z "$gave_up" ] || { untold=1; return 2; }; [ -n "$at" ] || continue; fi
        path=$(sed -n "${i}p" "$T/pool" | cut -d' ' -f9-)
        { echo "$path"; cut -d' ' -f4- "$(past_of)" 2>/dev/null; } | sort -u > "$T/folders"
        while IFS= read -r d; do n=$((n + 1)); echo "v$n $(raw "$at" "${d:+$d/}SKILL.md")"; echo "v$n $i $p" >> "$T/map"; done < "$T/folders"
    done 5< "$T/asked" > "$T/wish"
    rm -f "${T:?}"/v1*; cp "$T/wish" "$T/get"; many 20 -m 30
    bad=$(first_bad)
    if [ -n "$bad" ]; then
        u=${bad##* }; host=${u%%/*}
        case $host in raw.*) host=github.com ;; *) shy=$(echo "$bad" | awk 'NR == FNR { v = $2; next } $1 == v { print $2 }' - "$T/map") ;; esac
        return 2
    fi
    while read -r v i p; do
        s=0; if [ -f "$T/$v" ]; then s=1; if cmp -s "$T/$v" "$T/want.a" || cmp -s "$T/$v" "$T/want.b"; then s=2; fi; fi
        echo "$i $p $s"
    done < "$T/map" > "$T/states"
    awk 'FILENAME == ARGV[1] { if ($3 > s[$1, $2]) s[$1, $2] = $3; next } { print $1, $3, s[$1, $3] + 0 }' "$T/states" "$T/questions" > "$T/told"
}
# looks where the folder was before, if that can matter: only a repository older than the first one's folder can have been earlier. 0: found
# something, 1: nothing, 2: no answer
follow() {
    news=1; seq_of "$T/pool" | claims version > "$T/v"
    while read -r i since until last <&3; do
        take "$(sed -n "${i}p" "$T/pool")"; ! grep -qxF "$host/$repo" "$T/followed" || continue
        age=$(((now - born) / 60))
        if [ -n "$b" ]; then
            [ "$(owner_of "$i")" != "$(owner_of "$b")" ] || continue
            [ $age -gt "$since_b" ] || { [ "$last" = 1 ] && [ $age -gt "$since_a" ]; } || continue
        fi
        echo "$host/$repo" >> "$T/followed"; past=$(past_of); [ -f "$past" ] || continue   # too young to be read
        count=$(wc -l < "$past")
        while :; do further "$wanted"; case $? in 1) break ;; 2) return 2 ;; esac; done
        [ "$(wc -l < "$past")" -eq "$count" ] || news=0
    done 3< "$T/v"
    return $news
}
seq_of() { awk '{ print NR }' "$1"; }
# young_branch NUMBER STATE: a branch made anew answers with its first state too: is it younger than it seems? 1: yes,
# its row says so now, 2: no answer
young_branch() {
    grep -q "^$1 start [$2-2]" "$T/start" || return 0
    take "$(sed -n "${1}p" "$T/pool")"; ! grep -qxF "$host/$repo" "$T/branches" || return 0
    [ "$host" = github.com ] || { untold=1; return 2; }   # Codeberg does not say when a branch was made
    branch_born || return 2; echo "$host/$repo" >> "$T/branches"
    # GitHub's log of such things begins in March 2023, and does not name the branches that a fork was made with.
    [ -n "$branch_since" ] || { [ "$fork" = 0 ] && [ "$born" -gt 1678147200 ] && untold=1 && return 2; return 0; }
    [ "$branch_since" -gt $((born + 60)) ] || return 0
    echo "$(echo "$1" | claims version | cut -d' ' -f2) $(owner_of "$1")" >> "$T/remade"
    awk -v n="$1" -v b="$branch_since" -v t=$((now - MONTH)) 'NR == n { $4 = b } NR != n || b < t' "$T/pool" > "$T/part"; mv "$T/part" "$T/pool"
    return 1
}
# if by the dates of commits a fork had this version before every proved source that is none, it is asked for its parent: some authors are
# found only so. 1: there is none, 2: no answer
first_fork() {
    cp "$T/proved" "$T/pool"; clock "$T/pool" || return 2
    seq_of "$T/pool" | claims version |
        awk 'NR == FNR { fork[FNR] = $5 == 1; next }
            fork[$1] { if (!n || $2 > f) { f = $2; n = $1 } next }
            !any || $2 > m { m = $2; any = 1 }
            END { if (n && (!any || f > m)) print n }' "$T/pool" - > "$T/first"
    [ -s "$T/first" ] || return 1
    give_way "$(sed -n "$(cat "$T/first")p" "$T/pool")" || return 2
}
# Takes the fork out of $T/proved if its parent is proved, which comes there; else it stays, marked 2: it counts like any other. A parent that had this very
# version and has removed the skill is for gone_before.
give_way() {   # give_way ROW: a fork leaves the field to its parent, if that is proved. One that SKILL.md links to stays beside it. 2: no answer
    take "$1"; fork_name=$repo parent=
    web "$T/page" "$(api)" || [ "$code" = 404 ] || return 2
    [ "$code" = 404 ] || json '@ stargazers_count created_at fork full_name' < "$T/page" | sed -n 's/^parent	//p' | born > "$T/part"
    [ "$code" = 404 ] || ! read -r stars born fork parent < "$T/part" || grep -qi " github.com $parent\( \|$\)" "$T/proved" "$T/similar" "$T/lost" || {
        cp "$T/muted" "$T/muted.kept"; : > "$T/muted"
        echo "0 0 $stars $born $fork 0 github.com $parent" > "$T/found"; had_it && read_ahead && sift || return 2
        ! in_the_way all || return 2
        cp "$T/muted.kept" "$T/muted"
    }
    [ -n "$parent" ] && grep -qi " github.com $parent " "$T/proved" && stays= || stays=1
    R=$fork_name awk -v stays="$stays" '
        $7 == "github.com" && tolower($8) == tolower(ENVIRON["R"]) { if (!stays && !$6) next; $5 = 2 } { print }
    ' "$T/proved" > "$T/part"
    mv "$T/part" "$T/proved"
}

# ---- Folders ----
note_moved() {   # the scheduler's starts do not have a shell's variables, so the folders they name are written down: "own|also FOLDER_OF_THE_LIST NEW_PLACE"
    for m in $MOVED; do
        eval "v=\$${m%%=*}"; v=${v%/}; m=${m#*=}
        case $v in /*) ;; *) continue ;; esac
        [ "$v" != "$HOME/$m" ] && [ -d "$v" ] && [ "$(printf %s "$v" | wc -l)" -eq 0 ] || continue
        for d in $OWN_AT; do case $d in "$m"/*) echo "own $d $v/${d#"$m/"}" ;; esac; done
        for d in $ALSO_AT; do case $d in "$m"/*) echo "also $d $v/${d#"$m/"}" ;; esac; done
    done | while IFS= read -r line; do grep -qxF "$line" "$ITSELF/folders" 2>/dev/null || echo "$line" >> "$ITSELF/folders"; done
}
folders() {   # every folder that skills may be in
    for d in $SHARED $OWN_AT $ALSO_AT; do echo "$HOME/$d"; done
    sed 's/^[a-z]* [^ ]* //' "$ITSELF/folders" 2>/dev/null
}
programs() {   # every program with its folder, a line for each: "own|also<TAB>name<TAB>folder", the folder is - if it has none
    {
        printf '%s\n' "$OWN" | sed 's/^/own /'; printf '%s\n' "$ALSO" | sed 's/^/also /'
        echo moved; cat "$ITSELF/folders" 2>/dev/null
    } | grep -v ' AppData/' | awk '
        $0 == "moved" { moved = 1; next } NF < 3 { next }
        { rest = $0; sub(/^[^ ]* [^ ]* /, "", rest) }
        moved { print $1 "\t" name[$2] "\t" rest; next }
        { name[$2] = rest; print $1 "\t" rest "\t" ($2 == "-" ? "-" : ENVIRON["HOME"] "/" $2) }'
}
# is_here FOLDER/skills: has the program a folder on this computer? What lies in it does not matter: whether the program itself is here cannot be told
is_here() { [ -d "${1%/*}" ]; }
UNIVERSAL=Universal   # the shared folder, as if it was a program
# where a skill can be installed: "name<TAB>folder", the shared folder first, then of the programs that do not read it
# those that have a folder here, each once
places() {
    printf '%s\t%s\n' "$UNIVERSAL" "$HOME/$SHARED"
    programs | while IFS='	' read -r kind name place; do
        [ "$kind" = also ] || ! is_here "$place" || printf '%s\t%s\n' "$name" "$place"
    done | awk -F'\t' '!was[$1]++'
}
# match WORDS: which programs are meant? Into $T/meant "name", or "? word" for one that is none. A run of words is one name, the longest
# first; only letters and digits count
match() {
    { programs; echo; printf '%s\n' "$1" | tr ', \t' '\n\n\n'; } | awk -F'\t' -v universal="$UNIVERSAL" '
        function plain(s) { s = tolower(s); gsub(/[^a-z0-9]/, "", s); return s }
        !words && $0 == "" { words = 1; next }
        !words { k = plain($2); if (!(k in name)) name[k] = $2; next }
        /[A-Za-z0-9]/ || /[^ -~]/ { word[++n] = $0 }   # a word in other letters is no name, but must not be passed over
        END {
            name["universal"] = name["universalfolder"] = universal
            for (i = 1; i <= n; i = last + 1) {
                last = 0; s = ""; for (j = i; j <= n && plain(word[j]) != ""; j++) { s = s plain(word[j]); if (s in name) { last = j; hit = name[s] } }
                if (!last) { hit = "? " word[i]; last = i }
                if (!was[hit]++) print hit
            }
        }' > "$T/meant"
}
# the same place without the links above the home folder
straight() { case $1 in "$HOME"/*) echo "$(cd "$HOME" && pwd -P)${1#"$HOME"}" ;; *) echo "$1" ;; esac; }
in_git() {   # is it inside a git checkout? Into git_top, in which
    git_top=$1
    while [ -n "$git_top" ] && [ "$git_top" != / ]; do [ ! -e "$git_top/.git" ] || return 0; git_top=$(dirname "$git_top"); done
    return 1
}
real_path() {   # follows links; the last parts may be missing
    p=$1
    for i in 1 2 3 4 5 6 7 8; do
        [ -L "$p" ] || break
        l=$(readlink "$p"); case $l in /*) p=$l ;; *) p=$(dirname "$p")/$l ;; esac
    done
    r=$(cd "$(dirname "$p")" 2>/dev/null && pwd -P) || r=$(real_path "$(dirname "$p")")
    echo "${r%/}/$(basename "$p")"
}
# of_the_source FOLDER_OF_SKILLS [SKILL]: does it lead, by a link, into a checkout of the very repository that the skill in hand is from? Into apart: source,
# or unsure if git does not tell. Any other repository there is the person's own, and the folder is one like all others
of_the_source() {
    it_is=$(real_path "$1"); [ "$it_is" != "$(straight "$1")" ] && [ -n "$host" ] && in_git "$it_is" || return 1
    apart=source; git_works && clone_git "$git_top" remote -v > "$T/remotes" || { apart=unsure; return 0; }
    # By all the names that we know of it: what is in hand may come from an address, and the former ones stand in the state.
    its_names="$repo $renamed_from"; its_state=${2:-$skill}; names_noted="$(noted "$its_state" repo) $(noted "$its_state" renamed_from)"
    # Is it that repository? By its number; while nobody has asked for that, by any of those names.
    if [ -n "$id" ]; then [ "$(noted "$its_state" id)" = "$id" ]
    else [ "$(noted "$its_state" host)" = "$host" ] && printf '%s\n' $names_noted | any_line -ixF -e "$repo"; fi && its_names="$its_names $names_noted"
    # Whatever the host is called there: with two accounts people give it other names in the settings of ssh.
    awk -v names="$its_names" '
        BEGIN { n = split(tolower(names), name, " ") }
        { sub(/^[^\t]*\t/, ""); sub(/ \((fetch|push)\).*$/, ""); sub(/\/+$/, ""); sub(/\.git$/, ""); url = tolower($0)
          for (i = 1; i <= n; i++) {
              at = length(url) - length(name[i]); if (at > 0 && substr(url, at) ~ /^[\/:]/ && substr(url, at + 1) == name[i]) found = 1
          } }
        END { exit !found }' "$T/remotes"
}
# lies_apart REAL_FOLDER SKILL [FOLDER_OF_SKILLS]: is it left alone, for somebody develops the skill there? Into apart, why: link if it is a link out of
# the folders of skills into a checkout, or its SKILL.md is one; else as of_the_source. FOLDER_OF_SKILLS: where it was found
lies_apart() {
    apart=link; [ ! -L "$1/SKILL.md" ] || return 0
    [ ! -e "$1/.git" ] && in_git "$1" || return 1
    lies_in_one=$({ if [ -n "$3" ] && [ ! -L "$3/$2" ]; then echo "$3"; else folders; fi; } | while IFS= read -r d; do
        [ "$(real_path "$d")/$2" != "$1" ] || echo "$d"; done | first_line)
    [ -z "$lies_in_one" ] || of_the_source "$lies_in_one" "$2"
}
skills() {   # the names of all skills in the folders
    folders | while IFS= read -r d; do
        for f in "$d"/*/SKILL.md; do [ ! -f "$f" ] || { f=${f%/SKILL.md}; echo "${f##*/}"; }; done
    done | sort -fu
}
# copies_of SKILL [own] [first]: its copies, in the order of the folders. One that somebody develops behind a link only if there is no other, and never with own
copies_of() {
    folders | {
        linked_one= any_own= host=   # where the skill is from is another question: look asks it
        while IFS= read -r d; do
            [ "$3$any_own" != first1 ] && [ -f "$d/$1/SKILL.md" ] || continue
            r=$(real_path "$d/$1")
            if lies_apart "$r" "$1" "$d"; then linked_one=${linked_one:-$r}
            else echo "$r"; any_own=1; fi
        done
        [ -n "$any_own" ] || [ -z "$linked_one" ] || [ "$2" = own ] || echo "$linked_one"
    } | awk '!was[$0]++'
}
copy_of() { copies_of "$1" "${2:-any}" first; }   # copy_of SKILL [own]: the first of them
# texts_at SKILL: the hashes of all of them that prove anything, as proved takes them
texts_at() {
    all_texts=$(copies_of "$1" any | while IFS= read -r d; do textless "$d/SKILL.md" || hashes "$d/SKILL.md"; done | awk '!was[$0]++' | paste -sd'|' -)
    echo "${all_texts:-none}"
}
# shown NAME: of a file, a folder or a branch. Somebody else has chosen it, so it stays one line of a sensible length without colours or the like, and one
# that could pass for words of ours stands in quotes
shown() {
    printf %s "$1" | tr -cs ' -~' '?' | tr '"' "'" | awk '{
        if (length($0) > 120) $0 = substr($0, 1, 80) "..." substr($0, length($0) - 36)
        if ($0 !~ /^[A-Za-z0-9._\/@+~-]+$/) $0 = "\"" $0 "\""
        print }' | whole
}
named() { case $1 in ''|[.-]*|*[!A-Za-z0-9._-]*) return 1 ;; esac; }
# every_copy [SKILL]: goes over the folders once. For each copy of a skill "skill<TAB>program<TAB>folder in the program's<TAB>folder that this really is", for
# each folder of skills ".<TAB>program<TAB>folder"
every_copy() {
    { printf 'own\t%s\t%s\n' "$UNIVERSAL" "$HOME/$SHARED"; programs; } | while IFS='	' read -r _ name place; do
        [ "$place" != - ] && at=$(cd "$place" 2>/dev/null && pwd -P) || continue
        printf '.\t%s\t%s\n' "$name" "$at"
        for f in "$place"/${1:-*}/SKILL.md; do
            f=${f%/SKILL.md}; [ -f "$f/SKILL.md" ] && named "${f##*/}" || continue
            real=$at/${f##*/}; [ ! -L "$f" ] || real=$(cd "$f" && pwd -P)
            printf '%s\t%s\t%s\t%s\n' "${f##*/}" "$name" "$at/${f##*/}" "$real"
        done
    done
}
# where_they_lie [SKILL]: which programs have it, and is it updated there? Into $T/lie "skill<TAB>program<TAB>word<TAB>folder<TAB>real folder" for
# each copy. The word: there, for one that is not enabled; updated; comes, for one that is not there yet; else what lies under the name of one that
# is enabled: other, goes (as agreed, when the version has waited), stuck (only the person can put it right) or unseen. "skill<TAB>.<TAB>enabled" for each
# that is, with what outcome says if no copy of it is updated, or "asleep" in place of enabled if the scheduler does not start it: then none is
where_they_lie() {
    every_copy "$1" > "$T/copies_there"
    set -- "$ROOT"/${1:-*}/state; [ -f "$1" ] || set --
    asleep $(for f; do f=${f%/state}; echo "${f##*/}"; done) > "$T/asleep"
    for f; do shift; [ ! -f "$f" ] || set -- "$@" "$f"; done   # one may have been disabled meanwhile, and awk ends at what is not there
    awk -F'\t' -v holds="$HOLDS" -v to_come="$TO_COME" '
        function is(w, words) { return index(" " words " ", " " w " ") }
        FILENAME == ARGV[1] { sleeps[$0]; next }
        FILENAME == ARGV[2] { line[++lines] = $0; next }
        FNR == 1 { s = FILENAME; sub(/\/state$/, "", s); sub(/.*\//, "", s) }
        $0 == "end" { on[s] }   # one that is not whole counts as none
        /^wrong self / { d = $1; sub(/^wrong self /, "", d); bad[s, d] }   # only the person can put it right
        /^other / { d = $0; sub(/^other [^ ]* /, "", d); word[s, d] = "other" }
        /^dir / {
            split($0, w, " "); d = $0; sub(/^dir [^ ]* [^ ]* /, "", d)
            if (is(w[2], holds " yes")) word[s, d] = w[2] == "ok" ? "updated" : "begun"
            else if (w[2] != "add") word[s, d] = "goes"
            if (is(w[2], to_come)) comes[s, d]
        }
        function how_is(s, d) { return word[s, d] != "begun" ? word[s, d] : ((s, d) in bad) || ((s, "") in bad) ? "stuck" : "updated" }
        END {
            for (i = 1; i <= lines; i++) {
                split(line[i], c, "\t"); s = c[1]
                if (s == ".") {
                    for (s in on) { d = c[3] "/" s; if (!(s in sleeps) && ((s, d) in comes)) print s "\t" c[2] "\tcomes\t" d "\t" d }
                    continue
                }
                k = !(s in on) ? "there" : (s, c[4]) in word ? how_is(s, c[4]) : (s, c[3]) in word ? how_is(s, c[3]) : "unseen"
                if (k == "updated") good[s]
                print s "\t" c[2] "\t" k "\t" c[3] "\t" c[4]
            }
            for (s in on) print s "\t.\t" (s in sleeps ? "asleep" : "enabled") "\t" (s in sleeps || s in good ? "" : "?")
        }' "$T/asleep" "$T/copies_there" ${1+"$@"} > "$T/lie"
    # Somebody has copied the folder of one that is updated: the next check takes it in. And what is wrong with one that is updated nowhere?
    ! grep -q -e "${TAB}unseen$TAB" -e "$TAB?$" "$T/lie" || {
        mkdir -p "$T/aside"
        while IFS='	' read -r s name word place real <&6; do
            if [ "$name$place" = ".?" ]; then place=$(T=$T/aside skill=$s; load "$ROOT/$s"; outcome)
            elif [ "$word" = unseen ] && ! (host=$(noted "$s" host) repo=$(noted "$s" repo) id=$(noted "$s" id) renamed_from=; lies_apart "$real" "$s"); then
                N=$s awk -F'\t' '$1 == ENVIRON["N"] && $3 == "updated" { print $5 }' "$T/lie" > "$T/aside/like"
                while IFS= read -r k; do ! cmp -s "$k/SKILL.md" "$real/SKILL.md" || word=updated; done < "$T/aside/like"
            fi
            printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$name" "$word" "$place" "$real"
        done 6< "$T/lie" > "$T/lie.new"; mv "$T/lie.new" "$T/lie"
    }
}
ANOTHER="another skill of this name or one changed by hand" DEVELOPED="a link to where somebody develops it"
AT_SOURCE="in a git checkout of the very repository that the skill comes from"
UNSURE="in a git repository, and git does not tell whether the skill is developed there"
NO_GIT="in a git repository, and git is not installed, so nobody can tell whether the skill is developed there"
why_apart() {   # by the word in a record of other
    case $1 in link) echo "$DEVELOPED" ;; source) echo "$AT_SOURCE" ;; unsure) if git_works; then echo "$UNSURE"; else echo "$NO_GIT"; fi ;; *) return 1 ;; esac
}
# rows_of [short|updated]: every skill that comes in as a person sees it everywhere, by $T/lie: with the programs in whose folders it is updated.
# What else lies under its name is not said here. short: of more than ten programs nine are named; updated: for a sentence that says itself that it is
rows_of() {
    awk -F'\t' -v how="$1" -v green="$green" -v plain="$plain" -v asleep="its task is disabled in the system's scheduler, or gone" '
        function add(list, name) { if (!((list, name) in was)) { was[list, name]; name_of[list, ++n[list]] = name } }
        function names(list,    i, all, most) {
            most = how == "short" && n[list] > 10 ? 9 : n[list]
            for (i = 1; i <= most; i++) all = all (i == 1 ? "" : ", ") name_of[list, i]
            return n[list] ? " (" all (most < n[list] ? " and " n[list] - most " more" : "") ")" : ""
        }
        FILENAME == ARGV[1] {
            if ($2 == ".") { state[$1] = $3; instead[$1] = $4 }
            else if ($3 != "comes") { add($1, $2); if ($3 == "updated") add($1 SUBSEP "updated", $2) }
            next
        }
        {
            good = names($1 SUBSEP "updated")
            if (how == "updated") print $1 good
            else if (state[$1] == "") print $1 names($1)
            else if (state[$1] == "asleep") print $1 (good == "" ? names($1) : good) ": " asleep
            else if (good == "") print $1 names($1) ": " instead[$1]
            else print $1 good " " green "ENABLED" plain
        }' "$T/lie" -
}
row_of() { echo "$1" | rows_of; }   # row_of SKILL
row_tells() { grep -q "^$skill$TAB[.]$TAB[a-z]*$TAB[^$TAB]" "$T/lie"; }   # has the row of the skill in hand said how it stands with it?
standing_too() { row_tells || echo " $(standing)"; }

# Goes over the folders: drops those that are gone, takes new ones with this very skill, leaves others alone.
look() {   # sets unasked, if there was no answer about a new one: it is asked about the next time
    unasked=; : > "$T/other.new"; folders > "$T/folders"
    while read -r was with d; do   # what a person has agreed to is only what lay there then
        is "$was" "$AGREED" || continue
        if gives_way "$d" "$with" || there "$(beside "$d")"; then echo "$was $with $d"
        elif [ $was = in ] && [ ! -L "$d" ] && [ ! -f "$d/SKILL.md" ]; then echo "add - $d"; fi
    done < "$T/dir" > "$T/dir.new"
    while IFS= read -r d <&5; do
        t=$d/$skill
        there "$t" || grep -q '^add ' "$T/dir" || continue
        real=$(real_path "$t") || continue
        ! { folders_of "$T/dir.new"; cut -d' ' -f2- "$T/other.new"; } | any_line -xF -e "$real" -e "$(real_path "$d")/$skill" || continue
        read -r was with <<END
$(record_of "$T/dir" "$real")
END
        [ -f "$t/SKILL.md" ] || [ "$was" = add ] || { [ -n "$was" ] && is_a_copy "$real"; } || continue
        # one that is updated already stays so while git is silent
        if lies_apart "$real" "$skill" "$d" && { [ "$apart" != unsure ] || [ -z "$was" ]; }; then echo "$apart $real" >> "$T/other.new"; continue; fi
        ! half_updated || [ ! -f "$t/SKILL.md" ] || was=new   # somebody has put it back
        ! is "$was" "$AGREED" && { [ "$was" != add ] || [ ! -f "$t/SKILL.md" ]; } || was=   # something else than what was agreed to
        [ -n "$was" ] || with=
        ours "$real"; case $? in
            0) echo "${was:-new} ${with:-?} $real" >> "$T/dir.new" ;;
            1) echo "${its_hash:--} $real" >> "$T/other.new" ;;
            2) unasked=1 ;;
        esac
    done 5< "$T/folders"
    mv "$T/dir.new" "$T/dir"; mv "$T/other.new" "$T/other"
}
judge() {   # is a copy of a skill that is not enabled from the source at hand? 1: none is, 2: no answer
    for k in $LISTS; do : > "$T/$k"; done
    look; [ -z "$unasked" ] || return 2
    [ -s "$T/dir" ]
}
ours() {   # ours FOLDER: is the skill in it the one from the source? was and with: its record so far. 1: no, 2: no answer. Sets its_hash, of its SKILL.md
    [ -f "$1/SKILL.md" ] || return 0
    [ -r "$1/SKILL.md" ] || { its_hash=-; [ -n "$was" ]; return $?; }
    its_hash=$(hashes "$1/SKILL.md" | paste -sd'|' -) all=$its_hash its_hash=${its_hash%%|*}
    [ -n "$was" ] || [ -e "$1/.git" ] || ! textless "$1/SKILL.md" || return 1
    if [ -e "$1/.git" ]; then
        [ -z "$path" ] || return 1
        [ -z "$was" ] || return 0
        git_works || { its_hash=-; return 1; }   # nobody can tell; without a hash it is asked about again when git is there
        all=$(clone_git "$1" rev-parse -q --verify HEAD:SKILL.md || echo "$its_hash")
    fi
    case $with in "~"*) any_source= ;; *) any_source='[^~]' ;; esac   # by a text of the source before, only a folder that is still to go over
    ! grep -qhE "^$any_source[^ ]* ($all) SKILL\.md$" "$T/file" "$T/had" "$T/now" || return 0
    # A person has edited it, or has put another skill in its place? It is the same one while most of its lines are there.
    [ -z "$was" ] || ! alike "$S/SKILL.md" "$1/SKILL.md" || return 0
    [ -z "$was" ] || ! spoilt "$1/SKILL.md" - || return 0
    [ -n "$adding" ] || ! grep -qxF "$its_hash $1" "$T/other" || return 1
    ! by_gh "$1" || return 0
    proved "$all"; case $? in 0) proof=${hit%% *}; return 0 ;; 2) return 2 ;; esac
    # a clone of the source is one whatever is committed on top, and the author may have rewritten the history since
    [ -e "$1/.git" ] && [ -n "$(remotes_there "$1")" ]
}
gives_way() {   # gives_way FOLDER HASH|link: is it still what a person has agreed to replace?
    if [ "$2" = link ]; then [ -L "$1" ]; else [ ! -L "$1" ] && [ -f "$1/SKILL.md" ] && [ "$(hashes "$1/SKILL.md" | first_line)" = "$2" ]; fi
}
alike() {   # alike OUR_LAST_SKILL.MD FILE: is more than half of it there? What every skill of the name has does not count
    awk '{ sub(/\r$/, "") } !NF || /^---$/ || /^name:/ { next }
        FILENAME == ARGV[1] { if (!a[$0]++) n++; next }
        ($0 in a) && !b[$0]++ { c++ }
        END { exit !(n && c * 2 > n) }' "$1" "$2" 2>/dev/null
}
# textless FILE: has it nothing but what every skill of the name has? Many a repository has had such a SKILL.md, so it proves nothing. Zeros and the mark
# at the beginning do not count, nor does what gh writes. 1: it has a text, or it cannot be read
textless() {
    [ -r "$1" ] && tr -d '\000\r\f\v\357\273\277\376\377' < "$1" | awk '
        NF && !/^---[ \t]*$/ && !/^name:/ && !/^[A-Za-z_-]+:[ \t]*("")?(\047\047)?[ \t]*$/ && !/^ *github-[a-z-]*:/ { yes = 1 } END { exit yes }'
}
room() {   # room FOLDER_OF_SKILLS: can the skill be put into it? If not, says why
    p=$1; while [ ! -e "$p" ] && [ ! -L "$p" ]; do p=$(dirname "$p"); done
    if [ ! -d "$p" ] || [ ! -w "$p" ]; then echo "$(short "$1") cannot be written to, so $skill is not there."
    elif of_the_source "$1"; then echo "$(short "$1") is $(why_apart $apart), so it is left alone and $skill is not there."
    else return 0; fi
    return 1
}
there() { [ -e "$1" ] || [ -L "$1" ]; }
# is there nothing, or an empty folder? What is ours does not count: the note, and the working folder of a start that was killed
empty() { [ ! -e "$1" ] || { [ -d "$1" ] && [ -z "$(ls -A "$1" 2>/dev/null | grep -vxF -e "$NOTE" -e ".$NAME")" ]; }; }
filled() { [ -L "$1" ] || ! empty "$1"; }

# ---- An update ----
# odd_names: of the names that come in those that no list may use in a skill's folder, be it that of a version or one that we have written down ourselves: they
# lead out of it, or mean what is ours there, or git's. In which spellings they do the file system says itself
odd_names() {
    awk -v ours=".$NAME/" -v note="$(echo "$NOTE" | tr A-Z a-z)" '
        { l = tolower($0); q = "/" l "/" }
        /[\\[:cntrl:]]/ || q ~ /\/\.\.?\// || q ~ /\/\// || q ~ /\/\.git\// || index(l "/", ours) == 1 || l == note || /^ | $/ { print "-" $0; next }
        /[^ -~]/ { print "?" $0 }' | while IFS= read -r name; do
        case $name in "?"*) means_ours "${name#?}" || continue ;; esac
        printf '%s\n' "${name#?}"
    done
}
means_ours() (   # means_ours NAME: with letters beside which the file system sees no difference
    [ -d "$T/ours" ] || { mkdir -p "$T/ours/.$NAME" "$T/ours/.git"; : > "$T/ours/$NOTE"; }
    set -f; IFS=/; for part in $1; do [ ! -e "$T/ours/$part" ] || exit 0; done
    exit 1
)
# only_fit FIELDS: of the lines that come in those whose name, which follows so many fields, may be used
only_fit() {
    cat > "$T/lines_in"; cut -d' ' -f$(($1 + 1))- "$T/lines_in" | odd_names > "$T/odd_ones"
    awk -v fields="$1" '
        FILENAME == ARGV[1] { odd[$0]; next }
        { f = $0; for (i = 0; i < fields; i++) sub(/^[^ ]* /, "", f) }
        !(f in odd)' "$T/odd_ones" "$T/lines_in"
}
unfit() {   # unfit LIST: why this version cannot be installed; nothing if it can
    case_blind=; [ ! -d "$ROOT/.PROGRAM" ] || case_blind=1
    awk -v blind="$case_blind" '
        { p = substr($0, 49) }
        p == "SKILL.md" { ok = 1 }
        NR > 2000 { print "it has too many files"; exit }
        $1 == "120000" { print "it has a link in it\t" p; exit }
        $1 == "160000" { print "it has another repository in it\t" p; exit }
        blind != "" && seen[tolower(p)]++ { print "two of its files differ only in case\t" p; exit }
        END { if (!ok) print "it has no SKILL.md" }' "$1" | first_line > "$T/unfit"
    odd_one=$(cut -c 49- "$1" | odd_names | first_line)
    [ -z "$odd_one" ] || echo "it has a file with a name that is not allowed$TAB$odd_one" >> "$T/unfit"
    while IFS= read -r line; do case $line in
        *"$TAB"*) echo "${line%%"$TAB"*}, $(shown "${line#*"$TAB"}")" ;;
        *) echo "$line" ;;
    esac; done < "$T/unfit" | first_line
}
first_commit() { grep -o 'Commit/[0-9a-f]\{40\}' "$1" 2>/dev/null | first_line | cut -d/ -f2; }   # of a feed: the latest
touch_of() {   # sets entry, the last commit that touched the folder there: GitHub's feed is not counted. Empty: it does not tell
    entry=; [ "$host" = github.com ] && [ -n "$commit" ] && [ -n "$there" ] || return 0   # of a whole repository the head tells it
    # Led on to another address: the repository has a new name, which has to be learnt.
    ! web "$T/feed" "github.com/$repo/commits/$commit/$(encode "$there").atom" || grep -qi '^location:' "$T/headers" || entry=$(first_commit "$T/feed")
}
is_skill() { grep -q '^[0-9]* [0-9a-f]* SKILL\.md$' "$1"; }   # is_skill LIST
# leaves in $T/both what was not there yet when the skill was last seen in its place: another skill of the name may have been
# beside it all along. 2: no answer
newcomers() {
    seen_at=${waiting_at:-$version_at} seen_in=$path; [ -z "$waiting_at" ] || seen_in=$there; : > "$T/part"
    if [ -z "$seen_at" ]; then   # it is not enabled yet: what was there before the commit that took it away?
        history HEAD "${there:+$there/}SKILL.md" || return 2
        if read -r gone_at _ < "$T/changes"; then
            list "$gone_at%5E" '' "$T/then" || { [ $? = 1 ] || [ -n "$cut_short" ] || return 2; : > "$T/both"; }
            cut -c49- "$T/then" > "$T/names"
            while IFS= read -r d; do grep -qxF "${d:+$d/}SKILL.md" "$T/names" || printf '%s\n' "$d"; done < "$T/both" > "$T/part"
        fi
    # A host that has dropped the commit says 404 to everything.
    elif web "$T/page" "$(raw "$seen_at" "${seen_in:+$seen_in/}SKILL.md")" -I; then
        while IFS= read -r d; do
            web "$T/page" "$(raw "$seen_at" "${d:+$d/}SKILL.md")" -I || { [ "$code" = 404 ] || return 2; printf '%s\n' "$d" >> "$T/part"; }
        done < "$T/both"
    else [ "$code" = 404 ] || return 2; fi
    mv "$T/part" "$T/both"
}
moved() {   # to where has its author moved the skill? Sets there and $T/now. 1: nowhere, or it may be any of several, 2: no answer
    entry=
    # A clone is always the whole repository, wherever the skill is in it.
    [ -n "$there" ] || [ -z "$({ folders_of "$T/dir"; copy_of "$skill"; } | while IFS= read -r d; do [ ! -e "$d/.git" ] || echo "$d"; done)" ] || return 1
    moment '' "$T/all"; case $? in 1) return 1 ;; 2) [ -n "$cut_short" ] || return 2; return 1 ;; esac
    f=$S/SKILL.md; [ -f "$f" ] || f=$(copy_of "$skill")/SKILL.md
    h=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/file"); [ -n "$h" ] || [ ! -f "$f" ] || h=$(hashes "$f" | paste -sd'|' -)
    ranked "$T/all" "$h" "/$there" > "$T/ranked"; best=$(head -c 1 "$T/ranked")   # in its place after all, for the author was still pushing?
    : > "$T/both"; [ "${best:-4}" = 4 ] || equals "$best"; [ "$best" != 3 ] || newcomers || return 2
    # The folder may have another name than the skill. In a big collection every push would have hundreds of files read.
    [ -s "$T/both" ] || [ "$(wc -l < "$T/ranked")" -gt 200 ] || { by_name free && newcomers; } || return 2
    [ "$(wc -l < "$T/both")" -eq 1 ] || return 1
    IFS= read -r there < "$T/both"
    list HEAD "$there" "$T/now"
}
find_now() {   # where is the skill of the state at hand now? Sets there, $T/now and gone, the reason if it is nowhere. 2: no answer
    # The commit was asked for by name, and the name may be a stranger's by now.
    current "$there" "$T/now"; case $? in
        0) is_skill "$T/now" || { moved; [ $? != 2 ] || return 2; }; gone= ;;
        2) return 2 ;;
        1) moved; case $? in 0) gone= ;; 2) return 2 ;; *) gone="its author has removed it, or has moved it and it is not certain where" ;; esac ;;
        3) gone="the repository is no longer there" commit= ;;
    esac
}
# It was gone at the last look and nothing new has been pushed: is its SKILL.md there after all? A look that was wrong must not stand until
# the next push. Asking for a file's headers is not counted.
back() {   # 0: it is, 1: it is not, or there is nothing to look for, 2: no answer
    [ -n "$gone" ] && [ -n "$commit" ] && [ "$commit" = "$head" ] || return 1
    web "$T/page" "$(raw "$commit" "${there:+$there/}SKILL.md")" -I && return 0
    case $code in 0*|5??|403|429) return 2 ;; *) return 1 ;; esac
}
learn() {   # asks what is new. 2: no answer
    error=; : > "$T/wrong"; cp "$T/now" "$T/waited"
    [ -z "$waiting" ] || [ -s "$T/now" ] || head= touched=   # 0.8.1 did not write down what that version has
    refs; case $? in 1) commit= ;; 2) return 2 ;; esac
    back; behind=$?; [ $behind != 2 ] || return 2
    entry=$touched at_first=$commit; [ "$commit" = "$head" ] || touch_of
    if [ -n "$entry" ] && [ "$entry" = "$touched" ] && ! due; then   # whatever was pushed, it was not this skill
        head=$commit; if [ -n "$waiting" ]; then waiting_at=$commit; else version_at=$commit; fi
    elif [ -z "$commit" ] || [ "$commit" != "$head" ] || due || [ $behind = 0 ]; then
        find_now || { cp "$T/waited" "$T/now"; return 2; }
        head=$commit touched=
        [ -n "$gone" ] || [ "$commit" != "$at_first" ] || touched=$entry
        v=; [ -n "$gone" ] || v=$(version_of "$T/now")
        # Something else may have put it somewhere while it waited, and it is a later one than the installed all the same.
        [ -z "$waiting" ] || [ "$v" = "$waiting" ] || remember "+$waiting" "$T/waited"
        if [ -n "$gone" ]; then waiting= refused=
        else
            if [ "$v" = "$version" ]; then waiting= waiting_at= refused=; now_there; version_at=$commit
            else
                # Not asked again when its time has come: where the log does not answer the wait would begin anew, and a computer that is on
                # once a week would never have a version.
                [ "$v" = "$waiting" ] || { waiting=$v refused=$(unfit "$T/now"); lain; seen=$((host_now - lain * 86400)); }
                ! is_skill "$T/now" || waiting_at=$commit
            fi
        fi
        [ -n "$waiting" ] || : > "$T/now"
    fi
    checked=$(date +%Y-%m-%d); [ -z "$commit" ] || main=$branch
    look; [ -z "$gone" ] || unasked=   # nobody can answer
    while read -r was _ d; do why=; [ "$was" != ok ] || ! left_over "$d" || went_wrong "$d"; done < "$T/dir"
    if [ -s "$T/dir" ]; then missing=; else missing=${missing:-$host_now}; fi
}
# where the latest one is, the installed one is too
now_there() { [ "$path" = "$there" ] || [ -z "$version_at" ] || moved_from="$version_at $path"; path=$there; }
# For how many whole days, up to the wait, has what waits been there without a break? The host's own log is asked for each day, for a hacked
# version may come, be taken back and come again; what it does not tell counts as a break. Sets lain. At GitHub the last commit that touched
# the folder tells it, which is not counted.
lain() {
    lain=0 lain_in=$there lain_of=now
    [ -z "$refused$fresh" ] && [ "$days" -gt 0 ] || return 0
    # Another branch may be the main one now, and may have had the version for long: GitLab's log goes by the name of the branch.
    [ -z "$version$main" ] || { [ -n "$branch" ] && [ "$main" = "$branch" ]; } || return 0
    if [ "$host" = github.com ]; then
        { touched_by now "$there"; [ "$path" = "$there" ] || touched_by before "$path"; } > "$T/get"
        many 10; lain_by=$(first_commit "$T/lain.now.0")
    fi
    while [ $lain -lt "$days" ]; do
        if still_there $((lain + 1)); then :
        elif [ $lain_of = now ] && [ "$path" != "$there" ] && was_there $((lain + 1)) "$path"; then   # it has been moved since
            lain_of=before lain_in=$path lain_by=$(first_commit "$T/lain.before.$((lain + 1))")
        else break; fi
        lain=$((lain + 1))
    done
    [ "$host" = github.com ] || return 0
    # A merge brings in commits of any date, and a branch made anew answers with its oldest state: so for the earliest day the files themselves are looked at.
    until [ $lain -le 0 ] || was_there $lain "$lain_in"; do
        less=0; [ -n "$old" ] || ! branch_born || [ -z "$branch_since" ] || less=$(((host_now - branch_since - 1) / 86400))
        if [ $less -lt $lain ]; then lain=$less; else lain=0; fi
    done
}
touched_by() {   # touched_by NAME FOLDER: the questions for lain, for now and for each day
    day_no=0; while [ $day_no -le "$days" ]; do
        if [ $day_no = 0 ]; then at=$commit; else at=HEAD%40%7B$day_no.days.ago%7D; fi
        echo "lain.$1.$day_no github.com/$repo/commits/$at${2:+/$(encode "$2")}.atom"; day_no=$((day_no + 1))
    done
}
still_there() {   # still_there DAYS: the same for one day, going back
    [ "$host" = github.com ] || { was_there "$1" "$lain_in"; return; }
    lain_then=$(first_commit "$T/lain.$lain_of.$1"); [ -n "$lain_then" ] && [ "$lain_then" = "$lain_by" ]
}
was_there() {   # was_there DAYS FOLDER: did the main branch have what waits in this folder so many days ago? 1: no, or nobody tells
    before '' "$1" && [ -n "$old" ] || return 1
    [ "$old" != "$commit" ] || [ "$2" != "$there" ] || return 0
    # When the whole repository was asked for, for the search, one request more serves all its skills.
    [ ! -s "$T/tree.$(flat "$host/$repo@HEAD")" ] || list "$old" '' "$T/then"
    if [ "$S" = "$ITSELF" ]; then list "$old" '' "$T/then"; else list "$old" "$2" "$T/then"; fi && [ "$(what_it_is "$T/then")" = "$waiting" ]
}
# what_it_is LIST: the version; of the program itself it is the hash of its one file
what_it_is() { if [ "$S" = "$ITSELF" ]; then awk -v n="$NAME.sh" 'substr($0, 49) == n { print $2 }' "$1"; else version_of "$1"; fi; }
# Three hours short: with one check a day, a few minutes earlier than the day before, the wait would end a day late.
wait_ends() { echo $((seen + days * 86400 - (days > 0) * 10800)); }
due() { [ -n "$waiting" ] && [ -z "$refused" ] && [ "$host_now" -ge "$(wait_ends)" ]; }

arrived() {   # arrived FOLDER: it has the version now. An edited copy is known by the author's text, not by that of another edited one
    [ -e "$1/.git" ] || {
        [ -f "$S/SKILL.md" ] && ! grep -qE "^[0-9]* ($(hashes "$1/SKILL.md" | paste -sd'|' -)) SKILL\.md$" "$T/file"
    } || cp "$1/SKILL.md" "$S/SKILL.md" 2>/dev/null
}
settle() {   # brings the folders to the version whose time has come. 2: no answer
    need_room
    while read -r was _ d; do is "$was" "$GIVING" || note_over "$d"; done < "$T/dir"
    [ -s "$T/dir" ] || { save; return 0; }
    if due && [ -s "$T/now" ]; then
        [ -z "$version" ] || { remember "$version" "$T/file"; sed 's/^[^ ]*/-/' "$T/file" >> "$T/had"; }
        prepare "$T/now" "$waiting_at" all "$there"; case $? in 2) return 2 ;; 3) save; return 0 ;; esac
        # Written down before the first file is replaced: whatever is cut short now is finished at the next start,
        # even if a newer version has come out by then.
        cp "$T/now" "$T/file" && [ "$(version_of "$T/file")" = "$waiting" ] || die "there is no room for temporary files."
        # From now on whatever came before this version is an earlier one.
        sed -e "s/^ok -/new $version/" -e 's/^\([a-z]* ?*\)[+]/\1/' "$T/dir" > "$T/dir.new"; mv "$T/dir.new" "$T/dir"
        sed 's/^[+]//' "$T/had" > "$T/part"; mv "$T/part" "$T/had"
        now_there
        was_at=${version_at:-$proof} former=$version version=$waiting version_at=$waiting_at waiting= waiting_at=; : > "$T/now"
        changed=${was_at:+$was_at...$version_at}
        save
    elif [ -n "$version" ] && unfinished; then
        unfit=$refused; prepare "$T/file" "$version_at" new "$path"
        case $? in 2) return 2 ;; 3) why=$refused again= refused=$unfit; went_wrong ''; save; return 0 ;; esac
        save   # a folder that something else has worked on is known for one only since this check
    else save; return 0; fi
    n=0; : > "$T/dir.new"
    while read -r was with d; do n=$((n + 1))
        go_ahead; why= again= was_then=$was
        case $was in
            ok|out) ;;
            in) ! { go_on "$d" && gives_way "$d" "$with" && [ -f "$T/plan.$n" ] && exchange "$d" "$T/plan.$n"; } || [ -z "$came" ] || was=ok ;;
            *) if [ -f "$T/plan.$n" ]; then ! place "$d" "$T/plan.$n" || was=ok; elif ! unlooked && [ -e "$d/.git" ]; then ! pull "$d" || was=ok; fi ;;
        esac
        [ "$was" != ok ] || [ "$was_then" = ok ] || left_over "$d"   # of those that were up to date learn has asked it
        went_wrong "$d"
        [ "$was" != ok ] || {
            case $former$with in "$version"|*[!0-9a-f]*) ;; *) ! grep -q "^$former$with " "$T/had" || former=$former$with ;; esac
            with=-; arrived "$d"
        }
        echo "$was $with $d" >> "$T/dir.new"
    done < "$T/dir"
    mv "$T/dir.new" "$T/dir"
    # Of what the author had before, only what is still to be compared with stays.
    some_unlooked || {
        awk -v former="$former" 'FILENAME == ARGV[1] { if ($1 != "ok" && $1 != "out") { sub(/^[?]/, "", $2); base[$2]; base["-"]; base["~-"] } next }
            $1 in base || $1 == former || /^[+]/' "$T/dir" "$T/had" > "$T/part"
        mv "$T/part" "$T/had"
    }
    save
    ! grep -q '^out ' "$T/dir" || grep -qv -e '^ok ' -e '^out ' "$T/dir" || { see_out; save; }
    sync
}
prepare() {   # prepare LIST COMMIT all|new FOLDER_AT_THE_HOST: compares the folders with the list and downloads what differs. 2: no answer, 3: unfit
    ready "$@"; case $? in 0) return 0 ;; 3) return 3 ;; esac
    # Not what the list says: perhaps the repository has another name now, and a stranger has taken the old one. What is wrong with the
    # download is still to be told after that question.
    limit_then=$limit cannot_then=$cannot
    ! renamed || { head=; save; }
    limit=$limit_then cannot=$cannot_then; return 2
}
# no_pointer HASH: a Git LFS pointer that the folder's version had already does not come: the real file lies there, or the person has
# deleted it. 1: it is new in one of them
no_pointer() {
    grep " $1 " "$T/had_it" > "$T/pointers"
    while read -r in_list _ its_file; do
        grep -v "^put[0-9]* $1 " "$T/plan.$in_list" > "$T/part"; mv "$T/part" "$T/plan.$in_list"
        case $its_file in "$HOME"/*) its_file="~${its_file#"$HOME"}" ;; esac
        note "$(shown "$its_file") is left as it is: its author keeps it by Git LFS, and what this program can get is only a pointer to it." > "$T/part"
        grep -qxF -f "$T/part" "$T/odd" 2>/dev/null || cat "$T/part" >> "$T/odd"
    done < "$T/pointers"
    ! cat "$T"/plan.* | any_line "^put[0-9]* $1 "
}
# went_wrong FOLDER: writes down why it has not got the version; where trying again may help, "again" says so
went_wrong() { [ -z "$why" ] || printf '%s %s\t%s\n' "$([ -n "$again" ] && echo again || echo self)" "$1" "$why" >> "$T/wrong"; }
# reasons WORD: for people
reasons() {
    sed -n "s/^$1 //p" "$T/wrong" | while IFS= read -r line; do d=${line%%"$TAB"*}
        echo "$([ -z "$d" ] || echo "$d: " | whole)${line#*"$TAB"}"
    done | awk '{ printf "%s%s", (NR > 1 ? "; " : ""), $0 }'
}
all_well() { [ -z "$error" ] && [ ! -s "$T/wrong" ]; }
landed() { all_well || [ -n "$(ok_ones)" ]; }   # or has at least one folder the version?
ready() {   # the same, with the same answers, without writing anything down. What was downloaded stays in $T/got, under its hash
    sort -u "$T/had" > "$T/had.new"; mv "$T/had.new" "$T/had"
    rm -f "$T"/plan.*; mkdir -p "$T/got"; : > "$T/had_it"; list_no=0
    while read -r was with d; do list_no=$((list_no + 1))
        case $was in
            out) continue ;;
            in) ! gives_way "$d" "$with" || plan "$T/nothing" "$1" - > "$T/plan.$list_no"; continue ;;
            ok) [ "$3" = all ] || continue; with=$version ;;
            add) half_updated || with=0 ;;
            yes) with=- ;;
        esac
        [ -e "$d/.git" ] || unlooked || plan "$d" "$1" "$with" "$was" > "$T/plan.$list_no"
    done < "$T/dir"
    cat "$T"/plan.* 2>/dev/null | grep '^put' | cut -d' ' -f2- | sort -u -k1,1 > "$T/need"
    while read -r hash file; do
        [ ! -f "$T/got/$hash" ] || continue
        # An empty file: some versions of curl make none.
        if [ $hash = e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ]; then : > "$T/got/$hash"; else echo "got/$hash $(raw "$2" "${4:+$4/}$file")"; fi
    done < "$T/need" > "$T/get"
    many 20 --no-compressed   # as they lie there: one that is too large is known by its size before it comes
    while read -r hash file; do
        ! grep -q "^413 got/$hash " "$T/codes" 2>/dev/null || { refused="it has a file of more than 100 MB, $(shown "$file")"; return 3; }
        [ -f "$T/got/$hash" ] && [ "$(blob "$T/got/$hash")" = "$hash" ] || {
            [ ! -f "$T/got/$hash" ] || cannot="a file that came from $(site) is not what its checksum says, $(shown "$file")"
            rm -f "${T:?}/got/$hash"; return 2
        }
        ! head -c 42 "$T/got/$hash" | any_line '^version https://git-lfs' || no_pointer "$hash" ||
            { refused="it has a Git LFS pointer in place of a file, $(shown "$file")"; return 3; }
    done < "$T/need"
}
# ---- What a folder had before: its base. By it an edit of the person's is told from a change of the author's ----
# hashed FOLDER [quick]: "hash file" for each name read in that is a file there. One process for all of them, but for the large ones. quick: into those it is
# not looked, and they are "large file"; one that may not be read is "unread file"
hashed() {
    rm -f "$T"/h1*; n=100000; : > "$T/large"
    while IFS= read -r f; do
        [ -f "$1/$f" ] || continue
        size=$(($(wc -c < "$1/$f" || echo 0))); n=$((n + 1))
        if [ ! -r "$1/$f" ]; then echo "unread $f" >> "$T/large"
        elif [ $size -gt 1000000 ]; then { if [ -n "$2" ]; then echo "large $f"; else echo "$(blob "$1/$f") $f"; fi; } >> "$T/large"
        else { printf 'blob %s\0' $size; cat "$1/$f"; } > "$T/h$n"; echo "h$n $f"; fi
    done 2>/dev/null > "$T/numbered"
    (cd "$T" && if [ -s numbered ]; then
        $SHA1 h1* | awk 'FILENAME == ARGV[1] { sub(/^\*/, "", $2); hash[$2] = $1; next } { f = $0; sub(/^[^ ]* /, "", f); print hash[$1], f }' - numbered
    fi; cat large)
}
spoilt() {   # spoilt FILE HASH: is it empty, or nothing but zero bytes, as a sudden power-off leaves it, and the author's is not?
    [ "$2" != e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ] && [ -r "$1" ] && [ "$(tr -d '\0' < "$1" | wc -c)" -eq 0 ]
}
# what_lies FOLDER [quick|'' [VERSION]]: what lies there is held against the versions that are known here; no host is asked. VERSION stands for the installed
# one: that which the folder is believed to have. Into $T/lies a line for each thing:
#   fit VERSION        which of them has most files in common with the folder. Only those count that the installed one has too: one that the author has
#                      dropped says nothing of the others. But while a version waits, what a later one alone has does, if it has been read. Of equals the
#                      installed one, unless another is there exactly
#   bad - FILE         a file of the installed version is missing or empty, or nothing but zeros. The others are not as in it:
#   old HASH FILE      as the author once had it there
#   later HASH FILE    as in a version that came after the installed one. The names of all those have a + here, that of the one that waits too
#   edit HASH FILE     the author never had it, as the host has said
#   strange HASH FILE  nobody has asked about it yet
what_lies() {
    { sed "s/^[^ ]*/$version/" "$T/file"; sed "s/^[^ ]*/+$waiting/" "$T/now"; grep -v '^~' "$T/had"; } > "$T/lists"
    cut -d' ' -f2- "$T/lists" | sort -u > "$T/known_texts"
    grep -v '^- ' "$T/lists" | cut -d' ' -f3- | sort -u | hashed "$1" "$2" > "$T/lying"
    {
        grep -xF -f "$T/known_texts" "$T/lying"
        grep -vxF -f "$T/known_texts" "$T/lying" | while read -r hash file; do
            case $hash in large|unread) ;; *)
                if spoilt "$1/$file" -; then hash=bad
                else without_cr=$(hashes "$1/$file" | tail -n 1); ! grep -qxF "$without_cr $file" "$T/known_texts" || hash=$without_cr; fi ;;
            esac
            echo "$hash $file"
        done
    } > "$T/part"
    awk -v v="${3:-$version}" -v waits="$waiting" '
        function kind(h, f) { return h == "unread" ? "edit" : (h, f) in old ? "old" : (h, f) in later ? "later" : (h, f) in asked ? asked[h, f] : "strange" }
        FILENAME == ARGV[1] { h = $1; sub(/^[^ ]* /, ""); is[$0] = h; lies[++many] = $0; next }
        { f = $0; sub(/^[^ ]* [^ ]* /, "", f) }
        FILENAME == ARGV[2] { asked[$2, f] = (/^[+]/ ? "later" : "edit"); next }
        pass == 1 { if ($1 == v && !(f in has)) { name[++names] = f; has[f] } next }   # needed for each list, and they come in any order
        {
            if (/^[+]/) later[$2, f]; else old[$2, f]
            if (/^-/ || (($1, f) in text)) next
            text[$1, f] = $2; if (!($1 in same)) { same[$1] = counts[$1] = 0; list[++lists] = $1 }
            of[$1]++; if (!(f in is) || (is[f] != $2 && is[f] != "large")) next
            same[$1]++; if ((f in has) || (waits != "" && /^[+]/ && is[f] == $2)) counts[$1]++
        }
        END {
            fit = v; for (i = 1; i <= lists; i++) {
                l = list[i]; if (counts[l] > counts[fit] || (counts[l] == counts[fit] && same[l] == of[l] && same[fit] < of[fit])) fit = l
            }
            print "fit " fit
            for (i = 1; i <= names; i++) {
                f = name[i]
                if (!(f in is) || is[f] == "bad") print "bad - " f
                else if (is[f] != text[v, f] && is[f] != "large") print kind(is[f], f) " " is[f] " " f
            }
            for (i = 1; i <= many; i++) { f = lies[i]; k = kind(is[f], f); if (!((v, f) in text) && (k == "old" || k == "later")) print "?" k " " is[f] " " f }
        }' "$T/part" "$T/edit" pass=1 "$T/lists" pass=2 "$T/lists" > "$T/all_lies"
    grep -v '^?' "$T/all_lies" > "$T/lies"   # below: the same file by its name in the version, where a system does not tell A from a, is none of another one
    grep '^?' "$T/all_lies" | while read -r kind hash file; do listed "$1" "$file" "$T/file" || echo "${kind#?} $hash $file"; done >> "$T/lies"
}
lying() { sed -n "s/^$1 //p" "$T/lies"; }   # lying KIND: what was found last
# strayed FOLDER: one that has the version: is it not as it was left? Something else works on the same folders: git, a backup, an installer, a second
# computer. Then its_base is the version that lies there now. Only a text that is not known here is asked about, once for each version that is installed;
# without an answer unasked is set, and nothing that is of another version is touched: both may be of the same one, and the folder is not to have a bit of
# each. 1: nothing is to be done
strayed() {
    it=$1 lists=0 all_read=1 part_unasked=; { echo "$version_at $path"; [ -z "$moved_from" ] || echo "$moved_from"; } > "$T/spans"; : > "$T/asked_of"
    how_far=quick one_known=1; [ -z "$adding" ] || how_far=
    while [ -n "$one_known" ]; do   # with one text a whole version may have become known, and with it the others
        one_known=; what_lies "$it" $how_far; lying strange | grep -vxF -f "$T/asked_of" > "$T/unknown"
        grep '^large ' "$T/large" >> "$T/edits_here"   # not read: whatever is known of it stays
        while [ -z "$one_known$part_unasked" ] && IFS= read -r one_text <&7; do
            busy "$skill: comparing your copy with what is published"
            echo "$one_text" >> "$T/asked_of"; cp "$T/had" "$T/had.before"
            whose "$one_text"; case $? in
                0) one_known=1 ;;
                1) never_had "$version $one_text" ;;
                2) part_unasked=1; mv "$T/had.before" "$T/had" ;;   # half an answer is none: it would not be asked again
                3) never_had "+$waiting $one_text" ;;
            esac
        done 7< "$T/unknown"
    done
    { lying edit; lying later; } >> "$T/edits_here"
    its_base=$(lying fit)
    # As long as something of a later version lies there, that version has to be known, or nobody could tell what it is.
    ! grep -q '^later ' "$T/lies" || sed -n 's/^\([+][^ ]*\) .*/\1/p' "$T/had" >> "$T/in_use"
    case $its_base in "+"*) echo "$its_base" >> "$T/in_use" ;; esac
    of_another=; ! grep -q '^old ' "$T/lies" && { [ -n "$careful" ] || ! grep -q '^later ' "$T/lies"; } || of_another=1
    if [ -n "$part_unasked" ]; then unasked=1
        # A version that is due is installed all the same: without its base an edit that was made on that very version would be moved away.
        [ -z "$of_another" ] || due || case $its_base$careful in "+"*1) ;; *) return 1 ;; esac
    fi
    [ "$its_base" != "$version" ] || [ -n "$of_another" ] || grep -q '^bad ' "$T/lies" || return 1
}
never_had() { echo "$1" >> "$T/edit"; echo "${1#* }" >> "$T/edits_here"; }   # never_had "VERSION HASH FILE", a line of edit
# whose "HASH FILE": is what lies in $it an earlier version's? Then it is known from now on, with all that this version had. 1: the author never had it,
# 2: no answer, 3: nobody can tell while that version waits
whose() {
    its_file=${1#* }; hashes "$it/$its_file" | while read -r h; do echo "$h $its_file"; done > "$T/its"
    if [ "$its_file" = SKILL.md ] && by_gh "$it" && [ -n "$gh_tree" ]; then from_gh "$it"; return; fi
    author_ever "$its_file" || return
    [ -n "$from" ] && [ $lists -lt 5 ] || return 0
    lists=$((lists + 1)); list "$from" "$in" "$T/try"; case $? in 0) remember "$(version_of "$T/try")" "$T/try" ;; 2) [ -n "$cut_short" ] || return 2 ;; esac
    return 0
}
# which version does each folder have, of those that are not known yet, and of those that were left with the installed one? 2: one of the first gives no
# answer, it is left as it is today; sets unasked
first_look() {
    careful= not_all=; [ -z "$waiting" ] || due || careful=1
    [ -z "$gone" ] || return 0
    { grep "^$version " "$T/edit"; [ -z "$careful" ] || grep "^[+]$waiting " "$T/edit"; } | sort -u > "$T/part"; mv "$T/part" "$T/edit"
    for k in dir.new in_use edits_here; do : > "$T/$k"; done
    while read -r was with its_dir <&4; do
        found_there=
        if is "$was" "$HOLDS" && [ -n "$version" ] && { [ "$was" = ok ] || [ "$with" = "$version" ]; }; then
            if [ -e "$its_dir/.git" ]; then [ "$was" != ok ] || ! git_works || { has_version "$its_dir"; [ $? != 1 ]; } || was=new with=-
            elif strayed "$its_dir"; then found_there=$its_base; fi
        elif unlooked; then
            if [ -e "$its_dir/.git" ]; then with=-
            # else there is nothing yet that could be put there
            elif [ -z "$careful" ] || [ -n "$version" ]; then
                what_it_has "$its_dir"; case $? in
                    0)  # SKILL.md was edited: if the state was lost, all the files have to tell whether it is still the one of then
                        found_there=$its_base had_once=${with#?}
                        if [ "$found_there" = - ] && [ -n "$had_once" ]; then
                            what_lies "$its_dir" '' "$had_once"; found_there=$(lying fit); echo "$found_there" >> "$T/in_use"
                        fi ;;
                    2) not_all=1 ;;
                esac
            fi
        fi
        case $was$careful$found_there in
            ok1+*|new1+*) was=ok with=- ;;   # it is ahead, and left alone until the wait is over
            *) [ -z "$found_there" ] || { [ "$was" != ok ] || was=new; with=$found_there; } ;;
        esac
        case $with in "$version") remember "$version" "$T/file" ;; "+$waiting") remember "$with" "$T/now" ;; esac
        echo "$was $with $its_dir" >> "$T/dir.new"
    done 4< "$T/dir"
    mv "$T/dir.new" "$T/dir"
    # What no folder has any more need not be known: a later version that does not wait any more, and the edits that have gone.
    cut -d' ' -f2 "$T/dir" >> "$T/in_use"
    some_unlooked || { awk 'FILENAME == ARGV[1] { used[$0]; next } !/^[+]/ || $1 in used' "$T/in_use" "$T/had" > "$T/part"; mv "$T/part" "$T/had"; }
    awk 'FILENAME == ARGV[1] { here[$0]; next } { t = f = $0; sub(/^[^ ]* /, "", t); sub(/^[^ ]* [^ ]* /, "", f) } t in here || ("large " f) in here' \
        "$T/edits_here" "$T/edit" > "$T/part"; mv "$T/part" "$T/edit"
    [ -z "$not_all" ] || { unasked=1; return 2; }
}
# what_it_has FOLDER: which version did somebody else put there? Sets its_base. By SKILL.md alone nobody can tell: authors change scripts
# without touching it. So of the versions with this text the one is taken that has most files in common with the folder, the latest of
# equals. A file that does not fit is asked about by itself: whatever the author ever had there is an old version (into $T/had), the rest is
# the person's. 2: no answer, 3: it has the text of the version that waits, so it stays until then
what_it_has() {
    it=$1 its_base=; busy "$skill: finding out which version you have"
    compare_anew
    asked_at=${waiting:-$version}; [ -z "$careful" ] || asked_at=$version   # up to which version is the host asked?
    if by_gh "$it" && [ -n "$gh_tree" ]; then
        from_gh "$it"; result=$?; [ $result -le 1 ] || return $result
        [ -z "$its_base" ] || { [ $result = 0 ] || never_had "$asked_at $(blob "$it/SKILL.md") SKILL.md"; return 0; }
    fi
    its_base=-
    [ -r "$it/SKILL.md" ] && ! spoilt "$it/SKILL.md" - || return 0
    texts=$(hashes "$it/SKILL.md" | paste -sd'|' -)
    for listed_now in file now; do
        grep -qE "^[0-9]* ($texts) SKILL\.md$" "$T/$listed_now" || continue
        [ $listed_now = file ] || [ -z "$careful" ] || [ $best -ge 0 ] || return 3
        fits_better "$T/$listed_now"
        if [ $listed_now = file ]; then [ -z "$version_at" ] || echo "$version_at $path"
        elif [ -z "$careful" ] && [ -n "$waiting_at" ]; then echo "$waiting_at $there"; fi >> "$T/spans"
    done
    if [ $best -lt 0 ]; then
        proved "$texts"; case $? in 1) return 0 ;; 2) return 2 ;; esac   # an edited one
        spans && read -r from in < "$T/spans" && try "$from" "$in" || return 2
        [ $best -ge 0 ] || try "$at_text" "$in" || return 2   # the commit after it has removed the skill, or moved it
        [ $best -ge 0 ] || return 0
    fi
    names_of "$T/file"; names_of "$T/now"
    if unnamed; then   # the author may have taken a file away and left SKILL.md as it was: what was there when this text came?
        with_text=$(version_of "$T/fits"); : > "$T/try"
        proved "$texts"; [ $? != 2 ] || return 2
        grep -E "^($texts) " "$(past_of)" | first_line > "$T/part"
        if read -r _ at_text _ in_text < "$T/part"; then try "$at_text" "$in_text" || return 2; fi
        sed 's/^[^ ]*/-/' "$T/try" >> "$T/had"
        [ ! -s "$T/try" ] || [ "$with_text" = "$(version_of "$T/try")" ] || ! unnamed || echo "$it" >> "$T/not_sure"   # one that came and went between the two
    fi
    while file=$(odd_one); [ -n "$file" ]; do
        echo "$file" >> "$T/asked_of"
        author_ever "$file"; case $? in
            0) [ -z "$from" ] || [ $lists -ge 5 ] || try "$from" "$in" || return 2 ;;
            1) never_had "$asked_at $(F=$file awk '{ h = $1; f = $0; sub(/^[^ ]* /, "", f) } f == ENVIRON["F"] && !was++ { print h, f }' "$T/its")" ;;
            2) return 2 ;;
        esac
    done
    [ -z "$careful" ] || ! cmp -s "$T/fits" "$T/now" || return 3   # its SKILL.md is that of the installed version too
    it_is "$T/fits"
}
it_is() { its_base=$(version_of "$1"); remember "$its_base" "$1"; }   # it_is LIST
# is there a file that no list read so far names?
compare_anew() {   # a folder with what the author has had: nothing is known yet
    : > "$T/its"; : > "$T/looked"; : > "$T/asked_of"; : > "$T/spans"; : > "$T/fits"; best=-1 lists=0 all_read=
}
unnamed() { (cd "$it" && find . -name .git -prune -o -name ".$NAME" -prune -o -type f -print 2>/dev/null) | sed 's,^\./,,' | any_line -vxF -f "$T/looked"; }
# by_gh FOLDER: gh writes lines of its own into the file, so its hash is in no history, but these lines tell where it is from. Sets gh_tree,
# the hash of its folder
by_gh() {
    e=$(record "$1" github-repo) p=$(record "$1" github-path)
    [ "$(printf %s "${e#*://}" | tr A-Z a-z)" = "$(printf %s "$host/$repo" | tr A-Z a-z)" ] && [ "${p##*/}" = "${path##*/}" ] || return 1
    gh_tree=$(record "$1" github-tree-sha); case $gh_tree in *[!0-9a-f]*) gh_tree= ;; esac
}
# from_gh FOLDER, after by_gh: sets its_base, the version that gh has put there; empty if the host does not know it. If SKILL.md is the author's but for what
# gh has made of its head, that text counts as the author's from now on. 1: it is not, 2: no answer, 3: this version still has to wait, and is not read
from_gh() {
    its_base=; list "$gh_tree" '' "$T/try"; case $? in 1) return 1 ;; 2) return 2 ;; esac
    gh_has=$(version_of "$T/try"); [ -z "$careful" ] || [ "$gh_has" != "$waiting" ] || return 3
    gh_text=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/try") as_author=$S/SKILL.md
    [ -f "$as_author" ] && same "$as_author" "$gh_text" || {
        as_author=$T/as_author; : > "$as_author"
        proved "$gh_text"; case $? in
            0) text_at=${hit%% *}; text_in=${hit#"$text_at"}; text_in=${text_in# }
                [ -z "$careful" ] || ! cut -d' ' -f1 "$(past_of).young" 2>/dev/null | any_line -xF "$text_at" || return 3
                web "$as_author" "$(raw "$text_at" "${text_in:+$text_in/}SKILL.md")" || return 2 ;;
            2) return 2 ;;
        esac
    }
    its_base=$gh_has; remember "$gh_has" "$T/try"
    plain_head "$1/SKILL.md" > "$T/plain_gh"; plain_head "$as_author" 1 > "$T/plain_author"; cmp -s "$T/plain_gh" "$T/plain_author" || return 1
    hashes "$1/SKILL.md" | sed 's/^/- /; s/$/ SKILL.md/' >> "$T/had"
}
# plain_head FILE [author]: the same text with its head as gh leaves it, in a form of our own, for gh writes the head anew: sorted, with other quotes, a list on
# lines of its own, without the blank line after it. An entry a line, "key.key: value", and without what gh has added. What is written in a way not known here
# comes out as it stands, so that it differs. gh leaves the author's comments out: one in its own text is the person's
plain_head() {
    tr -d '\r' < "$1" | awk -v q="'" -v qq="''" -v author="$2" '
        function bare(s) {
            sub(/^ +/, "", s); sub(/ +$/, "", s)
            if (s ~ /^"[^"\\]*"$/) return substr(s, 2, length(s) - 2)
            if (length(s) > 1 && substr(s, 1, 1) q == q substr(s, length(s))) { s = substr(s, 2, length(s) - 2); gsub(qq, q, s) }
            return s
        }
        function entry(name, s) { if (name !~ /^metadata\.github-[a-z-]*: /) print name bare(s) }
        NR == 1 { next }
        !body && /^---/ { body = 1; next }
        body { if (begun || NF) { begun = 1; print "~" $0 } next }
        !NF { next }
        {
            match($0, /^ */); at = RLENGTH; t = substr($0, at + 1)
            if (block && at > block_at) {   # a text of several lines
                if (!row) margin = at
                row++; print block row ": " substr($0, (at < margin ? at : margin) + 1); next
            }
            block = ""; if (author && t ~ /^#/) next
            if (t ~ /^- /) { while (deep && column[deep] > at) deep--; entry(path[deep] "[" ++items[path[deep]] "]: ", substr(t, 3)); next }
            while (deep && column[deep] >= at) deep--
            if (!match(t, /^[A-Za-z0-9_-]+:( |$)/)) { other++; print "?" key other ": " $0; next }
            other = 0; key = (deep ? path[deep] "." : "") substr(t, 1, index(t, ":") - 1); t = substr(t, RLENGTH + 1)
            if (t ~ /^[|>][-+0-9]* *$/) { block = key; block_at = at; row = 0 }
            if (t == "") { deep++; column[deep] = at; path[deep] = key }
            else if (t ~ /^\[[^]["]*\] *$/ && !index(t, q)) {
                sub(/^\[/, "", t); sub(/\] *$/, "", t); n = split(t, item, ","); for (i = 1; i <= n; i++) entry(key "[" i "]: ", item[i])
            }
            else entry(key ": ", t)
        }' > "$T/plain"
    grep -v '^~' "$T/plain" | sort; grep '^~' "$T/plain"
}
names_of() {   # names_of LIST: what the folder has under these names, into $T/its
    cut -c 49- "$1" | grep -vxF -f "$T/looked" > "$T/names_new"; cat "$T/names_new" >> "$T/looked"
    while IFS= read -r f; do [ ! -f "$it/$f" ] || hashes "$it/$f" | while read -r h; do echo "$h $f"; done; done < "$T/names_new" >> "$T/its"
}
fits_better() {   # fits_better LIST: has the folder more in common with it than with those before? Then it goes into $T/fits
    names_of "$1"
    k=$(awk 'FILENAME == ARGV[1] { its[$0]; next } (substr($0, 8) in its) { n++ } END { print n + 0 }' "$T/its" "$1")
    [ $k -le $best ] || { best=$k; cp "$1" "$T/fits"; }
}
try() {   # try COMMIT FOLDER. 2: no answer
    lists=$((lists + 1)); list "$1" "$2" "$T/try"; case $? in 0) fits_better "$T/try" ;; 2) return 2 ;; esac
}
odd_one() {   # the first file that no version known so far had like that, and that nobody has asked about
    { cut -c 8- "$T/fits"; cut -c 8- "$T/file"; cut -c 8- "$T/now"; cut -d' ' -f2- "$T/had"; } > "$T/known"
    awk 'FILENAME == ARGV[1] { known[$0]; next } FILENAME == ARGV[2] { asked[$0]; next }
        { f = $0; sub(/^[^ ]* /, "", f); if (!(f in n)) { n[f]; order[++k] = f } if ($0 in known) fits[f] }
        END {
            for (i = 1; i <= k; i++) if (!(order[i] in fits) && !(order[i] in asked) && order[i] != "SKILL.md") print order[i]
        }' "$T/known" "$T/asked_of" "$T/its" |
        { any=; while IFS= read -r f; do [ -n "$any" ] || spoilt "$it/$f" - || { any=1; printf '%s\n' "$f"; }; done; }
}
# the times at which SKILL.md had this text: "commit folder" into $T/spans, for each folder that it was in then the last commit of such a
# time. Sets at_text, the commit that brought the text. 2: no answer
spans() {
    rows=$(past_of)
    before && since=$old || return 2
    [ -n "$since" ] || since=$version_at
    [ -n "$careful" ] && [ -n "$since" ] || since=HEAD
    # what still waits is not downloaded: the files are followed from before it
    : > "$T/young"; [ -z "$careful" ] || cat "$(past_of).young" 2>/dev/null | cut -d' ' -f1 > "$T/young"
    awk -v texts="|$texts|" -v since="$since" 'FILENAME == ARGV[1] { young[$1]; next }
        { d = $0; sub(/^[^ ]* [^ ]* [^ ]* ?/, "", d) }
        $1 != "-" && index(texts, "|" $1 "|") && !(d in was) { was[d]; print ((newer == "" || newer in young) ? since : newer "%5E"), d }
        { newer = $2 }' "$T/young" "$rows" > "$T/more"
    at_text=$(grep -E "^($texts) " "$rows" | first_line | cut -d' ' -f2)
    while read -r at in; do cut -d' ' -f2- "$T/spans" | any_line -xF "$in" || echo "$at $in"; done < "$T/more" > "$T/part"; cat "$T/part" >> "$T/spans"
}
# author_ever FILE: did the author ever have it as it is in the folder? Then it is an old version, and from and in say where the last one
# with it is. 1: no, 2: no answer
author_ever() {
    its_file=$1 spans_read=0
    while :; do
        tail -n +$((spans_read + 1)) "$T/spans" > "$T/spans_now"
        while read -r from in <&5; do
            start=$from
            while :; do
                history "$start" "${in:+$in/}$its_file" && versions "$in" "$its_file" > "$T/more" || {
                    [ "$code" = 404 ] && [ "$from" = "${moved_from%% *}" ] || return 2; break; }   # the host has dropped that commit
                had_so=$(F=$its_file awk 'FILENAME == ARGV[1] { h = $1; sub(/^[^ ]* /, ""); if ($0 == ENVIRON["F"]) its[h]; next }
                    $1 in its { print $1, newer; exit } { newer = $2 }' "$T/its" "$T/more")
                if [ -n "$had_so" ]; then
                    F=$its_file awk '{ h = $1; f = $0; sub(/^[^ ]* /, "", f) } f == ENVIRON["F"]' "$T/its" | sed 's/^/- /' >> "$T/had"
                    [ -z "${had_so#* }" ] || from=${had_so#* }%5E
                    return 0
                fi
                [ -n "$rest" ] && [ "$rest" != "$start" ] || break
                start=$rest
            done
        done 5< "$T/spans_now"
        # Not in this folder. Was the skill in another one before, with the same text?
        [ -z "$all_read" ] || return 1
        all_read=1 spans_read=$(($(wc -l < "$T/spans")))
        proved "$texts"; [ $? != 2 ] || return 2
        past=$(past_of); until further "$texts"; result=$?; [ $result != 0 ]; do :; done; [ $result = 1 ] || return 2
        spans || return 2
        [ "$(wc -l < "$T/spans")" -gt $spans_read ] || return 1
    done
}

# plan FOLDER LIST BASE [WORD]: what is to be done there; SKILL.md comes last, when what it tells of is in place. An edit of the person's
# stays until the author changes the file, and so does a file of their own under a name that the author brings only now
plan() {
    known_files "$2"
    cut -c 49- "$2" | hashed "$1" > "$T/is"
    base=$3; [ "$base" != "~-" ] || base=-
    awk -v v="$base" '
        FILENAME == ARGV[1] { if ($1 == v && v != "-") { h = $2; sub(/^[^ ]* [^ ]* /, ""); had[$0] = h } next }
        FILENAME == ARGV[2] { h = $1; sub(/^[^ ]* /, ""); is[$0] = h; next }
        { f = substr($0, 49); print $1, $2, ((f in had) ? had[f] : "none"), ((f in is) ? is[f] : "none"), f }' "$T/had" "$T/is" "$2" > "$T/rows"
    while read -r mode hash was_so is_so file; do
        if [ $is_so = $hash ]; then [ $mode != 100755 ] || [ -x "$1/$file" ] || echo "run $hash $file"; continue; fi
        if [ $is_so != none ] && [ "$4" != all ] && ! authors "$1" "$file"; then
            case $base/$was_so in [!-]*/none | */$hash) continue ;; esac
        fi
        [ $was_so != $hash ] || echo "$list_no $hash $1/$file" >> "$T/had_it"
        echo "put$mode $hash $file"
    done < "$T/rows" > "$T/puts"
    # with the skill of another source its edited files go too
    case $3 in "~"*) sed -n "s/^$3 //p" "$T/had" | only_fit 1 | cut -d' ' -f2- | while IFS= read -r file; do
        ! there "$1/$file" || listed "$1" "$file" "$2" || authors "$1" "$file" || echo "away - $file"
    done ;; esac
    while read -r hash file; do
        [ -f "$1/$file" ] && [ ! -L "$1/$file" ] && ! linked "$1" "$file" && ! listed "$1" "$file" "$2" && same "$1/$file" $hash && echo "drop $hash $file"
    done < "$T/known"
    grep -v '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"; grep '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"
}
# known_files [LIST]: whatever the author is known to have had
known_files() { { cut -d' ' -f2- "$T/had"; cat "$T/file" "$@" | cut -c 8-; } | sort -u | only_fit 1 > "$T/known"; }
listed() {   # is it a file of the list, perhaps in another case on a system that does not tell them apart?
    while read -r _ _ q; do [ "$1/$2" -ef "$1/$q" ] && return 0; done < "$3"
    return 1
}
linked() {   # is there a link on the way to the file?
    p=$2; while [ "$p" != "${p%/*}" ]; do p=${p%/*}; [ ! -L "$1/$p" ] || return 0; done
    return 1
}
# authors FOLDER THING: may it be deleted there? Only what is exactly as the author once had it, or empty, or nothing but zeros; a folder,
# if there is nothing else in it. See known_files
authors() {
    if [ -L "$1/$2" ]; then return 1
    elif [ -d "$1/$2" ]; then find "$1/$2" ! -type d > "$T/inside" 2>/dev/null || return 1   # what cannot be read is not the author's
        while IFS= read -r q; do authors "$1" "${q#"$1/"}" || return 1; done < "$T/inside"
    elif [ ! -f "$1/$2" ]; then return 1
    else spoilt "$1/$2" - || [ -n "$(hashes "$1/$2" | while read -r h; do ! grep -qxF "$h $2" "$T/known" || echo 1; done)" ]; fi
}
# ---- Files are put into a folder. What is to be done there stands in a list in our own folder of the skill, "plan.NUMBER": first the folder, then a line for
# each file, "what hash file", then "end". The new files wait in a working folder of the same number in the skill's folder, each under the number of its line.
# What lies in the skill's folder is only material: somebody else may have put it there. So nothing is done by what stands there, a file counts only if its
# hash is the one in the list, and the working folder of another computer, which may have this folder of skills too, is left to that one ----
# place FOLDER PLAN: first the list begins, so that what is there is known to be ours, then come the new files, then the rest of the list; from there on
# finish does it, now or at the next start
place() {
    drop_plans "$1"; clear_stages "$1"
    why="cannot write there" again=" "
    mkdir -p "$1" 2>/dev/null || return 1
    [ -w "$1" ] || chmod u+w "$1" 2>/dev/null
    todo=$(mktemp "$S/plan.XXXXXX" 2>/dev/null) || { rmdir "$1" 2>/dev/null; return 1; }
    stage=$1/.$NAME/${todo##*.} k=0 full=1
    ! { echo "$1" > "$todo" && { [ -d "$1/.$NAME" ] || mkdir "$1/.$NAME"; } && mkdir "$stage"; } 2>/dev/null || full=
    while [ -z "$full" ] && read -r what hash file; do k=$((k + 1))
        case $what in put*) cp "$T/got/$hash" "$stage/$k" || { full=1; break; } ;; esac   # half a file may be there
        [ $what != put100755 ] || chmod +x "$stage/$k"
    done < "$2" 2>/dev/null
    [ -z "$full" ] && { cat "$2" && echo end; } >> "$todo" 2>/dev/null && [ "$(tail -n 1 "$todo")" = end ] ||
        { plan_over "$1" "${todo##*.}"; rmdir "$1" 2>/dev/null; return 1; }
    carry_out "$1"
}
drop_plans() {   # drop_plans [FOLDER]: what is to be done there, or anywhere, is not to be done any more
    for one_plan in "$S"/plan.*; do
        ! { { IFS= read -r its_place < "$one_plan"; } 2>/dev/null && { [ -z "$1" ] || [ "$its_place" = "$1" ]; }; } || plan_over "$its_place" "${one_plan##*.}"
    done
}
plan_over() {   # plan_over FOLDER NUMBER: first the list says so, then its working folder goes, then the list
    { echo "$1" > "$S/plan.$2"; rm -rf "${1:?}/.${NAME:?}/${2:?}"; rmdir "$1/.$NAME"; rm -f "${S:?}/plan.$2"; } 2>/dev/null
}
# clear_stages FOLDER: what lies in our name there and is in none of our lists. What version 0.8.1 and those before it have left lay there without a number: the
# state says already that the folder is to be brought to the version, and the files are downloaded once more. A folder with a number is another computer's, or
# was ours before the state was lost: after a day nobody is at work there
clear_stages() {
    [ ! -L "$1/.$NAME" ] || rm -f "$1/.$NAME" 2>/dev/null
    [ -d "$1/.$NAME" ] || return 0
    for f in "$1/.$NAME"/*; do
        [ ! -d "$f" ] || [ -L "$f" ] || [ -n "$(find "$f" -prune -mtime -1)" ] || clear_stage "$f"
    done
    clear_stage "$1/.$NAME"
}
clear_stage() {   # only what a start of ours may have put there
    for q in "$1"/*; do case ${q##*/} in plan|part|note) ;; *[!0-9]*) continue ;; esac; [ -d "$q" ] || rm -f "${q:?}"; done 2>/dev/null
    rmdir "$1" 2>/dev/null
}
can() {   # can FOLDER FILE: may anything be put there, or taken away? Says why not
    if linked "$1" "$2"; then why="$(shown "$2") is behind a link; put a folder in the place of the link, and it goes on" again=; return 1; fi
    q=$1/$2; while [ ! -d "$q" ] || [ "$q" = "$1/$2" ]; do q=${q%/*}; done
    [ -w "$q" ] || chmod u+w "$q" 2>/dev/null
    [ -w "$q" ] || { why="cannot write to $(short "$q")"; return 1; }
}
# finish FOLDER: does what our list for it says, as far as it is not done; no host is asked. Without the last line nothing had begun. Sets incomplete, if a file
# had been damaged on its way: some, if the rest was done, none, if nothing was
finish() {
    why= incomplete=
    if ! planned "$1"; then [ -d "$1/.$NAME" ] || return 0
    elif begun_there; then only_ours; carry_out "$1" later; return
    else plan_over "$1" "${todo##*.}"; fi
    clear_stages "$1"; rmdir "${1:?}" 2>/dev/null; return 0
}
planned() {   # planned FOLDER: is there a list for it? Sets todo, and stage, its working folder
    for todo in "$S"/plan.*; do
        ! { { IFS= read -r its_place < "$todo"; } 2>/dev/null && [ "$its_place" = "$1" ]; } || { stage=$1/.$NAME/${todo##*.}; return 0; }
    done
    return 1
}
begun_there() { [ "$(tail -n 1 "$todo")" = end ]; }
# of the files in $stage those go that are not what the list in $todo says: another one, a link, or one that was not on the disk yet when the power went.
# The numbers of these into $T/damaged
only_ours() {
    : > "$T/damaged"
    sed '1d; $d' "$todo" | awk '$1 ~ /^put/ { print NR, $2 }' > "$T/pieces"
    cut -d' ' -f1 "$T/pieces" | hashed "$stage" | awk '{ print $2, $1 }' > "$T/is"
    while read -r k hash; do
        [ ! -L "$stage/$k" ] && grep -qxF "$k $hash" "$T/is" || { ! there "$stage/$k" || echo "$k" >> "$T/damaged"; rm -rf "${stage:?}/$k"; }
    done < "$T/pieces" 2>/dev/null
}
# carry_out FOLDER [later]: what the list in $todo says. later: at a later start than the one that made it, so what is not in $stage any more is in its place
# already, or was not whole. Else something has taken it away. 1: says why not
carry_out() {
    hold   # these are moments: let them pass even if the machine is shutting down
    # the number of its line goes before each: one with a name that may not be used does not count
    sed '1d; $d' "$todo" | awk '{ print NR, $0 }' | only_fit 3 > "$T/to_place"
    known_files; some_in= incomplete= taken=; [ -z "$2" ] || while read -r k what hash file; do case $what in
        put*) [ -f "$stage/$k" ] || if same "$1/$file" $hash; then some_in=1
            # What is in its place may have been edited since; nothing, what the author had before, or nothing but zeros, is not the new one.
            elif grep -qx "$k" "$T/damaged" || ! there "$1/$file" || authors "$1" "$file"; then incomplete=some; else some_in=1; fi ;;
        drop|away) there "$1/$file" || some_in=1 ;;
    esac; done < "$T/to_place" 2>/dev/null
    # As long as nothing is in its place the folder is as it was, and stays so. Else the rest comes too, and what is lacking once a host answers.
    [ -z "$incomplete" ] || [ -n "$some_in" ] || { incomplete=none; plan_over "$1" "${todo##*.}"; release; return 0; }
    why=; while read -r k what hash file; do can "$1" "$file" || break; done < "$T/to_place"
    what_goes "$1" > "$T/goes"
    if [ -n "$why" ] || { [ -s "$T/goes" ] && ! move_out "$1"; }; then plan_over "$1" "${todo##*.}"; release; return 1; fi
    if [ -n "$incomplete" ]; then echo "$1" >> "$T/mixed"; elif [ -s "$T/to_place" ]; then echo "$1" >> "$T/did"; fi
    while read -r k what hash file; do q=$1/$file
        case $what in
            run) chmod +x "$q" ;;
            drop|away) [ $what = away ] || { same "$q" $hash && rm -f "${q:?}"; } || continue   # it may have been edited since
                while [ "$file" != "${file%/*}" ]; do file=${file%/*}; rmdir "${1:?}/${file:?}" 2>/dev/null || break; done ;;
            put*) [ -f "$stage/$k" ] || { [ -n "$2" ] || taken=$file; continue; }
                why="cannot replace $(shown "$file")" again=" "
                [ -z "$(theirs "$1" "$file")" ] || break   # it has been edited while others were on their way: it moves at the next start
                # What still stands in the way is the author's.
                p=$file; while [ "$p" != "${p%/*}" ]; do p=${p%/*}; [ -d "$1/$p" ] || rm -f "${1:?}/${p:?}" 2>/dev/null; done
                [ ! -d "$q" ] || rm -rf "${1:?}/${file:?}" 2>/dev/null
                mkdir -p "$(dirname "$q")" && [ ! -d "$q" ] && mv -f "$stage/$k" "$q" || break
                why= again= ;;
        esac
    done < "$T/to_place" 2>/dev/null
    [ -n "$why" ] || [ -z "$taken" ] ||
        why="something took $(shown "$taken") away while it was being put there, perhaps a program against viruses" again=" "
    [ -n "$why" ] || plan_over "$1" "${todo##*.}"
    release
    [ -z "$why" ]
}
# what_goes FOLDER: what stands in the place of the files in $stage and is not the author's now; and what the list sends away.
# What lies in a folder that goes itself goes with it and is not named again
what_goes() {
    while read -r k what hash file; do [ -f "$stage/$k" ] || [ $what = away ] || continue
        theirs "$1" "$file"
    done < "$T/to_place" | awk '
        $0 != "" && !was[$0]++ { all[++n] = $0 }   # an empty line would be the whole folder
        END { for (i = 1; i <= n; i++) { p = all[i]; do more = sub("/[^/]*$", "", p); while (more && !(p in was)); if (!more) print all[i] } }'
}
in_way() {   # in_way FOLDER FILE: sets stands, what is in the place of the file or of a folder on the way to it. 1: nothing
    stands=$2; until there "$1/$stands" || [ "$stands" = "${stands%/*}" ]; do stands=${stands%/*}; done
    there "$1/$stands" && { [ "$stands" = "$2" ] || [ ! -d "$1/$stands" ]; }
}
# theirs FOLDER FILE: what stands there and is not the author's now, if anything. See known_files
theirs() { ! in_way "$1" "$2" || authors "$1" "$stands" || note "$stands"; }

# ---- What stands in the way is moved to the computer's folder for temporary files, and a note in the skill's folder says so ----
# These words are read again, from the notes that lie on people's disks (still_away). With others the program would no longer know what
# those tell of, and delete them: new words only beside these.
AT_NOW="is now in " ALL_THERE="all that was there" ALL_IN="all that was in "
# The folder of skills may be another computer's too, or another system's of the same name: only that one can tell what is still there. Up to 0.8.1 no note
# said whose it was, so that counts as ours.
ON=", on " HERE="$HOST ($OS)"; [ "$OS" != Darwin ] || HERE="$HOST (macOS)"
away_for() {   # away_for FOLDER: sets to, where the things of this folder go. 1: says why not
    # A start that was killed may have left an empty one.
    [ -d "$away_to" ] || for left_empty in "$AWAY/$NAME-$skill"-????-??-??-??????; do
        rm -f "$left_empty/note" 2>/dev/null
        [ ! -d "$left_empty" ] || [ -n "$(find "$left_empty" ! -type d 2>&1 | first_line)" ] || find "$left_empty" -depth -type d -exec rmdir {} \; 2>/dev/null
    done
    [ -d "$away_to" ] || away_to=$(mktemp -d "$AWAY/$NAME-$skill-$(date +%Y-%m-%d)-XXXXXX" 2>/dev/null) ||
        { away_to=; why="nothing can be written to $AWAY" again=" "; return 1; }
    # without the dots that would hide it from whoever looks
    to=${1#"$HOME/"}; to=$away_to/$(printf %s "$to" | sed 's,^[./]*,,; s,/[.]*,-,g; s,[[:blank:]],-,g')
    k=1 first_to=$to; while there "$to"; do k=$((k + 1)) to=$first_to-$k; done
}
send_away() {   # send_away THING PLACE: whole, or not at all. far: to another disk. 1: says in said why not
    [ -L "$1" ] || [ -w "$1" ] || chmod u+w "$1" 2>/dev/null
    if mkdir -p "$(dirname "$2")" && if [ -n "$far" ]; then copy_away "$1" "$2"; else mv "$1" "$2"; fi; then
        find "$2" ! -type l -exec touch -a {} +; return 0   # the system clears by the last use: what is old already would be gone tomorrow
    fi 2> "$T/said"
    said=$(head -n 1 "$T/said"); said=${said##*: }; return 1   # what lies there now stays: nobody can tell whether mv has copied after all, and begun to delete
}
# copy_away THING PLACE: it is copied, the copy is held against what is there, and only then that is deleted. A folder that goes as a whole only gets another
# name here, and go_on deletes it: if that is broken off or cannot be done, the half of it must not pass for what was there
copy_away() {
    cp -RPp "$1" "$2"
    if copied "$1" "$2"; then
        case $1 in */".$NAME."*/old) mv "$1" "${1%old}gone" && return 0; clear_away "$2" 2>/dev/null; return 1 ;; esac
        clear_away "$1"; ! there "$1"; return $?
    fi
    echo "the copy is not the same" >&2; clear_away "$2" 2>/dev/null; return 1
}
# copied THING COPY: is all of it in the copy, each file the same? A name may have a line break in it, so there is no list; and what cannot
# be read is not the same
copied() {
    [ -z "$(find "$1" -exec sh -c 'it=$1 copy=$2; shift 2
        for a; do b=$copy${a#"$it"}
            if [ -L "$a" ]; then [ -L "$b" ] && [ "$(readlink "$a")" = "$(readlink "$b")" ]
            elif [ -L "$b" ]; then false
            elif [ -d "$a" ]; then [ -d "$b" ]
            elif [ -f "$a" ]; then [ -f "$b" ] && cmp -s "$a" "$b"
            else [ -e "$b" ]; fi || echo no
        done' - "$1" "$2" {} + 2>/dev/null || echo no)" ]
}
# clear_away THING: also with folders in it that nothing may be written in
clear_away() { [ -L "$1" ] || find "$1" -type d -exec chmod u+rwx {} \; ; rm -rf "${1:?}"; }
move_out() {   # move_out FOLDER: all that $T/goes names. 1: says why not; then all is as it was
    while IFS= read -r thing; do
        (cd "$1" && find "./$thing" ! -type d) || { why="$(shown "$thing") cannot be moved to $AWAY: not all of it can be read" again=" "; return 1; }
    done < "$T/goes" > "$T/part" 2>/dev/null
    sed 's,^\./,,' "$T/part" | sort > "$T/names_there"
    move_away "$1" "$1" "$1" "$(ten_of "$T/names_there")" "$stage"
}
# move_away FOLDER FROM AT NAMES WORKING_FOLDER: what $T/goes names in FROM goes, an empty line is FROM itself. First the note, in the
# folder AT, so that nothing is ever moved without one. 1: something cannot be moved, says why; then all is as it was
move_away() {
    why=; away_for "$1" || return 1
    rm -f "$T/note.was"; [ ! -f "$3/$NOTE" ] || cp "$3/$NOTE" "$T/note.was"
    # Neither mv nor df says for certain whether something would only be renamed; a hard link is made on one disk only.
    far=1; { ! { echo > "$5/note" && ln "$5/note" "$away_to/note"; } || far=; rm -f "$5/note" "$away_to/note"; } 2>/dev/null
    if write_note "$3" "$4" "$5" "$2"; then
        while IFS= read -r thing; do said=
            send_away "$2${thing:+/$thing}" "$to${thing:+/$thing}" || {
                why="$([ -z "$thing" ] && echo it || shown "$thing") cannot be moved to $AWAY${said:+: $said}" again=" "; break
            }
        done < "$T/goes"
        [ -n "$why" ] || { printf '%s\t%s\t%s\n' "$1" "$4" "$to" >> "$T/moved"; return 0; }
        while IFS= read -r thing; do
            ! there "$to${thing:+/$thing}" || there "$2${thing:+/$thing}" || send_away "$to${thing:+/$thing}" "$2${thing:+/$thing}"
        done < "$T/goes"
    else why="cannot write there" again=" "; fi
    # part of it is there still, and the note has to say so
    if [ -n "$(find "$to" ! -type d 2>/dev/null | first_line)" ]; then [ "$2" = "$3" ] || cp "$3/$NOTE" "$2/$NOTE" 2>/dev/null
    else note_as_before "$3" 2>/dev/null; fi
    return 1
}
note_as_before() {   # note_as_before FOLDER: nothing has moved after all
    if [ -f "$T/note.was" ]; then cp "$T/note.was" "$1/$NOTE"; else rm -f "${1:?}/${NOTE:?}" 2>/dev/null; fi
    [ -z "$away_to" ] || find "$away_to" -depth -type d -exec rmdir {} \; 2>/dev/null
}
# write_note FOLDER NAMES WORKING_FOLDER [ANOTHER_FOLDER]: what goes now, and to where, after what the note says already, and what that of
# the other folder says
write_note() {
    { still_away "$1" all; [ "${4:-$1}" = "$1" ] || still_away "$4" all; } | awk -F'\t' '!was[$3]++' > "$T/still"; [ -n "$2" ] || [ -s "$T/still" ] || return 0
    { note "Written by $NAME, for the person whose computer this is." \
        "What stood in the way of the author's files was moved out of this folder, not deleted. It is in the computer's folder for temporary files, which the system clears by itself: if you need any of it, copy it back soon. What is not there any more is gone. Otherwise nothing has to be done, and this note may be deleted."
        while IFS='	' read -r at names_then at_now; do note "$at: $names_then" "$AT_NOW$at_now"; done < "$T/still"
        [ -z "$2" ] || note "$(date '+%Y-%m-%d %H:%M')$ON$HERE: $2" "$AT_NOW$to"; } | tr '\037' ' ' > "$T/note"
    cp "$T/note" "$3/note" 2>/dev/null && mv -f "$3/note" "$1/$NOTE"
}
# still_away FOLDER [all]: what its note tells of and what is still there: "time<TAB>names<TAB>place". all: also what may be there on another computer, for a
# year: no system keeps it longer. What is there is ours, whatever name the computer had when it was moved
still_away() {
    [ -f "$1/$NOTE" ] || return 0
    year_ago=$(date +%Y%m%d); year_ago=$((year_ago - 10000))
    while IFS= read -r line; do case $line in
        "$AT_NOW"*) at_now=${line#"$AT_NOW"}
            (cd "$at_now" && find . ! -type d | sed 's,^\./,,' | sort) > "$T/names_there" 2>/dev/null
            [ -s "$T/names_there" ] || {
                case ${said%%: *} in *"$ON$HERE") ;; *"$ON"*) [ -z "$2" ] || [ "$(echo "$said" | cut -c1-10 | tr -cd 0-9)" -lt $year_ago ] ||
                    printf '%s\t%s\t%s\n' "${said%%: *}" "${said#*: }" "$at_now" ;; esac 2>/dev/null
                continue
            }
            # a break may have come before all of them had gone
            case ${said#*: } in "$ALL_THERE"|"$ALL_IN"*) names_then=${said#*: } ;; *) names_then=$(ten_of "$T/names_there") ;; esac
            printf '%s\t%s\t%s\n' "${said%%: *}" "$names_then" "$at_now" ;;
        *) said=$line ;;
    esac; done < "$1/$NOTE"
}
# note_over FOLDER: is nothing that its note tells of there any more?
note_over() { [ ! -f "$1/$NOTE" ] || [ -n "$(still_away "$1" all)" ] || rm -f "${1:?}/${NOTE:?}" 2>/dev/null; }
moved_away() {   # moved_away FOLDER NAMES PLACE [WHOSE], for people
    out_of=$1; case $2 in "$ALL_IN"*) out_of=${2#"$ALL_IN"}; case $out_of in "~"/*) out_of=$HOME${out_of#"~"} ;; esac ;; esac
    in_these=$(echo "$out_of" | programs_with | listed_in -); in_these=${in_these:-$(short "$out_of")}
    case $2 in
        "$ALL_THERE") k=$(record_of "$T/dir" "$out_of")
            is "${k%% *}" "$HOLDS" && k="Replaced in" || k="Taken out of"; k="$k $in_these: ${4:-$ALL_THERE}" ;;
        "$ALL_IN"*) k="Taken out of $in_these: ${4:-$ALL_THERE}" ;;
        *) k="Moved out of the skill's folder in $in_these: $2" ;;
    esac
    note "$k. Now in $(note "$3" | whole), until the system clears it."
}
# whose_was FOLDER: the skill there that gives way as a whole
whose_was() { D=$1 awk -F'\t' '$1 == "whose" && $2 == ENVIRON["D"] { print $3; exit }' "$T/before" 2>/dev/null; }
tell_moved() {   # what this start has moved, once
    ! told_of "$skill" || { sed -n "s/^$skill$TAB//p" "$T/told_then"; grep -v "^$skill$TAB" "$T/told_then" > "$T/told_now"; mv "$T/told_now" "$T/told_then"; }
    [ -s "$T/moved" ] || return 0
    while IFS='	' read -r d names_then at_now; do
        whose=; case $names_then in "$ALL_THERE"|"$ALL_IN"*) whose=$(whose_was "$d")
            [ -n "$whose" ] || [ -z "$until_now" ] || ! grep -qxF "$d" "$T/former" || whose="the skill from $until_now" ;; esac
        moved_away "$d" "$names_then" "$at_now" "$whose"
    done < "$T/moved"; rm -f "$T/moved"
}
# tell_later: the texts are made while this skill is in hand, for its programs are named; they are said with what else is told of it, or by done_before
tell_later() { tell_moved | sed "s/^/$skill$TAB/" > "$T/told_new"; cat "$T/told_new" >> "$T/told_then"; }
told_of() { grep -q "^$1$TAB" "$T/told_then" 2>/dev/null; }


# ---- Another skill gives way as a whole. All of it happens in a hidden folder beside its place, by renaming: "part", ours that is being
# built; "new", ours that is whole; "old", what was there, on its way to the folder for temporary files; "gone", what has been copied there and
# is only to be deleted. So what lies there tells the next start what is left to do: it always goes on and never back, but for an old one that
# cannot be moved ----
beside() { echo "${1%/*}/.$NAME.${1##*/}"; }   # beside FOLDER
exchange() {   # exchange FOLDER [PLAN]: ours comes in the place of what is there; without PLAN nothing does. 1: says why not
    by=$(beside "$1")
    if [ ! -L "$1" ] && [ -e "$1/.git" ]; then ! unsent "$1" || return 1; fi
    ! left_over "$1" || return 1
    why="cannot write there" again=" "
    mkdir "$by" 2>/dev/null || return 1
    if [ -n "$2" ]; then { place "$by/part" "$2" && mv "$by/part" "$by/new"; } 2>/dev/null || {
        drop_plans "$by/part"; rm -rf "${by:?}" 2>/dev/null; return 1; }; fi
    hold
    if mv "$1" "$by/old" 2>/dev/null; then go_on "$1"
    else
        rm -rf "${by:?}/new" 2>/dev/null; rmdir "$by" 2>/dev/null
        why="it cannot be replaced: nothing may be written there, or something is at work in this folder" again=" "; false
    fi
    result=$?; release; return $result
}
# left_over FOLDER: is there anything still of a former folder that has been copied away? It is deleted now. 0: it cannot be, says so in why
left_over() {
    left_in=$(beside "$1"); there "$left_in/gone" || return 1
    clear_away "$left_in/gone" 2>/dev/null; rmdir "$left_in" 2>/dev/null
    there "$left_in/gone" && why="$(short "$left_in") cannot be deleted; nothing in it is needed any more" again=" "
}
go_on() {   # go_on FOLDER: what is left of an exchange; no host is asked. Sets came, if ours has come there. 1: says why not
    by=$(beside "$1") why= again= came=; there "$by" || return 0
    hold; drop_plans "$by/part"; rm -rf "${by:?}/part" 2>/dev/null
    was_full=; ! filled "$1" || was_full=1   # looked at once: if somebody fills the place while the former folder is on its way, ours waits, and the note in it
    at=$(ok_ones | first_line)   # where the note goes: into what is or will be in the place, else beside ours in another program
    if [ -n "$was_full" ] && [ -d "$1" ] && [ ! -L "$1" ]; then at=$1; elif [ -d "$by/new" ] && [ -z "$was_full" ]; then at=$by/new; fi
    # a link, or a start was killed when all of it had gone
    if [ -L "$by/old" ] || [ -z "$(find "$by/old" ! -type d 2>&1 | first_line)" ]; then clear_away "$by/old" 2>/dev/null
    elif [ -e "$by/old" ]; then
        names=$ALL_THERE; [ -d "$by/new" ] || names="$ALL_IN$(short "$1")"
        why="it stays until the skill is in place elsewhere" again=" "; echo > "$T/goes"
        if [ -z "$at" ] || ! move_away "$1" "$by/old" "$at" "$names" "$by"; then   # it comes back to its place
            { ! filled "$1" && { ! there "$1" || rmdir "$1"; } && mv "$by/old" "$1"; } 2>/dev/null || why="$why; what was there before is in $(short "$by/old")"
            back=$1; [ ! -e "$by/old" ] || back=$by/old
            clear_beside "$back"; release; return 1
        fi
    fi
    ! there "$by/gone" || clear_away "$by/gone" 2>/dev/null
    if [ -d "$by/new" ] && [ -z "$was_full" ]; then   # else somebody has put something there since, and it is theirs
        [ ! -d "$1" ] || { write_note "$by/new" "" "$by" "$1" && rm -f "${1:?}/${NOTE:?}" && rmdir "$1"; } 2>/dev/null
        { ! there "$1" && mv "$by/new" "$1"; } 2>/dev/null || { why="cannot write there" again=" "; release; return 1; }
        came=1
    fi
    clear_beside "$at" || { release; return 1; }
    release
}
# clear_beside FOLDER: ours in $by is not needed any more. A start that was killed may have moved a part already, and the note in ours alone
# says to where: FOLDER has to say it before ours goes. 1: it cannot, so ours stays; says so in why
clear_beside() {
    if [ -z "$(still_away "$by/new" all)" ] || { [ -n "$1" ] && write_note "$1" "" "$by" "$by/new"; } 2>/dev/null; then
        rm -rf "${by:?}/new" "${by:?}/note" 2>/dev/null; rmdir "$by" 2>/dev/null; return 0
    fi
    why="${why:+$why; }where the former files are is said in $(short "$by/new/$NOTE")" again=" "; return 1
}
# moved_before FOLDER: what had to give way there may have been moved by the start that was killed. It is said now, by the last line of the note
moved_before() {
    still_away "$1" | tail -n 1 | while IFS='	' read -r _ names_then at_now; do
        printf '%s\t%s\t%s\n' "$1" "$names_then" "$at_now" > "$T/part"; grep -qxF -f "$T/part" "$T/moved" 2>/dev/null || cat "$T/part" >> "$T/moved"
    done
}
was_done() { grep -q "/$1\$" "$T/did"; }   # was_done SKILL: have any files of it been touched since that was last told?
# all_told SKILL: of this one no more is to be said, nor of what an exchange has put together beside its place
all_told() { grep -v -e "/$1\$" -e "/\.$NAME\.$1/part\$" "$T/did" > "$T/part"; mv "$T/part" "$T/did"; }
# of which other skills was that finished, and what had to give way there? To be said whatever comes of the command itself
done_before() {
    [ -s "$T/did" ] || [ -s "$T/told_then" ] || return 0
    say "What had been broken off is finished: $({ sed 's,.*/,,' "$T/did"; cut -f1 "$T/told_then" 2>/dev/null; } | awk '!was[$0]++' | listed_in -)."
    [ ! -s "$T/told_then" ] || cut -f2- "$T/told_then" | say_all
    : > "$T/did"; : > "$T/told_then"
}
go_on_all() {   # whatever was broken off comes to its end; no host is asked. What does not, into $T/stuck, for people
    : > "$T/stuck"; : > "$T/mixed"; : > "$T/dir.new"
    while read -r was with d <&4; do
        came=
        case $was in
            in|out) begun=; at_side=$(beside "$d"); ! there "$at_side/old" && ! there "$at_side/gone" || begun=1   # else nothing there had been changed yet
                go_on "$d" && { { [ -z "$came" ] && { [ -z "$begun" ] || there "$at_side/gone"; }; } || {
                    echo "$d" >> "$T/did"; [ -z "$came" ] || moved_before "$d"; }; } ;;
            *) if [ -e "$d/.git" ]; then mend "$d"
                else   # a note that is not older than the list of what is to be done was written for it
                    ! planned "$d" || ! begun_there || { came=1; [ ! -f "$d/$NOTE" ] || [ "$todo" -nt "$d/$NOTE" ] || moved_before "$d"; }
                    left_by=; [ ! -f "$d/.$NAME/plan" ] || left_by=1   # what version 0.8.1 or one before it has left is not gone on with, but begun anew
                    # Without its SKILL.md it would pass for one whose owner has deleted the skill: it is still to be put there.
                    if finish "$d"; then
                        [ "$incomplete" != none ] || came=
                        [ -z "$left_by" ] || echo "$d" >> "$T/mixed"
                        [ -z "$left_by" ] && [ "$incomplete" != some ] || [ -f "$d/SKILL.md" ] || was=add with=- came=
                    else   # something is in the way, and the list is no more
                        [ -z "$came" ] || [ -f "$d/SKILL.md" ] || planned "$d" || { [ "$was" != yes ] || with=-; was=add; }; false
                    fi
                fi ;;
        esac || { came=; note "$(echo "$d" | whole): $why." >> "$T/stuck"; }
        ! left_over "$d" || note "$(echo "$d" | whole): $why." >> "$T/stuck"
        # What a person changes there from now on is an edit of this version. If the state was lost nobody knows which it is.
        [ -z "$came" ] || { was=new; if [ -n "$version" ]; then with=$version; remember "$version" "$T/file"; else unlooked || with='?'; fi; }
        echo "$was $with $d" >> "$T/dir.new"
    done 4< "$T/dir"
    mv "$T/dir.new" "$T/dir"
}
see_out() {   # what gives way with nothing in its place goes last, when ours is everywhere
    : > "$T/dir.new"
    while read -r was with d <&4; do
        if [ "$was" = out ]; then
            why= again=
            if go_on "$d"; then { gives_way "$d" "$with" && ! exchange "$d"; } || left_over "$d" || continue; fi
            went_wrong "$d"
        fi
        echo "$was $with $d" >> "$T/dir.new"
    done 4< "$T/dir"
    mv "$T/dir.new" "$T/dir"
}
git_works() {   # on a Mac without developer tools a call of git opens a window
    command -v git >/dev/null && { [ "$OS" != Darwin ] || [ "$(command -v git)" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1; }
}
git_says=/dev/null   # where git's complaints go
# clone_git CLONE COMMAND…: asks this very folder's repository, whatever the environment says or lies above it. Git's index is left to the
# person's own git, and whether a file may be started is no edit. It starts nothing that the clone's own settings or its files name: no hook, no monitor, no
# filter, no other program for the network, and it does not go into submodules, which have settings of their own: they are asked one by one (edits_in). What
# the person has set up for all their repositories goes on (docs/folders.md). Where it cannot be kept from that, only the addresses are read
clone_git() {
    in=$1; shift; what_it_starts || case $1 in config|remote) ;; *) return 1 ;; esac
    case "$1 $2" in
        status*|diff*) git_command=$1; shift; set -- "$git_command" --ignore-submodules=dirty "$@" ;;
        *checkout*) rm -f "$T/starts" ;;   # its settings may take in a file of the version
    esac
    while IFS= read -r setting; do set -- -c "$setting" "$@"; done < "$T/starts.off"
    (
        its_own_git; exec git -C "$in" --work-tree=. -c core.fileMode=false -c core.quotePath=false -c diff.renames=false \
            -c core.hooksPath=/dev/null -c core.fsmonitor=false -c core.alternateRefsCommand=true \
            -c credential.helper= -c submodule.recurse=false -c fetch.recurseSubmodules=false \
            -c gc.auto=0 -c maintenance.auto=false -c http.saveCookies=false "$@"
    ) 2>"$git_says" </dev/null
}
# what_it_starts: which filters, hooks and the like has the clone $in in settings of its own, and where do they write? Into $T/starts.off what turns them off,
# one setting a line: what the person has under the same name for all their repositories, else nothing. Asked once; $T/starts says for which. 1: git cannot be
# kept from it, and $T/starts.why says what it is
what_it_starts() {
    ! { { IFS= read -r asked_in < "$T/starts"; } 2>/dev/null && [ "$asked_in" = "$in" ]; } || { [ ! -s "$T/starts.why" ]; return; }
    its_keys='filter\..*\.(clean|smudge|process)|hook\..*|http\..*\.savecookies|include(if\..*)?\.path'
    its_keys="^($its_keys|lfs\.(storage|(extension|customtransfer)\..*|(.*\.)?standalonetransferagent))\$"
    for whose in system global local worktree; do
        just_git config --$whose --includes -z --get-regexp "$its_keys" | tr '\n\0' '\001\n' | sed "s/^/$whose /"
    done > "$T/starts.set"
    awk '{
        whose = $1; $0 = substr($0, length(whose) + 2); n = index($0, "\001"); key = n ? substr($0, 1, n - 1) : $0
        if (whose == "system" || whose == "global") { persons[key] = n ? substr($0, n + 1) : ""; next }
        name = key; sub(/\.[^.]*$/, "", name)
        # With a = in the name git takes no setting from the command line, and Git LFS, which the person may have for all repositories, takes none as empty.
        if (key ~ /^include/) next
        if (key == "lfs.storage") off[key] = persons[key]
        else if (key ~ /=|^lfs/) print "=" key
        else if (key ~ /^http/) off[key] = "false"
        else if (key ~ /^hook/) off[name ".enabled"] = "false"
        else { off[key] = persons[key]; if (persons[key] == "") off[name ".required"] = "false" }
    } END { for (key in off) print key "=" off[key] }' "$T/starts.set" > "$T/starts.off"
    stopped_by=$(sed -n 's/^=//p' "$T/starts.off" | first_line)
    [ -z "$stopped_by" ] || stopped_by="its own git settings name a program that git could not be kept from starting, $(shown "$stopped_by"), so it is left as it is; without that setting it would be updated"
    # A file of the skill among its settings: what a version brings there would hold in the middle of the checkout already.
    [ -n "$stopped_by" ] || ! grep -q -i -e '^local include' -e '^worktree include' "$T/starts.set" || {
        for whose in local worktree; do just_git config --$whose --includes --show-origin -z --get-regexp '^include(if\..*)?\.path$'; done |
            tr '\n\0' '\001\n' > "$T/starts.from"
        while IFS= read -r its_origin && IFS= read -r taken_in; do
            taken_in=${taken_in#*"$(printf '\001')"} its_origin=${its_origin#file:}
            case $its_origin in /*) ;; *) its_origin=$in/$its_origin ;; esac
            case $taken_in in
                "~/"*) leads_to=$HOME/${taken_in#"~/"} ;;
                "~"*) leads_to= ;;   # the home folder of somebody else
                /*) leads_to=$taken_in ;;
                *) leads_to=$(dirname "$its_origin")/$taken_in ;;   # it counts from the file that says it
            esac
            [ -z "$leads_to" ] || leads_to=$(real_path "$leads_to")
            case $leads_to in ''|*/../*) ;; "$(real_path "$in")"/.git/*) continue ;; "$(real_path "$in")"/*) ;; *) continue ;; esac
            echo "$taken_in"
        done < "$T/starts.from" > "$T/starts.may"
        [ -s "$T/starts.from" ] || echo include.path > "$T/starts.may"   # a git before 2.8 does not say where it stands
        stopped_by=$(first_line < "$T/starts.may")
        [ -z "$stopped_by" ] || stopped_by="its own git settings take in a file that a new version may change, $(shown "$stopped_by"), so it is left as it is; without that setting it would be updated"
    }
    # Git writes through a link, into whatever it leads to. Not among the hooks, nor where the objects lie; each repository within it is asked by itself.
    [ -n "$stopped_by" ] || {
        just_git rev-parse --git-dir --git-common-dir | sort -u | while IFS= read -r its_git; do
            (cd "$in" && cd "$its_git" && find . \( -path ./hooks -o -path ./modules -o -path ./worktrees -o -path ./objects/pack \
                -o -path './objects/[0-9a-f][0-9a-f]' \) -prune -o -type l -print 2>/dev/null) || echo '?'
        done | sed 's,^\./,,' > "$T/starts.may"
        stopped_by=$(first_line < "$T/starts.may")
        case $stopped_by in '') ;; '?') stopped_by="not all in its .git can be read, so it is left as it is" ;;
            *) stopped_by="there is a link within its .git, $(shown "$stopped_by"), and git would write into what it leads to, so it is left as it is; a new clone in its place would be updated" ;;
        esac
    }
    [ -z "$stopped_by" ] || : > "$T/starts.off"
    echo "$stopped_by" | grep . > "$T/starts.why"; echo "$in" > "$T/starts"; [ -z "$stopped_by" ]
}
just_git() ( its_own_git; exec git -C "$in" "$@" 2>/dev/null </dev/null )   # just_git COMMAND…: what asks the clone $in itself and starts nothing
its_own_git() {   # for every call of git, in a process of its own: the repository of $in and no other, no question to a person, and these ways to the network
    unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY
    export GIT_ALLOW_PROTOCOL="${WEB%%:*}:https:ssh" GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=false GIT_PAGER=cat GIT_OPTIONAL_LOCKS=0
    export GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh} -oBatchMode=yes -oConnectTimeout=20" GIT_CEILING_DIRECTORIES="$(dirname "$in")"
}
# by_filter: to stand behind what is said of edits in the clone that was asked last
by_filter() {
    k=$(sed -n 's/^filter\.\(.*\)\.required=false$/\1/p' "$T/starts.off" | first_line)
    [ -z "$k" ] || echo " (perhaps it is only its own git filter, $(shown "$k"), that makes it look so: this program does not start it)"
}
# names_by CLONE COMMAND… -z …: without -z git writes a name with a quote mark or a backslash in another way
names_by() { clone_git "$@" | tr '\0' '\n' | sort; }
# edits_in CLONE: the edited files in it and in the repositories within it (git submodule), as git status names them. In a process of its own, for it calls
# itself. 1: git gives no answer about one of them
edits_in() (
    clone_git "$1" status --porcelain --untracked-files=no && inside=$(clone_git "$1" ls-files -s) || exit 1
    while IFS= read -r one; do
        case $one in '"'*) exit 1 ;; esac   # a name that git writes in another way
        [ -z "$one" ] || [ ! -e "$1/$one/.git" ] || edits_in "$1/$one" || exit 1
    done <<EOF
$(echo "$inside" | sed -n "s/^160000 [^$TAB]*$TAB//p")
EOF
)
# unsent CLONE: is there something in it that nobody else has, an edit of a file that git knows, a commit or a stash, or does another folder
# live from its repository? Then it stays where it is. New files do not count, they move with it. What git cannot tell counts. Says in why
unsent() {
    # A clone of one commit at a tag has no remote branch, but git notes where it was cut off.
    git_works || { why="git is not installed, so nobody can tell whether all in this folder is pushed, and it is left as it is"; return 0; }
    why="git gives no answer about this folder, so it is left as it is"
    edits=$(edits_in "$1") &&
        commits=$(clone_git "$1" rev-list -n 1 HEAD --branches --not --remotes $(cat "$1/.git/shallow" 2>/dev/null) --) &&
        trees=$(clone_git "$1" worktree list --porcelain) || { [ ! -s "$T/starts.why" ] || why=$(cat "$T/starts.why"); return 0; }
    why="there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first"
    [ -z "$edits" ] || why="$why$(by_filter)"
    [ -z "$edits$commits" ] && ! clone_git "$1" rev-parse -q --verify refs/stash >/dev/null || return 0

    why="it shares its repository with other folders (git worktree or submodule), so it is left as it is; git worktree prune forgets those that are gone"
    [ -d "$1/.git" ] && [ "$(echo "$trees" | grep -c '^worktree ')" = 1 ] || return 0
    why=; return 1
}
# git_file CLONE NAME: where git keeps it
git_file() { f=$(clone_git "$1" rev-parse --git-path "$2") || return 1; case $f in /*) echo "$f" ;; *) echo "$1/$f" ;; esac; }
# the versions that this program has brought
brought() { printf '%s\n' "${version_at:-$(noted "$skill" version_at 2>/dev/null)}" "${changed%%...*}" | grep -E '^[0-9a-f]{40,64}$'; }
# journal CLONE BRANCH: which commits this branch of a remote has had
journal() { j=$(git_file "$1" "logs/refs/remotes/$2") && cut -d' ' -f1,2 "$j" 2>/dev/null | tr ' ' '\n' | grep -v '^0*$' | tail -n 300; }
CANNOT="some of its files could not be replaced: another program is using them, or they may not be changed"
# begun_at CLONE: the versions that it was being brought to and has not come to. The clone itself remembers them: by then the
# state may know of a later one only. It is asked even where nothing else may be. Where git itself gives no answer, that passes for "nothing was begun"
begun_at() ( in=$1; just_git for-each-ref --format='%(objectname)' "refs/$NAME" )
# is there such a version, in a folder that may be no clone?
is_begun() { [ -e "$1/.git" ] && git_works && [ -n "$(begun_at "$1")" ]; }
forget_begun() { clone_git "$1" for-each-ref --format='%(refname)' "refs/$NAME" | while read -r r; do clone_git "$1" update-ref -d "$r"; done; }
# mend CLONE: an update of it that was broken off is taken back, so that it can begin anew: the files between the two versions are again as
# in HEAD. What is neither's is moved away. 1: not all of them are, says in why
mend() {
    drop_plans "$1"; clear_stages "$1"; git_works || return 0
    for at_last in $(begun_at "$1"); do
        in=$1; what_it_starts || { why=$(cat "$T/starts.why"); return 1; }
        ! stuck "$1" || return 1
        names_by "$1" diff -z --name-only HEAD "$at_last" > "$T/between"
        names_by "$1" diff -z --name-only --diff-filter=A HEAD "$at_last" > "$T/came"
        names_by "$1" diff -z --name-only --diff-filter=D HEAD "$at_last" > "$T/leaves"
        : > "$T/back"; while IFS= read -r f; do
            # Git would delete what stands there without a word: a file that is somebody's, a folder with something in it, a file where the folder has to be.
            if linked "$1" "$f" || { in_way "$1" "$f" && ! of_either "$1" "$stands" "$at_last"; }; then
                # the version does not have it: what the person has made of it is in nobody's way
                [ ! -f "$1/$f" ] || ! grep -qxF -e "$f" "$T/leaves" || continue
                { grep -qxF -e "$f" "$T/came" && ! alone "$1" "$f"; } || echo "away - $f"   # nor is this in the way of the former version
            fi
            printf '%s\n' "$f" >> "$T/back"
        done < "$T/between" > "$T/theirs"
        [ ! -s "$T/theirs" ] || place "$1" "$T/theirs" || return 1
        why=$CANNOT again=" "
        while IFS= read -r f; do
            clone_git "$1" --literal-pathspecs reset -q HEAD -- "$f"; ! alone "$1" "$f" || rm -f "${1:?}/${f:?}" 2>/dev/null || return 1
            while [ "$f" != "${f%/*}" ]; do f=${f%/*}; rmdir "${1:?}/${f:?}" 2>/dev/null || break; done
        done < "$T/came"
        comm -23 "$T/back" "$T/came" > "$T/raw"; mv "$T/raw" "$T/back"
        while IFS= read -r f; do
            clone_git "$1" --literal-pathspecs reset -q HEAD -- "$f"; clone_git "$1" --literal-pathspecs checkout -q -- "$f"
        done < "$T/back"
        [ -z "$(names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/back")" ] || return 1
        why= again=; clone_git "$1" update-ref -d "refs/$NAME/$at_last"
    done
}
# same_as CLONE COMMIT FILE
same_as() { [ -f "$1/$3" ] && [ ! -L "$1/$3" ] && ! linked "$1" "$3" && [ "$(clone_git "$1" hash-object -- "$3")" = "$(clone_git "$1" rev-parse "$2:$3")" ]; }
# alone FOLDER FILE: does something stand just there, which is no folder?
alone() { ! linked "$1" "$2" && there "$1/$2" && { [ -L "$1/$2" ] || [ ! -d "$1/$2" ]; }; }
of_either() {   # of_either CLONE THING COMMIT: is it as in that commit or in HEAD, or empty? A folder, if all that is in it is
    if [ -d "$1/$2" ] && [ ! -L "$1/$2" ]; then find "$1/$2" ! -type d > "$T/inside" 2>/dev/null || return 1   # what cannot be read is somebody's
        while IFS= read -r q; do of_either "$1" "${q#"$1/"}" "$3" || return 1; done < "$T/inside"
    else { [ ! -L "$1/$2" ] && [ ! -s "$1/$2" ]; } || same_as "$1" "$3" "$2" || same_as "$1" HEAD "$2"; fi
}
from_remote() {   # from_remote CLONE COMMAND…: what needs the network, without a question or a window for a login
    (trap - HUP INT TERM; by_proxy; export GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=60; clone_git "$@")
}
stuck() {   # stuck CLONE: is git at work there, did it leave its lock, or is something of the person's half done? Says in why
    at_work=$(git_file "$1" index.lock)
    [ -z "$at_work" ] || [ ! -e "$at_work" ] || {
        why="git is at work in this folder, or was broken off there; if no git is running, delete $(short "$at_work")"; return 0
    }
    why="a merge, rebase or the like is not finished in this folder, so it is left as it is; finish it or break it off first"
    for k in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_LOG rebase-merge rebase-apply; do
        ! { at_work=$(git_file "$1" $k) && [ -e "$at_work" ]; } || return 0
    done
    why=; return 1
}
version_in() {   # version_in CLONE COMMIT
    clone_git "$1" ls-tree -r -z "$2" | tr '\0' '\n' | sed 's/^\([0-9]*\) [a-z]* \([0-9a-f]*\)	/\1 \2 /' | sort -k3 > "$T/then"; version_of "$T/then"
}
# goes_on CLONE: does HEAD stand on the version?
goes_on() { met=$(clone_git "$1" merge-base "$version_at" HEAD) && [ "$(version_in "$1" "$met")" = "$version" ]; }
# is_later CLONE: than the version is HEAD, where the one does not stand on the other? Only the dates can tell
is_later() { [ "$(time_of "$1" HEAD)" -gt "$(time_of "$1" "$version_at")" ]; }
time_of() { clone_git "$1" log --no-show-signature -1 --format=%ct "$2"; }   # time_of CLONE COMMIT
# has_version CLONE: has its HEAD the version, or a later one, or commits of the person's that stand on it? Nothing is fetched. No: then something
# has put it back, or only pull can tell. 2: git gives no answer, or may not be asked
has_version() {
    clone_git "$1" rev-parse -q --verify HEAD >/dev/null || return 2
    head_has=$(version_in "$1" HEAD); [ "$head_has" != "$version" ] && [ "$head_has" != "${waiting:-$version}" ] && ! goes_on "$1" || return 0
    clone_git "$1" cat-file -e "$version_at^{commit}" && ! clone_git "$1" merge-base --is-ancestor HEAD "$version_at" && ! own_commits "$1" && is_later "$1" ||
        return 1
}
pull() {   # pull CLONE: a clone belongs to git: it brings the version, and what the person has edited stays, or it is refused
    git_works || { unsent "$1"; return 1; }
    in=$1; what_it_starts || { why=$(cat "$T/starts.why"); return 1; }
    mend "$1" || return 1
    # A clone is whole at any moment of this, so this one may be broken off, even where nothing else may.
    from_remote "$1" fetch -q "$WEB$host/$repo.git" "$version_at" >/dev/null 2>&1 ||
        { why="git could not fetch the new version" again=" "; return 1; }
    [ "$(version_in "$1" "$version_at")" = "$version" ] || { why="git has fetched something else than the version expected" again=" "; return 1; }
    # else it has this version, a person has pulled a later one, or their commits stand on this one
    if ! clone_git "$1" merge-base --is-ancestor "$version_at" HEAD && ! { own_commits "$1" && goes_on "$1"; }; then
        ! stuck "$1" || return 1
        came_from=$(clone_git "$1" rev-parse HEAD) from_branch=$(clone_git "$1" symbolic-ref -q --short HEAD); to_branch=$from_branch
        if ! clone_git "$1" merge-base --is-ancestor HEAD "$version_at"; then
            ! own_commits "$1" || {
                why="it has commits that are not in $(shown "$branch") of $(label), so it is left as it is; merge the new version into them, or, once all that is yours is pushed, put the version in its place by the command install, with the address of its page and the name of the program"
                return 1
            }
            ! is_later "$1" || return 0   # the author has rewritten the history, and it never goes back
            [ "$to_branch" = "$branch" ] || to_branch=   # another branch of the person's stays where it is
        fi
        f=$(changed_by_both "$1")
        [ -z "$f" ] || {
            why="you have changed $(shown "$f") in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash$(by_filter)"
            return 1
        }
        # All or nothing: else a file that could not be replaced would pass for one that the person has edited.
        clone_git "$1" update-ref "refs/$NAME/$version_at" "$version_at"
        go_to "$1" "$version_at" "$to_branch" || {
            said=$why may_help=$again; clone_git "$1" update-ref "refs/$NAME/$came_from" "$came_from"
            ! go_to "$1" "$came_from" "$from_branch" || forget_begun "$1"; why=$said again=$may_help; return 1
        }
        echo "$1" >> "$T/did"
    fi
    forget_begun "$1"
    take_along "$1"
}
go_to() {   # go_to CLONE COMMIT BRANCH: what the person has edited or added stays, and where that is not possible it is refused
    names_by "$1" diff -z --name-only HEAD "$2" > "$T/others"
    # one that the person has taken out of git themselves stays
    names_by "$1" ls-files -z > "$T/raw"; names_by "$1" diff -z --name-only --diff-filter=D HEAD "$2" | comm -12 - "$T/raw" > "$T/dropped"
    # What is of that commit already, because it was broken off, is no obstacle for git once it is in its index.
    { names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/others"; names_by "$1" diff -z --name-only --diff-filter=A HEAD "$2"; } | sort -u |
        while IFS= read -r f; do ! same_as "$1" "$2" "$f" || printf '%s\n' "$f"; done > "$T/there_yet"
    while IFS= read -r f; do clone_git "$1" --literal-pathspecs reset -q "$2" -- "$f"; done < "$T/there_yet"
    if [ -n "$3" ]; then set -- "$1" "$2" -B "$3"; else set -- "$1" "$2" --detach; fi
    git_says=$T/said; clone_git "$1" checkout -q --no-overwrite-ignore "$3" ${4:+"$4"} "$2" >/dev/null || {
        git_says=/dev/null
        while IFS= read -r f; do clone_git "$1" --literal-pathspecs reset -q -- "$f"; done < "$T/there_yet"
        # Its own words: only git knows what was in its way.
        why="git cannot put the new version there: $(while IFS= read -r line; do case $line in
            ("$TAB"*) echo "$TAB$(shown "${line#"$TAB"}")" ;;
            (*) echo "$line" ;;
        esac; done < "$T/said" | awk '
            !NF || /^Aborting/ { next } { sub(/^[a-z]*: /, "") }
            /^\t/ { sub(/^\t/, ""); if (++n < 6) all = all (n > 1 ? ", " : " ") $0; next }
            { if (n > 5) all = all " and " n - 5 " more"; all = all (n ? ". " : all == "" ? "" : " ") $0; n = 0 }
            END { sub(/[. ]*$/, "", all); print all }' | tr -d '\001-\011\013-\036\177')"
        return 1; }
    git_says=/dev/null
    # Git says that all went well even if it could not replace a file or delete it.
    why=$CANNOT again=" "
    [ -z "$(names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/others")" ] || return 1
    while IFS= read -r f; do [ -z "$(clone_git "$1" --literal-pathspecs ls-files -o -- "$f")" ] || return 1; done < "$T/dropped"
    why= again=
}
passed_over() { names_by "$1" ls-files -z -v | sed -n 's/^[a-zS] //p'; }   # passed_over CLONE: the files that git was told not to look at
# changed_by_both CLONE: a file that the version changes and the person has edited in another way, or may have: of one that git was told to
# pass over it would not say so, and would write over it
changed_by_both() {
    names_by "$1" diff -z --name-only HEAD "$version_at" > "$T/others"; names_by "$1" diff -z --name-only "$version_at" > "$T/differ"
    { names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/differ"
      passed_over "$1"
      } | while IFS= read -r f; do { [ ! -e "$1/$f" ] && [ ! -L "$1/$f" ]; } || printf '%s\n' "$f"; done | sort -u | comm -12 - "$T/others" | first_line
}
take_along() {   # take_along CLONE: its own remote branch goes on to the version too, as with git pull, or its git would call what we have brought not pushed
    [ -n "$branch" ] || return 0
    for r in $(remotes_there "$1"); do
        t=refs/remotes/$r/$branch
        clone_git "$1" rev-parse -q --verify "$t" >/dev/null && ! clone_git "$1" merge-base --is-ancestor "$version_at" "$t" &&
            clone_git "$1" update-ref --create-reflog -m "$NAME" "$t" "$version_at"
    done
    return 0
}
remotes_there() {   # remotes_there CLONE: those of its remotes that are the source
    clone_git "$1" remote | while read -r r; do
        (from="$host $repo"; understand "$(clone_git "$1" config "remote.$r.url" | as_page)" >/dev/null && alike_names "$from" "$host $repo") && echo "$r"
    done
}
# source_has CLONE: what the source has published for everybody: what its main branch has or had, under the name of today or of when it was
# cloned, and what this program has brought. Another branch is not what a version comes from
source_has() {
    for r in $(remotes_there "$1"); do
        main_was=$(clone_git "$1" symbolic-ref -q --short "refs/remotes/$r/HEAD")
        for b in "$branch" "${main_was#"$r/"}"; do
            [ -n "$b" ] && clone_git "$1" rev-parse -q --verify "refs/remotes/$r/$b" || continue
            journal "$1" "$r/$b"
        done
    done
    brought
}
own_commits() {   # own_commits CLONE: has it a commit that the source never had for everybody? No answer counts as yes
    own=$(clone_git "$1" rev-list --ignore-missing -n 1 HEAD --not $(source_has "$1") --) && [ -z "$own" ] && return 1
    return 0
}

renew() {   # the program itself, by the same steps
    load "$ITSELF"; host=github.com repo=$OWNER/$NAME id=$NUMBER path= days=$WAIT
    [ "$day" != "$today" ] && lock "$S" || return
    trap unlock EXIT
    refs; case $? in 1) commit= ;; 2) return ;; esac
    if [ "$commit" != "$head" ] || due; then
        current '' "$T/now" || return
        v=$(what_it_is "$T/now")
        head=$commit
        if [ -z "$v" ] || [ "$v" = "$(blob "$SELF")" ]; then waiting=
        else
            [ "$v" = "$waiting" ] || {
                waiting=$v refused= fresh= path=$NAME.sh there=$NAME.sh; lain; seen=$((host_now - lain * 86400)) path= there=
            }
            waiting_at=$commit
        fi
    fi
    [ -z "$commit" ] || main=$branch
    if due; then
        web "$T/program" "$(raw "$waiting_at" "$NAME.sh")" && [ "$(blob "$T/program")" = "$waiting" ] || return
        [ -f "$ROOT/$skill/state" ] || return   # disabled meanwhile, and the program perhaps deleted
        if sound "$T/program" $VERSION; then settle_in "$T/program"; waiting=; else refused=1; fi
    fi
    [ ! -f "$ROOT/$skill/state" ] || { day=$today; : > "$T/now"; save first; }
}
sound() { n=$(number "$1") && [ "$n" -ge "$(rank "${2:-0.0.0}")" ] && sh -n "$1" 2>/dev/null; }   # sound FILE [NOT_OLDER_THAN]
number() { rank "$(sed -n '1,9s/^VERSION=//p' "$1" 2>/dev/null)" | grep .; }   # of a file; nothing if it is not our program
rank() { echo "$1" | awk -F. 'NF == 3 && !/[^0-9.]/ { print $1 * 1000000 + $2 * 1000 + $3 }'; }   # 0.12.3 as a number that can be compared
settle_in() { cp "$1" "$SELF.$$" && chmod 755 "$SELF.$$" && mv -f "$SELF.$$" "$SELF"; }

# ---- The scheduler ----
# The folders in which the person's systemd keeps what is theirs, into $T/unit_places, and the one for units into UNITS. Only systemd itself knows
# them: it does not see what a shell calls XDG_CONFIG_HOME
units() {
    systemctl --user show -p UnitPath 2>/dev/null | sed 's/^UnitPath=//' | awk '{
        while (match($0, /^ *("([^"\\]|\\.)*"|[^ "]+)/)) {   # one with a blank stands in quotes
            d = substr($0, 1, RLENGTH); $0 = substr($0, RLENGTH + 1); sub(/^ */, "", d)
            if (d ~ /^"/) { d = substr(d, 2, length(d) - 2); gsub(/\\/, "", d) }
            if (d ~ /\/systemd\/user$/ && d !~ /^\/(run|etc|usr)\//) print d
        } }' > "$T/unit_places"
    [ -s "$T/unit_places" ] || note "$HOME/.config/systemd/user" "$HOME/.local/share/systemd/user" > "$T/unit_places"
    UNITS=$(first_line < "$T/unit_places")
}
schedule() {   # schedule [quiet]: at login and at noon
    minute=$(($$ % 15)) unit=$NAME.$skill   # not everybody at the same second
    if [ "$OS" = Darwin ]; then
        # Its settings show the file name of the first argument, so each skill has a link of its own to the program.
        plist=$AGENTS/$unit.plist rewritten=; ln -sfn "$SELF" "$S/$skill updates" && mkdir -p "$AGENTS" || return 1
        xml=$(printf %s "$S/$skill updates" | sed 's/&/\&amp;/g; s/</\&lt;/g')
        # macOS tells the person of a new background item whenever this file is written, even with the same text: one that says what it should stays.
        its_minute=$(sed -n 's,.*<key>Minute</key><integer>\([0-9]*\)</integer>.*,\1,p' "$plist" 2>/dev/null | first_line)
        cat > "$T/plist" <<END || return 1
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$unit</string>
<key>ProgramArguments</key><array><string>$xml</string><string>run</string><string>$skill</string></array>
<key>RunAtLoad</key><true/>
<key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>${its_minute:-$minute}</integer></dict>
<key>ProcessType</key><string>Background</string>
</dict></plist>
END
        cmp -s "$T/plist" "$plist" || { cat "$T/plist" > "$plist" || return 1; rewritten=1; }
        [ -z "$1" ] || return 0   # to load it anew would end this very run; the next login does it
        # Over ssh asleep may claim nothing. Overdue: it has not started it for a week, and the person was told that enable helps
        [ -z "$rewritten$overdue$(asleep "$skill")" ] && launchctl list "$unit" >/dev/null 2>&1 || {
            off_launchd
            launchctl bootstrap "gui/$(id -u)" "$plist" 2>/dev/null || launchctl load -w "$plist" 2>/dev/null
        }
        launchctl list "$unit" >/dev/null 2>&1
    else
        units; mkdir -p "$UNITS" || return 1
        cat > "$UNITS/$unit.service" <<END || return 1
[Unit]
Description=Automatic updates of the agent skill $skill

[Service]
Type=oneshot
ExecStart=/bin/sh "%h/.$NAME/$NAME.sh" run $skill
StandardOutput=null
StandardError=null
SuccessExitStatus=1
END
        cat > "$UNITS/$unit.timer" <<END || return 1
[Unit]
Description=Automatic updates of the agent skill $skill

[Timer]
OnStartupSec=1
OnCalendar=*-*-* 12:$(printf %02d $minute):00
Persistent=true

[Install]
WantedBy=timers.target
END
        systemctl --user daemon-reload 2>/dev/null
        systemctl --user enable --now "$unit.timer" 2>/dev/null
        systemctl --user is-active -q "$unit.timer"
    fi
}
unschedule() {   # unschedule SKILL
    unit=$NAME.$1
    if [ "$OS" = Darwin ]; then
        rm -f "${AGENTS:?}/${unit:?}.plist"
        [ -n "$a_run" ] || off_launchd "$1"   # a run does it at its very end
    else
        units; systemctl --user disable --now "$unit.timer" 2>/dev/null
        # the link too: a systemd that did not answer once has left it
        rm -f "${UNITS:?}/${unit:?}.service" "${UNITS:?}/${unit:?}.timer" "${UNITS:?}/timers.target.wants/${unit:?}.timer"
        while IFS= read -r d; do d=${d%/user}; rm -f "${d:?}/timers/stamp-${unit:?}.timer"; done < "$T/unit_places"   # when it was last started
        systemctl --user daemon-reload 2>/dev/null
    fi
    return 0
}
off_launchd() { launchctl bootout "gui/$(id -u)/$NAME.${1:-$skill}" 2>/dev/null; }   # if launchd has started this very run, it ends it by that
tasks() {   # the skills of all tasks that the scheduler has under our name, whether anything else is known of them or not
    if [ "$OS" = Darwin ]; then
        for f in "$AGENTS/$NAME".*.plist; do echo "${f##*/}"; done
        launchctl list 2>/dev/null | awk -v ours="$NAME." 'index($NF, ours) == 1 { print $NF ".plist" }'
    else
        units
        for f in "$UNITS/$NAME".*.timer "$UNITS/$NAME".*.service "$UNITS/timers.target.wants/$NAME".*.timer; do echo "${f##*/}"; done
        systemctl --user list-units --all --plain --no-legend "$NAME.*.timer" 2>/dev/null | awk '{ print $1 }'
    fi | sed -n "s/^$NAME\.\(.*\)\.[a-z]*$/\1/p" | grep -vxF '*' | sort -u
}
asleep() {   # asleep SKILL…: names those that the scheduler will not start. If it cannot be asked, as over ssh, nothing is claimed
    [ $# -gt 0 ] || return 0
    if [ "$OS" = Darwin ]; then   # one by one: its list of all of them has no form that one could rely on
        ! launchctl print "gui/$(id -u)" >/dev/null 2>&1 || for one_of_them; do
            launchctl print "gui/$(id -u)/$NAME.$one_of_them" >/dev/null 2>&1 || echo "$one_of_them"
        done
    else
        systemctl --user is-active $(printf "$NAME.%s.timer\n" "$@") 2>/dev/null > "$T/timers"   # a line for each
        printf '%s\n' "$@" | paste - "$T/timers" | awk -F'\t' '$2 != "" && $2 != "active" && $2 != "reloading" { print $1 }'
    fi
}

# ---- Commands ----
able() {   # whatever a silent run needs is checked before anything is installed: later nobody would see an error
    [ "$(id -u)" = 0 ] && [ -n "$SUDO_USER" ] && die "run it without sudo: it works for one user. Nothing was installed."
    for c in curl awk sed grep sort cut tr od find head tail paste cmp xargs readlink mktemp; do
        command -v $c >/dev/null 2>&1 || die "'$c' is missing. Nothing was installed."
    done
    case $OS in
        Darwin) command -v launchctl >/dev/null 2>&1 || die "launchctl is missing. Nothing was installed." ;;
        Linux) systemctl --user show-environment >/dev/null 2>&1 ||
            die "updates in the background need systemd, and it is not running for this user. Nothing was installed." ;;
        # the command as in README: spelled otherwise it is a trojan for Windows Defender
        MINGW*|MSYS*|CYGWIN*) c="& ([scriptblock]::Create((irm ${WEB}raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.ps1)))${typed:+ $typed}"
            die "Windows has a script of its own. Nothing was installed. Run this instead: $(echo "powershell -NoProfile -Command \"$c\"" | whole)" ;;
        *) die "$OS is not supported. Nothing was installed." ;;
    esac
}
run() {   # what the scheduler calls
    skill=$1 S=$ROOT/$1 today=$(date +%Y-%m-%d)
    grep -qx "day $today" "$S/state" 2>/dev/null && exit 0
    a_run=1; trap 'let_go; leave; [ "$OS" != Darwin ] || [ -f "$AGENTS/$NAME.$skill.plist" ] || { trap - HUP INT TERM; off_launchd; }' EXIT
    [ -f "$S/state" ] || { [ ! -f "$S/leaving" ] || disable_it "$1" begun; exit 0; }
    PATH=$PATH:/opt/homebrew/bin:/usr/local/bin   # launchd gives a short one, and git may be there
    (renew)
    for pause in 0 $PAUSES; do
        # Nothing is locked while it waits: a person may disable the skill or change its settings.
        sleep "$pause"
        [ -f "$S/state" ] || exit 0
        lock "$S"; case $? in 1) exit 0 ;; 2) exit 1 ;; esac   # status says that nothing can be written there
        chmod go= "$ROOT" 2>/dev/null   # which skills somebody has, and from where, is nobody else's business
        restore "$S"; load "$S" || { [ ! -f "$S/state" ]; exit; }   # that it is damaged status says
        [ "$day" != "$today" ] || exit 0
        for k in tree past log pushes main repo branch way; do rm -f "${T:?}/$k".*; done   # what was read a while ago
        if [ "$task" != $TASK ]; then schedule quiet && task=$TASK; save; fi
        go_on_all; save
        if learn && { first_look; settle; } && [ -z "$unasked" ]; then
            [ -z "$missing" ] || [ $((host_now - missing)) -lt $MONTH ] || { mv -f "$S/state" "$S/leaving"; exit 0; }   # let_go does the rest
            day=$today; save; exit 0
        fi
        error=$(why_not); save; unlock
    done
    exit 1
}
alike_names() { [ "$(printf %s "$1" | tr A-Z a-z)" = "$(printf %s "$2" | tr A-Z a-z)" ]; }
# enable_it runs in a process of its own: whoever started it looks there
no_answer() { echo "$host:$limit" > "$T/refusal"; unchanged "$(why_not)"; }
# the state at hand is of another source, or there is none: begins one of the new source, with the days of the old one. Sets until_now; what the old one
# leaves to it is in $T/dir and $T/had, its folders are in $T/former, and the programs where it gives way in $T/gave_way
change_source() {
    : > "$T/over"; : > "$T/over.had"
    if [ -n "$host" ]; then
        was_days=$days until_now=$(label); until_page=$(path=$there; way_back "$S/SKILL.md")   # where it is now, though that version may still wait
        if alike_names "$until_now" "$(host=$new_host repo=$new_repo; label)"; then
            until_now=$(source_in_full)
            # its address leads to somebody else now, so no command may show it
            [ -z "$id" ] || [ -z "$new_id" ] || [ "$id" = "$new_id" ] || until_now="$until_now, another repository, which has this name no longer" until_page=
        fi
        those "$HOLDS" "$T/dir" | folders_of > "$T/former"
    fi
    if [ -n "$taking" ] && [ -n "$host" ]; then   # those of its folders go over to the new source that it was told to go into, and no others
        goes_over
        awk '{ d = $0; sub(/^[^ ]* [^ ]* /, "", d) } FILENAME == ARGV[1] { told[d]; next } d in told' "$T/gives" "$T/over" > "$T/part"; mv "$T/part" "$T/over"
        {
            grep -v '^add ' "$T/over" | sed 's/^[^ ]* [^ ]* //'
            # of a link into a folder of the former one only the link goes, but the program had the skill by it
            sed -n 's/^in link //p' "$T/gives" | while IFS= read -r d; do ! real_path "$d" | any_line -xF -f "$T/former" || echo "$d"; done
        } | programs_with > "$T/gave_way"
        [ -z "$version" ] || sed "s/^[^ ]*/~$version/" "$T/file" > "$T/over.had"
        { sed 's/^[^ ]*/~-/' "$T/file"; sed 's/^~*/~/' "$T/had"; } >> "$T/over.had"
    fi
    born=$created; new_skill "$skill"; created=$born S=$ROOT/$skill; mv "$T/over" "$T/dir"; mv "$T/over.had" "$T/had"
    host=$new_host repo=$new_repo path=$new_path there=$new_path id=$new_id days=$was_days
}
none_from_there() {   # none of the copies is from the source: says whose they are, and ends
    : > "$T/held"
    while read -r h d; do
        k=$(echo "$d" | whole)
        if [ "$h" = link ]; then say "$k is a link to where somebody develops the skill."
        elif why_apart "$h" > "$T/part"; then echo "$d" >> "$T/held"; say "$k is $(cat "$T/part"), so it is left alone."
        elif held_by_git "$d"; then echo "$d" >> "$T/held"; say "$k: $why."
        elif [ -n "$until_now" ] && grep -qxF "$d" "$T/former"; then say "$k is the skill from $until_now, and stays so."
        else say "$k is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there."; fi
    done < "$T/other" >&2
    [ -z "$unasked" ] || no_answer
    [ -s "$T/other" ] || unchanged "$skill is in no folder of a known program: install it first"
    sed 's/^[^ ]* //' "$T/other" | awk 'FILENAME == ARGV[1] { held[$0]; next } !($0 in held)' "$T/held" - | programs_with > "$T/names"
    [ -s "$T/names" ] || unchanged "automatic updates of $skill were not enabled"   # what git holds install does not replace either
    die "none of the copies of $skill is from $(source_apart). Nothing was changed. To put the one from there in their place: $(how_again install "$(address)" $(cat "$T/names"))"
}
# enable_it: enables the skill in hand from the source in hand (skill, host, repo, path, ref, id). What else is set for it: want_days, if the wait is to be
# another one, and $T/gives, where it is to go and what gives way there (survey), nothing if it only stays where it is; with these taking, and for
# the answer $T/before, notes, odd and named_for. no_address empties them all. In a process of its own: a refusal ends only this
enable_it() {
    trap 'exit 1' HUP INT TERM
    adding=1; S=$ROOT/$skill; mkdir -p "$S" || die "cannot write to $S"
    trap let_go EXIT
    i=0; until mkdir -p "$S" && lock "$S" && { [ ! -f "$S/leaving" ] || { (let_go); false; }; }; do   # what a disable that was killed has left
        [ $? != 2 ] || unchanged "cannot write to $(short "$S")"
        i=$((i + 1)); [ $i -lt 15 ] || die "$skill is being updated right now$([ -z "$nobody_knows" ] && echo ". Try again in a few minutes." ||
            echo ", on another computer or in a container; or a start there was broken off. Try again later: after an hour it does not count any more.")"
        sleep 1
    done
    new_host=$host new_repo=$repo new_path=$path new_id=$id was_enabled= was_days=$WAIT days_before= woken= overdue=; rm -f "$T/state.was"
    enabled_from_here; same=$?; [ $same != 2 ] || no_answer
    if load "$S"; then
        days_before=$days woken=$(asleep "$skill"); ! over_a_week "${checked:-$day}" || overdue=1; go_on_all; save
        cp "$S/state" "$T/state.was" 2>/dev/null   # if it was disabled at this very moment, save first says so
        [ $same != 0 ] || was_enabled=1 was_days=$days
    fi
    installed=$version until_now=
    [ -n "$was_enabled" ] || change_source
    days=${want_days:-$days} head= touched=
    while read -r was with d <&4; do   # what is agreed to now takes the place of what was before, but which version a folder has is known already
        old_one=$(record_of "$T/dir" "$d")
        case "$was $old_one" in *" ~"*) continue ;; "all ok "*) with=$version ;; "all new "*|"all all "*|"add add "*) with=${old_one#* } ;; esac
        put_down "$T/dir" "$was" "$with" "$d"
    done 4< "$T/gives"
    [ -n "$id" ] && [ -n "$created" ] || about known || {
        [ $? = 1 ] || no_answer
        [ -z "$id" ] || {
            (id=; about)
            case $? in
                0) unchanged "the repository that $skill is from has the name $repo no longer: another one on $host has it now" ;;
                2) no_answer ;;
            esac
        }
        unchanged "there is no public repository $repo on $host"
    }
    # to be installed at once. If the skill is enabled already, the new folder gets what the others have, and what waits goes on waiting
    placing=; [ ! -s "$T/gives" ] || placing=1; fresh=; [ -n "$was_enabled" ] || fresh=$placing
    learn || no_answer
    [ -z "$gone" ] && { [ -z "$refused" ] || is_skill "$T/now"; } || unchanged "$(none_there)"
    if [ ! -s "$T/dir" ]; then
        [ -z "$was_enabled" ] || [ -n "$unasked" ] || { days=$was_days; save; }   # so that status does not call it up to date
        none_from_there
    fi
    those "$HOLDS" "$T/dir" | folders_of > "$T/held_now"
    [ -z "$days_before" ] || : > "$T/held_now"   # of one that has been updated so far nobody has to be told that
    pinned "$T/held_now" "$new_host/$new_repo" "$host/$repo"
    # installed: it was installed before, from another folder
    if [ -n "$waiting" ] && { [ -n "$fresh" ] || [ "$waiting" = "$installed" ] || due; }; then seen=0; fi
    # All that the network is needed for comes before anything is written down: so far a Ctrl+C changes nothing.
    busy "$skill: downloading the latest version"
    sed -n -e 's/^yes [^ ]* //p' -e 's/^[a-z]* ~[^ ]* //p' "$T/dir" > "$T/not_sure"   # what is left there of another skill is to be named
    first_look || { [ -z "$placing" ] && grep -qv '^[a-z]* ?' "$T/dir"; } || no_answer
    late= unfit=$refused
    if due && [ -s "$T/now" ]; then ready "$T/now" "$waiting_at" all "$there"; late=$? unfit=$refused
    elif [ -n "$version" ]; then unfit=$refused refused=; ready "$T/file" "$version_at" new "$path"; late=$?; fi
    [ "$late" != 2 ] || [ -z "$placing" ] || no_answer
    if { [ "$late" = 3 ] && [ -n "$placing" ]; } || { [ -n "$fresh" ] && [ -n "$refused$unfit" ]; }; then
        unchanged "the latest version cannot be installed: ${refused:-$unfit}"
    fi
    refused=$unfit   # of the version that waits
    busy "$skill: enabling automatic updates"
    task=$TASK
    [ -f "$S/SKILL.md" ] || cp "$(those "$HOLDS yes" "$T/dir" | folders_of | first_line)/SKILL.md" "$S/SKILL.md" 2>/dev/null
    [ -f "$SELF" ] || unchanged "the program was deleted meanwhile"
    hold
    save first
    schedule || {
        if [ -f "$T/state.was" ]; then
            cp "$T/state.was" "$S/state.was" && mv -f "$S/state.was" "$S/state"
            die "the scheduler refused the task. $skill stays as it was${until_now:+, from $until_now}.$([ -z "$(asleep "$skill")" ] || echo " Its former task is disabled in the system's scheduler, or gone, so nothing is updated.")"
        fi
        rm -f "${S:?}/state"; unschedule "$skill"; die "the scheduler refused the task. Automatic updates of $skill were not enabled."
    }
    if [ -n "$until_now" ]; then   # an edited copy is known by this text; by that of the former source its copies would pass for edited ones of this one
        d=$(those "$HOLDS" "$T/dir" | grep -v '^[a-z]* ~' | folders_of | first_line)
        # None has it yet: texts_of_it asks the host then. But an edited copy that is still to go over is known by the former text alone (ours).
        if [ -n "$d" ]; then cp "$d/SKILL.md" "$S/SKILL.md" 2>/dev/null; elif ! grep -q '^[a-z]* ~' "$T/dir"; then rm -f "$S/SKILL.md"; fi
    fi
    in_place
    finished=; ! was_done "$skill" || finished=1   # that was broken off before
    cp "$T/dir" "$T/to_do"; all_told "$skill"
    { [ "$late" != 2 ] && settle && [ -z "$unasked" ]; } || { error=$(why_not); save; }
    ! all_well || { day=$(date +%Y-%m-%d); save; }
    release
    sort -u "$T/not_sure" | while IFS= read -r d; do ! grep -qxF "ok - $d" "$T/dir" || superfluous "$d"; done
    all_unlike >> "$T/odd"
    any_moved=; [ ! -s "$T/moved" ] && ! told_of "$skill" || any_moved=1
    tell_moved >> "$T/odd"
}
none_there() {   # why there is no skill at the address in hand
    if [ -n "$gone" ]; then echo "there is no such skill at $(label)${path:+, folder $(shown "$path")}: $gone"
    else echo "the $(folder_at "$path") at $(label) has no SKILL.md, so it is no skill"; fi
}
folder_at() { if [ -n "$1" ]; then echo "folder $(shown "$1")"; else echo "root of the repository"; fi; }
# unlike FOLDER: says what is there not as in the version. No host is asked: whether what nobody has looked at yet was edited, only the next check can tell.
# Sets $T/not_as, and $T/to_mend if that check, or enable now, has something to do
unlike() {
    is_a_copy "$1" || return 0
    where=$(short "$1")
    if [ -e "$1/.git" ]; then
        # git itself is asked: it knows what it makes of a file when it puts it there, and what the person has committed
        git_tells=2; ! git_works || { has_version "$1"; git_tells=$?; }
        if [ $git_tells = 2 ]; then what_lies "$1"; grep -v '^fit ' "$T/lies" | cut -d' ' -f3- > "$T/names"
        elif [ $git_tells = 1 ]; then
            : > "$T/not_as"; : > "$T/to_mend"
            note "In $where git has an earlier version than the installed one.$([ -n "$gone" ] || echo " The next check brings it up to date, or says here why it cannot. To do it now: $(how enable "$skill")")"; return 0
        else
            against=$version_at; if [ "$head_has" = "$version" ]; then against=HEAD
            elif [ "$head_has" = "$waiting" ] || { goes_on "$1" && ! own_commits "$1"; }; then   # the author's, too; perhaps one that was withdrawn
                against=HEAD; : > "$T/not_as"
                note "In $where git has a later version than the installed one$([ "$head_has" != "$waiting" ] || echo ", for something else has put it there"). It stays until the next version is installed."
            fi
            { names_by "$1" diff -z --name-only --diff-filter=a "$against"   # not what the person has added
              passed_over "$1" | while IFS= read -r f; do [ ! -e "$1/$f" ] || same_as "$1" "$against" "$f" || printf '%s\n' "$f"; done; } | sort -u > "$T/names"
        fi
        [ ! -s "$T/names" ] || { : > "$T/not_as"
            note "In $where these files are not as in the installed version: $(ten_of "$T/names")$([ $git_tells = 2 ] || by_filter). This folder belongs to git, so they stay as they are."; }
        return 0
    fi
    what_lies "$1"; [ "$(cat "$T/lies")" != "fit $version" ] || return 0
    : > "$T/not_as"
    if [ -z "$waiting" ]; then sed 's/^later /old /' "$T/lies"   # it was withdrawn
    elif lying fit | any_line '^[+]'; then grep -v -e '^bad ' -e '^old ' "$T/lies"   # what that version does not have is not missing
    else cat "$T/lies"; fi | grep -v '^fit ' > "$T/part"; mv "$T/part" "$T/lies"
    lying later | cut -d' ' -f2- > "$T/names"
    [ ! -s "$T/names" ] || note "In $where these files are from a later version than the installed one, for something else has put them there: $(ten_of "$T/names"). They stay as they are until the next version is installed."
    lying bad | cut -d' ' -f2- > "$T/names"
    [ ! -s "$T/names" ] || { : > "$T/to_mend"; note "In $where these files are missing or empty: $(ten_of "$T/names").$([ -n "$gone" ] || echo " To have them again: $(how enable "$skill")")"; }
    lying edit | cut -d' ' -f2- > "$T/names"
    [ ! -s "$T/names" ] ||
        note "In $where these files are not as the author has them, edited or damaged: $(ten_of "$T/names").$([ -n "$gone" ] || echo " They stay until the author changes them; to have the author's now: $(how install "$(path=$there; address)" "$(echo "$1" | programs_with | first_line)")")"
    sed -n -e 's/^old [^ ]* //p' -e 's/^strange [^ ]* //p' "$T/lies" > "$T/names"
    [ ! -s "$T/names" ] || {
        : > "$T/to_mend"; note "In $where these files are not as in the installed version: $(ten_of "$T/names").$([ -n "$gone" ] || echo " The next check brings those up to date that are only of another version, but for what is larger than 1 MB; what was edited stays. To check all of them now: $(how enable "$skill")")"
    }
}
# the same for every folder of the skill in hand that is not waiting for anything. Whoever asks outcome or standing afterwards gets an answer that fits
all_unlike() { rm -f "$T/not_as" "$T/to_mend"; ok_ones | while IFS= read -r d; do unlike "$d"; done; }
# ten_of FILE [ours]: the first ten names in it. ours: those of programs, which are not somebody else's words
ten_of() {
    k=$(($(wc -l < "$1")))
    echo "$(
        head -n 10 "$1" | if [ -n "$2" ]; then listed_in -; else shown_all; fi
    )$([ $k -le 10 ] || echo " and $((k - 10)) more")"
}
shown_all() { while IFS= read -r f; do shown "$f"; done | listed_in -; }   # the names that come in
# superfluous FOLDER: names what is in it and not in the version, whole folders by their own name: a file of an older version cannot be told
# from one that the person or the skill has saved, a login for example
superfluous() {
    (cd "$1" && find . -name .git -prune -o -name ".$NAME" -prune -o ! -type d -print) | sed 's,^\./,,' | grep -vxF "$NOTE" | sort | awk '
        FILENAME == ARGV[1] { p = $0; sub(/^[^ ]* [^ ]* /, "", p); own[tolower(p)]; while (sub(/\/[^\/]*$/, "", p)) folder[tolower(p)]; next }
        tolower($0) in own { next }
        {
            n = split($0, part, "/"); p = ""
            for (i = 1; i <= n; i++) { p = p (i > 1 ? "/" : "") part[i]; if (!(tolower(p) in folder)) break }
            if (i < n) p = p "/"
            if (!was[p]++) print p
        }' "$T/file" - > "$T/more"
    [ -s "$T/more" ] || return 0
    note "In $(short "$1"), but not in this version: $(ten_of "$T/more"). Perhaps left over from an older one, perhaps something that you or the skill have saved there: delete only what you know to be left over." >> "$T/odd"
}
# lets_go FOLDER: one of the known folders, or a link leads there from one: it gives way as a whole, but of a link only
# the link goes, and that is told
lets_go() {
    folders | while IFS= read -r f; do
        [ "$(real_path "$f/$skill")" = "$1" ] || continue
        if [ -L "$f/$skill" ]; then
            f=$(real_path "$f")/$skill; put_down "$T/over" in link "$f"; printf 'link\t%s\t%s\n' "$f" "$1" > "$T/part"
            grep -qxF -f "$T/part" "$T/before" || cat "$T/part" >> "$T/before"
        else put_down "$T/over" in "$(hashes "$1/SKILL.md" | first_line)" "$1"; fi
    done
}
# the folders of the state at hand that still have the skill of its source go over to another one, as records into $T/over. What this
# program has put there it knows by its list: only that goes, and what the person has beside it stays
goes_over() {
    folders | while IFS= read -r f; do echo "$(real_path "$f")/$skill"; done > "$T/known"
    while read -r was with mine_at; do
        case $was in
            in) [ "$with" != link ] || [ ! -L "$mine_at" ] || lets_go "$(real_path "$mine_at")"; continue ;;   # the skill was to be there, and only a link goes
            out|yes) continue ;;   # what was agreed to was agreed to for that source
            add) [ -L "$mine_at" ] || ! empty "$mine_at" || echo "add - $mine_at" >> "$T/over"; continue ;;
            ok) with=$version ;;
        esac
        [ -f "$mine_at/SKILL.md" ] || continue
        if [ -e "$mine_at/.git" ]; then unsent "$mine_at" || lets_go "$mine_at"; continue; fi
        h=$(hashes "$mine_at/SKILL.md" | paste -sd'|' -)
        grep -qhE "^[^ ]* ($h) SKILL\.md$" "$T/file" "$T/had" || alike "$S/SKILL.md" "$mine_at/SKILL.md" || continue
        if ! grep -qxF "$mine_at" "$T/known"; then lets_go "$mine_at"; continue; fi
        ! unlooked || with=${with#?}
        with=${with#"~"}; echo "all ~${with:--} $mine_at" >> "$T/over"
    done < "$T/dir"
}
programs_with() {   # the names of the programs whose copies of the skill lie, or lay, in the folders that come in
    cat > "$T/look"; [ -s "$T/look" ] || return 0
    { printf 'own\t%s\t%s\n' "$UNIVERSAL" "$HOME/$SHARED"; programs; } | while IFS='	' read -r _ name place; do
        at=${place%/*}; [ -n "$at" ] && [ -d "$at" ] || continue
        at=$(cd "$place" 2>/dev/null && pwd -P) || at=$(real_path "$place")   # it may not be there yet
        k=$at/$skill; [ ! -L "$k" ] || k=$(real_path "$k")
        ! grep -qxF -e "$at/$skill" -e "$k" "$T/look" || echo "$name"
    done | awk '!was[$0]++'
}
outcome() {   # what a person wants to know about a skill, in a line
    if [ -d "$S" ] && [ ! -w "$S" ]; then echo "nothing is updated: this program cannot write to $(short "$S")"
    elif [ -n "$gone" ]; then echo "$gone; your copies stay as they are"
    elif [ -n "$(asleep "$skill")" ]; then echo "nothing is updated until it is enabled again$([ -n "$asking" ] || echo ": $(how enable "$skill")")"
    elif grep -q '^self ' "$T/wrong"; then   # first what nobody else will put right
        echo "not finished: $(reasons self)$(! grep -q '^again ' "$T/wrong" || echo ". Will be tried again by itself: $(reasons again)")"
    elif ! all_well; then echo "not finished, it will be tried again by itself: ${error:-$(reasons again)}"
    elif [ -n "$missing" ] && [ ! -s "$T/other" ] && [ -n "$(copy_of "$skill")" ]; then echo "it was in no folder for a while and is there again; the next daily check looks at it"
    elif [ -n "$missing" ] || none_left; then
        echo "$([ -s "$T/other" ] && echo "none of its copies can be updated" || echo "it is in no folder") now; after a month its updates are disabled by themselves"
    elif [ -n "$waiting" ] && { [ -n "$refused" ] || [ "$seen" != 0 ]; }; then what_waits
    elif [ -n "$waiting" ] || unfinished; then echo "not finished, it will be tried again by itself: it was broken off"
    elif [ -f "$T/not_as" ]; then echo "not all its files are as in the latest version"
    else echo "up to date"; fi
}
# Is a copy in the state still one? Somebody may have taken the skill away since the last check: the next one forgets it. Without a SKILL.md it is none,
# unless an update was broken off there: our list tells that, in a clone git does
is_a_copy() { [ -f "$1/SKILL.md" ] || planned "$1" || is_begun "$1"; }
none_left() { [ -s "$T/dir" ] && ! unfinished && ! ok_ones | while IFS= read -r d; do ! is_a_copy "$d" || echo 1; done | any_line 1; }
what_waits() {   # how it stands with the version that waits, be it of a skill or of the program itself
    if [ -n "$refused" ]; then echo "the latest version cannot be installed: $refused; waiting for the next one"
    elif [ "$(date +%s)" -ge "$(wait_ends)" ]; then echo "a new version has waited long enough and comes at the next check"
    else echo "a new version waits until $(date_of "$(wait_ends)" '+%Y-%m-%d %H:%M')"; fi
}
# the same as a sentence
standing() {
    m=$(outcome)
    [ "$m" != "up to date" ] || m="the latest version is installed"
    capital "$m."
}
# The name: a link in ~/.local/bin. If PATH has that folder, the name works at once. If not, a few lines in the file that the person's
# shell reads put it there, for new windows: only when the link is made, so that whoever takes them out does not get them back.
BEGIN="# >>> $NAME >>>" END="# <<< $NAME <<<"
# is what lies at the place of the link ours? One that leads nowhere is, if it is to this program, in a home folder of whatever name: it may have been moved
our_link() {
    [ ! "$LINK" -ef "$SELF" ] || return 0
    [ -L "$LINK" ] && [ ! -e "$LINK" ] && case $(readlink "$LINK") in */".$NAME/$NAME.sh") ;; *) return 1 ;; esac
}
put_link() {   # from the folder itself, so that it holds under another name of the home folder too; but that folder may be a link to elsewhere
    mkdir -p "${LINK%/*}" && ln -sfn "../../.$NAME/$NAME.sh" "$LINK" && { [ "$LINK" -ef "$SELF" ] || ln -sfn "$SELF" "$LINK"; }
}
in_place() {   # the first skill is enabled: the program stays, and gets its name. What was done for that, into $T/new_name
    k= it="this program" link_at=$(short "${LINK%/*}") lines_in=
    [ ! -d "$ITSELF/fresh" ] || k="This program is installed now, in $(short "$ROOT"): once a day it looks for new versions, by a task in the system's scheduler for each skill." it=it
    rm -rf "${ITSELF:?}/fresh"
    theirs= linked=; if there "$LINK" && ! our_link; then theirs=$LINK; elif [ ! -e "$LINK" ] && put_link 2>/dev/null; then linked=1; fi
    # asked only now: in WSL our own starter for Windows may come after the link in PATH
    { [ -n "$theirs" ] || theirs=$(command -v "$NAME"); } && [ ! "$theirs" -ef "$SELF" ] || theirs=
    if [ "$theirs" = "$LINK" ]; then [ -z "$k" ] || k="$k It cannot be called by its name, for something else is there under it: $(short "$theirs")."
    elif [ -n "$theirs" ] && [ -e "$LINK" ]; then
        [ -z "$k" ] || k="$k Its name, $NAME, starts something else here: $(short "$theirs"). Call it by its full path, $(short "$LINK"). The name is enough once $link_at comes first in your PATH."
    elif [ -n "$linked" ]; then
        case :$PATH: in *":${LINK%/*}:"*|*":${LINK%/*}/:"*) k="$k $(capital "$it") is called by its name, $NAME: for that a link to it was put into $link_at." ;;
            *) if make_known; then
                    k="$k In a new terminal window $it is called by its name, $NAME: for that a link to it was put into $link_at${lines_in:+, and a few lines at the end of $(short "$lines_in")}."
                else k="$k A link to $it was put into $link_at, but your terminal does not look there, and that could not be changed. It can be called by its name, $NAME, once this folder is in your PATH."; fi ;;
        esac
    elif [ -n "$k" ] && [ ! -e "$LINK" ]; then k="$k It cannot be called by its name, for no link to it could be put into $link_at."; fi
    [ -z "$k" ] || note "${k# }" > "$T/new_name"
}
# ending RESULT: what stands below every answer of enable and install, whatever they have done. In the dialogue each round ends with new_name
ending() {
    done_before
    [ $1 != 0 ] || [ -n "$asking$to_all" ] || say "To see how it goes: $(how status)"
    new_name; return $1
}
new_name() {   # said once, when the first skill has been enabled; and of the repositories of git_shows
    for f in "$T/git_shows" "$T/new_name"; do [ ! -s "$f" ] || { say_all < "$f"; rm -f "$f"; }; done
}
# A skill that is new in a folder within a repository of the person's: what an update changes there git shows as a change. Into $T/git_shows, a line for each
# repository. Not where git is told to pass the folder over
git_shows() {
    touch "$T/git_shows"; those "$HOLDS yes $TO_COME" "$T/dir" | folders_of | while IFS= read -r d; do
        [ ! -e "$d/.git" ] && in_git "$d" && ! sed -n 's/^dir [^ ]* [^ ]* //p' "$T/state.was" 2>/dev/null | any_line -xF "$d" || continue
        ! { git_works && clone_git "$git_top" check-ignore -q "$d/SKILL.md"; } || continue
        note "Updates will change files in the git repository $(short "$git_top"), and git will show them as changed."
    done | while IFS= read -r line; do grep -qxF "$line" "$T/git_shows" || echo "$line" >> "$T/git_shows"; done
}
shell_file() {   # the file that the person's shell reads in every new window; nothing for a shell that is not known
    case ${SHELL##*/}:$OS in
        zsh:Darwin) echo "${ZDOTDIR:-$HOME}/.zprofile" ;;
        zsh:*) echo "${ZDOTDIR:-$HOME}/.zshrc" ;;
        # a new .bash_profile beside a .profile would hide that one
        bash:Darwin)
            for f in .bash_profile .bash_login .profile; do [ ! -e "$HOME/$f" ] && [ ! -L "$HOME/$f" ] || break; f=.bash_profile; done
            echo "$HOME/$f" ;;
        bash:*) echo "$HOME/.bashrc" ;;
        fish:*) echo "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/$NAME.fish" ;;
    esac
}
# "made|kept FILE" for every file that may have our lines: first what is written down, then whatever file shell_file could have named for any shell
may_have_lines() {
    {
        cat "$ITSELF/profile" 2>/dev/null
        for d in "$HOME" "${ZDOTDIR:-$HOME}"; do
            for f in .zprofile .zshrc .bash_profile .bash_login .profile .bashrc; do echo "kept $d/$f"; done
        done
        for d in "$HOME/.config" "${XDG_CONFIG_HOME:-$HOME/.config}"; do echo "made $d/fish/conf.d/$NAME.fish"; done
    } | awk '{ f = $0; sub(/^[^ ]* /, "", f) } !was[f]++'
}
# block FILE: our lines. If they are ever changed, take_out has to know the earlier ones too. The empty one before them stands for an end of
# line that the last line of the file may not have
block() {
    note "" "$BEGIN" "# These lines let the terminal find the command $NAME. \"$NAME uninstall\" takes them out."
    case $1 in
        *.fish) note 'contains -- "$HOME/.local/bin" $PATH; or set -gx PATH $PATH "$HOME/.local/bin"' ;;
        # at the end: a tool of this folder must not win over the one in use
        *) note 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$PATH:$HOME/.local/bin" ;; esac' ;;
    esac
    note "$END"
}
# cut_at FILE BYTES: the file ends there. It stays the same file, with its mode, also behind a link
cut_at() { dd if=/dev/null of="$1" bs=1 seek="$2" 2>/dev/null; }
marks() { tr -d '\r' < "$1" | awk -v m="$2" '$0 == m { print NR }'; }   # marks FILE MARK: the numbers of the lines that are the mark, whatever ends them
make_known() {   # writes the lines, and into lines_in where. 1: it cannot be done, and nothing was changed
    file=$(shell_file) made=kept
    [ -n "$file" ] || return 1
    if [ -e "$file" ]; then
        [ -f "$file" ] && [ -r "$file" ] && [ -w "$file" ] || return 1
        [ -z "$(marks "$file" "$BEGIN")" ] || { note_profile; return 0; }
        [ "$(tail -c 1 "$file")" != '\' ] || return 1   # our first line would go on from that one
    else
        [ ! -L "$file" ] || return 1
        case $file in *.fish) mkdir -p "${file%/*}" 2>/dev/null ;; esac
        made=made; { : >> "$file"; } 2>/dev/null || return 1
    fi
    block "$file" > "$T/block"; size=$(($(wc -c < "$file")))
    { note_profile && cat "$T/block" >> "$file"; } 2>/dev/null
    tail -c +$((size + 1)) "$file" > "$T/there_now"; ! cmp -s "$T/there_now" "$T/block" || { lines_in=$file; return 0; }
    # Half of the lines, on a full disk, would be an error in every new window.
    cut_at "$file" "$size"; [ $made = kept ] || rm -f "$file"
    return 1
}
note_profile() {   # writes down where our lines are: $made is made if the file is ours too, kept if it was there
    mkdir -p "$ITSELF" 2>/dev/null
    grep -qxF -e "made $file" -e "kept $file" "$ITSELF/profile" 2>/dev/null || { echo "$made $file" >> "$ITSELF/profile"; } 2>/dev/null
}
make_unknown() {   # takes our lines out of every file that has them; where they are still, into $T/left, where they were, into $T/cleared
    : > "$T/left"; : > "$T/cleared"; may_have_lines > "$T/may_have"
    while read -r made file <&4; do
        k=; [ ! -f "$file" ] || k=$(marks "$file" "$BEGIN")
        if ! take_out "$made" "$file"; then echo "$file" >> "$T/left"; elif [ -n "$k" ]; then echo "$file" >> "$T/cleared"; fi
    done 4< "$T/may_have"
}
take_out() {   # take_out made|kept FILE: exactly our lines. 1: they are still there
    [ -f "$2" ] || return 0
    first=$(marks "$2" "$BEGIN") last=$(marks "$2" "$END")
    if [ -n "$first" ]; then
        case $first$last in *[!0-9]*) return 1 ;; esac   # more than one: somebody has edited it
        [ -n "$last" ] && [ "$first" -lt "$last" ] && [ -w "$2" ] || return 1
        # Whatever a person has written between the marks is theirs.
        block "$2" | tail -n +2 > "$T/block"; head -n "$last" "$2" | tail -n +"$first" > "$T/there_now"; cmp -s "$T/there_now" "$T/block" || return 1
        start=0; [ "$first" = 1 ] || start=$(($(head -n $((first - 1)) "$2" | wc -c)))
        tail -n +$((last + 1)) "$2" > "$T/rest" || return 1
        # The end of line before ours came with them, unless the line there had none and something has been written below since.
        if [ $start -gt 0 ] &&
            { [ $start = 1 ] || [ ! -s "$T/rest" ] || [ -z "$(dd if="$2" bs=1 skip=$((start - 2)) count=1 2>/dev/null)" ]; }; then start=$((start - 1)); fi
        # What is below moves up first, and then the file is made shorter: so there is no moment at which any of it is missing, and no room is needed.
        hold
        { [ ! -s "$T/rest" ] || dd if="$T/rest" of="$2" bs=1 seek=$start conv=notrunc 2>/dev/null; } && cut_at "$2" $((start + $(wc -c < "$T/rest")))
        result=$?; release
        [ $result = 0 ] || return 1
    fi
    [ "$1" = made ] && [ ! -s "$2" ] && [ ! -L "$2" ] || return 0
    rm -f "$2"; case $2 in *.fish) rmdir "${2%/*}" && rmdir "${2%/conf.d/*}" ;; esac 2>/dev/null
    return 0
}
leave() {   # at the end of every start
    trap '' HUP INT TERM   # people press Ctrl+C twice
    screen_off; end_shell
    rm -rf "${T:?}"
    # Nothing was enabled at the first start: as if there was none.
    # Another one may be at work at the same time: each has its mark, and the last one clears up.
    rm -f "${ITSELF:?}/fresh/$$"
    if rmdir "$ITSELF/fresh" 2>/dev/null && [ -z "$(enabled_ones)" ]; then rm -rf "${ROOT:?}"; fi
}
enabled_ones() { for f in "$ROOT"/*/state; do [ ! -f "$f" ] || { f=${f%/state}; echo "${f##*/}"; }; done; }

capital() { echo "$(printf %.1s "$1" | tr a-z A-Z)${1#?}"; }
several() { [ "$(wc -l < "$1")" -gt 1 ]; }   # has the file several lines?
listed_in() { awk '{ printf "%s%s", (NR > 1 ? ", " : ""), $0 }' "$1"; }   # the lines of a file as people write them: a, b, c
# is the repository there and open? Sets branch too. 1: says in wrong why not, and in kind, by which set_source knows what helps: later,
# look, folder or other
reach() {
    refs; case $? in 0) return 0 ;; 1) kind=look wrong="the repository $(label) was not found, or it is closed" ;; *) not_told ;; esac
    return 1
}
in_branch() {   # the folder that the address names, into path. 1: it cannot be followed, says in wrong why
    case $ref/ in "$branch"/*) path=${ref#"$branch"} ;; HEAD/*) path=${ref#HEAD} ;;
        *) wrong="this address is of another branch or of one commit, and only the main branch, $(shown "$branch"), is followed"; return 1 ;; esac
    path=/$path; path=${path%/SKILL.md}; while [ "$path" != "${path#/}" ]; do path=${path#/}; done
}
not_told() { kind=later wrong=$(why_not); [ -z "$cannot" ] || kind=other; return 1; }   # trying later would not help
too_many() { kind=folder wrong="$(label) has too many files to look through: give the address of the skill's own folder"; }
# not_installed NAME ADDRESS [PROGRAMS]
not_installed() { die "$1 is in no folder of a known program. Nothing was changed. To install it and enable its automatic updates: $(shift; how_again install "$@")"; }
under_another_name() {   # a skill may be installed under another name than its folder has: looks for the same file as in $T/now, now or ever. Sets skill
    tail=$path
    for skill in $(skills); do
        named "$skill" || continue
        h=$(texts_at "$skill")
        ! grep -qE " ($h) SKILL\.md$" "$T/now" || return 0
        ! proved "$h" || return 0
    done
    path=$tail skill=; return 1
}
# the skill in hand at an address that a person has pasted: this very one, by what is in it, then by its name, and never another. Sets path.
# 1: says in wrong and kind why not
find_given() {
    kind=other; reach || return 1
    within=; [ -z "$ref" ] || { in_branch || return 1; within=$path; }
    moment '' "$T/all"; case $? in 1|2)
        if [ -z "$cut_short" ]; then not_told; return; elif [ -z "$within" ]; then too_many; return 1; fi
        list HEAD "$within" "$T/then"; case $? in 0|1) W=$within awk '{ print substr($0, 1, 48) ENVIRON["W"] "/" substr($0, 49) }' "$T/then" > "$T/all" ;;
            *) if [ -n "$cut_short" ]; then too_many; else not_told; fi; return 1 ;; esac ;;
    esac
    wrong="$(label)${within:+, folder $(shown "$within"),} has no skill $skill"
    W=$within awk 'BEGIN { w = ENVIRON["W"] } { p = substr($0, 49) } w == "" || index(p, w "/") == 1' "$T/all" > "$T/part"; mv "$T/part" "$T/all"
    wanted=$(texts_at "$skill")
    ranked "$T/all" "$wanted" > "$T/ranked"
    [ -s "$T/ranked" ] || { [ -n "$within" ] || return 1   # the address of before it was moved
        there=$within; moved; case $? in 0) path=$there there=; return 0 ;; 2) not_told; return ;; esac; return 1; }
    read -r best _ path < "$T/ranked"; path=${path#/}; [ "$best" -gt 2 ] || return 0
    equals "$best"
    # Beside a folder of its name there may be the skill at the root, for the repository may have another name.
    at_root=; [ "$best" = 4 ] || ! grep -q '^4 1 /$' "$T/ranked" || at_root=1
    if [ "$best" = 3 ]; then
        ! grep -qxF "$within" "$T/both" || path=$within
        [ "$path" != "$within" ] && { [ -n "$at_root" ] || several "$T/both"; } || return 0
    fi
    # Which of them has ever had this text?
    if [ "$best" = 3 ] || [ "$(wc -l < "$T/both")" -le 5 ]; then
        { head -n 5 "$T/both"; [ -z "$at_root" ] || echo; } > "$T/look"
        while IFS= read -r path <&4; do proved "$wanted"; case $? in 0) return 0 ;; 2) not_told; return ;; esac; done 4< "$T/look"
    fi
    [ "$best" = 3 ] || by_name || { not_told; return; }   # the folder may have another name than the skill
    [ -s "$T/both" ] || return 1
    ! several "$T/both" || {
        kind=folder wrong="$(label) has $skill in several folders: $(shown_all < "$T/both"). Paste the address of one of them"
        return 1
    }
    IFS= read -r path < "$T/both"
}
enable_one() {   # enable_one ADDRESS|NAME
    take_up ''
    case $1 in
        *://*) wrong=$(understand "$1") || unchanged "$wrong"; understand "$1"
            # a folder that was broken off is not found by its name
            enabled_ones > "$T/names"; while IFS= read -r one_of_all; do bring_on "$one_of_all"; done < "$T/names"
            name_new ;;   # the address only says which source is meant: nothing gives way
        *)  named "$1" || unchanged "$1 is neither the name of a skill nor an address, which begins with https://"
            take_up "$(skills | grep -ixF "$1" | first_line)"
            [ -n "$skill" ] || { bring_on "$1"; take_up "$(skills | grep -ixF "$1" | first_line)"; }   # broken off half way it has no SKILL.md
            [ -n "$skill" ] || ! is_enabled "$1" || ! (load "$ROOT/$1" && [ -n "$(those "$TO_COME" "$T/dir")" ]) || take_up "$1"
            if [ -z "$skill" ]; then
                # so that status does not call it up to date
                ! is_enabled "$1" || (
                    skill=$1 S=$ROOT/$1; ! lock "$S" || { trap let_go EXIT; load "$S" && : > "$T/dir" && missing=${missing:-$(date +%s)} && save; }
                )
                not_installed "$1" "<address of its page>"
            fi
            if is_enabled "$skill"; then load "$ROOT/$skill"
            else find_sources; case $? in
                1) left=$(why_left 1); [ -z "$left" ] || die "$left Nothing was changed."; die "$(unknown)
Nothing was changed." ;;
                2) more=$(proved_anyway) after=' Nothing was changed.'; [ -z "$more" ] || after="
$more
Nothing was changed."
                    die "$(why_not).$after" ;;
            esac; fi ;;
    esac
    (enable_it; report; landed)   # as with install
}
source_in_full() { echo "$(label)${path:+, folder $(shown "$path")}"; }
# What this command has done with the skill in hand: a short sentence for each thing, and only for what has been done. The one place for these words: every
# command and the dialogue, one skill and many. Two commands that have done different things never get the same answer
what_happened() {
    waits_now= state_here=$T/state.was; [ -z "$until_now" ] || state_here=/dev/null   # what was written down of this very source
    while read -r was with d <&4; do
        grep -qxF "ok - $d" "$T/dir" || {   # what was agreed to by this command and has to wait
            ! is "$was" "$TO_COME $AGREED" || grep -qxF "dir $was $with $d" "$T/state.was" 2>/dev/null || waits_now=1; continue; }
        case $was/$with in
            add/*) k=installed ;;
            out/*|in/*) continue ;;   # tell_moved and tell_links say it
            */"~"*) k=over ;;
            *) grep -qxF "$d" "$T/did" || {   # one that somebody has copied there since the last check
                    [ -z "$was_enabled" ] || sed -n 's/^dir [^ ]* [^ ]* //p' "$T/state.was" | any_line -xF "$d" || printf 'found\t%s\n' "$d"; continue; }
                # one that was not written down as up to date may have had files of another version, whatever its SKILL.md says
                if [ "$with" = "$version" ] && grep -qxF "dir ok - $d" "$state_here" 2>/dev/null && [ ! -e "$d/.git" ]; then k=mended; else k=brought; fi ;;
        esac
        printf '%s\t%s\n' "$k" "$d"
    done 4< "$T/to_do" > "$T/ends"
    all_told "$skill"
    s=
    [ -z "$finished" ] || s="$s What had been broken off is finished."
    ! ended installed || s="$s Installed into: $these."
    ! ended over || s="$s Replaced in $these: the skill from ${until_now:-another source}."   # a start that was broken off has changed the source
    ! ended brought || s="$s Brought to the latest version${waiting:+ that has waited long enough}: $these."; brought=$these
    ! ended found || s="$s Found there since the last check, and updated from now on: $these."
    ! ended mended || s="$s The author's files were put back where they were missing or changed: $these."
    [ -z "$days_before" ] || [ "$days_before" = "$days" ] || s="$s New versions wait $days $(day_or_days) now, until now it was $days_before."
    k=$(label); case $until_now in "$k,"*) k=$(source_in_full) ;; esac   # another folder of the same repository
    k="$k$(alike_names "$there" "$new_path" || echo ", now in $([ -n "$there" ] || echo "the ")$(folder_at "$there")")"
    if [ -n "$until_now" ]; then s=" It is updated from $k now, and no more from $until_now.$s"
    elif [ -z "$was_enabled" ]; then s=" Automatic updates are enabled now, from $k.$([ -z "$pin" ] || echo " $(capital "$(pin_told)"); from now on it gets new versions.")$s"
    elif [ -n "$woken" ]; then s=" Automatic updates are enabled again, from $k: their task had been disabled in the system's scheduler, or was gone.$s"
    elif [ -z "$s$any_moved$waits_now" ] && [ ! -s "$T/did" ] && ! grep -q '^link' "$T/before"; then
        s=" Nothing was changed: automatic updates had been enabled before, from $k." did_nothing=1
    else s="$s Automatic updates had been enabled before, from $k."; fi
    [ -n "$did_nothing" ] || : > "$T/something"
    [ -n "$did_nothing$gone$refused$1" ] || ! all_well || s=" Done.$s"
    if [ -z "$brought" ] || [ "$(outcome)" != "up to date" ]; then s="$s$(standing_too)"; fi
    echo "${s# }"
}
ended() { sed -n "s/^$1$TAB//p" "$T/ends" | programs_with > "$T/names"; these=$(listed_in "$T/names"); [ -n "$these" ]; }   # ended KIND: these programs
# tell_it [INDENT]: the whole answer about the skill in hand. INDENT: it is one of many. What was only there to be chosen is not said to a person
tell_it() {
    did_nothing=; where_they_lie "$skill"; say "$(row_of "$skill")" "$1$(what_happened "$1")"
    [ -z "$until_now" ] || tell_change "$1"
    to_come "$1"; tell_links "$1"; tell_stays "$1"; tell_deeper "$1"; git_shows
    cat "$T/notes" "$T/odd" | while IFS= read -r line; do say "$1$line"; done
    [ -n "$asking" ] || left_alone "$1"
}
# tell_deeper INDENT: some programs look for skills one folder deeper too. Where this command has put the skill and one of its name lies there already, a
# person has to know; nobody else looks there
tell_deeper() {
    grep -v '^all ' "$T/gives" | folders_of | while IFS= read -r d; do   # all: it was there before
        in_dir "$d" && ! is "${its_record%% *}" "$TO_COME" && [ -f "$d/SKILL.md" ] || continue
        for f in "${d%/*}"/*/"$skill"/SKILL.md "${d%/*}"/.[!.]*/"$skill"/SKILL.md; do
            [ -f "$f" ] || continue
            k=${f#"${d%/*}"/}; case ${k%%/*} in .git|".$NAME"*|"$skill") continue ;; esac   # within the skill: its author's
            say "$1A skill of this name lies one folder deeper too, in $(short "${f%/SKILL.md}"). A program that looks there as well may show it twice or refuse both, so one of the two should go."
        done
    done
}
went_there() {   # 1: it was to go into other programs and is in none of them, nor will it be as soon as its version has waited
    [ ! -s "$T/named_for" ] || placed || { [ -n "$waiting" ] && [ -z "$refused" ] && all_well && unfinished; }
}
report() {   # what enable says
    tell_it ""
    # No agent may take this for something that is still to be done.
    echo "$skill" | lacking > "$T/part"
    places | while IFS='	' read -r name place; do ! grep -qxF "$name" "$T/part" || there "$place/$skill" || echo "$name"; done > "$T/names"
    [ ! -s "$T/names" ] ||
        say "These have a folder here, but not this skill: $(listed_in "$T/names"). Only if it is wanted there too: $(how install "$(path=$there; address)" $(cat "$T/names"))"
    say "$FOUND_LATER"
}
FOUND_LATER="A copy that somebody puts into another program's folder is found at the next daily check, and updated from then on."
lacking() {   # of the programs that install offers here those that do not have all the skills that come in, by $T/lie
    places | while IFS='	' read -r name place; do ! is_here "$place" || echo "$name"; done > "$T/part"
    awk -F'\t' '
        FILENAME == ARGV[1] { place[++n] = $0; next } FILENAME == ARGV[2] { has[$1, $2]; next }
        { for (i = 1; i <= n; i++) if (!(($1, place[i]) in has)) lacks[i] }
        END { for (i = 1; i <= n; i++) if (i in lacks) print place[i] }' "$T/part" "$T/lie" -
}
# to_come INDENT: the programs that get it only with the version that waits, for the others have none either that they could get
to_come() {
    [ -n "$waiting" ] && [ -z "$version" ] || return 0
    those "$TO_COME" "$T/dir" | folders_of | programs_with > "$T/names"
    [ ! -s "$T/names" ] || say "$1As soon as its version has waited, it comes to these too: $(listed_in "$T/names")."
}
# held_by_git FOLDER: a clone that is left alone for what is only there; says in why. One of something else is only another skill
held_by_git() { [ -e "$1/.git" ] && { [ -n "$taking" ] || ! git_works || [ -n "$(remotes_there "$1")" ]; } && unsent "$1"; }
# left_alone INDENT [held]: what lies under the name of the skill in hand and is not it. held: only what nobody can choose in the question about programs, which
# says the rest to a person
left_alone() {
    while read -r h d; do
        [ -z "$until_now" ] || ! grep -qxF "$d" "$T/former" || continue   # that has been said (tell_change)
        if k=$(why_apart "$h"); then [ -n "$2" ] && [ "$h" = link ] || say "$1Left alone: $(short "$d"), $k."
        elif held_by_git "$d"; then say "$1Left alone: $(short "$d"). $(capital "$why")."
        elif [ -z "$2" ]; then say "$1Left alone: $(short "$d"), $ANOTHER."; fi
    done < "$T/other"
}

# ---- Installing a new skill ----
install() {   # install: the address is in target, the names of programs in programs_given
    take_up ''; taking=all   # whatever is in the folders of the programs named gives way
    match "$programs_given"; [ -z "$for_all" ] || places | cut -f1 >> "$T/meant"
    ! grep -q '^? ' "$T/meant" || die "there is no program $(sed -n 's/^? //p' "$T/meant" | listed_in -). $(on_this_computer)
Nothing was changed."
    wrong=$(understand "$target") || unchanged "$wrong"
    understand "$target"
    busy "Checking the address"; name_new; no_skill_now=; is_skill "$T/now" || no_skill_now=1   # but one is enabled from there
    bring_on "$skill"
    [ -z "$no_skill_now" ] || {   # before anybody is asked for programs
        wrong=$(deleted) || { IFS=: read -r _ limit < "$T/refusal"; no_answer; }
        [ -z "$wrong" ] || unchanged "$wrong"
    }
    if [ -s "$T/meant" ]; then
        targets ${for_all:+all}; survey || no_answer
        [ -s "$T/free" ] || { say_all < "$T/taken" >&2; unchanged "$skill was not installed"; }
    elif [ -n "$asking" ]; then
        ask_where; [ $? != 1 ] || { say "Nothing was changed."; return 0; }
    else
        to_choose_from; case $? in
            0) die "where to install $skill? Name the programs in the command, or start it in a terminal. $(on_this_computer)
For example: $(for_example)
To install it into all of them write --for-all in place of the names. Nothing was changed." ;;
            1) say_all < "$T/lines" >&2; [ -n "$has_it" ] || die "$NOWHERE Nothing was changed."
                die "$NOWHERE Nothing was changed.$(enabled_from_here || echo " To enable its automatic updates: $(how_again enable "$(as_given)")")" ;;
            *) no_answer ;;
        esac
    fi
    if [ -n "$asking" ]; then enable_and_tell report_one; else (enable_it; report_one); fi
}
NOWHERE="There is no other program into which it could go."
ONLY_HOME="Only the folders in your home folder are looked at, not those of single projects."
on_this_computer() {   # by $T/offered, if the skill is known already
    [ ! -s "$T/lines" ] || cat "$T/lines"
    note "These programs have a folder on this computer:"
    { if [ -s "$T/offered" ]; then cat "$T/offered"; else places | sed "s/$TAB.*/$TAB/"; fi; } | with_universal | awk -F'\t' '
        { name[NR] = $1; text[NR] = $2; if (length($1) > most) most = length($1) }
        END { for (i = 1; i <= NR; i++) if (text[i] == "") print "  " name[i]; else printf "  %-" most + 2 "s %s\n", name[i], text[i] }'
}
with_universal() {   # the rows that come in, "name<TAB>text": Universal with what it is
    A=$(what_universal_is) awk -F'\t' -v universal="$UNIVERSAL" '{ print $1 "\t" $2 ($1 == universal ? ($2 == "" ? "" : "; ") ENVIRON["A"] : "") }'
}
what_universal_is() { echo "the folder ~/$SHARED: Codex, Cline and dozens of other programs read it"; }
# of the programs that come in some for a command, in the order that teaches how to write them: one word after Universal, so that it does not read as a
# part of the next name; then the last one with a blank in its name
example() {
    awk -v universal="$UNIVERSAL" '$0 == universal { print; next } / / { long = $0; next } word == "" { word = $0 }
        END { if (word != "") print word; if (long != "") print long }' | paste -sd' ' -
}
for_example() {   # the command for the skill in hand. Whoever copies it as it is must not lose anything by it: only programs that have nothing there
    k=$(sed -n "s/$TAB\$//p" "$T/offered" | example); how_again install "$(as_given)" "${k:-<programs>}"
}
name_new() {   # the skill at the address, by one way for enable and install: sets path, skill and $T/now. What may have to wait is not looked at
    reach || unchanged "$wrong"
    if [ -n "$ref" ]; then in_branch || unchanged "$wrong"; fi
    : > "$T/now"; list HEAD "$path" "$T/now"
    case $? in 2) [ -n "$cut_short" ] || no_answer; too_many; unchanged "$wrong" ;;
        1) ! enabled_there || return 0   # the address of before it was moved
            skill=${path##*/} there=$path; named "$skill" && moved
            case $? in 0) ;; 2) no_answer ;; *) unchanged "there is no folder $(shown "$path") at $(label)" ;; esac
            say "There is no folder $(shown "$path") at $(label) now. The skill $skill is in $([ -n "$there" ] || echo "the ")$(folder_at "$there")."
            path=$there there= skill= ;; esac
    if ! is_skill "$T/now"; then   # the page of a whole collection, perhaps of one skill
        ! enabled_there || return 0
        within=$path; cut -c49- "$T/now" | sed -n 's,/SKILL\.md$,,p' > "$T/names"
        [ -s "$T/names" ] || unchanged "$(none_there)"
        if [ "$command" = enable ] && several "$T/names"; then   # the one that is installed
            skills > "$T/mine"; while IFS= read -r p; do ! grep -qxF "${p##*/}" "$T/mine" || echo "$p"; done < "$T/names" > "$T/both"
            [ "$(wc -l < "$T/both")" -ne 1 ] || cp "$T/both" "$T/names"
        fi
        ! several "$T/names" ||
            unchanged "there is not one skill there, but $(wc -l < "$T/names" | tr -d ' '): $(head -n 20 "$T/names" | shown_all). Give the address of the skill's own folder"
        read -r path < "$T/names"; path=${within:+$within/}$path
        list HEAD "$path" "$T/now" || no_answer
    fi
    # One that is enabled from there has a name already, and its latest version may have to wait.
    enabled_from && { [ -n "$skill" ] || moved_to_it; } || no_answer
    [ -z "$skill" ] || return 0
    folder_name=${path##*/}; folder_name=${folder_name:-${repo##*/}}
    looks_at=$commit
    if [ "$command" = enable ]; then   # a copy from there waits for its versions too: it is looked for by what is known of it
        ! goes_by_folder || return 0
        ! under_another_name || return 0
        before || no_answer; looks_at=$old   # nor is the latest version looked at for the name in it
    else refused=$(unfit "$T/now"); [ -z "$refused" ] || unchanged "this skill cannot be installed: $refused"; fi
    rm -f "$T/skill.md"
    [ -z "$looks_at" ] || web "$T/skill.md" "$(raw "$looks_at" "${path:+$path/}SKILL.md")" || [ "$code" = 404 ] || no_answer
    own_name=$(inner_name "$T/skill.md"); named "$own_name" || own_name=$folder_name
    named "$own_name" || unchanged "the name $(shown "$own_name") has characters that are not allowed"
    skill=$own_name
    [ -z "$(copy_of "$skill")" ] || return 0
    if [ "$command" = install ]; then under_another_name || skill=$own_name
    else
        ! named "$folder_name" || [ -z "$(copy_of "$folder_name")" ] || { skill=$folder_name; return 0; }   # another one, so it will be refused
        not_installed "$own_name" "$(as_given)" "$(places | cut -f1 | example)"
    fi
}
goes_by_folder() {   # for enable: is there a copy from there under the name of the folder at the address? Into skill
    skill=${path##*/}; skill=${skill:-${repo##*/}}
    [ "$command" = enable ] && named "$skill" && [ -n "$(copy_of "$skill")" ] && {
        enabled_from_here; case $? in 0) return 0 ;; 2) no_answer ;; esac
        ! grep -qE " ($(texts_at "$skill")) SKILL\.md$" "$T/now" || return 0
        judge; case $? in 0) return 0 ;; 2) no_answer ;; esac; }
    skill=; return 1
}
enabled_from() {   # the skill that is enabled from this very folder, into skill; empty if there is none. 2: no answer
    skill= renamed_ones=
    for n in $(enabled_ones); do
        [ "$(noted "$n" host)" = "$host" ] && { noted "$n" path; noted "$n" there; } | any_line -ixF -e "$path" || continue
        if alike_names "$(noted "$n" repo)" "$repo"; then
            about known || return 2   # one made anew under the old name is another source
            [ "$(noted "$n" id)" != "$id" ] || { skill=$n repo=$(noted "$n" repo); return 0; }
            continue
        fi
        renamed_ones="$renamed_ones $n"
    done
    [ -n "$renamed_ones" ] || return 0
    # The same folder of a repository with another name: it may be the same one, renamed. Its number tells.
    asked_for=$repo; about known || return 2
    for n in $renamed_ones; do [ "$(noted "$n" id)" != "$id" ] || { skill=$n repo=$(noted "$n" repo); return 0; }; done
    repo=$asked_for
}
# no skill is at the address now: is one enabled from there, or for enable installed from there? Into skill
enabled_there() { enabled_from || no_answer; [ -n "$skill" ] || goes_by_folder; }
moved_to_it() {   # the skill that was enabled from another folder and has been moved to this one since the last check, into skill. 2: no answer
    for skill in $(enabled_ones); do ! same_repository || echo "$skill $(noted "$skill" there)"; done > "$T/its_ones"; skill=
    [ -s "$T/its_ones" ] || return 0
    # One list serves for all of them. Of one cut short nobody can tell that a folder is gone.
    moment '' "$T/all"; case $? in 0) ;; 2) [ -n "$cut_short" ] || return 2; return 0 ;; *) return 0 ;; esac
    while read -r skill its_folder <&6; do
        list HEAD "$its_folder" "$T/then"; ! is_skill "$T/then" || continue
        enabled_from_here; case $? in 0) return 0 ;; 2) return 2 ;; esac
    done 6< "$T/its_ones"; skill=
}
noted() { is_enabled "$1" && sed -n "s/^$2 //p" "$ROOT/$1/state" 2>/dev/null; }   # noted SKILL KEY: from its state, without loading it over the skill in hand
# targets [all]: the folders of the programs of $T/meant into $T/into, "name<TAB>folder" into $T/named_for, what is to be told of them into $T/notes,
# and into $T/copies "own|none|all<TAB>name<TAB>folder", where they have the skill beside the shared folder that they read.
# all: all programs are meant
targets() {
    programs > "$T/programs"; : > "$T/into"; : > "$T/named_for"; : > "$T/notes"; : > "$T/copies"
    awk '!was[$0]++' "$T/meant" > "$T/part"; mv "$T/part" "$T/meant"
    while IFS= read -r meant <&4; do
        N=$meant awk -F'\t' '$2 == ENVIRON["N"]' "$T/programs" > "$T/of_it"
        grep '^own' "$T/of_it" | cut -f3 > "$T/own_ones"
        cut -f3 "$T/of_it" | while IFS= read -r place; do ! is_here "$place" || printf '%s\n' "$place"; done > "$T/here"
        has=none; [ ! -s "$T/own_ones" ] || has=own
        copies_beside $has < "$T/of_it"
        if [ $has = none ]; then
            # survey says whose that copy is, and what follows from it
            ! N=$meant awk -F'\t' '$2 == ENVIRON["N"] { found = 1 } END { exit !found }' "$T/copies" || continue
            printf '%s\n' "$HOME/$SHARED" > "$T/part"
            [ "$meant" = "$UNIVERSAL" ] || {
                grep -q "$TAB-$" "$T/of_it" || [ -s "$T/here" ] || note "$meant has no folder on this computer yet."; reads_shared "$meant"
            } >> "$T/notes"
            meant=$UNIVERSAL
        elif grep -xFf "$T/own_ones" "$T/here" > "$T/part"; then :
        else
            head -n 1 "$T/own_ones" > "$T/part"
            note "$meant has no folder on this computer yet. The skill is there for it all the same, in $(short "$(cat "$T/part")")." >> "$T/notes"
        fi
        while IFS= read -r place; do goes_into "$meant" "$place"; done < "$T/part"
    done 4< "$T/meant"
    [ -z "$1" ] || copies_beside all < "$T/programs"
}
reads_shared() { note "$1 reads the universal folder, so the skill has no copy of its own there."; }
no_skill() { note "$(short "$1") is there, but has no SKILL.md: left alone."; }
goes_into() { grep -qxF "$2" "$T/into" || { printf '%s\n' "$2" >> "$T/into"; printf '%s\t%s\n' "$1" "$2" >> "$T/named_for"; }; }   # goes_into PROGRAM FOLDER
copies_beside() {   # copies_beside own|none|all: of the programs that come in
    while IFS='	' read -r kind name place; do
        if [ "$kind" = also ] && [ ! -f "$place/$skill/SKILL.md" ] && { [ -L "$place/$skill" ] || ! empty "$place/$skill"; }; then
            no_skill "$place/$skill" > "$T/part"; grep -qxF -f "$T/part" "$T/notes" || cat "$T/part" >> "$T/notes"
        fi
        [ "$kind" != also ] || [ ! -f "$place/$skill/SKILL.md" ] ||
            cut -f3 "$T/copies" | any_line -xF "$place" || printf '%s\t%s\t%s\n' "$1" "$name" "$place" >> "$T/copies"
    done
}
# what is in the folders of $T/into already? Those that ours can go into, into $T/free, and what is to be done there, as records of the
# state, into $T/gives. Why the rest is left alone, into $T/taken, and into $T/odd what left_alone does not know. What is to be said of what
# was there, into $T/before. What may give way says taking: nothing (empty: only what has nothing there is filled); others, another skill of the name or a copy
# that somebody has edited; all, as with install, what was edited in our own copies too. 2: no answer
survey() {
    (   # what is known of the skill, if it is enabled from the same source; enable_it reads it anew
        from_here=; enabled_from_here; case $? in 0) from_here=1 ;; 2) exit 1 ;; esac
        was_in=$path; S=$ROOT/$skill; cp "$T/now" "$T/now.was"; now_host=$host now_repo=$repo now_id=$id
        load "$S"; cp "$T/dir" "$T/was_enabled"
        [ -n "$from_here" ] || for k in $LISTS; do : > "$T/$k"; done
        mv "$T/now.was" "$T/now"; host=$now_host repo=$now_repo path=$was_in id=$now_id adding=1; look
        [ -z "$unasked" ] || { echo "$host:$limit" > "$T/refusal"; exit 1; }
    ) || { IFS=: read -r _ limit < "$T/refusal"; return 2; }
    for k in free taken odd gives outs; do : > "$T/$k"; done
    texts_of_it || return 2
    folders | while IFS= read -r d; do echo "$(real_path "$d")/$skill"; done > "$T/known"
    while IFS='	' read -r has name place <&4; do
        real=$(real_path "$place/$skill")
        # this very skill: that copy is meant. With another one in the shared folder it would show twice, so what
        # is there is brought to the same
        if in_dir "$real" || edited "$real"; then
            goes_into "$name" "$place"
            [ $has != none ] || [ ! -f "$HOME/$SHARED/$skill/SKILL.md" ] || goes_into "$UNIVERSAL" "$HOME/$SHARED"
        else
            [ $has != none ] || goes_into "$UNIVERSAL" "$HOME/$SHARED"
            printf '%s\t%s\t%s\n' $has "$name" "$place" >> "$T/outs"
        fi
    done 4< "$T/copies"
    while IFS= read -r d; do echo "$(real_path "$d")/$skill"; done < "$T/into" > "$T/meant_at"
    while IFS= read -r place <&4; do
        t=$place/$skill real=$(real_path "$place/$skill")
        if ! filled "$t"; then room "$place" >> "$T/odd" || continue; put_down "$T/gives" add - "$real"
        elif leads_out "$t" "$real"; then yields in "$place" || continue
        elif in_dir "$real"; then
            if [ -e "$real/.git" ]; then   # commits of the person's that are pushed elsewhere: git does not bring such a clone to the version
                [ -z "$taking" ] || ! own_commits "$real" || unsent "$real" || yields in "$place" || continue
            elif [ ! -f "$t/SKILL.md" ]; then put_down "$T/gives" add - "$real"
            elif [ "$taking" = all ]; then put_down "$T/gives" all '?' "$real"; fi
        elif [ ! -f "$t/SKILL.md" ]; then no_skill "$t" >> "$T/odd"; continue
        elif edited "$real"; then put_down "$T/gives" yes "$(hashes "$real/SKILL.md" | first_line)" "$real"
        else yields in "$place" || continue; fi
        echo "$place" >> "$T/free"
    done 4< "$T/into"
    # The other skill in a program's second folder goes only if ours has a place that this program shows.
    while IFS='	' read -r has name place <&4; do
        {
            if [ $has = own ]; then N=$name awk -F'\t' '$1 == ENVIRON["N"] { print $2 }' "$T/named_for"; else echo "$HOME/$SHARED"; fi
        } | any_line -xF -f "$T/free" || continue
        [ $has = own ] || reads_shared "$name" >> "$T/notes"
        [ "$(real_path "$place/$skill")" = "$(real_path "$HOME/$SHARED/$skill")" ] || yields out "$place" || :
    done 4< "$T/outs"
    cat "$T/odd" >> "$T/taken"
    [ -n "$taking" ] || { grep '^add ' "$T/gives" > "$T/part"; mv "$T/part" "$T/gives"; }   # nobody has agreed that anything gives way
    what_was_there
}
in_dir() { its_record=$(record_of "$T/dir" "$1"); is "${its_record%% *}" "$HOLDS add"; }   # in_dir FOLDER: is it one of ours?
# leads_out PLACE REAL: is it a link that has to go, so that the skill can be updated there? One to a copy in a known folder stays,
# if there is one, and one to a clone of this very repository, which git updates
leads_out() {
    [ -L "$1" ] || return 1
    [ -e "$2" ] && grep -qxF "$2" "$T/known" && return 1
    ! { [ -z "$path" ] && [ -e "$2/.git" ] && in_dir "$2" && [ -n "$(remotes_there "$2")" ]; }
}
# SKILL.mds of this skill, to know by them an edited copy: $T/skill.md is the latest one, if it is to be installed at once, $T/skill.md.*
# those of the copies from there. 2: no answer
texts_of_it() {
    rm -f "$T"/skill.md.*; [ -n "$taking" ] || return 0
    text_no=0 text_here=; ! enabled_from_here || text_here=1
    if [ -n "$text_here" ]; then   # the one installed last lies in our own folder, unless it could be put nowhere yet
        [ ! -f "$ROOT/$skill/SKILL.md" ] || return 0
        text_at=$(noted "$skill" version_at) text_in=$(noted "$skill" path)
        [ -n "$text_at" ] || [ "$(noted "$skill" seen)" != 0 ] || text_at=$(noted "$skill" waiting_at) text_in=$(noted "$skill" there)
    fi
    while read -r was _ d; do
        ! is "$was" "$HOLDS" || ! cp "$d/SKILL.md" "$T/skill.md.$text_no" 2>/dev/null || text_no=$((text_no + 1))
    done < "$T/dir"
    [ $text_no = 0 ] && [ ! -s "$T/skill.md" ] || return 0   # with a copy from there the latest one may have to wait
    [ -n "$text_here" ] || { { [ -n "$commit" ] || refs || return 2; } && text_at=$commit text_in=$path; }
    [ -z "$text_at" ] || web "$T/skill.md" "$(raw "$text_at" "${text_in:+$text_in/}SKILL.md")" || { [ "$code" = 404 ] && : > "$T/skill.md"; } || return 2
}
# for the answer: whose are the copies that give way, as far as it is written down here? Into $T/before "whose<TAB>folder<TAB>words", and of
# a link "link<TAB>place<TAB>where it leads to"
what_was_there() {
    while read -r was with d <&4; do
        case $was/$with in */link) printf 'link\t%s\t%s\n' "$d" "$(real_path "$d")"; continue ;; in/*|out/*) ;; *) continue ;; esac
        # What was enabled until now is said by itself.
        [ -z "$(record_of "$T/was_enabled" "$d")" ] || enabled_from_here || continue
        known=$(
            now="$host $repo"; recorded "$d"
            case $? in   # without the opening brackets the sh of macOS takes the first pattern for the end of $( )
                (0)
                    if ! alike_names "$now" "$host $repo"; then label=$(source_in_full)
                    elif [ -e "$d/.git" ]; then echo "a git clone of this very skill"; exit
                    else exit; fi ;;
                (2) label=$(shown_address) ;;
                (*) exit ;;
            esac
            # An installer's record is one of the past: nobody has looked since whether the skill is still from there.
            if [ -e "$d/.git" ]; then echo "the skill from $label"
            elif [ -n "$from_gh" ] || [ "$d" = "$(real_path "$HOME/$SHARED/$skill")" ]; then echo "a skill once installed from $label"; fi
        )
        if [ -z "$known" ]; then
            known=$ANOTHER; ! spoilt "$d/SKILL.md" - || known="with an empty or damaged SKILL.md"
        fi
        printf 'whose\t%s\t%s\n' "$d" "$known"
    done 4< "$T/gives" > "$T/before"
}
way_back() {   # way_back SKILL.md: the address for the command that brings the skill in hand back; nothing if enable would not know it there by its name
    c=${path##*/}; c=${c:-${repo##*/}}
    ! { [ "$c" = "$skill" ] || [ "$(inner_name "$1")" = "$skill" ]; } || address
}
# tell_change INDENT: it was updated from elsewhere until now. What of that is still there is not updated any more. The command that takes it back puts the
# former one where it has given way
tell_change() {
    folders_of "$T/dir" > "$T/part"
    grep -vxF -f "$T/part" "$T/former" | programs_with > "$T/names"
    [ ! -s "$T/names" ] ||
        say "$1Not updated any more, because a skill can have one source only: the one from $until_now in $(listed_in "$T/names"), which stays as it is."
    [ -n "$until_page" ] || return 0
    if [ -s "$T/gave_way" ]; then say "$1To take that back, in its latest version: $(how install "$until_page" $(cat "$T/gave_way"))"
    else say "$1To take that back: $(how enable "$until_page")"; fi
}
tell_links() {   # tell_links INDENT: those that have given way
    while IFS='	' read -r known d leads_to; do
        [ "$known" != link ] || [ -L "$d" ] ||
            say "$1$(grep -qxF "ok - $d" "$T/dir" && echo "Replaced in" || echo "Taken out of") $(echo "$d" | programs_with | listed_in -): a link to $(short "$leads_to"). What it led to stays as it is."
    done < "$T/before"
}
tell_stays() {   # tell_stays INDENT: what is to give way and is still there, because the version has to wait or cannot be put there yet
    : > "$T/stays"; : > "$T/stays_yet"
    while read -r was with d; do
        case $was/$with in in/*|out/*) gives_way "$d" "$with" || continue   # it has gone, and ours could not come
            known=$(whose_was "$d"); echo "$(short "$d")${known:+ ($known)}" >> "$T/stays_yet" ;; yes/*) short "$d" >> "$T/stays" ;; esac
    done < "$T/dir"
    [ ! -s "$T/stays_yet" ] ||
        say "$1What lies there now stays until the new version can be put in its place, and is moved away then: $(listed_in "$T/stays_yet")."
    [ ! -s "$T/stays" ] || say "$1What lies there now stays until the new version can be put there: $(listed_in "$T/stays")."
}
# the skill in hand is taken without one: nothing gives way
no_address() { taking=; for k in gives before notes odd named_for former gave_way to_do; do : > "$T/$k"; done; rm -f "$T"/skill.md*; }
take_up() {   # take_up SKILL
    new_skill "$1"; no_address
    ! grep -qs neither "$TOP/way.now" || rm -f "${TOP:?}/way.now"   # it may be at another host, which the proxy does reach
}
# edited FOLDER: is it this very skill, with changes of somebody's in SKILL.md? It is held against the version that is to come, the copies
# from there and the one that was installed last. Any other gives way as a whole. A clone is not looked at so: git tells what it is
edited() {
    ! grep -qxF -e "link $1" -e "source $1" -e "unsure $1" "$T/other" && [ ! -e "$1/.git" ] && [ -f "$1/SKILL.md" ] || return 1
    for k in "$T"/skill.md*; do ! alike "$k" "$1/SKILL.md" || return 0; done
    enabled_from_here && alike "$ROOT/$skill/SKILL.md" "$1/SKILL.md"
}
# is the skill in hand enabled from the repository in hand?
same_repository() { is_enabled "$skill" && alike_names "$(noted "$skill" host) $(noted "$skill" repo)" "$host $repo"; }
# is it enabled from this very source? Another folder there is another source, but for the one to which the author has moved it since the last check; so is
# a repository made anew under the old name. 1: no, 2: no answer
enabled_from_here() {
    same_repository || return 1
    another_one=; { noted "$skill" path; noted "$skill" there; } | any_line -ixF -e "$path" || another_one=1
    # moved_here asks by the number of the author's, and somebody else's repository may have this name by now
    [ -z "$another_one" ] || [ -n "$id" ] || { named=$repo; about known; is_there=$?; repo=$named; [ $is_there = 0 ] || return $is_there; }
    its_id=$(noted "$skill" id); [ -z "$id" ] || [ -z "$its_id" ] || [ "$id" = "$its_id" ] || return 1
    [ -n "$another_one" ] || return 0
    asked_of="$skill $host $repo $path $(noted "$skill" there) $(noted "$skill" head)"   # it is asked for once, as long as this is so
    [ "$(sed 1d "$T/moved_here" 2>/dev/null)" = "$asked_of" ] || {
        moved_here; is_moved=$?
        [ $is_moved != 2 ] || { IFS=: read -r _ limit < "$T/refusal"; return 2; }
        printf '%s\n' $is_moved "$asked_of" > "$T/moved_here"
    }
    return "$(head -n 1 "$T/moved_here")"
}
# aside: for a process of its own, which looks for the skill in hand by its state, and leaves what is in hand as it is. If it ends with 2, no answer,
# $T/refusal has whose. 1: there is no state
aside() {
    main_t=$T; mkdir -p "$T/aside"; T=$T/aside S=$ROOT/$skill
    pass_on "$main_t" "$T"   # nothing is asked for twice
    trap 'k=$?; pass_on "$T" "$main_t"; [ $k != 2 ] || echo "$host:$limit" > "$main_t/refusal"' EXIT
    load "$S"
}
pass_on() { for f in "$1"/tree.* "$1"/repo.*; do [ ! -f "$f" ] || cp "$f" "$2"; done; }   # pass_on FROM TO: lists of files, and what repositories are
moved_here() (   # is the folder in hand, another one than the state has, that of the same skill? 1: no, 2: no answer
    asked_in=$path; aside || exit 1
    moment '' "$T/all"; [ $? != 2 ] || [ -n "$cut_short" ] || exit 2
    list HEAD "$asked_in" "$T/then"   # no skill is there now: it is the address of before it was moved
    case $? in 0) is_skill "$T/then" || exit 0 ;; 1) exit 0 ;; *) [ -z "$cut_short" ] || exit 1; exit 2 ;; esac
    list HEAD "$there" "$T/now"; case $? in 0) ! is_skill "$T/now" || exit 1 ;; 1) ;; *) [ -z "$cut_short" ] || exit 1; exit 2 ;; esac
    moved || exit $?
    alike_names "$there" "$asked_in"
)
# The skill in hand is enabled from the address, and none is there now: says why, unless its author has only moved it. 2: no answer
deleted() (
    aside || exit 0
    cut_short=; find_now || { [ -z "$cut_short" ] || exit 0; exit 2; }   # of a list cut short nobody can tell
    { [ -z "$gone" ] && is_skill "$T/now"; } || none_there
)
# the source in hand, so that it is not taken for the one until now
source_apart() { if same_repository && ! enabled_from_here; then source_in_full; else label; fi; }
yields() {   # yields in|out FOLDER_OF_SKILLS: may the other skill there be put out of the way? Into $T/gives, or into $T/taken why not
    its_at=$2/$skill real=$(real_path "$its_at") at=$(real_path "$2")/$skill
    if of_the_source "$2"; then note "$(short "$2") is $(why_apart $apart): left alone." >> "$T/taken"; return 1
    # the link goes, what it leads to is not touched
    elif [ -L "$its_at" ] && { [ "$1" = out ] || [ ! -e "$real" ] || ! grep -qxF "$real" "$T/meant_at"; }; then what="link $at"
    elif [ -L "$its_at" ] && ! [ -L "$real/SKILL.md" ] && grep -qxF -e "link $real" -e "source $real" -e "unsure $real" "$T/other"; then
        note "$(short "$its_at") leads into a git checkout: left alone." >> "$T/taken"; return 1
    elif [ -e "$real/.git" ] && unsent "$real"; then note "$(short "$its_at"): $why." >> "$T/taken"; return 1
    else what="$(hashes "$real/SKILL.md" | first_line) $real"; fi
    [ "$1" = in ] || ! grep -qxF "in $what" "$T/gives" || return 0   # one folder of two programs: ours comes in its place
    put_down "$T/gives" "$1" "${what%% *}" "${what#* }"
}
# The question into which programs the skill in hand is to go, or if none is in hand those of $T/picked: one for the dialogue and for install.
# to_choose_from: its rows, "name<TAB>what it will replace there", into $T/offered, and into $T/lines what is said before them. has_it: a copy that is or
# will be updated is there already. 1: there is nothing to choose, 2: no answer
to_choose_from() {
    where_they_lie "$skill"; places > "$T/offers"
    if [ -z "$skill" ]; then   # their sources are not known yet, so nothing can be said of what lies there under their names
        has_it=1; cmp -s "$T/on" "$T/picked" && ! grep -qxF -f "$T/asleep" "$T/picked" && k=are || k="will be"
        echo "Updates $k enabled wherever these skills are installed." > "$T/lines"
        awk -F'\t' '
            FILENAME == ARGV[1] { wanted[$0]; all++; next } FILENAME == ARGV[2] { name[++n] = $1; next }
            $1 in wanted && $2 != "." && !was[$1, $2]++ { has[$2]++ }
            END { for (i = 1; i <= n; i++) if (has[name[i]] != all) print name[i] "\t" (has[name[i]] ? "has " has[name[i]] " of " all : "") }' \
            "$T/picked" "$T/offers" "$T/lie" > "$T/offered"
    else   # all that install would do in each of them is found out: so a row says what will be
        taking=${taking:-others}
        { cut -f1 "$T/offers"; N=$skill awk -F'\t' '$1 == ENVIRON["N"] && $2 != "." && $3 != "comes" { print $2 }' "$T/lie"; } > "$T/meant"
        targets; survey || return 2
        while read -r was _ d; do
            is "$was" "$HOLDS add" || continue
            # git does not bring such a clone to a new version
            if [ -e "$d/.git" ] && own_commits "$d"; then ! unsent "$d" || note "$(short "$d"): $why." >> "$T/taken"; echo "own$TAB$d"
            else echo "ours$TAB$d"; fi
        done < "$T/dir" > "$T/in_it"
        {
            cat "$T/in_it"; sed "s/^\([^ ]*\) \([^ ]*\) /gives$TAB\1$TAB\2$TAB/" "$T/gives"
            sed "s/^/free$TAB/" "$T/free"; sed "s/^/into$TAB/" "$T/named_for"; sed "s/^/offer$TAB/" "$T/offers"; sed -n "s/^none$TAB/reads$TAB/p" "$T/copies"
            sed "s/^/lie$TAB/" "$T/lie"
        } | N=$skill awk -F'\t' -v another="another skill of this name" -v changed="a copy changed by hand" \
            -v link="a link to another folder" -v own="a git folder with commits of your own" -v shared="$UNIVERSAL" '
            function program(p) { if (!(p in known)) { known[p]; name[++n] = p } }
            $1 == "ours" { good[$2]; next } $1 == "own" { mine[$2]; next }
            $1 == "gives" { word[$4] = $3 == "link" ? "link" : $2; next }
            $1 == "free" { free[$2]; next } $1 == "offer" { program($2); next } $1 == "reads" { reads[$2]; next }
            $1 == "into" && $3 in free { can[$2]; if (word[$3 "/" ENVIRON["N"]] == "link") there[$2] = link }   # one that leads nowhere is no copy
            $1 == "into" { next }
            $2 != ENVIRON["N"] || $3 == "." { next }
            {
                program($3); was[$3]; if ($3 == shared) common = $6
                if ($4 == "comes" || $6 in good || $5 in good) { if ($4 != "comes") has[$3]; next }
                k = $6 in word ? word[$6] : word[$5]
                # what a link leads to gives way only if that place is chosen too, as it is for whoever reads the shared folder
                if (k == "in" && $5 != $6 && !($6 == common && $3 in reads)) k = "link"
                if (k == "" || k == "add") next
                there[$3] = $6 in mine ? own : k == "link" ? link : k == "yes" ? changed : another
                if ($3 != shared && k != "link" && $6 == common) reads[$3]
            }
            END { for (i = 1; i <= n; i++) {
                p = name[i]
                if (p in has) print "has\t" p
                if (p in there) print "row\t" p "\twill replace " there[p] (!(p in reads) || !(shared in there) ? "" : \
                    there[p] == there[shared] ? ", in " shared " too" : ", and in " shared " " there[shared])
                else if (!(p in was) && p in can) print "row\t" p "\t"
            } }' > "$T/part"
        sed -n "s/^row$TAB//p" "$T/part" > "$T/offered"; sed -n "s/^has$TAB//p" "$T/part" > "$T/names"; has_it=; [ ! -s "$T/names" ] || has_it=1
        enabled_from_here && [ ! -s "$T/asleep" ] && k=are || k="will be"
        (
            ! is_enabled "$skill" || enabled_from_here ||
                echo "Until now $skill has been updated from $(apart=; ! same_repository || apart=1; host=$(noted "$skill" host) repo=$(noted "$skill" repo) path=$(noted "$skill" path)
                    if [ -n "$apart" ]; then source_in_full; else label; fi). It can have one source only: where you do not replace it, it is not updated any more."
            [ -z "$has_it" ] || echo "Updates of $skill $k enabled where it is installed: $(listed_in "$T/names")."
            inner=1; to_come ""; cat "$T/taken"
        ) > "$T/lines"
    fi
    [ -s "$T/offered" ]
}
# ask_where [LINES to be said before]: into $T/wanted the programs that are chosen, none if it is to go nowhere else; for the skill in hand what is to be
# done there is found out at once (into_wanted). 1: back, 3: there was nothing to choose, and it goes on without
ask_where() {
    : > "$T/wanted"
    while :; do
        [ -z "$skill" ] || busy "Looking at what is there"
        to_choose_from; case $? in
            1)  [ -n "$skill" ] || return 3
                [ -z "$has_it" ] || { no_address; return 3; }   # no copy is from the source, and none can be put anywhere
                [ "$command" != install ] || { say_all < "$T/lines" >&2; die "$NOWHERE Nothing was changed."; }
                notice "$(cat "$T/lines")" "$NOWHERE"; return 1 ;;
            2) [ "$command" != install ] || no_answer; notice "$(why_not)."; return 1 ;;
        esac
        them=it; [ -n "$skill" ] || them=them
        [ -z "$has_it" ] && k="Where to install $skill" || k="Where else to install $them"
        if [ -s "$T/lines" ]; then question "$@" "$(cat "$T/lines")" "$k and enable updates?"; else question "$@" "$k and enable updates?"; fi
        with_universal < "$T/offered" > "$T/rows"
        # From the menu of what is enabled it would do the same as "back". Elsewhere it leads on: to the days, or as install does, to what is to be put right
        row "Choose all"; [ -z "$has_it" ] || [ -n "$from_menu" ] || row "Nowhere else"
        wants=many help=help_where; under "Type the number of each program to install $them into."
        [ "$command" != install ] || { back=Exit; echo "The same without questions: $(for_example)" >> "$T/under"; }
        reply || return 1
        k=$(($(wc -l < "$T/offered")))
        for number in $chosen; do
            if [ "$number" -le $k ]; then sed -n "${number}p" "$T/offered"; elif [ "$number" = $((k + 1)) ]; then cat "$T/offered"; fi
        done | cut -f1 > "$T/wanted"
        [ -n "$skill" ] || return 0
        [ -s "$T/wanted" ] || { no_address; return 0; }
        busy "Looking at what is there"; into_wanted; case $? in 0) return 0 ;; 1) notice "$(cat "$T/taken")" ;; 2) notice "$(why_not)." ;; esac
    done
}
where_else() { from_menu=1; ask_where; result=$?; from_menu=; return $result; }   # the same for what is enabled already, from its menu
# into_wanted [gaps]: the skill in hand is to go into the programs of $T/wanted; what lies there under its name gives way, as with install. gaps: only
# into those that have nothing there. 1: it can go into none of them, $T/taken says why, 2: no answer
into_wanted() {
    cp "$T/wanted" "$T/meant"
    if [ -z "$1" ]; then taking=${taking:-others}
    else
        where_they_lie "$skill"; N=$skill awk -F'\t' '
            FILENAME == ARGV[1] { if ($1 == ENVIRON["N"]) has[$2]; next } !($0 in has)' "$T/lie" "$T/wanted" > "$T/meant"
        [ -s "$T/meant" ] || return 0
    fi
    targets; survey || return 2
    cut -f2 "$T/named_for" | any_line -xF -f "$T/free"
}
placed() {   # the programs of $T/named_for that have the skill now, into $T/names. 1: none
    while IFS='	' read -r name place; do
        ! grep -qxF "ok - $(real_path "$place/$skill")" "$T/dir" || echo "$name"
    done < "$T/named_for" | awk '!was[$0]++' > "$T/names"
    [ -s "$T/names" ]
}
# ---- Several at once, and where a skill is from ----
shown_address() {   # $elsewhere: somebody else may have written it; one that is a single word needs no quotes
    k=$(shown "$elsewhere"); case $elsewhere in *[!!-~]*) ;; *) k=${k#\"} k=${k%\"} ;; esac; echo "$k"
}
foreign() { echo "it was installed from $(shown_address), which is not on GitHub, GitLab or Codeberg"; }
# unknown [partly]: why no source was chosen, and what to do: all that a person in the dialogue is told (offers). partly: some host could not be
# asked
unknown() {
    [ -z "$1" ] || doubt=   # a reason found among those that could be asked
    before_it="${gone_from:+ $(had_it_once)}${other_one:+ $(not_then)}${doubt:+ $doubt}"
    nowhere="$([ -n "$gone_from" ] || echo "not found where it is from.")$before_it"; nowhere=${nowhere# }
    if [ -n "$conflict" ]; then
        note "different skills lie under this name, and only one of them can be updated. Look which one is meant:"
        rows_to_enable
    elif [ -n "$1" ] && [ -s "$T/proved" ]; then
        if several "$T/proved"; then k="These have published this very version, but not all could be asked, so the author's may not be among them:"
        else k="This one has published this very version, but not all could be asked, so it may not be the author's:"; fi
        note "${before_it:+${before_it# } }$k"
        rows_to_enable
    elif several "$T/proved"; then
        note "not certain where it is from.$before_it These have published this very version; look which one is the author's:"
        rows_to_enable
    elif [ -s "$T/proved" ]; then
        note "not certain where it is from.$before_it This one has published this very version; look whether it is the author's:"
        rows_to_enable
    elif [ -n "$no_text" ]; then
        note "$(without_text).$before_it To install it anew: $(how_again install "${no_text_at:-<address of its page>}")"
    elif [ -n "$as_written" ]; then
        take "$as_written"
        k=${path##*/}; if [ "$again_by" = enable ]; then k="To update it from there all the same"
        elif alike_names "${k:-${repo##*/}}" "$skill"; then k="To put what is published there in its place"
        else k="To install what is published there, under the name that it has there"; fi
        note "it was installed from $(label), but $(unlike_it) $k: $(how_again "$again_by" "$(address)")"
    elif [ -s "$T/similar" ]; then
        note "$nowhere $ONLY_SIMILAR"
        while read -r row <&3; do take "$row"; k=$(speaks_for); note "    ${k:+$k: }$(address)"; done 3< "$T/similar"
        note "To put one of them, or another one that you know, in the place of your copy: $(how_again install "<address of its page>")"
    else note "$nowhere If you know $([ -n "$gone_from" ] && echo "where it is now" || echo it): $(how_again enable "<address of its page>")"; fi
    not_seen
}
rows_to_enable() {   # each of $T/proved with what speaks for it and its command
    if [ -n "$conflict" ]; then cat "$T/proved"; else sort -k2,2nr -k8,8 "$T/proved"; fi > "$T/offer"   # as in offers
    while read -r row <&3; do take "$row"; k=$(speaks_for); note "    ${k:+$k: }$(how_again enable "$(address)")"; done 3< "$T/offer"
}
had_it_once() { echo "$gone_from had it, but has no such skill now."; }
without_text() {
    [ -z "$no_text_of" ] || { echo "it was installed from $no_text_of, but its SKILL.md has no text of its own, so nobody can tell whether it is still from there"; return; }
    echo "its SKILL.md has no text of its own, so nobody can tell where it is from"
}
unlike_it() {   # why a copy does not count as the one that was installed from there
    [ -z "$unshown" ] || { echo "it cannot be shown that your copy was ever published there."; return; }
    echo "no version in the history of its main branch has the text of your copy: it was changed by hand, has got another name, or is of another branch."
}
ONLY_SIMILAR="These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one."
not_then() { echo "It was installed from $other_one, but the repository of this name did not have it then: it is another one, or was made anew."; }
speaks_for() {   # what speaks for the source in hand, one of those that were found, or against it
    its_now=${now:-$last_now} l=; [ -z "$conflict" ] || l=", in $(lies_in)"   # if another copy was searched last, perhaps nobody was asked for the time
    l=$l$(big "${installs:-0}" install)$(big "${stars:-0}" star)
    if [ "${born:-0}" != 0 ]; then l=$l$(date_of "$born" '+, since %Y-%b'); [ -z "$its_now" ] || [ "$born" -lt $((its_now - MONTH)) ] || l="$l, new"; fi
    [ "${fork:-0}" = 0 ] || l="$l, a fork"
    [ "${link:-0}" = 0 ] || l="$l, your copy links to it"
    echo "${l#, }"
}
not_seen() {   # those of $T/unseen, with the reason; but the one that why_not has told of, if it is written down as the source
    while read -r row <&3; do
        take "$row"; [ "$cannot" != "$(label) $OTHER_FORMAT" ] || continue
        if grep -qxF "$host/$repo" "$T/sha256" 2>/dev/null; then k=$OTHER_FORMAT; else k="has too many files to look through"; fi
        note "It may also be from $(address), which $k."
    done 3< "$T/unseen"
}
address() {   # of the skill's page
    case $host in gitlab.com) p=/-/tree/HEAD ;; codeberg.org) p=/src/branch/HEAD ;; *) p=/tree/HEAD ;; esac
    echo "https://$host/$repo${path:+$p/$(encode "$path")}"
}
# the address for a command to be copied: the one that was typed, if it needs no quotes
as_given() { case $target in *[!A-Za-z0-9._/:-]*) address ;; *) echo "$target" ;; esac; }
# The source of the skill in hand, without questions. Different skills may lie under its name, so every copy that is no version of a source found already is
# looked for by itself. What has no source cannot be updated anyway; if there are two sources or more, only a person can say which is meant.
# 0: one source, in hand; written: it was written down when the skill was installed. 1: none, or a person has to choose, from the rows of $T/proved;
# conflict: they are of different skills (lies_in). 2: no answer, about one of the copies at least. 5, only with "asked", that is if a person is asked next:
# none but one that was written down and never had this very text. What is to be told of it: doubt, why none of $T/proved was chosen; gone_from; other_one;
# as_written, the source of that last kind; no_text: no copy has a text to go by
find_sources() {   # find_sources [asked]
    written= conflict= as_written= unshown= no_text_of= no_text_at= silent_at= silent_why=
    first_gone= first_elsewhere= first_other= first_doubt= sure_one= at_hand_now= no_text=1
    for k in similar lost unseen; do : > "$T/$k.all"; done; : > "$T/sources"; : > "$T/source_rows"; : > "$T/settled"
    # the text of a clone counts for nothing: its remote says where it is from
    copies_of "$skill" > "$T/own_copies"
    : > "$T/others_known"; : > "$T/say_it"
    while IFS= read -r copy; do
        textless "$copy/SKILL.md" || no_text=
        k=$copy; [ -e "$copy/.git" ] || k=$(hashes "$copy/SKILL.md" | first_line); printf '%s\t%s\n' "${k:--}" "$copy"
        ! { [ -e "$copy/.git" ] || [ -n "$(record "$copy" github-repo)" ]; } || echo "$copy" >> "$T/say_it"
    done < "$T/own_copies" > "$T/texts"
    # Some say by themselves where they are from. If one is from another repository than it says, that one is not chosen for a copy beside it either: so
    # these are asked about first.
    if [ -s "$T/say_it" ] && [ "$(wc -l < "$T/say_it")" -lt "$(wc -l < "$T/own_copies")" ]; then
        while IFS= read -r copy <&9; do
            other_one=; from_record; [ $? != 2 ] || went_silent; first_other=${first_other:-$other_one}
        done 9< "$T/say_it"
    fi
    [ "$(cut -f1 "$T/texts" | sort -u | wc -l)" -gt 1 ] && differ=1 || differ=
    while IFS='	' read -r its_text copy <&9; do
        ! grep -qxF "$copy" "$T/settled" || continue
        N=$its_text awk -F'\t' '$1 == ENVIRON["N"] { print $2 }' "$T/texts" > "$T/same_text"; cat "$T/same_text" >> "$T/settled"
        for k in proved similar lost unseen; do : > "$T/$k"; done
        gone_from= elsewhere= other_one= doubt= limit= noted= at_hand_now=
        from_record; result=$?
        case $result in
            0) noted=1 ;;
            2) [ -n "$1" ] && ! hourly && { went_silent; from_search; result=$?; } ;;
            5) as_written="0 0 0 0 0 0 $host $repo $path" again_by=install; [ ! -e "$copy/.git" ] || again_by=enable
                [ "$all" != none ] || unshown=1
                [ -z "$1" ] || [ -n "$differ" ] || return 5
                from_search; result=$? ;;
            *) from_search; result=$? ;;
        esac
        [ $result != 2 ] || went_silent
        if [ $result = 0 ]; then
            its_row="0 0 0 0 0 0 $host $repo $path"
            [ -n "$noted" ] || { k=$(R="$host $repo" awk '$7 " " $8 == ENVIRON["R"]' "$T/proved" | first_line); its_row=${k:-$its_row}; }
            [ -n "$sure_one" ] || {
                sure_one=$its_row at_hand_now=1 written=$noted sure_reason=$reason sure_gone=$gone_from sure_other=$other_one; cp "$T/proved" "$T/proved.sure"
            }
            echo "$its_row" >> "$T/source_rows"
            if [ -n "$differ" ]; then
                judge; [ $? != 2 ] || went_silent
                { echo "$copy"; folders_of "$T/dir"; } | awk '!was[$0]++' > "$T/same_text"; cat "$T/same_text" >> "$T/settled"
            fi
            K=$(source_key) awk '{ print "sure\t" $0 "\t" ENVIRON["K"] }' "$T/same_text" >> "$T/sources"
        else
            first_gone=${first_gone:-$gone_from} first_elsewhere=${first_elsewhere:-$elsewhere}
            first_other=${first_other:-$other_one} first_doubt=${first_doubt:-$doubt}
            for k in similar lost unseen; do cat "$T/$k" >> "$T/$k.all"; done; cat "$T/proved" >> "$T/source_rows"
            while read -r _ _ _ _ _ _ k <&3; do K=$k awk '{ print "doubt\t" $0 "\t" ENVIRON["K"] }' "$T/same_text"; done 3< "$T/proved" >> "$T/sources"
        fi
        [ -z "$silent_at" ] || { [ -n "$1" ] && ! hourly; } || break
    done 9< "$T/texts"
    [ -z "$differ" ] || for k in $LISTS; do : > "$T/$k"; done
    # Of a copy whose source is not certain nothing is to be asked if it is a version of a source that is. If all that are left may be from the same one, they
    # are one skill, else they are different ones.
    awk -F'\t' '
        { kind[NR] = $1; folder[NR] = $2; source[NR] = $3 } $1 == "sure" { of_sure[$2]; if (!($3 in sure)) { sure[$3]; sures++ } }
        END {
            for (i = 1; i <= NR; i++) if (kind[i] == "doubt" && !(folder[i] in of_sure)) {
                if (!(folder[i] in left)) { left[folder[i]]; lefts++ }
                if (!((folder[i], source[i]) in was)) { was[folder[i], source[i]]; has[source[i]]++ }
            }
            for (s in has) if (has[s] == lefts) common = 1
            print (!sures && !lefts ? "none" : sures == 1 && !lefts ? "one" : !sures && common ? "doubt" : "conflict")
            for (i = 1; i <= NR; i++)
                if (kind[i] == "sure" || ((folder[i] in left) && (sures || !common || has[source[i]] == lefts))) print source[i] "\t" folder[i]
        }' "$T/sources" > "$T/part"
    read -r verdict < "$T/part"; sed 1d "$T/part" > "$T/lie_in"
    awk 'FILENAME == ARGV[1] { sub(/\t.*/, ""); shown[$0]; next } { k = $0; for (i = 1; i <= 6; i++) sub(/^[^ ]* /, "", k); sub(/ +$/, "", k) }
        k in shown && !was[k]++' "$T/lie_in" "$T/source_rows" > "$T/proved"
    for k in similar lost unseen; do   # each once: what the rows say besides may differ from copy to copy
        awk '{ k = $0; for (i = 1; i <= 6; i++) sub(/^[^ ]* /, "", k); sub(/ +$/, "", k) } !was[k]++' "$T/$k.all" > "$T/$k"
    done
    gone_from=$first_gone elsewhere=$first_elsewhere other_one=$first_other doubt=$first_doubt
    case $verdict in
        none) doubt= ;;
        doubt) elsewhere= ;;
        conflict) conflict=1 gone_from= elsewhere= other_one= doubt= ;;
        *) elsewhere= other_one= doubt= ;;
    esac
    [ "$verdict" = none ] || as_written=
    if [ "$verdict" = none ] && [ -n "$as_written" ] && [ -n "$1" ]; then take "$as_written"; return 5; fi
    [ -z "$silent_at" ] || { host=${silent_at%:*} limit=${silent_at##*:} cannot=$silent_why; return 2; }
    cannot=
    [ "$verdict" = one ] || return 1
    [ -n "$at_hand_now" ] || take "$sure_one"
    reason=$sure_reason gone_from=$sure_gone other_one=$sure_other; [ -n "$written" ] || cp "$T/proved.sure" "$T/proved"
}
went_silent() { [ -n "$silent_at" ] || silent_at=$host:$limit silent_why=$cannot; }   # of find_sources: the first that did not answer
source_key() { k="$host $repo $path"; echo "${k% }"; }
lies_in() {   # the programs in which the copies lie that are from the source in hand
    K=$(source_key) awk -F'\t' '$1 == ENVIRON["K"] { print $2 }' "$T/lie_in" | programs_with > "$T/names"; ten_of "$T/names" ours
}
# What is written down, if the copy is from there. It is believed only if the repository that has the name now had the skill when that was
# written down (held_then), for a name can go over to somebody else; else other_one names it, and the way is that of a skill of which nothing is
# written down. But a clone can only be updated from its remote, so nobody else is searched for (by_remote). 1: nothing, 2: no answer, 5: the skill
# is there, but it never had this very text
from_record() {
    by_remote=; recorded "$copy" || return 1
    if [ -e "$copy/.git" ]; then by_remote=1
        its_text HEAD > "$T/its_text" && textless "$T/its_text" && return 1
    elif textless "$copy/SKILL.md"; then   # whether the repository had the skill then the log can tell all the same
        no_text_of=$(label) hint=$path; echo SKILL.md > "$T/its_files"; [ -n "$path" ] || return 1
        held_then; case $? in 0) no_text_at=$(address) ;; 1) another_one; no_text_of= ;; esac
        return 1
    fi
    texts_noted || return 2
    hint=$path; if [ -e "$copy/.git" ]; then refs; else locate "$all" "$hint"; fi
    case $? in
        0) ;;
        1)  # of a clone's that nobody can get at enabling says so: nothing comes from there
            [ ! -e "$copy/.git" ] || return 0
            gone_from=$(label); return 1 ;;
        2) [ "$code" = 404 ] && return 1; return 2 ;;
        *) return 1 ;;
    esac
    proved "$all"; proof_is=$?
    [ $proof_is != 1 ] || [ "$all" = none ] || [ -e "$copy/.git" ] || { other_folders "$all"; proof_is=$?; }
    [ $proof_is != 2 ] || return 2
    held_then; case $? in 1) another_one; return 1 ;; 2) return 2 ;; esac
    [ $proof_is = 0 ] || [ -n "$had_this" ] || return 5
}
# May git be asked about the clone $copy (what_it_starts)? If not, what lies there tells where it is from: its SKILL.md, and when .git was written
may_ask() ( in=$copy; what_it_starts; )
its_text() { if may_ask; then clone_git "$copy" cat-file blob "$1:SKILL.md"; else cat "$copy/SKILL.md" 2>/dev/null; fi; }   # its_text COMMIT
its_git_file() ( in=$copy; k=$(just_git rev-parse --git-path "$1") || exit 1; case $k in /*) echo "$k" ;; *) echo "$in/$k" ;; esac )
another_one() { other_one=$(label); echo "$other_is" >> "$T/others_known"; }   # the repository in hand is not the one that was written down
# Sets all, the texts by which the copy shows that it is from the source in hand, as proved takes them. gh has written into the file, so its text is
# asked for in the folder that its lines name; of a clone it is what git knows from there, and its latest commit. 2: no answer
texts_noted() {
    all=none
    if [ -n "$from_gh" ]; then
        echo SKILL.md > "$T/its_files"; gh_tree=$(record "$copy" github-tree-sha); case $gh_tree in ''|*[!0-9a-f]*) return 0 ;; esac
        list "$gh_tree" '' "$T/then"; case $? in 1) return 0 ;; 2) return 2 ;; esac
        cut -c49- "$T/then" > "$T/its_files"
        all=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/then")
    elif [ -e "$copy/.git" ] && may_ask; then
        all=$({ echo HEAD; clone_git "$copy" for-each-ref --count=20 '--format=%(refname)' refs/remotes/origin; } |
            while read -r r; do clone_git "$copy" rev-parse -q --verify "$r:SKILL.md"; done | awk '!was[$0]++' | paste -sd'|' -)
    else all=$(hashes "$copy/SKILL.md" | paste -sd'|' -); fi
    all=${all:-none}
}
# when was it written down where the copy is from (first_noted), and when was the skill last fetched there (last_noted)? In seconds; empty: nobody can tell
noted_when() {
    first_noted= last_noted=
    if [ -n "$from_gh" ]; then   # gh writes no date, but it has written the files, and a person may have changed one since
        first_noted=$(first_line 50 < "$T/its_files" | while IFS= read -r f; do written_at "$copy/$f"; done | sort -n | first_line) last_noted=$first_noted
    elif [ -e "$copy/.git" ]; then   # its journal begins with the cloning. If the remote is another one by now, nobody can tell since when
        k=$(sed -n '1s/^[0-9a-f]* \([0-9a-f]*\) .*> \([0-9]\{1,\}\) [-+][0-9]*.clone: from /\2 \1 /p' "$(its_git_file logs/HEAD)" 2>/dev/null)
        if [ -z "$k" ]; then   # git clears it in time; then a file tells that it writes at the beginning and never again. What was begun here is no clone
            sed -n 1p "$(its_git_file logs/HEAD)" 2>/dev/null | any_line '^0000000' || first_noted=$(written_at "$(its_git_file description)")
            return
        fi
        first_noted=${k%% *}; k=${k#* }; at_first=${k%% *}
        (from="$host $repo"; understand "$(echo "${k#* }" | as_page)" >/dev/null && alike_names "$from" "$host $repo") || first_noted=
        [ -n "$first_noted" ] && if may_ask; then
            clone_git "$copy" rev-parse -q --verify "$at_first:SKILL.md" >/dev/null &&
                clone_git "$copy" merge-base --is-ancestor "$at_first" refs/remotes/origin/HEAD
        else   # was it cloned from the main branch, and is what lies there of that day?
            [ "$(wc -l < "$(its_git_file logs/HEAD)")" -eq 1 ] &&
                [ "$(sed -n '1s/^[0-9a-f]* \([0-9a-f]*\) .*/\1/p' "$(its_git_file logs/refs/remotes/origin/HEAD)" 2>/dev/null)" = "$at_first" ]
        fi && last_noted=$first_noted
    else
        last_noted=$(installer_says updatedAt | awk "$SECS"'{ print secs($0) }')
        first_noted=$(installer_says installedAt | awk "$SECS"'{ print secs($0) }'); first_noted=${first_noted:-$last_noted}
        [ "${first_noted:-0}" -gt 0 ] || { first_noted=$(written_at "$copy/SKILL.md"); last_noted=$first_noted; }
    fi
    [ "${first_noted:-0}" -gt 0 ] || first_noted=
    [ "${last_noted:-0}" -gt 0 ] || last_noted=
}
written_at() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null; }   # when a file was written, in seconds
# Is the repository in hand the one that was written down? Not if it is younger than that, nor if by its host's log it did not have the skill then. An hour is
# left, for the clock of this computer may be wrong. What nobody can tell is no reason against it. had_this: it had then the very text that was cloned, which
# its history may have lost since. 1: no, 2: no answer
held_then() {
    had_this= other_is="$host $repo"; noted_when; [ -n "$first_noted" ] || return 0
    row_noted="0 0 0 0 0 0 $host $repo $path" untold=; echo "$row_noted" > "$T/pool"
    if settled "$T/pool" && [ -s "$T/pool" ] && clock "$T/pool"; then held_by_log; held_is=$?; else held_is=2; fi
    take "$row_noted"; return $held_is
}
held_by_log() {   # for held_then, with its one row in $T/pool. It stood then where it is now or was before, as far as that was read, or where it was noted
    row_now=$(cat "$T/pool"); take "$row_now"; other_is="$host $repo"   # it may have another name by now
    [ "$born" -le $((first_noted + 3600)) ] || return 1
    [ -n "$last_noted" ] || return 0
    m=$(((now - last_noted) / 60 - 60)); [ $m -gt 0 ] || m=0
    [ "$hint" = "$path" ] || [ -z "$hint$(installer_says skillPath)" ] || echo "0 0 0 $born 0 0 $host $repo $hint" >> "$T/pool"
    awk -v m=$m '{ print NR, m, "then" }' "$T/pool" > "$T/questions"
    [ "$host" != gitlab.com ] || { pushed $((now - m * 60)) || return 2; [ -n "$logged" ] || return 0; }
    [ ! -e "$copy/.git" ] || { its_text "$at_first" > "$T/want.a"; tr -d '\r' < "$T/want.a" > "$T/want.b"; }
    had_then || { [ -n "$untold" ] && return 0; return 2; }
    grep -q ' [12]$' "$T/told" || return 1
    [ ! -e "$copy/.git" ] || ! grep -q ' 2$' "$T/told" || had_this=1
    take "$row_now"   # had_then has gone over others
    # A branch made anew answers with its first state, whenever one asks.
    days_since=$(((now - last_noted) / 86400)); [ "$host" = github.com ] && [ $days_since -gt 0 ] || return 0
    logged $days_since || return 2; then_had=$logged; logged 9999 || return 2
    [ -n "$then_had" ] && [ "$then_had" = "$logged" ] || return 0
    branch_born || return 2
    [ -z "$branch_since" ] || [ "$branch_since" -le $((last_noted + 3600)) ]
}
from_search() {   # the chosen one of those who are proved. 1: none, 2: no answer
    [ -z "$elsewhere$by_remote" ] || return 1
    limit=; search "$copy/SKILL.md" || return 2
    choose; case $? in
        0)  # one that was called another one than the one written down has not become its author by standing there for long
            [ -s "$T/others_known" ] && echo "$host $repo" | any_line -ixFf "$T/others_known" || { other_files; return; }
            doubt=; return 1 ;;
        2) return 2 ;;
    esac
    awk '!$5' "$T/lost" > "$T/part"   # a fork passes for having had it if a relative has
    [ -s "$T/proved" ] || [ ! -s "$T/part" ] || { take "$(head -n 1 "$T/part")"; gone_from=${gone_from:-$(label)}; }
    return 1
}
# One was chosen by SKILL.md alone. Has a copy another file just as another one of the proved has it, and the chosen one never had it so? Then the
# copy is from there, and nobody is chosen. What neither of them had is the person's own. 1: so it is, doubt says it, 2: no answer
other_files() {
    several "$T/proved" || return 0
    winner="0 $installs $stars $born $fork $link $host $repo $path"
    K="$host $repo" awk '$7 " " $8 != ENVIRON["K"]' "$T/proved" | sort -k2,2nr | first_line 5 > "$T/rivals"   # a counted question for each
    while IFS= read -r it <&4; do
        [ ! -e "$it/.git" ] || continue
        files_of_rivals; result=$?
        for k in $LISTS now; do : > "$T/$k"; done   # a person may choose another one, and then nothing of this is true
        [ $result != 2 ] || return 2   # its host is named then
        take "$winner"; [ $result = 0 ] || return 1
    done 4< "$T/same_text"
}
files_of_rivals() {   # the same for the copy it. What of it the chosen one has or had is found out as in what_it_has
    compare_anew; for k in $LISTS now try; do : > "$T/$k"; done; careful=1 texts=$wanted not_had=
    take "$winner"; proved "$texts"; [ $? != 2 ] && spans || return 2
    moment "$path" "$T/try"; [ $? != 2 ] || [ -n "$cut_short" ] || return 2
    fits_better "$T/try"
    while file=$(odd_one); [ -n "$file" ]; do
        echo "$file" >> "$T/asked_of"; author_ever "$file"; case $? in 1) not_had=1 ;; 2) return 2 ;; esac
    done
    [ -n "$not_had" ] || unnamed || return 0
    while read -r rival <&3; do
        take "$rival"; : > "$T/rival"; list HEAD "$path" "$T/rival"; [ $? != 2 ] || [ -n "$cut_short" ] || return 2
        just_so; result=$?
        if [ $result = 1 ]; then   # perhaps it had them when it had this text
            take "$rival"; proved "$texts"; case $? in 1) continue ;; 2) return 2 ;; esac
            : > "$T/rival"; list "${hit%% *}" "${hit#* }" "$T/rival"; [ $? != 2 ] || [ -n "$cut_short" ] || return 2
            just_so; result=$?
        fi
        case $result in 1) continue ;; 2) return 2 ;; esac
        doubt="$(take "$winner"; label) was the first to publish this SKILL.md, but $(shown "$file") of your copy is that of $(take "$rival"; label)."
        return 1
    done 3< "$T/rivals"
}
# just_so: is there a file in the list $T/rival that the copy has just so, and the chosen one never had? Sets file. 1: no, 2: no answer
just_so() {
    names_of "$T/rival"; take "$winner"; { cut -c 8- "$T/fits"; cut -d' ' -f2- "$T/had"; } > "$T/known"
    awk 'FILENAME == ARGV[1] { known[$0]; next } FILENAME == ARGV[2] { its[$0]; next }
        { k = substr($0, 8); f = substr($0, 49) } f != "SKILL.md" && (k in its) && !(k in known) { print f }' "$T/known" "$T/its" "$T/rival" > "$T/just_so"
    while IFS= read -r file <&7; do
        ! spoilt "$it/$file" - || continue
        ! grep -qxF "$file" "$T/asked_of" || return 0
        echo "$file" >> "$T/asked_of"
        # not by author_ever at once: of a file that never was GitHub's feed knows nothing, and the next question would be a counted one
        web "$T/page" "$(changes_page "${path:+$path/}$file")" || { [ "$code" = 404 ] && return 0; return 2; }
        has_changes "$T/page" || return 0
        author_ever "$file"; case $? in 1) return 0 ;; 2) return 2 ;; esac
    done 7< "$T/just_so"
    return 1
}
# for one that was not found: it may lie in a repository that has been read for another skill since. What the searches by name have said is
# not asked again. 0 to 2: as find_sources, 3: there is nothing new
look_again() {
    copies_of "$skill" > "$T/own_copies"
    while IFS= read -r copy; do
        wanted=$(hashes "$copy/SKILL.md" | paste -sd'|' -) k=$T/asked.$skill/hand.${wanted%%|*}; [ -f "$k" ] || continue
        at_hand > "$T/by.hand"; cmp -s "$T/by.hand" "$k" || { find_sources; return; }
    done < "$T/own_copies"
    return 3
}
why_left() {   # why_left RESULT_OF_find_sources: why one without a proved source cannot be updated; nothing if it was only not found
    if [ -n "$elsewhere" ]; then note "$(foreign), so it cannot be updated."
    elif [ "$1" = 2 ] || [ -n "$limit" ]; then
        note "$(why_not).$([ -n "$limit$cannot" ] || echo " Try again later.")"
        [ "$1" != 2 ] || proved_anyway
    fi
}
# Where a host's silence keeps the program from choosing, those that are proved are shown all the same, with their commands.
proved_anyway() { [ ! -s "$T/proved" ] || capital "$(unknown partly)"; }
# Several skills at once: one way for all who enable more than one. enable_picked goes over $T/picked and does whatever needs nobody. The rest is for whoever
# has called it, to say it or to ask about it: $T/no_source, those without a certain source, each with what is known of it in $T/found.SKILL (put_off).
# Besides: $T/enabled; failed, one of them could not be enabled, or has the version nowhere; stopped, the one with which GitHub's limit has come, with
# stopped_why and stopped_until, when it is over: whoever has called it tells of that one. From then on only those that are enabled already go on, for they
# need no search. wanted: they go into the programs of $T/wanted too
enable_picked() {
    patient=1 nth=0 of=$(wc -l < "$T/picked" | tr -d ' ') stopped= failed= newly= alone=
    for k in unclear no_source enabled alone; do : > "$T/$k"; done; rm -f "$T/something"
    while read -r skill <&4; do nth=$((nth + 1))
        [ -z "$stopped" ] || is_enabled "$skill" || continue
        one_of_many "$skill"; result=$?
        case $result in 0) enable_one_of_many ;; 3) ;; 4) stop ;; *) put_off $result; echo "$skill" >> "$T/unclear" ;; esac
    done 4< "$T/picked"
    # One that was not found may lie in a repository that has been read for another one since.
    while read -r skill <&4; do
        if [ -z "$stopped" ] && [ ! -s "$T/found.$skill/proved" ]; then
            take_up "$skill"; limit=; look_again; result=$?
            case $result in 0) enable_one_of_many; continue ;; 3) ;; *) ! hourly || { stop; continue; }; put_off $result ;; esac
        fi
        echo "$skill" >> "$T/no_source"
    done 4< "$T/unclear"
}
stop() { stopped=$skill stopped_why=$(why_not) stopped_until=$(when_over); }
# one_of_many SKILL: what is written down of it if it is enabled, else its source. 1 and 2: as find_sources, 3: there is nothing to be done with it, which has
# been said, 4: GitHub's limit has come
one_of_many() {
    if [ -z "$want_days" ] && [ ! -s "$T/wanted" ] && is_enabled "$1" && as_it_was "$1"; then tell_it "    "; return 3; fi
    take_up "$1"; limit=
    if is_enabled "$skill"; then load "$ROOT/$skill"; id=; return 0; fi
    [ -n "$(copy_of "$skill" own)" ] || { say "$skill: left out, it is $DEVELOPED."; return 3; }
    busy "$skill: looking for where to update it from, $nth of $of"
    find_sources; result=$?; [ $result = 0 ] || ! hourly || return 4
    [ $result != 0 ] || ! all_apart || { say "$skill: left out, it is $(why_apart $apart)."; return 3; }
    return $result
}
all_apart() {   # do all copies of the skill in hand lie in checkouts of its source, which is in hand too?
    copies_of "$skill" own > "$T/part"; while IFS= read -r d <&8; do lies_apart "$d" "$skill" || return 1; done 8< "$T/part"
}
as_it_was() {   # as_it_was SKILL: one that is enabled, in hand as if it had been enabled anew and nothing had been done. 1: that would do something
    take_up "$1"; load "$ROOT/$1" && cp "$ROOT/$1/state" "$T/state.was" || return 1
    was_enabled=1 days_before=$days new_path=$there until_now= woken= finished= any_moved=; all_unlike > "$T/odd"
    [ -z "$(asleep "$1")" ] && [ ! -f "$T/to_mend" ] && ! over_a_week "${checked:-$day}" || return 1
    ! unfinished || { [ -n "$waiting" ] && [ "$seen" != 0 ]; } || return 1   # else it was broken off
    where_they_lie "$1"; ! grep -q "${TAB}unseen$TAB" "$T/lie"
}
enable_one_of_many() {
    old_one=; ! is_enabled "$skill" || old_one=1
    if [ -z "$alone" ] && [ -s "$T/wanted" ]; then
        busy "$skill: looking at what is there"; into_wanted gaps; case $? in
            1) say "$skill: $(cat "$T/taken")"; no_address ;;
            2)  if [ -z "$stopped" ] && hourly; then stop; else say "$skill: $(why_not). Nothing was changed."; fi
                return ;;
        esac
        [ -z "$old_one" ] || [ -s "$T/gives" ] || [ -n "$want_days" ] || return   # it is everywhere already
    fi
    enable_and_tell report_row || failed=1
    if [ -f "$T/went" ]; then
        echo "$skill" >> "$T/enabled"; [ -z "$alone" ] || echo "$skill" >> "$T/alone"; [ -f "$T/only_days" ] || newly=1; rm -f "$T/only_days"
    fi
}
at_limit() { [ -s "$T/refusal" ] && IFS=: read -r host limit < "$T/refusal" && cannot= && hourly; }   # was it GitHub's limit that has refused it?
# put_off RESULT_OF_find_sources: one of several whose source is not certain: what a person can be asked, or what a command says, into $T/found.SKILL
put_off() {
    [ -n "$command" ] || { offers $1; return; }
    found=$T/found.$skill; mkdir -p "$found"; cp "$T/proved" "$found"
    { why_left $1 | grep . || unknown; } > "$found/why"
}
# What is meant by all of the skills in $T/mine: into $T/picked those that come in question, into $T/left_out the others, which are only meant when somebody
# names them, "link|pinned|name<TAB>why<TAB>the end of the sentence, with what may help<TAB>skill": the name last, for there may be a tab in it
everyone() {
    while IFS= read -r skill <&4; do
        busy "$skill: looking at what is there"
        named "$skill" || { echo "name${TAB}its name has characters that are not allowed$TAB.$TAB$skill" >> "$T/left_out"; continue; }
        copies_of "$skill" own > "$T/own_copies"
        if is_enabled "$skill"; then echo "$skill" >> "$T/picked"
        elif [ ! -s "$T/own_copies" ]; then echo "link${TAB}it is $DEVELOPED$TAB.$TAB$skill" >> "$T/left_out"
        elif pinned "$T/own_copies"; then echo "pinned$TAB$(pin_told)$TAB.${try_later:+ $try_later}$TAB$skill" >> "$T/left_out"
        else echo "$skill" >> "$T/picked"; fi
    done 4< "$T/mine"
}
enable_all() {
    for k in picked left_out wanted; do : > "$T/$k"; done; skills > "$T/mine"
    [ -s "$T/mine" ] || die "no skills were found in the folders of known programs. $ONLY_HOME Nothing was changed."
    everyone
    while IFS=$TAB read -r kind why_out why_end skill; do
        say "$skill: left out, $why_out$why_end$([ "$kind" != pinned ] || echo " To enable its updates all the same: $(how_again enable "$skill")")"
    done < "$T/left_out"
    enable_picked
    while read -r skill <&4; do say "$skill: $(cat "$T/found.$skill/why")"; done 4< "$T/no_source"
    [ -z "$stopped" ] || say "$stopped: $stopped_why. The same command will go on from here."
    while IFS= read -r skill <&4; do is_enabled "$skill" || echo "$skill"; done 4< "$T/mine" > "$T/names"
    [ ! -s "$T/names" ] || say "Not enabled, for the reasons above: $(listed_in "$T/names")."
    # Said once for all of them, without a command that an agent would run.
    where_they_lie; enabled_ones > "$T/names_of_all"; lacking < "$T/names_of_all" > "$T/names"
    [ ! -s "$T/names" ] ||
        say "These have a folder here, but not all of these skills: $(listed_in "$T/names"). Only if one is wanted there too: the command install puts it there, with the address of its page and the names of the programs."
    [ ! -s "$T/names_of_all" ] || say "$FOUND_LATER"
    [ -z "$stopped$failed" ] && [ -s "$T/names_of_all" ]   # as with one
}

status() {
    enabled_ones > "$T/names_of_all"
    [ -s "$T/names_of_all" ] || say "Automatic updates are not enabled for any skill yet. To begin: $(how)"; where_they_lie
    while read -r skill; do
        load "$ROOT/$skill" || {
            [ ! -f "$ROOT/$skill/state" ] || say "$skill: what this program has written down about it is damaged, so nothing is updated. To enable its updates again: $(how enable $skill)"
            continue; }
        all_unlike > "$T/odd"
        say "$(row_of "$skill")" "    updated from $(label)${there:+, folder $(shown "$there")}"
        say "    $(row_tells || echo "$(outcome); ")the wait is $days $(day_or_days); last checked ${checked:-${day:-never}}"
        long_ago "    "
        [ "$host" != github.com ] || [ -z "$changed" ] ||
            say "    $([ -n "$(ok_ones)" ] && echo "the last update" || echo "the new version"): https://github.com/$repo/compare/$changed"
        to_come "    "; left_alone "    "
        while IFS= read -r line; do say "    $line"; done < "$T/odd"
        folders_of "$T/dir" | while IFS= read -r d; do
            [ -L "$d" ] || still_away "$d" > "$T/still"; [ ! -L "$d" ] && [ -s "$T/still" ] || continue
            tail -n 1 "$T/still" | while IFS='	' read -r _ names_then at_now; do moved_away "$d" "$names_then" "$at_now"; done > "$T/part"
            say "    $(cat "$T/part")$(! several "$T/still" || echo " What was moved before that: $(short "$d/$NOTE").")"
        done
    done < "$T/names_of_all"
    say "" "$NAME $VERSION$(own_news)"
}
over_a_week() { [ -n "$1" ] && [ "$(echo "$1" | tr -d -)" -lt "$(date_of $(($(date +%s) - 7 * 86400)) +%Y%m%d)" ]; }   # over_a_week DATE: ago
# long_ago INDENT: the remark on a last check more than a week ago. Of a task that is off the row says it, and unless the
# author has removed the skill, what helps
long_ago() {
    seen_on=${checked:-$day} sleeps=; ! grep -qxF "$skill" "$T/asleep" || sleeps=1
    [ -n "$seen_on" ] && { [ -z "$sleeps" ] || [ -n "$gone" ]; } || return 0
    over_a_week "$seen_on" || return 0
    k=" Perhaps this computer has been off since, or the scheduler does not start its task."
    [ -z "$error$sleeps" ] && ! grep -q '^again ' "$T/wrong" || k=   # the reason stands there already: no answer, or the task
    # enable checks at once and makes the task anew, but refuses where there is no copy that could be the skill
    ! N=$skill awk -F'\t' '$1 == ENVIRON["N"] && $2 != "." && $3 != "other" { found = 1 } END { exit !found }' "$T/lie" ||
        k="$k To check now: $(how enable "$skill")"
    say "$1The last check was more than a week ago.$k"
}
own_news() {   # to stand behind the version: what the daily starts have noted of a new one of the program itself. No host is asked
    # Where the scheduler starts none of the skills there is no next check. And a start that was killed may have put it in place without noting that.
    [ "$(wc -l < "$T/names_of_all")" -gt "$(wc -l < "$T/asleep")" ] && load "$ITSELF" && [ -n "$waiting" ] &&
        [ "$waiting" != "$(blob "$SELF")" ] || return 0
    days=$WAIT; [ -z "$refused" ] || refused="it is broken, or older than this one"
    echo ": $(what_waits). What has changed: https://github.com/$OWNER/$NAME/commits/main/$NAME.sh"
}
# disable_it SKILL [begun]. Whatever moment it is killed at, "leaving" is still there, the state under another name, and whoever has the lock or
# comes next goes on from it (begun): without it nobody would know of the task, nor of what was broken off
disable_it() {
    hold; finished=; all_told "$1"; skill=$1 S=$ROOT/$1
    # A run that is going on stops when it sees this. Another command may be doing the same.
    [ -n "$2" ] || [ ! -f "$S/state" ] || mv -f "$S/state" "$S/leaving" 2>/dev/null || [ ! -f "$S/state" ] ||
        die "automatic updates of $1 stay enabled: cannot write to $S."
    i=0 quiet=; until { lock "$S" && quiet=1; } || [ ! -d "$S" ] || [ $i -ge 15 ] || [ "$2$nobody_knows" = begun1 ]; do sleep 1; i=$((i + 1)); done
    [ -z "$quiet" ] || [ ! -f "$S/leaving" ] || [ ! -f "$S/state" ] || mv -f "$S/state" "$S/leaving"   # it was killed between the two steps of save
    [ -z "$quiet" ] || restore "$S"
    load "$S" leaving; was_known=$?
    [ -z "$quiet" ] || { go_on_all; tell_later; ! was_done "$1" || finished=1; all_told "$1"
        while IFS= read -r line; do say "$1: $line"; done < "$T/stuck"   # else somebody may be putting files there
        while read -r was with d; do ! half_updated || [ -f "$d/SKILL.md" ] || echo "$d"; done < "$T/dir" >> "$T/mixed"
        while IFS= read -r d; do
            if [ -f "$d/SKILL.md" ]; then say "$1: an update was broken off in $(short "$d"), so some of its files may be of another version, or not there. To have all of one version, enable its updates once more, or install it anew."
            else say "$1: what was being done in $(short "$d") was broken off, and its SKILL.md is not there, so no program sees the skill. To have it there, look whether anything of yours is in that folder, delete it, and install the skill anew."; fi
        done < "$T/mixed"
        folders_of "$T/dir" | while IFS= read -r d; do ! is_begun "$d" || if [ ! -f "$d/SKILL.md" ]; then
            echo "$d" >> "$T/mixed"
            say "$1: an update was broken off in $(short "$d"), and its SKILL.md is not there, so no program sees the skill. git status tells there how to bring it back."
            else say "$1: some of the files in $(short "$d") may be of the new version already. To have all of one version, enable the updates once more when nothing is in the way any longer, or see what git status says there."; fi
            done; }
    # Of the program's own skill it stays known what was put where: by that uninstall knows it again, after a disable too
    [ "$1" != "$NAME" ] || [ "$id" != $NUMBER ] || [ $was_known != 0 ] || {
        mkdir -p "$ITSELF" && { sed 's/^/file /' "$T/file"; folders_of "$T/dir" | sed 's/^/dir /'; } > "$ITSELF/own_skill"; } 2>/dev/null
    [ -z "$quiet" ] || { drop_plans; folders_of "$T/dir" | while IFS= read -r d; do [ -e "$d/.git" ] || { clear_stages "$d"; rmdir "$d" 2>/dev/null; }; done; }
    those "$HOLDS yes add" "$T/dir" > "$T/part"
    nowhere="It is in none of its folders any more."
    [ ! -s "$T/dir" ] || grep -qv '^add ' "$T/part" || nowhere="It had not been installed yet."; [ $was_known = 0 ] || nowhere=
    folders_of "$T/part" > "$T/names_there"; while IFS= read -r d; do [ ! -f "$d/SKILL.md" ] || nowhere=; done < "$T/names_there"
    [ -z "$quiet" ] || [ ! -s "$T/mixed" ] || [ -z "$nowhere" ] || nowhere="What is there of it is not whole."
    # Not if another start has finished this meanwhile: somebody may have enabled it anew by now.
    [ -f "$S/state" ] || { [ -z "$quiet" ] && [ ! -f "$S/leaving" ]; } || unschedule "$1"
    # Where another start is still at work that one does the rest.
    [ -z "$quiet" ] || if [ -f "$S/state" ]; then unlock; else clear_up; fi
    release
}
bring_on() (   # bring_on SKILL: before an address is given what was broken off comes to its end. In a process of its own; no host is asked
    S=$ROOT/$1; sed -n 's/^dir //p' "$S/state" 2>/dev/null | any_line -v '^ok ' || exit 0
    i=0; until lock "$S"; do [ $? != 2 ] && [ -d "$S" ] && [ $i -lt 15 ] || exit 0; sleep 1; i=$((i + 1)); done
    skill=$1; load "$S" && { hold; go_on_all; tell_later; (save); release; }
    let_go; load /nowhere
)
# states that are not whole, before anybody reads one. If a start is at work on the skill, it has done it itself
restore_all() {
    for f in "$ROOT"/*/state; do
        ! { [ -f "$f" ] && ! whole_state "$f"; } || (S=${f%/state} skill=${S##*/}; ! lock "$S" || { restore "$S"; let_go; })
    done
}
# what a disable_it that was killed has left
finish_leaving() {
    for f in "$ROOT"/*/leaving; do [ ! -f "$f" ] || { calm; (
        f=${f%/leaving}; disable_it "${f##*/}" begun
        [ -z "$quiet" ] || [ $was_known != 0 ] ||   # else another command is at it right now
            say "Automatic updates of $skill are disabled: that had been broken off before.${nowhere:+ $nowhere}"
        tell_moved | say_all
    ); }; done
}
how_it_stays() { echo "${finished:+What had been broken off was finished first. }${nowhere:-The skill itself stays where it is.}"; }
disable_one() {
    enabled_ones > "$T/names"
    if [ -z "$1" ] || ! grep -qxF "$1" "$T/names"; then
        [ -s "$T/names" ] || die "automatic updates are not enabled for any skill."
        die "${1:+automatic updates of $1 are not enabled. }Say which one: $(how disable "<skill>"). They are enabled for: $(paste -sd' ' "$T/names")"
    fi
    disable_it "$1"; say "Automatic updates of $1 are disabled. $(how_it_stays)"; tell_moved | say_all; still_here
}
still_here() { [ -n "$(enabled_ones)" ] || say "This program itself is still there. To delete it too: $(how uninstall)"; }   # when the last one was disabled
disable_all() {
    enabled_ones > "$T/names"; [ -s "$T/names" ] || [ "$command" != disable ] || say "Nothing was changed: automatic updates are not enabled for any skill."
    while read -r one_of_all; do
        disable_it "$one_of_all"
        say "Automatic updates of $one_of_all are disabled.$([ -z "$nowhere$finished" ] || echo " $(how_it_stays)")"; tell_moved | say_all
    done < "$T/names"
    [ ! -s "$T/names" ] || [ "$command" != disable ] || still_here
}
# The program's own skill for agents goes with it where it is still as this program has put it there, file by file. Where it went from into
# $T/own_gone, where it still is into $T/own_left
take_own_skill() {
    skill=$NAME host= repo=; : > "$T/own_gone"; : > "$T/own_left"; : > "$T/own_unknown"; : > "$T/own_note"
    sed -n 's/^file //p' "$ITSELF/own_skill" 2>/dev/null > "$T/file"; cut -d' ' -f3- "$T/file" | sort > "$T/its_names"
    copies_of "$NAME" own | while IFS= read -r d; do
        if ! grep -qxF "dir $d" "$ITSELF/own_skill" 2>/dev/null; then echo "$d" >> "$T/own_unknown"; continue; fi
        if as_put_there "$d"; then
            note_over "$d"   # else it stays there alone, for it says where files of the person's are
            while IFS= read -r f; do rm -f "${d:?}/${f:?}"; done < "$T/its_names"
            find "$d" -depth -type d -exec rmdir {} \; 2>/dev/null
            [ ! -f "$d/$NOTE" ] || [ -f "$d/SKILL.md" ] || echo "$d/$NOTE" >> "$T/own_note"
        fi
        if there "$d/SKILL.md"; then echo "$d" >> "$T/own_left"; else echo "$d" >> "$T/own_gone"; fi
    done
}
as_put_there() {   # as_put_there FOLDER: has it all the files of $T/file, as they are there, and no other but our note?
    (cd "$1" && find . ! -type d -print) 2>/dev/null | sed 's,^\./,,' | grep -vxF "$NOTE" | sort > "$T/its_own"; cmp -s "$T/its_own" "$T/its_names" || return 1
    k=$(while read -r _ h f; do [ ! -L "$1/$f" ] && same "$1/$f" "$h" || echo 1; done < "$T/file"); [ -z "$k" ]
}
NOT_HERE="the program is not installed, so automatic updates are not enabled for any skill. Nothing was changed."
uninstall() {   # of all that may be there, whatever of it is missing: many people delete the folder first
    was_here=; ! there "$ROOT" || was_here=1
    disable_all; tasks > "$T/tasks"; went_too=; [ ! -s "$T/names" ] && [ ! -s "$T/tasks" ] || went_too=", its tasks in the system's scheduler"
    while IFS= read -r one_of_all; do unschedule "$one_of_all"; done < "$T/tasks"
    ! our_link || { rm -f "${LINK:?}"; went_too="$went_too, the link to it in $(short "${LINK%/*}")"; rmdir "$(dirname "$LINK")" 2>/dev/null; }
    make_unknown; while IFS= read -r file; do went_too="$went_too, its lines in $(short "$file")"; done < "$T/cleared"
    while IFS= read -r file; do
        say "The lines between \"$BEGIN\" and \"$END\" in $(short "$file") were left: they have been changed, or the file cannot be written to. They do no harm; delete them by hand if you like."
    done < "$T/left"
    [ -n "$was_here$went_too" ] || die "$NOT_HERE"
    take_own_skill; stay="The skills stay where they are."
    [ ! -s "$T/own_gone" ] || {
        went_too="$went_too, its skill for agents in $(programs_with < "$T/own_gone" | listed_in -)" stay="The other skills stay where they are."; }
    still_read=" If it is the skill about this program, agents still read there of a program that is gone; delete it by hand then."
    while IFS= read -r d; do
        say "$(short "$d") was left: it is not as this program has put it there.$still_read"
    done < "$T/own_left"
    while IFS= read -r d; do
        say "$(short "$d") was left: nothing tells any more whether this program has put it there.$still_read"
    done < "$T/own_unknown"
    while IFS= read -r d; do say "$(short "$d") was left: it says where your former files are."; done < "$T/own_note"
    rm -rf "${ROOT:?}" 2>/dev/null
    [ ! -e "$ROOT" ] || die "not all of this program could be deleted: $(short "$ROOT") is still there, for nothing may be written in it${went_too:+. Gone are:${went_too#,}}. $stay"
    say "The program is gone${went_too:+, and with it:${went_too#,}}. $stay"
}

# ---- The screen. Only the dialogue and install without programs draw on it: whatever is started by an agent neither asks nor moves ----
ESC=$(printf '\033') TAB=$(printf '\t')
green= plain=; [ -n "$NO_COLOR" ] || [ ! -t 1 ] || { green="$ESC[32m" plain="$ESC[0m"; }
# After a Ctrl+Z others have written below the question, so it stays. A process in ( ) that writes to the screen has to set this anew.
AWAY_AND_BACK='took 0 0; was_away=1'
screen_on() {   # from here on it asks
    asking=yes blank_first= from_menu=; kept=$(stty -g < /dev/tty) DRAWN=$T/drawn; : > "$DRAWN"
    trap "$AWAY_AND_BACK" CONT
}
screen_off() {   # the terminal as it was
    [ -n "$asking" ] && [ -z "$inner" ] || return 0
    calm; [ -z "$waits_for_answer" ] || echo > /dev/tty
    [ -z "$kept" ] || stty "$kept" < /dev/tty
}
busy() {   # busy TEXT: what is being done, on a line in which something moves, until calm. In a process inside another one (inner) it only changes the text
    [ -n "$asking" ] || return 0
    printf '%s\n' "$1" > "$T/busy"
    [ -z "$spin$inner" ] || return 0
    stty -echo < /dev/tty   # what is typed meanwhile would spoil the line
    (
        trap - EXIT HUP TERM; text=$1; width=$(($(wide) - 4)); [ $width -gt 9 ] || width=70
        while kill -0 $$; do for c in - '\' '|' /; do   # until the program has ended, whatever way
            ! IFS= read -r line < "$T/busy" || text=${line:-$text}
            printf "\\r%s %.${width}s$ESC[K" "$c" "$text"; sleep 0.15 || sleep 1
        done; done
    ) > /dev/tty 2>/dev/null &
    spin=$!
}
calm() {   # the moving line goes: before anything else is written
    [ -n "$spin" ] && [ -z "$inner" ] || return 0
    { kill "$spin"; wait "$spin"; } 2>/dev/null; spin=
    printf "\\r$ESC[K" > /dev/tty; stty "$kept" < /dev/tty
}
paint() { echo "$green$1$plain"; }

# The screen is kept to one place: what comes next takes the place of the question that was answered, and results stay (docs/dialogue.md). $DRAWN has
# what was written since the last result, "WIDTH LINES" for each piece. Nothing of anybody else's may ever go, so it is counted rather too low than
# too high: a letter that is not ASCII may take no room, and a line that fills the window to its edge does not always begin a new one.
took() { echo "$1 $2" >> "$DRAWN"; }
wipe() {   # the question on the screen goes, with all that belongs to it. Not if the window has another width by now: the lines are others then
    calm; [ -n "$asking" ] && [ -s "$DRAWN" ] || return 0
    up=$(awk -v wide="$(wide)" '$1 != wide || $1 == 0 { other = 1 } { n += $2 } END { print other ? 0 : n }' "$DRAWN"); : > "$DRAWN"
    case $TERM in ''|dumb) ;; *) [ "$up" = 0 ] || printf "\\r$ESC[${up}A$ESC[J" > /dev/tty ;; esac
}
notice() { note "$@" >> "$T/notices"; }   # helps with the next question, stands above it and goes with it
remark() { note "$@" | show counted; }   # under the question that is on the screen, to a wrong answer

# A question: "question LINES", then a "row" for each answer that has a number, "under LINES" for what stands below them, and "reply".
# back: the words for -1; wants: one number, many, or days, a number from 0 to 30; address: may it be an address? help: the function
# that explains this question.
question() {
    { [ ! -s "$T/notices" ] || { echo; cat "$T/notices"; }; note "" "$@"; } > "$T/lead"
    for q in notices rows under; do : > "$T/$q"; done; back=Back wants=one address= help= helped=
}
row() { printf '%s\t%s\n' "$1" "$2" >> "$T/rows"; }   # row NAME [REMARK]
under() { note "$@" > "$T/under"; }
ask() { wipe; {   # shows the question, in the place of the last one. helped: what was explained is seen with it
    [ -z "$helped" ] || note "" "$helped"
    cat "$T/lead"
    [ -z "$back" ] || note "  -1) $back (or Esc)"
    awk -F'\t' '
        NR == FNR { if ($2 != "" && length($1) > w) w = length($1); next }
        { printf "%4d) %s\n", FNR, ($2 == "" ? $1 : sprintf("%-" w "s   %s", $1, $2)) }' "$T/rows" "$T/rows"
    cat "$T/under"
} | show counted; }
read_line() {   # sets line. 1: Esc, or there is nobody any more
    # What was typed while the program was busy was not meant for this question. Esc is made a second end of the line; the rest of the
    # editing is the terminal's own.
    stty -icanon min 0 time 0 < /dev/tty; dd bs=4096 count=1 < /dev/tty > /dev/null 2>&1; stty icanon eol "$ESC" < /dev/tty
    printf '> '; waits_for_answer=1 line= gone_back= was_away=
    while :; do
        got=$(dd bs=4096 count=1 2>/dev/null < /dev/tty; echo "x$?"); how_read=${got##*x} got=${got%x*}
        case $got in
            *"
") line=$line${got%?}; break ;;
            *"$ESC")   # the key itself, or an arrow and the like, which begin with the same character?
                stty -icanon min 0 time 1 < /dev/tty; rest=$(dd bs=64 count=1 2>/dev/null < /dev/tty; echo x); stty icanon eol "$ESC" < /dev/tty
                if [ "$rest" = x ]; then gone_back=1 line=$line${got%?}; printf '\b\b  \b\b\n'; break; fi   # the terminal has shown it as ^[
                line=$line${got%?}; printf "\\r$ESC[K> %s" "$line" ;;
            *)
                [ "$how_read" = 0 ] || [ -z "$was_away" ] || {   # on macOS a Ctrl+Z breaks the reading off: that is no answer
                    stty icanon eol "$ESC" < /dev/tty; printf '> '; line= was_away=; continue
                }
                gone_back=1; echo; break ;;
        esac
    done
    waits_for_answer=; stty "$kept" < /dev/tty
    typed_at=$(wide) letters=$(printf '> %s' "$line" | tr -d '\200-\377')
    took "$typed_at" $((1 + (${#letters} - 1) / (typed_at ? typed_at : 1)))
    [ -z "$gone_back" ]
}
# asks until there is an answer. Sets chosen, the numbers, or given, an address. 1: back
reply() {
    ask
    while :; do
        read_line || return 1
        chosen= given=; line=$(printf %s "$line" | tr '\t' ' ' | sed 's/^ *//; s/ *$//')
        case $line in
            '') continue ;;
            -1) return 1 ;;
            '?') [ -z "$help" ] || help_out; ask; continue ;;
            *://*|[Gg][Ii][Tt][Hh][Uu][Bb].com/*|[Gg][Ii][Tt][Ll][Aa][Bb].com/*|[Cc]odeberg.org/*|www.*|git@*)   # before the numbers: there may be some in it
                if [ -n "$address" ]; then given=$(printf %s "$line" | tr -d ' ' | sed 's,^git@\([^:]*\):,https://\1/,; s,^ssh://,https://,'); return 0; fi
                remark "An address is not asked for here. $(expected)"; continue ;;
        esac
        low=1 high=$(wc -l < "$T/rows"); [ "$wants" != days ] || low=0 high=30
        chosen=$(printf '%s\n' "$line" | grep -oE '[0-9]+' | sed 's/^0*\(.\)/\1/' | awk '!was[$0]++')
        wrong=$(printf '%s\n' "$chosen" |
            awk -v low="$low" -v high="$((high))" 'NF && (length($0) > 6 || $0 + 0 < low || $0 + 0 > high)' | listed_in -)
        if [ -z "$chosen" ]; then remark "$(expected)"
        elif [ "$wants" = days ] && [ -n "$wrong" ]; then remark "$(expected)"
        elif [ -n "$wrong" ]; then remark "There is no $wrong in the list, so nothing was chosen. $(expected)"
        elif [ "$wants" != many ] && [ "$(echo "$chosen" | wc -l)" -gt 1 ]; then remark "Only one number is needed here. $(expected)"
        else return 0; fi
    done
}
expected() {
    case $wants in days) echo "Type a number from 0 to 30." ;; many) echo "Type the numbers from the list." ;; *)
        if [ ! -s "$T/rows" ]; then echo "Paste an address that begins with https://."
        else echo "Type a number from the list${address:+ or paste an address that begins with https://}."; fi ;; esac
}
help_out() {   # what helps with this question, then what helps with all of them. It stands above the question from then on, and above the one inside it
    helped=$($help); [ ! -f "$ROOT/$NAME/state" ] || { helped=$(note "$helped" "$AGENT_TOO"); return 0; }
    for q in lead rows under; do cp "$T/$q" "$T/$q.kept"; done
    kept_back=$back kept_wants=$wants kept_address=$address kept_help=$help kept_helped=$helped
    notice "$helped"
    question "It is easier to leave this to an agent: install this program for it as a skill and say \"enable automatic updates of ${skill:-$(head -n 1 "$T/mine")} with $NAME\". It will do everything for you."
    row "Install the program as a skill for agents"; back="Back to the question"
    ! reply || give_skill
    for q in lead rows under; do cp "$T/$q.kept" "$T/$q"; done
    back=$kept_back wants=$kept_wants address=$kept_address help=$kept_help helped=$kept_helped
}
AGENT_TOO="Or leave it to your agent: it has the skill for this already. Say \"enable automatic updates of my skills with $NAME\"."

# ---- The dialogue ----
IF_NOT_KNOWN="If you do not know it, type ?"
help_start() {
    note "These are the skills that lie in the folders of your agent programs. Beside each stand the programs that have it. Type the numbers of those whose automatic updates you want to enable, change or disable: for example 1 3." \
    "Nothing changes on this computer until you have answered the questions that follow."; }
help_action() {
    note "With automatic updates the program looks once a day, in the background, whether the author has published a new version, and installs it when it has stood for some days, in every program that has the skill. When they are disabled, the skill stays as it is now."
}
help_source() {
    note "Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search"
}
help_days() {
    note "With 0 days a new version is installed at the next daily check. The more days, the surer it is that its mistakes have been corrected, and the longer you go without what is new in it. You can change the number at any time."
}
help_where() {
    note "Many programs read skills from one folder that they share: in the list it is $UNIVERSAL. The others do not read it and need a copy in their own folder. Choose the programs in which you want to use the skill: it is installed there and updated from then on. Automatic updates belong to the skill, not to a program: they are enabled wherever it is installed. What will be replaced is not deleted but moved away, and you are told where to."
}
help_agent() { note "An agent that has this skill knows the commands of this program. It uses them only when you ask for automatic updates of skills."; }

day_or_days() { [ "$days" = 1 ] && echo day || echo days; }
# GitHub's limit of an hour: nothing can be enabled without it either. That of its search is over in a minute
hourly() { [ "$host" = github.com ] && [ -n "$limit" ] && ! { [ "$limit" != 0 ] && [ "$limit" -lt $(($(date +%s) + 90)) ]; }; }
when_over() { if [ "$limit" = 0 ]; then echo "in an hour"; else echo "after $(date_of "$limit" +%H:%M)"; fi; }
# What is held is brought to its end after a Ctrl+C too: it runs in a process of its own, the dialogue notes the key, says how it went and leaves.
note_break() { broken=; trap 'broken=1' HUP INT TERM; }
heed_break() { trap 'exit 1' HUP INT TERM; [ -z "$broken" ] || { calm; exit 1; }; }
# enable_and_tell REPORT: enables the skill in hand, in a process of its own, and says how it went. 1: it was refused
enable_and_tell() {
    : > "$T/refusal"; rm -f "$T/went"; busy "$skill: enabling automatic updates"; note_break
    said=$( { inner=1; enable_it; : > "$T/went"; "$1"; } 2>&1 ); result=$?
    [ -f "$T/went" ] || [ -z "$broken" ] || heed_break
    if [ ! -f "$T/went" ]; then
        if [ "$1" = report_row ] && [ -z "$stopped" ] && at_limit; then stop; said=; else said="$skill: $(printf '%s\n' "$said" | sed "s/^$NAME: //")"; fi
    fi
    [ "$1" != report_one ] || blank_first=1   # one of many stands under another
    [ -z "$said" ] || say "$said"; heed_break; return $result
}
report_one() { tell_it ""; went_there; }   # what is said of one skill. 1: as went_there
report_row() {   # of one of many. 1: no folder has the version
    tell_it "    "; [ -z "$was_enabled" ] || [ -s "$T/gives" ] || [ -n "$woken" ] || : > "$T/only_days"
    landed
}
closing() {   # of many, those in $T/enabled. newly: with some of them more has been done than to change the days
    if [ ! -f "$T/something" ]; then echo "Nothing was changed: $(listed_in "$T/enabled")."
    elif [ -n "$newly" ]; then echo "Done. Automatic updates are enabled: $(rows_of updated < "$T/enabled" | listed_in -)."
    else echo "Done. New versions now wait $days $(day_or_days): $(listed_in "$T/enabled")."; fi
}
give_skill() (   # the program's own skill for agents. In a process and a folder of its own: it may be asked for in the middle of another question
    T=$T/apart; mkdir -p "$T"; : > "$T/did"; spin= want_days=
    busy "Installing the skill for agents"; trap 'calm; exit 1' HUP INT TERM; trap "$AWAY_AND_BACK" CONT
    take_up "$NAME"; understand "https://github.com/$OWNER/$NAME"; path=skills/$NAME
    places | cut -f1 > "$T/meant"; targets; survey
    enable_and_tell report_one
)
# offers RESULT_OF_find_sources: keeps what is to be shown in $found: the sources in offer, their rows in rows, and what is
# to be said before them in lead
offers() {
    found=$T/found.$skill first=; mkdir -p "$found"; : > "$T/offer"; : > "$T/lead"
    case $1 in 0) first="$host $repo" ;; *) [ -z "$limit" ] && [ "$1" != 2 ] || note "$(why_not)." >> "$T/lead" ;; esac
    why_left "$1" > "$found/why"   # before another source is taken in hand
    if [ -n "$elsewhere" ]; then capital "$(foreign)." >> "$T/lead"; : > "$T/proved"; : > "$T/similar"; : > "$T/unseen"; fi
    [ -z "$gone_from" ] || note "$(had_it_once)" >> "$T/lead"
    [ -z "$other_one" ] || note "$(not_then)" >> "$T/lead"
    [ -z "$no_text" ] || note "$(capital "$(without_text)")." >> "$T/lead"
    if [ -s "$T/proved" ]; then cp "$T/proved" "$T/offer"
        [ -z "$conflict" ] || note "These are different skills under one name, and only one of them can be updated." >> "$T/lead"
        [ -n "$first$conflict" ] || ! several "$T/offer" ||
            note "All of these have published this very version, but it is not certain which of them is the author.${doubt:+ $doubt}" >> "$T/lead"
        [ -n "$first$conflict" ] || several "$T/offer" ||
            note "This one has published this very version, but it is not certain that it is the author.${doubt:+ $doubt}" >> "$T/lead"
    elif [ -s "$T/similar" ]; then cp "$T/similar" "$T/offer"
        note "$ONLY_SIMILAR" >> "$T/lead"
    fi
    [ -n "$first" ] || not_seen >> "$T/lead"
    [ -n "$conflict" ] || {   # else they stand in the order of the programs
        R=$first awk '{ print ((tolower($7 " " $8) == tolower(ENVIRON["R"])) ? 0 : 1), $0 }' "$T/offer" | sort -k1,1n -k3,3nr | cut -d' ' -f2- > "$T/part"
        mv "$T/part" "$T/offer"
    }
    while read -r row <&3; do
        take "$row"; l=$(speaks_for); [ "$first" != "$host $repo" ] || l="$l: $reason"
        printf '%s\t%s\n' "$(label)" "$l"
    done 3< "$T/offer" > "$found/rows"
    cp "$T/offer" "$T/lead" "$T/proved" "$found"
    [ -s "$found/why" ] || [ -s "$T/proved" ] || {
        k=$(not_seen | paste -sd' ' -)
        if [ -n "$gone_from" ]; then note "$(had_it_once) Your copy stays as it is.${k:+ $k}"
        elif [ -n "$k" ]; then note "not found where it is from. $k To enable its updates, choose it by its number."; fi
    } > "$found/why"
    echo "$as_written" > "$found/written"
}
# big 102078 install: ", 102,078 installs"
big() {
    [ "$1" = 0 ] || echo "$1 $2" |
        awk '{ if ($1 != 1) $2 = $2 "s"; for (s = ""; $1 >= 1000; $1 = int($1 / 1000)) s = sprintf(",%03d", $1 % 1000) s; print ", " $1 s " " $2 }'
}
# set_source [skip]: finds out, with the person, where the skill is updated from; skip: it is one of several. 1: back, 3: this one is passed
# over, 4: it cannot be done, it has been said why
set_source() {
    found=$T/found.$skill asked_source= takes=
    if [ ! -d "$found" ]; then
        busy "$skill: looking for where to update it from"
        find_sources $([ -f "$found.not" ] || echo asked); result=$?
        case $result in 0) takes=$written ;; 5) takes=1 asked_source=1 ;; *) ! hourly || { say "$(why_not)." "Nothing was changed."; return 4; } ;; esac
        [ -n "$takes" ] || offers $result
    elif [ ! -f "$found.not" ] && grep -q . "$found/written"; then take "$(cat "$found/written")"; takes=1 asked_source=1; fi
    if [ -n "$takes" ]; then   # it is written down. If the copy is not like it, whoever comes back is asked for another one
        [ -z "$asked_source" ] || : > "$found.not"
        notice "$(paint "$skill will be updated from $(label)")"; no_address; return 0
    fi
    asked_source=1
    while :; do
        if [ -s "$found/rows" ]; then question "$(cat "$found/lead"; note "Where to update $skill from?")"
        else question "$(cat "$found/lead"; note "Where to update $skill from? It was not found.")"; fi
        cat "$found/rows" > "$T/rows"; address=1 help=help_source
        [ -z "$1" ] || { row "Skip this skill"; back="Back to the list of skills"; }
        if [ ! -s "$T/rows" ]; then under "Paste the address of the skill's page. $IF_NOT_KNOWN"
        elif [ -s "$found/rows" ]; then under "Or paste the address of the skill's page."
        else under "Or paste the address of the skill's page. $IF_NOT_KNOWN"; fi
        reply || return 1
        if [ -n "$given" ]; then
            if ! wrong=$(understand "$given"); then notice "$(capital "$wrong"). $IF_NOT_KNOWN"; continue; fi
            busy "Checking the address"; understand "$given"
            if ! find_given; then
                case $kind in
                    later) more="Paste it again in a while." ;;
                    look) more="Check the address and paste it again. $IF_NOT_KNOWN" ;;
                    folder) more=$IF_NOT_KNOWN ;;
                    *) more="Paste another address. $IF_NOT_KNOWN" ;;
                esac
                notice "$(capital "$wrong"). $more"; continue
            fi
            notice "It fits: $(source_in_full)"
        elif [ "$chosen" -gt "$(wc -l < "$found/rows")" ]; then return 3
        else take "$(sed -n "${chosen}p" "$found/offer")"; fi
        no_address; return 0
    done
}
ask_days() {   # ask_days [LINES to be said before]: sets want_days. 1: back
    question "$@" "New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days."
    wants=days help=help_days; under "We recommend $WAIT days. How many days to wait? From 0 to 30"
    reply || return 1
    want_days=$chosen
}
good_days() { case $1 in [0-9]|[12][0-9]|30) ;; *) return 1 ;; esac; }
is_enabled() { whole_state "$ROOT/$1/state"; }
disable_many() {   # disable_many FILE: the skills named in it, those that are enabled
    : > "$T/gone"; : > "$T/never"; : > "$T/first"; note_break
    while [ -z "$broken" ] && read -r skill <&4; do
        ! is_enabled "$skill" || {
            busy "$skill: disabling automatic updates"
            (disable_it "$skill"; [ -z "$nowhere" ] || echo "$skill: $nowhere" >> "$T/never"; [ -z "$finished" ] || echo "$skill" >> "$T/first")
            is_enabled "$skill" || echo "$skill" >> "$T/gone"
        }
    done 4< "$1"
    if [ "$(grep -c . "$T/gone")" = 1 ]; then stay="The skill itself stays in its place."; else stay="The skills themselves stay in their places."; fi
    [ ! -s "$T/never" ] || if [ "$(grep -c . "$T/gone")" = 1 ]; then stay=$(cut -d' ' -f2- "$T/never"); else stay="$stay $(paste -sd' ' "$T/never")"; fi
    [ ! -s "$T/gone" ] || say "Done. Automatic updates are disabled: $(listed_in "$T/gone"). $stay$([ ! -s "$T/first" ] || echo " What had been broken off was finished first: $(listed_in "$T/first").")"
    [ ! -s "$T/told_then" ] || { cut -f2- "$T/told_then" | say_all; : > "$T/told_then"; }
    [ ! -s "$T/gone" ] || still_here
    heed_break
}
one() {   # one skill, which is not enabled. 1: back
    if [ -z "$(copy_of "$skill" own)" ]; then say "$skill is a link to where somebody develops it, so it is left alone."; return 1; fi
    while :; do
        set_source || return 1
        ! all_apart || { say "$skill is $(why_apart $apart), so it is left alone."; return 1; }
        ! where_and_days || break
        [ -n "$asked_source" ] || return 1   # there was no question before
    done
    enable_and_tell report_one; return 0
}
where_and_days() {   # where_and_days [LINES to be said before]: both questions. 1: back
    while :; do
        ask_where "$@"; case $? in
            1) return 1 ;;
            3) ask_days "$@"; return ;;
            *) ! ask_days || return 0 ;;
        esac
    done
}
act() { row "$2"; echo "$1" >> "$T/acts"; }   # act WORD NAME: a row of a menu; which one was chosen says acted
acted() { sed -n "${chosen}p" "$T/acts"; }
one_enabled() {   # one that is enabled. 1: back
    while :; do
        take_up "$skill"; load "$ROOT/$skill"; where_they_lie "$skill"
        all_unlike > "$T/odd"; besides_that=$(inner=1; cat "$T/odd"; to_come ""; left_alone "" held)
        question "$(row_of "$skill")" "It is updated from $(label).$(standing_too) New versions wait $days $(day_or_days)." ${besides_that:+"$besides_that"}
        : > "$T/acts"
        [ ! -s "$T/asleep" ] || act wake "Enable automatic updates again"
        # no host is asked for this menu: only the question itself knows for certain that there is something to choose
        [ -z "$(echo "$skill" | lacking)" ] && ! grep -q -e "${TAB}other$TAB" -e "${TAB}unseen$TAB" "$T/lie" || act go "Install into other programs"
        act days "Change how long they wait"; act off "Disable automatic updates"; help=help_action
        reply || return 1
        case $(acted) in
            go) where_else; [ $? != 3 ] || notice "$NOWHERE" "$(cat "$T/lines")"
                [ -s "$T/wanted" ] || continue ;;
            days) ask_days || continue ;;
            off) echo "$skill" > "$T/on"; disable_many "$T/on"; return 0 ;;
        esac
        enable_and_tell report_one; return 0
    done
}
many_closing() {   # what is said at the end
    if several "$T/not_found"; then
        say "It was not found where these come from, so they were left out: $(listed_in "$T/not_found"). To enable the updates of one, choose it by its number."
    elif [ -s "$T/not_found" ]; then
        say "It was not found where this one comes from, so it was left out: $(cat "$T/not_found"). To enable its updates, choose it by its number."
    fi
    where_they_lie
    if [ -n "$stopped" ]; then
        say "$stopped_why." "$([ ! -s "$T/enabled" ] || echo "Automatic updates are enabled: $(rows_of updated < "$T/enabled" | listed_in -). ")Choose the rest again $stopped_until: the program will go on from the same place."
    elif [ -s "$T/enabled" ]; then days=$want_days; say "$(closing)"; else say "Nothing was changed."; fi
    [ ! -s "$T/undecided" ] || say "Not enabled, because no source was chosen: $(listed_in "$T/undecided")."
    # Where the sources were not known yet nobody could be asked whether something is to be replaced.
    awk -F'\t' '
        FILENAME == ARGV[1] { chosen[$0]; next } FILENAME == ARGV[2] { alone[$0]; next } FILENAME == ARGV[3] { enabled[$0]; next }
        !($1 in enabled) || $1 in alone || !($2 in chosen) || $3 != "other" || was[$1, $2]++ { next }
        { if (!($1 in at)) name[++n] = $1; at[$1] = at[$1] (at[$1] ? ", " : "") $2 }
        END { for (i = 1; i <= n; i++) print name[i] " (" at[name[i]] ")" }' "$T/wanted" "$T/alone" "$T/enabled" "$T/lie" > "$T/names"
    [ ! -s "$T/names" ] ||
        say "Not installed where another one of the name lies already: $(listed_in "$T/names"). To replace it there, choose that skill alone."
}
# enable_many: enables the skills of $T/picked, by itself as far as it can, and puts them into the programs of $T/wanted too. all_meant: nobody has named
# them one by one, so only those are asked about whose source is proved but not certain
enable_many() {
    for k in to_ask not_found undecided; do : > "$T/$k"; done
    enable_picked
    while read -r skill <&4; do
        if [ -z "$all_meant" ] || [ -s "$T/found.$skill/proved" ]; then echo "$skill" >> "$T/to_ask"
        elif [ -s "$T/found.$skill/why" ]; then say "$skill: $(cat "$T/found.$skill/why")"
        else echo "$skill" >> "$T/not_found"; fi
    done 4< "$T/no_source"
    while [ -z "$stopped" ] && read -r skill <&5; do
        take_up "$skill"
        source_of_one
        case $? in
            0) enable_one_of_many ;;
            3) echo "$skill" >> "$T/undecided" ;;
            4) [ -z "$limit" ] || ! hourly || stop ;;
            *) { echo "$skill"; cat <&5; } >> "$T/undecided"; break ;;
        esac
    done 5< "$T/to_ask"
    many_closing
}
# one of several, whose source a person is asked for; returns as set_source. If no copy is from there, it can only go where that person lets it replace
# something: alone, its own question about programs has been answered
source_of_one() {
    while :; do
        alone=; set_source skip || return
        busy "$skill: comparing your copy with what is published"
        judge; case $? in 0) no_address; return 0 ;; 2) say "$skill: $(why_not). Its automatic updates were not enabled."; return 4 ;; esac
        cp "$T/wanted" "$T/wanted.all"; ask_where; result=$?; mv "$T/wanted.all" "$T/wanted"
        [ $result = 1 ] || { alone=1; return 0; }
    done
}
name_left() {   # sets left_out, what is to be said of those that were not chosen by their number either
    left_out=$(awk -F'\t' '
        FILENAME == ARGV[1] { chosen[$0]; next } $4 in chosen { next }
        $1 == "link" { links = links (n++ ? ", " : "") $4 } $1 == "pinned" { pins = pins (pins == "" ? "" : ", ") $4 " (" $2 ")" }
        END {
            if (n) printf "Left out: %s, %s.%s", links, (n > 1 ? "links to where somebody develops them" : "a link to where somebody develops it"), (pins == "" ? "" : " ")
            if (pins != "") printf "Left out: %s. To enable the updates of a pinned one all the same, choose it by its number among all skills.", pins
        }' "$T/picked" "$T/left_out")
}
several_picked() {   # what to do with the skills of $T/picked, which are more than one. 1: back
    skill=; : > "$T/on"; while read -r n; do ! is_enabled "$n" || echo "$n" >> "$T/on"; done < "$T/picked"
    if [ ! -s "$T/on" ]; then   # nothing to choose: as with a single one
        where_and_days "Enabling automatic updates: $(listed_in "$T/picked")." ${left_out:+"$left_out"} || return 1
        enable_many; return 0
    fi
    while :; do
        skill= want_days=; : > "$T/wanted"
        question "Chosen skills: $(listed_in "$T/picked"). What to do with them?" ${left_out:+"$left_out"}
        : > "$T/acts"
        if cmp -s "$T/on" "$T/picked" && ! grep -qxF -f "$T/on" "$T/asleep"; then
            ! to_choose_from || act go "Install into other programs"
            act days "Change how long new versions wait"
        else act on "Enable automatic updates"; fi
        act off "Disable automatic updates"
        help=help_action; reply || return 1
        case $(acted) in
            go) where_else && [ -s "$T/wanted" ] || continue ;;
            days) ask_days || continue ;;
            on) where_and_days || continue ;;
            off) disable_many "$T/on"; return 0 ;;
        esac
        enable_many; return 0
    done
}
offer_skill() {   # once, when the first skill has been enabled
    question "Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?"
    row Yes; row No; back= help=help_agent
    ! reply || [ "$chosen" != 1 ] || give_skill
}
talk() {
    first_time=1 all_shown=; [ -z "$(enabled_ones)" ] || first_time=
    while :; do
        blank_first=1; busy "Looking for installed skills"; skill= left_out= want_days= patient= all_meant=
        rm -rf "${T:?}"/found.* "${T:?}"/asked.* "${T:?}"/way.* "${T:?}"/unheard.*; for k in picked left_out wanted; do : > "$T/$k"; done
        where_they_lie; awk -F'\t' '$2 != "." && $3 != "comes" { print $1 }' "$T/lie" | sort -fu > "$T/mine"; count=$(wc -l < "$T/mine" | tr -d ' ')
        [ "$count" -gt 0 ] || { say "No skills were found in the folders of known programs. $ONLY_HOME Install a skill first, then start this again."; return 0; }
        if [ "$count" -gt 20 ] && [ -z "$all_shown" ]; then
            enabled_ones > "$T/on"
            question "Installed skills: $count, with automatic updates enabled: $(grep -c "$TAB[.]${TAB}enabled$TAB" "$T/lie")."
            row "Show all skills, to choose among them"; row "Enable automatic updates for all skills"
            [ ! -s "$T/on" ] || row "Disable automatic updates for all skills"
            back=Exit help=help_start; reply || return 0
            case $chosen in
                1) all_shown=1; continue ;;
                2)  all_meant=1; everyone; name_left; [ -s "$T/picked" ] || { say "$left_out"; continue; }
                    where_and_days ${left_out:+"$left_out"} || continue
                    enable_many ;;
                3)  question "Disable automatic updates for all skills? Enabled now: $(listed_in "$T/on")."
                    row "Disable them"; help=help_action; reply || continue
                    disable_many "$T/on" ;;
            esac
        else
            question "Installed skills found:"; rows_of short < "$T/mine" > "$T/rows"; row "Choose all"; wants=many help=help_start back=Exit
            [ -z "$all_shown" ] || back=Back
            under "Choose skills. If you need several, type the number of each."
            reply || { [ -n "$all_shown" ] || return 0; all_shown=; continue; }
            if echo "$chosen" | any_line -x "$((count + 1))"; then all_meant=1; everyone; fi
            for n in $chosen; do sed -n "${n}p" "$T/mine" >> "$T/picked"; done   # a clone that is chosen by its number is meant
            sort -fu "$T/picked" > "$T/part"; mv "$T/part" "$T/picked"; name_left
            [ -s "$T/picked" ] || { say "$left_out"; continue; }
            if several "$T/picked" || { [ -n "$all_meant" ] && ! is_enabled "$(cat "$T/picked")"; }; then several_picked
            else
                read -r skill < "$T/picked"; [ -z "$left_out" ] || notice "$left_out"; left_out=
                if is_enabled "$skill"; then one_enabled; else take_up "$skill"; one; fi
            fi || continue
        fi
        new_name
        [ -n "$first_time" ] && [ -n "$(enabled_ones)" ] || continue
        first_time=; is_enabled "$NAME" || { skill=; offer_skill; }
    done
}

# ---- The start ----
usage() {   # in columns, as wide as it is
    note "$NAME $VERSION keeps the skills of AI agents up to date, in the background." "" \
        "  $NAME                                asks what to do: for people, in a terminal" \
        "  $NAME enable <skill>                 enables updates of an installed skill, in all programs that have it" \
        "  $NAME enable --all                   the same for every installed skill" \
        "  $NAME install <address> <programs>   installs a skill into these programs and enables its updates" \
        "  $NAME install <address> --for-all    the same, into every program that has a folder here" \
        "  $NAME status                         what is updated, in which programs, from where, what waits or failed" \
        "  $NAME disable <skill>                disables updates of a skill; the skill stays" \
        "  $NAME disable --all                  the same for all skills; this program stays" \
        "  $NAME uninstall                      disables all updates and deletes this program" \
        "" \
        "  <skill>                                        the name of its folder; with enable its address will do too" \
        "  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg" \
        "  <programs>                                     their names, for example Universal Antigravity LM Studio;" \
        "                                                 Universal is the folder that most programs read. Without any," \
        "                                                 install asks, or lists those that have a folder here" \
        "  --safe-days N                                  with install and enable: how many days a new version waits," \
        "                                                 from 0 to 30; without it $WAIT"
}
misused() { usage >&2; exit 2; }
# --all is all skills, in every command: after install that is the one skill at the address. Into all programs is --for-all, which goes with install only
parse() {
    typed=$* command=$1 target= want_days= programs_given= to_all= for_all= asking=; [ $# -eq 0 ] || shift
    while [ $# -gt 0 ]; do
        case $1 in
            --safe-days) good_days "${2-}" || unchanged "--safe-days takes a number from 0 to 30"; want_days=$2; shift ;;
            --all) to_all=1 ;;
            --for-all) for_all=1 ;;
            -*) misused ;;
            *) if [ -z "$target" ]; then target=$1; elif [ "$command" = install ]; then programs_given="$programs_given $1"; else misused; fi ;;
        esac
        shift
    done
    case $command:$target:$want_days:$to_all in
        enable:?*:*:|enable::*:1|install:?*:*:*|run:?*::|disable:*::|disable:::1|:::|status:::|uninstall:::) ;;
        *) misused ;;
    esac
    [ -z "$for_all" ] || [ "$command" = install ] || misused
}
mark() { [ ! -d "$ITSELF/fresh" ] || : > "$ITSELF/fresh/$$"; }
bring_itself() {   # the program goes into its folder, if there is none there, an older one or a damaged one
    ! sound "$SELF" $VERSION || { mark; return 0; }
    from=$0
    if ! sound "$from" $VERSION; then   # it came through a pipe: there is no file to copy
        from=$T/program; web "$from" "raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.sh" && sound "$from" ||
            die "the program could not be downloaded once more. Nothing was installed."
    fi
    [ -e "$SELF" ] || { mkdir -p "$ITSELF/fresh" && chmod go= "$ROOT"; }
    mark
    settle_in "$from" || die "cannot write to $ROOT. Nothing was installed."
    rm -f "${ITSELF:?}/state"   # what waited for the former one may be this very one, or older: the next check begins anew
}

[ "$*" != help ] || { usage; exit 0; }
for word in "$@"; do case $word in --help|-h) usage; exit 0 ;; esac; done
parse "$@"
[ -n "$HOME" ] && [ -d "$HOME" ] || die "there is no home folder."
[ "$command" != run ] || ! grep -qx "day $(date +%Y-%m-%d)" "$ROOT/$target/state" 2>/dev/null || exit 0
T=${TMPDIR:-/tmp}; T=$(mktemp -d "${T%/}/$NAME.XXXXXX" 2>/dev/null || mktemp -d) || die "there is no place for temporary files."
TOP=$T   # for what holds for the whole start, where a part of it has a $T of its own
trap leave EXIT; trap 'exit 1' HUP INT TERM
: > "$T/into"; : > "$T/did"
starts=; case $command in enable|install|'') starts=1 ;; uninstall) ;; *) [ -f "$SELF" ] || die "$NOT_HERE" ;; esac
case $command:$programs_given$for_all in
    :|install:)
        if terminal; then
            screen_on
        elif [ -z "$command" ]; then
            die "it asks questions only in a terminal. Without one say in the command what to do. For an installed skill: $(how enable "<skill>"). For a new one: $(how install "<address>" --for-all)"
        fi
        ;;
esac
[ -n "$command" ] || [ ! "$0" -ef "$SELF" ] || say "$NAME $VERSION"
busy "Getting ready"
if [ -n "$starts" ]; then able; mark; [ ! "$0" -ef "$SELF" ] || note_moved; fi
# To take it all off needs no copy in its place: that one may be gone, damaged, or too old to know all that there can be.
if [ ! "$0" -ef "$SELF" ] && { [ "$command" != uninstall ] || sound "$SELF" $VERSION; }; then
    [ -z "$starts" ] && sound "$SELF" || bring_itself
    calm; rm -rf "${T:?}"; exec sh "$SELF" "$@"
fi
[ "$command" = run ] || { restore_all; finish_leaving; note_proxy; }
case $command in
    '') talk; wipe ;;   # the last list goes, and the results are the last thing on the screen
    enable) if [ -z "$to_all" ]; then enable_one "$target"; else enable_all; fi; ending $? ;;
    install) install; ending $? ;;
    status) status ;;
    disable) if [ -z "$to_all" ]; then disable_one "$target"; else disable_all; fi ;;
    uninstall) uninstall ;;
    run) run "$target" ;;
esac
exit; }
