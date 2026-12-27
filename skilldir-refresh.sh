#!/bin/sh
# skilldir-refresh: keeps one agent skill up to date in every harness folder.
# macOS and Linux. Windows has its twin, skilldir-refresh.ps1: same settings,
# same folder lists, same rules. Change both together.
#
#   sh skilldir-refresh.sh install   check this machine, then schedule updates
#   sh skilldir-refresh.sh remove    unschedule and delete everything of ours
#   sh skilldir-refresh.sh run       what the scheduler calls; silent

# ---- Settings: the project that embeds this script edits these ----
REPO="https://github.com/OWNER/REPO"   # public, on github.com, gitlab.com or codeberg.org
SKILL_PATH=""                          # the skill's folder in the repo; empty = the root
SKILL_NAME="SKILL"                     # the skill's folder name in the harnesses
INSTALL_ALL=false                      # true: also add the skill to harnesses that lack it
SAFE_MODE=true                         # true: install only what stayed the latest for a week
# -------------------------------------------------------------------

# Folders are relative to the home folder. The lists are the same in both scripts.
SHARED=".agents/skills"
# Harnesses not known to read the shared folder. INSTALL_ALL adds the skill here.
OWN="
.adal/skills
.aider-desk/skills
.astrbot/data/skills
.bob/skills
.claude/skills
.codeartsdoer/skills
.codebuddy/skills
.codemaker/skills
.codewhale/skills
.comate/skills
.continue/skills
.cuga/skills
.dsh/skills
.easyclaw/skills
.gemini/config/skills
.gitlab/duo/skills
.hermes/skills
.iflow/skills
.inferencesh/skills
.jcode/skills
.kode/skills
.letta/skills
.lingma/skills
.lmstudio/skills
.moxby/skills
.neovate/skills
.omp/agent/skills
.ona/skills
.openclaude/skills
.openclaw/skills
.purecode/skills
.qclaw/skills
.qoderwork/skills
.snowflake/cortex/skills
.terramind/skills
.tinycloud/skills
.trae-cn/skills
.trae/skills
.verdent/skills
.workbuddy/skills
AppData/Local/hermes/skills
"
# Folders of harnesses that read the shared one too, and older locations.
# The skill is updated here if it is present, never added: it would show up twice.
ALSO="
.augment/skills
.autohand/skills
.clawdbot/skills
.cline/skills
.codeium/windsurf/skills
.codestudio/skills
.codex/skills
.commandcode/skills
.config/agents/skills
.config/amp/skills
.config/crush/skills
.config/devin/skills
.config/goose/skills
.config/kimchi/harness/skills
.config/opencode/skills
.copilot/skills
.cursor/skills
.deepagents/agent/skills
.factory/skills
.firebender/skills
.forge/skills
.fx/skills
.gemini/antigravity-cli/skills
.gemini/antigravity/skills
.gemini/skills
.grok/skills
.jazz/skills
.junie/skills
.kilo/skills
.kilocode/skills
.kimi-code/skills
.kimi/skills
.kiro/skills
.mcpjam/skills
.minimax/skills
.moltbot/skills
.mux/skills
.opencode/skills
.openhands/skills
.pi/agent/skills
.pochi/skills
.posit/assistant/skills
.qoder-cn/skills
.qoder/skills
.qwen/skills
.reasonix/skills
.roo/skills
.rovodev/skills
.tabnine/agent/skills
.vibe/skills
.warp/skills
.windsurf/skills
.zcode/skills
.zencoder/skills
"

WEEK=604800
RETRY=72000        # 20 hours: a day, less some slack, so that a daily start is never missed
PAUSES="60 600"    # seconds before the second and the third download attempt

BASE="${HOME:?}/.skilldir-refresh/$SKILL_NAME"
SELF="$BASE/skilldir-refresh.sh"
STATE="$BASE/state"
TMP="$BASE/tmp"
LABEL="skilldir-refresh.$SKILL_NAME"
AGENTS="$HOME/Library/LaunchAgents"
UNITS="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
STAMPS="${XDG_DATA_HOME:-$HOME/.local/share}/systemd/timers"
OS=$(uname)
NL='
'

die() { echo "skilldir-refresh: $*" >&2; exit 1; }

# ---- State: one line, "next seen installed version" ----
# next: when to go online again, by this machine's clock; it only decides when to ask.
# seen: when we first saw this version, by the git host's clock, so that moving this
# machine's clock cannot cut the week short. A commit's own date would not do: its
# author sets it and can forge it.
read_state() {
    next=0 seen=0 installed=0 version=-
    [ -f "$STATE" ] && read -r next seen installed version < "$STATE"
    case "$next$seen$installed" in *[!0-9]*|'') next=0 seen=0 installed=0 version=- ;; esac
}
write_state() {
    echo "$next $seen $installed $version" > "$STATE.new" && mv -f "$STATE.new" "$STATE"
}

# ---- The git host ----
fetch() {
    curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 20 --max-time 300 "$@" 2>/dev/null
}

epoch() {  # "Sun, 27 Dec 2026 08:09:20 GMT" to seconds
    if [ "$OS" = Darwin ]; then LC_ALL=C date -j -u -f '%a, %d %b %Y %H:%M:%S GMT' "$1" +%s
    else LC_ALL=C date -u -d "$1" +%s; fi 2>/dev/null
}

# Sets new_commit, new_version and host_now. Downloads nothing of the skill itself.
# The version is the last commit that changed the skill's folder, so changes
# elsewhere in the repository do not count.
ask() {
    [ -d "$TMP" ] || mkdir "$TMP" 2>/dev/null || return 1
    # Every git host answers this without a login or a rate limit.
    fetch -D "$TMP/headers" -o "$TMP/refs" "$REPO.git/info/refs?service=git-upload-pack" || return 1
    new_commit=$(tr '\000' '\n' < "$TMP/refs" | LC_ALL=C sed -n 's/^.*\([0-9a-f]\{40\}\) HEAD$/\1/p' | head -n 1)
    host_now=$(epoch "$(tr -d '\r' < "$TMP/headers" | sed -n 's/^[Dd]ate: *//p' | tail -n 1)")
    [ -n "$new_commit" ] && [ -n "$host_now" ] || return 1
    if [ -z "$SKILL_PATH" ]; then new_version=$new_commit; return 0; fi

    p=${REPO#https://*/}
    case "$REPO" in
        https://github.com/*) u="https://api.github.com/repos/$p/commits?sha=$new_commit&path=$SKILL_PATH&per_page=1" ;;
        https://codeberg.org/*) u="https://codeberg.org/api/v1/repos/$p/commits?sha=$new_commit&path=$SKILL_PATH&limit=1&stat=false&files=false&verification=false" ;;
        https://gitlab.com/*) u="https://gitlab.com/api/v4/projects/$(echo "$p" | sed 's,/,%2F,g')/repository/commits?ref_name=$new_commit&path=$SKILL_PATH&per_page=1" ;;
    esac
    new_version=$(fetch "$u" | tr ',' '\n' |
        LC_ALL=C sed -n 's/.*"[shaid]*" *: *"\([0-9a-f]\{40\}\)".*/\1/p' | head -n 1)
    [ -n "$new_version" ]
}

# Puts the skill into $NEW; leaves it empty if this version is not fit to install.
download() {
    case "$REPO" in
        https://gitlab.com/*) u="$REPO/-/archive/$new_commit/archive.tar.gz" ;;
        *) u="$REPO/archive/$new_commit.tar.gz" ;;
    esac
    NEW=
    rm -rf "${TMP:?}/x"; mkdir "$TMP/x" || return 1
    fetch -o "$TMP/archive" "$u" && tar -xzf "$TMP/archive" -C "$TMP/x" 2>/dev/null || return 1
    for d in "$TMP/x"/*/; do top=$(cd "$d" && pwd -P) || return 1; done
    new=$top${SKILL_PATH:+/$SKILL_PATH}
    # A link may not lead out of the skill: the version says nothing about what is there.
    [ -s "$new/SKILL.md" ] && inside "$new" &&
        [ -z "$(find "$new" -type l | while IFS= read -r f; do inside "$f" || echo out; done)" ] && NEW=$new
    return 0
}

inside() {  # is it still within $new once links are followed?
    [ -e "$1" ] || return 1
    if [ -d "$1" ]; then r=$(cd "$1" && pwd -P); else r=$(real_path "$1"); fi
    case "$r/" in "$new"/*) return 0 ;; esac
    return 1
}

due() {  # is it time to install what we have just seen?
    [ "$installed" = 0 ] || return 1
    [ "$SAFE_MODE" != true ] || [ $((host_now - seen)) -ge $WEEK ]
}

# ---- Folders ----
in_git() {  # is the folder inside a git checkout?
    p=$1
    while [ -n "$p" ] && [ "$p" != / ]; do
        [ -e "$p/.git" ] && return 0
        p=$(dirname "$p")
    done
    return 1
}

real_path() {  # follows links; the last part may be missing
    p=$1
    for i in 1 2 3 4 5 6 7 8; do
        [ -L "$p" ] || break
        l=$(readlink "$p")
        case "$l" in /*) p=$l ;; *) p=$(dirname "$p")/$l ;; esac
    done
    dir=$(cd "$(dirname "$p")" 2>/dev/null && pwd -P) && echo "$dir/$(basename "$p")"
}

find_targets() {  # sets targets: one real path a line, without repeats
    targets=
    home=$(cd "$HOME" && pwd -P)
    for d in $SHARED $OWN $ALSO; do
        t="$HOME/$d/$SKILL_NAME"
        if [ ! -f "$t/SKILL.md" ]; then
            [ "$INSTALL_ALL" = true ] && [ ! -e "$t" ] && [ ! -L "$t" ] || continue
            case "$ALSO" in *"$NL$d$NL"*) continue ;; esac
            [ "$d" = "$SHARED" ] || [ -d "$HOME/${d%/skills}" ] || continue
            mkdir -p "$HOME/$d" 2>/dev/null || continue
        fi
        real=$(real_path "$t") || continue
        # A link into a checkout is somebody developing skills: hands off.
        if [ "$real" != "$home/$d/$SKILL_NAME" ] && [ ! -e "$real/.git" ] && in_git "$real"; then continue; fi
        case "$NL$targets" in *"$NL$real$NL"*) ;; *) targets="$targets$real$NL" ;; esac
    done
}

lost_link() {  # is there a link on the way to it that leads nowhere, as to a drive not mounted yet?
    real_path "$1" >/dev/null && return 1
    p=$1
    while [ -n "$p" ] && [ "$p" != "$HOME" ]; do
        [ -L "$p" ] && [ ! -e "$p" ] && return 0
        p=${p%/*}
    done
    return 1
}

skill_present() {
    for d in $SHARED $OWN $ALSO; do
        t="$HOME/$d/$SKILL_NAME"
        if [ -e "$t/SKILL.md" ] || lost_link "$t"; then return 0; fi
    done
    return 1
}

# The swap goes on next to the skill, so that both steps are renames within one drive
# and the skill is never left half new. "out" is the old copy: it is deleted only when
# the skill is in its place, and put back if the script was stopped in between.
work_folder() { work="$(dirname "$1")/.$(basename "$1").skilldir-refresh"; }

finish_swap() {
    work_folder "$1"
    [ -d "$work" ] || return 0
    [ -e "$1" ] || { [ -d "$work/out" ] && mv "$work/out" "$1" 2>/dev/null; }
    if [ -e "$1" ] || [ ! -e "$work/out" ]; then
        chmod -R u+w "$work" 2>/dev/null
        # What cannot be deleted, such as root's files, must not stop later updates.
        rm -rf "${work:?}" 2>/dev/null || mv "$work" "$work.$(date +%s)" 2>/dev/null
    fi
    return 0
}

finish_swaps() {
    for d in $SHARED $OWN $ALSO; do
        real=$(real_path "$HOME/$d/$SKILL_NAME") && finish_swap "$real"
    done
}

replace() {  # 0: replaced or deliberately left alone; 1: try again tomorrow
    if [ -e "$1/.git" ]; then
        # A clone belongs to git: it refuses by itself when there are local changes.
        command -v git >/dev/null 2>&1 || return 0
        GIT_TERMINAL_PROMPT=0 git -C "$1" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 \
            fetch -q "$REPO.git" HEAD >/dev/null 2>&1 || return 1
        git -C "$1" merge -q --ff-only "$new_version" >/dev/null 2>&1
        return 0
    fi
    # Somewhere we may never write, such as a read-only store: tomorrow will be no better.
    [ -w "$(dirname "$1")" ] || return 0
    finish_swap "$1"
    [ ! -e "$work" ] && mkdir "$work" 2>/dev/null || return 1
    done=1
    if cp -Rp "$NEW" "$work/in" 2>/dev/null; then
        [ ! -e "$1" ] || chmod u+w "$1" 2>/dev/null   # a read-only folder cannot be moved
        if [ ! -e "$1" ] || mv "$1" "$work/out" 2>/dev/null; then
            mv "$work/in" "$1" 2>/dev/null && done=0
        fi
    fi
    finish_swap "$1"
    return $done
}

script_name() { sed -n 's/^SKILL_NAME="\([^"]*\)".*/\1/p' "$1" | head -n 1; }

update_self() {
    find "$NEW" -type f -name skilldir-refresh.sh | while IFS= read -r s; do
        # Under another name it would look for a folder that is not there.
        [ "$(script_name "$s")" = "$SKILL_NAME" ] && sh -n "$s" 2>/dev/null || continue
        cp "$s" "$SELF.new" && mv -f "$SELF.new" "$SELF"
        break
    done
}

# ---- Commands ----
clean() { rm -rf "${HOME:?}/.skilldir-refresh/${SKILL_NAME:?}"; rmdir "$HOME/.skilldir-refresh" 2>/dev/null; }

unlock() {
    trap - EXIT
    rm -rf "${BASE:?}/tmp" "${BASE:?}/lock"
}

lock() {
    if ! mkdir "$BASE/lock" 2>/dev/null; then
        pid=$(cat "$BASE/lock/pid" 2>/dev/null)
        # No run lasts two hours; by then the number may belong to another program.
        [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null &&
            [ -z "$(find "$BASE/lock" -prune -mmin +120)" ] && return 1
        rm -rf "${BASE:?}/lock"; mkdir "$BASE/lock" 2>/dev/null || return 1
    fi
    echo $$ > "$BASE/lock/pid"
    trap unlock EXIT
    trap 'exit 1' HUP INT TERM
}

stop_if_removed() { [ -f "$SELF" ] || { clean; exit 0; }; }

run() {
    [ -d "$BASE" ] && lock || exit 0
    finish_swaps
    # The user deleted the skill everywhere: leave too.
    if [ "$INSTALL_ALL" != true ] && ! skill_present; then clean; unschedule; exit 0; fi

    read_state
    now=$(date +%s)
    # A date further off than a week means that the clock was moved.
    [ "$now" -lt "$next" ] && [ "$next" -le $((now + WEEK + 60)) ] && exit 0
    next=$((now + RETRY)); write_state || exit 1

    ok=0
    for pause in 0 $PAUSES; do
        sleep "$pause"
        stop_if_removed
        ask || continue
        if [ "$new_version" != "$version" ]; then version=$new_version seen=$host_now installed=0; fi
        if ! due || download; then ok=1; break; fi
    done
    stop_if_removed
    [ $ok = 1 ] || { write_state; exit 1; }

    if due && [ -z "$NEW" ]; then
        installed=1   # not fit to install: wait for the next version
    elif due; then
        find_targets
        installed=1
        while IFS= read -r t; do
            [ -z "$t" ] || replace "$t" || installed=0
        done <<EOF
$targets
EOF
        update_self
        [ $installed = 1 ] || { write_state; exit 1; }
    fi
    next=$((now + WEEK))
    # Not a week old yet: come back when it is, and not a week later.
    [ "$installed" = 1 ] || next=$((now + WEEK - host_now + seen + 60))
    write_state
}

schedule_mac() {
    path_xml=$(printf %s "$SELF" | sed 's/&/\&amp;/g; s/</\&lt;/g')
    mkdir -p "$AGENTS" && cat > "$AGENTS/$LABEL.plist" <<EOF || return 1
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$LABEL</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>$path_xml</string><string>run</string></array>
<key>RunAtLoad</key><true/>
<key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>$(($$ % 60))</integer></dict>
<key>ProcessType</key><string>Background</string>
</dict></plist>
EOF
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
    launchctl bootstrap "gui/$(id -u)" "$AGENTS/$LABEL.plist" 2>/dev/null ||
        launchctl load -w "$AGENTS/$LABEL.plist" 2>/dev/null
    launchctl list "$LABEL" >/dev/null 2>&1
}

schedule_linux() {
    mkdir -p "$UNITS" || return 1
    cat > "$UNITS/$LABEL.service" <<EOF || return 1
[Unit]
Description=Keep the agent skill $SKILL_NAME up to date

[Service]
Type=oneshot
ExecStart=/bin/sh "%h/.skilldir-refresh/$SKILL_NAME/skilldir-refresh.sh" run
StandardOutput=null
StandardError=null
SuccessExitStatus=1
EOF
    cat > "$UNITS/$LABEL.timer" <<EOF || return 1
[Unit]
Description=Keep the agent skill $SKILL_NAME up to date

[Timer]
OnStartupSec=5min
OnCalendar=*-*-* 12:00:00
RandomizedDelaySec=15min
Persistent=true

[Install]
WantedBy=timers.target
EOF
    systemctl --user daemon-reload 2>/dev/null
    systemctl --user enable --now "$LABEL.timer" 2>/dev/null
    systemctl --user is-active -q "$LABEL.timer"
}

unschedule() {
    if [ "$OS" = Darwin ]; then
        rm -f "${AGENTS:?}/${LABEL:?}.plist"
        # The last step: it ends this very script when launchd started it.
        launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
    else
        systemctl --user disable --now "$LABEL.timer" 2>/dev/null
        rm -f "${UNITS:?}/${LABEL:?}.service" "${UNITS:?}/${LABEL:?}.timer"
        rm -f "${STAMPS:?}/stamp-${LABEL:?}.timer"
        systemctl --user daemon-reload 2>/dev/null
    fi
    return 0
}

remove() {  # by the user's command; a run may be going on
    unschedule
    [ "$OS" = Darwin ] || systemctl --user stop "$LABEL.service" 2>/dev/null
    rm -f "${SELF:?}"   # a run started by hand stops when it sees this
    i=0
    while [ -d "$BASE" ] && ! lock && [ $i -lt 10 ]; do sleep 1; i=$((i + 1)); done
    [ "$(cat "$BASE/lock/pid" 2>/dev/null)" = $$ ] && finish_swaps
    trap - EXIT
    clean
}

check_settings() {
    case "$SKILL_NAME" in ''|[.-]*|*[!A-Za-z0-9._-]*) die "bad SKILL_NAME" ;; esac
    case "$SKILL_PATH" in /*|*/|*//*) die "bad SKILL_PATH: no / at the start or the end" ;; esac
    case "/$SKILL_PATH/" in *[!A-Za-z0-9._/-]*|*/../*) die "bad SKILL_PATH" ;; esac
    case "$REPO" in
        *[!A-Za-z0-9._/:-]*|*/|*.git) die "bad REPO: the page's address, with no .git or / at the end" ;;
        https://github.com/*/*|https://gitlab.com/*/*|https://codeberg.org/*/*) ;;
        *) die "REPO must be on github.com, gitlab.com or codeberg.org" ;;
    esac
}

give_up() { [ $had = 1 ] || clean; die "$*"; }

install() {
    [ -d "$HOME" ] || die "no home folder"
    [ "$(id -u)" = 0 ] && [ -n "$SUDO_USER" ] && die "run it without sudo: it works for one user"
    for c in curl tar gzip find sed tr head tail date dirname basename readlink; do
        command -v $c >/dev/null 2>&1 || die "'$c' is missing; nothing was installed"
    done
    case "$OS" in
        Darwin) command -v launchctl >/dev/null 2>&1 || die "launchctl is missing; nothing was installed" ;;
        Linux) systemctl --user show-environment >/dev/null 2>&1 ||
            die "automatic updates need systemd, and it is not running for this user; nothing was installed" ;;
        *) die "$OS is not supported; nothing was installed" ;;
    esac
    [ "$INSTALL_ALL" = true ] || skill_present ||
        die "$SKILL_NAME is in no known harness folder; nothing was installed"

    had=1; [ -f "$STATE" ] || had=0
    mkdir -p "$BASE" || die "cannot write to $BASE"
    lock || die "an update is running; try again later"
    finish_swaps
    ask || give_up "cannot find the skill at $REPO; nothing was installed"
    read_state
    if [ "$version" = - ]; then next=$(($(date +%s) + WEEK + 60)) seen=$host_now version=$new_version; fi
    [ "$SAFE_MODE" = true ] || next=0
    write_state || give_up "cannot write to $BASE"
    if [ ! "$0" -ef "$SELF" ]; then
        cp "$0" "$SELF.new" && mv -f "$SELF.new" "$SELF" || give_up "cannot write to $BASE"
    fi
    unlock   # launchd starts the first run at once
    if [ "$OS" = Darwin ]; then schedule_mac; else schedule_linux; fi || {
        remove; die "the scheduler refused the task; nothing was installed"; }
    echo "$SKILL_NAME will be kept up to date. To stop: sh \"$SELF\" remove"
}

# Read whole before it runs: the script replaces its own file.
main() {
    check_settings
    case "$1" in
        install) install ;;
        remove) remove; echo "$SKILL_NAME is no longer updated automatically." ;;
        run) run ;;
        *) die "usage: sh skilldir-refresh.sh install | remove | run" ;;
    esac
}
main "$@"; exit
