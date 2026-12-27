#!/bin/sh
# skill-refresher: keeps the skills of AI agents up to date in the folders of every harness, in the background.
# macOS and Linux. Windows has its twin, skill-refresher.ps1: change both together. How it works: ARCHITECTURE.md.
VERSION=2
{ # Read whole before anything runs: half a download does nothing, and the file may be replaced while it runs.
NAME=skill-refresher
OWNER=Elexort NUMBER=1513520631   # the repository the program renews itself from; the number outlives a renaming
WEB=https://
TASK=1                            # the form of the scheduler's task; another number has every task made anew
PAUSES="60 600"                   # seconds before the second and the third attempt of a background run

# The folders of the harnesses, relative to the home folder; the same in both scripts.
SHARED=".agents/skills"
# Not known to read the shared folder: --force-install puts the skill here too.
OWN="
.adal/skills .aider-desk/skills .astrbot/data/skills .bob/skills .claude/skills .codeartsdoer/skills
.codebuddy/skills .codemaker/skills .codewhale/skills .comate/skills .continue/skills .cuga/skills .dsh/skills
.easyclaw/skills .gemini/config/skills .gitlab/duo/skills .hermes/skills .iflow/skills .inferencesh/skills
.jcode/skills .kode/skills .letta/skills .lingma/skills .lmstudio/skills .moxby/skills .neovate/skills
.omp/agent/skills .ona/skills .openclaude/skills .openclaw-autoclaw/skills .openclaw/skills .purecode/skills
.qclaw/skills .qoderwork/skills .snowflake/cortex/skills .studio/skills .terramind/skills .tinycloud/skills
.tirion/user/skills .trae-cn/skills .trae/skills .verdent/skills .workbuddy-ai/skills .workbuddy/skills
AppData/Local/hermes/skills
"
# These read the shared folder as well, or are older places: a skill put here too would show up twice.
ALSO="
.augment/skills .autohand/skills .clawdbot/skills .cline/skills .codeium/windsurf/skills .codestudio/skills
.codex/skills .commandcode/skills .config/agents/skills .config/amp/skills .config/crush/skills .config/devin/skills
.config/goose/skills .config/kimchi/harness/skills .config/opencode/skills .copilot/skills .cursor/skills
.deepagents/agent/skills .devin/skills .factory/skills .firebender/skills .forge/skills .fx/skills .gemini/antigravity-cli/skills
.gemini/antigravity/skills .gemini/skills .grok/skills .jazz/skills .junie/skills .kilo/skills .kilocode/skills
.kimi-code/skills .kimi/skills .kiro/skills .mcpjam/skills .minimax/skills .moltbot/skills .mux/skills
.opencode/skills .openhands/skills .pi/agent/skills .pochi/skills .posit/assistant/skills .qoder-cn/skills
.qoder/skills .qwen/skills .reasonix/skills .roo/skills .rovo/skills .rovodev/skills .tabnine/agent/skills
.vibe/skills .warp/skills .windsurf/skills .zcode/skills .zencoder/skills AppData/Roaming/reasonix/skills forge/skills
"
# A variable that puts the first part of the folder's path elsewhere.
MOVED="CLAUDE_CONFIG_DIR=.claude CODEX_HOME=.codex XDG_CONFIG_HOME=.config AUTOHAND_HOME=.autohand GROK_HOME=.grok HERMES_HOME=.hermes
OPENCLAW_STATE_DIR=.openclaw QWEN_HOME=.qwen REASONIX_HOME=.reasonix VIBE_HOME=.vibe"

export LC_ALL=C   # names are bytes here: whatever letters they have, they come through as they are
ROOT=$HOME/.$NAME
SELF=$ROOT/$NAME.sh
ITSELF=$ROOT/.program            # the program's own state; no skill has a name that begins with a dot
LINK=$HOME/.local/bin/$NAME
AGENTS=$HOME/Library/LaunchAgents
UNITS=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
STAMPS=${XDG_DATA_HOME:-$HOME/.local/share}/systemd/timers
OS=$(uname)
if command -v sha1sum >/dev/null; then SHA1=sha1sum; elif command -v openssl >/dev/null; then SHA1='openssl sha1 -r'; else SHA1=shasum; fi
if curl -Z --version >/dev/null 2>&1; then TOGETHER='-Z --parallel-max'; else TOGETHER=; fi

say() { printf '%s\n' "$@"; }
die() { printf '%s: %s\n' "$NAME" "$*" >&2; exit 1; }
terminal() { [ -t 1 ] && (: < /dev/tty) 2>/dev/null; }   # an agent's shell may well have /dev/tty, but not the first
ask() { printf '%s ' "$1"; IFS= read -r answer < /dev/tty || { echo; exit 1; }; }
called() {   # how to call the program from here
    c=$(command -v "$NAME") && [ "$c" -ef "$SELF" ] && echo "$NAME" || echo "\"$SELF\""
}
date_of() {   # date_of SECONDS FORMAT
    if [ "$OS" = Darwin ]; then date $3 -r "$1" "$2"; else date $3 -d "@$1" "$2"; fi
}
seconds_of() {   # "Sun, 27 Dec 2026 08:09:20 GMT"
    if [ "$OS" = Darwin ]; then date -j -u -f '%a, %d %b %Y %H:%M:%S GMT' "$1" +%s; else date -u -d "$1" +%s; fi 2>/dev/null
}
blob() { { printf 'blob %s\0' "$(wc -c < "$1" | tr -d ' ')"; cat "$1"; } | $SHA1 | cut -c1-40; }   # git's hash of a file
hashes() {   # "hash", or "hash|hash": a clone made on Windows has other line ends than the repository
    blob "$1"
    ! grep -q "$(printf '\r')" "$1" || { tr -d '\r' < "$1" > "$T/lf"; blob "$T/lf"; }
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
# version, waiting: the version is the hash of the list of the skill's files; _at is a commit to take it from.
# seen: when we first saw the version that waits, by the host's clock: this machine's may be wrong, and the date in
# a commit is set by its author. day: when we last asked, by this machine's clock; it only decides when to ask.
# dir: a folder that is kept up to date; "new" is one that does not have the version yet, "add" one still to be made.
# other: a folder left alone, with the hash of its SKILL.md. file: the version's files. old: files of earlier
# versions, which go if nobody has changed them. changed: the commits before and after the last update, for people.
KEYS="host repo id path days task day head version version_at waiting waiting_at seen refused gone missing error changed"
load() {   # load FOLDER
    S=$1
    for k in $KEYS; do eval "$k="; done
    for k in dir other file old; do : > "$T/$k"; done
    : > "$T/now"
    [ -f "$S/state" ] && [ "$(head -n 1 "$S/state")" = 1 ] || return 1
    while IFS= read -r line; do
        k=${line%% *} v=${line#* }
        case " $KEYS " in *" $k "*) eval "$k=\$v" ;; esac
    done < "$S/state"
    for k in dir other file old; do sed -n "s/^$k //p" "$S/state" > "$T/$k"; done
}
new_skill() { load /nowhere; skill=$1 created= gone_from= elsewhere= ref= branch= proof=; }
still_ours() { [ -f "$S/state" ] && [ "$(readlink "$S/lock")" = $$ ]; }   # or was the skill removed meanwhile, and perhaps turned on anew?
save() {
    still_ours || [ "$1" = first ] || exit 0
    { echo 1
      for k in $KEYS; do eval "printf '%s %s\n' $k \"\$$k\""; done
      for k in dir other file old; do sed "s/^/$k /" "$T/$k"; done; echo end; } > "$S/state.new" 2>/dev/null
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
web() {   # web FILE ADDRESS [OPTION…]: sets code; true if it is 200
    f=$1 u=$WEB$2; shift 2; : > "$f"
    code=$(curl -sL --proto "=${WEB%%:*}" --proto-redir "=${WEB%%:*}" --connect-timeout 20 --max-time 120 --max-filesize 100000000 -A "$NAME" \
        -D "$T/headers" -o "$f" -w '%{http_code}' "$@" "$u" 2>/dev/null)
    limit=
    case $code in 403|429) limit=$(header x-ratelimit-reset); limit=${limit:-0} ;; esac
    [ "$code" = 200 ]
}
header() { tr -d '\r' < "$T/headers" | awk -v h="$1:" 'tolower($1) == h { sub(/^[^ ]* */, ""); v = $0 } END { print v }'; }
many() {   # many AT_ONCE [OPTION…]: takes every "FILE ADDRESS" of $T/get into $T
    n=$1; shift
    [ -s "$T/get" ] || return 0
    awk -v w="$WEB" '{ printf "url = \"%s%s\"\noutput = \"%s\"\n", w, $2, $1 }' "$T/get" > "$T/list"
    (cd "$T" && curl -sfL ${TOGETHER:+$TOGETHER $n} --proto "=${WEB%%:*}" --proto-redir "=${WEB%%:*}" --connect-timeout 20 --max-time 300 --max-filesize 100000000 \
        -A "$NAME" "$@" -K list 2>/dev/null)
}
why_not() {   # why did the host not answer?
    case $limit in
        '') echo "$host did not answer, or there is no network" ;;
        0) echo "$host refuses for now: too many requests from this internet address; try again in an hour" ;;
        *) echo "$host refuses until $(date_of "$limit" +%H:%M): too many requests from this internet address" ;;
    esac
}
label() {   # exa-labs/agent-skills, GitHub
    case $host in github.com) echo "$repo, GitHub" ;; gitlab.com) echo "$repo, GitLab" ;; *) echo "$repo, Codeberg" ;; esac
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
    curl -s --connect-timeout 20 --max-time 60 -A "$NAME" -H 'Git-Protocol: version=2' -o /dev/null -w '%{http_code}' \
        "$WEB$1.git/info/refs?service=git-upload-pack" | grep -qx -e 401 -e 403 -e 404 -e 451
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
about() {   # about [KNOWN]: sets id, repo, its present name, and created; KNOWN: what was asked before will do
    number=$id
    k=$T/repo.$(printf %s "$host/$repo" | tr / _ | tr A-Z a-z)
    if [ -z "$1" ] || [ ! -s "$k" ]; then
        web "$T/about" "$(api)" || return 1
        case $host in gitlab.com) name=path_with_namespace ;; *) name=full_name ;; esac
        json "id $name created_at" < "$T/about" | tail -n 1 > "$k"
    fi
    read -r id repo created < "$k"
    # Codeberg cannot be asked by number: another repository may stand under the name by now.
    [ -z "$number" ] || [ "$id" = "$number" ] || { id=$number code=404; return 1; }
}
renamed() { was=$repo; about && [ "$repo" != "$was" ]; }

# The files of a folder with git's hash of each, "mode hash name" on a line. 1: no answer, 2: there is no such folder.
list() {   # list COMMIT FOLDER FILE
    whole=$T/tree.$(printf %s "$host/$repo@$1" | tr / _)
    if [ -s "$whole" ]; then
        awk -v d="$2" '{ p = substr($0, 49) } d == "" { print; next } index(p, d "/") == 1 { print substr($0, 1, 48) substr(p, length(d) + 2) }' "$whole" > "$3"
        [ -s "$3" ] || return 2
        return 0
    fi
    page=1; : > "$T/rows"
    while :; do
        d=$(encode "$2") k=sha per=0
        case $host in
            github.com) u="git/trees/$1${2:+:$d}?recursive=1" ;;
            gitlab.com) k=id per=100; u="repository/tree?path=$d&ref=$1&recursive=true&per_page=100&page=$page" ;;
            *) per=1000; u="git/trees/$1${2:+:$d}?recursive=true&per_page=1000&page=$page" ;;
        esac
        web "$T/page" "$(api)/$u" || { case $code in 404|422) return 2 ;; esac; return 1; }
        json "mode type $k path" < "$T/page" > "$T/part"; cat "$T/part" >> "$T/rows"
        [ $per -gt 0 ] && [ "$(wc -l < "$T/part")" -ge $per ] || break
        page=$((page + 1)); [ $page -lt 40 ] || return 1
    done
    ! grep -q '"truncated": *true' "$T/page" || [ $per = 1000 ] || return 1
    cut="$2/"; [ "$host" = gitlab.com ] && [ -n "$2" ] || cut=
    awk -F'\t' -v cut="${#cut}" '$2 != "tree" { print $1, $3, substr($4, cut + 1) }' "$T/rows" | sort -k3 > "$3"
    [ -s "$3" ] || return 2
    [ -n "$2" ] || cp "$3" "$whole"
}
# What the main branch has now, as one moment: the author may push between two requests. Sets commit and host_now.
moment() {   # moment FOLDER FILE; answers as list does
    for try in 1 2 3; do
        refs || { case $code in 401|404) return 2 ;; esac; return 1; }
        at=$commit tree=$T/tree.$(printf %s "$host/$repo@HEAD" | tr / _)
        if [ -s "$tree" ] && [ "$(cut -d' ' -f1 "$tree.at" 2>/dev/null)" = "$at" ]; then list HEAD "$1" "$2"; return $?; fi
        rm -f "${tree:?}"; list HEAD "$1" "$2"; listed=$?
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
history() {   # history COMMIT FILE: the commits that changed it, the newest first, into $T/changes
    f=$(encode "$2") page=1; : > "$T/changes"
    if [ "$host" = github.com ] && web "$T/feed" "github.com/$repo/commits/$1/$f.atom"; then   # not counted, 20 changes
        grep -o 'Commit/[0-9a-f]\{40\}' "$T/feed" | cut -d/ -f2 > "$T/changes"
        [ "$(wc -l < "$T/changes")" -ge 20 ] || return 0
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
        [ $page -gt 1 ] || : > "$T/changes"
        cat "$T/part" >> "$T/changes"
        [ "$(wc -l < "$T/part")" -ge $per ] || return 0
        page=$((page + 1))
    done
}
before() {   # sets old: the latest commit that is as old as the wait, by the host's own log; empty if it does not tell. 1: no answer
    n=${days:-${want_days:-3}}; k=$T/before.$(printf %s "$host/$repo@$n" | tr / _); old=
    if [ ! -f "$k" ]; then
        logged "$n" || return 1
        old=$logged
        # A branch younger than that answers with its oldest state, like one that nobody has touched since.
        [ -z "$old" ] || { logged 9999 || return 1; [ "$logged" != "$old" ] || branch_old_enough || { [ $? = 1 ] || return 1; old=; }; }
        echo "$old" > "$k"
    fi
    read -r old < "$k"
}
logged() {   # logged DAYS: sets logged, the commit of so many days ago
    logged= at=HEAD%40%7B$1.days.ago%7D
    case $host in
        github.com) web "$T/feed" "github.com/$repo/commits/$at.atom" && logged=$(grep -o 'Commit/[0-9a-f]\{40\}' "$T/feed" | head -n 1 | cut -d/ -f2) ;;
        gitlab.com) return 0 ;;
        *) web "$T/page" "$(api)/commits?sha=$at&limit=1&stat=false&files=false&verification=false" && logged=$(json 'html_url sha' < "$T/page" | cut -f2 | head -n 1) ;;
    esac
    case $code in 200|404|422) ;; *) return 1 ;; esac
}
branch_old_enough() {   # was the main branch made before the last n days? 1: no, or the host does not tell; 2: no answer
    [ "$host" = github.com ] || return 1
    [ -n "$branch" ] || refs || return 2
    web "$T/page" "$(api)/activity?ref=refs/heads/$(encode "$branch")&activity_type=branch_creation" || { case $code in 404|422) return 1 ;; esac; return 2; }
    older "$(json 'timestamp activity_type' < "$T/page" | cut -f1 | sort | tail -n 1)" "$n"
}
older() {   # older 2026-12-27T10:00:00Z DAYS
    stamp=$(printf %s "$1" | tr -dc 0-9 | cut -c1-14)
    [ "${stamp:-99999999999999}" -lt "$(date_of $((host_now - $2 * 86400)) +%Y%m%d%H%M%S -u)" ]
}
versions() {   # versions FOLDER: "hash commit folder" for each commit of $T/changes
    n=1000; rm -f "$T"/v1*; m=${1:+$1/}SKILL.md
    while read -r at; do n=$((n + 1))
        case $host in gitlab.com) echo "v$n $(api)/repository/files/$(encode "$m" | sed 's,/,%2F,g')?ref=$at" ;; *) echo "v$n $(raw "$at" "$m")" ;; esac
    done < "$T/changes" > "$T/get"
    case $host in github.com) many 20 ;; gitlab.com) many 20 -I ;; *) many 4 -I ;; esac   # these two tell the hash without the file
    n=1000; while read -r at; do n=$((n + 1)); [ -f "$T/v$n" ] || continue
        if [ "$host" = github.com ]; then v=$(blob "$T/v$n")
        else v=$(tr -d '\r"' < "$T/v$n" | awk 'tolower($1) ~ /^(x-gitlab-blob-id|etag):$/ && length($2) == 40 { v = $2 } END { print v }'); fi
        echo "$v $at $1"
    done < "$T/changes"
}
# Is one of these hashes a version that SKILL.md ever had in the source? Follows the folder where it moved. Sets
# hit, "commit folder". 1: no, 2: no answer. What was read stays in $T/past.* for the next copy.
proved() {   # proved HASHES, with | between
    past=$T/past.$(printf %s "$host/$repo/$path" | tr / _)
    if [ ! -f "$past" ]; then
        before || return 2
        : > "$past"
        # A version younger than the wait is not downloaded here either.
        if [ -n "$old" ]; then echo "$old $path"; elif [ "$host" != github.com ]; then echo "HEAD $path"; fi > "$past.next"
    fi
    while :; do
        hit=$(grep -E "^($1) " "$past" | head -n 1 | cut -d' ' -f2-)
        [ -z "$hit" ] || return 0
        if [ -s "$past.next" ]; then
            read -r from folder < "$past.next"
            history "$from" "${folder:+$folder/}SKILL.md" || return 2
            versions "$folder" > "$T/more"; cat "$T/more" >> "$past"; : > "$past.next"
            [ ! -s "$T/more" ] || tail -n 1 "$T/more" > "$past.first"
        elif [ -s "$past.first" ]; then   # where was it before its first change here?
            read -r oldest from folder < "$past.first"
            list "$from%5E" '' "$T/then"; case $? in 1) return 2 ;; 2) break ;; esac
            in=$(where "$T/then" "$1|$oldest" "$folder") && echo "$from%5E ${in#/}" > "$past.next" || break
            : > "$past.first"
        else break; fi
    done
    # What came out within the days of the wait: ask for the hashes alone. Each costs one of the 60 requests.
    [ "$host" = github.com ] && [ ! -f "$past.young" ] || return 1
    history HEAD "${path:+$path/}SKILL.md" || return 2
    while read -r at; do grep -q " $at " "$past" || echo "$at"; done < "$T/changes" | head -n 5 > "$past.young"
    while read -r at; do
        list "$at" "$path" "$T/then"; case $? in 1) rm -f "$past.young"; return 2 ;; 2) continue ;; esac
        echo "$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/then") $at $path" >> "$past"
    done < "$past.young"
    hit=$(grep -E "^($1) " "$past" | head -n 1 | cut -d' ' -f2-)
    [ -n "$hit" ]
}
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
locate() {   # locate HASHES [FOLDER]: sets path to where the skill is now. 1: no answer, 2: it is not there
    moment '' "$T/all" || return $?
    if in=$(where "$T/all" "$1" '' "$2"); then path=${in#/}; return 0; fi
    # The folder may have another name than the skill: look inside, but not into what is younger than the wait.
    before; [ -n "$old" ] || return 2
    grep -E '[ /]SKILL\.md$' "$T/all" | cut -c49- > "$T/names"
    n=1000; rm -f "$T"/v1*; while read -r p; do n=$((n + 1)); echo "v$n $(raw "$old" "$p")"; done < "$T/names" > "$T/get"
    many 20
    n=1000; while read -r p; do n=$((n + 1)); [ "$(inner_name "$T/v$n")" = "$skill" ] || continue
        path=${p%SKILL.md}; path=${path%/}; return 0
    done < "$T/names"
    return 2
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
recorded() {   # recorded FOLDER
    path= from_gh= elsewhere=; e=$(record "$1" github-repo)
    if [ -n "$e" ]; then path=$(record "$1" github-path) from_gh=1
    elif [ -e "$1/.git" ]; then
        ! git_works || e=$(git -C "$1" config remote.origin.url 2>/dev/null)
    else
        e=$(json '@ sourceUrl skillPath' 2>/dev/null < "$HOME/.agents/.skill-lock.json" | awk -F'\t' -v n="$skill" '$1 == n { print $2 "\t" $3; exit }')
        path=${e#*	}; path=${path%SKILL.md}; path=${path%/} e=${e%%	*}
    fi
    [ -n "$e" ] || return 1
    e=$(printf %s "$e" | sed 's,^\([a-z]*://\)[^/@]*@,\1,')   # there may be a password in it, and it is shown
    understand "$(printf %s "$e" | sed 's,^git@\([^:]*\):,https://\1/,; s,^ssh://,https://,')" >/dev/null || { elsewhere=$e; return 2; }
}
record() { sed -n "2,/^---/s/^ *$2: *//p" "$1/SKILL.md" 2>/dev/null | tr -d "\r\"'" | head -n 1; }

# Asks everyone at once who may have the skill, keeps those that ever had this very file, and proves them by their
# history. Leaves lines "installs stars since host repo folder" in $T/proved, $T/similar (had it, not proved) and $T/lost
# (had it, but have no such skill now). 1: a limit of requests stopped it.
search() {   # search FILE [first]
    wanted=$(hashes "$1" | paste -sd'|' -); : > "$T/proved"; : > "$T/similar"; : > "$T/lost"
    rm -f "$T/cat" "$T/gh" "$T/gl"
    echo "cat skills.sh/api/search?q=$skill&limit=100
gh api.github.com/search/repositories?q=$skill+in:name&per_page=30
gl gitlab.com/api/v4/projects?search=$skill&per_page=30&order_by=star_count" > "$T/get"
    busy=$(many 3 -m 20 -w '%{http_code}\n' | grep -c -e 403 -e 429)
    for f in cat gh gl; do [ -f "$T/$f" ] || : > "$T/$f"; done
    json 'name installs source' < "$T/cat" | awk -F'\t' -v n="$skill" 'tolower($1) == tolower(n) { print $2 + 0, 0, "-", "github.com", $3 }' | sort -k1,1nr > "$T/from.1"
    json 'stargazers_count created_at full_name' < "$T/gh" | awk -F'\t' '{ print 0, $1 + 0, substr($2, 1, 7), "github.com", $3 }' > "$T/from.2"
    json 'star_count created_at path_with_namespace' < "$T/gl" | awk -F'\t' '{ print 0, $1 + 0, substr($2, 1, 7), "gitlab.com", $3 }' > "$T/from.3"
    # A repository read for another skill may have this very file: no search names it, but it is at hand.
    for f in "$T"/tree.*.at; do [ ! -f "$f" ] || ! grep -qE "^[0-9]+ ($wanted) (.*/)?SKILL\.md$" "${f%.at}" || echo "0 0 - $(cut -d' ' -f2- "$f")"; done > "$T/from.4"
    for f in 1 2 3 4; do awk -v from=$f '{ print (NR > 5 && from < 4), $0 }' "$T/from.$f"; done |
        grep -E '^[01] [0-9]+ [0-9]+ [-0-9]+ [a-z.]+ [A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)+$' |
        awk '{ k = tolower($5 "/" $6); r[k] = $5 " " $6; i[k] += $2; s[k] += $3; if ($4 != "-" || !d[k]) d[k] = $4; if (!$1) first[k] = 1 }
            END { for (k in r) print !(k in first), i[k], s[k], d[k], r[k] }' > "$T/named"
    # The right one is nearly always among the first five of each place; the others are asked if it was not.
    for later in 0 1; do
        grep "^$later " "$T/named" | cut -d' ' -f2- | rank > "$T/found"
        had_it && sift "$2" || return 1
        [ ! -s "$T/proved" ] || break
    done
}
had_it() {   # which of $T/found have a file that is wanted? Into $T/maybe. 1: refused
    # The no is certain, the yes is not: GitHub keeps a repository's files together with those of its forks.
    : > "$T/yes"
    printf '%s\n' "$wanted" | tr '|' '\n' > "$T/hashes"
    while read -r h <&6; do
        printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$h" > "$T/ask"
        n=1000; rm -f "${T:?}"/v1*; while read -r _ _ _ host repo; do n=$((n + 1)); echo "v$n $host/$repo.git/git-upload-pack"; done < "$T/found" > "$T/get"
        many 20 -m 30 -w '%{http_code} %{url_effective}\n' -H 'Git-Protocol: version=2' -H 'Content-Type: application/x-git-upload-pack-request' --data-binary @ask > "$T/codes"
        n=1000; while read -r row; do n=$((n + 1)); head -c 64 "$T/v$n" 2>/dev/null | grep -aq PACK && echo "$row"; done < "$T/found" >> "$T/yes"
        grep '^4' "$T/codes" > "$T/refused"
        while read -r code u; do
            u=${u#"$WEB"}; [ "$code" != 429 ] && no_repository "${u%.git/*}" || { host=${u%%/*} limit=0; return 1; }
        done < "$T/refused"
    done 6< "$T/hashes"
    sort -u "$T/yes" | rank > "$T/maybe"
}
sift() {   # proves those of $T/maybe
    while read -r installs stars since host repo <&3; do
        id= path=
        locate "$wanted"; case $? in 1) [ -z "$limit" ] || return 1; continue ;; 2) echo "$installs $stars $since $host $repo" >> "$T/lost"; continue ;; esac
        proved "$wanted"; case $? in
            0) echo "$installs $stars $since $host $repo $path" >> "$T/proved"; [ -z "$1" ] || return 0 ;;
            1) echo "$installs $stars $since $host $repo $path" >> "$T/similar" ;;
            2) [ -z "$limit" ] || return 1 ;;
        esac
    done 3< "$T/maybe"
}
rank() { sort -k1,1nr -k2,2nr -k5; }   # which of several sources is the first: by installs, then by stars
details() {   # details FILE: the stars and the first month of those that only the catalogue named; one request, not one of the 60
    q=$(awk '$3 == "-" && $4 == "github.com" { printf "repo:%s+", $5 }' "$1"); [ -n "$q" ] || return 0
    web "$T/page" "api.github.com/search/repositories?q=${q}fork:true&per_page=100" || return 0
    json 'full_name stargazers_count created_at' < "$T/page" | awk 'NR == FNR { s[tolower($1)] = $2; d[tolower($1)] = substr($3, 1, 7); next }
        $3 == "-" && (tolower($5) in s) { $2 = s[tolower($5)]; $3 = d[tolower($5)] } { print }' - "$1" > "$T/part" && cp "$T/part" "$1"
}

# ---- Folders ----
note_moved() {   # the scheduler's starts do not have a shell's variables, so the folders they name are written down
    for m in $MOVED; do
        eval "v=\$${m%%=*}"; v=${v%/}; m=${m#*=}
        case $v in /*) ;; *) continue ;; esac
        [ "$v" != "$HOME/$m" ] && [ -d "$v" ] && [ "$(printf %s "$v" | wc -l)" -eq 0 ] || continue
        for d in $OWN; do case $d in "$m"/*) echo "own $v/${d#"$m/"}" ;; esac; done
        for d in $ALSO; do case $d in "$m"/*) echo "also $v/${d#"$m/"}" ;; esac; done
    done | while IFS= read -r line; do grep -qxF "$line" "$ITSELF/folders" 2>/dev/null || echo "$line" >> "$ITSELF/folders"; done
}
folders() {   # folders [own]: every folder that skills may be in; own: the shared one and those of the harnesses that do not read it
    for d in $SHARED $OWN; do echo "$HOME/$d"; done
    if [ -n "$1" ]; then sed -n 's/^own //p' "$ITSELF/folders" 2>/dev/null; return 0; fi
    for d in $ALSO; do echo "$HOME/$d"; done
    sed 's/^[a-z]* //' "$ITSELF/folders" 2>/dev/null
}
straight() { case $1 in "$HOME"/*) echo "$(cd "$HOME" && pwd -P)${1#"$HOME"}" ;; *) echo "$1" ;; esac; }   # the same place without the links above the home folder
in_git() {   # is it inside a git checkout?
    p=$1
    while [ -n "$p" ] && [ "$p" != / ]; do [ ! -e "$p/.git" ] || return 0; p=$(dirname "$p"); done
    return 1
}
real_path() {   # follows links; the last part may be missing
    p=$1
    for i in 1 2 3 4 5 6 7 8; do
        [ -L "$p" ] || break
        l=$(readlink "$p"); case $l in /*) p=$l ;; *) p=$(dirname "$p")/$l ;; esac
    done
    r=$(cd "$(dirname "$p")" 2>/dev/null && pwd -P) && echo "${r%/}/$(basename "$p")"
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
shown() { printf %s "$1" | tr -cs ' -~' '?'; }   # a name from a repository, safe for the screen
named() { case $1 in ''|[.-]*|*[!A-Za-z0-9._-]*) return 1 ;; esac; }

# Goes over the folders: drops those that are gone, takes new ones with this very skill, leaves others alone.
look() {   # sets unasked, if there was no answer about a new one: it is asked about the next time
    unasked=; : > "$T/dir.new"; : > "$T/other.new"; folders > "$T/folders"
    while IFS= read -r d <&5; do
        t=$d/$skill
        [ -e "$t" ] || [ -L "$t" ] || grep -q '^add ' "$T/dir" || continue
        real=$(real_path "$t") || continue
        was=$(grep -xF -e "ok $real" -e "new $real" -e "add $real" "$T/dir" | cut -d' ' -f1)
        [ -f "$t/SKILL.md" ] || [ "$was" = add ] || { [ -n "$was" ] && [ -d "$real/.$NAME" ]; } || continue
        ! cut -d' ' -f2- "$T/dir.new" "$T/other.new" | grep -qxF "$real" || continue
        if by_link "$real" "$(straight "$d")/$skill"; then echo "link $real" >> "$T/other.new"; continue; fi
        ours "$real"; case $? in
            0) echo "${was:-new} $real" >> "$T/dir.new" ;;
            1) echo "${h:--} $real" >> "$T/other.new" ;;
            2) unasked=1 ;;
        esac
    done 5< "$T/folders"
    mv "$T/dir.new" "$T/dir"; mv "$T/other.new" "$T/other"
}
ours() {   # ours FOLDER: is the skill in it the one from the source? 1: no, 2: no answer. Sets h, the hash of its SKILL.md
    [ -f "$1/SKILL.md" ] || return 0
    [ -r "$1/SKILL.md" ] || { h=-; [ -n "$was" ]; return $?; }
    h=$(hashes "$1/SKILL.md" | paste -sd'|' -) all=$h h=${h%%|*}
    if [ -e "$1/.git" ]; then
        [ -z "$path" ] && git_works || return 1
        [ -z "$was" ] || return 0
        all=$(git -C "$1" rev-parse HEAD:SKILL.md 2>/dev/null || echo "$h")
    fi
    ! cat "$T/file" "$T/old" "$T/now" | grep -qE "(^| )($all) SKILL\.md$" || return 0
    # A person has edited it, or has put another skill in its place? It is the same one while most of its lines are there.
    [ -z "$was" ] || ! alike "$S/SKILL.md" "$1/SKILL.md" || return 0
    [ -n "$adding" ] || ! grep -qxF "$h $1" "$T/other" || return 1
    # gh writes lines of its own into the file, so its hash is in no history, but these lines tell where it is from.
    e=$(record "$1" github-repo) p=$(record "$1" github-path)
    if [ "$(printf %s "${e#*://}" | tr A-Z a-z)" = "$(printf %s "$host/$repo" | tr A-Z a-z)" ] && [ "${p##*/}" = "${path##*/}" ]; then
        e=$(record "$1" github-tree-sha); case $e in ''|*[!0-9a-f]*) return 0 ;; esac
        list "$e" '' "$T/then" && cut -d' ' -f2- "$T/then" >> "$T/old"
        [ $? != 1 ]; return $(($? * 2))
    fi
    proved "$all"; case $? in
        0) proof=${hit%% *}; list "$proof" "${hit#* }" "$T/then"; case $? in 0) cut -d' ' -f2- "$T/then" >> "$T/old" ;; 1) return 2 ;; esac; return 0 ;;
        2) return 2 ;;
    esac
    [ "$asking" = yes ] || return 1
    say "" "The copy in $1"
    say "is no version of $skill that was ever published at $(label)."
    say "It is another skill of the same name, or somebody has changed it by hand."
    ask "Replace it with the published one and keep it up to date too? Files of your own stay. [y/N] >"
    case $answer in [Yy]*) return 0 ;; esac
    return 1
}
alike() {   # alike OUR_LAST_SKILL.MD FILE: is more than half of it there? What every skill of the name has does not count
    awk '{ sub(/\r$/, "") } !NF || /^---$/ || /^name:/ { next } FILENAME == ARGV[1] { if (!a[$0]++) n++; next } ($0 in a) && !b[$0]++ { c++ } END { exit !(n && c * 2 > n) }' "$1" "$2" 2>/dev/null
}
claim() {   # --force-install: the shared folder and every harness that does not read it, where there is nothing yet
    folders own > "$T/folders"
    while IFS= read -r d; do
        t=$d/$skill
        [ "$d" = "$HOME/$SHARED" ] || [ -d "${d%/skills}" ] || continue
        if [ -e "$t" ] || [ -L "$t" ]; then
            [ -e "$t/SKILL.md" ] || say "$t is there, but has no SKILL.md: left alone."
        elif mkdir -p "$d" 2>/dev/null; then
            real=$(real_path "$t") || continue   # it may be in the list still, though somebody has deleted it
            R=$real awk '{ p = $0; sub(/^[a-z]+ /, "", p) } p != ENVIRON["R"]' "$T/dir" > "$T/dir.new"; echo "add $real" >> "$T/dir.new"; mv "$T/dir.new" "$T/dir"
        fi
    done < "$T/folders"
}

# ---- An update ----
unfit() {   # unfit LIST: why this version cannot be installed; nothing if it can
    case_blind=; [ ! -d "$ROOT/.PROGRAM" ] || case_blind=1
    awk -v blind="$case_blind" -v ours=".$NAME/" '
        { p = substr($0, 49); l = tolower(p); q = "/" l "/" }
        p == "SKILL.md" { ok = 1 }
        NR > 2000 { print "it has too many files"; exit }
        $1 == "120000" { print "it has a link in it, " p; exit }
        $1 == "160000" { print "it has another repository in it, " p; exit }
        p ~ /[\\[:cntrl:]]/ || q ~ /\/\.\.?\// || q ~ /\/\// || q ~ /\/\.git\// || index(l, ours) == 1 || p ~ /^ | $/ { print "it has a file with a name that is not allowed, " p; exit }
        blind != "" && seen[l]++ { print "two of its files differ only in case, " p; exit }
        END { if (!ok) print "it has no SKILL.md" }' "$1" | head -n 1 | tr -cs ' -~\n' '?'
}
learn() {   # asks what is new. 1: no answer
    error=
    refs || case $code in 401|404) commit= ;; *) return 1 ;; esac
    if [ -z "$commit" ] || [ "$commit" != "$head" ] || due; then
        # The commit was asked for by name, and the name may be a stranger's by now.
        current "$path" "$T/now"; case $? in
            0) gone= ;;
            1) return 1 ;;
            2) gone="its author has removed it from the repository" ;;
            3) gone="the repository is no longer there" commit= ;;
        esac
        head=$commit
        if [ -n "$gone" ]; then waiting=
        else
            v=$(version_of "$T/now")
            if [ "$v" = "$version" ]; then waiting= version_at=$commit
            else
                [ "$v" = "$waiting" ] || { waiting=$v seen=$host_now refused=$(unfit "$T/now"); }
                waiting_at=$commit
            fi
        fi
    fi
    [ -z "$force" ] || [ -n "$gone" ] || claim
    look; [ -z "$gone" ] || unasked=   # nobody can answer
    if [ -s "$T/dir" ]; then missing=; else missing=${missing:-$host_now}; fi
}
due() { [ -n "$waiting" ] && [ -z "$refused" ] && [ $((host_now - seen)) -ge $((days * 86400)) ]; }

settle() {   # brings the folders to the version whose time has come. 1: no answer
    [ -s "$T/dir" ] || { save; return 0; }
    if due && [ -s "$T/now" ]; then
        cut -d' ' -f2- "$T/file" >> "$T/old"
        prepare "$T/now" "$waiting_at" all; case $? in 1) return 1 ;; 3) save; return 0 ;; esac
        # Written down before the first file is replaced: whatever is cut short now is finished at the next start,
        # even if a newer version has come out by then.
        cp "$T/now" "$T/file" && [ "$(version_of "$T/file")" = "$waiting" ] || die "there is no room for temporary files."
        was_at=${version_at:-$proof} version=$waiting version_at=$waiting_at waiting=
        changed=${was_at:+$was_at...$version_at}
        sed 's/^ok /new /' "$T/dir" > "$T/dir.new"; mv "$T/dir.new" "$T/dir"
        save
    elif [ -n "$version" ] && grep -q -e '^new ' -e '^add ' "$T/dir"; then
        prepare "$T/file" "$version_at" new || return 1
    else save; return 0; fi
    n=0; : > "$T/dir.new"
    while read -r was d; do n=$((n + 1))
        still_ours || exit 0
        why=
        if [ -f "$T/plan.$n" ]; then if place "$d" "$T/plan.$n"; then was=ok; fi
        elif [ "$was" != ok ]; then if pull "$d"; then was=ok; fi; fi
        [ -z "$why" ] || error="$d: $why"
        echo "$was $d" >> "$T/dir.new"
        [ "$was" != ok ] || [ -e "$d/.git" ] || cp "$d/SKILL.md" "$S/SKILL.md" 2>/dev/null
    done < "$T/dir"
    mv "$T/dir.new" "$T/dir"
    grep -q -e '^new ' -e '^add ' "$T/dir" || : > "$T/old"
    sync
    save
}
prepare() {   # prepare LIST COMMIT all|new: compares the folders with the list and downloads what differs. 3: unfit
    sort -u "$T/old" > "$T/old.new"; mv "$T/old.new" "$T/old"
    rm -f "$T"/plan.*; rm -rf "${T:?}/got"; mkdir "$T/got"; n=0
    while read -r was d; do n=$((n + 1))
        { [ "$3" = new ] && [ "$was" = ok ]; } || [ -e "$d/.git" ] || plan "$d" "$1" > "$T/plan.$n"
    done < "$T/dir"
    cat "$T"/plan.* 2>/dev/null | grep '^put' | cut -d' ' -f2- | sort -u -k1,1 > "$T/need"
    while read -r hash file; do
        # An empty file: some versions of curl make none.
        if [ $hash = e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ]; then : > "$T/got/$hash"; else echo "got/$hash $(raw "$2" "${path:+$path/}$file")"; fi
    done < "$T/need" > "$T/get"
    many 20
    while read -r hash file; do
        # Not what the list says: perhaps the repository has another name now, and a stranger has taken the old one.
        [ -f "$T/got/$hash" ] && [ "$(blob "$T/got/$hash")" = "$hash" ] || { limit=; ! renamed || { head=; save; }; return 1; }
        ! head -c 42 "$T/got/$hash" | grep -q '^version https://git-lfs' || { refused="it has a Git LFS pointer in place of a file, $(shown "$file")"; return 3; }
    done < "$T/need"
}
plan() {   # plan FOLDER LIST: what is to be done there; SKILL.md comes last, when what it tells of is in place
    while read -r mode hash file; do
        if [ -f "$1/$file" ] && [ "$(blob "$1/$file")" = $hash ]; then [ $mode != 100755 ] || [ -x "$1/$file" ] || echo "run $hash $file"
        else echo "put$mode $hash $file"; fi
    done < "$2" > "$T/puts"
    while read -r hash file; do
        case /$file/ in */../*) continue ;; esac
        [ -f "$1/$file" ] && [ ! -L "$1/$file" ] && ! linked "$1" "$file" && ! listed "$1" "$file" "$2" && same "$1/$file" $hash && echo "drop $hash $file"
    done < "$T/old"
    grep -v '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"; grep '^[^ ]* [^ ]* SKILL\.md$' "$T/puts"
}
listed() {   # is it a file of the list, perhaps in another case on a system that does not tell them apart?
    while read -r _ _ q; do [ "$1/$2" -ef "$1/$q" ] && return 0; done < "$3"
    return 1
}
linked() {   # is there a link on the way to the file?
    p=$2; while [ "$p" != "${p%/*}" ]; do p=${p%/*}; [ ! -L "$1/$p" ] || return 0; done
    return 1
}
place() {   # place FOLDER PLAN: first sees that everything can be done, or touches nothing there today
    stage=$1/.$NAME
    [ -d "$1" ] || mkdir -p "$1" 2>/dev/null || { why="cannot be made"; return 1; }
    while read -r what hash file; do can "$1" "$file" "$2" || return 1; done < "$2"
    rm -rf "${stage:?}"
    if grep -q '^put' "$2"; then
        [ -w "$1" ] || chmod u+w "$1" 2>/dev/null
        k=0; mkdir "$stage" 2>/dev/null && while read -r what hash file; do k=$((k + 1))
            case $what in put*) cp "$T/got/$hash" "$stage/$k" || { rm -f "${stage:?}/${k:?}"; break; } ;; esac
            [ $what != put100755 ] || chmod +x "$stage/$k"
        done < "$2" 2>/dev/null && [ "$(ls "$stage" | wc -l)" -eq "$(grep -c '^put' "$2")" ] || { rm -rf "${stage:?}"; why="cannot write there"; return 1; }
    fi
    trap '' HUP INT TERM   # these are moments: let them pass even if the machine is shutting down
    k=0; while read -r what hash file; do k=$((k + 1)); q=$1/$file
        case $what in
            run) chmod +x "$q" ;;
            drop) same "$q" $hash || continue   # it may have been edited while the rest was downloaded
                rm -f "$q"; while [ "$file" != "${file%/*}" ]; do file=${file%/*}; rmdir "$1/$file" 2>/dev/null || break; done ;;
            put*) mkdir -p "$(dirname "$q")"; [ ! -d "$q" ] || [ -L "$q" ] || find "$q" -depth -type d -exec rmdir {} \;   # empty ones: see can
                { [ ! -d "$q" ] && mv -f "$stage/$k" "$q"; } || why="cannot replace $(shown "$file")" ;;
        esac
    done < "$2" 2>/dev/null
    trap 'exit 1' HUP INT TERM
    rm -rf "${stage:?}"
    [ -z "$why" ]
}
can() {   # can FOLDER FILE PLAN: may the file be put there, or taken away? Says why not
    if linked "$1" "$2"; then why="$(shown "$2") is behind a link"; return 1; fi
    if [ -d "$1/$2" ]; then
        if [ -L "$1/$2" ]; then why="$(shown "$2") is a link to a folder"; return 1; fi
        find "$1/$2" ! -type d | while IFS= read -r q; do leaves "$3" "${q#"$1/"}" || exit 1; done || { why="there is a folder in the place of $(shown "$2")"; return 1; }
    fi
    p=$2; while [ "$p" != "${p%/*}" ]; do p=${p%/*}
        if [ -d "$1/$p" ]; then break; fi
        if [ -e "$1/$p" ] && ! leaves "$3" "$p"; then why="there is a file in the place of the folder $(shown "$p")"; return 1; fi
    done
    q=$1/$2; while [ ! -d "$q" ] || [ "$q" = "$1/$2" ]; do q=${q%/*}; done
    [ -w "$q" ] || chmod u+w "$q" 2>/dev/null
    [ -w "$q" ] || { why="cannot write to $q"; return 1; }
}
leaves() { grep '^drop' "$1" | cut -d' ' -f3- | grep -qxF "$2"; }   # is it a file that the plan takes away?

git_works() {   # on a Mac without developer tools a call of git opens a window
    command -v git >/dev/null && { [ "$OS" != Darwin ] || [ "$(command -v git)" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1; }
}
pull() {   # a clone belongs to git: it refuses by itself where there are changes of the user's own
    git_works || { why="git is not installed"; return 1; }
    GIT_TERMINAL_PROMPT=0 git -C "$1" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 fetch -q "$WEB$host/$repo.git" "$version_at" >/dev/null 2>&1 </dev/null ||
        { why="git could not fetch the new version"; return 1; }
    git -C "$1" ls-tree -r -z "$version_at" 2>/dev/null | tr '\0' '\n' | sed 's/^\([0-9]*\) [a-z]* \([0-9a-f]*\)	/\1 \2 /' | sort -k3 > "$T/then"
    [ "$(version_of "$T/then")" = "$version" ] || { why="git has fetched something else than the version expected"; return 1; }
    git -C "$1" merge -q --ff-only "$version_at" >/dev/null 2>&1 </dev/null || { why="git refused: there are changes of your own in it"; return 1; }
}

renew() {   # the program itself, by the same steps
    load "$ITSELF"; host=github.com repo=$OWNER/$NAME id=$NUMBER path= days=3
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
        if sound "$T/program" "$VERSION"; then settle_in "$T/program"; waiting=; else refused=1; fi
    fi
    [ ! -f "$ROOT/$skill/state" ] || { day=$today; save first; }
}
sound() { n=$(number "$1") && [ "$n" -ge "$2" ] && sh -n "$1" 2>/dev/null; }   # sound FILE NOT_OLDER_THAN
number() { sed -n '1,9s/^VERSION=\([0-9][0-9]*\)$/\1/p' "$1" 2>/dev/null | grep .; }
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

# ---- Commands ----
able() {   # whatever a silent run needs is checked before anything is installed: later nobody would see an error
    [ "$(id -u)" = 0 ] && [ -n "$SUDO_USER" ] && die "run it without sudo: it works for one user. Nothing was installed."
    for c in curl awk sed grep sort cut tr od find head tail paste readlink mktemp; do
        command -v $c >/dev/null 2>&1 || die "'$c' is missing. Nothing was installed."
    done
    case $OS in
        Darwin) command -v launchctl >/dev/null 2>&1 || die "launchctl is missing. Nothing was installed." ;;
        Linux) systemctl --user show-environment >/dev/null 2>&1 ||
            die "updates in the background need systemd, and it is not running for this user. Nothing was installed." ;;
        *) die "$OS is not supported. Nothing was installed." ;;
    esac
}
run() {   # what the scheduler calls
    skill=$1 S=$ROOT/$1 today=$(date +%Y-%m-%d)
    grep -qx "day $today" "$S/state" 2>/dev/null && exit 0
    [ -f "$S/state" ] || exit 0
    PATH=$PATH:/opt/homebrew/bin:/usr/local/bin   # launchd gives a short one, and git may be there
    (renew)
    trap 'unlock; leave' EXIT
    for pause in 0 $PAUSES; do
        # Nothing is locked while it waits: a person may turn the skill off or change its settings.
        sleep "$pause"
        [ -f "$S/state" ] && lock "$S" || exit 0
        load "$S" && [ "$day" != "$today" ] || exit 0
        rm -f "${T:?}"/tree.* "${T:?}"/past.* "${T:?}"/before.* "${T:?}"/repo.*   # what was read a while ago
        if [ "$task" != $TASK ]; then schedule quiet && task=$TASK; save; fi
        if learn && settle && [ -z "$unasked" ]; then
            if [ -n "$missing" ] && [ $((host_now - missing)) -ge 2592000 ]; then rm -rf "${S:?}"; unschedule "$skill"; exit 0; fi
            day=$today; save; exit 0
        fi
        error=$(why_not); save; unlock
    done
    exit 1
}
turn_on() {   # skill, host, repo, path, ref and id are set
    adding=1; S=$ROOT/$skill; mkdir -p "$S" || die "cannot write to $S"
    trap 'unlock; [ -f "$S/state" ] || rm -rf "${S:?}"' EXIT
    i=0; until lock "$S"; do i=$((i + 1)); [ $i -lt 15 ] || die "$skill is being updated right now. Try again in a few minutes."; sleep 1; done
    source="$host $repo $path" new_id=$id
    if load "$S" && [ "$(printf %s "$host $repo $path" | tr A-Z a-z)" = "$(printf %s "$source" | tr A-Z a-z)" ]; then was_on=1
    else
        was_on=; cp "$T/file" "$T/file.was"; born=$created; new_skill "$skill"; created=$born; S=$ROOT/$skill
        read -r host repo path <<END
$source
END
        id=$new_id days=3
    fi
    days=${want_days:-$days} head=
    # A copy that has the version's SKILL.md but was damaged elsewhere is put right.
    h=$(awk 'substr($0, 49) == "SKILL.md" { print $2 }' "$T/file")
    while read -r was d; do
        [ "$was" = ok ] && [ -f "$d/SKILL.md" ] && same "$d/SKILL.md" "${h:--}" && was=new; echo "$was $d"
    done < "$T/dir" > "$T/dir.new"; mv "$T/dir.new" "$T/dir"
    [ -n "$id" ] && [ -n "$created" ] || about known || { [ "$code" = 404 ] && die "there is no public repository $repo on $host. Nothing was changed."; die "$(why_not). Nothing was changed."; }
    learn || die "$(why_not). Nothing was changed."
    [ -z "$gone" ] || die "there is no such skill at $(label)${path:+, folder $path}: $gone. Nothing was changed."
    case $refused in *"no SKILL.md") die "the folder ${path:-of the repository} at $(label) has no SKILL.md, so it is no skill. Nothing was changed." ;; esac
    if [ ! -s "$T/dir" ]; then
        [ "$asking" != yes ] || ! grep -qv '^link ' "$T/other" || { say "Nothing was changed."; exit 3; }   # it was asked about them
        while read -r h d; do case $h in
            link) say "$d is a link to where somebody develops the skill." ;;
            *) say "$d is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there." ;;
        esac; done < "$T/other" >&2
        [ -z "$unasked" ] || die "$(why_not). Nothing was changed."
        [ -s "$T/other" ] || die "$skill is in no folder of a known harness: install it first. Nothing was changed."
        die "none of the copies of $skill is from $(label). Nothing was changed."
    fi
    [ -n "$was_on" ] || cut -d' ' -f2- "$T/file.was" >> "$T/old"   # of the source it had until now
    if [ -n "$waiting" ] && { [ -n "$force" ] || { [ -z "$version" ] && old_enough; }; }; then seen=0; fi
    task=$TASK; [ -f "$S/SKILL.md" ] || cp "$(head -n 1 "$T/dir" | cut -d' ' -f2-)/SKILL.md" "$S/SKILL.md" 2>/dev/null
    [ -f "$SELF" ] || die "the program was deleted meanwhile. Nothing was changed."
    save first
    schedule || { rm -rf "${S:?}"; unschedule "$skill"; die "the scheduler refused the task. $skill is not kept up to date."; }
    in_place
    settle && [ -z "$unasked" ] || { error=$(why_not); save; }
    [ -n "$error" ] || { day=$(date +%Y-%m-%d); save; }
}
old_enough() {   # by the host's own log, were the files the same when the wait would have begun?
    [ "$days" -gt 0 ] || return 0
    older "$created" "$days" || return 1
    before && [ -n "$old" ] || return 1
    [ "$old" != "$commit" ] || return 0
    # When the whole repository was asked for, for the search, one request more serves all its skills.
    [ ! -s "$T/tree.$(printf %s "$host/$repo@HEAD" | tr / _)" ] || list "$old" '' "$T/then"
    list "$old" "$path" "$T/then" && [ "$(version_of "$T/then")" = "$waiting" ]
}
outcome() {   # what a person wants to know about a skill, in a line
    if [ -n "$gone" ]; then echo "$gone; your copies stay as they are"
    elif [ -n "$error" ]; then echo "not finished, it will be tried again by itself: $error"
    elif [ -n "$waiting" ] && [ -n "$refused" ]; then echo "the latest version cannot be installed: $refused; waiting for the next one"
    elif [ -n "$waiting" ]; then echo "a new version waits until $(date_of $((seen + days * 86400)) '+%Y-%m-%d %H:%M')"
    elif [ -n "$missing" ]; then echo "it is in no folder now; after a month this turns itself off"
    else echo "up to date"; fi
}
in_place() {   # the first skill is on: the program stays, and gets its name
    rm -rf "${ITSELF:?}/fresh"
    [ -e "$LINK" ] || [ -L "$LINK" ] || { mkdir -p "$(dirname "$LINK")" && ln -s "$SELF" "$LINK"; } 2>/dev/null
}
leave() {   # at the end of every start
    rm -rf "${T:?}"
    # Nothing was turned on at the first start: as if there was none.
    # Another one may be at work at the same time: each has its mark, and the last one clears up.
    rm -f "${ITSELF:?}/fresh/$$"
    if rmdir "$ITSELF/fresh" 2>/dev/null && [ -z "$(turned_on)" ]; then rm -rf "${ROOT:?}"; fi
}
turned_on() { for f in "$ROOT"/*/state; do [ ! -f "$f" ] || { f=${f%/state}; echo "${f##*/}"; }; done; }

name_it() {   # finds out which of the installed skills the address is of; sets path and skill
    refs || { case $code in 401|404) die "there is no public repository $repo on $host. Nothing was changed." ;; esac; die "$(why_not). Nothing was changed."; }
    if [ -n "$ref" ]; then
        case $ref/ in "$branch"/*) path=${ref#"$branch"} ;; HEAD/*) path=${ref#HEAD} ;;
            *) die "this address is of another branch or of one commit, and only the main branch, $branch, is followed. Nothing was changed." ;; esac
        path=/$path; path=${path%/SKILL.md}; while [ "$path" != "${path#/}" ]; do path=${path#/}; done
    else
        moment '' "$T/all" || die "$(why_not). Nothing was changed."
        path=/none; [ -z "$skill" ] || { locate "$(hashes "$(copy_of "$skill")/SKILL.md" 2>/dev/null | paste -sd'|' -)"; }
        if [ "$path" = /none ]; then
            cut -c49- "$T/all" | grep -E '(^|/)SKILL\.md$' | sed 's/SKILL\.md$//; s,/$,,' > "$T/names"
            if grep -qx '' "$T/names"; then path=; elif [ "$(wc -l < "$T/names")" -eq 1 ]; then read -r path < "$T/names"
            else   # several: the one that is installed
                skills > "$T/mine"; while read -r p; do grep -qxF "${p##*/}" "$T/mine" && echo "$p"; done < "$T/names" > "$T/both"
                [ "$(wc -l < "$T/both")" -eq 1 ] || die "there is not one skill at $(label), but $(wc -l < "$T/names" | tr -d ' '). Give the address of the skill's own folder. Nothing was changed."
                read -r path < "$T/both"
            fi
        fi
    fi
    [ -z "$skill" ] || return 0
    skill=${path##*/}; skill=${skill:-${repo##*/}}
    ! named "$skill" || [ -z "$(copy_of "$skill")" ] || return 0
    # The skill may be installed under another name than its folder has: look for the same file, now or ever.
    list HEAD "$path" "$T/now"; case $? in 1) die "$(why_not). Nothing was changed." ;; 2) die "there is no folder $path at $(label). Nothing was changed." ;; esac
    first=$skill tail=$path
    for skill in $(skills); do
        named "$skill" || continue
        h=$(hashes "$(copy_of "$skill")/SKILL.md" | paste -sd'|' -)
        ! grep -qE " ($h) SKILL\.md$" "$T/now" || return 0
        ! proved "$h" || return 0
    done
    skill=$first path=$tail
    [ -n "$force" ] || die "$skill is in no folder of a known harness: install it first. Nothing was changed."
    # It is about to be installed, so it may be looked at.
    web "$T/skill.md" "$(raw "$commit" "${path:+$path/}SKILL.md")" && f=$(inner_name "$T/skill.md") && named "$f" && skill=$f
    named "$skill" || die "the name $skill has characters that are not allowed. Nothing was changed."
}
add() {   # add ADDRESS|NAME
    new_skill ''
    case $1 in
        *://*) wrong=$(understand "$1") || die "$wrong. Nothing was changed."; understand "$1"; name_it ;;
        *) [ -z "$force" ] || die "--force-install goes with an address, not with a name. Nothing was changed."
            named "$1" || die "$1 is neither the name of a skill nor an address, which begins with https://. Nothing was changed."
            new_skill "$(skills | grep -ixF "$1" | head -n 1)"
            [ -n "$skill" ] || die "$1 is in no folder of a known harness: install it first. Nothing was changed."
            if [ -f "$ROOT/$skill/state" ]; then load "$ROOT/$skill"
            elif terminal; then choose_source
            else find_source; case $? in 1) [ -z "$elsewhere" ] || die "$(foreign) Nothing was changed."; die "where $skill is from was not found. $(complete) Nothing was changed." ;; 2) die "$(why_not). Nothing was changed." ;; esac; fi ;;
    esac
    ! terminal || asking=yes
    switch_on || exit $(($? != 3))
    say "To see how it goes: $(called) status"
}
foreign() { say "it was installed from $elsewhere, which is not on GitHub, GitLab or Codeberg, so it cannot be kept up to date."; }
complete() { say "If you know where it is from: $(called) add <address of its page>"; }
find_source() {   # the source without questions: what is written down, if the file is from there, else the first proved one. 1: none, 2: no answer
    c=$(copy_of "$skill"); all=$(hashes "$c/SKILL.md" | paste -sd'|' -)
    recorded "$c"; case $? in 0)
        [ ! -e "$c/.git" ] || return 0
        hint=$path; locate "$all" "$hint"; case $? in
            0) [ -n "$from_gh" ] && return 0; proved "$all"; case $? in 0) return 0 ;; 2) return 2 ;; esac ;;
            1) case $code in 404) ;; *) return 2 ;; esac ;;
            2) gone_from=$(label) ;;
        esac ;;
        2) return 1 ;;
    esac
    for i in 1 2; do
        search "$c/SKILL.md" first || return 2
        [ ! -s "$T/proved" ] || { read -r _ _ _ host repo path < "$T/proved"; id=; return 0; }
        # GitHub takes ten searches a minute: a place that refused may know the skill.
        [ "$busy" -gt 0 ] && [ $i = 1 ] && [ -n "$patient" ] || break
        sleep 61
    done
    [ ! -s "$T/lost" ] || { read -r _ _ _ host repo < "$T/lost"; gone_from=$(label); }
    return 1
}
add_all() {
    patient=1; skills > "$T/every"; [ -s "$T/every" ] || die "no skills were found in the folders of known harnesses. Nothing was changed."
    while read -r skill <&4; do
        named "$skill" || { say "$skill: left out, its name has characters that are not allowed."; continue; }
        new_skill "$skill"; c=$(copy_of "$skill")
        if [ -f "$ROOT/$skill/state" ]; then
            [ -n "$want_days" ] || { load "$ROOT/$skill"; say "$skill: is on already, from $(label)."; continue; }
            load "$ROOT/$skill"; id=
        elif [ -e "$c/.git" ]; then say "$skill: left out, it is a git clone. To turn it on: $(called) add $skill"; continue
        elif [ -z "$(copy_of "$skill" own)" ]; then say "$skill: left out, it is a link to where somebody develops it."; continue
        else find_source; case $? in
            1) if [ -n "$elsewhere" ]; then say "$skill: $(foreign)"; elif [ -n "$gone_from" ]; then say "$skill: $gone_from had it, but has no such skill now. Your copy stays as it is."; else say "$skill: not found where it is from. $(complete)"; fi; continue ;;
            2) [ -n "$limit" ] || { say "$skill: $(why_not). Try again later."; continue; }
                say "$skill: $(why_not). The same command will go on from here."; exit 1 ;;
        esac; fi
        (turn_on >/dev/null && say "$skill: from $(label): $(outcome).")
    done 4< "$T/every"
    return 0
}
status() {
    turned_on > "$T/names"
    [ -s "$T/names" ] || { say "No skill is kept up to date yet. To begin: $(called)"; exit 0; }
    while read -r skill; do
        load "$ROOT/$skill" || { say "$skill: its state cannot be read. Turn it on again: $(called) add $skill"; continue; }
        say "$skill   $(label)${path:+, folder $(shown "$path")}" "    $(outcome); a new version waits $days days; last asked ${day:-never}"
        [ "$host" != github.com ] || [ -z "$changed" ] || say "    the last update: https://github.com/$repo/compare/$changed"
        left_alone "    "
    done < "$T/names" 
}
remove() {   # remove SKILL
    S=$ROOT/$1; rm -f "${S:?}/state"   # a run that is going on stops when it sees this
    i=0; until lock "$S" || [ ! -d "$S" ] || [ $i -ge 15 ]; do sleep 1; i=$((i + 1)); done
    rm -rf "${S:?}"; unschedule "$1"
}
remove_one() {
    turned_on > "$T/names"
    if [ -z "$1" ] || ! grep -qxF "$1" "$T/names"; then
        [ -s "$T/names" ] || die "no skill is kept up to date."
        die "${1:+$1 is not kept up to date. }Say which one: $(called) remove <skill>. These are on: $(paste -sd' ' "$T/names")"
    fi
    remove "$1"; say "$1 is no longer kept up to date. The skill itself stays where it is."
}
remove_all() { turned_on > "$T/names"; while read -r n; do remove "$n"; say "$n is no longer kept up to date."; done < "$T/names"; }
uninstall() {
    remove_all
    [ ! "$LINK" -ef "$SELF" ] || { rm -f "${LINK:?}"; rmdir "$(dirname "$LINK")" 2>/dev/null; }
    rm -rf "${ROOT:?}"
    say "The program is gone. The skills stay where they are."
}

# ---- The dialogue ----
near() {   # near TEXT FILE: the five names of the file that are most like the text: whole words, parts of words, shared pairs of letters
    awk -v q="$1" 'function pairs(s, a,  i, n) { gsub(/-/, "", s); s = "^" s; for (i = 1; i < length(s); i++) if (!(substr(s, i, 2) in a)) { a[substr(s, i, 2)] = 1; n++ } return n }
        function plain(s) { s = tolower(s); gsub(/[^a-z0-9]+/, "-", s); gsub(/^-|-$/, "", s); return s }
        BEGIN { q = plain(q); n = pairs(q, p); k = split(q, w, "-"); if (!k) exit }
        { s = plain($0); split("", a); m = pairs(s, a); c = b = 0; for (x in p) if (x in a) c++
          for (i = 1; i <= k; i++) b += index("-" s "-", "-" w[i] "-") ? 3 : index("-" s, "-" w[i]) ? 2 : index(s, w[i]) ? 1 : 0
          if (b + c) printf "%.4f %s\n", b / k + 2 * c / (n + m), $0 }' "$2" | sort -k1,1nr -k2 | head -n 5 | cut -d' ' -f2-
}
show() {   # show FILE: numbers its lines, "name<TAB>remark"
    awk -F'\t' 'NR == FNR { if (length($1) > w) w = length($1); next } { printf (($2 == "") ? "%3d) %s%s%s\n" : "%3d) %-" w "s   %s%s\n"), FNR, $1, $2, "" }' "$1" "$1"
}
pick() {   # pick FILE: which line does the answer mean? A number, a name or the whole line, in any case. Sets picked, a number
    picked=$(ANSWER=$answer awk -F'\t' 'function plain(s) { s = tolower(s); gsub(/[ \t]+/, " ", s); gsub(/^ | $/, "", s); return s }
        BEGIN { a = plain(ENVIRON["ANSWER"]) } a == "" { exit }
        a == NR "" || a == NR ")" || a == plain($1) || a == plain($0) || a == NR ") " plain($0) || a == NR ") " plain($1) { print NR; exit }' "$1")
    [ -n "$picked" ]
}
remark() {   # remark SKILL: the line for it in the list
    if [ -f "$ROOT/$1/state" ]; then load "$ROOT/$1"; printf '%s\tkept up to date from %s\n' "$1" "$(label)"
    else skill=$1; if recorded "$(copy_of "$1")"; then printf '%s\t%s\n' "$1" "$(label)"; else echo "$1"; fi; fi
}
nothing() { say "Nothing was changed."; exit 0; }
choose_source() {
    new_skill "$skill"; c=$(copy_of "$skill"); say ""
    : > "$T/offer"
    if recorded "$c"; then
        [ -e "$c/.git" ] || locate "$(hashes "$c/SKILL.md" | paste -sd'|' -)" "$path"
        case $? in 0) say "$skill is from $(label)."; return 0 ;; 1) die "$(why_not). Nothing was changed." ;; 2) gone_from=$(label) ;; esac
    fi
    if [ -n "$elsewhere" ]; then say "$skill: $(foreign)"
    else
        say "Looking for where $skill is from..."
        limit=; search "$c/SKILL.md" || say "$(why_not)."
        [ -n "$gone_from" ] || [ ! -s "$T/lost" ] || { read -r _ _ _ host repo < "$T/lost"; gone_from=$(label); }
        [ -z "$gone_from" ] || say "$gone_from had it, but has no such skill now."
        if [ -s "$T/proved" ]; then cp "$T/proved" "$T/offer"; say "Where is $skill from?"
        elif [ -s "$T/similar" ]; then cp "$T/similar" "$T/offer"
            say "It is not certain where $skill is from. These are only similar: your copy is not among the versions" \
                "they have published. Take one only if you know that it is the right one."
        else say "It was not found where $skill is from."; fi
    fi
    details "$T/offer"
    awk 'function big(n,  s) { for (s = ""; n >= 1000; n = int(n / 1000)) s = sprintf(",%03d", n % 1000) s; return n s }
        { print $5 "\t" ($4 == "gitlab.com" ? "GitLab" : "GitHub") ($1 ? ", " big($1) " installs" : "") ($3 == "-" ? "" : ", " big($2) " stars, since " $3) }' "$T/offer" > "$T/rows"
    show "$T/rows"
    if [ -s "$T/rows" ]; then say "  or paste an address; ? if you are not sure"; else say "  Paste the address of its page; ? if you do not know it"; fi
    while :; do
        ask ">"
        case $answer in
            '') nothing ;;
            '?') say "Remember where you took the skill from, or look for its name in a search engine or on skills.sh." \
                "Open its page on GitHub, GitLab or Codeberg: the folder that has the file SKILL.md in it." \
                "Copy the address from the top of the browser and paste it here. It looks like this:" \
                "https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search" \
                "If you are still not sure, press Enter: nothing will be changed." ;;
            *://*|github.com/*|gitlab.com/*|codeberg.org/*) a="https://${answer#*://}"; a=$(printf %s "$a" | tr -d ' ')
                if wrong=$( (understand "$a" && name_it) 2>&1); then understand "$a"; name_it; return 0; fi
                wrong=${wrong#"$NAME: "}; say "${wrong% Nothing was changed.}" "Paste another address, or press Enter to leave." ;;
            *) if pick "$T/rows"; then sed -n "${picked}p" "$T/offer" > "$T/line"; read -r _ _ _ host repo path < "$T/line"; id= created=; return 0; fi
                say "Type a number from the list or paste an address that begins with https://. Enter alone leaves." ;;
        esac
    done
}
ask_days() {
    say "" "A new version is not installed at once: if somebody has hacked the skill, it is mostly noticed within days."
    while :; do
        ask "How many days to wait before a new version is installed? [3] >"
        want_days=${answer:-3}; ! good_days "$want_days" || return 0
        say "Type a number from 0 to 30."
    done
}
good_days() { case $1 in [0-9]|[12][0-9]|30) ;; *) return 1 ;; esac; }
talk() {
    asking=yes; first_time=1; [ -z "$(turned_on)" ] || first_time=
    skills | while read -r n; do ! named "$n" || echo "$n"; done > "$T/mine"; count=$(wc -l < "$T/mine" | tr -d ' ')
    [ "$count" -gt 0 ] || { say "No skills were found in the folders of known programs. Install a skill first, then start this again."; exit 0; }
    : > "$T/nearest"
    if [ "$count" -le 10 ]; then cp "$T/mine" "$T/nearest"; say "Found skills:"; else say "You have $count skills."; fi
    while :; do
        while read -r n; do remark "$n"; done < "$T/nearest" > "$T/shown"; show "$T/shown"
        if [ -s "$T/shown" ]; then say "Type a number or a name; \"all\" takes every skill you have; Enter alone leaves."; ask "Which one to keep up to date? >"
        else ask "Which one to keep up to date? Type its name or a part of it, or \"all\". >"; fi
        case $answer in '') nothing ;; [Aa][Ll][Ll]) skill=; break ;; esac
        if pick "$T/shown"; then skill=$(sed -n "${picked}p" "$T/nearest"); break; fi
        skill=$(grep -ixF "$answer" "$T/mine" | head -n 1); [ -z "$skill" ] || break
        near "$answer" "$T/mine" > "$T/nearest"
        if [ -s "$T/nearest" ]; then say "" "The nearest names:"; else say "There is nothing like it."; [ "$count" -gt 10 ] || cp "$T/mine" "$T/nearest"; fi
    done
    if [ -z "$skill" ]; then ask_days; say ""; asking=; (add_all)
    elif [ -f "$ROOT/$skill/state" ]; then
        load "$ROOT/$skill"; say "" "$skill is kept up to date from $(label): $(outcome)." \
            "A new version waits $days days. Type another number of days to change it, \"off\" to stop updating the skill;" "Enter alone leaves everything as it is."
        while :; do
            ask ">"
            case $answer in '') nothing ;; [Oo][Ff][Ff]) remove "$skill"; say "Done. $skill is no longer kept up to date; the skill itself stays."; return ;; esac
            want_days=$answer; ! good_days "$want_days" || break; say "Type a number from 0 to 30, \"off\", or nothing."
        done
    else choose_source; ask_days; fi
    [ -z "$skill" ] || switch_on || exit $(($? != 3))
    [ -n "$first_time" ] && [ -n "$(turned_on)" ] || return 0
    say "" "One more thing. Your agents could turn updates on and off themselves when you ask them to." \
        "For that they need a small skill that tells them how."
    ask "Give it to all your agents? [y/N] >"
    case $answer in [Yy]*) ;; *) return 0 ;; esac
    new_skill "$NAME"; asking= want_days= force=1; understand "https://github.com/$OWNER/$NAME"; path=skills/$NAME skill=$NAME
    switch_on
}
switch_on() (   # in a process of its own: a refusal ends only this. 3: the person said no
    turn_on
    if [ -n "$asking$force" ]; then say "Done. $skill: $(outcome)."; else say "$skill is kept up to date from $(label): $(outcome)."; fi
    left_alone ""
)
left_alone() {   # left_alone INDENT
    while read -r h d; do case $h in
        link) say "$1Left alone: $d, a link to where somebody develops the skill." ;;
        *) say "$1Left alone: $d, another skill of the same name or one changed by hand." ;;
    esac; done < "$T/other"
}

# ---- The start ----
usage() {
    say "usage: $NAME                      asks what to do" \
        "       $NAME add <address of the skill's page> [--safe-days N] [--force-install]" \
        "       $NAME add-all [--safe-days N]" \
        "       $NAME status | remove <skill> | remove-all | uninstall" >&2; exit 2
}
parse() {
    command=$1 target= want_days= force=; [ $# -eq 0 ] || shift
    while [ $# -gt 0 ]; do
        case $1 in
            --safe-days) good_days "${2-}" || die "--safe-days takes a number from 0 to 30. Nothing was changed."; want_days=$2; shift ;;
            --force-install) force=1 ;;
            -*) usage ;;
            *) [ -z "$target" ] || usage; target=$1 ;;
        esac
        shift
    done
    case $command:$target:$want_days:$force in add:?*|add-all::*:|run:?*::|remove:*::|:::|status:::|remove-all:::|uninstall:::) ;; *) usage ;; esac
}
mark() { [ ! -d "$ITSELF/fresh" ] || : > "$ITSELF/fresh/$$"; }
bring_itself() {   # the program goes into the shared folder, if there is none there or an older one
    n=$(number "$SELF") && [ "$n" -ge $VERSION ] && { mark; return 0; }
    from=$0
    if ! sound "$from" $VERSION; then   # it came through a pipe: there is no file to copy
        from=$T/program; web "$from" "raw.githubusercontent.com/$OWNER/$NAME/main/$NAME.sh" && sound "$from" 0 ||
            die "the program could not be downloaded once more. Nothing was installed."
    fi
    [ -e "$SELF" ] || mkdir -p "$ITSELF/fresh"
    mark
    settle_in "$from" || die "cannot write to $ROOT. Nothing was installed."
}

parse "$@"
[ -n "$HOME" ] && [ -d "$HOME" ] || die "there is no home folder."
[ "$command" != run ] || ! grep -qx "day $(date +%Y-%m-%d)" "$ROOT/$target/state" 2>/dev/null || exit 0
T=$(mktemp -d) || die "there is no place for temporary files."
trap leave EXIT; trap 'exit 1' HUP INT TERM
case $command in add|add-all|'') able; mark; [ ! "$0" -ef "$SELF" ] || note_moved ;; *) [ -f "$SELF" ] || die "it is not installed." ;; esac
[ -n "$command" ] || terminal || die "it asks questions only in a terminal. Without one say what to do: $NAME add <address of the skill's page>, or add-all."
if [ ! "$0" -ef "$SELF" ]; then
    case $command in add|add-all|'') bring_itself ;; esac
    rm -rf "${T:?}"; exec sh "$SELF" "$@"
fi
case $command in
    '') talk ;;
    add) add "$target" ;;
    add-all) add_all ;;
    status) status ;;
    remove) remove_one "$target" ;;
    remove-all) remove_all ;;
    uninstall) uninstall ;;
    run) run "$target" ;;
esac
exit; }
