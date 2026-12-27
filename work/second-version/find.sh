#!/bin/sh
# prototype: where did an installed skill come from? plain sh and curl
name=$1; T=$(mktemp -d); tr -d '\r' < "$2" > "$T/lf"; cd "$T" || exit 1; trap 'rm -rf "${T:?}"' EXIT
sha() { if command -v sha1sum >/dev/null; then sha1sum; else shasum; fi | cut -c1-40; }
blob() { printf 'blob %s\0' "$(wc -c < "$1" | tr -d ' ')" | cat - "$1" | sha; }
now() { date +%s%N | cut -c1-13; }
api() { curl -sf -m 25 "https://api.github.com/repos/$1"; }
h=$(blob lf); t0=$(now)
curl -sf -m 20 "https://skills.sh/api/search?q=$name&limit=100" | tr '{' '\n' |
    sed -n 's/.*"source":"\([A-Za-z0-9._-]*\/[A-Za-z0-9._-]*\)".*"name":"\([^"]*\)".*"installs":\([0-9]*\).*/\3 \1 \2/p' |
    awk -v n="$name" 'tolower($3) == tolower(n) { print $1, $2 }' | sort -rn > found
t1=$(now); printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$h" > question; i=100
while read -r n r; do i=$((i + 1)); [ $i = 101 ] || echo next
    printf 'url = "https://github.com/%s.git/git-upload-pack"\nheader = "Git-Protocol: version=2"\nheader = "Content-Type: application/x-git-upload-pack-request"\ndata-binary = "@question"\noutput = "a%s"\nmax-time = 20\nsilent\n' "$r" $i
done < found > ask; curl -Z --parallel-max 20 -K ask
i=100; while read -r n r; do i=$((i + 1)); head -c 64 "a$i" 2>/dev/null | grep -aq PACK && echo "$n $r"; done < found > maybe
t2=$(now); echo "$name: $(wc -l < found) with this name, $(wc -l < maybe) may have had the file; catalogue $((t1 - t0)) ms, question $((t2 - t1)) ms"
walk() {  # walk REPO COMMIT PATH: is one of the versions ours? sets last, the oldest change
    api "$1/commits?sha=$2&path=$3&per_page=100" | grep -oE '^    "sha": "[0-9a-f]{40}"' | cut -d'"' -f4 > shas; last=$(tail -n 1 shas); [ -n "$last" ] || return 1
    rm -f v*; i=100; while read -r c; do i=$((i + 1)); printf 'url = "https://raw.githubusercontent.com/%s/%s/%s"\noutput = "v%s"\n' "$1" "$c" "$3" $i; done < shas > get; curl -sf -Z --parallel-max 20 -K get
    i=100; while read -r c; do i=$((i + 1)); [ -f v$i ] && [ "$(blob v$i)" = "$h" ] && { hit="version $((i - 100)) of $(wc -l < shas) in $3"; return 0; }; done < shas; return 1
}
while read -r n r; do s=$(now); at=HEAD; was=; hit=; k=0
    while [ $k -lt 6 ]; do k=$((k + 1))
        p=$(api "$r/git/trees/$at?recursive=1" | tr ',' '\n' | sed -n 's/.*"path": *"\(.*\/\)*'"$name"'\/SKILL.md".*/&/p' | cut -d'"' -f4 | grep -vxF "${was:-/}" | awk '{ print length($0), $0 }' | sort -n | head -n 1 | cut -d' ' -f2)
        [ -n "$p" ] || break; walk "$r" "$at" "$p" && break; was=$p; at="$last^"
    done
    echo "   $r, $n installs: ${hit:-not proved} ($(( $(now) - s )) ms)"
done < maybe
