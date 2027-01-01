# How the rules were held against our files and the logs, in WSL or any Linux on x64, without root; everything goes into /tmp/av (1.4 GB).
# Put together from the steps that were run one by one on 1 January 2027; not run as a whole. Needs apt-get, git, curl, unzip, python3.
#   sh again.sh get                      the scanners and the rules, unpacked and not installed
#   sh again.sh files FOLDER             YARA and ClamAV over our files: the scripts, both starters, plist, units
#   sh again.sh windows FOLDER           Sigma (Hayabusa) and Elastic over the artifact of rules.yml: FOLDER/<scene>/*.evtx
#   sh again.sh linux|macos FILE         Sigma and Elastic over the artifact of unix.yml: audit.log | es.jsonl.gz
# Look at the newest versions first: YARA-Forge, Hayabusa. Always try something that has to be found, too.
here=$(cd "$(dirname "$0")" && pwd); R=/tmp/av/root; export LD_LIBRARY_PATH=$R/usr/lib/x86_64-linux-gnu
mkdir -p /tmp/av/apt /tmp/av/rules /tmp/av/haya /tmp/av/hits /tmp/av/clamdb
case $1 in
get)
    cd /tmp/av/apt || exit
    for p in clamav clamav-freshclam clamav-base libclamav12 yara python3-yaml $(apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts --no-breaks --no-replaces --no-enhances clamav yara | grep '^lib[a-z]' | sort -u); do
        dpkg -s "$p" > /dev/null 2>&1 || apt-get download "$p"; done
    for d in *.deb; do dpkg -x "$d" $R; done
    cd /tmp/av/rules || exit
    for k in core extended full; do curl -sSLO https://github.com/YARAHQ/yara-forge/releases/download/20261227/yara-forge-rules-$k.zip; unzip -qo yara-forge-rules-$k.zip; done
    for r in Neo23x0/signature-base elastic/detection-rules elastic/protections-artifacts SigmaHQ/sigma; do git clone -q --depth 1 https://github.com/$r; done
    cd /tmp/av/haya && curl -sSLo h.zip https://github.com/Yamato-Security/hayabusa/releases/download/v4.7.0/hayabusa-4.7.0-lin-x64-musl.zip && unzip -qo h.zip && chmod +x hayabusa-*
    pip install -q --target /tmp/av/pylib eql lark
    curl -sSLo /tmp/av/evtx_dump https://github.com/omerbenamram/evtx/releases/download/v0.18.0/evtx_dump-v0.18.0-x86_64-unknown-linux-musl && chmod +x /tmp/av/evtx_dump
    printf 'DatabaseMirror database.clamav.net\nDatabaseDirectory /tmp/av/clamdb\nDatabaseOwner %s\nForeground yes\n' "$(id -un)" > /tmp/av/freshclam.conf; $R/usr/bin/freshclam --config-file=/tmp/av/freshclam.conf ;;
files)
    cd /tmp/av/rules || exit
    for k in core extended full; do echo "== YARA-Forge $k"; $R/usr/bin/yara -w -r -s packages/$k/yara-rules-$k.yar "$2"; done
    echo '== signature-base, Elastic'; find signature-base/yara protections-artifacts/yara -name '*.yar' | while read -r f; do $R/usr/bin/yara -w -r -d filename=x -d filepath=x -d extension=x -d filetype=x -d owner=x "$f" "$2" 2>&1 | grep -v '^error'; done
    $R/usr/bin/clamscan -r -d /tmp/av/clamdb --detect-pua=yes --heuristic-alerts=yes --alert-macros=yes "$2" ;;
windows)
    for d in "$2"/*/; do n=$(basename "$d"); (cd /tmp/av/haya && ./hayabusa-4.7.0-lin-x64-musl dfir-timeline -d "$d" -w -L -n -A -a -b -C -Q -q -N -K -t jsonl -O -p super-verbose -m low -o "/tmp/av/hits/$n.jsonl"); done
    for f in /tmp/av/hits/*.jsonl; do echo "== $f"; python3 -c 'import json, sys, collections
for (a, b), n in collections.Counter((d["Level"], d["RuleTitle"]) for d in map(json.loads, open(sys.argv[1]))).most_common(): print(n, a, b)' "$f"; done
    python3 "$here/ecs.py" "$2" ;;
linux|macos) python3 "$here/nix.py" "$1" "$2" ;;
esac
