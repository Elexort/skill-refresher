#!/bin/sh
# Runs the real script against a real public repository, in a made-up home folder.
# GitHub allows 60 lookups of a folder an hour, so most scenarios use a repository that is
# itself the skill: that needs none.
# "schedule" as the first argument also tries the real scheduler, in the real home.
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d) || exit 1
trap 'rm -rf "${work:?}"' EXIT
fails=0
check() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi; }

setup() {  # setup INSTALL_ALL [REPO PATH]; a fresh home with the script in place
    n=$((${n:-0} + 1)); H="$work/home $n"; B="$H/.skilldir-refresh/test-skill"
    mkdir -p "$B"
    repo=${2-https://github.com/Elexort/read-page}; path=${3-}
    sed -e "s,^REPO=.*,REPO=\"$repo\"," -e "s,^SKILL_PATH=.*,SKILL_PATH=\"$path\"," \
        -e 's,^SKILL_NAME=.*,SKILL_NAME="test-skill",' -e "s,^INSTALL_ALL=.*,INSTALL_ALL=$1," \
        -e 's,^PAUSES=.*,PAUSES="0 0",' "$here/skilldir-refresh.sh" > "$B/skilldir-refresh.sh"
}
skill() { mkdir -p "$H/$1/test-skill"; echo old > "$H/$1/test-skill/SKILL.md"; echo x > "$H/$1/test-skill/gone.txt"; }
run() { HOME="$H" sh "$B/skilldir-refresh.sh" run; }
new() { grep -q 'name: read-page' "$H/$1/test-skill/SKILL.md" 2>/dev/null && [ ! -e "$H/$1/test-skill/gone.txt" ]; }
old() { [ "$(cat "$H/$1/test-skill/SKILL.md" 2>/dev/null)" = old ]; }
state() { cat "$B/state"; }

setup false; skill .agents/skills; skill .codex/skills; mkdir -p "$H/.claude"
run
check "a new version is noted, not installed" 'old .agents/skills && [ "$(state | cut -d" " -f3)" = 0 ]'
check "nothing of it is left on disk" '[ ! -e "$B/tmp" ] && [ ! -e "$B/lock" ]'
version=$(state | cut -d' ' -f4)
before=$(state); run
check "within the week it does not go online" '[ "$(state)" = "$before" ]'
echo "0 $(($(date +%s) - 600000)) 0 $version" > "$B/state"; run
check "a version under a week old waits" 'old .agents/skills'
check "and is looked at again when the week is over" '[ $(($(state | cut -d" " -f1) - $(date +%s))) -lt 6000 ]'
echo "0 1000 0 0000000000000000000000000000000000000000" > "$B/state"; run
check "another version starts the week anew" 'old .agents/skills && [ "$(state | cut -d" " -f4)" = "$version" ]'
echo "99999999999 1000 0 $version" > "$B/state"; run
check "after a week it is installed, whatever the clock said" 'new .agents/skills && new .codex/skills'
check "harnesses without the skill are left alone" '[ ! -e "$H/.claude/skills" ]'
check "and it is marked as installed" '[ "$(state | cut -d" " -f3)" = 1 ]'
skill .agents/skills; echo "0 1000 1 $version" > "$B/state"; run
check "what is installed is not downloaded again" 'old .agents/skills'

setup true; mkdir -p "$H/.claude" "$H/.codex" "$H/.gemini/config" "$H/dev/skills/s" "$H/plain/s" "$H/.cursor/skills" "$H/.bob/skills" "$H/.gemini/skills"
git init -q "$H/dev"; echo old > "$H/dev/skills/s/SKILL.md"; echo old > "$H/plain/s/SKILL.md"
ln -s "$H/dev/skills/s" "$H/.cursor/skills/test-skill"; ln -s "$H/plain/s" "$H/.bob/skills/test-skill"
git clone -q https://github.com/Elexort/read-page "$H/.gemini/skills/test-skill"
c="$H/.gemini/skills/test-skill"; git -C "$c" reset -q --hard HEAD~1; echo mine > "$c/README.md"
k="$H/.kiro/skills/test-skill"; git clone -q https://github.com/Elexort/read-page "$k"
git -C "$k" reset -q --hard HEAD~1
echo "0 1000 0 $version" > "$B/state"; run
check "a clone is updated by git" 'git -C "$k" merge-base --is-ancestor "$version" HEAD'
check "INSTALL_ALL adds it to the shared folder and to harnesses that need their own" 'new .agents/skills && new .claude/skills && new .gemini/config/skills'
check "but not where it would show up twice, nor to absent harnesses" '[ ! -e "$H/.codex/skills" ] && [ ! -e "$H/.trae" ]'
check "a link stays a link and its folder is updated" '[ -L "$H/.bob/skills/test-skill" ] && new .bob/skills'
check "a link into a checkout is left alone" '[ "$(cat "$H/dev/skills/s/SKILL.md")" = old ]'
check "local changes in a clone survive" '[ "$(cat "$c/README.md")" = mine ]'

setup false; mkdir -p "$H/dots/skills/test-skill" "$H/.claude" "$H/.agents/skills/test-skill/sub"; git init -q "$H/dots"; echo old > "$H/dots/skills/test-skill/SKILL.md"
ln -s "$H/dots/skills" "$H/.claude/skills"; skill .agents/skills; echo x > "$H/.agents/skills/test-skill/sub/f"; chmod 555 "$H/.agents/skills/test-skill/sub"
skill .codex/skills; w="$H/.codex/skills/.test-skill.skilldir-refresh"; mkdir "$w"; mv "$H/.codex/skills/test-skill" "$w/out"; mkdir "$w/in"
echo "$(($(date +%s) + 1000)) 1000 0 $version" > "$B/state"; run
check "a swap that was cut short is undone" 'old .codex/skills && [ ! -e "$w" ]'
echo "0 1000 0 $version" > "$B/state"; run
check "a checkout behind a linked parent folder is left alone" 'old .claude/skills'
check "a read-only folder in the old skill is no obstacle" 'new .agents/skills && [ ! -e "$H/.agents/skills/.test-skill.skilldir-refresh" ] && [ "$(state | cut -d" " -f3)" = 1 ]'

setup false https://github.com/exa-labs/agent-skills .github; skill .agents/skills; run
echo "0 1000 0 $(state | cut -d" " -f4)" > "$B/state"; run
check "a version without a SKILL.md is passed over" 'old .agents/skills && [ "$(state | cut -d" " -f3)" = 1 ]'

setup false; HOME="$H" sh "$B/skilldir-refresh.sh" remove >/dev/null
check "remove works from its own copy" '[ ! -e "$H/.skilldir-refresh" ]'

setup false https://github.com/exa-labs/agent-skills skills/no-such; skill .agents/skills
echo "0 1000 0 $version" > "$B/state"; run
check "after a failure it tries again in a day" 'old .agents/skills && [ $(($(state | cut -d" " -f1) - $(date +%s))) -lt 72001 ]'

for r in "https://github.com/exa-labs/agent-skills|skills/exa-search" "https://gitlab.com/gitlab-org/cli|docs" "https://codeberg.org/forgejo/forgejo|models"; do
    setup false "${r%|*}" "${r#*|}"; skill .agents/skills; run
    check "a version is found at $r" '[ ${#version} = 40 ] && state | grep -Eq "^[0-9]+ [0-9]+ 0 [0-9a-f]{40}$"'
done

for f in OWN ALSO; do
    a=$(awk "/^$f=\"/{f=1;next} /^\"/{f=0} f" "$here/skilldir-refresh.sh")
    b=$(tr -d '\r' < "$here/skilldir-refresh.ps1" | awk "tolower(\$0) ~ /^.$(echo $f | tr A-Z a-z) = @'/{f=1;next} /^'@/{f=0} f")
    check "the $f list is the same in both scripts" '[ -n "$a" ] && [ "$a" = "$b" ]'
done

if [ "$1" = schedule ]; then
    H=$HOME; B="$H/.skilldir-refresh/test-skill"; setup_home=$H
    setup false; script="$B/skilldir-refresh.sh"; H=$setup_home; B="$H/.skilldir-refresh/test-skill"
    sh "$script" install 2>/dev/null; check "without the skill it refuses to install" '[ ! -e "$B" ]'
    skill .agents/skills
    sh "$script" install && sh "$script" install >/dev/null
    check "it installs, twice over" '[ -f "$B/state" ] && [ -f "$B/skilldir-refresh.sh" ]'
    echo "0 1000 0 $version" > "$B/state"
    if [ "$(uname)" = Darwin ]; then launchctl kickstart "gui/$(id -u)/skilldir-refresh.test-skill"
    else systemctl --user list-timers --all --no-pager | grep test-skill; systemctl --user start skilldir-refresh.test-skill.service; fi
    i=0; while [ $i -lt 40 ] && [ "$(cut -d' ' -f3 "$B/state")" != 1 ]; do sleep 1; i=$((i + 1)); done
    check "the scheduler's own start updates the skill" 'new .agents/skills'
    rm -rf "${H:?}/.agents/skills/test-skill"
    if [ "$(uname)" = Darwin ]; then launchctl kickstart "gui/$(id -u)/skilldir-refresh.test-skill"; sleep 5
        check "with the skill gone it removes itself" '[ ! -e "$B" ] && ! launchctl list skilldir-refresh.test-skill >/dev/null 2>&1'
    else systemctl --user start skilldir-refresh.test-skill.service
        check "with the skill gone it removes itself" '[ ! -e "$B" ] && ! systemctl --user cat skilldir-refresh.test-skill.timer >/dev/null 2>&1'
    fi
    sh "$script" remove >/dev/null; rm -rf "${H:?}/.agents/skills/test-skill"
fi
echo "failures: $fails"; [ $fails = 0 ]
