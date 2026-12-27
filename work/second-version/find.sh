#!/bin/sh
# A trial of the search for a skill's source in plain sh and curl: find.sh NAME SKILL.md
# Asks the catalogue and the hosts at once, keeps the repositories that ever had this very file, takes them by
# installs, then by stars, and stops at the first whose own history has it.
name=$1; T=$(mktemp -d); tr -d '\r' < "$2" > "$T/lf"; cd "$T" || exit 1; trap 'rm -rf "${T:?}"' EXIT
blob() { printf 'blob %s\0' "$(wc -c < "$1" | tr -d ' ')" | cat - "$1" | if command -v sha1sum > /dev/null; then sha1sum; else shasum; fi | cut -c1-40; }
now() { date +%s%N | cut -c1-13; }
api() { echo >> counted; curl -sf -m 25 "https://api.github.com/repos/$1"; }
h=$(blob lf); t0=$(now); : > counted; : > known

# 1. everyone at once
curl -s -m 20 -Z -o cat "https://skills.sh/api/search?q=$name&limit=100" \
    --next -s -m 20 -o gh "https://api.github.com/search/repositories?q=$name+in:name&per_page=30" \
    --next -s -m 20 -o gl "https://gitlab.com/api/v4/projects?search=$name&per_page=30&order_by=star_count"
{ tr '{' '\n' < cat | sed -n 's/.*"source":"\([A-Za-z0-9._-]*\/[A-Za-z0-9._-]*\)".*"name":"\([^"]*\)".*"installs":\([0-9]*\).*/\3 0 github.com \1 \2/p' |
      awk -v n="$name" 'tolower($5) == tolower(n) { print $1, $2, $3, $4 }'
  awk -F'"' '/^      "full_name"/ { r = $4 } /^      "stargazers_count"/ { gsub(/[^0-9]/, ""); print 0, $0, "github.com", r }' gh
  tr ',' '\n' < gl | awk -F'"' '/"path_with_namespace"/ { r = $4 } /"star_count"/ { gsub(/[^0-9]/, ""); print 0, $0, "gitlab.com", r }'
} | sort -k1,1nr -k2,2nr | awk '!seen[tolower($3 $4)]++' > found
t1=$(now)

# 2. who ever had this very file
printf '0012command=fetch\n00010010no-progress\n0032want %s\n0009done\n0000' "$h" > question; i=1000
while read -r _ _ host r; do i=$((i + 1)); [ $i = 1001 ] || echo next
    printf 'url = "https://%s/%s.git/git-upload-pack"\nheader = "Git-Protocol: version=2"\nheader = "Content-Type: application/x-git-upload-pack-request"\ndata-binary = "@question"\noutput = "a%s"\nmax-time = 20\nsilent\n' "$host" "$r" $i
done < found > ask; [ ! -s ask ] || curl -Z --parallel-max 20 -K ask; i=1000
while read -r l; do i=$((i + 1)); head -c 64 "a$i" 2> /dev/null | grep -aq PACK && echo "$l"; done < found > maybe
t2=$(now)

# 3. the first whose history has it
versions() {  # versions REPO REF PATH: is one of them ours?
    curl -sf -m 20 "https://github.com/$1/commits/$2/$3.atom" | grep -oE 'Commit/[0-9a-f]{40}' | cut -d/ -f2 > shas
    [ "$(wc -l < shas)" -lt 20 ] || api "$1/commits?sha=$2&path=$3&per_page=100" | grep -oE '^    "sha": "[0-9a-f]{40}"' | cut -d'"' -f4 > shas
    last=$(tail -n 1 shas); [ -n "$last" ] || return 1
    rm -f v*; i=1000; while read -r c; do i=$((i + 1)); printf 'url = "https://raw.githubusercontent.com/%s/%s/%s"\noutput = "v%s"\n' "$1" "$c" "$3" $i; done < shas > get
    curl -sf -Z --parallel-max 20 -K get; i=1000
    while read -r c; do i=$((i + 1)); [ -f v$i ] && [ "$(blob v$i)" = "$h" ] && { hit="version $((i - 1000)) of $(wc -l < shas), $3"; return 0; }; done < shas; return 1
}
path() {  # path REPO REF [NOT THIS ONE]: where the skill is: the same file, the same folder, the same name inside, the only one
    api "$1/git/trees/$2?recursive=1" | awk -F'"' '/"path":/ { p = $4 } /"sha":/ && p ~ /(^|\/)SKILL\.md$/ { print $4, p; p = "" }' | grep -vF " ${3:-//}" > skills
    p=$(awk -v h="$h" -v n="$name" '$1 == h { print 0, length($2), $2 } $2 ~ "(^|/)" n "/SKILL.md$" { print 1, length($2), $2 }' skills | sort -k1,1n -k2,2n | head -n 1 | cut -d' ' -f3)
    if [ -z "$p" ]; then rm -f n*; i=1000; while read -r _ q; do i=$((i + 1)); printf 'url = "https://raw.githubusercontent.com/%s/%s/%s"\noutput = "n%s"\n' "$1" "$2" "$q" $i; done < skills > get
        [ -s get ] || return 1
        curl -sf -Z --parallel-max 20 -K get; p=$(for f in n1*; do sed -n '1,20s/^name: *["'\'']*\([^"'\'' ]*\).*/\1/p' "$f" 2> /dev/null | head -n 1 | grep -qix "$name" && sed -n "$((${f#n} - 1000))p" skills | cut -d' ' -f2; done | head -n 1); fi
    [ -n "$p" ]
}
while read -r n s host r; do [ "$host" = github.com ] || { echo "$host/$r" >> known; continue; }
    at=HEAD; was=; hit=; k=0
    while [ $k -lt 6 ] && path "$r" $at "$was"; do k=$((k + 1)); versions "$r" $at "$p" && break; was=$p; at="$last^"; done
    [ -z "$hit" ] || break
done < maybe
[ -n "$hit" ] && hit="$r ($n installs), $hit" || hit="not proved $(cat known)"
printf '%-28s %3s candidates, %2s may have had it -> %s\n' "$name" "$(wc -l < found)" "$(wc -l < maybe)" "$hit"
echo "      asking all $((t1 - t0)) ms, the file $((t2 - t1)) ms, history $(( $(now) - t2 )) ms; counted requests $(wc -l < counted)"
