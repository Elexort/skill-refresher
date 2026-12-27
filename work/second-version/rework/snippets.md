# Code that has been tried in both shells

**The five nearest names**, sh: 491 names in about 0.1 s; the same results in PowerShell 5.1 by the same formula.

```
near() { awk -v q="$1" 'function pairs(s, a,  i, n) { gsub(/-/, "", s); s = "^" s; for (i = 1; i < length(s); i++) if (!(substr(s, i, 2) in a)) { a[substr(s, i, 2)] = 1; n++ } return n }
  function plain(s) { s = tolower(s); gsub(/[^a-z0-9]+/, "-", s); gsub(/^-|-$/, "", s); return s }
  BEGIN { q = plain(q); n = pairs(q, p); k = split(q, w, "-") }
  { s = plain($0); split("", a); m = pairs(s, a); c = 0; for (x in p) if (x in a) c++; b = 0
    for (i = 1; i <= k; i++) b += index("-" s "-", "-" w[i] "-") ? 3 : index("-" s, "-" w[i]) ? 2 : index(s, w[i]) ? 1 : 0
    printf "%.4f %s\n", b / k + 2 * c / (n + m), $0 }' "$2" | sort -k1,1nr -k2 | head -n 5 | cut -d' ' -f2; }
```

**Many files at once**, 79 versions of one file. sh, 1.3 s: `curl -sf -Z --parallel-max 20 -K list`, where the list has a
line `url = "…"` and a line `output = "…"` for each, the output names relative (in Git Bash `/tmp/…` inside the list
fails). An empty list is an error of curl. PowerShell 5.1, 0.4 s: `Add-Type -AssemblyName System.Net.Http`,
`[Net.ServicePointManager]::DefaultConnectionLimit = 20`, `HttpClient.GetByteArrayAsync` for each, then
`[Threading.Tasks.Task]::WaitAll`.

**The quick question** in PowerShell 5.1:

```
Invoke-WebRequest "$repo.git/git-upload-pack" -Method Post -UseBasicParsing -Headers @{'Git-Protocol'='version=2'} `
    -ContentType 'application/x-git-upload-pack-request' `
    -Body ([Text.Encoding]::ASCII.GetBytes("0012command=fetch`n00010010no-progress`n0032want $h`n0009done`n0000"))
```

then `-cmatch 'PACK'` on the first bytes: `-match` would also find the `pack` of `upload-pack` in a refusal.
