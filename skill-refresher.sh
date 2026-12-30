#!/bin/sh
# skill-refresher: keeps the skills of AI agents up to date in the folders of all their programs, in the background.
# macOS and Linux. Windows has its twin, skill-refresher.ps1: change both together. How it works: ARCHITECTURE.md.
VERSION=0.6.0
{ # Read whole before anything runs: half a download does nothing, and the file may be replaced while it runs.
NAME=skill-refresher
OWNER=Elexort NUMBER=1513520631   # the repository the program renews itself from; the number outlives a renaming
WEB=https://
TASK=1                            # the form of the scheduler's task; another number has every task made anew
WAIT=2                            # days, if nobody says otherwise
TELLING=20                        # bytes. A shorter file, an empty one or a flag, is the same in every version: that it fits does not tell which one a copy is
SECOND_TRY=2                      # seconds until a question that got no answer is asked once more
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
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
STAMPS=${XDG_DATA_HOME:-$HOME/.local/share}/systemd/timers
OS=$(uname)
MONTH=2592000
if command -v sha1sum >/dev/null; then SHA1=sha1sum; elif command -v openssl >/dev/null; then SHA1='openssl sha1 -r'; else SHA1=shasum; fi
if curl -Z --version >/dev/null 2>&1; then TOGETHER='-Z --parallel-max'; else TOGETHER=; fi   # not before 7.66
# The curl of macOS hangs over HTTP/2 when it asks for many files at once: on some machines every time.
case $(curl --version) in 'curl 8.6.'*|'curl 8.7.'*) TOGETHER="--http1.1 $TOGETHER" ;; esac

# Whatever is told is written as whole paragraphs: only show breaks a line, and only on a screen, between words, where the window ends.
# note: a text that is still to be told, for a file or a variable. In a process whose words are told by another one (inner), say is the same.
note() { printf '%s\n' "$@"; }
say() { if [ -n "$inner" ]; then note "$@"; else note "$@" | show; fi; }
show() (   # what comes in, for a person. The rest of a row goes on under the beginning of its text
    trap '' HUP INT TERM   # these are moments, and after a Ctrl+C it is still to be said how it went
    if [ -n "$inner" ]; then exec cat; fi
    width=; [ ! -t 1 ] || width=$({ stty size < /dev/tty; } 2>/dev/null | cut -d' ' -f2)
    if [ "${width:-0}" -le 20 ]; then exec tr '\037' ' '; fi
    awk -v width=$((width - 1)) '{
        match($0, /^ *(-?[0-9]+\) )?/); hang = RLENGTH; if (hang < 0 || hang * 2 > width) hang = 0
        under = ""; while (length(under) < hang) under = under " "
        rest = $0; out = ""; at = 0
        while (match(rest, /^ *[^ ]+/)) {
            word = substr(rest, 1, RLENGTH); rest = substr(rest, RLENGTH + 1)
            gap = word; sub(/[^ ].*/, "", gap); word = substr(word, length(gap) + 1)
            seen = word; gsub(/\033\[[0-9]*m/, "", seen); gsub(/[\200-\277]/, "", seen)   # colours take no room, nor does what follows the first byte of a letter
            if (at > hang && at + length(gap) + length(seen) > width) { gap = ""; at = hang; out = out "\n" under }
            out = out gap word; at += length(gap) + length(seen)
        }
        gsub(/\037/, " ", out); print out
    }'
)
whole() { tr ' ' '\037'; }   # what must not be broken: a command to be copied, a path. Its blanks are marked until show
die() { calm; say "$NAME: $*" >&2; exit 1; }
terminal() { [ -t 1 ] && (: < /dev/tty) 2>/dev/null; }   # an agent's shell may well have /dev/tty, but not the first
how() {   # how [ARGUMENTS]: the command to be typed here. While nothing is turned on yet it is the one from the web: the program goes away when it ends
    if [ -d "$ITSELF/fresh" ]; then c="curl -fsSL ${WEB}raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.sh | sh${*:+ -s --}"
    elif c=$(command -v "$NAME") && [ "$c" -ef "$SELF" ]; then c=$NAME
    else c="\"$SELF\""; fi
    echo "$c${*:+ $*}" | whole
}
short() { case $1 in "$HOME"/*) echo "~${1#"$HOME"}" ;; *) echo "$1" ;; esac | whole; }   # a path as people write it
# What must not stop halfway: a Ctrl+C is passed over, and so is the end of the session. They may stand one in the other.
hold() { held=$((${held:-0} + 1)); trap '' HUP INT TERM; }
release() { held=$((held - 1)); [ $held -gt 0 ] || trap 'exit 1' HUP INT TERM; }
date_of() {   # date_of SECONDS FORMAT
    if [ "$OS" = Darwin ]; then date $3 -r "$1" "$2"; else date $3 -d "@$1" "$2"; fi
}
seconds_of() {   # "Sun, 27 Dec 2026 08:09:20 GMT"; nothing for nothing, which GNU date takes for midnight
    [ -n "$1" ] || return 1
    if [ "$OS" = Darwin ]; then date -j -u -f '%a, %d %b %Y %H:%M:%S GMT' "$1" +%s; else date -u -d "$1" +%s; fi 2>/dev/null
}
blob() { { printf 'blob %s\0' "$(wc -c < "$1" | tr -d ' ')"; cat "$1"; } 2>/dev/null | $SHA1 | cut -c1-40; }   # git's hash of a file; if it cannot be read, that of something else
hashes() {   # "hash", or "hash|hash": a clone made on Windows has other line ends than the repository
    blob "$1"
    ! grep -q "$(printf '\r')" "$1" 2>/dev/null || { tr -d '\r' < "$1" > "$T/lf"; blob "$T/lf"; }
}
same() { hashes "$1" | grep -qxF "$2"; }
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
            v = substr(v, 1, RSTART - 1) sprintf("%c", index("01234567", substr(c, 1, 1)) * 16 - 16 + index("0123456789abcdef", substr(c, 2)) - 1) substr(v, RSTART + 6)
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
# seen: when we first saw the version that waits, by the host's clock: this machine's may be wrong, and the date in
# a commit is set by its author. day: when we last asked, by this machine's clock; it only decides when to ask.
# dir: a folder that is kept up to date; "new" is one that does not have the version yet, "add" one still to be made.
# other: a folder left alone, with the hash of its SKILL.md. file: the version's files. old: files of earlier
# versions, which go if nobody has changed them. changed: the commits before and after the last update, for people.
# path: the folder of the version that is installed; there: that of the latest one. They differ only while a skill
# that its author has moved and changed waits: until then unfinished copies are completed from the old folder.
# touched: the last commit that touched the folder there, by GitHub's feed; empty if it is not known.
# yes: a folder with another text that a person has agreed to replace, with the hash of its SKILL.md, until that is done.
# way: a folder with quite another skill, which gives way as a whole: "in", this one comes in its place, or "out", nothing does; with the
# hash of its SKILL.md, or "link" if it is only a link that goes; until that is done. "on": a clone of this one, which git may bring on though there are commits of the person's in it;
# with its commit: of one made later nobody has agreed to that.
# base: for a folder that is still to be brought to the version what it had before: the hash of its list of files, which is in base_files; 0 if there
# was nothing of the author's, - if nobody can tell; then "edits", or "all" where the person has asked for the author's files in place of edited ones; and
# the folder. It is of one folder, while old mixes the files of several versions.
LISTS="dir other yes way file old base base_files"
KEYS="host repo id path there touched days task day head version version_at waiting waiting_at seen refused gone missing error changed checked"
load() {   # load FOLDER [FILE]
    S=$1
    for k in $KEYS; do eval "$k="; done
    for k in $LISTS now; do : > "$T/$k"; done
    kept_state=$S/${2:-state}; [ -f "$kept_state" ] && [ "$(head -n 1 "$kept_state")" = 1 ] || return 1
    while IFS= read -r line; do
        k=${line%% *} v=${line#* }
        case " $KEYS " in *" $k "*) eval "$k=\$v" ;; esac
    done < "$kept_state"
    for k in $LISTS; do sed -n "s/^$k //p" "$kept_state" > "$T/$k"; done
}
new_skill() { load /nowhere; skill=$1 created= gone_from= elsewhere= ref= branch= proof= away_to=; }
still_ours() { [ -f "$S/state" ] && [ "$(readlink "$S/lock")" = $$ ]; }   # or was the skill removed meanwhile, and perhaps turned on anew?
save() {
    still_ours || [ "$1" = first ] || exit 0
    { echo 1
      for k in $KEYS; do eval "printf '%s %s\n' $k \"\$$k\""; done
      for k in $LISTS; do sed "s/^/$k /" "$T/$k"; done; echo end; } > "$S/state.new" 2>/dev/null
    # The disk may be full: half a state is worse than the one there was.
    [ "$(tail -n 1 "$S/state.new" 2>/dev/null)" = end ] && mv -f "$S/state.new" "$S/state" || { rm -f "${S:?}/state.new"; die "cannot write to $S."; }
}

lock() {   # lock FOLDER; a link is made in one step together with what it says
    ln -s $$ "$1/lock" 2>/dev/null && return 0
    p=$(readlink "$1/lock") || return 1
    if kill -0 "$p" 2>/dev/null; then   # after a restart the number may be another program's
        case $(ps -p "$p" -o args= 2>/dev/null) in *"$NAME"*|'') return 1 ;; esac
    fi
    mv "$1/lock" "$1/lock.$$" 2>/dev/null && rm -f "${1:?}/lock.$$"
    ln -s $$ "$1/lock" 2>/dev/null
}
unlock() { [ "$(readlink "$S/lock")" != $$ ] || rm -f "${S:?}/lock"; }

# ---- The hosts ----
fetch() {   # fetch OPTION…: what is silent for half a minute is given up
    curl -sL --proto "=${WEB%%:*}" --proto-redir "=${WEB%%:*}" --connect-timeout 20 --speed-limit 1 --speed-time 30 --max-filesize 100000000 -A "$NAME" "$@"
}
web() {   # web FILE ADDRESS [OPTION…]: sets code; true if it is 200. No answer, or an error of the host's: once more
    f=$1 u=$WEB$2; shift 2
    for nth in 1 2; do
        : > "$f"
        code=$(fetch --max-time 120 -D "$T/headers" -o "$f" -w '%{http_code}' "$@" "$u" 2>/dev/null) || code=000   # half an answer is none
        case $code in 000|5??) [ $nth = 2 ] || sleep $SECOND_TRY ;; *) break ;; esac
    done
    limit=
    case $code in 403|429) limit=$(header x-ratelimit-reset) answered=$(seconds_of "$(header date)")   # told by this machine's clock: a person looks at that one, right or wrong
        limit=$((${limit:-0} ? ${limit:-0} - ${answered:-$(date +%s)} + $(date +%s) : 0)) ;; esac
    [ "$code" = 200 ]
}
header() { tr -d '\r' < "$T/headers" | awk -v h="$1:" 'tolower($1) == h { sub(/^[^ ]* */, ""); v = $0 } END { print v }'; }
many() {   # many AT_ONCE [OPTION…]: takes every "FILE ADDRESS" of $T/get into $T, and into $T/codes "code FILE ADDRESS", 000 for no answer or half of one. Files are left only of code 200
    n=$1; shift; sed 's/^/000 /' "$T/get" > "$T/codes"
    # One by one, curl's own result is that of the last file, unless it stops at the first that breaks off.
    if [ -n "$TOGETHER" ]; then set -- $TOGETHER "$n" "$@"; else set -- --fail-early "$@"; fi
    for nth in 1 2; do   # as in web, whatever has got no answer is asked for once more
        awk -v w="$WEB" '/^(000|5)/ { printf "url = \"%s%s\"\noutput = \"%s\"\n", w, $3, $2 }' "$T/codes" > "$T/list"
        [ -s "$T/list" ] || break
        [ $nth = 1 ] || sleep $SECOND_TRY
        (cd "$T" && fetch --max-time 300 "$@" -w '%{http_code} %{filename_effective} %{exitcode}\n' -K list 2>/dev/null) > "$T/part"; broken=$?
        # A curl before 7.75 does not say which of them broke off: then none counts.
        awk -v broken=$broken 'FILENAME == ARGV[1] { if ((NF > 2 ? $3 : broken) == 0) code[$2] = $1; next }
            /^(000|5)/ { print (($2 in code) ? code[$2] : "000") substr($0, 4); next } { print }' "$T/part" "$T/codes" > "$T/answered"
        mv "$T/answered" "$T/codes"
    done
    (cd "$T" && awk '$1 != 200 { print $2 }' codes | xargs rm -f)
}
unanswered() { awk '$1 != 200 && $1 != 404' "$T/codes"; }
site() { case $host in github.com) echo GitHub ;; gitlab.com) echo GitLab ;; codeberg.org) echo Codeberg ;; *) echo "$host" ;; esac; }
label() { echo "$(site): $repo"; }   # GitHub: exa-labs/agent-skills
why_not() {   # why did the host not answer?
    case $limit in
        '') echo "$(site) did not answer, or there is no network" ;;
        0) echo "$(site) asks to wait: too many requests from this internet address; try again in an hour" ;;
        *) echo "$(site) asks to wait until $(date_of "$limit" +%H:%M): too many requests from this internet address" ;;
    esac
}
api() {   # by the repository's number where the host can: a renamed one goes on, a stranger's under the old name does not
    case $host in
        github.com) if [ -n "$id" ]; then echo "api.github.com/repositories/$id"; else echo "api.github.com/repos/$repo"; fi ;;
        gitlab.com) echo "gitlab.com/api/v4/projects/${id:-$(printf %s "$repo" | sed 's,/,%2F,g')}" ;;
        *) echo "codeberg.org/api/v1/repos/$repo" ;;
    esac
}
raw() {   # raw COMMIT FILE: the address of one file
    case $host in
        github.com) echo "raw.githubusercontent.com/$repo/$1/$(encode "$2")" ;;
        gitlab.com) echo "gitlab.com/$repo/-/raw/$1/$(encode "$2")" ;;
        *) echo "codeberg.org/$repo/raw/commit/$1/$(encode "$2")" ;;
    esac
}
no_repository() {   # no_repository HOST/REPOSITORY: is it so? After too many questions GitHub says 401 to all of them, but not to this one
    case $(fetch --max-time 60 -H 'Git-Protocol: version=2' -o "$T/no" -w '%{http_code}' "$WEB$1.git/info/refs?service=git-upload-pack") in
        401|404|451) ;; 403) grep -qi disabled "$T/no" ;; *) return 1 ;;   # any other 403 is a refusal
    esac
}
refs() {   # sets commit, the latest one, branch, the main one, and host_now; not limited
    printf '0014command=ls-refs\n00010009peel\n000csymrefs\n0014ref-prefix HEAD\n0000' > "$T/ask"
    web "$T/refs" "$host/$repo.git/git-upload-pack" -H 'Git-Protocol: version=2' \
        -H 'Content-Type: application/x-git-upload-pack-request' --data-binary "@$T/ask"
    host_now=$(seconds_of "$(header date)")
    case $code in 200) ;; 401|404) no_repository "$host/$repo" || code=429 limit=0; return 1 ;; *) return 1 ;; esac
    commit=$(sed -n 's/^....\([0-9a-f]\{40\}\) HEAD.*/\1/p' "$T/refs" | tr -d '\0')
    branch=$(sed -n 's/.* HEAD symref-target:refs\/heads\/\([^ ]*\).*/\1/p' "$T/refs")
    [ -n "$commit" ] && [ -n "$host_now" ]
}
about() {   # about [KNOWN]: sets id, repo, its present name, created, and on GitHub forked, true or false; KNOWN: what was asked before will do
    number=$id
    k=$T/repo.$(printf %s "$host/$repo" | tr / _ | tr A-Z a-z)
    if [ -z "$1" ] || [ ! -s "$k" ]; then
        web "$T/about" "$(api)" || return 1
        case $host in github.com) keys='id full_name created_at fork' ;; gitlab.com) keys='id path_with_namespace created_at' ;; *) keys='id full_name created_at' ;; esac
        json "$keys" < "$T/about" | tail -n 1 > "$k"
    fi
    read -r id repo created forked < "$k"
    # Codeberg cannot be asked by number: another repository may stand under the name by now.
    [ -z "$number" ] || [ "$id" = "$number" ] || { id=$number code=404; return 1; }
}
renamed() { was=$repo; about && [ "$repo" != "$was" ]; }

# The files of a folder with git's hash of each, "mode hash name" on a line. 1: no answer, 2: there is no such folder.
# cut_short: GitHub had too many files to name them all, those in FILE are only a part; it returns 1 then.
list() {   # list COMMIT FOLDER FILE
    cut_short= whole=$T/tree.$(printf %s "$host/$repo@$1" | tr / _)
    if [ -s "$whole" ]; then
        awk -v d="$2" '{ p = substr($0, 49) } d == "" { print; next } index(p, d "/") == 1 { print substr($0, 1, 48) substr(p, length(d) + 2) }' "$whole" > "$3"
        [ -s "$3" ] || return 2
        return 0
    fi
    page=1; : > "$T/parts"
    while :; do
        d=$(encode "$2") k=sha per=0
        case $host in
            github.com) u="git/trees/$1${2:+:$d}?recursive=1" ;;
            gitlab.com) k=id per=100; u="repository/tree?path=$d&ref=$1&recursive=true&per_page=100&page=$page" ;;
            *) per=1000; u="git/trees/$1${2:+:$d}?recursive=true&per_page=1000&page=$page" ;;
        esac
        web "$T/page" "$(api)/$u" || { case $code in 404|422) return 2 ;; esac; return 1; }
        json "mode type $k path" < "$T/page" > "$T/part"; cat "$T/part" >> "$T/parts"
        [ $per -gt 0 ] && [ "$(wc -l < "$T/part")" -ge $per ] || break
        page=$((page + 1)); [ $page -lt 40 ] || return 1
    done
    [ "$host" != github.com ] || ! grep -q '"truncated": *true' "$T/page" || cut_short=1
    cut="$2/"; [ "$host" = gitlab.com ] && [ -n "$2" ] || cut=
    awk -F'\t' -v cut="${#cut}" '$2 != "tree" { print $1, $3, substr($4, cut + 1) }' "$T/parts" | sort -k3 > "$3"
    [ -z "$cut_short" ] || return 1
    [ -s "$3" ] || return 2
    [ -n "$2" ] || cp "$3" "$whole"
}
# What the main branch has now, as one moment: the author may push between two requests. Sets commit and host_now.
moment() {   # moment FOLDER FILE; answers as list does
    cut_short=   # it may be left from another repository
    for try in 1 2 3; do
        refs || { case $code in 401|404) return 2 ;; esac; return 1; }
        at=$commit tree=$T/tree.$(printf %s "$host/$repo@HEAD" | tr / _)
        if [ -s "$tree" ] && [ "$(cut -d' ' -f1 "$tree.at" 2>/dev/null)" = "$at" ]; then list HEAD "$1" "$2"; return $?; fi
        rm -f "${tree:?}"
        # For many skills at once the whole repository is asked for: one request serves all that it has.
        [ -z "$patient" ] || [ "$host" != github.com ] || [ -z "$1" ] || [ -f "$tree.big" ] || list HEAD '' "$T/all" || : > "$tree.big"
        list HEAD "$1" "$2"; listed=$?
        [ $listed != 1 ] && refs || return 1
        [ "$commit" != "$at" ] || { [ ! -s "$tree" ] || echo "$at $host $repo" > "$tree.at"; return $listed; }
    done
    rm -f "${tree:?}"; return 1
}
current() {   # the same of the very repository that was turned on, whatever its name is now. 3: it is gone
    about known || { [ "$code" != 404 ] || return 3; return 1; }
    moment "$1" "$2"
}
version_of() { $SHA1 < "$1" | cut -c1-40; }

# ---- Where a copy comes from: the history of its SKILL.md ----
history() {   # history COMMIT FILE [more]: the commits that changed it, "commit seconds", the newest first, into $T/changes; sets rest, where to go on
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
        web "$T/page" "$(api)/$u" || return 1
        json "$k" < "$T/page" | cut -f2 > "$T/part"
        if [ "$host" = gitlab.com ]; then json committed_date < "$T/page"; else json '@ date' < "$T/page" | sed -n 's/^committer	//p'; fi |
            awk "$SECS"'{ print secs($0) }' | paste -d' ' "$T/part" - >> "$T/changes"
        [ "$(wc -l < "$T/part")" -ge $per ] || return 0
        page=$((page + 1))
    done
}
SECS='function secs(s,  p, y, m, z) {   # of 2026-12-27T10:00:00Z, or with +01:00 at the end
    if (match(s, /[-+][0-9][0-9]:[0-9][0-9]$/)) { z = substr(s, RSTART + 1, 2) * 3600 + substr(s, RSTART + 4, 2) * 60; if (substr(s, RSTART, 1) == "-") z = -z; s = substr(s, 1, RSTART - 1) }
    if (split(s, p, /[-T:Z.]/) < 6) return 0
    y = p[1]; m = p[2]; if (m <= 2) { y--; m += 12 }
    return (365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * (m - 3) + 2) / 5) + p[3] - 719469) * 86400 + p[4] * 3600 + p[5] * 60 + p[6] - z }'
feed() {   # the same from the Atom feed
    grep -o -e 'Commit/[0-9a-f]\{40\}' -e '<updated>[^<]*' "$1" | awk "$SECS"' /^Commit/ { c = substr($0, 8); next } c != "" { print c, secs(substr($0, 10)); c = "" }'
}
before() {   # before [free]: sets old, the latest commit that is as old as the wait, by the host's own log; empty if it does not tell, or if with "free" it would cost a counted request. 1: no answer
    n=${days:-${want_days:-$WAIT}}; k=$T/before.$(printf %s "$host/$repo@$n" | tr / _); old=
    if [ ! -f "$k" ]; then
        logged "$n" || return 1
        old=$logged
        # A branch younger than that answers with its oldest state, like one that nobody has touched since. GitLab's log is a real list.
        [ -z "$old" ] || [ "$host" = gitlab.com ] || { logged 9999 || return 1; [ "$logged" != "$old" ] || { [ -n "$1" ] && old= && return 0; } || branch_old_enough || { [ $? = 1 ] || return 1; old=; }; }
        echo "$old" > "$k"
    fi
    read -r old < "$k"
}
logged() {   # logged DAYS: sets logged, the commit of so many days ago
    logged= at=HEAD%40%7B$1.days.ago%7D
    case $host in
        github.com) web "$T/feed" "github.com/$repo/commits/$at.atom" && logged=$(grep -o 'Commit/[0-9a-f]\{40\}' "$T/feed" | head -n 1 | cut -d/ -f2) ;;
        gitlab.com) [ -n "$host_now" ] || refs || return 1; pushed $((host_now - $1 * 86400)); return $? ;;
        *) web "$T/page" "$(api)/commits?sha=$at&limit=1&stat=false&files=false&verification=false" && logged=$(json 'html_url sha' < "$T/page" | cut -f2 | head -n 1) ;;
    esac
    case $code in 200|404|422) ;; *) return 1 ;; esac
}
pushed() {   # pushed SECONDS: sets logged, what GitLab's main branch had at that time, by its list of pushes; empty if they do not tell; gave_up: the list goes on
    logged= gave_up= part_of=1 main=$T/main.$(printf %s "$repo" | tr / _)
    [ -s "$main" ] || { refs || return 1; echo "$branch" > "$main"; }
    while [ $part_of -le 3 ]; do
        events="events?action=pushed&per_page=100&before=$(date_of $(($1 + 86400)) +%Y-%m-%d -u)&page=$part_of"; pushes=$T/pushes.$(printf %s "$repo/$events" | tr '/?&=' ____)
        if [ ! -f "$pushes" ]; then
            web "$T/page" "$(api)/$events" || { case $code in 404) return 0 ;; esac; return 1; }
            json 'target_type created_at' < "$T/page" | cut -f2 | awk "$SECS"'{ print secs($0) }' > "$T/times"
            json 'commit_to ref' < "$T/page" | tr '\t' ' ' | paste -d' ' "$T/times" - > "$pushes"
        fi
        logged=$(B=$(cat "$main") awk -v t="$1" '$1 <= t && $2 != "null" && $3 == ENVIRON["B"] { print $2; exit }' "$pushes")
        [ -z "$logged" ] && [ "$(wc -l < "$pushes")" -ge 100 ] || return 0
        part_of=$((part_of + 1))
    done
    gave_up=1
}
branch_born() {   # sets branch_since, when the main branch was made, in seconds; empty if the host does not tell. 1: no answer
    branch_since=; [ "$host" = github.com ] || return 0
    [ -n "$branch" ] || refs || return 1
    born_in=$T/branch.$(printf %s "$repo" | tr / _ | tr A-Z a-z); [ ! -f "$born_in" ] || { branch_since=$(cat "$born_in"); return 0; }   # the choice asks, and turning on does too
    web "$T/page" "$(api)/activity?ref=refs/heads/$(encode "$branch")&activity_type=branch_creation" || { case $code in 404|422) return 0 ;; esac; return 1; }
    branch_since=$(json 'timestamp activity_type' < "$T/page" | cut -f1 | awk "$SECS"'{ t = secs($0); if (t > m) m = t } END { if (m) print m }')
    echo "$branch_since" > "$born_in"
}
branch_old_enough() {   # was the main branch made before the last n days? 1: no, or the host does not tell; 2: no answer
    branch_born || return 2
    [ -n "$branch_since" ] && [ "$branch_since" -lt $((host_now - n * 86400)) ]
}
older() { [ "$(echo "$1" | awk "$SECS"'{ print secs($0) }')" -lt $((host_now - $2 * 86400)) ] && [ -n "$1" ]; }   # older 2026-12-27T10:00:00Z DAYS
blobs() {   # "name hash" for each file $T/v1…: git's hash of all of them at once
    (cd "$T" && rm -f b1* && wc -c v1* 2>/dev/null | while read -r size v; do case $v in v1*) { printf 'blob %s\0' "$size"; cat "$v"; } > "b${v#v}" ;; esac; done
        $SHA1 b1* 2>/dev/null | awk '{ sub(/^\*/, "", $2); print "v" substr($2, 2), $1 }')
}
by_size() {   # by_size FOLDER FILE: of what is in $T/get only a version of the size of the file at hand can be the same, as it lies there or without its CRs. GitHub tells the size without the file; of a large one the list of that commit has the hash. The rest is left empty. 1: no answer
    sizes="|$(($(wc -c < "$it/$2")))|$(($(tr -d '\r' < "$it/$2" | wc -c)))|"; large=; case $sizes in *[0-9][0-9][0-9][0-9][0-9][0-9][0-9]\|) large=1 ;; esac
    many 20 -I; [ -z "$(unanswered)" ] || return 1
    cp "$T/codes" "$T/codes.sizes"; : > "$T/of_size"
    while read -r reply v page; do [ "$reply" = 200 ] || continue
        size=$(tr -d '\r' < "$T/$v" | awk 'tolower($1) == "content-length:" { v = $2 } END { print v }'); : > "$T/$v"
        case $sizes in *"|$size|"*) echo "$v $page" >> "$T/of_size" ;; esac
    done < "$T/codes.sizes"
    if [ -z "$large" ]; then cp "$T/of_size" "$T/get"; many 20; [ -z "$(unanswered)" ]; return; fi
    : > "$T/by_list"
    while read -r v _ <&6; do
        listed_at=$(sed -n "$((${v#v} - 100000))p" "$T/changes" | cut -d' ' -f1)
        : > "$T/of_commit"; list "$listed_at" "$1" "$T/of_commit"; [ $? != 1 ] || return 1
        echo "$v $(F=$2 awk 'substr($0, 49) == ENVIRON["F"] { print $2 }' "$T/of_commit")" >> "$T/by_list"
    done 6< "$T/of_size"
}
versions() {   # versions FOLDER [FILE]: "hash commit seconds folder" of SKILL.md, or of another file, for each commit of $T/changes, "-" where there was no such file. 1: no answer
    n=100000; rm -f "${T:?}"/v1* "${T:?}/by_list"; m=${1:+$1/}${2:-SKILL.md}
    while read -r at _; do n=$((n + 1))
        case $host in gitlab.com) echo "v$n $(api)/repository/files/$(encode "$m" | sed 's,/,%2F,g')?ref=$at" ;; *) echo "v$n $(raw "$at" "$m")" ;; esac
    done < "$T/changes" > "$T/get"
    case $host in github.com) if [ -n "$2" ]; then by_size "$1" "$2" || return 1; else many 20; fi ;; gitlab.com) many 20 -I ;; *) many 4 -I ;; esac   # these two tell the hash without the file
    [ -z "$(unanswered)" ] || return 1
    if [ "$host" = github.com ]; then blobs; [ -z "$2" ] || cat "$T/by_list" 2>/dev/null
    else for f in "$T"/v1*; do
        [ ! -f "$f" ] || echo "${f##*/} $(tr -d '\r"' < "$f" | awk 'tolower($1) ~ /^(x-gitlab-blob-id|etag):$/ && length($2) == 40 { v = $2 } END { print v ? v : "-" }')"
    done; fi > "$T/blobs"
    F=$1 awk 'FILENAME == ARGV[1] { h[$1] = $2; next } { k = "v" (100000 + FNR); print ((k in h) ? h[k] : "-"), $1, $2, ENVIRON["F"] }' "$T/blobs" "$T/changes"
}
past_of() { echo "$T/past.$(printf %s "$host/$repo/$path" | tr / _)"; }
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
        list "$from%5E" '' "$T/then"; case $? in 1) [ -n "$cut_short" ] || return 2 ;; 2) : > "$past.first"; return 1 ;; esac
        in=$(where "$T/then" "$1|$oldest" "$folder") || { [ -z "$cut_short" ] || : > "$past.cut"; : > "$past.first"; return 1; }   # cut: perhaps it was there, and was not named
        : > "$past.first"; echo "- $from%5E ${in#/}"
    else return 1; fi > "$T/next"
    mv "$T/next" "$past.next"
}
begin() {   # 2: no answer
    before || return 2
    : > "$past"
    # A version younger than the wait is not downloaded here either.
    if [ -n "$old" ]; then echo "- $old $path"; elif [ "$host" != github.com ]; then echo "- HEAD $path"; fi > "$past.next"
}
# Is one of these hashes a version that SKILL.md ever had in the source? Follows the folder where it moved. Sets
# hit, "commit folder". 1: no, 2: no answer. What was read stays in $T/past.* for the next copy.
proved() {   # proved HASHES, with | between
    past=$(past_of); [ -f "$past" ] || begin || return 2
    while ! in_past "$1"; do
        further "$1"; case $? in 1) break ;; 2) return 2 ;; esac
    done
    [ -z "$hit" ] || return 0
    # What came out within the days of the wait: ask for the hashes alone. Each costs one of the 60 requests.
    [ "$host" = github.com ] && [ ! -f "$past.young" ] || return 1
    history HEAD "${path:+$path/}SKILL.md" || return 2
    while read -r at when; do grep -q " $at " "$past" || echo "$at $when"; done < "$T/changes" | head -n 5 > "$past.young"
    while read -r at when; do
        list "$at" "$path" "$T/then"; case $? in 1) rm -f "${past:?}.young"; return 2 ;; 2) continue ;; esac
        echo "$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/then") $at $when $path"
    done < "$past.young" > "$T/fresh"
    cat "$past" >> "$T/fresh"; cp "$T/fresh" "$past"
    in_past "$1"
}
in_past() { hit=$(grep -E "^($1) " "$past" | head -n 1 | cut -d' ' -f2,4-); [ -n "$hit" ]; }
# The folder of the skill in the list of a whole repository, after a slash: the one written down, the same SKILL.md,
# a folder of its name, the whole repository if it is one skill.
where() {   # where LIST HASHES [NOT THIS FOLDER [THIS ONE FIRST]]
    r=$(awk -v h="|$2|" -v n="$skill" -v no="$3" -v first="$4" '
        { p = substr($0, 49); if (p !~ /(^|\/)SKILL\.md$/) next; d = p; sub(/\/?SKILL\.md$/, "", d); if (no != "" && d == no) next
          b = d; sub(/.*\//, "", b); rank = 3
          if (first != "" && d == first) rank = 0; else if (index(h, "|" $2 "|")) rank = 1; else if (tolower(b) == tolower(n)) rank = 2
          print rank, length(d), "/" d }' "$1" |
        sort -k1,1n -k2,2n)
    case $r in [012]*) ;; '3 0 /') [ -z "$3" ] || return 1 ;; *) return 1 ;; esac
    printf '%s\n' "$r" | head -n 1 | cut -d' ' -f3-
}
locate() {   # locate HASHES [FOLDER]: sets path to where the skill is now. 1: no answer, 2: it is not there, 3: it was not found among too many files
    moment '' "$T/all"; case $? in 0) ;; 1) [ -n "$cut_short" ] || return 1 ;; *) return 2 ;; esac
    if in=$(where "$T/all" "$1" '' "$2"); then path=${in#/}; return 0; fi
    if [ -n "$cut_short" ]; then
        [ -n "$2" ] || return 3
        list HEAD "$2" "$T/then"; case $? in 0) grep -q ' SKILL\.md$' "$T/then" && path=$2 || return 3 ;; 1) return 1 ;; *) return 3 ;; esac
        return 0
    fi
    # The folder may have another name than the skill: look inside, but not into what is younger than the wait.
    by_name || return 1
    [ -s "$T/both" ] || return 2
    IFS= read -r path < "$T/both"
}
by_name() {   # by_name [free]: those folders of $T/all into $T/both whose SKILL.md had the skill's name inside before the days of the wait. 1: no answer
    : > "$T/both"; before "$1" || return 1; [ -n "$old" ] || return 0
    grep -E '[ /]SKILL\.md$' "$T/all" | cut -c49- > "$T/names"
    n=100000; rm -f "${T:?}"/v1*; while read -r p; do n=$((n + 1)); echo "v$n $(raw "$old" "$p")"; done < "$T/names" > "$T/get"
    many 20; [ -z "$(unanswered)" ] || { limit=; return 1; }
    n=100000; while read -r p; do n=$((n + 1)); [ "$(inner_name "$T/v$n")" != "$skill" ] || { p=${p%SKILL.md}; printf '%s\n' "${p%/}"; }; done < "$T/names" > "$T/both"
}
inner_name() { sed -n '1,30s/^name: *["'\'']*\([^"'\'' ]*\).*/\1/p' "$1" 2>/dev/null | tr -d '\r' | head -n 1; }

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
        e=$(json '@ sourceUrl skillPath' 2>/dev/null < "$HOME/.agents/.skill-lock.json" | awk -F'\t' -v n="$skill" '$1 == n { print $2 "\t" $3; exit }')
        path=${e#*	}; path=${path%SKILL.md}; path=${path%/} e=${e%%	*}
    fi
    [ -n "$e" ] || return 1
    e=$(printf %s "$e" | sed 's,^\([a-z]*://\)[^/@]*@,\1,')   # there may be a password in it, and it is shown
    understand "$(printf %s "$e" | as_page)" >/dev/null || { elsewhere=$e; return 2; }
}
record() { sed -n "2,/^---/s/^ *$2: *//p" "$1/SKILL.md" 2>/dev/null | tr -d "\r\"'" | head -n 1; }

# ---- The search. A row: "later installs stars born fork link host repo folder": later, 1 if it is asked only when nobody
# of the first is proved; born, the birthday in seconds, 0 if not known; link, 1 if SKILL.md itself links to it. ----
USUAL="skills/N N . .claude/skills/N .agents/skills/N .agent/skills/N .openclaw/skills/N skills/engineering/N skills/.curated/N plugins/N/skills/N"   # where skills mostly are

# Asks everyone at once who may have the skill, keeps those that ever had this very file, and proves them by their
# history. Leaves rows in $T/proved, $T/similar (had it, not proved), $T/lost (had it, but have no such skill now) and $T/unseen
# (too many files to look through).
# silent: a search gave no answer. $T/muted: a candidate gave none. 1: GitHub's limit of requests stopped it.
search() {   # search FILE
    wanted=$(hashes "$1" | paste -sd'|' -); cp "$1" "$T/want.a"; tr -d '\r' < "$1" > "$T/want.b"
    silent=; for f in proved similar lost unseen muted; do : > "$T/$f"; done
    candidates "$1"
    for later in 0 1; do
        grep "^$later " "$T/named" > "$T/found"
        had_it || return 1
        [ $later = 0 ] || { first_five < "$T/maybe" > "$T/part"; mv "$T/part" "$T/maybe"; }   # there may be dozens, and each can cost several of the 60 requests
        read_ahead && sift || return 1
        [ ! -s "$T/proved" ] || break
    done
}
# No answer is not a no. Whoever has the file, by the quick question, leaves the search only as proved, similar, lost, unseen or muted.
mute() { [ -n "$silent" ] || { silent=1 silent_host=$host silent_limit=$limit; }; }   # a search: whoever it knows is not known here, so nobody can be chosen
hush() { echo "${limit:--} $1" >> "$T/muted"; limit=; }   # hush ROW: this candidate alone. Whether it matters is for the choice to say (in_the_way)
in_the_way() {   # in_the_way [MINUTES|all]: may one of those that gave no answer be the author? With MINUTES not if it is too young to be chosen, answer or not, nor if its host made it after the chosen one had both the version and the folder, so many minutes ago; an hour is left, because the log counts back from the moment it is asked, which is later than now. A fork's parent is not known, and a link counts for itself. Sets host and limit. 1: none
    awk -v s="$1" -v now="$now" -v month=$MONTH 's == "all" || $7 || $6 || !$5 || (s != "" && $5 < now - month && (now - $5) / 60 >= s - 60) { print; exit }' "$T/muted" > "$T/part"
    [ -s "$T/part" ] && read -r limit _ _ _ _ _ _ host _ < "$T/part" || return 1
    [ "$limit" != - ] || limit=
}
candidates() {   # into $T/named, whoever may have it: three searches by name, the links in FILE, the repositories at hand
    now= asked=$T/asked.$skill; mkdir -p "$asked"
    rm -f "$T/cat" "$T/gh" "$T/gl"; for f in cat gh gl codes; do [ -z "$looks_again" ] || [ ! -f "$asked/$f" ] || cp "$asked/$f" "$T/$f"; done
    for try in 1 2; do
        [ -z "$looks_again" ] || break
        rm -f "$T/cat" "$T/gh" "$T/gl"
        echo "cat skills.sh/api/search?q=$skill&limit=100
gh api.github.com/search/repositories?q=$skill+in:name&per_page=30
gl gitlab.com/api/v4/projects?search=$skill&per_page=30&order_by=star_count" > "$T/get"
        # GitHub takes ten searches a minute: a place that refused may know the skill. GitLab is left out if it does not answer: it
        # refuses whole networks for hours, and few skills are there.
        many 3 -m 20; grep -v ' gl ' "$T/codes" | grep -q -e '^403' -e '^429' && [ -n "$patient" ] && [ $try = 1 ] || break
        sleep 61
    done
    for f in cat gh gl codes; do [ ! -f "$T/$f" ] || cp "$T/$f" "$asked/$f"; done
    [ -f "$T/gl" ] || : > "$T/gl"
    while read -r f key host until; do
        ! grep -q "\"$key\"" "$T/$f" 2>/dev/null || continue
        : > "$T/$f"; limit=; ! grep " $f " "$T/codes" | grep -q -e '^403' -e '^429' || limit=$until; mute
    done <<END
cat skills skills.sh 0
gh items github.com $(($(date +%s) + 60))
END
    json 'name installs source' < "$T/cat" | awk -F'\t' -v n="$skill" 'tolower($1) == tolower(n) { print $2 + 0, $3 }' | sort -k1,1nr > "$T/by.cat"
    json 'stargazers_count created_at fork full_name' < "$T/gh" | born > "$T/by.gh"
    json 'star_count created_at path_with_namespace' < "$T/gl" | awk -F'\t' '{ print $1 "\t" $2 "\tfalse\t" $3 }' | born > "$T/by.gl"
    grep -oE 'https?://(www\.)?(github\.com|gitlab\.com|codeberg\.org)/[A-Za-z0-9._/-]+' "$1" | sed 's,^[a-z]*://,,; s,^www\.,,; s,/-/.*,,' |
        awk -F/ 'NF > 2 { r = $2 "/" $3; if ($1 == "gitlab.com") for (i = 4; i <= NF; i++) if ($i != "") r = r "/" $i; sub(/\.+$/, "", r); sub(/\.git$/, "", r); print $1, r }' | awk '!was[$0]++' | head -n 20 > "$T/by.link"
    # A repository read for another skill may have this very file: no search names it, but it is at hand.
    at_hand > "$T/by.hand"; cp "$T/by.hand" "$asked/by.hand"
    # The stars and the birthday of those that are not known yet, up to 40 with one request, which is not one of the 60.
    { grep -h '^github.com ' "$T/by.link" "$T/by.hand" | cut -d' ' -f2; cut -d' ' -f2 "$T/by.cat"; } | grep -E '^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$' |
        awk 'FILENAME == ARGV[1] { was[tolower($4)] = 1; next } !was[tolower($1)]++' "$T/by.gh" - | head -n 40 > "$T/ask"
    : > "$T/by.more"
    for try in 1 2; do
        [ -s "$T/ask" ] || break
        web "$T/page" "api.github.com/search/repositories?q=$(sed 's/^/repo:/' "$T/ask" | paste -sd+ -)+fork:true&per_page=100"; now=$(seconds_of "$(header date)") now_here=$(date +%s)
        case $code in 200) json 'stargazers_count created_at fork full_name' < "$T/page" | born > "$T/by.more"; break ;; 422) break ;; esac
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
        END { for (j = 1; j <= n; j++) { k = order[j]; print !(k in now), installs[k] + 0, stars[k] + 0, born[k] + 0, fork[k] + 0, linked[k] + 0, host[k], repo[k] } }' kind=more "$T/by.more" kind=gh "$T/by.gh" kind=gl "$T/by.gl" kind=link "$T/by.link" kind=hand "$T/by.hand" kind=cat "$T/by.cat" | sort -k2,2nr -k8 > "$T/part"
    awk '$2 > 0' "$T/part" | first_five | awk 'FILENAME == ARGV[1] { front[$7, $8] = 1; next } ($7, $8) in front { $1 = 0 } { print }' - "$T/part" > "$T/named"
}
at_hand() { for f in "$T"/tree.*.at; do [ ! -f "$f" ] || ! grep -qE "^[0-9]+ ($wanted) (.*/)?SKILL\.md$" "${f%.at}" || cut -d' ' -f2- "$f"; done; }   # the repositories read so far that have the wanted file
first_five() {   # of the rows read in the first five by installs, by stars and by age: by installs alone, five copies with bought installs would push the author out before any comparison
    awk 'function worth(v, i) { return v == 1 ? installs[i] : v == 2 ? stars[i] : born[i] ? 9999999999 - born[i] : 0 }
        { row[NR] = $0; installs[NR] = $2; stars[NR] = $3; born[NR] = $4 }
        END {
            for (v = 1; v <= 3; v++) { split("", taken); for (j = 0; j < 5; j++) { b = 0; for (i = 1; i <= NR; i++) if (!(i in taken) && (!b || worth(v, i) > worth(v, b))) b = i; if (!b) break; taken[b] = chosen[b] = 1 } }
            for (i = 1; i <= NR; i++) if (i in chosen) print row[i]
        }'
}
born() { awk -F'\t' "$SECS"'{ print $1 + 0, secs($2), ($3 == "true") + 0, $4 }'; }
had_it() {   # which of $T/found have a file that is wanted? Into $T/maybe. 1: refused
    # The no is certain, the yes is not: GitHub keeps a repository's files together with those of its forks.
    : > "$T/yes"
    printf '%s\n' "$wanted" | tr '|' '\n' > "$T/hashes"
    while read -r h <&6; do
        printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$h" > "$T/ask"
        n=100000; rm -f "${T:?}"/v1*; while read -r _ _ _ _ _ _ host repo; do n=$((n + 1)); echo "v$n $host/$repo.git/git-upload-pack"; done < "$T/found" > "$T/get"
        many 20 -m 30 -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' --data-binary @ask
        n=100000; while read -r row; do n=$((n + 1)); head -c 64 "$T/v$n" 2>/dev/null | grep -aq PACK && echo "$row"; done < "$T/found" >> "$T/yes"
        grep '^4' "$T/codes" > "$T/refused"
        while read -r code _ u; do
            u=${u%.git/*}; [ "$code" = 429 ] || ! no_repository "$u" || continue
            host=${u%%/*} limit=0; u=${u#*/}; [ "$host" != github.com ] || return 1
            # Left out, as GitLab's search is; but not one that SKILL.md links to, or that is known to have the file.
            ! grep -qixF "$host $u" "$T/by.link" "$T/by.hand" || hush "$(grep -F " $host $u" "$T/found" | R=$u awk '$8 == ENVIRON["R"]')"; limit=
        done < "$T/refused"
        awk 'FILENAME == ARGV[1] { if ($1 !~ /^[24]/) { sub(/\.git\/git-upload-pack$/, "", $3); no[$3] = 1 } next } ($7 "/" $8) in no' "$T/codes" "$T/found" > "$T/still"
        while read -r row; do limit=; hush "$row"; done < "$T/still"
    done 6< "$T/hashes"
    sort -u "$T/yes" | sort -k2,2nr -k8 > "$T/maybe"
}
# Reads the first part of the history of all of $T/maybe at once, where the skill is in a usual folder: so nothing of it is
# counted, and it takes seconds. Whoever is left out here is asked one by one by locate and proved. Of a branch made anew it may read
# texts younger than the wait: they are hashed and thrown away.
read_ahead() {
    : > "$T/places"; n=${want_days:-$WAIT} at=HEAD; [ "$n" -eq 0 ] || at=HEAD%40%7B$n.days.ago%7D
    clock "$T/maybe" || {   # nobody tells the time, so none of them can be looked into
        asked_last=$host limit_there=$limit
        while read -r row; do take "$row"; limit=; [ "$host" = github.com ] || [ "$host" != "$asked_last" ] || limit=$limit_there; hush "$row"; done < "$T/maybe"
        : > "$T/maybe"; return 0
    }
    awk -v t=$((now - n * 86400 - 3600)) '$7 == "github.com" && $4 && $4 < t { print 1000 + NR, $8 }' "$T/maybe" > "$T/ahead"
    k=100000; rm -f "${T:?}"/v1* "${T:?}"/a1*; : > "$T/map"
    while read -r i repo; do for d in $USUAL; do
        k=$((k + 1)); case $d in .) d= ;; *N*) d=$(echo "$d" | sed "s/N/$skill/g") ;; esac
        echo "v$k raw.githubusercontent.com/$repo/$at/${d:+$d/}SKILL.md"; echo "v$k $i $repo $d" >> "$T/map"
    done; done < "$T/ahead" > "$T/get"
    many 20; blobs > "$T/blobs"
    # The very file, wherever it is; else every folder of the skill's name: there may be several, each with its own text.
    awk -v w="|$wanted|" 'FILENAME == ARGV[1] { h[$1] = $2; next } !($1 in h) { next } { exact = index(w, "|" h[$1] "|") > 0; if (!exact && $4 == "") next }
        exact { if (!sure[$2]++) row[$2] = $2 " " $3 " " $4 "\n"; next } !sure[$2] { row[$2] = row[$2] $2 " " $3 " " $4 "\n" } END { for (i in row) printf "%s", row[i] }' "$T/blobs" "$T/map" |
        awk '{ i = $1; sub(/^[^ ]* /, ""); print i "_" NR, $0 }' > "$T/ahead"
    while read -r i repo d; do echo "a$i github.com/$repo/commits/$at/${d:+$d/}SKILL.md.atom"; done < "$T/ahead" > "$T/get"
    many 10
    k=100000; rm -f "${T:?}"/v1*; : > "$T/map"
    while read -r i repo d; do
        [ -f "$T/a$i" ] || continue
        feed "$T/a$i" > "$T/a$i.c"
        while read -r at when; do k=$((k + 1)); echo "v$k raw.githubusercontent.com/$repo/$at/${d:+$d/}SKILL.md"; echo "v$k $i $at $when" >> "$T/map"; done < "$T/a$i.c"
    done < "$T/ahead" > "$T/get"
    many 20; unanswered | awk '{ split($3, p, "/"); print p[2] "/" p[3] }' > "$T/bad"; blobs > "$T/blobs"
    host=github.com
    while read -r i repo path; do
        [ -s "$T/a$i.c" ] && ! grep -qxF "$repo" "$T/bad" || continue
        echo "$repo $path" >> "$T/places"; past=$(past_of); [ ! -f "$past" ] || continue
        F=$path awk -v i="$i" 'FILENAME == ARGV[1] { h[$1] = $2; next } $2 == i { print (($1 in h) ? h[$1] : "-"), $3, $4, ENVIRON["F"] }' "$T/blobs" "$T/map" > "$past"
        tail -n 1 "$past" > "$past.first"
        [ "$(wc -l < "$past")" -lt 20 ] || echo "more $(tail -n 1 "$past" | cut -d' ' -f2) $path" > "$past.next"
    done < "$T/ahead"
}
sift() {   # proves those of $T/maybe. 1: GitHub's limit of requests stopped it; that of another host silences the one that was asked
    while read -r row <&3; do
        take "$row"; limit=
        hit=; while [ "$host" = github.com ] && [ -z "$hit" ] && read -r r path <&7; do
            [ "$r" != "$repo" ] || { past=$(past_of); in_past "$wanted"; }
        done 7< "$T/places"
        [ -z "$hit" ] || { echo "$row $path" >> "$T/proved"; continue; }
        path=; locate "$wanted"; case $? in 1) [ -z "$limit" ] || [ "$host" != github.com ] || return 1; hush "$row"; continue ;; 2) echo "$row" >> "$T/lost"; continue ;; 3) echo "$row" >> "$T/unseen"; continue ;; esac
        if [ "$born" -gt $((now - MONTH)) ]; then   # too young to be chosen, so its history is not worth counted requests: is the file there now?
            # One that SKILL.md links to is not passed over, even if it may only have had the file: it keeps others from being chosen.
            if [ "$link" = 1 ] || P="${path:+$path/}SKILL.md" awk -v w="|$wanted|" 'substr($0, 49) == ENVIRON["P"] && index(w, "|" $2 "|") { yes = 1 } END { exit !yes }' "$T/all"; then f=proved; else f=similar; fi
            echo "$row $path" >> "$T/$f"; continue
        fi
        proved "$wanted"; found=$?; [ $found != 1 ] || { other_folders; found=$?; }
        case $found in
            0) echo "$row $path" >> "$T/proved" ;;
            1) echo "$row $path" >> "$T/similar" ;;
            2) [ -z "$limit" ] || [ "$host" != github.com ] || return 1; hush "$row" ;;
        esac
    done 3< "$T/maybe"
}
other_folders() {   # does the repository keep the skill in other folders too, one of them with this text? 1: no, 2: no answer
    main_folder=$path
    N=$(echo "$skill" | tr A-Z a-z) awk '{ p = substr($0, 49) } sub(/\/SKILL\.md$/, "", p) { b = tolower(p); sub(/.*\//, "", b); if (b == ENVIRON["N"]) print p }' "$T/all" | grep -vxF "${path:-/}" | head -n 5 > "$T/others"
    while IFS= read -r path <&7; do
        past=$(past_of); [ -f "$past" ] || { begin && further "$wanted"; [ $? != 2 ] || return 2; }
        ! in_past "$wanted" || return 0
    done 7< "$T/others"
    path=$main_folder; return 1
}
clock() {   # clock FILE of rows: sets now, by the clock of a host: this machine's may be wrong. 1: none of the first three answers
    [ -z "$now" ] && [ -s "$1" ] || return 0
    { grep ' github\.com ' "$1"; grep -v ' github\.com ' "$1"; } | head -n 3 > "$T/clocks"   # GitLab may refuse for hours
    while read -r row <&8; do take "$row"; ! refs || { now=$host_now now_here=$(date +%s); return 0; }; done 8< "$T/clocks"
    return 1
}
take() {   # take ROW: makes it the source
    read -r _ _ _ born fork link host repo path <<END
$1
END
    id= created= branch= host_now=
}

# ---- The choice among the proved sources. Whoever was the first to show this very version of SKILL.md, if the same
# owner has the oldest folder of the skill too and has had it for 30 days, all by the host's own log. Installs, stars and the
# dates of commits decide nothing: they are bought or written at will. What SKILL.md links to does not decide either: the author
# may have another name now, and the old one be a stranger's. But if that is somebody else, nobody is chosen.
# Works on the lines of $T/pool, by their numbers. ----
choose() {   # sets the source and reason. 1: nobody, a person has to choose, 2: no answer
    reason= forks=0
    while :; do
        untold= fork_won=; by_log; case $? in 0) return 0 ;; 2) [ -n "$untold" ] || return 2 ;; esac
        # A fork gives way to its parent: one that would be chosen, and those that may keep the others from it.
        [ -n "$fork_won" ] || [ -s "$T/hidden" ] || [ $forks -ge 5 ] || fork_won=$(awk -v t=$((${now:-0} - MONTH)) '$5 == 1 && $4 < t' "$T/proved" | head -n 1)
        [ -n "$fork_won" ] || { in_the_way all || return 1; return 2; }   # then whoever gave no answer may be the author
        forks=$((forks + 1)); give_way "$fork_won" || return 2
    done
}
by_log() {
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
        [ -s "$T/pool" ] || return 1
        # Had they the folder 30 days ago, and is it in the first state that the log knows?
        awk '{ print NR, 43200, "month"; print NR, 14398560, "start" }' "$T/pool" > "$T/questions"; had_then || { pass_over && continue; return 2; }
        awk '$2 == "month" && $3 { print $1 }' "$T/told" > "$T/month"; grep ' start ' "$T/told" > "$T/start"
        a= b= since_a=0
        if [ "$(wc -l < "$T/month")" -eq 1 ] && [ "$(wc -l < "$T/pool")" -eq 1 ] && [ ! -s "$T/remade" ] && [ ! -s "$T/muted" ]; then a=1 b=1
        elif [ -s "$T/month" ]; then
            first_of version; case $? in 0) a=$held since_a=$since ;; 2) pass_over && continue; return 2 ;; esac
            first_of folder; case $? in 0) b=$held since_b=$since ;; 2) pass_over && continue; return 2 ;; esac
            [ -n "$a" ] && [ -n "$b" ] || return 1
        fi
        follow; case $? in 0) continue ;; 2) return 2 ;; esac
        [ -n "$a" ] || return 1
        fork_won=$(sed -n "${a}p;${b}p" "$T/pool" | awk '$5 == 1' | head -n 1)
        [ -z "$fork_won" ] || return 1
        ! sed -n "${a}p;${b}p" "$T/pool" | awk '$5 == 3' | grep -q . || return 1   # there is no parent any more to compare it with
        young_branch "$a" 2 || { [ $? = 1 ] && continue; return 2; }
        young_branch "$b" 1 || { [ $? = 1 ] && continue; return 2; }
        [ "$(owner_of "$a")" = "$(owner_of "$b")" ] || return 1
        # Of all, the young ones too: they are not in the pool.
        awk '$6' "$T/proved" | owners > "$T/linked"; [ ! -s "$T/linked" ] || owner_of "$a" | grep -qxFf "$T/linked" || return 1
        # Whose main branch was made anew may be the author: of the time before it the log does not tell.
        O=$(owner_of "$a") awk -v s="$since_a" '$1 > s && $2 != ENVIRON["O"] { yes = 1 } END { exit yes }' "$T/remade" || return 1
        if [ -s "$T/muted" ]; then
            ! in_the_way || return 2
            [ "$since_a" -lt "$since_b" ] || since_a=$since_b   # the later of the two
            { ! in_the_way "$since_a" || was_before "$a" "$b"; } && now_holds || { in_the_way "$since_a" || in_the_way all; return 2; }   # the computer may have slept meanwhile
        fi
        take "$(sed -n "${a}p" "$T/pool")"; reason="the first to publish this version, and has had the skill the longest"; return 0
    done
    return 1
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
            old_name=$repo; about known || { [ "$code" != 404 ] || continue; return 2; }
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
claims() {   # claims version|folder: for each number read in, "number since until last", minutes ago, by the dates of commits; last: it is so from the first change on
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
was_before() {   # was_before NUMBER NUMBER, of $T/pool: had the first the version and the second the folder before any of those that gave no answer was made? first_of tells the moment only to within a day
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
        awk -v lo=$lo -v hi="$hi" 'FILENAME == ARGV[1] { had[$1] = 1; next } !($1 in had) && $3 > lo && $2 >= lo && (hi == "" || $2 < hi) { for (j = 1; j < 8; j++) { p = $3 + int(($2 - $3) * j / 8); if (p > $3) print $1, p, p } }' "$T/held" "$T/claims" > "$T/questions"
        if [ -s "$T/questions" ]; then had_then || return 2; awk -v need=$need '$3 >= need && !was[$1]++ { print $1 }' "$T/told" >> "$T/held"; fi
        [ ! -s "$T/held" ] || break
        hi=$lo
    done
    [ -s "$T/held" ] || return 1
    hi=${hi:-$((t + 144))}
    while [ "$(while read -r i; do if [ "$1" = folder ]; then owner_of "$i"; else echo "$i"; fi; done < "$T/held" | sort -u | wc -l)" -gt 1 ]; do
        # Two repositories of one owner may well get it at the same minute.
        [ $((hi - lo)) -gt 2 ] || { [ "$(while read -r i; do owner_of "$i"; done < "$T/held" | sort -u | wc -l)" -eq 1 ] && break; return 1; }
        awk -v lo=$lo -v hi="$hi" 'NR == FNR { in_it[$1] = 1; next } $1 in in_it { was = -1; for (j = 1; j < 8; j++) { p = lo + int((hi - lo) * j / 8); if (p > lo && p != was) print $1, (p > $3 ? p : $3), p; was = p } }' "$T/held" "$T/claims" > "$T/questions"
        had_then || return 2
        best=$(awk -v need=$need '$3 >= need && $2 > m { m = $2 } END { print m + 0 }' "$T/told")
        if [ "$best" -gt 0 ]; then awk -v need=$need -v m="$best" '$3 >= need && $2 == m { print $1 }' "$T/told" > "$T/held"; fi
        next=$(cut -d' ' -f3 "$T/questions" | sort -nu | awk -v m="$best" '$1 > m { print; exit }')
        hi=${next:-$hi}; [ "$best" -eq 0 ] || lo=$best
    done
    held=$(head -n 1 "$T/held") since=$lo
}
had_then() {   # for each line "number minutes point" of $T/questions "number point state" into $T/told: 2, it had this very version so many minutes ago; 1, another one; 0, none. 1: no answer; shy: its number, if it was not GitHub
    shy=; awk 'NR == FNR { row[FNR] = $0; next } { split(row[$1], r, " "); print $1, $2, $3, r[4], r[7], r[8] }' "$T/pool" "$T/questions" > "$T/asked"
    n=100000; : > "$T/map"
    while read -r i m p born host repo <&5; do
        at=HEAD%40%7B$m.minutes.ago%7D; [ "$m" -gt 0 ] || at=HEAD
        # Before its birthday a repository answers with its first state.
        if [ "$p" != start ]; then [ $((now - m * 60)) -gt "$born" ] || continue; elif [ "$host" = gitlab.com ]; then continue; fi
        if [ "$host" = gitlab.com ]; then id= branch=
            if [ "$p" = month ]; then pushed "$now" || { shy=$i; return 1; }; [ -n "$logged" ] || { untold=1; return 1; }; fi   # its list of pushes tells nothing
            pushed $((now - m * 60)) || { shy=$i; return 1; }; at=$logged; [ -z "$gave_up" ] || { untold=1; return 1; }; [ -n "$at" ] || continue; fi
        path=$(sed -n "${i}p" "$T/pool" | cut -d' ' -f9-)
        cut -d' ' -f4- "$(past_of)" | sort -u > "$T/folders"
        while IFS= read -r d; do n=$((n + 1)); echo "v$n $(raw "$at" "${d:+$d/}SKILL.md")"; echo "v$n $i $p" >> "$T/map"; done < "$T/folders"
    done 5< "$T/asked" > "$T/wish"
    rm -f "${T:?}"/v1*; cp "$T/wish" "$T/get"; many 20 -m 30
    bad=$(unanswered | head -n 1)
    if [ -n "$bad" ]; then
        limit=; case $bad in 4*) limit=0 ;; esac
        u=${bad##* }; host=${u%%/*}
        case $host in raw.*) host=github.com ;; *) shy=$(echo "$bad" | awk 'NR == FNR { v = $2; next } $1 == v { print $2 }' - "$T/map") ;; esac
        return 1
    fi
    while read -r v i p; do
        s=0; if [ -f "$T/$v" ]; then s=1; if cmp -s "$T/$v" "$T/want.a" || cmp -s "$T/$v" "$T/want.b"; then s=2; fi; fi
        echo "$i $p $s"
    done < "$T/map" > "$T/states"
    awk 'FILENAME == ARGV[1] { if ($3 > s[$1, $2]) s[$1, $2] = $3; next } { print $1, $3, s[$1, $3] + 0 }' "$T/states" "$T/questions" > "$T/told"
}
follow() {   # looks where the folder was before, if that can matter: only a repository older than the first one's folder can have been earlier. 0: found something, 1: nothing, 2: no answer
    found=1; seq_of "$T/pool" | claims version > "$T/v"
    while read -r i since until last <&3; do
        take "$(sed -n "${i}p" "$T/pool")"; ! grep -qxF "$host/$repo" "$T/followed" || continue
        age=$(((now - born) / 60))
        if [ -n "$b" ]; then
            [ "$(owner_of "$i")" != "$(owner_of "$b")" ] || continue
            [ $age -gt "$since_b" ] || { [ "$last" = 1 ] && [ $age -gt "$since_a" ]; } || continue
        fi
        echo "$host/$repo" >> "$T/followed"; past=$(past_of) count=$(wc -l < "$past")
        while :; do further "$wanted"; case $? in 1) break ;; 2) return 2 ;; esac; done
        [ "$(wc -l < "$past")" -eq "$count" ] || found=0
    done 3< "$T/v"
    return $found
}
seq_of() { awk '{ print NR }' "$1"; }
young_branch() {   # young_branch NUMBER STATE: a branch made anew answers with its first state too: is it younger than it seems? 1: yes, its row says so now, 2: no answer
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
first_fork() {   # if by the dates of commits a fork had this version before every proved source that is none, it is asked for its parent: some authors are found only so. 1: there is none, 2: no answer
    cp "$T/proved" "$T/pool"; clock "$T/pool" || return 2
    seq_of "$T/pool" | claims version | awk 'NR == FNR { fork[FNR] = $5 == 1; next } fork[$1] { if (!n || $2 > f) { f = $2; n = $1 } next } !any || $2 > m { m = $2; any = 1 } END { if (n && (!any || f > m)) print n }' "$T/pool" - > "$T/first"
    [ -s "$T/first" ] || return 1
    give_way "$(sed -n "$(cat "$T/first")p" "$T/pool")" || return 2
}
# Takes the fork out of $T/proved if its parent is proved, which comes there, or once had this very version and has removed the skill;
# else it stays, marked 2: it counts like any other.
give_way() {   # give_way ROW: a fork leaves the field to its parent, if that is proved. One that SKILL.md links to stays beside it. 2: no answer
    take "$1"; fork_name=$repo fork_path=$path parent=
    web "$T/page" "$(api)" || [ "$code" = 404 ] || return 2
    [ "$code" = 404 ] || json '@ stargazers_count created_at fork full_name' < "$T/page" | sed -n 's/^parent	//p' | born > "$T/part"
    [ "$code" = 404 ] || ! read -r stars born fork parent < "$T/part" || grep -qi " github.com $parent\( \|$\)" "$T/proved" "$T/similar" "$T/lost" || {
        cp "$T/muted" "$T/muted.kept"; : > "$T/muted"
        echo "0 0 $stars $born $fork 0 github.com $parent" > "$T/found"; had_it && read_ahead && sift || return 2
        ! in_the_way all || return 2
        cp "$T/muted.kept" "$T/muted"
    }
    [ -n "$parent" ] && grep -qi " github.com $parent " "$T/proved" && stays= || stays=1
    had_once=; [ -z "$parent" ] || had_once=$(grep -i " github.com $parent$" "$T/lost" | head -n 1)
    [ -z "$had_once" ] || { take "$had_once $fork_path"; proved "$wanted"; case $? in 0) stays= ;; 1) had_once= ;; 2) return 2 ;; esac; }
    R=$fork_name awk -v stays="$stays" -v mark="${had_once:+3}" '$7 == "github.com" && tolower($8) == tolower(ENVIRON["R"]) { if (!stays && !$6) next; $5 = mark ? 3 : 2 } { print }' "$T/proved" > "$T/part"; mv "$T/part" "$T/proved"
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
    { printf '%s\n' "$OWN" | sed 's/^/own /'; printf '%s\n' "$ALSO" | sed 's/^/also /'; echo moved; cat "$ITSELF/folders" 2>/dev/null; } | grep -v ' AppData/' | awk '
        $0 == "moved" { moved = 1; next } NF < 3 { next }
        { rest = $0; sub(/^[^ ]* [^ ]* /, "", rest) }
        moved { print $1 "\t" name[$2] "\t" rest; next }
        { name[$2] = rest; print $1 "\t" rest "\t" ($2 == "-" ? "-" : ENVIRON["HOME"] "/" $2) }'
}
is_here() {   # is_here FOLDER/skills: is the program on this computer? Installers of skills make the folders of programs that are not, so something else has to lie beside the skills
    for beside in "${1%/*}"/* "${1%/*}"/.[!.]*; do
        [ -e "$beside" ] || [ -L "$beside" ] || continue
        case ${beside##*/} in "${1##*/}"|.DS_Store|.localized|desktop.ini|Thumbs.db) ;; *) return 0 ;; esac
    done
    return 1
}
UNIVERSAL=Universal   # the shared folder, as if it was a program
places() {   # where a skill can be installed: "name<TAB>folder", the shared folder first, then of the programs that do not read it those that are here, each once
    printf '%s\t%s\n' "$UNIVERSAL" "$HOME/$SHARED"
    programs | while IFS='	' read -r kind name place; do [ "$kind" = also ] || ! is_here "$place" || printf '%s\t%s\n' "$name" "$place"; done | awk -F'\t' '!was[$1]++'
}
match() {   # match WORDS: which programs are meant? Into $T/meant "name", or "? word" for one that is none. A run of words is one name, the longest first; only letters and digits count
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
straight() { case $1 in "$HOME"/*) echo "$(cd "$HOME" && pwd -P)${1#"$HOME"}" ;; *) echo "$1" ;; esac; }   # the same place without the links above the home folder
in_git() {   # is it inside a git checkout?
    p=$1
    while [ -n "$p" ] && [ "$p" != / ]; do [ ! -e "$p/.git" ] || return 0; p=$(dirname "$p"); done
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
by_link() {   # is it in a checkout behind a link, or is its SKILL.md a link? Somebody develops the skill there
    [ -L "$1/SKILL.md" ] || { [ "$1" != "$2" ] && [ ! -e "$1/.git" ] && in_git "$1"; }
}
skills() {   # the names of all skills in the folders
    folders | while IFS= read -r d; do
        for f in "$d"/*/SKILL.md; do [ ! -f "$f" ] || { f=${f%/SKILL.md}; echo "${f##*/}"; }; done
    done | sort -fu
}
copy_of() {   # copy_of SKILL [own]: its first copy that nobody develops behind a link, else the first one
    folders | {
        c=
        while IFS= read -r d; do
            [ -f "$d/$1/SKILL.md" ] || continue
            r=$(real_path "$d/$1"); c=${c:-$r}
            by_link "$r" "$(straight "$d")/$1" || { echo "$r"; return 0; }
        done
        [ -n "$c" ] && [ -z "$2" ] && echo "$c"
    }
}
shown() { printf %s "$1" | tr -cs ' -~' '?' | whole; }   # a name from a repository, safe for the screen
named() { case $1 in ''|[.-]*|*[!A-Za-z0-9._-]*) return 1 ;; esac; }

# Goes over the folders: drops those that are gone, takes new ones with this very skill, leaves others alone.
look() {   # sets unasked, if there was no answer about a new one: it is asked about the next time
    unasked=; : > "$T/dir.new"; : > "$T/other.new"; folders > "$T/folders"
    while IFS= read -r d <&5; do
        t=$d/$skill
        if [ -s "$T/way" ]; then
            real=$(real_path "$d")/$skill
            if gives_way "$real" in || gives_way "$real" on; then grep -qxF "add $real" "$T/dir.new" || echo "add $real" >> "$T/dir.new"; continue; fi
        fi
        [ -e "$t" ] || [ -L "$t" ] || grep -q '^add ' "$T/dir" || continue
        real=$(real_path "$t") || continue
        was=$(grep -xF -e "ok $real" -e "new $real" -e "add $real" "$T/dir" | cut -d' ' -f1)
        [ -f "$t/SKILL.md" ] || [ "$was" = add ] || { [ -n "$was" ] && [ -d "$real/.$NAME" ]; } || continue
        ! cut -d' ' -f2- "$T/dir.new" "$T/other.new" | grep -qxF "$real" || continue
        if by_link "$real" "$(straight "$d")/$skill"; then echo "link $real" >> "$T/other.new"; continue; fi
        ours "$real"; case $? in
            0) echo "${was:-new} $real" >> "$T/dir.new" ;;
            1) echo "${its_hash:--} $real" >> "$T/other.new" ;;
            2) unasked=1 ;;
        esac
    done 5< "$T/folders"
    mv "$T/dir.new" "$T/dir"; mv "$T/other.new" "$T/other"
}
judge() {   # which copies of a skill that is not on are not from the source? Their folders into $T/strange. 1: none is from there, 2: no answer, 3: none of them can be updated, says in wrong why
    for k in $LISTS now; do : > "$T/$k"; done
    look; wrong=
    awk '$1 != "link" { sub(/^[^ ]* /, ""); print }' "$T/other" | while IFS= read -r d; do [ -e "$d/.git" ] || echo "$d"; done > "$T/strange"
    [ -z "$unasked" ] || return 2
    [ ! -s "$T/dir" ] || return 0
    [ ! -s "$T/strange" ] || return 1
    read -r h d < "$T/other" || return 1
    if [ "$h" = link ]; then wrong="$(short "$d") is a link to where somebody develops the skill, so it is left alone."
    elif git_works; then wrong="$(short "$d") is a git clone of something else than $(label)${path:+, folder $(shown "$path")}."
    else wrong="$(short "$d") is a git clone, and git is not installed."; fi
    return 3
}
ours() {   # ours FOLDER: is the skill in it the one from the source? 1: no, 2: no answer. Sets its_hash, of its SKILL.md
    [ -f "$1/SKILL.md" ] || return 0
    [ -r "$1/SKILL.md" ] || { its_hash=-; [ -n "$was" ]; return $?; }
    its_hash=$(hashes "$1/SKILL.md" | paste -sd'|' -) all=$its_hash its_hash=${its_hash%%|*}
    if [ -e "$1/.git" ]; then
        [ -z "$path" ] && git_works || return 1
        [ -z "$was" ] || return 0
        all=$(clone_git "$1" rev-parse -q --verify HEAD:SKILL.md || echo "$its_hash")
    fi
    ! grep -qE "(^| )($all) SKILL\.md$" "$T/file" "$T/old" "$T/now" || return 0
    ! grep -qxF "$its_hash $1" "$T/yes" || return 0
    # A person has edited it, or has put another skill in its place? It is the same one while most of its lines are there.
    [ -z "$was" ] || ! alike "$S/SKILL.md" "$1/SKILL.md" || return 0
    [ -z "$was" ] || ! spoilt "$1/SKILL.md" - || return 0
    [ -n "$adding" ] || ! grep -qxF "$its_hash $1" "$T/other" || return 1
    ! by_gh "$1" || return 0
    proved "$all"; case $? in 0) proof=${hit%% *}; return 0 ;; 2) return 2 ;; esac
    [ -e "$1/.git" ] && [ -n "$(remotes_there "$1")" ]   # a clone of the source is one whatever is committed on top, and the author may have rewritten the history since
}
aside_of() { echo "${1%/*}/.$NAME.${1##*/}"; }   # where a skill that gives way waits until the new one is in its place
aside_there() { [ -e "$(aside_of "$1")" ] || [ -L "$(aside_of "$1")" ]; }
only_ours() { [ ! -L "$1" ] && [ ! -e "$1/.git" ] && { [ ! -f "$1/SKILL.md" ] || spoilt "$1/SKILL.md" - || grep -qE "^[0-9]* ($(hashes "$1/SKILL.md" | paste -sd'|' -)) SKILL\.md$" "$T/file"; }; }   # only_ours FOLDER: what stood there was put aside. Is there nothing in its place but what this program has begun? A person may have put a skill of theirs there since, and nobody has agreed that this one may go
gives_way() {   # gives_way FOLDER in|out|on: is it still the one that is to give way, or has that begun?
    kind=$(D=$1 awk -v in_or_out="$2" '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p == ENVIRON["D"] && $1 == in_or_out { print $2; exit }' "$T/way")
    [ -n "$kind" ] || return 1
    if [ "$2" = on ]; then [ "$(clone_git "$1" rev-parse HEAD)" = "$kind" ]; return; fi
    if aside_there "$1"; then only_ours "$1"; return; fi
    if [ "$kind" = link ]; then [ -L "$1" ]; else [ ! -L "$1" ] && [ -f "$1/SKILL.md" ] && [ "$(hashes "$1/SKILL.md" | head -n 1)" = "$kind" ]; fi
}
alike() {   # alike OUR_LAST_SKILL.MD FILE: is more than half of it there? What every skill of the name has does not count
    awk '{ sub(/\r$/, "") } !NF || /^---$/ || /^name:/ { next } FILENAME == ARGV[1] { if (!a[$0]++) n++; next } ($0 in a) && !b[$0]++ { c++ } END { exit !(n && c * 2 > n) }' "$1" "$2" 2>/dev/null
}
room() {   # room FOLDER_OF_SKILLS: can the skill be put into it? If not, says why
    p=$1; while [ ! -e "$p" ] && [ ! -L "$p" ]; do p=$(dirname "$p"); done
    if [ ! -d "$p" ] || [ ! -w "$p" ]; then echo "$(short "$1") cannot be written to, so $skill is not there."
    elif by_link "$(real_path "$1/$skill")" "$(straight "$1")/$skill"; then echo "$(short "$1") is a link into a git checkout, so it is left alone and $skill is not there."
    else return 0; fi
    return 1
}
claim() {   # puts the skill down for the folders of $T/into where there is nothing yet: it is to be installed there
    while IFS= read -r d; do
        t=$d/$skill
        [ ! -L "$t" ] && empty "$t" && room "$d" > /dev/null || continue
        real=$(real_path "$t")   # it may be in the list still, though somebody has deleted it
        R=$real awk '{ p = $0; sub(/^[a-z]+ /, "", p) } p != ENVIRON["R"]' "$T/dir" > "$T/dir.new"; echo "add $real" >> "$T/dir.new"; mv "$T/dir.new" "$T/dir"
    done < "$T/into"
}
there() { [ -e "$1" ] || [ -L "$1" ]; }
empty() { [ ! -e "$1" ] || { [ -d "$1" ] && [ -z "$(ls -A "$1" 2>/dev/null | grep -vxF "$NOTE")" ]; }; }   # is there nothing, or an empty folder? Our note does not count

# ---- An update ----
unfit() {   # unfit LIST: why this version cannot be installed; nothing if it can
    case_blind=; [ ! -d "$ROOT/.PROGRAM" ] || case_blind=1
    awk -v blind="$case_blind" -v ours=".$NAME/" -v note="$(echo "$NOTE" | tr A-Z a-z)" '
        { p = substr($0, 49); l = tolower(p); q = "/" l "/" }
        p == "SKILL.md" { ok = 1 }
        NR > 2000 { print "it has too many files"; exit }
        $1 == "120000" { print "it has a link in it, " p; exit }
        $1 == "160000" { print "it has another repository in it, " p; exit }
        p ~ /[\\[:cntrl:]]/ || q ~ /\/\.\.?\// || q ~ /\/\// || q ~ /\/\.git\// || index(l, ours) == 1 || l == note || p ~ /^ | $/ { print "it has a file with a name that is not allowed, " p; exit }
        blind != "" && seen[l]++ { print "two of its files differ only in case, " p; exit }
        END { if (!ok) print "it has no SKILL.md" }' "$1" | head -n 1 | tr -cs ' -~\n' '?'
}
touch_of() {   # sets entry, the last commit that touched the folder there: GitHub's feed is not counted. Empty: it does not tell
    entry=; [ "$host" = github.com ] && [ -n "$commit" ] && [ -n "$there" ] || return 0   # of a whole repository the head tells it
    # Led on to another address: the repository has a new name, which has to be learnt.
    ! web "$T/feed" "github.com/$repo/commits/$commit/$(encode "$there").atom" || grep -qi '^location:' "$T/headers" || entry=$(grep -o 'Commit/[0-9a-f]\{40\}' "$T/feed" | head -n 1 | cut -d/ -f2)
}
is_skill() { grep -q '^[0-9]* [0-9a-f]* SKILL\.md$' "$1"; }   # is_skill LIST
newcomers() {   # leaves in $T/both what was not there yet when the skill was last seen in its place: another skill of the name may have been beside it all along. 1: no answer
    seen_at=${waiting_at:-$version_at} seen_in=$path; [ -z "$waiting_at" ] || seen_in=$there; : > "$T/part"
    # A host that has dropped the commit says 404 to everything.
    [ -z "$seen_at" ] || web "$T/page" "$(raw "$seen_at" "${seen_in:+$seen_in/}SKILL.md")" -I || { [ "$code" = 404 ] || { limit=; return 1; }; seen_at=; }
    [ -z "$seen_at" ] || while IFS= read -r d; do   # it was not on yet: nothing is known
        web "$T/page" "$(raw "$seen_at" "${d:+$d/}SKILL.md")" -I || { [ "$code" = 404 ] || { limit=; return 1; }; printf '%s\n' "$d" >> "$T/part"; }
    done < "$T/both"
    mv "$T/part" "$T/both"
}
moved() {   # to where has its author moved the skill? Sets there and $T/now. 1: no answer, 2: nowhere, or it may be any of several
    entry=
    # A clone is always the whole repository, wherever the skill is in it.
    [ -n "$there" ] || { cut -d' ' -f2- "$T/dir"; copy_of "$skill"; } | while IFS= read -r d; do [ ! -e "$d/.git" ] || exit 1; done || return 2
    moment '' "$T/all"; case $? in 0) ;; 1) [ -n "$cut_short" ] || return 1; return 2 ;; *) return 2 ;; esac
    f=$S/SKILL.md; [ -f "$f" ] || f=$(copy_of "$skill")/SKILL.md
    h=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/file"); [ -n "$h" ] || [ ! -f "$f" ] || h=$(hashes "$f" | paste -sd'|' -)
    # In its place after all, for the author was still pushing; the same file in a folder of its name; the same file; a folder of its name.
    R=$there awk -v h="|$h|" -v n="$skill" '
        { p = substr($0, 49); if (p !~ /(^|\/)SKILL\.md$/) next; d = p; sub(/\/?SKILL\.md$/, "", d); b = d; sub(/.*\//, "", b)
          same = index(h, "|" $2 "|"); named = (tolower(b) == tolower(n)); rank = 4 - named - 2 * (same > 0); if (d == ENVIRON["R"]) rank = 0
          if (rank < 4 && (!c || rank < best)) { best = rank; c = 0 }
          if (rank < 4 && rank == best) found[++c] = d }
        END { for (i = 1; i <= c; i++) print found[i]; exit (c && best == 3) }' "$T/all" > "$T/both" || newcomers || return 1
    # The folder may have another name than the skill. In a big collection every push would have hundreds of files read.
    [ -s "$T/both" ] || [ "$(grep -c '[ /]SKILL\.md$' "$T/all")" -gt 200 ] || { by_name free && newcomers; } || return 1
    [ "$(wc -l < "$T/both")" -eq 1 ] || return 2
    IFS= read -r there < "$T/both"
    list HEAD "$there" "$T/now"
}
learn() {   # asks what is new. 1: no answer
    error= there=${there:-$path}
    refs || case $code in 401|404) commit= ;; *) return 1 ;; esac
    entry=$touched at_first=$commit; [ "$commit" = "$head" ] || touch_of
    if [ -n "$entry" ] && [ "$entry" = "$touched" ] && ! due; then   # whatever was pushed, it was not this skill
        head=$commit; if [ -n "$waiting" ]; then waiting_at=$commit; else version_at=$commit; fi
    elif [ -z "$commit" ] || [ "$commit" != "$head" ] || due; then
        # The commit was asked for by name, and the name may be a stranger's by now.
        current "$there" "$T/now"; case $? in
            0) is_skill "$T/now" || { moved; [ $? != 1 ] || return 1; }; gone= ;;
            1) return 1 ;;
            2) moved; case $? in 0) gone= ;; 1) return 1 ;; *) gone="its author has removed it, or has moved it and it is not certain where" ;; esac ;;
            3) gone="the repository is no longer there" commit= ;;
        esac
        head=$commit touched=
        [ -n "$gone" ] || [ "$commit" != "$at_first" ] || touched=$entry
        if [ -n "$gone" ]; then waiting= refused=
        else
            v=$(version_of "$T/now")
            if [ "$v" = "$version" ]; then waiting= waiting_at= refused= version_at=$commit path=$there
            else
                [ "$v" = "$waiting" ] || { waiting=$v seen=$host_now refused=$(unfit "$T/now"); }
                ! is_skill "$T/now" || waiting_at=$commit
            fi
        fi
    fi
    checked=$(date +%Y-%m-%d)
    [ -n "$gone" ] || claim
    look; [ -z "$gone" ] || unasked=   # nobody can answer
    if [ -s "$T/dir" ]; then missing=; else missing=${missing:-$host_now}; fi
}
# Three hours short: with one check a day, a few minutes earlier than the day before, it would end a day late.
wait_ends() { echo $((seen + days * 86400 - (days > 0) * 10800)); }
due() { [ -n "$waiting" ] && [ -z "$refused" ] && [ "$host_now" -ge "$(wait_ends)" ]; }

overtaken() {   # what was put aside goes if ours is whole in its place, or if somebody has put another skill there since: that one is not touched
    while read -r in_or_out kind d <&4; do
        if aside_there "$d" && { [ -f "$d/SKILL.md" ] || ! only_ours "$d"; }; then why= again=; if let_go "$d"; then continue; fi; went_wrong "$d"; fi
        echo "$in_or_out $kind $d"
    done 4< "$T/way" > "$T/way.new"; mv "$T/way.new" "$T/way"
}
arrived() {   # arrived FOLDER: it has the version now
    set_base "$1"
    # An edited copy is known by the author's text, not by that of another edited one.
    [ -e "$1/.git" ] || { [ -f "$S/SKILL.md" ] && ! grep -qE "^[0-9]* ($(hashes "$1/SKILL.md" | paste -sd'|' -)) SKILL\.md$" "$T/file"; } || cp "$1/SKILL.md" "$S/SKILL.md" 2>/dev/null
}
settle() {   # brings the folders to the version whose time has come. 1: no answer
    overtaken; while read -r _ d; do note_over "$d"; done < "$T/dir"
    [ -s "$T/dir" ] || { save; return 0; }
    if due && [ -s "$T/now" ]; then
        cut -d' ' -f2- "$T/file" >> "$T/old"
        cp "$T/dir" "$T/dirs"; while IFS= read -r line; do has_version "$line"; done < "$T/dirs"
        prepare "$T/now" "$waiting_at" all "$there"; case $? in 1) return 1 ;; 3) save; return 0 ;; esac
        # Written down before the first file is replaced: whatever is cut short now is finished at the next start,
        # even if a newer version has come out by then.
        cp "$T/now" "$T/file" && [ "$(version_of "$T/file")" = "$waiting" ] || die "there is no room for temporary files."
        was_at=${version_at:-$proof} version=$waiting version_at=$waiting_at path=$there waiting= waiting_at=
        changed=${was_at:+$was_at...$version_at}
        sed 's/^ok /new /' "$T/dir" > "$T/dir.new"; mv "$T/dir.new" "$T/dir"
        save
    elif [ -n "$version" ] && { [ -s "$T/way" ] || grep -q -e '^new ' -e '^add ' "$T/dir"; }; then
        unfit=$refused; prepare "$T/file" "$version_at" new "$path"; case $? in 1) return 1 ;; 3) error="!$refused" refused=$unfit; save; return 0 ;; esac
    else save; return 0; fi
    n=0; : > "$T/dir.new"
    while read -r was d; do n=$((n + 1))
        still_ours || exit 0
        why= again=; gives=; if gives_way "$d" in; then gives=in; elif gives_way "$d" on; then gives=on; fi
        if [ -f "$T/plan.$n" ]; then
            if [ "$gives" = in ]; then ! swap "$d" "$T/plan.$n" || was=ok; elif place "$d" "$T/plan.$n"; then was=ok; fi
        elif [ "$was" != ok ] && [ "$gives" != in ] && [ -e "$d/.git" ]; then if pull "$d" "$gives"; then was=ok; fi; fi
        [ -z "$gives" ] || [ "$was" != ok ] || { D=$d awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p != ENVIRON["D"]' "$T/way" > "$T/part"; mv "$T/part" "$T/way"; }   # done, once and for all
        went_wrong "$d"
        echo "$was $d" >> "$T/dir.new"
        [ "$was" = ok ] || continue
        arrived "$d"
    done < "$T/dir"
    mv "$T/dir.new" "$T/dir"
    awk 'FILENAME == ARGV[1] { sub(/^[^ ]* /, ""); dir[$0]; next } { p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p in dir' "$T/dir" "$T/base" > "$T/part"; mv "$T/part" "$T/base"
    awk 'FILENAME == ARGV[1] { base[$1]; next } $1 in base' "$T/base" "$T/base_files" > "$T/part"; mv "$T/part" "$T/base_files"
    grep -q -e '^new ' -e '^add ' "$T/dir" || { : > "$T/old"; : > "$T/yes"; see_out; }
    sync
    save
}
prepare() {   # prepare LIST COMMIT all|new FOLDER_AT_THE_HOST: compares the folders with the list and downloads what differs. 1: no answer, 3: unfit
    ready "$@"; case $? in 0) return 0 ;; 3) return 3 ;; esac
    # Not what the list says: perhaps the repository has another name now, and a stranger has taken the old one.
    limit=; ! renamed || { head=; save; }; return 1
}
no_pointer() {   # no_pointer HASH: a Git LFS pointer that the folder's version had already does not come: the real file lies there, or the person has deleted it. 1: it is new in one of them
    grep " $1 " "$T/had_it" > "$T/pointers"
    while read -r in_list _ its_file; do
        grep -v "^put[0-9]* $1 " "$T/plan.$in_list" > "$T/part"; mv "$T/part" "$T/plan.$in_list"
        note "$(short "$its_file") is left as it is: its author keeps it by Git LFS, and what this program can get is only a pointer to it." > "$T/part"
        grep -qxF -f "$T/part" "$T/odd" 2>/dev/null || cat "$T/part" >> "$T/odd"
    done < "$T/pointers"
    ! cat "$T"/plan.* | grep -q "^put[0-9]* $1 "
}
went_wrong() { [ -z "$why" ] || error="${again:-!}$(echo "$1" | whole): $why"; }   # went_wrong FOLDER: "!" stands before what only the person can put right; where trying again may help, "again" is a blank
ready() {   # the same without writing anything down. What was downloaded stays in $T/got, under its hash
    sort -u "$T/old" > "$T/old.new"; mv "$T/old.new" "$T/old"
    rm -f "$T"/plan.*; mkdir -p "$T/got"; : > "$T/had_it"; list_no=0
    while read -r was d; do list_no=$((list_no + 1))
        [ "$3" != new ] || [ "$was" != ok ] || continue
        if [ -s "$T/way" ] && gives_way "$d" in; then put_off "$d" || plan "$T/nothing" "$1" > "$T/plan.$list_no"; elif [ ! -e "$d/.git" ] && [ -n "$(based "$d")" ]; then plan "$d" "$1" > "$T/plan.$list_no"; fi
    done < "$T/dir"
    cat "$T"/plan.* 2>/dev/null | grep '^put' | cut -d' ' -f2- | sort -u -k1,1 > "$T/need"
    while read -r hash file; do
        [ ! -f "$T/got/$hash" ] || continue
        # An empty file: some versions of curl make none.
        if [ $hash = e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ]; then : > "$T/got/$hash"; else echo "got/$hash $(raw "$2" "${4:+$4/}$file")"; fi
    done < "$T/need" > "$T/get"
    many 20
    while read -r hash file; do
        [ -f "$T/got/$hash" ] && [ "$(blob "$T/got/$hash")" = "$hash" ] || { rm -f "${T:?}/got/$hash"; return 1; }
        ! head -c 42 "$T/got/$hash" | grep -q '^version https://git-lfs' || no_pointer "$hash" || { refused="it has a Git LFS pointer in place of a file, $(shown "$file")"; return 3; }
    done < "$T/need"
}
# ---- What a folder had before: its base. By it an edit of the person's is told from a change of the author's ----
based() { D=$1 awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p == ENVIRON["D"] { if ($1 != "?") print $1, $2; exit }' "$T/base"; }   # based FOLDER: "version edits|all", nothing if it is not known yet. "? all" is kept until it is: the person wants the author's files
wish_over() {   # that the author's files are wanted in place of edited ones holds for the start that it was said to, and while a version waits. Was that start broken off, the person may have edited something since: that stays
    [ -n "$error$refused" ] || { [ -n "$waiting" ] && [ "$seen" != 0 ]; } || { sed -e '/^? /d' -e 's/^\([^ ]*\) all /\1 edits /' "$T/base" > "$T/part"; mv "$T/part" "$T/base"; }
}
set_base() {   # set_base FOLDER [VERSION edits|all [LIST]]: what the state says of its base; the files of the version are in LIST. Without VERSION it is not needed any more
    how_much=$3; ! grep -qxF "? all $1" "$T/base" || how_much=all
    D=$1 awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p != ENVIRON["D"]' "$T/base" > "$T/part"; [ -z "$2" ] || echo "$2 $how_much $1" >> "$T/part"; mv "$T/part" "$T/base"
    [ ! -s "$4" ] || grep -q "^$2 " "$T/base_files" || sed "s/^[^ ]*/$2/" "$4" >> "$T/base_files"
}
has_version() { [ "${1%% *}" != ok ] || [ -e "${1#ok }/.git" ] || set_base "${1#ok }" "$version" "${2:-edits}" "$T/file"; }   # has_version LINE_OF_dir [all]: a folder that is up to date has the installed version for its base
hashed() {   # hashed FOLDER: "hash file" for each name read in that is a file there. One process for all of them, but for the large ones
    rm -f "$T"/h1*; n=100000; : > "$T/large"
    while IFS= read -r f; do
        [ -f "$1/$f" ] || continue
        size=$(($(wc -c < "$1/$f" || echo 0))); n=$((n + 1))
        if [ $size -gt 1000000 ] || [ ! -r "$1/$f" ]; then echo "$(blob "$1/$f") $f" >> "$T/large"; else { printf 'blob %s\0' $size; cat "$1/$f"; } > "$T/h$n"; echo "h$n $f"; fi
    done 2>/dev/null > "$T/numbered"
    (cd "$T" && if [ -s numbered ]; then $SHA1 h1* | awk 'FILENAME == ARGV[1] { sub(/^\*/, "", $2); hash[$2] = $1; next } { f = $0; sub(/^[^ ]* /, "", f); print hash[$1], f }' - numbered; fi; cat large)
}
spoilt() {   # spoilt FILE HASH: is it empty, or nothing but zero bytes, as a sudden power-off leaves it, and the author's is not?
    [ "$2" != e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ] && [ -r "$1" ] && [ "$(tr -d '\0' < "$1" | head -c 1 | wc -c)" -eq 0 ]
}
lacks() {   # lacks FOLDER: is a file of the version not there, or empty though the author's is not?
    while read -r _ hash file; do [ -s "$1/$file" ] || [ $hash = e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 -a -f "$1/$file" ] || return 0; done < "$T/file"; return 1
}
first_look() {   # for each folder that is not known yet: what does it have? One that gives no answer is left as it is today: 1, and sets unasked
    careful= not_all=; [ -z "$waiting" ] || due || careful=1
    [ -n "$gone" ] || cp "$T/dir" "$T/dir.new"
    [ -n "$gone" ] || while read -r was its_dir <&4; do   # a file is missing or empty where nothing else is to be done: it comes again
        [ "$was" = ok ] && [ -f "$its_dir/SKILL.md" ] && [ ! -e "$its_dir/.git" ] && lacks "$its_dir" || { echo "$was $its_dir"; continue; }
        has_version "ok $its_dir"; echo "new $its_dir"
    done 4< "$T/dir.new" > "$T/dir"
    cp "$T/way" "$T/ways"; : > "$T/unsure"
    while read -r in_or_out kind its_dir <&4; do   # to give way, but nobody could compare it so far with the version that waited?
        [ $in_or_out != on ] && [ "$kind" != link ] && gives_way "$its_dir" $in_or_out && [ ! -e "$its_dir/.git" ] && [ ! -e "$(aside_of "$its_dir")" ] && ! put_off "$its_dir" || continue
        like_what "$its_dir"; case $? in
            0) [ -z "$(based "$its_dir")" ] || set_base "$its_dir"; grep -vxF "$in_or_out $kind $its_dir" "$T/way" > "$T/part"; mv "$T/part" "$T/way"; echo "$kind $its_dir" >> "$T/yes"
                D=$its_dir awk '{ p = $0; sub(/^[^ ]* /, "", p) } p != ENVIRON["D"] { print } END { print "new " ENVIRON["D"] }' "$T/dir" > "$T/part"; mv "$T/part" "$T/dir"
                grep -vxF "$kind $its_dir" "$T/other" > "$T/part"; mv "$T/part" "$T/other" ;;
            2) echo "$its_dir" >> "$T/unsure"; not_all=1 ;;
            3) echo "$its_dir" >> "$T/unsure"; [ -n "$careful" ] || { why=$uncertain again=; went_wrong "$its_dir"; } ;;
        esac
    done 4< "$T/ways"
    cp "$T/dir" "$T/dirs"
    while read -r was its_dir <&4; do
        [ $was != ok ] && [ -z "$(based "$its_dir")" ] && [ ! -e "$its_dir/.git" ] || continue
        [ -z "$careful" ] || [ -n "$version" ] || continue   # there is nothing yet that could be put there
        if [ $was = add ] || [ ! -f "$its_dir/SKILL.md" ]; then set_base "$its_dir" 0 edits; continue; fi
        what_it_has "$its_dir"; case $? in 1) not_all=1; D=$its_dir awk '{ p = $0; sub(/^[^ ]* /, "", p) } p != ENVIRON["D"]' "$T/dir" > "$T/part"; mv "$T/part" "$T/dir" ;; esac
    done 4< "$T/dirs"
    [ -z "$not_all" ] || { unasked=1; return 1; }
}
what_it_has() {   # what_it_has FOLDER: which version did somebody else put there? By SKILL.md alone nobody can tell: authors change scripts without touching it. So of the versions with this text the one is taken that has most files in common with the folder, the latest
    # of equals. A file that does not fit is asked about by itself: whatever the author ever had there is an old version (into $T/old), the rest is the person's. 1: no answer, 3: nobody can tell while a version waits
    it=$1; busy "$skill: finding out which version you have"; [ -r "$it/SKILL.md" ] || return 3
    : > "$T/its"; : > "$T/looked"; : > "$T/asked_of"; : > "$T/spans"; : > "$T/fits"; best=-1 lists=0 rows= all_read= only_like=
    texts=$(hashes "$it/SKILL.md" | paste -sd'|' -)
    if by_gh "$it" && [ -n "$gh_tree" ]; then list "$gh_tree" '' "$T/try"; case $? in 0) set_base "$it" "$(version_of "$T/try")" edits "$T/try"; return 0 ;; 1) return 1 ;; esac; fi
    bare=; ! spoilt "$it/SKILL.md" - || bare=1   # then the other files have to tell
    for listed_now in file now; do
        [ -s "$T/$listed_now" ] || continue
        [ -n "$bare" ] || grep -qE "^[0-9]* ($texts) SKILL\.md$" "$T/$listed_now" || continue
        fits_better "$T/$listed_now"
        if [ $listed_now = file ]; then [ -z "$version_at" ] || echo "$version_at $path"; elif [ -z "$careful" ] && [ -n "$waiting_at" ]; then echo "$waiting_at $there"; fi >> "$T/spans"
    done
    if [ -n "$bare" ]; then
        before || return 1
        [ -z "$old" ] || echo "$old $path" >> "$T/spans"
        [ $best -ge 0 ] || { set_base "$it" - edits; return 0; }
    fi
    if [ $best -lt 0 ]; then
        proved "$texts"; case $? in 2) return 1 ;; 1)
            like_what "$it"; case $? in 2) return 1 ;; 3) [ -z "$careful" ] || return 3; set_base "$it" - edits; return 0 ;; 1) set_base "$it" - edits; return 0 ;; esac
            texts=$(awk -v at="$at" '$2 == at { print $1; exit }' "$T/likely.all") rows=$T/likely.all only_like=1 ;;
        esac
        spans || return $?
        read -r from in < "$T/spans" || return 1
        try "$from" "$in" || return 1
        [ $best -ge 0 ] || { try "$at_text" "$in" || return 1; }   # the commit after it has removed the skill, or moved it
        [ $best -ge 0 ] || { set_base "$it" - edits; return 0; }
    fi
    names_of "$T/file"; names_of "$T/now"
    if [ -z "$bare" ] && unnamed; then   # the author may have taken a file away and left SKILL.md as it was: what was there when this text came?
        with_text=$(version_of "$T/fits"); : > "$T/try"
        if [ -z "$rows" ]; then proved "$texts"; [ $? != 2 ] || return 1; fi
        grep -E "^($texts) " "${rows:-$(past_of)}" | head -n 1 > "$T/part"
        if read -r _ at_text _ in_text < "$T/part"; then try "$at_text" "$in_text" || return 1; fi
        cut -d' ' -f2- "$T/try" >> "$T/old"
        [ ! -s "$T/try" ] || [ "$with_text" = "$(version_of "$T/try")" ] || ! unnamed || echo "$it" >> "$T/not_sure"   # one that came and went between the two
    fi
    while file=$(odd_one); [ -n "$file" ]; do
        echo "$file" >> "$T/asked_of"
        author_ever "$file"; case $? in
            0) [ -z "$from" ] || [ $lists -ge 5 ] || try "$from" "$in" || return 1 ;;
            1) [ -z "$careful" ] || return 3 ;;   # a version that still waits may have had it so
            2) return 1 ;;
        esac
    done
    # If SKILL.md is only like it, or damaged, and most of the other files were never so, the version is not found: perhaps the author has rewritten the history.
    if [ -n "$bare$only_like" ] && ! half_fits; then set_base "$it" - edits; else set_base "$it" "$(version_of "$T/fits")" edits "$T/fits"; fi
}
half_fits() {   # were at least half of the files, each counted once, ever so? Only those count that tell something: not SKILL.md, damaged and very small ones. If there are none, SKILL.md decides, unless it is damaged
    { cut -c 8- "$T/fits"; cut -c 8- "$T/file"; cut -c 8- "$T/now"; cat "$T/old"; } > "$T/known"
    awk 'FILENAME == ARGV[1] { known[$0]; next } { f = $0; sub(/^[^ ]* /, "", f); if (!(f in is)) is[f] = 0; if ($0 in known) is[f] = 1 } END { for (f in is) if (f != "SKILL.md") print is[f], f }' "$T/known" "$T/its" > "$T/part"
    telling=0 so_far=0
    while read -r was_so f; do
        [ -r "$it/$f" ] && [ "$(($(wc -c < "$it/$f")))" -ge $TELLING ] && ! spoilt "$it/$f" - || continue
        telling=$((telling + 1)) so_far=$((so_far + was_so))
    done < "$T/part"
    if [ $telling = 0 ]; then [ -z "$bare" ]; else [ $((so_far * 2)) -ge $telling ]; fi
}
unnamed() { (cd "$it" && find . -name .git -prune -o -name ".$NAME" -prune -o -type f -print 2>/dev/null) | sed 's,^\./,,' | grep -qvxF -f "$T/looked"; }   # is there a file that no list read so far names?
by_gh() {   # by_gh FOLDER: gh writes lines of its own into the file, so its hash is in no history, but these lines tell where it is from. Sets gh_tree, the hash of its folder
    e=$(record "$1" github-repo) p=$(record "$1" github-path)
    [ "$(printf %s "${e#*://}" | tr A-Z a-z)" = "$(printf %s "$host/$repo" | tr A-Z a-z)" ] && [ "${p##*/}" = "${path##*/}" ] || return 1
    gh_tree=$(record "$1" github-tree-sha); case $gh_tree in *[!0-9a-f]*) gh_tree= ;; esac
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
try() {   # try COMMIT FOLDER. 1: no answer
    lists=$((lists + 1)); list "$1" "$2" "$T/try"; case $? in 0) fits_better "$T/try" ;; 1) return 1 ;; esac
}
odd_one() {   # the first file that no version known so far had like that, and that nobody has asked about
    { cut -c 8- "$T/fits"; cut -c 8- "$T/file"; cut -c 8- "$T/now"; cat "$T/old"; } > "$T/known"
    awk 'FILENAME == ARGV[1] { known[$0]; next } FILENAME == ARGV[2] { asked[$0]; next } { f = $0; sub(/^[^ ]* /, "", f); if (!(f in n)) { n[f]; order[++k] = f } if ($0 in known) fits[f] }
        END { for (i = 1; i <= k; i++) if (!(order[i] in fits) && !(order[i] in asked) && order[i] != "SKILL.md") print order[i] }' "$T/known" "$T/asked_of" "$T/its" |
        while IFS= read -r f; do if ! spoilt "$it/$f" -; then printf '%s\n' "$f"; break; fi; done
}
spans() {   # the times at which SKILL.md had this text: "commit folder" into $T/spans, for each folder that it was in then the last commit of such a time. Sets at_text, the commit that brought the text. 1: no answer, 3: the host does not tell what need not wait
    [ -n "$rows" ] || rows=$(past_of)
    before && since=$old || return 1
    [ -n "$since" ] || since=$version_at; [ -n "$since" ] || { [ "$host" = github.com ] && [ -n "$careful" ]; } || since=HEAD
    [ -n "$careful" ] || since=HEAD
    [ -n "$since" ] || return 3
    : > "$T/young"; [ -z "$careful" ] || cat "$(past_of).young" 2>/dev/null | cut -d' ' -f1 > "$T/young"   # what still waits is not downloaded: the files are followed from before it
    awk -v texts="|$texts|" -v since="$since" 'FILENAME == ARGV[1] { young[$1]; next }
        { d = $0; sub(/^[^ ]* [^ ]* [^ ]* ?/, "", d) } $1 != "-" && index(texts, "|" $1 "|") && !(d in was) { was[d]; print ((newer == "" || newer in young) ? since : newer "%5E"), d } { newer = $2 }' "$T/young" "$rows" > "$T/more"
    at_text=$(grep -E "^($texts) " "$rows" | head -n 1 | cut -d' ' -f2)
    while read -r at in; do cut -d' ' -f2- "$T/spans" | grep -qxF "$in" || echo "$at $in"; done < "$T/more" > "$T/part"; cat "$T/part" >> "$T/spans"
}
author_ever() {   # author_ever FILE: did the author ever have it as it is in the folder? Then it is an old version, and from and in say where the last one with it is. 1: no, 2: no answer
    its_file=$1 spans_read=0
    while :; do
        tail -n +$((spans_read + 1)) "$T/spans" > "$T/spans_now"
        while read -r from in <&5; do
            start=$from newer=
            while :; do
                history "$start" "${in:+$in/}$its_file" && versions "$in" "$its_file" > "$T/more" || return 2
                found=$(F=$its_file awk 'FILENAME == ARGV[1] { h = $1; sub(/^[^ ]* /, ""); if ($0 == ENVIRON["F"]) its[h]; next } $1 in its { print $1, newer; exit } { newer = $2 }' "$T/its" "$T/more")
                if [ -n "$found" ]; then
                    F=$its_file awk '{ h = $1; f = $0; sub(/^[^ ]* /, "", f) } f == ENVIRON["F"]' "$T/its" >> "$T/old"
                    [ -z "${found#* }" ] || from=${found#* }%5E
                    return 0
                fi
                [ -n "$rest" ] && [ "$rest" != "$start" ] || break
                start=$rest
            done
        done 5< "$T/spans_now"
        # Not in this folder. Was the skill in another one before, with the same text?
        [ -z "$all_read" ] || return 1
        all_read=1 spans_read=$(($(wc -l < "$T/spans")))
        if [ -z "$rows" ]; then proved "$texts"; [ $? != 2 ] || return 2; fi
        if [ "$rows" != "$T/likely.all" ]; then past=$(past_of); until further "$texts"; result=$?; [ $result != 0 ]; do :; done; [ $result = 1 ] || return 2; fi
        spans; case $? in 1) return 2 ;; 3) return 1 ;; esac
        [ "$(wc -l < "$T/spans")" -gt $spans_read ] || return 1
    done
}

plan() {   # plan FOLDER LIST: what is to be done there; SKILL.md comes last, when what it tells of is in place. An edit of the person's stays until the author changes the file, and so does a file of their own under a name that the author brings only now: see base
    base_id=$(based "$1") how_far=${base_id#* } base_id=${base_id%% *}; base_id=${base_id:--}
    known_files "$2"
    cut -c 49- "$2" | hashed "$1" > "$T/is"
    awk -v v="$base_id" '
        FILENAME == ARGV[1] { if ($1 == v) { h = $2; sub(/^[^ ]* [^ ]* /, ""); had[$0] = h } next }
        FILENAME == ARGV[2] { h = $1; sub(/^[^ ]* /, ""); is[$0] = h; next }
        { f = substr($0, 49); print $1, $2, ((f in had) ? had[f] : "none"), ((f in is) ? is[f] : "none"), f }' "$T/base_files" "$T/is" "$2" > "$T/rows"
    while read -r mode hash was_so is_so file; do
        if [ $is_so = $hash ]; then [ $mode != 100755 ] || [ -x "$1/$file" ] || echo "run $hash $file"; continue; fi
        if [ $is_so != none ] && [ "$how_far" != all ] && ! authors "$1" "$file"; then
            case $base_id/$was_so in [!-]*/none | */$hash) continue ;; esac
        fi
        [ $was_so != $hash ] || echo "$list_no $hash $1/$file" >> "$T/had_it"
        echo "put$mode $hash $file"
    done < "$T/rows" > "$T/puts"
    while read -r hash file; do
        case /$file/ in */../*) continue ;; esac
        [ -f "$1/$file" ] && [ ! -L "$1/$file" ] && ! linked "$1" "$file" && ! listed "$1" "$file" "$2" && same "$1/$file" $hash && echo "drop $hash $file"
    done < "$T/known"
    grep -v '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"; grep '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"
}
known_files() { { cat "$T/old"; cut -d' ' -f2- "$T/base_files"; cat "$T/file" "$@" | cut -c 8-; } | sort -u > "$T/known"; }   # known_files [LIST]: whatever the author is known to have had
listed() {   # is it a file of the list, perhaps in another case on a system that does not tell them apart?
    while read -r _ _ q; do [ "$1/$2" -ef "$1/$q" ] && return 0; done < "$3"
    return 1
}
linked() {   # is there a link on the way to the file?
    p=$2; while [ "$p" != "${p%/*}" ]; do p=${p%/*}; [ ! -L "$1/$p" ] || return 0; done
    return 1
}
authors() {   # authors FOLDER THING: may it be deleted there? Only what is exactly as the author once had it, or empty, or nothing but zeros; a folder, if there is nothing else in it. See known_files
    if [ -L "$1/$2" ]; then return 1
    elif [ -d "$1/$2" ]; then find "$1/$2" ! -type d | while IFS= read -r q; do authors "$1" "${q#"$1/"}" || exit 1; done
    else spoilt "$1/$2" - || hashes "$1/$2" | { while read -r h; do ! grep -qxF "$h $2" "$T/known" || exit 0; done; exit 1; }; fi
}
place() {   # place FOLDER PLAN: all that is new goes into the working folder first, and then the list of what is to be done; from there on finish does it, now or at the next start
    stage=$1/.$NAME; why="cannot write there" again=" "
    mkdir -p "$1" 2>/dev/null || return 1
    [ -w "$1" ] || chmod u+w "$1" 2>/dev/null
    rm -rf "${stage:?}"; mkdir "$stage" 2>/dev/null || return 1
    k=0 full=; while read -r what hash file; do k=$((k + 1))
        case $what in put*) cp "$T/got/$hash" "$stage/$k" || { full=1; break; } ;; esac   # half a file may be there
        [ $what != put100755 ] || chmod +x "$stage/$k"
    done < "$2" 2>/dev/null
    if [ -n "$full" ] || ! cp "$2" "$stage/part" 2>/dev/null || ! mv "$stage/part" "$stage/plan"; then rm -rf "${stage:?}"; return 1; fi
    finish "$1"
}
can() {   # can FOLDER FILE: may anything be put there, or taken away? Says why not
    if linked "$1" "$2"; then why="$(shown "$2") is behind a link; put a folder in the place of the link, and it goes on" again=; return 1; fi
    q=$1/$2; while [ ! -d "$q" ] || [ "$q" = "$1/$2" ]; do q=${q%/*}; done
    [ -w "$q" ] || chmod u+w "$q" 2>/dev/null
    [ -w "$q" ] || { why="cannot write to $(echo "$q" | whole)"; return 1; }
}
finish() {   # finish FOLDER: does what the list in its working folder says, as far as it is not done; no host is asked. Without the list nothing had begun
    stage=$1/.$NAME why=; [ -d "$stage" ] || return 0
    if [ ! -f "$stage/plan" ]; then rm -rf "${stage:?}"; rmdir "${1:?}" 2>/dev/null; return 0; fi
    hold   # these are moments: let them pass even if the machine is shutting down
    while read -r what hash file; do can "$1" "$file" || break; done < "$stage/plan"
    known_files; what_goes "$1" > "$T/goes"
    if [ -n "$why" ] || { [ -s "$T/goes" ] && ! move_out "$1"; }; then rm -rf "${stage:?}"; release; return 1; fi
    k=0; while read -r what hash file; do k=$((k + 1)); q=$1/$file
        case $what in
            run) chmod +x "$q" ;;
            drop) same "$q" $hash || continue   # it may have been edited since
                rm -f "${q:?}"; while [ "$file" != "${file%/*}" ]; do file=${file%/*}; rmdir "${1:?}/${file:?}" 2>/dev/null || break; done ;;
            put*) [ -f "$stage/$k" ] || continue
                # What still stands in the way is the author's.
                p=$file; while [ "$p" != "${p%/*}" ]; do p=${p%/*}; [ -d "$1/$p" ] || rm -f "${1:?}/${p:?}"; done
                [ ! -d "$q" ] || rm -rf "${1:?}/${file:?}"
                { mkdir -p "$(dirname "$q")" && mv -f "$stage/$k" "$q"; } || { why="cannot replace $(shown "$file")" again=" "; break; } ;;
        esac
    done < "$stage/plan" 2>/dev/null
    [ -n "$why" ] || rm -rf "${stage:?}"
    release
    [ -z "$why" ]
}
what_goes() {   # what_goes FOLDER: what stands in the place of the files in its working folder and is not the author's now
    k=0; while read -r what hash file; do k=$((k + 1)); [ -f "$stage/$k" ] || continue
        p=$file; until there "$1/$p" || [ "$p" = "${p%/*}" ]; do p=${p%/*}; done
        there "$1/$p" && { [ "$p" = "$file" ] || [ ! -d "$1/$p" ]; } || continue
        authors "$1" "$p" || note "$p"
    done < "$stage/plan" | awk '!was[$0]++'
}

# ---- What stands in the way is moved to the computer's folder for temporary files, and a note in the skill's folder says so ----
AT_NOW="is now in " ALL_THERE="all that was there"
away_for() {   # away_for FOLDER: sets to, where the things of this folder go. 1: says why not
    [ -d "$away_to" ] || away_to=$(mktemp -d "$AWAY/$NAME-$skill-$(date +%Y-%m-%d)-XXXXXX" 2>/dev/null) || { away_to=; why="nothing can be written to $AWAY" again=" "; return 1; }
    to=${1#"$HOME/"}; to=$away_to/$(printf %s "$to" | sed 's,^[./]*,,; s,/[.]*,-,g; s,[[:blank:]],-,g')   # without the dots that would hide it from whoever looks
    k=1 first_to=$to; while there "$to"; do k=$((k + 1)) to=$first_to-$k; done
}
send_away() {   # send_away THING PLACE: whole, or not at all
    [ -L "$1" ] || [ -w "$1" ] || chmod u+w "$1" 2>/dev/null
    if ! { mkdir -p "$(dirname "$2")" && mv "$1" "$2"; }; then
        # To another disk mv copies first and then deletes. If nothing is deleted yet, half a copy goes; else all of it has been copied.
        there "$2" || return 1
        if (cd "$(dirname "$2")" && find "./${2##*/}" ! -type d) | while IFS= read -r x; do there "$1${x#"./${2##*/}"}" || exit 1; done; then rm -rf "${2:?}"; return 1; fi
        find "$1" -type d -exec chmod u+w {} +; rm -rf "${1:?}"; ! there "$1" || return 1
    fi 2>/dev/null
    find "$2" ! -type l -exec touch -a {} + 2>/dev/null; return 0   # the system clears by the last use: what is old already would be gone tomorrow
}
move_out() {   # move_out FOLDER: all that $T/goes names. First the note, so that nothing is ever moved without one. 1: something cannot be moved, says why; then all is as it was
    away_for "$1" || return 1
    rm -f "$T/note.was"; [ ! -f "$1/$NOTE" ] || cp "$1/$NOTE" "$T/note.was"
    while IFS= read -r f; do (cd "$1" && find "./$f" ! -type d 2>/dev/null); done < "$T/goes" | sed 's,^\./,,' | sort > "$T/names_there"
    names=$(ten_of "$T/names_there"); write_note "$1" "$names" "$stage" || { why="cannot write there" again=" "; return 1; }
    while IFS= read -r f; do send_away "$1/$f" "$to/$f" || { why="$(shown "$f") cannot be moved to $AWAY" again=" "; break; }; done < "$T/goes"
    [ -n "$why" ] || { printf '%s\t%s\t%s\n' "$1" "$names" "$to" >> "$T/moved"; return 0; }
    while IFS= read -r f; do ! there "$to/$f" || there "$1/$f" || mv "$to/$f" "$1/$f"; done < "$T/goes"
    [ -z "$(find "$to" ! -type d 2>/dev/null)" ] || return 1   # something is there still, and the note says so
    if [ -f "$T/note.was" ]; then cp "$T/note.was" "$1/$NOTE"; else rm -f "${1:?}/${NOTE:?}"; fi
    find "$away_to" -depth -type d -exec rmdir {} \; 2>/dev/null; return 1
}
write_note() {   # write_note FOLDER NAMES WORKING_FOLDER: what goes now, and to where, after what the note says already
    still_away "$1" > "$T/still"
    { note "Written by $NAME, for the person whose computer this is. Nothing has to be done." \
        "What stood in the way of the author's files was moved out of this folder, not deleted. It is in the computer's folder for temporary files, which the system may clear at any time: what is not there any more is gone. This note may be deleted."
        while IFS='	' read -r at names_then at_now; do note "$at: $names_then" "$AT_NOW$at_now"; done < "$T/still"
        note "$(date '+%Y-%m-%d %H:%M'): $2" "$AT_NOW$to"; } | tr '\037' ' ' > "$T/note"
    cp "$T/note" "$3/note" 2>/dev/null && mv -f "$3/note" "$1/$NOTE"
}
still_away() {   # still_away FOLDER: what its note tells of and what is still there: "time<TAB>names<TAB>place"
    [ -f "$1/$NOTE" ] || return 0
    while IFS= read -r line; do case $line in
        "$AT_NOW"*) at_now=${line#"$AT_NOW"}; (cd "$at_now" 2>/dev/null && find . ! -type d | sed 's,^\./,,' | sort) > "$T/names_there"
            [ -s "$T/names_there" ] || continue
            case $said in *": $ALL_THERE") names_then=$ALL_THERE ;; *) names_then=$(ten_of "$T/names_there") ;; esac   # a break may have come before all of them had gone
            printf '%s\t%s\t%s\n' "${said%%: *}" "$names_then" "$at_now" ;;
        *) said=$line ;;
    esac; done < "$1/$NOTE"
}
note_over() { [ ! -f "$1/$NOTE" ] || [ -n "$(still_away "$1")" ] || rm -f "${1:?}/${NOTE:?}"; }   # note_over FOLDER: is nothing that its note tells of there any more?
moved_away() { to_be_read=$(note "$3" | whole); note "Moved out of $(short "$1"): $2. Now in $to_be_read, until the system clears it."; }   # moved_away FOLDER NAMES PLACE, for people
tell_moved() {   # what this start has moved, once
    [ -s "$T/moved" ] || return 0
    while IFS='	' read -r d names_then at_now; do moved_away "$d" "$names_then" "$at_now"; done < "$T/moved"; rm -f "$T/moved"
}

swap() {   # swap FOLDER [PLAN]: the skill there gives way as a whole: it is put aside, ours comes in its place, then it goes. Without PLAN nothing comes
    begun=1; away=$(aside_of "$1")
    if [ ! -e "$away" ] && [ ! -L "$away" ]; then
        begun=
        if [ ! -L "$1" ] && [ -e "$1/.git" ]; then ! unpushed "$1" && ! tied "$1" && ! crowded "$1" "$2" || return 1; fi
        mv "$1" "$away" 2>/dev/null || { why="it cannot be replaced: nothing may be written there, or something is at work in this folder" again=" "; return 1; }
    fi
    hold
    if [ -z "$2" ] || place "$1" "$2"; then let_go "$1"
    elif [ -z "$begun" ]; then rm -rf "${1:?}"; mv "$away" "$1"; false   # nothing but ours is there yet
    else false; fi
    result=$?; release; return $result
}
crowded() {   # crowded CLONE PLAN: is a new file of the person's in the way of the version? Says in why
    why="git gives no answer about this folder, so it is left as it is"
    clone_git "$1" ls-files -o > "$T/new_ones" || return 0
    why="there are new files with unusual names in this folder, so it is left as it is"
    ! grep -q '^"' "$T/new_ones" || return 0
    if [ -n "$2" ]; then cut -d' ' -f3- "$2"; fi > "$T/names"
    f=$(awk '
        { p = tolower($0); sub(/\/$/, "", p) } FILENAME == ARGV[1] { file[p] = 1; while (sub(/\/[^\/]*$/, "", p)) folder[p] = 1; next }
        { hit = (p in file) || (p in folder); while (!hit && sub(/\/[^\/]*$/, "", p)) hit = (p in file); if (hit) { print; exit } }' "$T/new_ones" "$T/names")
    why="there is a new file of yours in the place of $(shown "$f"); move it elsewhere first"
    [ -n "$f" ] || { why=; return 1; }
}
let_go() {   # let_go FOLDER: deletes what was put aside for it. The new files of a clone come back first: they are nowhere else
    away=$(aside_of "$1")   # they do not go into a skill that somebody has put there since
    if [ -L "$away" ]; then rm -f "$away"; return; fi
    if [ -e "$away/.git" ]; then
        ! only_ours "$1" || { clone_git "$away" ls-files -o --directory; clone_git "$away" ls-files -o; } | while IFS= read -r f; do f=${f%/}   # whole folders first, then what is in those that both have
            if [ -e "$1/$f" ] || [ -L "$1/$f" ]; then continue; fi
            if [ -e "$away/$f" ] || [ -L "$away/$f" ]; then mkdir -p "$(dirname "$1/$f")" && mv "$away/$f" "$1/$f"; fi
        done
        left=$(clone_git "$away" ls-files -o) && [ -z "$left" ] || { why="new files of yours are still in $(short "$away")"; return 1; }
        mv "$away/.git" "$away/.$NAME" 2>/dev/null   # broken off from here on, it is not asked for new files any more
    fi
    rm -rf "${away:?}" 2>/dev/null || { chmod -R u+w "$away" 2>/dev/null; rm -rf "${away:?}" 2>/dev/null; } || { why="what was there before could not be deleted: $(short "$away")" again=" "; return 1; }
}
see_out() {   # what gives way with nothing in its place goes last, when ours is everywhere
    : > "$T/stay"
    while read -r in_or_out kind d <&4; do
        [ "$in_or_out" = out ] && gives_way "$d" out || { ! aside_there "$d" || echo "$in_or_out $kind $d" >> "$T/stay"; continue; }
        ! put_off "$d" || { echo "$in_or_out $kind $d" >> "$T/stay"; continue; }
        why= again= led=$(real_path "$d")
        if swap "$d"; then D=$led awk '{ p = $0; sub(/^[^ ]* /, "", p) } p != ENVIRON["D"]' "$T/other" > "$T/part"; mv "$T/part" "$T/other"
        else went_wrong "$d"; echo "$in_or_out $kind $d" >> "$T/stay"; fi
    done 4< "$T/way"
    mv "$T/stay" "$T/way"
}
git_works() {   # on a Mac without developer tools a call of git opens a window
    command -v git >/dev/null && { [ "$OS" != Darwin ] || [ "$(command -v git)" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1; }
}
git_says=/dev/null   # where git's complaints go
clone_git() {   # clone_git CLONE COMMAND…: asks this very folder's repository, whatever the environment says or lies above it. Git's index is left to the person's own git, and whether a file may be started is no edit
    in=$1; shift
    (unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY; GIT_CEILING_DIRECTORIES=$(dirname "$in") GIT_OPTIONAL_LOCKS=0 exec git -C "$in" --work-tree=. -c core.fileMode=false -c core.quotePath=false -c diff.renames=false "$@") 2>"$git_says" </dev/null
}
names_by() { clone_git "$@" | tr '\0' '\n' | sort; }   # names_by CLONE COMMAND… -z …: without -z git writes a name with a quote mark or a backslash in another way
unpushed() {   # unpushed CLONE [COMMIT]: is there something in it that is nowhere else? An edit of a file that git knows, a commit, a stash; in its submodules too. New files do not count: they stay in any case. Whatever git cannot tell counts. Says in why. COMMIT: one that is known to be published
    git_works || { why="git is not installed, so nobody can tell whether all in this folder is pushed, and it is left as it is"; return 0; }
    why="git gives no answer about this folder, so it is left as it is"
    clone_git "$1" rev-parse -q --verify 'HEAD^{commit}' >/dev/null || return 0
    ! stuck "$1" || return 0
    edits=$(clone_git "$1" status --porcelain --untracked-files=no --ignore-submodules=none) && clone_git "$1" ls-files -z -v > "$T/marked" || return 0
    why="there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first"
    # Of a file that git was told to pass over it does not say that it has been edited.
    tr '\0' '\n' < "$T/marked" | sed -n 's/^[a-zS] //p' | while IFS= read -r f; do [ ! -e "$1/$f" ] || exit 1; done || return 0
    [ -z "$edits" ] || begun_here "$1" || return 0
    ! alone "$1" $2 || return 0
    # The repository of a submodule that is not checked out now is in there too.
    parts=$(clone_git "$1" ls-files -s | sed -n 's/^160000 \([0-9a-f]*\) .*/\1/p')
    if in_there=$(git_file "$1" modules) && [ -d "$in_there" ]; then
        find "$in_there" -type f -name HEAD | while IFS= read -r f; do f=${f%/HEAD}; [ ! -d "$f/objects" ] || ! (alone "$f" $parts) || exit 1; done || return 0
    fi
    names_by "$1" ls-files -z -s | sed -n 's/^160000 \([0-9a-f]*\) [0-9]	/\1 /p' | while read -r h f; do [ ! -e "$1/$f/.git" ] || ! (unpushed "$1/$f" "$h") || exit 1; done || return 0
    why=; return 1
}
git_file() { f=$(clone_git "$1" rev-parse --git-path "$2") || return 1; case $f in /*) echo "$f" ;; *) echo "$1/$f" ;; esac; }   # git_file CLONE NAME: where git keeps it
were_there() {   # were_there CLONE: commits that are published, though no remote branch may have them now: what this program has brought, and what the remote branches had before, by their journals
    {   brought; journal "$1"
        log=$(git_file "$1" logs/HEAD) && head -n 1 "$log" 2>/dev/null | sed -n 's/^[0-9a-f]* \([0-9a-f]*\) .*	clone: from .*/\1/p'
        log=$(git_file "$1" shallow) && cat "$log" 2>/dev/null   # a clone of one commit at a tag has no remote branch
    } | sort -u
}
brought() { printf '%s\n' "${version_at:-$(noted "$skill" version_at 2>/dev/null)}" "${changed%%...*}" | grep -E '^[0-9a-f]{40,64}$'; }   # the versions that this program has brought
journal() { j=$(git_file "$1" "logs/refs/remotes${2:+/$2}") && find "$j" -type f -exec cut -d' ' -f1,2 {} \; 2>/dev/null | tr ' ' '\n' | grep -v '^0*$' | tail -n 300; }   # journal CLONE [REMOTE]: which commits its remote branches have had
CANNOT="some of its files could not be replaced: another program is using them, or they may not be changed"
by_whom() {   # by_whom CLONE COMMIT: which files are not as in HEAD, into $T/edits, and which of these are not as in this commit either, into $T/persons. 1: no answer
    clone_git "$1" rev-parse -q --verify "$2^{commit}" >/dev/null || return 1
    for k in "edits HEAD" "staged --cached HEAD" "differ $2" "staged_by --cached $2"; do
        clone_git "$1" diff -z --name-only ${k#* } -- > "$T/raw" || return 1; tr '\0' '\n' < "$T/raw" | sort > "$T/${k%% *}"
    done
    comm -12 "$T/staged" "$T/staged_by" | sort -u - "$T/differ" > "$T/others"
    sort -u "$T/edits" "$T/staged" > "$T/raw"; mv "$T/raw" "$T/edits"; comm -12 "$T/edits" "$T/others" > "$T/persons"
    # Git deletes a file before it writes the new one: whoever ended it there has left nothing, or the beginning.
    clone_git "$1" rev-parse -q --verify "refs/$NAME/$2" >/dev/null || return 0
    names_by "$1" diff -z --name-only HEAD "$2" | comm -12 - "$T/persons" > "$T/touched"; comm -12 "$T/staged" "$T/staged_by" | comm -23 "$T/touched" - > "$T/raw"
    while IFS= read -r f; do ! cut_off "$1" "$2" "$f" || printf '%s\n' "$f"; done < "$T/raw" > "$T/touched"
    comm -23 "$T/persons" "$T/touched" > "$T/raw"; mv "$T/raw" "$T/persons"
}
cut_off() {   # cut_off CLONE COMMIT FILE: is it not there, or only the beginning of what the commit has?
    [ -e "$1/$3" ] || [ -L "$1/$3" ] || return 0
    [ -f "$1/$3" ] && [ ! -L "$1/$3" ] && ! linked "$1" "$3" || return 1
    [ -s "$1/$3" ] || return 0
    clone_git "$1" cat-file --filters "$2:$3" | head -c $(($(wc -c < "$1/$3"))) | cmp -s - "$1/$3"
}
begun_here() {   # begun_here CLONE: are the edits nothing but files that this program was putting there when it was broken off?
    : > "$T/unknown"; for at_last in $version_at $(begun_at "$1"); do
        by_whom "$1" "$at_last" || continue
        if [ -s "$T/unknown" ]; then comm -12 "$T/unknown" "$T/persons" > "$T/raw"; mv "$T/raw" "$T/unknown"; else cp "$T/persons" "$T/unknown"; fi
        [ -s "$T/unknown" ] || return 0
    done
    return 1
}
begun_at() { clone_git "$1" for-each-ref --format='%(objectname)' "refs/$NAME"; }   # begun_at CLONE: the versions that it was being brought to and has not come to. The clone itself remembers them: by then the state may know of a later one only
forget_begun() { clone_git "$1" for-each-ref --format='%(refname)' "refs/$NAME" | while read -r r; do clone_git "$1" update-ref -d "$r"; done; }
take_back() {   # take_back CLONE: files that another version had brought when it was broken off, there or on the way back, are again as in HEAD; else they would pass for the person's edits. 1: not all of them, says in why
    for at_last in $(begun_at "$1"); do
        by_whom "$1" "$at_last" || continue
        comm -23 "$T/edits" "$T/persons" > "$T/ours_there"; : > "$T/not_back"
        while IFS= read -r f; do
            same_as "$1" "$at_last" "$f" || cut_off "$1" "$at_last" "$f" || continue   # one that both have taken out of git is not named, though the person has kept their own
            clone_git "$1" --literal-pathspecs reset -q HEAD -- "$f"; clone_git "$1" --literal-pathspecs checkout -q -- "$f"
            clone_git "$1" --literal-pathspecs diff --quiet HEAD -- "$f" || echo "$f" >> "$T/not_back"
        done < "$T/ours_there"
        names_by "$1" diff -z --name-only --diff-filter=A HEAD "$at_last" | while IFS= read -r f; do
            ! { same_as "$1" "$at_last" "$f" || cut_off "$1" "$at_last" "$f"; } || rm -f "$1/$f" 2>/dev/null || echo "$f" >> "$T/not_back"
        done
        [ ! -s "$T/not_back" ] || { why=$CANNOT again=" "; return 1; }
        clone_git "$1" update-ref -d "refs/$NAME/$at_last"
    done
}
same_as() { [ -f "$1/$3" ] && [ ! -L "$1/$3" ] && ! linked "$1" "$3" && [ "$(clone_git "$1" hash-object -- "$3")" = "$(clone_git "$1" rev-parse "$2:$3")" ]; }   # same_as CLONE COMMIT FILE
alone() {   # alone CLONE COMMIT…: is there a stash in its repository, or a commit that no remote branch has? One on no branch may be only in another folder that works with it. The commits given are known to be published. No answer counts as yes
    kept_in=$1; shift
    ! clone_git "$kept_in" rev-parse -q --verify refs/stash >/dev/null || return 0
    unpublished "$kept_in" anywhere HEAD $(clone_git "$kept_in" worktree list --porcelain | sed -n 's/^HEAD //p' | grep -v '^0*$') --branches $(for c in "$@"; do echo "^$c"; done) || tagged_here "$kept_in" "$@"
}
tagged_here() {   # tagged_here CLONE COMMIT…: is there a commit that only a tag has, and none that its remotes have too? They are asked only then: the author may have deleted the branch of a release
    kept_in=$1; shift
    unpublished "$kept_in" anywhere --tags $(for c in "$@"; do echo "^$c"; done) || return 1
    clone_git "$kept_in" rev-list --ignore-missing --tags --not --remotes $(were_there "$kept_in") "$@" -- > "$T/loose" || return 0
    clone_git "$kept_in" remote > "$T/remotes" || return 0
    while IFS= read -r r <&4; do from_remote "$kept_in" ls-remote --tags "$r" || return 0; done 4< "$T/remotes" > "$T/theirs"
    clone_git "$kept_in" show-ref --tags -d > "$T/tags" || return 0
    awk 'FILENAME == ARGV[1] { loose[$1]; next } FILENAME == ARGV[2] { theirs[$1]; next } $1 in loose && !($1 in theirs) { own = 1 } END { exit !own }' "$T/loose" "$T/theirs" "$T/tags"
}
from_remote() {   # from_remote CLONE COMMAND…: what needs the network, without a question or a window for a login
    (trap - HUP INT TERM; export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=false GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh} -oBatchMode=yes -oConnectTimeout=20"
    in=$1; shift; clone_git "$in" -c credential.helper= -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 "$@")
}
tied() {   # tied CLONE: are there other folders that live from its repository? Without it they would be dead. One on a drive that is not there now is locked. Says in why
    [ -d "$1/.git" ] || return 1
    others=$(clone_git "$1" worktree list --porcelain | sed -n -e 's/^worktree //p' -e 's/^locked.*/locked/p' | tail -n +2 | while IFS= read -r f; do [ "$f" != locked ] && [ ! -d "$f" ] || echo "$f"; done)
    why="other folders work with the repository in this one (git worktree), so it is left as it is until those are gone"; [ -n "$others" ] || { why=; return 1; }
}
stuck() {   # stuck CLONE: is git at work there, did it leave its lock, or is something of the person's half done? Says in why
    at_work=$(git_file "$1" index.lock); [ -z "$at_work" ] || [ ! -e "$at_work" ] || { why="git is at work in this folder, or was broken off there; if no git is running, delete $(short "$at_work")"; return 0; }
    why="a merge, rebase or the like is not finished in this folder, so it is left as it is; finish it or break it off first"
    for k in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_LOG rebase-merge rebase-apply; do
        ! { at_work=$(git_file "$1" $k) && [ -e "$at_work" ]; } || return 0
    done
    why=; return 1
}
ahead() {   # ahead CLONE: is there more of the source in it than the version that is to come? It never goes back
    clone_git "$1" merge-base --is-ancestor "$version_at" HEAD || return 1
    for r in $waiting_at $(remotes_there "$1" | sed "s,.*,refs/remotes/&/$branch,"); do
        ! both=$(clone_git "$1" merge-base HEAD "$r") || clone_git "$1" merge-base --is-ancestor "$both" "$version_at" || return 0
    done
    return 1
}
pull() {   # pull CLONE [GIVES]: a clone belongs to git: it brings the version, and what the person has edited stays, or it is refused. GIVES: an address was given, so commits of the person's that are pushed somewhere are left for the version
    git_works || { unpushed "$1"; return 1; }
    # A clone is whole at any moment of this, so this one may be broken off, even where nothing else may.
    from_remote "$1" fetch -q "$WEB$host/$repo.git" "$version_at" >/dev/null 2>&1 ||
        { why="git could not fetch the new version" again=" "; return 1; }
    clone_git "$1" ls-tree -r -z "$version_at" | tr '\0' '\n' | sed 's/^\([0-9]*\) [a-z]* \([0-9a-f]*\)	/\1 \2 /' | sort -k3 > "$T/then"
    [ "$(version_of "$T/then")" = "$version" ] || { why="git has fetched something else than the version expected" again=" "; return 1; }
    leaves_own=; [ -z "$2" ] || ! unpublished "$1" source HEAD || unpublished "$1" anywhere HEAD || leaves_own=1
    if [ -n "$leaves_own" ] && ahead "$1"; then why="you have pulled a version there that still waits, so it is left as it is until then" again=" "; return 1; fi
    if [ -n "$leaves_own" ] || ! clone_git "$1" merge-base --is-ancestor "$version_at" HEAD; then   # else it has this version, or a person has pulled a later one
        ! stuck "$1" && take_back "$1" || return 1
        came_from=$(clone_git "$1" rev-parse HEAD) from_branch=$(clone_git "$1" symbolic-ref -q --short HEAD); to_branch=$from_branch
        if ! clone_git "$1" merge-base --is-ancestor HEAD "$version_at"; then
            if [ -z "$leaves_own" ]; then
                ! unpublished "$1" source HEAD || { why="it has commits that are not in $(shown "$branch") of $(label), so it is left as it is; merge the new version into them, or give the address of the skill to go over to its version, once all that is yours is pushed"; return 1; }
                # The author has rewritten the history. Which of the two is later only the dates can tell, and it never goes back.
                [ "$(clone_git "$1" log --no-show-signature -1 --format=%ct HEAD)" -le "$(clone_git "$1" log --no-show-signature -1 --format=%ct "$version_at")" ] || return 0
            fi
            [ "$to_branch" = "$branch" ] || to_branch=   # another branch of the person's stays where it is
        fi
        f=$(changed_by_both "$1"); [ -z "$f" ] || { why="you have changed $(shown "$f") in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash"; return 1; }
        # All or nothing: else a file that could not be replaced would pass for one that the person has edited.
        clone_git "$1" update-ref "refs/$NAME/$version_at" "$version_at"
        go_to "$1" "$version_at" "$to_branch" || { said=$why may_help=$again; clone_git "$1" update-ref "refs/$NAME/$came_from" "$came_from"; ! go_to "$1" "$came_from" "$from_branch" || forget_begun "$1"; why=$said again=$may_help; return 1; }
    elif [ -n "$(begun_at "$1")" ]; then ! stuck "$1" && take_back "$1" || return 1; fi
    forget_begun "$1"
    take_along "$1"
}
go_to() {   # go_to CLONE COMMIT BRANCH: what the person has edited or added stays, and where that is not possible it is refused
    names_by "$1" diff -z --name-only HEAD "$2" > "$T/others"
    names_by "$1" ls-files -z > "$T/raw"; names_by "$1" diff -z --name-only --diff-filter=D HEAD "$2" | comm -12 - "$T/raw" > "$T/dropped"   # one that the person has taken out of git themselves stays
    # What is of that commit already, because it was broken off, is no obstacle for git once it is in its index.
    { names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/others"; names_by "$1" diff -z --name-only --diff-filter=A HEAD "$2"; } | sort -u |
        while IFS= read -r f; do ! same_as "$1" "$2" "$f" || printf '%s\n' "$f"; done > "$T/there_yet"
    while IFS= read -r f; do clone_git "$1" --literal-pathspecs reset -q "$2" -- "$f"; done < "$T/there_yet"
    if [ -n "$3" ]; then set -- "$1" "$2" -B "$3"; else set -- "$1" "$2" --detach; fi
    git_says=$T/said; clone_git "$1" checkout -q --no-overwrite-ignore "$3" ${4:+"$4"} "$2" >/dev/null || {
        git_says=/dev/null
        while IFS= read -r f; do clone_git "$1" --literal-pathspecs reset -q -- "$f"; done < "$T/there_yet"
        # Its own words: only git knows what was in its way.
        why="git cannot put the new version there: $(awk '!NF || /^Aborting/ { next } { sub(/^[a-z]*: /, "") } /^\t/ { sub(/^\t/, ""); if (++n < 6) all = all (n > 1 ? ", " : " ") $0; next } { if (n > 5) all = all " and " n - 5 " more"; all = all (n ? ". " : all == "" ? "" : " ") $0; n = 0 } END { sub(/[. ]*$/, "", all); print all }' "$T/said" | tr -d '\001-\011\013-\037\177')"; return 1; }
    git_says=/dev/null
    # Git says that all went well even if it could not replace a file or delete it.
    why=$CANNOT again=" "
    [ -z "$(names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/others")" ] || return 1
    while IFS= read -r f; do [ -z "$(clone_git "$1" --literal-pathspecs ls-files -o -- "$f")" ] || return 1; done < "$T/dropped"
    why= again=
}
changed_by_both() {   # changed_by_both CLONE: a file that the version changes and the person has edited in another way, or may have: of one that git was told to pass over it would not say so, and would write over it
    names_by "$1" diff -z --name-only HEAD "$version_at" > "$T/others"; names_by "$1" diff -z --name-only "$version_at" > "$T/differ"
    { names_by "$1" diff -z --name-only HEAD | comm -12 - "$T/differ"
      names_by "$1" ls-files -z -v | sed -n 's/^[a-zS] //p'; } | while IFS= read -r f; do { [ ! -e "$1/$f" ] && [ ! -L "$1/$f" ]; } || printf '%s\n' "$f"; done | sort -u | comm -12 - "$T/others" | head -n 1
}
take_along() {   # take_along CLONE: its own remote branch goes on to the version too, as with git pull, or its git would call what we have brought not pushed
    [ -n "$branch" ] || return 0
    for r in $(remotes_there "$1"); do
        t=refs/remotes/$r/$branch
        clone_git "$1" rev-parse -q --verify "$t" >/dev/null && ! clone_git "$1" merge-base --is-ancestor "$version_at" "$t" && clone_git "$1" update-ref --create-reflog -m "$NAME" "$t" "$version_at"
    done
    return 0
}
remotes_there() {   # remotes_there CLONE: those of its remotes that are the source
    clone_git "$1" remote | while read -r r; do
        (from="$host $repo"; understand "$(clone_git "$1" config "remote.$r.url" | as_page)" >/dev/null && alike_names "$from" "$host $repo") && echo "$r"
    done
}
source_has() {   # source_has CLONE: what the source has published for everybody: what its main branch has or had, under the name of today or of when it was cloned, and what this program has brought. Another branch is not what a version comes from
    for r in $(remotes_there "$1"); do
        main_was=$(clone_git "$1" symbolic-ref -q --short "refs/remotes/$r/HEAD")
        for b in "$branch" "${main_was#"$r/"}"; do
            [ -n "$b" ] && clone_git "$1" rev-parse -q --verify "refs/remotes/$r/$b" || continue
            journal "$1" "$r/$b"
        done
    done
    brought
}
unpublished() {   # unpublished CLONE source|anywhere REVISION…: has one of these a commit that the source does not have, or that is not known to be anywhere else? No answer counts as yes
    kept_in=$1 by_whom_known=$2; shift 2
    own=$(clone_git "$kept_in" rev-list --ignore-missing -n 1 "$@" --not $(if [ "$by_whom_known" = source ]; then source_has "$kept_in"; else echo --remotes; were_there "$kept_in"; fi) --) && [ -z "$own" ] && return 1   # "--": in the repository of a submodule HEAD is a file too
    return 0
}

renew() {   # the program itself, by the same steps
    load "$ITSELF"; host=github.com repo=$OWNER/$NAME id=$NUMBER path= days=$WAIT
    [ "$day" != "$today" ] && lock "$S" || return
    trap unlock EXIT
    refs || case $code in 401|404) commit= ;; *) return ;; esac
    if [ "$commit" != "$head" ] || due; then
        current '' "$T/now" || return
        v=$(awk -v n="$NAME.sh" 'substr($0, 49) == n { print $2 }' "$T/now")
        head=$commit
        if [ -z "$v" ] || [ "$v" = "$(blob "$SELF")" ]; then waiting=
        else [ "$v" = "$waiting" ] || waiting=$v seen=$host_now refused=; waiting_at=$commit; fi
    fi
    if due; then
        web "$T/program" "$(raw "$waiting_at" "$NAME.sh")" && [ "$(blob "$T/program")" = "$waiting" ] || return
        [ -f "$ROOT/$skill/state" ] || return   # turned off, and the program perhaps deleted
        if sound "$T/program" $VERSION; then settle_in "$T/program"; waiting=; else refused=1; fi
    fi
    [ ! -f "$ROOT/$skill/state" ] || { day=$today; save first; }
}
sound() { n=$(number "$1") && [ "$n" -ge "$(rank "${2:-0.0.0}")" ] && sh -n "$1" 2>/dev/null; }   # sound FILE [NOT_OLDER_THAN]
number() { rank "$(sed -n '1,9s/^VERSION=//p' "$1" 2>/dev/null)" | grep .; }   # of a file; nothing if it is not our program
rank() { echo "$1" | awk -F. 'NF == 3 && !/[^0-9.]/ { print $1 * 1000000 + $2 * 1000 + $3 }'; }   # 0.12.3 as a number that can be compared
settle_in() { cp "$1" "$SELF.$$" && chmod 755 "$SELF.$$" && mv -f "$SELF.$$" "$SELF"; }

# ---- The scheduler ----
schedule() {   # schedule [quiet]: at login and at noon
    minute=$(($$ % 15)) unit=$NAME.$skill   # not everybody at the same second
    if [ "$OS" = Darwin ]; then
        # Its settings show the file name of the first argument, so each skill has a link of its own to the program.
        ln -sfn "$SELF" "$S/$skill updates" && mkdir -p "$AGENTS" || return 1
        xml=$(printf %s "$S/$skill updates" | sed 's/&/\&amp;/g; s/</\&lt;/g')
        cat > "$AGENTS/$unit.plist" <<END || return 1
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$unit</string>
<key>ProgramArguments</key><array><string>$xml</string><string>run</string><string>$skill</string></array>
<key>RunAtLoad</key><true/>
<key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>$minute</integer></dict>
<key>ProcessType</key><string>Background</string>
</dict></plist>
END
        [ -z "$1" ] || return 0   # to load it anew would end this very run; the next login does it
        launchctl bootout "gui/$(id -u)/$unit" 2>/dev/null
        launchctl bootstrap "gui/$(id -u)" "$AGENTS/$unit.plist" 2>/dev/null || launchctl load -w "$AGENTS/$unit.plist" 2>/dev/null
        launchctl list "$unit" >/dev/null 2>&1
    else
        mkdir -p "$UNITS" || return 1
        cat > "$UNITS/$unit.service" <<END || return 1
[Unit]
Description=Keep the agent skill $skill up to date

[Service]
Type=oneshot
ExecStart=/bin/sh "%h/.$NAME/$NAME.sh" run $skill
StandardOutput=null
StandardError=null
SuccessExitStatus=1
END
        cat > "$UNITS/$unit.timer" <<END || return 1
[Unit]
Description=Keep the agent skill $skill up to date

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
        launchctl bootout "gui/$(id -u)/$unit" 2>/dev/null   # comes last: it ends this very run, if launchd started it
    else
        systemctl --user disable --now "$unit.timer" 2>/dev/null
        rm -f "${UNITS:?}/${unit:?}.service" "${UNITS:?}/${unit:?}.timer" "${STAMPS:?}/stamp-${unit:?}.timer"
        systemctl --user daemon-reload 2>/dev/null
    fi
    return 0
}
off() {   # off SKILL: will the scheduler not start it? If it cannot be asked, as over ssh, nothing is claimed
    if [ "$OS" = Darwin ]; then launchctl print "gui/$(id -u)" >/dev/null 2>&1 && ! launchctl print "gui/$(id -u)/$NAME.$1" >/dev/null 2>&1
    else systemctl --user is-active -q "$NAME.$1.timer" 2>/dev/null; [ $? -ge 3 ]; fi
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
        MINGW*|MSYS*|CYGWIN*) die "Windows has a script of its own. Nothing was installed. Run this instead: $(echo "powershell -c \"& ([scriptblock]::Create((irm ${WEB}raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.ps1)))${typed:+ $typed}\"" | whole)" ;;
        *) die "$OS is not supported. Nothing was installed." ;;
    esac
}
run() {   # what the scheduler calls
    skill=$1 S=$ROOT/$1 today=$(date +%Y-%m-%d)
    grep -qx "day $today" "$S/state" 2>/dev/null && exit 0
    [ -f "$S/state" ] || { [ ! -f "$S/leaving" ] || remove "$1"; exit 0; }
    PATH=$PATH:/opt/homebrew/bin:/usr/local/bin   # launchd gives a short one, and git may be there
    (renew)
    trap 'unlock; leave' EXIT
    for pause in 0 $PAUSES; do
        # Nothing is locked while it waits: a person may turn the skill off or change its settings.
        sleep "$pause"
        [ -f "$S/state" ] && lock "$S" || exit 0
        load "$S" && [ "$day" != "$today" ] || exit 0
        rm -f "${T:?}"/tree.* "${T:?}"/past.* "${T:?}"/before.* "${T:?}"/repo.* "${T:?}"/branch.* "${T:?}/likely.for"   # what was read a while ago
        if [ "$task" != $TASK ]; then schedule quiet && task=$TASK; save; fi
        wish_over; while read -r _ d; do finish "$d"; done < "$T/dir"   # what was broken off comes to its end, whether the host answers or not
        if learn && { first_look; settle; } && [ -z "$unasked" ]; then
            if [ -n "$missing" ] && [ $((host_now - missing)) -ge $MONTH ]; then mv -f "$S/state" "$S/leaving"; unschedule "$skill"; rm -rf "${S:?}"; exit 0; fi
            day=$today; save; exit 0
        fi
        error=$(why_not); save; unlock
    done
    exit 1
}
alike_names() { [ "$(printf %s "$1" | tr A-Z a-z)" = "$(printf %s "$2" | tr A-Z a-z)" ]; }
no_answer() { echo "$host:$limit" > "$T/refusal"; die "$(why_not). Nothing was changed."; }   # turn_on runs in a process of its own: whoever started it looks there
change_source() {   # the state at hand is of another source, or there is none: begins one of the new source. Leaves in $T/old.was the files of the old one, sets until_now
    if [ -n "$host" ]; then
        until_now=$(label); until_page=$([ -z "$head" ] || path=$there; way_back "$S/SKILL.md")   # where it is now, though that version may still wait
    fi
    cut -d' ' -f2- "$T/file" > "$T/old.was"; for k in add way base base_files; do : > "$T/$k.was"; done
    if [ -n "$replacing" ] && [ -n "$host" ]; then   # its folders go over to the new source, and its days stay
        was_days=$days; cat "$T/old" >> "$T/old.was";
        if [ "$until_now" = "$(host=$new_host repo=$new_repo; label)" ]; then until_now=$(source_in_full); [ -z "$id" ] || [ -z "$new_id" ] || [ "$id" = "$new_id" ] || until_now="$until_now, another repository, which has this name no longer"; fi
        : > "$T/goes_over"; begun_only; ours_so_far
        # What this program has put there it knows by its list: only that goes, and what the person has beside it stays.
        awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } FILENAME == ARGV[1] { over[$0]; next } !(p in over)' "$T/goes_over" "$T/gives" > "$T/part"; mv "$T/part" "$T/gives"
        for k in base base_files; do cp "$T/$k" "$T/$k.was"; done
    fi
    born=$created; new_skill "$skill"; created=$born S=$ROOT/$skill; cp "$T/add.was" "$T/dir"; for k in way base base_files; do cp "$T/$k.was" "$T/$k"; done
    host=$new_host repo=$new_repo path=$new_path id=$new_id days=$was_days
    [ "$until_page" != "$(address)" ] || until_page=   # the repository has another name now, and this one is somebody else's
}
none_from_there() {   # none of the copies is from the source: says whose they are, and ends
    while read -r h d; do case $h in
        link) say "$(echo "$d" | whole) is a link to where somebody develops the skill." ;;
        *) say "$(echo "$d" | whole) is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there." ;;
    esac; done < "$T/other" >&2
    [ -z "$unasked" ] || no_answer
    [ -s "$T/other" ] || die "$skill is in no folder of a known program: install it first. Nothing was changed."
    die "none of the copies of $skill is from $(label). Nothing was changed."
}
turn_on() {   # skill, host, repo, path, ref and id are set. In a process of its own: a refusal ends only this
    trap 'exit 1' HUP INT TERM
    adding=1; S=$ROOT/$skill; mkdir -p "$S" || die "cannot write to $S"
    trap 'if [ "$(readlink "$S/lock")" != $$ ]; then rmdir "$S" 2>/dev/null; elif [ -f "$S/state" ]; then unlock; else rm -rf "${S:?}"; fi' EXIT   # another start may be at work there
    i=0; until mkdir -p "$S" && lock "$S"; do i=$((i + 1)); [ $i -lt 15 ] || die "$skill is being updated right now. Try again in a few minutes."; sleep 1; done
    new_host=$host new_repo=$repo new_path=$path new_id=$id was_on= was_days=$WAIT; rm -f "$T/state.was"; [ ! -f "$S/state" ] || cp "$S/state" "$T/state.was"
    if load "$S" && alike_names "$host $repo" "$new_host $new_repo" && { [ -z "$replacing" ] || [ -z "$new_id" ] || [ "$id" = "$new_id" ]; }; then was_days=$days
        if alike_names "$path" "$new_path" || alike_names "$there" "$new_path"; then was_on=1
        else moment "$new_path" "$T/then"; case $? in
            0) is_skill "$T/then" || was_on=1 ;;
            1) [ -n "$cut_short" ] || no_answer ;;
            2) was_on=1 ;;
        esac; fi   # the address of before it was moved
    fi
    had=$version until_now=
    if [ -z "$was_on" ]; then
        change_source
    fi
    [ -z "$was_on" ] || wish_over
    days=${want_days:-$days} head= touched=
    while IFS= read -r d; do echo "$(hashes "$d/SKILL.md" | head -n 1) $d" >> "$T/yes"; done < "$T/agreed"
    if [ -n "$replacing" ]; then   # what is agreed to now takes the place of what was before
        awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } FILENAME == ARGV[1] { new[p]; next } !(p in new)' "$T/gives" "$T/way" > "$T/part"; cat "$T/part" "$T/gives" > "$T/way"
    fi
    # What is missing in a copy or was damaged is put right.
    h=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/file")
    while read -r was d; do
        if [ "$was" = ok ] && [ -f "$d/SKILL.md" ] && { [ ! -e "$d/.git" ] || same "$d/SKILL.md" "${h:--}"; }; then has_version "$was $d"; was=new; fi; echo "$was $d"
    done < "$T/dir" > "$T/dir.new"; mv "$T/dir.new" "$T/dir"
    [ -n "$id" ] && [ -n "$created" ] || about known || { [ "$code" = 404 ] || no_answer
        [ -z "$id" ] || { (id=; about || { [ "$code" != 404 ] || exit 4; exit 1; }); case $? in
            0) die "the repository that $skill is from has the name $repo no longer: another one on $host has it now. Nothing was changed." ;; 1) no_answer ;; esac; }
        die "there is no public repository $repo on $host. Nothing was changed."; }
    learn || no_answer
    [ -z "$gone" ] || die "there is no such skill at $(label)${path:+, folder $(shown "$path")}: $gone. Nothing was changed."
    case $refused in *"no SKILL.md") die "the folder $(shown "${path:-of the repository}") at $(label) has no SKILL.md, so it is no skill. Nothing was changed." ;; esac
    if [ ! -s "$T/dir" ]; then
        [ -z "$was_on" ] || [ -n "$unasked" ] || { days=$was_days; save; }   # so that status does not call it up to date
        none_from_there
    fi
    [ -n "$was_on" ] || grep -v ' SKILL\.md$' "$T/old.was" >> "$T/old"   # of the source it had until now. By its SKILL.md the next run would take a copy for ours that is left alone now
    fresh=; [ -n "$was_on" ] || [ ! -s "$T/into" ] || { [ "$command" != install ] && [ -n "$from_there" ]; } || fresh=1   # to be installed at once. If the skill is on already, the new folder gets what the others have, and what waits goes on waiting
    if [ -n "$waiting" ] && { [ -n "$fresh" ] || [ "$waiting" = "$had" ] || { [ -z "$version" ] && old_enough; }; }; then seen=0; fi   # had: it was installed before, from another folder
    # All that the network is needed for comes before anything is written down: so far a Ctrl+C changes nothing.
    busy "$skill: downloading the latest version"
    : > "$T/not_sure"; first_look || { [ ! -s "$T/into" ] && [ -s "$T/dir" ]; } || no_answer
    [ -z "$repair" ] || { while IFS= read -r d; do real_path "$d/$skill"; done < "$T/into"; cat "$T/agreed"; } | while IFS= read -r d; do   # there edited files too are replaced by the author's
        base_of_it=$(based "$d"); base_of_it=${base_of_it% *}; set_base "$d" "${base_of_it:-?}" all
    done
    late= unfit=$refused; if due && [ -s "$T/now" ]; then ready "$T/now" "$waiting_at" all "$there"; late=$? unfit=$refused; elif [ -n "$version" ]; then unfit=$refused refused=; ready "$T/file" "$version_at" new "$path"; late=$?; fi
    [ "$late" != 1 ] || [ ! -s "$T/into" ] || no_answer
    if { [ "$late" = 3 ] && [ -s "$T/into" ]; } || { [ -n "$fresh" ] && [ -n "$refused$unfit" ]; }; then die "the latest version cannot be installed: ${refused:-$unfit}. Nothing was changed."; fi
    refused=$unfit   # of the version that waits
    busy "$skill: turning updates on"
    task=$TASK; [ -f "$S/SKILL.md" ] || cp "$(head -n 1 "$T/dir" | cut -d' ' -f2-)/SKILL.md" "$S/SKILL.md" 2>/dev/null
    [ -f "$SELF" ] || die "the program was deleted meanwhile. Nothing was changed."
    hold
    save first
    schedule || {
        if [ -n "$until_now" ] && [ -n "$replacing" ]; then cp "$T/state.was" "$S/state.was" && mv -f "$S/state.was" "$S/state"; die "the scheduler refused the task. $skill stays as it was, from $until_now."; fi
        rm -rf "${S:?}"; unschedule "$skill"; die "the scheduler refused the task. $skill is not kept up to date."
    }
    in_place
    { [ "$late" != 1 ] && settle && [ -z "$unasked" ]; } || { error=$(why_not); save; }
    [ -n "$error" ] || { day=$(date +%Y-%m-%d); save; }
    release
    sort -u "$T/agreed" "$T/not_sure" > "$T/both_kinds"
    while IFS= read -r d; do ! grep -qxF "ok $d" "$T/dir" || superfluous "$d"; done < "$T/both_kinds"
    sed -n 's/^ok //p' "$T/dir" | while IFS= read -r d; do [ -e "$d/.git" ] || unlike "$d" >> "$T/odd"; done
    tell_moved >> "$T/odd"
}
NOT_AS="these files are not as the author has them"
unlike() {   # unlike FOLDER: names the files there that are not as in the version. No host is asked, and whether one was edited or damaged nobody can tell
    cut -c 49- "$T/file" | hashed "$1" > "$T/is"
    awk 'FILENAME == ARGV[1] { h = $1; sub(/^[^ ]* /, ""); is[$0] = h; next }
        { f = substr($0, 49); if (is[f] != $2) print (f in is && is[f] != "" ? "other" : "missing"), $2, f }' "$T/is" "$T/file" > "$T/rows"
    : > "$T/names_bad"
    while read -r what hash file; do case $what in
        missing) printf '%s\n' "$file" >> "$T/names_bad" ;;
        *) if spoilt "$1/$file" $hash; then printf '%s\n' "$file" >> "$T/names_bad"; else same "$1/$file" $hash || printf '%s\n' "$file"; fi ;;
    esac; done < "$T/rows" > "$T/names_of_it"
    [ ! -s "$T/names_bad" ] || note "In $(short "$1") these files are missing or empty: $(ten_of "$T/names_bad"). To have them again: $(how add "$skill")"
    [ ! -s "$T/names_of_it" ] || note "In $(short "$1") $NOT_AS, edited or damaged: $(ten_of "$T/names_of_it"). They stay until the author changes them; to have the author's now: $(how install "$(path=$there; address)" "$(echo "$1" | programs_with | head -n 1)")"
}
ten_of() { k=$(($(wc -l < "$1"))); echo "$(head -n 10 "$1" | while IFS= read -r f; do echo "$(shown "$f")"; done | awk '{ printf "%s%s", (NR > 1 ? ", " : ""), $0 }')$([ $k -le 10 ] || echo " and $((k - 10)) more")"; }   # ten_of FILE: the first ten names in it
superfluous() {   # superfluous FOLDER: names what is in it and not in the version, whole folders by their own name: a file of an older version cannot be told from one that the person or the skill has saved, a login for example
    (cd "$1" && find . -name .git -prune -o -name ".$NAME" -prune -o ! -type d -print) | sed 's,^\./,,' | grep -vxF "$NOTE" | sort | awk '
        FILENAME == ARGV[1] { p = $0; sub(/^[^ ]* [^ ]* /, "", p); own[tolower(p)]; while (sub(/\/[^\/]*$/, "", p)) folder[tolower(p)]; next }
        tolower($0) in own { next }
        { n = split($0, part, "/"); p = ""; for (i = 1; i <= n; i++) { p = p (i > 1 ? "/" : "") part[i]; if (!(tolower(p) in folder)) break }; if (i < n) p = p "/"; if (!was[p]++) print p }' "$T/file" - > "$T/more"
    [ -s "$T/more" ] || return 0
    note "In $(short "$1"), but not in this version: $(ten_of "$T/more"). Perhaps left over from an older one, perhaps something that you or the skill have saved there: delete only what you know to be left over." >> "$T/odd"
}
begun_only() {   # the agreement that a folder may give way was for the source of that time. For another one only what has begun is left, into $T/way.was, and the folders that a broken off start has begun, into $T/add.was: in one that was still to give way lies the other skill
    : > "$T/part"
    while read -r in_or_out kind d; do if [ -e "$(aside_of "$d")" ] || [ -L "$(aside_of "$d")" ]; then echo "$in_or_out $kind $d"; else echo "add $d" >> "$T/part"; fi; done < "$T/way" > "$T/way.was"
    awk 'FILENAME == ARGV[1] { not_yet[$0]; next } /^add / && !($0 in not_yet)' "$T/part" "$T/dir" > "$T/add.was"
}
lets_go() {   # lets_go FOLDER: it lies in one of the known folders, or a link leads there from one: into $T/gives. Of a link only the link goes, and that is told
    folders | while IFS= read -r f; do
        [ "$(real_path "$f/$skill")" = "$1" ] || continue
        if [ -L "$f/$skill" ]; then f=$(real_path "$f")/$skill gives="in link $f"; printf 'link\t%s\t%s\n' "$f" "$1" > "$T/part"; grep -qxF -f "$T/part" "$T/before" || cat "$T/part" >> "$T/before"
        else gives="in $(hashes "$1/SKILL.md" | head -n 1) $1"; fi
        grep -qxF "$gives" "$T/gives" || echo "$gives" >> "$T/gives"
    done
}
ours_so_far() {   # the folders of the state at hand that still have the skill of its source, as we put it there or with a few changes: into $T/agreed; clones, and links to a folder elsewhere, into $T/gives
    folders | while IFS= read -r f; do echo "$(real_path "$f")/$skill"; done > "$T/known"
    while read -r was mine_at; do
        [ -f "$mine_at/SKILL.md" ] || continue; has_version "$was $mine_at"
        if [ -e "$mine_at/.git" ]; then [ "$was" = add ] || unpushed "$mine_at" || tied "$mine_at" || lets_go "$mine_at"; continue; fi
        h=$(hashes "$mine_at/SKILL.md" | paste -sd'|' -)
        if grep -qE "(^| )($h) SKILL\.md$" "$T/file" "$T/old" || alike "$S/SKILL.md" "$mine_at/SKILL.md"; then
            # A link that waits to give way is written down by its own path.
            if [ ! -L "$mine_at" ] && grep -qxF "$mine_at" "$T/known"; then echo "$mine_at" >> "$T/agreed"; echo "$mine_at" >> "$T/goes_over"; else lets_go "$(real_path "$mine_at")"; fi
        fi
    done < "$T/dir"
}
programs_with() {   # the names of the programs whose copies of the skill lie in the folders that come in
    cat > "$T/look"
    { printf 'own\t%s\t%s\n' "$UNIVERSAL" "$HOME/$SHARED"; programs; } | while IFS='	' read -r _ name place; do
        [ ! -e "$place/$skill" ] || ! grep -qxF "$(real_path "$place/$skill")" "$T/look" || echo "$name"
    done | awk '!was[$0]++'
}
old_enough() {   # by the host's own log, were the files the same when the wait would have begun?
    [ "$days" -gt 0 ] || return 0
    older "$created" "$days" || return 1
    before && [ -n "$old" ] || return 1
    [ "$old" != "$commit" ] || return 0
    # When the whole repository was asked for, for the search, one request more serves all its skills.
    [ ! -s "$T/tree.$(printf %s "$host/$repo@HEAD" | tr / _)" ] || list "$old" '' "$T/then"
    list "$old" "$there" "$T/then" && [ "$(version_of "$T/then")" = "$waiting" ] && return 0
    [ "$there" != "$path" ] && list "$old" "$path" "$T/then" && [ "$(version_of "$T/then")" = "$waiting" ]   # moved since
}
outcome() {   # what a person wants to know about a skill, in a line
    if [ -n "$gone" ]; then echo "$gone; your copies stay as they are"
    elif off "$skill"; then echo "its task in the scheduler is switched off or gone, so nothing is updated; to turn it on again: $(how add $skill)"
    elif [ "$error" != "${error#!}" ]; then echo "not finished: ${error#!}"
    elif [ -n "$error" ]; then echo "not finished, it will be tried again by itself: ${error# }"
    elif [ -n "$missing" ]; then echo "$([ -s "$T/other" ] && echo "none of its copies can be updated" || echo "it is in no folder") now; after a month this turns itself off"
    elif [ -n "$waiting" ] && [ -n "$refused" ]; then echo "the latest version cannot be installed: $refused; waiting for the next one"
    elif [ -n "$waiting" ] && [ "$seen" = 0 ]; then echo "not finished, it will be tried again by itself: it was broken off"
    elif [ -n "$waiting" ] && [ "$(date +%s)" -ge "$(wait_ends)" ]; then echo "a new version has waited long enough and comes at the next check"
    elif [ -n "$waiting" ]; then echo "a new version waits until $(date_of "$(wait_ends)" '+%Y-%m-%d %H:%M')"
    elif grep -q -e '^new ' -e '^add ' "$T/dir"; then echo "not finished, it will be tried again by itself: it was broken off"
    else echo "up to date"; fi
}
standing() { m=$(outcome); [ "$m" != "up to date" ] || { m="the latest version is installed"; ! grep -q "$NOT_AS" "$T/odd" 2>/dev/null || m="$m, but not all its files are the author's"; }; capital "$m."; }   # the same as a sentence
# The name: a link in ~/.local/bin. If PATH has that folder, the name works at once. If not, a few lines in the file that the person's
# shell reads put it there, for new windows: only when the link is made, so that whoever takes them out does not get them back.
BEGIN="# >>> $NAME >>>" END="# <<< $NAME <<<"
in_place() {   # the first skill is on: the program stays, and gets its name
    rm -rf "${ITSELF:?}/fresh"
    [ ! -e "$LINK" ] && [ ! -L "$LINK" ] && { mkdir -p "${LINK%/*}" && ln -s "$SELF" "$LINK"; } 2>/dev/null || return 0
    case :$PATH: in *":${LINK%/*}:"*|*":${LINK%/*}/:"*) ;; *) ! make_known || : > "$T/new_name" ;; esac
}
new_name() {   # said once, when the first skill has been turned on and this window does not know the name yet
    [ -f "$T/new_name" ] || return 0
    rm -f "$T/new_name"; tell "In a new terminal window this program is called by its name: $NAME"
}
shell_file() {   # the file that the person's shell reads in every new window; nothing for a shell that is not known
    case ${SHELL##*/}:$OS in
        zsh:Darwin) echo "${ZDOTDIR:-$HOME}/.zprofile" ;;
        zsh:*) echo "${ZDOTDIR:-$HOME}/.zshrc" ;;
        bash:Darwin) for f in .bash_profile .bash_login .profile; do [ ! -e "$HOME/$f" ] && [ ! -L "$HOME/$f" ] || break; f=.bash_profile; done; echo "$HOME/$f" ;;   # a new .bash_profile beside a .profile would hide that one
        bash:*) echo "$HOME/.bashrc" ;;
        fish:*) echo "${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/$NAME.fish" ;;
    esac
}
block() {   # block FILE: our lines. If they are ever changed, take_out has to know the earlier ones too. The empty one before them stands for an end of line that the last line of the file may not have
    note "" "$BEGIN" "# These lines let the terminal find the command $NAME. \"$NAME uninstall\" takes them out."
    case $1 in
        *.fish) note 'contains -- "$HOME/.local/bin" $PATH; or set -gx PATH $PATH "$HOME/.local/bin"' ;;
        *) note 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$PATH:$HOME/.local/bin" ;; esac' ;;   # at the end: a tool of this folder must not win over the one in use
    esac
    note "$END"
}
cut_at() { dd if=/dev/null of="$1" bs=1 seek="$2" 2>/dev/null; }   # cut_at FILE BYTES: the file ends there. It stays the same file, with its mode, also behind a link
marks() { tr -d '\r' < "$1" | awk -v m="$2" '$0 == m { print NR }'; }   # marks FILE MARK: the numbers of the lines that are the mark, whatever ends them
make_known() {   # writes the lines. 1: it cannot be done, and nothing was changed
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
    ! tail -c +$((size + 1)) "$file" | cmp -s - "$T/block" || return 0
    # Half of the lines, on a full disk, would be an error in every new window.
    cut_at "$file" "$size"; [ $made = kept ] || rm -f "$file"
    return 1
}
note_profile() {   # writes down where our lines are: $made is made if the file is ours too, kept if it was there
    mkdir -p "$ITSELF" 2>/dev/null; grep -qxF -e "made $file" -e "kept $file" "$ITSELF/profile" 2>/dev/null || { echo "$made $file" >> "$ITSELF/profile"; } 2>/dev/null
}
make_unknown() {   # takes our lines out of every file that has them; where they are still, into $T/left
    : > "$T/left"; [ -f "$ITSELF/profile" ] || return 0
    while read -r made file <&4; do take_out "$made" "$file" || echo "$file" >> "$T/left"; done 4< "$ITSELF/profile"
}
take_out() {   # take_out made|kept FILE: exactly our lines. 1: they are still there
    [ -f "$2" ] || return 0
    first=$(marks "$2" "$BEGIN") last=$(marks "$2" "$END")
    if [ -n "$first" ]; then
        case $first$last in *[!0-9]*) return 1 ;; esac   # more than one: somebody has edited it
        [ -n "$last" ] && [ "$first" -lt "$last" ] && [ -w "$2" ] || return 1
        # Whatever a person has written between the marks is theirs.
        block "$2" | tail -n +2 > "$T/block"; head -n "$last" "$2" | tail -n +"$first" | cmp -s - "$T/block" || return 1
        start=0; [ "$first" = 1 ] || start=$(($(head -n $((first - 1)) "$2" | wc -c)))
        tail -n +$((last + 1)) "$2" > "$T/rest" || return 1
        # The end of line before ours came with them, unless the line there had none and something has been written below since.
        if [ $start -gt 0 ] && { [ $start = 1 ] || [ ! -s "$T/rest" ] || [ -z "$(tail -c +$((start - 1)) "$2" | head -c 1)" ]; }; then start=$((start - 1)); fi
        # What is below moves up first, and then the file is made shorter: so there is no moment at which any of it is missing, and no room is needed.
        hold; { [ ! -s "$T/rest" ] || dd if="$T/rest" of="$2" bs=1 seek=$start conv=notrunc 2>/dev/null; } && cut_at "$2" $((start + $(wc -c < "$T/rest"))); result=$?; release
        [ $result = 0 ] || return 1
    fi
    [ "$1" = made ] && [ ! -s "$2" ] && [ ! -L "$2" ] || return 0
    rm -f "$2"; case $2 in *.fish) rmdir "${2%/*}" && rmdir "${2%/conf.d/*}" ;; esac 2>/dev/null
    return 0
}
leave() {   # at the end of every start
    screen_off
    rm -rf "${T:?}"
    # Nothing was turned on at the first start: as if there was none.
    # Another one may be at work at the same time: each has its mark, and the last one clears up.
    rm -f "${ITSELF:?}/fresh/$$"
    if rmdir "$ITSELF/fresh" 2>/dev/null && [ -z "$(turned_on)" ]; then rm -rf "${ROOT:?}"; fi
}
turned_on() { for f in "$ROOT"/*/state; do [ ! -f "$f" ] || { f=${f%/state}; echo "${f##*/}"; }; done; }

capital() { echo "$(printf %.1s "$1" | tr a-z A-Z)${1#?}"; }
several() { [ "$(wc -l < "$1")" -gt 1 ]; }   # has the file several lines?
listed_in() { paste -sd, "$1" | sed 's/,/, /g'; }   # the lines of a file as people write them: a, b, c
reach() {   # is the repository there and open? Sets branch too. 1: says in wrong why not
    ! refs || return 0
    case $code in 401|404) wrong="the repository $(label) was not found, or it is closed" ;; *) wrong=$(why_not) ;; esac
    return 1
}
in_branch() {   # the folder that the address names, into path. 1: it cannot be followed, says in wrong why
    case $ref/ in "$branch"/*) path=${ref#"$branch"} ;; HEAD/*) path=${ref#HEAD} ;;
        *) wrong="this address is of another branch or of one commit, and only the main branch, $branch, is followed"; return 1 ;; esac
    path=/$path; path=${path%/SKILL.md}; while [ "$path" != "${path#/}" ]; do path=${path#/}; done
}
too_many() { wrong="$(label) has too many files to look through: give the address of the skill's own folder"; }
not_installed() { die "$1 is in no folder of a known program. Nothing was changed. To install it and keep it up to date: $(shift; how install "$@")"; }   # not_installed NAME ADDRESS [PROGRAMS]
under_another_name() {   # a skill may be installed under another name than its folder has: looks for the same file as in $T/now, now or ever. Sets skill
    tail=$path
    for skill in $(skills); do
        named "$skill" || continue
        h=$(hashes "$(copy_of "$skill")/SKILL.md" | paste -sd'|' -)
        ! grep -qE " ($h) SKILL\.md$" "$T/now" || return 0
        ! proved "$h" || return 0
    done
    path=$tail skill=; return 1
}
find_given() {   # the skill in hand at an address that a person has pasted: this very one, by what is in it, then by its name, and never another. Sets path. 1: says in wrong why not
    reach || return 1
    within=; [ -z "$ref" ] || { in_branch || return 1; within=$path; }
    moment '' "$T/all"; case $? in 0) ;; *)
        if [ -z "$cut_short" ]; then wrong=$(why_not); return 1; elif [ -z "$within" ]; then too_many; return 1; fi
        list HEAD "$within" "$T/then"; case $? in 0|2) W=$within awk '{ print substr($0, 1, 48) ENVIRON["W"] "/" substr($0, 49) }' "$T/then" > "$T/all" ;;
            *) if [ -n "$cut_short" ]; then too_many; else wrong=$(why_not); fi; return 1 ;; esac ;;
    esac
    wrong="$(label)${within:+, folder $(shown "$within"),} has no skill $skill"
    W=$within awk 'BEGIN { w = ENVIRON["W"] } { p = substr($0, 49) } w == "" || index(p, w "/") == 1' "$T/all" > "$T/part"; mv "$T/part" "$T/all"
    wanted=$(hashes "$(copy_of "$skill")/SKILL.md" | paste -sd'|' -)
    # The same file in a folder of its name; the same file; a folder of its name, the very one of the address first; any other.
    W=$within awk -v h="|$wanted|" -v n="$skill" -v top="${repo##*/}" '
        { p = substr($0, 49); if (p !~ /(^|\/)SKILL\.md$/) next; d = p; sub(/\/?SKILL\.md$/, "", d); b = d == "" ? top : d; sub(/.*\//, "", b)
          named = tolower(b) == tolower(n); same = index(h, "|" $2 "|") > 0; print (same ? 2 - named : !named ? 5 : d == ENVIRON["W"] ? 3 : 4), length(d), "/" d }' "$T/all" | sort -k1,1n -k2,2n > "$T/there"
    read -r best _ first < "$T/there" || return 1
    path=${first#/}; [ "$best" = 4 ] || [ "$best" = 5 ] || return 0
    grep "^$best " "$T/there" | cut -d' ' -f3- | sed 's,^/,,' > "$T/both"
    [ "$best" = 5 ] || several "$T/both" || return 0
    # Which of them has ever had this text?
    if [ "$best" = 4 ] || [ "$(wc -l < "$T/both")" -le 5 ]; then
        head -n 5 "$T/both" > "$T/look"
        while IFS= read -r path <&4; do proved "$wanted"; case $? in 0) return 0 ;; 2) wrong=$(why_not); return 1 ;; esac; done 4< "$T/look"
    fi
    [ "$best" = 4 ] || by_name || { wrong=$(why_not); return 1; }   # the folder may have another name than the skill
    [ -s "$T/both" ] || return 1
    ! several "$T/both" || { wrong="$(label) has $skill in several folders: $(whole < "$T/both" | paste -sd, - | sed 's/,/, /g'). Paste the address of one of them"; return 1; }
    IFS= read -r path < "$T/both"
}
add() {   # add ADDRESS|NAME
    take_up ''
    case $1 in
        *://*) wrong=$(understand "$1") || die "$wrong. Nothing was changed."; understand "$1"
            turned_on > "$T/names"; while IFS= read -r one_of_all; do put_back "$one_of_all"; done < "$T/names"   # a folder put aside is not found by its name
            name_new
            where_it_lies; case $? in 1) die "$(why_not). Nothing was changed." ;; 2) show < "$T/taken" >&2; die "$skill cannot be kept up to date from $(label). Nothing was changed." ;; esac ;;
        *)  named "$1" || die "$1 is neither the name of a skill nor an address, which begins with https://. Nothing was changed."
            take_up "$(skills | grep -ixF "$1" | head -n 1)"
            [ -n "$skill" ] || { put_back "$1"; take_up "$(skills | grep -ixF "$1" | head -n 1)"; }   # broken off half way it has no SKILL.md
            if [ -z "$skill" ]; then
                ! is_on "$1" || (S=$ROOT/$1; lock "$S" && load "$S" && { : > "$T/dir"; missing=${missing:-$(date +%s)}; save; unlock; })   # so that status does not call it up to date
                not_installed "$1" "<address of its page>"
            fi
            if [ -f "$ROOT/$skill/state" ]; then load "$ROOT/$skill"
            else find_source; case $? in 1) [ -z "$elsewhere" ] || die "$(foreign), so it cannot be kept up to date. Nothing was changed."; die "$(unknown)
Nothing was changed." ;; 2) die "$(why_not). Nothing was changed." ;; esac; fi ;;
    esac
    (turn_on; report; [ -z "$error" ] || grep -q '^ok ' "$T/dir") || exit 1   # as with install
    say "To see how it goes: $(how status)"; new_name
}
source_in_full() { echo "$(label)${path:+, folder $(shown "$path")}"; }
report() {   # what a command says when a skill is on
    say "$skill is kept up to date from $(label)$(alike_names "$there" "$new_path" || echo ", now in ${there:+folder }$(shown "${there:-the root of the repository}")"). $(standing)"
    tell_before ""; cat "$T/notes" "$T/odd" | show; left_alone ""
}
left_alone() {   # left_alone INDENT
    while read -r _ _ d; do real_path "$d"; done < "$T/way" > "$T/part"   # what is about to give way is not left alone
    while read -r h d; do ! grep -qxF "$d" "$T/part" || continue; case $h in
        link) say "$1Left alone: $(short "$d"), a link to where somebody develops the skill." ;;
        *) if [ -e "$d/.git" ] && { [ -n "$replacing" ] || ! git_works || [ -n "$(remotes_there "$d")" ]; } && { unpushed "$d" || { [ -n "$replacing" ] && tied "$d"; }; }; then say "$1Left alone: $(short "$d"). $(capital "$why")."
            else say "$1Left alone: $(short "$d"), another skill of the same name or one changed by hand."; fi ;;
    esac; done < "$T/other"
    [ -z "$until_now" ] || [ -n "$replacing" ] || ! grep -qv '^link ' "$T/other" || say "$1Until now $skill was kept up to date from $until_now. It can have one source only, so what is from there is not updated any more."
}

# ---- Installing a new skill ----
install() {   # install: the address is in target, the names of programs in programs_given
    take_up ''; everywhere= replacing=1 repair=1   # the address is the truth: whatever is in the folders of the programs named gives way to it
    match "$programs_given"; [ -z "$to_all" ] || { places | cut -f1 >> "$T/meant"; everywhere=1; }
    ! grep -q '^? ' "$T/meant" || die "there is no program $(sed -n 's/^? //p' "$T/meant" | paste -sd, - | sed 's/,/, /g'). $(on_this_computer)
Nothing was changed."
    wrong=$(understand "$target") || die "$wrong. Nothing was changed."
    understand "$target"
    busy "Checking the address"; name_new; put_back "$skill"
    example=$(how install "$(as_given)" "$(example)" ${want_days:+--safe-days $want_days})
    if [ -s "$T/meant" ]; then
        targets; survey || die "$(why_not). Nothing was changed."; cp "$T/strange" "$T/agreed"
        [ -s "$T/free" ] || { show < "$T/taken" >&2; die "$skill was not installed. Nothing was changed."; }
    elif [ -z "$asking" ]; then
        die "where to install $skill? Name the programs in the command, or start it in a terminal. $(on_this_computer)
For example: $example
To install it into all of them write --all in place of the names. Nothing was changed."
    else ask_where || return 0; fi
    if [ -n "$asking" ]; then put_on report_places || exit 1
    else (turn_on; report_places) || exit 1; say "To see how it goes: $(how status)"; fi
    new_name
}
on_this_computer() {
    note "On this computer there are:"
    places | while IFS='	' read -r name _; do if [ "$name" = "$UNIVERSAL" ]; then printf '  %-13s %s\n' "$name" "$(what_universal_is)"; else echo "  $name"; fi; done
}
what_universal_is() { echo "the folder ~/$SHARED: Codex, Cline and dozens of other programs read it"; }
example() {   # programs of this computer, in the order that teaches how to write them: one word after Universal, so that it does not read as a part of the next name; then the last one with a blank in its name
    places | cut -f1 | awk 'NR == 1 { print; next } / / { long = $0; next } word == "" { word = $0 } END { if (word != "") print word; if (long != "") print long }' | paste -sd' ' -
}
name_new() {   # the skill at the address, by one way for add and install: sets path, skill and $T/now. What may have to wait is not looked at
    reach || die "$wrong. Nothing was changed."
    if [ -n "$ref" ]; then in_branch || die "$wrong. Nothing was changed."; fi
    list HEAD "$path" "$T/now"; case $? in 1) [ -n "$cut_short" ] || die "$(why_not). Nothing was changed."; too_many; die "$wrong. Nothing was changed." ;;
        2) ! goes_by_folder || return 0; die "there is no folder $(shown "$path") at $(label). Nothing was changed." ;; esac   # the address of before it was moved
    if ! is_skill "$T/now"; then   # the page of a whole collection, perhaps of one skill
        ! goes_by_folder || return 0
        within=$path; cut -c49- "$T/now" | sed -n 's,/SKILL\.md$,,p' > "$T/names"
        [ -s "$T/names" ] || die "the folder $(shown "${path:-of the repository}") at $(label) has no SKILL.md, so it is no skill. Nothing was changed."
        if [ "$command" = add ] && several "$T/names"; then   # the one that is installed
            skills > "$T/mine"; while IFS= read -r p; do ! grep -qxF "${p##*/}" "$T/mine" || echo "$p"; done < "$T/names" > "$T/both"
            [ "$(wc -l < "$T/both")" -ne 1 ] || cp "$T/both" "$T/names"
        fi
        ! several "$T/names" || die "there is not one skill there, but $(wc -l < "$T/names" | tr -d ' '): $(head -n 20 "$T/names" | whole | paste -sd, - | sed 's/,/, /g'). Give the address of the skill's own folder. Nothing was changed."
        read -r path < "$T/names"; path=${within:+$within/}$path
        list HEAD "$path" "$T/now" || die "$(why_not). Nothing was changed."
    fi
    # One that is on from there has a name already, and its latest version may have to wait.
    on_from || die "$(why_not). Nothing was changed."
    [ -z "$skill" ] || return 0
    folder_name=${path##*/}; folder_name=${folder_name:-${repo##*/}}
    if [ "$command" = add ]; then   # a copy from there waits for its versions too: it is looked for by what is known of it
        ! goes_by_folder || return 0
        ! under_another_name || return 0
    else refused=$(unfit "$T/now"); [ -z "$refused" ] || die "this skill cannot be installed: $refused. Nothing was changed."; fi
    # Nothing is from there, so it is about to be installed: its latest version may be looked at.
    web "$T/skill.md" "$(raw "$commit" "${path:+$path/}SKILL.md")" || die "$(why_not). Nothing was changed."
    own_name=$(inner_name "$T/skill.md"); named "$own_name" || own_name=$folder_name
    named "$own_name" || die "the name $(shown "$own_name") has characters that are not allowed. Nothing was changed."
    skill=$own_name
    [ -z "$(copy_of "$skill")" ] || return 0
    if [ "$command" = install ]; then under_another_name || skill=$own_name
    else
        ! named "$folder_name" || [ -z "$(copy_of "$folder_name")" ] || { skill=$folder_name; return 0; }
        not_installed "$own_name" "$(as_given)" "$(example)"
    fi
}
goes_by_folder() {   # for add: is there a copy from there under the name of the folder at the address? Into skill
    skill=${path##*/}; skill=${skill:-${repo##*/}}
    [ "$command" = add ] && named "$skill" && [ -n "$(copy_of "$skill")" ] && {
        ! on_from_here || return 0
        ! grep -qE " ($(hashes "$(copy_of "$skill")/SKILL.md" | paste -sd'|' -)) SKILL\.md$" "$T/now" || return 0
        judge; case $? in 0) return 0 ;; 2) die "$(why_not). Nothing was changed." ;; esac; }
    skill=; return 1
}
on_from() {   # the skill that is on from this very folder, into skill; empty if there is none. 1: no answer
    skill= renamed_ones=
    for n in $(turned_on); do
        [ "$(noted "$n" host)" = "$host" ] && { noted "$n" path; noted "$n" there; } | grep -qixF -e "$path" || continue
        if alike_names "$(noted "$n" repo)" "$repo"; then
            about known || return 1   # one made anew under the old name is another source
            [ "$(noted "$n" id)" != "$id" ] || { skill=$n repo=$(noted "$n" repo); return 0; }
            continue
        fi
        renamed_ones="$renamed_ones $n"
    done
    [ -n "$renamed_ones" ] || return 0
    # The same folder of a repository with another name: it may be the same one, renamed. Its number tells.
    asked_for=$repo; about known || return 1
    for n in $renamed_ones; do [ "$(noted "$n" id)" != "$id" ] || { skill=$n repo=$(noted "$n" repo); return 0; }; done
    repo=$asked_for
}
noted() { sed -n "s/^$2 //p" "$ROOT/$1/state"; }   # noted SKILL KEY: from its state, without loading it over the skill in hand
targets() {   # the folders of the programs of $T/meant into $T/into, "name<TAB>folder" into $T/named_for, what is to be told of them into $T/notes, and into $T/copies "own|none|all<TAB>name<TAB>folder", where they have the skill beside the shared folder that they read. everywhere: all programs are meant
    programs > "$T/programs"; : > "$T/into"; : > "$T/named_for"; : > "$T/notes"; : > "$T/copies"
    awk '!was[$0]++' "$T/meant" > "$T/part"; mv "$T/part" "$T/meant"
    while IFS= read -r meant <&4; do
        N=$meant awk -F'\t' '$2 == ENVIRON["N"]' "$T/programs" > "$T/of_it"
        grep '^own' "$T/of_it" | cut -f3 > "$T/own_ones"
        cut -f3 "$T/of_it" | while IFS= read -r place; do ! is_here "$place" || printf '%s\n' "$place"; done > "$T/here"
        has=none; [ ! -s "$T/own_ones" ] || has=own
        copies_beside $has < "$T/of_it"
        if [ $has = none ]; then
            ! N=$meant awk -F'\t' '$2 == ENVIRON["N"] { found = 1 } END { exit !found }' "$T/copies" || continue   # survey says whose that copy is, and what follows from it
            printf '%s\n' "$HOME/$SHARED" > "$T/part"
            [ "$meant" = "$UNIVERSAL" ] || { grep -q "$TAB-$" "$T/of_it" || [ -s "$T/here" ] || note "$meant was not found on this computer."; reads_shared "$meant"; } >> "$T/notes"
            meant=$UNIVERSAL
        elif grep -xFf "$T/own_ones" "$T/here" > "$T/part"; then :
        else head -n 1 "$T/own_ones" > "$T/part"; note "$meant was not found on this computer. The skill is there for it all the same, in $(short "$(cat "$T/part")")." >> "$T/notes"; fi
        while IFS= read -r place; do goes_into "$meant" "$place"; done < "$T/part"
    done 4< "$T/meant"
    [ -z "$everywhere" ] || copies_beside all < "$T/programs"
}
reads_shared() { note "$1 reads the universal folder, so the skill has no copy of its own there."; }
no_skill() { note "$(short "$1") is there, but has no SKILL.md: left alone."; }
goes_into() { grep -qxF "$2" "$T/into" || { printf '%s\n' "$2" >> "$T/into"; printf '%s\t%s\n' "$1" "$2" >> "$T/named_for"; }; }   # goes_into PROGRAM FOLDER
copies_beside() {   # copies_beside own|none|all: of the programs that come in
    while IFS='	' read -r kind name place; do
        if [ "$kind" = also ] && [ ! -f "$place/$skill/SKILL.md" ] && { [ -L "$place/$skill" ] || ! empty "$place/$skill"; }; then no_skill "$place/$skill" > "$T/part"; grep -qxF -f "$T/part" "$T/notes" || cat "$T/part" >> "$T/notes"; fi
        [ "$kind" != also ] || [ ! -f "$place/$skill/SKILL.md" ] || cut -f3 "$T/copies" | grep -qxF "$place" || printf '%s\t%s\t%s\n' "$1" "$name" "$place" >> "$T/copies"
    done
}
survey() {   # what is in the folders of $T/into already? Those that ours can go into, into $T/free. Another skill's copy gives way as a whole: into $T/gives, as the state's way has it. A copy of this one that somebody has edited, into $T/strange. Why the rest is left alone, into $T/taken, and into $T/odd what left_alone does not know. What is to be said of what was there, into $T/before. from_there: a copy from the source is here already. 1: no answer
    (   # what is known of the skill, if it is on from the same source; turn_on reads it anew
        was_at="$host $repo"; was_in=$path; S=$ROOT/$skill; cp "$T/now" "$T/now.was"; now_host=$host now_repo=$repo now_id=$id
        load "$S" && alike_names "$host $repo" "$was_at" && { [ -z "$now_id" ] || [ "$id" = "$now_id" ]; } || {
            begun_only; for k in $LISTS now; do : > "$T/$k"; done; [ -z "$replacing" ] || { cp "$T/add.was" "$T/dir"; cp "$T/way.was" "$T/way"; }   # what a broken off start has begun is ours
        }
        mv "$T/now.was" "$T/now"; host=$now_host repo=$now_repo path=$was_in id=$now_id adding=1; look; [ -z "$unasked" ]
    ) || return 1
    for k in free strange taken odd gives outs; do : > "$T/$k"; done
    from_there=; ! grep -q -e '^ok ' -e '^new ' "$T/dir" || from_there=1
    text_of_it || return 1
    folders | while IFS= read -r d; do echo "$(real_path "$d")/$skill"; done > "$T/known"
    while IFS='	' read -r has name place <&4; do
        real=$(real_path "$place/$skill")
        in_dir "$real" || edited "$real"; same_one=$?; [ $same_one != 2 ] || return 1
        if [ $same_one = 3 ]; then note "$(short "$place/$skill"): $uncertain." >> "$T/odd"
        elif [ $same_one = 0 ]; then   # this very skill: that copy is meant. With another one in the shared folder it would show twice, so what is there is brought to the same
            [ $has = all ] && ! is_here "$place" || goes_into "$name" "$place"   # all are those that are on this computer
            [ $has != none ] || [ ! -f "$HOME/$SHARED/$skill/SKILL.md" ] || goes_into "$UNIVERSAL" "$HOME/$SHARED"
        else
            [ $has != none ] || goes_into "$UNIVERSAL" "$HOME/$SHARED"
            printf '%s\t%s\t%s\n' $has "$name" "$place" >> "$T/outs"
        fi
    done 4< "$T/copies"
    while IFS= read -r d; do echo "$(real_path "$d")/$skill"; done < "$T/into" > "$T/meant_at"
    while IFS= read -r place <&4; do
        t=$place/$skill
        if [ -s "$T/way" ] && gives_way "$(real_path "$place")/$skill" in; then echo "$place" >> "$T/free"; continue; fi
        if empty "$t" && [ ! -L "$t" ]; then
            if room "$place" >> "$T/odd"; then echo "$place" >> "$T/free"; fi; continue
        fi
        real=$(real_path "$t")
        if leads_out "$t" "$real"; then yields in "$place" && echo "$place" >> "$T/free"
        elif in_dir "$real"; then
            echo "$place" >> "$T/free"
            if [ -n "$replacing" ] && [ -e "$real/.git" ] && unpublished "$real" source HEAD && ! unpublished "$real" anywhere HEAD; then echo "on $(clone_git "$real" rev-parse HEAD) $real" >> "$T/gives"; fi
        elif [ ! -f "$t/SKILL.md" ]; then no_skill "$t" >> "$T/odd"
        else
            edited "$real"; case $? in
                0) echo "$real" >> "$T/strange"; echo "$place" >> "$T/free" ;;
                1) ! yields in "$place" || echo "$place" >> "$T/free" ;;
                3) note "$(short "$t"): $uncertain." >> "$T/taken" ;;
                *) return 1 ;;   # no answer is not a no: then nothing gives way
            esac
        fi
    done 4< "$T/into"
    # The other skill in a program's second folder goes only if ours has a place that this program shows.
    while IFS='	' read -r has name place <&4; do
        { if [ $has = own ]; then N=$name awk -F'\t' '$1 == ENVIRON["N"] { print $2 }' "$T/named_for"; else echo "$HOME/$SHARED"; fi; } | grep -qxF -f "$T/free" || continue
        [ $has = own ] || reads_shared "$name" >> "$T/notes"
        [ "$(real_path "$place/$skill")" = "$(real_path "$HOME/$SHARED/$skill")" ] || yields out "$place" || :
    done 4< "$T/outs"
    cat "$T/odd" >> "$T/taken"
    what_was_there
}
in_dir() { grep -E '^(ok|new|add) ' "$T/dir" | cut -d' ' -f2- | grep -qxF "$1"; }   # in_dir FOLDER: is it one of ours?
leads_out() {   # leads_out PLACE REAL: is it a link that has to go, so that the skill can be kept up to date there? One to a copy in a known folder stays, if there is one, and one to a clone of this very repository, which git updates
    [ -L "$1" ] || return 1
    [ -e "$2" ] && grep -qxF "$2" "$T/known" && return 1
    ! { [ -z "$path" ] && [ -e "$2/.git" ] && in_dir "$2" && [ -n "$(remotes_there "$2")" ]; }
}
older_ones() {   # every text that SKILL.md has had, one of each, the newest first: into $T/likely, "hash commit seconds folder". careful: only what need not wait, for nothing else may be downloaded, not even to compare it. 1: no answer, 3: there may be more, says in uncertain why
    [ "$(cat "$T/likely.for" 2>/dev/null)" != "$host/$repo/$path $careful" ] || return 0
    rm -f "$T/likely.for" "$T"/like.*; : > "$T/likely.all"; known=
    if [ -z "$careful" ]; then read_all HEAD "$path" || return 1
    else
        kept=$days; [ -n "$days$want_days" ] || ! on_from_here || days=$(noted "$skill" days); before; result=$?; days=$kept; [ $result = 0 ] || return 1
        since=; ! on_from_here || since=$(noted "$skill" version_at)
        [ -z "$old" ] || read_all "$old" "$path" || return 1
        [ -z "$since" ] || read_all "$since" "$(noted "$skill" path)" || return 1
        uncertain="$(label) does not tell yet how old its versions are, so it is not certain whether what lies there is a changed copy of one of them"
        if [ -z "$old$since" ]; then   # the host does not tell how old they are. What is older than a copy at hand need not wait, but GitHub gives no hash without the file
            [ "$host" != github.com ] || return 3
            known=$(while read -r was d; do [ "$was" = add ] || hashes "$d/SKILL.md" 2>/dev/null; done < "$T/dir" | paste -sd'|' -)
            [ -n "$known" ] || return 3
            read_all HEAD "$path" || return 1
        fi
    fi
    [ ! -f "$T/past.like.cut" ] || { uncertain="$(label) has too many files to see where the skill was before, so it is not certain whether what lies there is a changed copy of it; move it elsewhere first"; return 3; }
    awk -v careful="$known" '$1 == "-" { next } careful != "" { if (!index("|" careful "|", "|" $1 "|")) next; careful = "" } !was[$1]++' "$T/likely.all" > "$T/likely"
    [ -z "$careful" ] || [ -s "$T/likely" ] || return 3
    echo "$host/$repo/$path $careful" > "$T/likely.for"
}
read_all() {   # read_all COMMIT FOLDER: the whole history from there on, to the end of $T/likely.all. 1: no answer
    past=$T/past.like; : > "$past"; rm -f "$past.first" "$past.cut"; echo "- $1 $2" > "$past.next"
    until further none; result=$?; [ $result != 0 ]; do :; done
    [ $result = 1 ] || return 1
    cat "$past" >> "$T/likely.all"
}
like_what() {   # like_what FOLDER: which version is its SKILL.md most like? More than half of that version has to be there. Sets at and in, commit and folder. 1: none, 2: no answer, 3: nobody can tell, says in uncertain why
    whose=$1; [ -r "$whose/SKILL.md" ] || { uncertain="its SKILL.md cannot be read, so it is not certain whose it is"; return 3; }
    older_ones; case $? in 1) return 2 ;; 3) return 3 ;; esac
    total=$(($(wc -l < "$T/likely"))) from_line=0; echo 0 > "$T/most"
    while [ $from_line -lt $total ]; do
        row_no=$from_line; : > "$T/get"; set --
        sed -n "$((from_line + 1)),$((from_line + 40))p" "$T/likely" > "$T/part"
        while read -r _ at _ in; do row_no=$((row_no + 1)); set -- "$@" "like.$row_no"; [ -f "$T/like.$row_no" ] || echo "like.$row_no $(raw "$at" "${in:+$in/}SKILL.md")" >> "$T/get"; done < "$T/part"
        many 20; for f in "$@"; do [ -f "$T/$f" ] || return 2; done
        (cd "$T" && awk 'FILENAME == ARGV[1] { best = $1; k = $2; next } { sub(/\r$/, "") } !NF || /^---$/ || /^name:/ { next } FILENAME == ARGV[2] { if (!a[$0]++) n++; next } !b[FILENAME, $0]++ { m[FILENAME]++; if ($0 in a) c[FILENAME]++ }
            END { for (i = 3; i < ARGC; i++) { f = ARGV[i]; if (2 * c[f] > m[f] && (v = c[f] / (n + m[f])) > best) { best = v; k = substr(f, 6) } } print best + 0, k }' most "$whose/SKILL.md" "$@" 2>/dev/null) > "$T/part" || return 2
        mv "$T/part" "$T/most"; from_line=$((from_line + 40))
    done
    read -r _ row_no < "$T/most"; [ -n "$row_no" ] || return 1
    sed -n "${row_no}p" "$T/likely" > "$T/part"; read -r _ at _ in < "$T/part"
}
text_of_it() {   # a SKILL.md of this skill into $T/skill.md, to know by it an edited copy: of a copy from there, else the latest one, which will be installed at once then. 1: no answer
    [ -n "$replacing" ] && [ ! -s "$T/skill.md" ] && ! on_from_here || return 0
    while read -r was d; do if [ "$was" != add ] && cp "$d/SKILL.md" "$T/skill.md" 2>/dev/null; then return 0; fi; done < "$T/dir"
    web "$T/skill.md" "$(raw "$commit" "${path:+$path/}SKILL.md")"
}
what_was_there() {   # for the answer: whose were the copies that give way, as far as it is written down here? Into $T/before "from<TAB>source<TAB>address", or "none<TAB>folder" if nobody knows; also "link<TAB>place<TAB>where it led to". What was on until now is said by itself
    sed -n 's/^[a-z]* link //p' "$T/gives" | while IFS= read -r d; do printf 'link\t%s\t%s\n' "$d" "$(real_path "$d")"; done > "$T/links"
    { grep -v '^[a-z]* link ' "$T/gives" | sed 's/^[a-z]* [^ ]* //'; cat "$T/strange"; } | awk '!was[$0]++' | while IFS= read -r d; do
        ! in_dir "$(real_path "$d")" || { ! sed -n 's/^on [^ ]* //p' "$T/gives" | grep -qxF "$d" || printf 'own\t%s\n' "$d"; continue; }   # commits on top of this very skill; else a link to it
        ! sed -n 's/^dir [a-z]* //p' "$ROOT/$skill/state" 2>/dev/null | grep -qxF "$d" || on_from_here || continue
        (now="$host $repo"; recorded "$d"; case $? in
            0) ! alike_names "$now" "$host $repo" || exit 1; label=$(source_in_full) page=$(way_back "$d/SKILL.md") ;;
            2) label=$elsewhere page= ;;
            *) exit 1 ;; esac
         # An installer's record is one of the past: nobody has looked since whether the skill is still from there.
         if [ -e "$d/.git" ]; then known="the skill from"; elif [ -n "$from_gh" ] || [ "$d" = "$(real_path "$HOME/$SHARED/$skill")" ]; then known="a skill once installed from"; else exit 1; fi
         printf 'from\t%s\t%s\t%s\n' "$d" "$known $label" "$page") || if spoilt "$d/SKILL.md" -; then printf 'empty\t%s\n' "$d"; elif ! grep -qxF "$d" "$T/strange"; then printf 'none\t%s\n' "$d"; fi   # of an edited copy of this very skill the answer names the files
    done | cat - "$T/links" > "$T/before"
}
way_back() {   # way_back SKILL.md: the address for the command that brings the skill in hand back; nothing if add would not know it there by its name
    c=${path##*/}; c=${c:-${repo##*/}}
    ! { [ "$c" = "$skill" ] || [ "$(inner_name "$1")" = "$skill" ]; } || address
}
still_there() { { [ -e "$1/SKILL.md" ] || [ -L "$1" ]; } && ! grep -qxF "dir ok $1" "$ROOT/$skill/state" 2>/dev/null; }   # still_there FOLDER: has what gives way not gone yet? The new files of a clone stay without it
tell_before() {   # tell_before INDENT: what was there before, and how to take it back; and what is still there, because the version has to wait or cannot be put there yet
    [ -n "$replacing" ] || return 0
    [ -z "$until_now" ] || say "$1Until now it was kept up to date from $until_now.${until_page:+ To take that back, in its latest version: $(how add "$until_page")}"
    : > "$T/part"; : > "$T/staying"; : > "$T/told"
    while IFS='	' read -r known d label page; do
        if still_there "$d"; then
            if [ "$known" = own ]; then say "$1The commits of $(short "$d") that are not in $(shown "$branch") of $(label) stay there until the new version comes. Then they are only where they are pushed to; one made until then stops it."; continue; fi
            if [ -n "$page" ]; then say "$1$(short "$d") still has $label, until the new version can be put there. To keep that one: $(how add "$page")"
            else short "$d" >> "$T/staying"; fi
        else [ ! -d "$d" ] || [ -L "$d" ] || [ -f "$d/SKILL.md" ] || say "$1In $(short "$d") there are only new files of your own now."
        case $known in
            from) ! grep -qxF "$label" "$T/told" || continue; printf '%s\n' "$label" >> "$T/told"
                say "$1In its place was $label.${page:+ To take that back, in its latest version: $(how add "$page")}" ;;
            own) say "$1$(short "$d") had commits that are not in $(shown "$branch") of $(label). They are only where they are pushed to now." ;;
            link) say "$1$(short "$d") was only a link to $(short "$label"), which stays as it is." ;;
            none) short "$d" >> "$T/part" ;;
            empty) say "$1The SKILL.md of $(short "$d") was empty or damaged." ;;
        esac; fi
    done < "$T/before"
    [ ! -s "$T/part" ] || say "$1What was there before was another skill of the same name, or one changed by hand: $(listed_in "$T/part")."
    # A copy of this very skill whose version nobody can tell before the wait is over goes then too, and the daily run is silent.
    [ -z "$version" ] || [ -z "$waiting" ] || { sed -n 's/^new //p' "$T/dir" | while IFS= read -r d; do [ -e "$d/.git" ] || ! still_there "$d" || short "$d"; done; cat "$T/staying"; } | sort -u > "$T/told" && [ ! -s "$T/told" ] || cp "$T/told" "$T/staying"
    [ ! -s "$T/staying" ] || say "$1What lies there now stays until the new version can be put in its place: $(listed_in "$T/staying"). Until then you can move away what you want to keep."
}
no_address() { replacing= repair= from_there=; for k in agreed into gives before notes odd; do : > "$T/$k"; done; rm -f "$T/skill.md"; }   # the skill in hand is taken without one: nothing gives way
take_up() { new_skill "$1"; no_address; }   # take_up SKILL
where_it_lies() {   # an address was given, and it is the truth: ours goes wherever something of the skill's name lies. What is from there already goes on as it is. 1: no answer, 2: there is no place where it can go, $T/taken says why
    replacing=1; for k in copies named_for notes; do : > "$T/$k"; done; put_back "$skill"
    folders | while IFS= read -r d; do if [ -L "$d/$skill" ] || ! empty "$d/$skill"; then echo "$d"; fi; done > "$T/into"
    survey || return 1
    [ -s "$T/free" ] || return 2
    cp "$T/strange" "$T/agreed"
    { sed 's/^[a-z]* [^ ]* //' "$T/gives"; cat "$T/strange"; } > "$T/part"
    while IFS= read -r d; do if printf '%s\n' "$(real_path "$d")/$skill" "$(real_path "$d/$skill")" | grep -qxF -f "$T/part"; then echo "$d"; fi; done < "$T/free" > "$T/into"
}
edited() {   # edited FOLDER: is it this very skill, with changes of somebody's, of this version or of any before it? Else it gives way with all that lies in it, a login too. A clone is not looked at so: git tells what it is. One whose SKILL.md is empty says nothing of whose it is, so nothing is deleted for it. 1: no, or it will be looked at once more when nothing waits (first_look), 2: no answer, 3: nobody can tell, says in uncertain why
    ! grep -qxF "link $1" "$T/other" && [ ! -e "$1/.git" ] && [ -f "$1/SKILL.md" ] || return 1
    ! alike "$T/skill.md" "$1/SKILL.md" && ! { on_from_here && alike "$ROOT/$skill/SKILL.md" "$1/SKILL.md"; } || return 0
    ! spoilt "$1/SKILL.md" - || return 0
    [ -n "$replacing" ] || return 1
    busy "$skill: comparing what is there with the older versions"
    careful=; if on_from_here || { [ "$command" != install ] && [ -n "$from_there" ]; }; then careful=1; fi   # else the latest is installed at once
    like_what "$1"; same_one=$?; [ $same_one != 3 ] || [ -z "$careful" ] || return 1; return $same_one
}
put_off() { grep -qxF "$1" "$T/unsure" 2>/dev/null || { [ -n "$waiting" ] && ! due; } && [ ! -L "$1" ] && [ ! -e "$1/.git" ] && [ ! -e "$(aside_of "$1")" ]; }   # put_off FOLDER: is it to give way while a version waits? It may be a changed copy of that one, and nobody can tell until it may be downloaded, or until the host answers
on_from_here() { is_on "$skill" && alike_names "$(noted "$skill" host) $(noted "$skill" repo)" "$host $repo"; }
yields() {   # yields in|out FOLDER_OF_SKILLS: may the other skill there be put out of the way? Into $T/gives, or into $T/taken why not
    its_at=$2/$skill real=$(real_path "$its_at") at=$(real_path "$2")/$skill
    if grep -qxF "$at" "$T/came" 2>/dev/null; then note "$(short "$its_at"): something was put there after the last start had been broken off, so it is left alone. If it may go, give the same command once more." >> "$T/taken"; return 1; fi   # the agreement was for what lay there before
    if [ "$(real_path "$2")" != "$(straight "$2")" ] && in_git "$(real_path "$2")"; then note "$(short "$2") leads into a git checkout: left alone." >> "$T/taken"; return 1
    elif [ -L "$its_at" ] && { [ "$1" = out ] || [ ! -e "$real" ] || ! grep -qxF "$real" "$T/meant_at"; }; then what="link $at"   # the link goes, what it leads to is not touched
    elif grep -qxF "link $real" "$T/other" && [ ! -L "$real/SKILL.md" ]; then note "$(short "$2") leads into a git checkout: left alone." >> "$T/taken"; return 1
    elif [ -e "$real/.git" ] && { unpushed "$real" || tied "$real"; }; then note "$(short "$its_at"): $why." >> "$T/taken"; return 1
    else what="$(hashes "$real/SKILL.md" | head -n 1) $real"; fi
    [ "$1" = in ] || ! grep -qxF "in $what" "$T/gives" || return 0
    grep -vxF -e "$1 $what" -e "out $what" "$T/gives" > "$T/part"; echo "$1 $what" >> "$T/part"; mv "$T/part" "$T/gives"   # one folder of two programs: ours comes in its place
}
ask_where() {   # the question of install. 1: the person has left
    while :; do
        question "Where to install $skill?"
        places | cut -f1 > "$T/names"; while IFS= read -r name; do if [ "$name" = "$UNIVERSAL" ]; then row "$name" "$(what_universal_is)"; else row "$name"; fi; done < "$T/names"
        row "Choose all"; back=Exit wants=many help=help_where
        under "Type the number of each program to install it into." "The same without questions: $example"
        reply || return 1
        everywhere=; for number in $chosen; do sed -n "${number}p" "$T/names"; [ "$number" -le "$(wc -l < "$T/names")" ] || { cat "$T/names"; everywhere=1; }; done > "$T/meant"
        targets; busy "Looking at what is there"; survey || die "$(why_not). Nothing was changed."
        cp "$T/strange" "$T/agreed"; [ ! -s "$T/free" ] || return 0
        tell "$(cat "$T/taken")"
    done
}
report_places() {   # what is said when a new skill is installed. 1: it is in none of the folders
    : > "$T/names"
    while IFS='	' read -r name place; do
        ! grep -qxF "ok $(real_path "$place/$skill")" "$T/dir" || grep -qxF "$name" "$T/names" || echo "$name" >> "$T/names"
    done < "$T/named_for"
    # With another source than before, all its folders have changed.
    [ -z "$until_now" ] || { sed -n 's/^ok //p' "$T/dir" | programs_with | grep -vxF -f "$T/names" > "$T/part"; cat "$T/part" >> "$T/names"; }
    if [ ! -s "$T/names" ]; then
        [ -n "$waiting" ] && [ -z "$refused$error" ] && grep -q -e '^add ' -e '^new ' "$T/dir" || { say "$skill: $(outcome)."; tell_before ""; return 1; }
        say "Done. $skill will be there as soon as its version has waited, as in the other folders: $(outcome)."; tell_before ""; cat "$T/notes" "$T/odd" | show; left_alone ""; return 0
    fi
    say "Done. $skill is installed: $(listed_in "$T/names"). It will update itself from now on."
    tell_before ""
    [ -z "$error$waiting" ] || say "$(capital "$(outcome)")."
    cat "$T/notes" "$T/odd" | show; left_alone ""
}
foreign() { echo "it was installed from $elsewhere, which is not on GitHub, GitLab or Codeberg"; }
unknown() {   # what to do when no source was chosen
    if [ -s "$T/proved" ]; then
        note "not certain where it is from. These have published this very version; look which one is the author's:"
        while read -r row <&3; do take "$row"; note "    $(how add "$(address)")"; done 3< "$T/proved"
    else note "not found where it is from. If you know it: $(how add "<address of its page>")"; fi
    not_seen
}
not_seen() { while read -r row <&3; do take "$row"; note "It may also be from $(address), which has too many files to look through."; done 3< "$T/unseen"; }
address() {   # of the skill's page
    case $host in gitlab.com) p=/-/tree/HEAD ;; codeberg.org) p=/src/branch/HEAD ;; *) p=/tree/HEAD ;; esac
    echo "https://$host/$repo${path:+$p/$(encode "$path")}"
}
as_given() { case $target in *[!A-Za-z0-9._/:-]*) address ;; *) echo "$target" ;; esac; }   # the address for a command to be copied: the one that was typed, if it needs no quotes
find_source() { from_record; case $? in 0) return 0 ;; 2) return 2 ;; esac; from_search; }   # the source without questions. 1: none, 2: no answer
from_record() {   # what is written down, if the copy is from there. 1: nothing, 2: no answer, 5: the skill is there, but it never had this very text
    c=$(copy_of "$skill"); all=$(hashes "$c/SKILL.md" | paste -sd'|' -)
    recorded "$c" || return 1
    [ ! -e "$c/.git" ] || return 0
    hint=$path; locate "$all" "$hint"; case $? in
        0) [ -z "$from_gh" ] || return 0; proved "$all"; case $? in 0) return 0 ;; 2) return 2 ;; esac; return 5 ;;
        1) case $code in 404) ;; *) return 2 ;; esac ;;
        2) gone_from=$(label) ;;
    esac
    return 1
}
from_search() {   # the chosen one of those who are proved. 1: none, 2: no answer
    [ -z "$elsewhere" ] || return 1
    limit=; search "$(copy_of "$skill")/SKILL.md" || return 2
    choose; case $? in 0) return 0 ;; 2) return 2 ;; esac
    [ -s "$T/proved" ] || [ ! -s "$T/lost" ] || { take "$(head -n 1 "$T/lost")"; gone_from=$(label); }
    return 1
}
look_again() {   # for one that was not found: it may lie in a repository that has been read for another skill since. What the searches by name have said is not asked again. 0 to 2: as from_search, 3: there is nothing new
    [ -f "$T/asked.$skill/by.hand" ] || return 3
    wanted=$(hashes "$(copy_of "$skill")/SKILL.md" | paste -sd'|' -); at_hand > "$T/by.hand"
    ! cmp -s "$T/by.hand" "$T/asked.$skill/by.hand" || return 3
    looks_again=1; from_search; result=$?; looks_again=; return $result
}
why_left() {   # why_left RESULT_OF_find_source: why one without a proved source cannot be turned on; nothing if it was only not found
    if [ -n "$elsewhere" ]; then note "$(foreign), so it cannot be kept up to date."
    elif [ -n "$gone_from" ]; then note "$gone_from had it, but has no such skill now. Your copy stays as it is."
    elif [ "$1" = 2 ] || [ -n "$limit" ]; then note "$(why_not).$([ -n "$limit" ] || echo " Try again later.")"; fi
}
on_for_all() { (turn_on; say "$skill is kept up to date from $(label). $(standing)"; left_alone "    "); }
add_all() {
    patient=1 stopped=; : > "$T/later"; skills > "$T/every"; [ -s "$T/every" ] || die "no skills were found in the folders of known programs. Nothing was changed."
    while read -r skill <&4; do
        named "$skill" || { say "$skill: left out, its name has characters that are not allowed."; continue; }
        take_up "$skill"
        if [ -f "$ROOT/$skill/state" ]; then
            load "$ROOT/$skill"
            [ -n "$want_days" ] || { grep -q -e '^new ' -e '^add ' "$T/dir" && { [ -z "$waiting" ] || [ "$seen" = 0 ]; }; } || { say "$skill: is on already, from $(label)."; continue; }   # else it was broken off
            id=
        elif [ -z "$(copy_of "$skill" own)" ]; then say "$skill: left out, it is a link to where somebody develops it."; continue
        else find_source; result=$?
            if [ $result = 2 ] && [ -n "$limit" ]; then case $host in gitlab.com|codeberg.org) ;; *) stopped="$skill: $(why_not). The same command will go on from here."; break ;; esac; fi   # the other skills hardly ever need those two
            if [ $result != 0 ]; then
                text=$(why_left $result); [ -n "$text" ] || text=$(unknown)
                # Of one that nobody was proved for it is said at the end: another skill's repository may have it.
                if [ -n "$elsewhere" ] || [ -s "$T/proved" ]; then say "$skill: $text"; else echo "$skill" >> "$T/later"; note "$text" > "$T/asked.$skill.said"; fi
                continue
            fi
        fi
        on_for_all
    done 4< "$T/every"
    while read -r skill <&4; do
        take_up "$skill"; limit=; look_again; result=$?
        if [ $result = 0 ]; then on_for_all; continue; fi
        text=; [ $result = 3 ] || { text=$(why_left $result); [ -n "$text" ] || [ ! -s "$T/proved" ] || text=$(unknown); }
        say "$skill: ${text:-$(cat "$T/asked.$skill.said")}"
    done 4< "$T/later"
    [ -z "$stopped" ] || { say "$stopped"; return 1; }
}
status() {
    turned_on > "$T/names"
    [ -s "$T/names" ] || { say "No skill is kept up to date yet. To begin: $(how)"; exit 0; }
    while read -r skill; do
        load "$ROOT/$skill" || { say "$skill: its state cannot be read. Turn it on again: $(how add $skill)"; continue; }
        say "$skill   $(label)${there:+, folder $(shown "$there")}" "    $(outcome); the wait is $days $(day_or_days); last checked ${checked:-${day:-never}}"
        [ "$host" != github.com ] || [ -z "$changed" ] || say "    $(grep -q '^ok ' "$T/dir" && echo "the last update" || echo "the new version"): https://github.com/$repo/compare/$changed"
        left_alone "    "
        sed -n 's/^ok //p' "$T/dir" | while IFS= read -r d; do [ -e "$d/.git" ] || unlike "$d" | while IFS= read -r line; do say "    $line"; done; done
        cut -d' ' -f2- "$T/dir" | while IFS= read -r d; do still_away "$d" | while IFS='	' read -r _ names_then at_now; do say "    $(moved_away "$d" "$names_then" "$at_now")"; done; done
    done < "$T/names"
    say "" "$NAME $VERSION"
}
remove() {   # remove SKILL. Whatever moment it is killed at, "leaving" is still there, the state under another name, and the next command goes on from it: without it nobody would know of the task, nor of a folder put aside
    hold
    S=$ROOT/$1; [ ! -f "$S/state" ] || mv -f "$S/state" "$S/leaving"   # a run that is going on stops when it sees this
    i=0 quiet=; until { lock "$S" && quiet=1; } || [ ! -d "$S" ] || [ $i -ge 15 ]; do sleep 1; i=$((i + 1)); done
    load "$S" leaving
    [ -z "$quiet" ] || while read -r was d <&4; do [ "$was" = ok ] || [ -e "$d/.git" ] || finish "$d" || say "$1: $(echo "$d" | whole): $why."; done 4< "$T/dir"   # else somebody may be putting files there
    aside_again "$1"
    nowhere=; [ ! -s "$T/dir" ] || nowhere="It had not been installed yet."; ! grep -qv '^add ' "$T/dir" || nowhere="It is in none of its folders any more."
    while read -r _ d; do [ ! -f "$d/SKILL.md" ] || nowhere=; done < "$T/dir"
    unschedule "$1"
    for f in "$S"/*; do [ "$f" = "$S/leaving" ] || rm -rf "${f:?}"; done; rm -rf "${S:?}"   # leaving last
    release
}
bring_back() {   # bring_back FOLDER: what was put aside for it comes back, and what a person has put there meanwhile goes into it
    away=$(aside_of "$1"); why="what was there before cannot come back, for something else is there now; it is in $(short "$away")"
    if [ -e "$1" ] || [ -L "$1" ]; then
        [ -d "$1" ] && only_ours "$1" || return 1
        (cd "$1" && find . -name ".$NAME" -prune -o ! -type d -print) | sed 's,^\./,,' > "$T/there"
        cut -c 49- "$T/file" | hashed "$1" > "$T/is"
        awk 'FILENAME == ARGV[1] { list[substr($0, 8)]; next } FILENAME == ARGV[2] { if ($0 in list) { sub(/^[^ ]* /, ""); its[$0] } next } !($0 in its)' "$T/file" "$T/is" "$T/there" > "$T/theirs"
        [ ! -s "$T/theirs" ] || [ ! -L "$away" ] || return 1
        while IFS= read -r f; do if [ -e "$away/$f" ] || [ -L "$away/$f" ]; then return 1; fi; done < "$T/theirs"
        while IFS= read -r f; do mkdir -p "$(dirname "$away/$f")" 2>/dev/null && mv "$1/$f" "$away/$f" 2>/dev/null || return 1; done < "$T/theirs"
        [ ! -s "$T/theirs" ] || echo "$1" >> "$T/came"   # see yields
        rm -rf "${1:?}"
    fi
    mv "$away" "$1"
}
aside_again() {   # aside_again SKILL: what was put aside goes if the new one is whole in its place, else it comes back
    while read -r in_or_out _ d; do
        away=$(aside_of "$d"); [ -e "$away" ] || [ -L "$away" ] || continue
        if [ "$in_or_out" = out ] || [ -f "$d/SKILL.md" ]; then let_go "$d" || say "$1: $why."; else bring_back "$d" || say "$1: $why."; fi   # without SKILL.md, which comes last, it is a beginning of ours
    done < "$T/way"
}
put_back() (   # put_back SKILL: before an address is given, for the last word of the person holds: what was broken off is finished or put back. In a process of its own; no host is asked
    S=$ROOT/$1; grep -q -e '^dir new ' -e '^dir add ' -e '^way ' "$S/state" 2>/dev/null || exit 0
    i=0; until lock "$S"; do [ -d "$S" ] && [ $i -lt 15 ] || exit 0; sleep 1; i=$((i + 1)); done
    load "$S"; hold
    while read -r _ _ d; do ! aside_there "$d" || only_ours "$d" || echo "$d" >> "$T/came"; done < "$T/way"   # see yields
    while read -r was d <&4; do
        away=$(aside_of "$d"); [ "$was" = ok ] || [ -e "$d/.git" ] || { [ ! -f "$d/SKILL.md" ] && { [ -e "$away" ] || [ -L "$away" ]; }; } || finish "$d"
    done 4< "$T/dir"
    aside_again "$1"; cp "$T/base" "$T/base.new"; cp "$T/way" "$T/ways"
    while read -r in_or_out _ d; do   # what stands there again, or still, was not put there by us: which version it is, is not known
        [ "$in_or_out" != in ] || aside_there "$d" || [ ! -f "$d/SKILL.md" ] || ! based "$d" | grep -q '^0 ' || set_base "$d"
        aside_there "$d" || ! grep -qxF "$d" "$T/came" 2>/dev/null || echo "$d"
    done < "$T/ways" > "$T/part.way"
    awk 'FILENAME == ARGV[1] { not_agreed[$0]; next } { p = $0; sub(/^[^ ]* [^ ]* /, "", p) } !(p in not_agreed)' "$T/part.way" "$T/ways" > "$T/way"
    awk 'FILENAME == ARGV[1] { not_agreed["add " $0]; next } { if ($0 in not_agreed) sub(/^add /, "new "); print }' "$T/part.way" "$T/dir" > "$T/part"; mv "$T/part" "$T/dir"   # what is there was not begun by us
    # What has come to its end is written down, or the files of this version would pass for the person's edits of the one before.
    cp "$T/dir" "$T/dirs"
    if [ -n "$version" ]; then
        while read -r was d <&4; do
            if [ "$was" != ok ] && [ -f "$d/SKILL.md" ] && [ ! -e "$d/.git" ] && ! aside_there "$d" && ! gives_way "$d" in && ! gives_way "$d" on && { plan "$d" "$T/file" > "$T/plan.0"; ! grep -q '^put' "$T/plan.0"; }; then
                was=ok; arrived "$d"; D=$d awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } p != ENVIRON["D"]' "$T/way" > "$T/part"; mv "$T/part" "$T/way"
            fi
            echo "$was $d"
        done 4< "$T/dirs" > "$T/dir"
    fi
    cmp -s "$T/dir" "$T/dirs" && cmp -s "$T/base" "$T/base.new" && cmp -s "$T/way" "$T/ways" || (save)
    unlock; load /nowhere; release
)
go_on_leaving() { for f in "$ROOT"/*/leaving; do [ ! -f "$f" ] || { f=${f%/leaving}; (remove "${f##*/}"); }; done; }   # what a remove that was killed has left
how_it_stays() { echo "${nowhere:-The skill itself stays where it is.}"; }
remove_one() {
    turned_on > "$T/names"
    if [ -z "$1" ] || ! grep -qxF "$1" "$T/names"; then
        [ -s "$T/names" ] || die "no skill is kept up to date."
        die "${1:+$1 is not kept up to date. }Say which one: $(how remove "<skill>"). These are on: $(paste -sd' ' "$T/names")"
    fi
    remove "$1"; say "$1 is no longer kept up to date. $(how_it_stays)"; tell_moved | show
}
remove_all() { turned_on > "$T/names"; while read -r one_of_all; do remove "$one_of_all"; say "$one_of_all is no longer kept up to date.$([ -z "$nowhere" ] || echo " $(how_it_stays)")"; tell_moved | show; done < "$T/names"; }
uninstall() {
    remove_all
    [ ! "$LINK" -ef "$SELF" ] || { rm -f "${LINK:?}"; rmdir "$(dirname "$LINK")" 2>/dev/null; }
    make_unknown; while IFS= read -r file; do say "The lines between \"$BEGIN\" and \"$END\" in $(short "$file") were left: they have been changed, or the file cannot be written to. They do no harm; delete them by hand if you like."; done < "$T/left"
    rm -rf "${ROOT:?}"
    say "The program is gone. The skills stay where they are."
}

# ---- The screen. Only the dialogue and install without programs draw on it: whatever is started by an agent neither asks nor moves ----
ESC=$(printf '\033') TAB=$(printf '\t')
screen_on() {   # from here on it asks
    asking=yes; kept=$(stty -g < /dev/tty)
    green= plain=; [ -n "$NO_COLOR" ] || { green="$ESC[32m" plain="$ESC[0m"; }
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
        trap - EXIT HUP TERM; text=$1; width=$(stty size < /dev/tty | cut -d' ' -f2); width=$((${width:-0} - 4)); [ $width -gt 9 ] || width=70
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
tell() { calm; say "$@"; }
paint() { echo "$green$1$plain"; }

# A question: "question LINES", then a "row" for each answer that has a number, "under LINES" for what stands below them, and "reply".
# back: the words for -1; wants: one number, many, or days, a number from 0 to 30; address: may it be an address? help: the function
# that explains this question.
question() { calm; note "" "$@" > "$T/lead"; : > "$T/rows"; : > "$T/under"; back=Back wants=one address= help=; }
row() { printf '%s\t%s\n' "$1" "$2" >> "$T/rows"; }   # row NAME [REMARK]
under() { note "$@" > "$T/under"; }
ask() { {   # shows the question
    cat "$T/lead"
    [ -z "$back" ] || note "  -1) $back (or Esc)"
    awk -F'\t' -v green="$green" -v plain="$plain" '
        NR == FNR { if ($2 != "" && length($1) > w) w = length($1); next }
        $2 == "" { printf "%4d) %s\n", FNR, $1; next }
        { printf "%4d) %-" w "s   %s%s%s\n", FNR, $1, ($2 ~ /^kept up to date/ ? green : ""), $2, ($2 ~ /^kept up to date/ ? plain : "") }' "$T/rows" "$T/rows"
    cat "$T/under"
} | show; }
read_line() {   # sets line. 1: Esc, or there is nobody any more
    # What was typed while the program was busy was not meant for this question. Esc is made a second end of the line; the rest of the editing is the terminal's own.
    stty -icanon min 0 time 0 < /dev/tty; dd bs=4096 count=1 < /dev/tty > /dev/null 2>&1; stty icanon eol "$ESC" < /dev/tty
    printf '> '; waits_for_answer=1 line= gone_back=
    while :; do
        got=$(dd bs=4096 count=1 2>/dev/null < /dev/tty; echo x); got=${got%x}
        case $got in
            *"
") line=$line${got%?}; break ;;
            *"$ESC")   # the key itself, or an arrow and the like, which begin with the same character?
                stty -icanon min 0 time 1 < /dev/tty; rest=$(dd bs=64 count=1 2>/dev/null < /dev/tty; echo x); stty icanon eol "$ESC" < /dev/tty
                if [ "$rest" = x ]; then gone_back=1; printf '\b\b  \b\b\n'; break; fi   # the terminal has shown it as ^[
                line=$line${got%?}; printf "\\r$ESC[K> %s" "$line" ;;
            *) gone_back=1; echo; break ;;
        esac
    done
    waits_for_answer=; stty "$kept" < /dev/tty
    [ -z "$gone_back" ]
}
reply() {   # reply [again]: asks until there is an answer; again: the question is on the screen already. Sets chosen, the numbers, or given, an address. 1: back
    calm; [ -n "$1" ] || ask
    while :; do
        read_line || return 1
        chosen= given=; line=$(printf %s "$line" | tr '\t' ' ' | sed 's/^ *//; s/ *$//')
        case $line in
            '') continue ;;
            -1) return 1 ;;
            '?') if [ -n "$help" ]; then help_out; fi; ask; continue ;;
            *://*|[Gg][Ii][Tt][Hh][Uu][Bb].com/*|[Gg][Ii][Tt][Ll][Aa][Bb].com/*|[Cc]odeberg.org/*|www.*|git@*)   # before the numbers: there may be some in it
                if [ -n "$address" ]; then given=$(printf %s "$line" | tr -d ' ' | sed 's,^git@\([^:]*\):,https://\1/,; s,^ssh://,https://,'); return 0; fi
                say "An address is not asked for here. $(expected)"; continue ;;
        esac
        low=1 high=$(wc -l < "$T/rows"); [ "$wants" != days ] || low=0 high=30
        chosen=$(printf '%s\n' "$line" | grep -oE '[0-9]+' | sed 's/^0*\(.\)/\1/' | awk '!was[$0]++')
        wrong=$(printf '%s\n' "$chosen" | awk -v low="$low" -v high="$((high))" 'NF && (length($0) > 6 || $0 + 0 < low || $0 + 0 > high)' | paste -sd, - | sed 's/,/, /g')
        if [ -z "$chosen" ]; then say "$(expected)"
        elif [ "$wants" = days ] && [ -n "$wrong" ]; then say "$(expected)"
        elif [ -n "$wrong" ]; then say "There is no $wrong in the list, so nothing was chosen. $(expected)"
        elif [ "$wants" != many ] && [ "$(echo "$chosen" | wc -l)" -gt 1 ]; then say "Only one number is needed here. $(expected)"
        else return 0; fi
    done
}
expected() {
    case $wants in days) echo "Type a number from 0 to 30." ;; many) echo "Type the numbers from the list." ;; *)
        if [ ! -s "$T/rows" ]; then echo "Paste an address that begins with https://."; else echo "Type a number from the list${address:+ or paste an address that begins with https://}."; fi ;; esac
}
help_out() {   # what helps with this question, then what helps with all of them
    say "" "$($help)"; [ ! -f "$ROOT/$NAME/state" ] || { say "$AGENT_TOO"; return 0; }
    for q in lead rows under; do cp "$T/$q" "$T/$q.kept"; done
    kept_back=$back kept_wants=$wants kept_address=$address kept_help=$help
    question "It is easier to leave this to an agent: install this program for it as a skill and say \"turn on automatic updates of ${skill:-browser-use} with $NAME\". It will do everything for you."
    row "Install the program as a skill for agents"; back="Back to the question"
    ! reply || give_skill
    for q in lead rows under; do cp "$T/$q.kept" "$T/$q"; done
    back=$kept_back wants=$kept_wants address=$kept_address help=$kept_help
}
AGENT_TOO="Or leave it to your agent: it has the skill for this already. Say \"turn on automatic updates of my skills with $NAME\"."

# ---- The dialogue ----
PERHAPS="Perhaps it is another skill of the same name, somebody has changed it by hand, or its author has uploaded the skill anew."
REPLACE="Replace it with the published one and keep it up to date. Files of your own in the folder stay"
IF_NOT_KNOWN="If you do not know it, type ?"
copies_in() {   # copies_in FILE of folders: the beginning of a sentence
    while IFS= read -r d; do short "$d"; done < "$1" > "$T/part"
    if several "$T/part"; then echo "The copies in $(listed_in "$T/part") match no version that"; else echo "The copy in $(cat "$T/part") matches no version that"; fi
}
help_start() { note "These are the skills that lie in the folders of your agent programs. Type the numbers of those that are to be kept up to date by themselves, or of those whose updates you want to change or turn off: for example 1 3." \
    "Nothing changes on this computer until you have answered the questions that follow."; }
help_action() { note "With automatic updates the program looks once a day, in the background, whether the author has published a new version, and installs it when it has stood for some days. When they are turned off, the skill stays as it is now."; }
help_source() { note "Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search"; }
help_strange() { note "Every version that was ever published there was compared with what lies in the folder, and none is the same. If it is another skill, or if you want to keep what was changed in it, go back. If you only want the skill as its author publishes it, replace it."; }
help_days() { note "With 0 days a new version is installed at the next daily check. The more days, the surer it is that its mistakes have been corrected, and the longer you go without what is new in it. You can change the number at any time."; }
help_where() { note "Many programs read skills from one folder that they share: in the list it is $UNIVERSAL. Those that have a number of their own do not read it and need a copy in their own folder. Choose the programs in which you want to use the skill."; }
help_agent() { note "An agent that has this skill knows the commands of this program. It uses them only when you ask it to keep skills up to date."; }

day_or_days() { [ "$days" = 1 ] && echo day || echo days; }
hourly() { [ "$host" = github.com ] && [ -n "$limit" ] && ! { [ "$limit" != 0 ] && [ "$limit" -lt $(($(date +%s) + 90)) ]; }; }   # GitHub's limit of an hour: nothing can be turned on without it either. That of its search is over in a minute
when_over() { if [ "$limit" = 0 ]; then echo "in an hour"; else echo "after $(date_of "$limit" +%H:%M)"; fi; }
# What is held is brought to its end after a Ctrl+C too: it runs in a process of its own, the dialogue notes the key, says how it went and leaves.
note_break() { broken=; trap 'broken=1' HUP INT TERM; }
heed_break() { trap 'exit 1' HUP INT TERM; [ -z "$broken" ] || { calm; exit 1; }; }
put_on() {   # put_on REPORT: turns the skill on, in a process of its own, and says how it went. 1: it was refused
    : > "$T/refusal"; busy "$skill: turning updates on"; note_break
    said=$( { inner=1; turn_on; "$1"; } 2>&1 ); result=$?
    [ $result = 0 ] || [ -z "$broken" ] || heed_break
    [ $result = 0 ] || said="$skill: $(printf '%s\n' "$said" | sed "s/^$NAME: //")"
    [ -z "$said" ] || tell "$said"; heed_break; return $result
}
well() { [ -z "$error$gone$refused" ] && ! off "$skill"; }   # is there nothing about the skill in hand that a person has to know?
report_one() {
    if ! well; then say "$(capital "$skill"): $(outcome)."
    else
        turned_new=; [ -n "$was_on" ] || turned_new=1; echo "$skill" > "$T/turned"
        say "$(closing)$([ -n "$was_on" ] || echo " $(standing)")"
    fi
    tell_before ""; cat "$T/odd" | show; left_alone ""
}
report_row() {   # one of many. Of one that was on already there is something to say only if it does not go well
    [ -z "$was_on" ] || ! well || [ -s "$T/before" ] || return 0
    said=$(outcome); [ "$said" = "up to date" ] && said= || said="; $said"
    say "$(printf "%-${column}s" "$skill")   $(paint "kept up to date from $(label)")$said"; tell_before "    "; left_alone "    "
}
closing() {   # how it went, in the same words for one skill and for many: those in $T/turned. turned_new: some of them were not on before
    if [ -n "$turned_new" ]; then echo "Done. Automatic updates are on: $(listed_in "$T/turned")."
    else echo "Done. New versions now wait $days $(day_or_days): $(listed_in "$T/turned")."; fi
}
give_skill() (   # the program's own skill for agents. In a process and a folder of its own: it may be asked for in the middle of another question
    T=$T/apart; mkdir -p "$T"; spin= want_days=
    busy "Installing the skill for agents"; trap 'calm; exit 1' HUP INT TERM
    take_up "$NAME"; understand "https://github.com/$OWNER/$NAME"; path=skills/$NAME
    places | cut -f1 > "$T/meant"; targets; survey
    put_on report_places
)
agree() {   # the program itself proposes this source. Are the copies at hand from there? If not, a person has to say what to do with them. 1: back, 4: this source cannot be taken, it has been said why
    busy "$skill: comparing your copy with what is published"; no_address
    judge; case $? in
        2) tell "$(why_not)."; return 4 ;;
        3) tell "$wrong"; return 4 ;;
        0)  [ -s "$T/strange" ] || return 0
            question "$(copies_in "$T/strange") $(label) has ever published. Your other copies are from there." "$PERHAPS"
            row "$REPLACE"; row "Leave it as it is"
            help=help_strange; reply || return 1
            [ "$chosen" = 2 ] || { repair=1; cp "$T/strange" "$T/agreed"; } ;;
        1)  question "$(copies_in "$T/strange") $(label) has ever published." "$PERHAPS"
            row "$REPLACE"; back="Back, change nothing"
            help=help_strange; reply || return 1
            repair=1; cp "$T/strange" "$T/agreed" ;;
    esac
}
offers() {   # offers RESULT_OF_from_search: keeps what is to be shown in $found: the sources in offer, their rows in rows, and what is to be said before them in before
    found=$T/found.$skill first=; mkdir -p "$found"; : > "$T/offer"; : > "$T/before"
    case $1 in 0) first="$host $repo" ;; *) [ -z "$limit" ] && [ "$1" != 2 ] || note "$(why_not)." >> "$T/before" ;; esac
    if [ -n "$elsewhere" ]; then capital "$(foreign)." >> "$T/before"; : > "$T/proved"; : > "$T/similar"; : > "$T/unseen"; fi
    [ -z "$gone_from" ] || note "$gone_from had it, but has no such skill now." >> "$T/before"
    if [ -s "$T/proved" ]; then cp "$T/proved" "$T/offer"
        [ -n "$first" ] || ! several "$T/offer" || note "All of these have published this very version, but it is not certain which of them is the author." >> "$T/before"
        [ -n "$first" ] || several "$T/offer" || note "This one has published this very version, but it is not certain that it is the author." >> "$T/before"
    elif [ -s "$T/similar" ]; then cp "$T/similar" "$T/offer"
        note "These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one." >> "$T/before"
    fi
    [ -n "$first" ] || not_seen >> "$T/before"
    R=$first awk '{ print ((tolower($7 " " $8) == tolower(ENVIRON["R"])) ? 0 : 1), $0 }' "$T/offer" | sort -k1,1n -k3,3nr | cut -d' ' -f2- > "$T/part"; mv "$T/part" "$T/offer"
    while read -r _ installs stars born fork link host repo _; do
        l=$(big "$installs" install)$(big "$stars" star)
        if [ "$born" != 0 ]; then l=$l$(date_of "$born" '+, since %Y-%b'); [ "$born" -lt $((now - MONTH)) ] || l="$l, new"; fi
        [ "$fork" = 0 ] || l="$l, a fork"
        [ "$link" = 0 ] || l="$l, your copy links to it"
        l=${l#, }; [ "$first" != "$host $repo" ] || l="$l: $reason"
        printf '%s\t%s\n' "$(label)" "$l"
    done < "$T/offer" > "$found/rows"
    cp "$T/offer" "$T/before" "$T/proved" "$found"; why_left "$1" > "$found/why"
}
big() { [ "$1" = 0 ] || echo "$1 $2" | awk '{ if ($1 != 1) $2 = $2 "s"; for (s = ""; $1 >= 1000; $1 = int($1 / 1000)) s = sprintf(",%03d", $1 % 1000) s; print ", " $1 s " " $2 }'; }   # big 102078 install: ", 102,078 installs"
set_source() {   # set_source [skip]: finds out, with the person, where the skill is updated from; skip: it is one of several. 1: back, 3: this one is passed over, 4: it cannot be done, it has been said why
    found=$T/found.$skill asked_source=
    if [ ! -d "$found" ] || [ -n "$1" ]; then
        busy "$skill: looking for where to update it from"
        from_record; case $? in
            0)  tell "" "$(paint "$skill will be kept up to date from $(label)")"
                agree; case $? in 0) return 0 ;; 1) return 1 ;; esac ;;
            2)  tell "$(why_not)."; ! hourly || return 4 ;;
            5)  asked_source=1; agree; [ $? != 0 ] || return 0 ;;   # it is written down, but the copy is not like it: another source may be
        esac
    fi
    if [ ! -d "$found" ]; then
        busy "$skill: looking for where to update it from"
        from_search; result=$?
        if [ $result != 0 ] && hourly; then tell "$(why_not)." "Nothing was changed."; return 4; fi
        offers $result
    fi
    asked_source=1 again=
    while :; do
        if [ -z "$again" ]; then
            if [ -s "$found/rows" ]; then question "$(cat "$found/before"; note "Where to update $skill from?")"; else question "$(cat "$found/before"; note "Where to update $skill from? It was not found.")"; fi
            cat "$found/rows" > "$T/rows"; address=1 help=help_source
            [ -z "$1" ] || { row "Skip this skill"; back="Back to the list of skills"; }
            if [ ! -s "$T/rows" ]; then under "Paste the address of the skill's page. $IF_NOT_KNOWN"
            elif [ -s "$found/rows" ]; then under "Or paste the address of the skill's page."
            else under "Or paste the address of the skill's page. $IF_NOT_KNOWN"; fi
        fi
        reply $again || return 1
        again=
        if [ -n "$given" ]; then
            if ! wrong=$(understand "$given"); then tell "$(capital "$wrong"). $IF_NOT_KNOWN"; again=again; continue; fi
            busy "Checking the address"; understand "$given"
            if ! find_given; then
                case $wrong in "$(why_not)") more="Paste it again in a while." ;; *"was not found"*) more="Check the address and paste it again. $IF_NOT_KNOWN" ;; *"the address of"*) more=$IF_NOT_KNOWN ;; *) more="Paste another address. $IF_NOT_KNOWN" ;; esac
                tell "$(capital "$wrong"). $more"; again=again; continue
            fi
            busy "$skill: comparing your copy with what is published"; no_address; where_it_lies; case $? in
                0) if [ -n "$from_there" ]; then tell "It fits: $(source_in_full)"; else repair=1; tell "Your copy is not from there, it will be replaced: $(source_in_full)"; fi; return 0 ;;
                1) tell "$(why_not)." ;; *) tell "$(cat "$T/taken")" ;;
            esac; false
        elif [ "$chosen" -gt "$(wc -l < "$found/rows")" ]; then return 3
        else take "$(sed -n "${chosen}p" "$found/offer")"; agree; fi
        case $? in 0) return 0 ;; esac
    done
}
ask_days() {   # ask_days [LINES to be said before]: sets want_days. 1: back
    question "$@" "New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days."
    wants=days help=help_days; under "We recommend $WAIT days. How many days to wait? From 0 to 30"
    reply || return 1
    want_days=$chosen
}
good_days() { case $1 in [0-9]|[12][0-9]|30) ;; *) return 1 ;; esac; }
is_on() { [ -f "$ROOT/$1/state" ]; }
turn_off() {   # turn_off FILE: the skills named in it, those that are on
    : > "$T/gone"; : > "$T/never"; note_break
    while [ -z "$broken" ] && read -r skill <&4; do ! is_on "$skill" || { busy "$skill: turning updates off"; (remove "$skill"; [ -z "$nowhere" ] || echo "$skill: $nowhere" >> "$T/never"); is_on "$skill" || echo "$skill" >> "$T/gone"; }; done 4< "$1"
    if [ "$(grep -c . "$T/gone")" = 1 ]; then stay="The skill itself stays in its place."; else stay="The skills themselves stay in their places."; fi
    [ ! -s "$T/never" ] || if [ "$(grep -c . "$T/gone")" = 1 ]; then stay=$(cut -d' ' -f2- "$T/never"); else stay="$stay $(paste -sd' ' "$T/never")"; fi
    [ ! -s "$T/gone" ] || tell "" "Done. Automatic updates are off: $(listed_in "$T/gone"). $stay"
    tell_moved | show
    heed_break
}
one() {   # one skill, which is not on. 1: back
    if [ -z "$(copy_of "$skill" own)" ]; then tell "" "$skill is a link to where somebody develops it, so it is left alone."; return 1; fi
    while :; do
        set_source || return 1
        ! ask_days || break
        [ -n "$asked_source" ] || return 1   # there was no question before this one
    done
    put_on report_one; return 0
}
one_on() {   # one that is on. 1: back
    while :; do
        take_up "$skill"; load "$ROOT/$skill"
        question "$(paint "$skill is kept up to date from $(label)")" "$(standing) New versions wait $days $(day_or_days)."
        row "Change how long they wait"; row "Turn automatic updates off"; help=help_action
        reply || return 1
        if [ "$chosen" = 2 ]; then echo "$skill" > "$T/on"; turn_off "$T/on"; return 0; fi
        if ask_days; then put_on report_one; return 0; fi
    done
}
sort_unclear() {   # of the skills of $T/unclear: into $T/to_ask those that a person is to be asked about, into $T/not_found the others; one that is found after all is turned on
    : > "$T/to_ask"; : > "$T/not_found"
    while [ -z "$stopped_by" ] && read -r skill <&4; do
        take_up "$skill"; limit= found=$T/found.$skill
        if [ ! -s "$found/proved" ]; then
            look_again; result=$?
            if [ $result = 0 ]; then put_on_one_of_many || break; continue; fi
            if [ $result != 3 ]; then if hourly; then stopped_by=$(when_over); break; fi; [ ! -s "$T/proved" ] || offers $result; fi
        fi
        if [ -z "$all_meant" ] || [ -s "$found/proved" ]; then echo "$skill" >> "$T/to_ask"
        elif [ -s "$found/why" ]; then tell "$skill: $(cat "$found/why")"
        else echo "$skill" >> "$T/not_found"; fi
    done 4< "$T/unclear"
}
many_closing() {   # what is said at the end
    if several "$T/not_found"; then tell "It was not found where these come from, so they were left out: $(listed_in "$T/not_found"). To turn one on, choose it by its number."
    elif [ -s "$T/not_found" ]; then tell "It was not found where this one comes from, so it was left out: $(cat "$T/not_found"). To turn it on, choose it by its number."; fi
    if [ -n "$stopped_by" ]; then
        host=github.com; tell "$(why_not)." "$([ ! -s "$T/turned" ] || echo "Automatic updates are on: $(listed_in "$T/turned"). ")Choose the rest again $stopped_by: the program will go on from the same place."
    elif [ -s "$T/turned" ]; then days=$want_days; tell "$(closing)"; else tell "Nothing was changed."; fi
}
many_on() {   # many_on [LINES to be said before]: turns on the skills of $T/picked, by itself as far as it can. all_meant: nobody has named them one by one, so only those are asked about whose source is proved but not certain. 1: back
    ask_days "$@" || return 1
    patient=1 nth=0 of=$(wc -l < "$T/picked" | tr -d ' ') stopped_by= column=$(awk '{ if (length > w) w = length } END { print w }' "$T/picked"); : > "$T/unclear"; : > "$T/turned"; turned_new=; tell ""
    while read -r skill <&4; do nth=$((nth + 1))
        take_up "$skill"; limit=
        if is_on "$skill"; then load "$ROOT/$skill"; id=
        elif [ -z "$(copy_of "$skill" own)" ]; then tell "$skill: left out, it is a link to where somebody develops it."; continue
        else
            busy "$skill: looking for where to update it from, $nth of $of"
            find_source; result=$?
            if [ $result != 0 ]; then
                if hourly; then stopped_by=$(when_over); break; fi
                offers $result; echo "$skill" >> "$T/unclear"; continue
            fi
        fi
        put_on_one_of_many || break
    done 4< "$T/picked"
    sort_unclear
    while [ -z "$stopped_by" ] && read -r skill <&5; do
        take_up "$skill"
        set_source skip; case $? in 0) put_on_one_of_many || break ;; 3) ;; 4) [ -z "$limit" ] || ! hourly || { stopped_by=$(when_over); break; } ;; *) break ;; esac
    done 5< "$T/to_ask"
    many_closing
}
put_on_one_of_many() {   # 1: GitHub's limit has come
    old_one=; ! is_on "$skill" || old_one=1
    if put_on report_row; then echo "$skill" >> "$T/turned"; [ -n "$old_one" ] || turned_new=1
    elif [ -s "$T/refusal" ]; then IFS=: read -r host limit < "$T/refusal"; ! hourly || { stopped_by=$(when_over); return 1; }; fi
    return 0
}
everyone() {   # all skills into $T/picked, but as add-all does: without those that are nothing but links to where somebody develops them, which go into $T/left
    while read -r skill; do
        if is_on "$skill" || [ -n "$(copy_of "$skill" own)" ]; then echo "$skill" >> "$T/picked"; else echo "$skill" >> "$T/left"; fi
    done < "$T/mine"
}
name_left() { while read -r n; do grep -qxF "$n" "$T/picked" || echo "$n"; done < "$T/left" > "$T/part"; left_out=
    [ -s "$T/part" ] || return 0
    left_out="Left out: $(listed_in "$T/part"), $(several "$T/part" && echo links || echo a link) to where somebody develops $(several "$T/part" && echo them || echo it)."
}
several_picked() {   # what to do with the skills of $T/picked, which are more than one. 1: back
    : > "$T/on"; while read -r skill; do ! is_on "$skill" || echo "$skill" >> "$T/on"; done < "$T/picked"
    skill=
    if [ ! -s "$T/on" ]; then many_on "Turning automatic updates on: $(listed_in "$T/picked")." ${left_out:+"$left_out"}; return $?; fi   # nothing to choose: as with a single one
    while :; do
        question "Chosen skills: $(listed_in "$T/picked"). What to do with them?" ${left_out:+"$left_out"}
        if cmp -s "$T/on" "$T/picked"; then row "Change how long new versions wait"; else row "Turn automatic updates on"; fi
        row "Turn automatic updates off"
        help=help_action; reply || return 1
        if [ "$chosen" = 2 ]; then turn_off "$T/on"; return 0; fi
        ! many_on || return 0
        skill=
    done
}
offer_skill() {   # once, when the first skill has been turned on
    question "Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?"
    row Yes; row No; back= help=help_agent
    ! reply || [ "$chosen" != 1 ] || give_skill
}
talk() {
    first_time=1 all_shown=; [ -z "$(turned_on)" ] || first_time=
    while :; do
        busy "Looking for installed skills"; skill= left_out= want_days= patient= all_meant=; rm -rf "${T:?}"/found.* "${T:?}"/asked.*; : > "$T/picked"; : > "$T/left"
        skills | while read -r n; do ! named "$n" || echo "$n"; done > "$T/mine"; count=$(wc -l < "$T/mine" | tr -d ' ')
        [ "$count" -gt 0 ] || { tell "No skills were found in the folders of known programs. Install a skill first, then start this again."; return 0; }
        while read -r skill; do if is_on "$skill"; then load "$ROOT/$skill"; printf '%s\tkept up to date from %s\n' "$skill" "$(label)"; else echo "$skill"; fi; done < "$T/mine" > "$T/shown"
        on=$(grep -c "$TAB" "$T/shown"); skill=
        if [ "$count" -gt 20 ] && [ -z "$all_shown" ]; then
            question "Installed skills: $count, of them kept up to date: $on."
            row "Show all skills, to choose among them"; row "Turn automatic updates on for all skills"; [ "$on" = 0 ] || row "Turn automatic updates off for all skills"
            back=Exit help=help_start; reply || return 0
            case $chosen in
                1) all_shown=1; continue ;;
                2) all_meant=1; everyone; name_left; [ -s "$T/picked" ] || { tell "" "$left_out"; continue; }; many_on ${left_out:+"$left_out"} || continue ;;
                3)  sed -n "s/$TAB.*//p" "$T/shown" > "$T/on"
                    question "Turn automatic updates off for all skills? Kept up to date now: $(listed_in "$T/on")."
                    row "Turn them off"; help=help_action; reply || continue
                    turn_off "$T/on" ;;
            esac
        else
            question "Installed skills found:"; cat "$T/shown" > "$T/rows"; row "Choose all"; wants=many help=help_start back=Exit
            [ -z "$all_shown" ] || back=Back
            under "Choose skills. If you need several, type the number of each."
            reply || { [ -n "$all_shown" ] || return 0; all_shown=; continue; }
            if echo "$chosen" | grep -qx "$((count + 1))"; then all_meant=1; everyone; fi
            for n in $chosen; do sed -n "${n}p" "$T/mine" >> "$T/picked"; done   # a clone that is chosen by its number is meant
            sort -fu "$T/picked" > "$T/part"; mv "$T/part" "$T/picked"; name_left
            [ -s "$T/picked" ] || { tell "" "$left_out"; continue; }
            if several "$T/picked" || { [ -n "$all_meant" ] && ! is_on "$(cat "$T/picked")"; }; then several_picked
            else read -r skill < "$T/picked"; [ -z "$left_out" ] || tell "" "$left_out"; left_out=; if is_on "$skill"; then one_on; else take_up "$skill"; one; fi; fi || continue
        fi
        new_name
        [ -n "$first_time" ] && [ -n "$(turned_on)" ] || continue
        first_time=; is_on "$NAME" || { skill=; offer_skill; }
    done
}

# ---- The start ----
usage() {   # in columns, as wide as it is
    note "$NAME $VERSION keeps the skills of AI agents up to date, in the background." "" \
        "  $NAME                                asks what to do: for people, in a terminal" \
        "  $NAME add <skill>                    keeps an installed skill up to date from now on" \
        "  $NAME add-all                        the same for every installed skill" \
        "  $NAME install <address> <programs>   installs a new skill into these programs, keeps it up to date" \
        "  $NAME status                         what is kept up to date and from where, what waits or failed" \
        "  $NAME remove <skill>                 turns the updates of a skill off; the skill stays" \
        "  $NAME remove-all                     the same for all skills; this program stays" \
        "  $NAME uninstall                      turns all updates off and deletes this program" \
        "  $NAME --version                      the version of this program" \
        "" \
        "  <skill>                                        the name of its folder; with add its address will do too" \
        "  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg" \
        "  <programs>                                     their names, for example Universal Antigravity LM Studio;" \
        "                                                 Universal is the folder that most programs read. Without any," \
        "                                                 install asks, or lists those found here" \
        "  --all                                          with install: all programs found here" \
        "  --safe-days N                                  with install, add, add-all: how many days a new version waits," \
        "                                                 from 0 to 30; without it $WAIT"
}
misused() { usage >&2; exit 2; }
parse() {
    typed=$* command=$1 target= want_days= programs_given= to_all= asking=; [ $# -eq 0 ] || shift
    while [ $# -gt 0 ]; do
        case $1 in
            --safe-days) good_days "${2-}" || die "--safe-days takes a number from 0 to 30. Nothing was changed."; want_days=$2; shift ;;
            --all) to_all=1 ;;
            -*) misused ;;
            *) if [ -z "$target" ]; then target=$1; elif [ "$command" = install ]; then programs_given="$programs_given $1"; else misused; fi ;;
        esac
        shift
    done
    case $command:$target:$want_days:$to_all in add:?*:*:|add-all::*:|install:?*|run:?*::|remove:*::|:::|status:::|remove-all:::|uninstall:::) ;; *) misused ;; esac
}
mark() { [ ! -d "$ITSELF/fresh" ] || : > "$ITSELF/fresh/$$"; }
bring_itself() {   # the program goes into its folder, if there is none there or an older one
    n=$(number "$SELF") && [ "$n" -ge "$(rank $VERSION)" ] && { mark; return 0; }
    from=$0
    if ! sound "$from" $VERSION; then   # it came through a pipe: there is no file to copy
        from=$T/program; web "$from" "raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.sh" && sound "$from" ||
            die "the program could not be downloaded once more. Nothing was installed."
    fi
    [ -e "$SELF" ] || mkdir -p "$ITSELF/fresh"
    mark
    settle_in "$from" || die "cannot write to $ROOT. Nothing was installed."
}

case $* in --version) say "$NAME $VERSION"; exit 0 ;; help) usage; exit 0 ;; esac
for word in "$@"; do case $word in --help|-h) usage; exit 0 ;; esac; done
parse "$@"
[ -n "$HOME" ] && [ -d "$HOME" ] || die "there is no home folder."
[ "$command" != run ] || ! grep -qx "day $(date +%Y-%m-%d)" "$ROOT/$target/state" 2>/dev/null || exit 0
T=$(mktemp -d) || die "there is no place for temporary files."
trap leave EXIT; trap 'exit 1' HUP INT TERM
for f in into agreed; do : > "$T/$f"; done
starts=; case $command in add|add-all|install|'') starts=1 ;; *) [ -f "$SELF" ] || die "it is not installed." ;; esac
case $command:$programs_given$to_all in :|install:) if terminal; then screen_on; elif [ -z "$command" ]; then die "it asks questions only in a terminal. Without one say what to do: $(echo "$NAME add <skill>" | whole), or add-all."; fi ;; esac
[ -n "$command" ] || [ ! "$0" -ef "$SELF" ] || say "$NAME $VERSION"
busy "Getting ready"
if [ -n "$starts" ]; then able; mark; [ ! "$0" -ef "$SELF" ] || note_moved; fi
if [ ! "$0" -ef "$SELF" ]; then
    [ -z "$starts" ] || bring_itself
    calm; rm -rf "${T:?}"; exec sh "$SELF" "$@"
fi
[ "$command" = run ] || go_on_leaving
case $command in
    '') talk ;;
    add) add "$target" ;;
    add-all) add_all; result=$?; new_name; exit $result ;;
    install) install ;;
    status) status ;;
    remove) remove_one "$target" ;;
    remove-all) remove_all ;;
    uninstall) uninstall ;;
    run) run "$target" ;;
esac
exit; }
