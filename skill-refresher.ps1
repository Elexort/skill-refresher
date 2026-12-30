# skill-refresher: keeps the skills of AI agents up to date in the folders of all their programs, in the background.
# Windows 10 and newer, the built-in PowerShell 5.1. macOS and Linux have its twin, skill-refresher.sh: change both
# together. How it works: ARCHITECTURE.md. The file stays ASCII: PowerShell 5.1 reads it in the local code page.
& {   # One block: half a download does nothing, and "irm ... | iex" leaves nothing behind in the user's session.
$Version = '0.6.0'
$Name = 'skill-refresher'
$Owner = 'Elexort'; $Number = 1513520631   # the repository the program renews itself from; the number outlives a renaming
$Web = 'https://'
$Task = '1'                                # the form of the scheduler's task; another number has every task made anew
$Telling = 20                              # bytes. A shorter file, an empty one or a flag, is the same in every version: that it fits does not tell which one a copy is
$SecondTry = 2                             # seconds until a question that got no answer is asked once more
$Pauses = 60, 600                          # seconds before the second and the third attempt of a background run

# The programs, a line for each: its folder of skills, relative to the home folder, and its name as people know it. The same in both
# scripts. Of two folders of one program the first is taken if neither is there.
$Shared = '.agents/skills'   # Universal on the screen
$Universal = 'Universal'     # the shared folder, as if it was a program
# Not known to read the shared folder: to have a skill in the program it has to lie here.
$Own = @'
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
'@ -split '\r?\n'
# These read the shared folder as well, or are older places: a skill put here too would show up twice. "-": it has none of its own.
$Also = @'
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
'@ -split '\r?\n'
# A variable that puts the first part of the folder's path elsewhere.
$Moved = 'CLAUDE_CONFIG_DIR=.claude', 'CODEX_HOME=.codex', 'XDG_CONFIG_HOME=.config', 'AUTOHAND_HOME=.autohand', 'GROK_HOME=.grok', 'HERMES_HOME=.hermes',
    'OPENCLAW_STATE_DIR=.openclaw', 'QWEN_HOME=.qwen', 'REASONIX_HOME=.reasonix', 'VIBE_HOME=.vibe'

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$UserHome = $env:USERPROFILE
$Root = Join-Path $UserHome ".$Name"
$Itself = Join-Path $Root '.program'          # the program and its own state; no skill has a name that begins with a dot
$Self = Join-Path $Itself "$Name.ps1"
$Bin = Join-Path $Root '.bin'                  # goes into the user's PATH: only what the name starts. PowerShell would take a .ps1 of the name first, and its policy forbids that
$Starter = Join-Path $Bin "$Name.cmd"
$BashStarter = Join-Path $Bin $Name            # Git Bash, where many agents are, finds no .cmd by its bare name; cmd and PowerShell do not take this one
$Common = "$UserHome\$($Shared -replace '/', '\')"   # the shared folder itself
$HomeBin = Join-Path $UserHome '.local\bin'   # some other tools put this one into PATH: then the starters go there, and the name works at once
$EnvKey = 'HKCU:\Environment'
$MachineKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
$PathEntry = "%USERPROFILE%\.$Name\.bin"      # holds whatever the home folder's name has in it
$Shell = "$([Environment]::SystemDirectory)\WindowsPowerShell\v1.0\powershell.exe"
$Terminal = -not ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected)
$Day = 86400; $Month = 30 * $Day
$Wait = 2                                     # days before a new version is installed, unless a person says another number
$AwayTo = "$([Environment]::GetFolderPath('LocalApplicationData'))\Temp"   # where things of the person's go that stand in the way. Not %TEMP%, which may have a short name that nobody finds again, and is another one in some sessions
$Utf8 = New-Object Text.UTF8Encoding $false
$Latin = [Text.Encoding]::GetEncoding(28591)  # a letter for a byte
$Me = $MyInvocation.MyCommand.ScriptBlock.File # empty when it came from the web
$G = @{ Limit = $null; Code = 0; Lock = $null; Exit = 0; Asking = $false; Days = $null; Into = @(); Agreed = @(); Broken = $false; Found = @{}; Held = 0; Moving = $null; Waiting = $false; Asked = @{}; ToAsk = @(); Nowhere = @(); LooksAgain = $false; AllMeant = $false; Replacing = $false; Everywhere = $false; Gives = @(); Copies = @(); WasThere = @(); Notes = @(); Odd = @(); Moved = @(); Away = $null; FromThere = $false; Latest = $null; Older = $null; Untold = ''; Repos = @{}; BranchBorn = @{}; Trees = @{}; TreeAt = @{}; Past = @{}; Before = @{}
    Big = @{}; Main = @{}; Pushes = @{}; Now = 0L; Silent = $null }
$X = @{}                                      # the skill in hand: see "State"

# Whatever is told is written as whole paragraphs: only Get-Broken breaks a line, and only on a screen, between words, where the window ends.
function Write-Out($Lines, [switch]$Bad, [switch]$AsItIs) {    # a program that reads us gets UTF-8, a console every letter, whatever its code page
    if (-not @($Lines).Count) { return }
    Hide-Busy; $text = (@($Lines) -join "`r`n") + "`r`n"
    $asks = $G.Asking -and -not [Console]::IsErrorRedirected; $screen = -not ([Console]::IsOutputRedirected -or [Console]::IsErrorRedirected)
    if ($Bad) { $to = [Console]::Error; $piped = [Console]::IsErrorRedirected } else { $to = [Console]::Out; $piped = [Console]::IsOutputRedirected }
    if (-not $AsItIs) { $text = Get-Broken $text $(if ($asks -or -not $piped) { try { [Console]::WindowWidth } catch { } }) }
    if ($asks) { Write-Screen $text; return }
    if ($screen) { $Host.UI.Write($text); return }
    if (-not $piped) { $to.Write($text); return }
    $stream = if ($Bad) { [Console]::OpenStandardError() } else { [Console]::OpenStandardOutput() }
    $b = $Utf8.GetBytes($text); $stream.Write($b, 0, $b.Length); $stream.Flush()
}
function Get-Broken($Text, $Width) {   # the lines as they fit into a window. The rest of a row goes on under the beginning of its text
    if ($Width -gt 20) {
        $Width--   # a line that fills the window to its edge has an empty one after it in some of them
        $Text = @(foreach ($line in $Text -split "`r?`n") {
            $hang = [regex]::Match($line, '^ *(-?[0-9]+\) )?').Length; if ($hang * 2 -gt $Width) { $hang = 0 }
            $out = ''; $at = 0
            foreach ($m in [regex]::Matches($line, '( *)([^ ]+)')) {
                $gap = $m.Groups[1].Value; $word = $m.Groups[2].Value; $long = ($word -replace '[\x01\x02]').Length   # what marks a colour takes no room
                if ($at -gt $hang -and $at + $gap.Length + $long -gt $Width) { $gap = ''; $at = $hang; $out += "`r`n" + ' ' * $hang }
                $out += $gap + $word; $at += $gap.Length + $long
            }
            $out
        }) -join "`r`n"
    }
    $Text.Replace([char]31, ' ')
}
function Get-Unbroken($Text) { "$Text".Replace(' ', [string][char]31) }   # what must not be broken: a command to be copied, a path. Its blanks are marked until Write-Out
function Get-How {   # Get-How ARGUMENTS: the command to be typed here. While nothing is turned on yet it is the one from the web: the program goes away when it ends
    $with = if ($args) { " $args" }
    if (Test-Folder "$Itself\fresh") {
        $from = "irm ${Web}raw.githubusercontent.com/$Owner/$Name/main/$Name.ps1"
        return Get-Unbroken "powershell -c `"$(if ($with) { "& ([scriptblock]::Create(($from)))$with" } else { "$from | iex" })`""
    }
    $c = if ((Test-InPath $env:Path $Bin) -or ((Test-InPath $env:Path $HomeBin) -and (Test-Starter "$HomeBin\$Name.cmd"))) { $Name }
        elseif ($env:MSYSTEM) { $p = $BashStarter -replace '\\', '/'; if ($p -match '^[\w:/.-]+$') { $p } else { "'$($p -replace "'", "'\''")'" } }   # it is Git Bash that will read it
        elseif ($Starter -match '^[\w:\\.-]+$') { $Starter } else { "& `"$Starter`"" }
    Get-Unbroken "$c$with"
}
function Get-Short($Path) { Get-Unbroken $(if ($Path.StartsWith("$UserHome\", 'OrdinalIgnoreCase')) { "~$($Path.Substring($UserHome.Length))" } else { $Path }) }   # a path as people write it
function Get-Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Get-Text($Seconds, $Format) { [DateTimeOffset]::FromUnixTimeSeconds($Seconds).LocalDateTime.ToString($Format, [Globalization.CultureInfo]::InvariantCulture) }
function Get-Today { [DateTime]::Now.ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) }
function Get-Sha([byte[]]$Bytes) {
    $s = [Security.Cryptography.SHA1]::Create()
    try { ([BitConverter]::ToString($s.ComputeHash($Bytes)) -replace '-').ToLowerInvariant() } finally { $s.Dispose() }
}
function Get-Blob([byte[]]$Bytes) { $s = New-Object IO.MemoryStream (, $Bytes); Get-BlobOf $s $Bytes.Length }   # git's hash of a file
function Get-BlobOf($Stream, $Length, [switch]$NoReturns) {   # the same, read piece by piece: a file may be larger than the memory
    $s = [Security.Cryptography.SHA1]::Create(); $b = New-Object byte[] 1048576
    try {
        $n = [Text.Encoding]::ASCII.GetBytes("blob $Length`0"); [void]$s.TransformBlock($n, 0, $n.Length, $n, 0)
        while (($n = $Stream.Read($b, 0, $b.Length)) -gt 0) {
            if ($NoReturns) { $p = $Latin.GetBytes($Latin.GetString($b, 0, $n).Replace("`r", '')); [void]$s.TransformBlock($p, 0, $p.Length, $p, 0) } else { [void]$s.TransformBlock($b, 0, $n, $b, 0) }
        }
        [void]$s.TransformFinalBlock($b, 0, 0); ([BitConverter]::ToString($s.Hash) -replace '-').ToLowerInvariant()
    } finally { $s.Dispose() }
}
function Get-Hashes($File) {   # one hash or two: a clone made on Windows has other line ends than the repository
    $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        Get-BlobOf $f $f.Length
        $f.Position = 0; $b = New-Object byte[] 1048576; $returns = 0L
        while (($n = $f.Read($b, 0, $b.Length)) -gt 0) {
            if ($f.Position -eq $n -and [Array]::IndexOf($b, [byte]0, 0, [Math]::Min($n, 8000)) -ge 0) { break }   # no text, by git's own sign
            $returns += $n - $Latin.GetString($b, 0, $n).Replace("`r", '').Length
        }
        if ($returns) { $f.Position = 0; Get-BlobOf $f ($f.Length - $returns) -NoReturns }
    } finally { $f.Dispose() }
}
function Get-FileBlob($File) { try { $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete') } catch { return '' }; try { Get-BlobOf $f $f.Length } catch { '' } finally { $f.Dispose() } }
function ConvertTo-Address($Path) { [Uri]::EscapeDataString($Path).Replace('%2F', '/').Replace("'", '%27').Replace('(', '%28').Replace(')', '%29').Replace('!', '%21').Replace('*', '%2A') }   # slashes stay
function Test-File($Path) { [IO.File]::Exists($Path) }
function Test-Folder($Path) { [IO.Directory]::Exists($Path) }
function Join-File($Folder, $File) { "$($Folder.TrimEnd('\'))\$($File -replace '/', '\')" }

# ---- State: "key value" lines in one file for each skill; the first line is the number of the format ----
# Version, Waiting: the version is the hash of the list of the skill's files; _at is a commit to take it from, the
# latest one known to have it. waiting_at is empty if the latest version is the installed one, and is left as it was if
# what is there now has no SKILL.md: the one of the two that is asked first is where the skill was last seen in its place.
# Seen: when we first saw the version that waits, by the host's clock: this machine's may be wrong, and the date in
# a commit is set by its author. Day: when we last asked, by this machine's clock; it only decides when to ask.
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
$Lists = 'dir', 'other', 'yes', 'way', 'file', 'old', 'base', 'base_files'
$Keys = 'host repo id path there touched days task day head version version_at waiting waiting_at seen refused gone missing error changed checked' -split ' '
function Read-State($Folder, $From = 'state') {   # into $X
    $X.Clear(); $X.Folder = $Folder; $X.Skill = [IO.Path]::GetFileName($Folder); $X.Now = @()
    foreach ($k in $Keys) { $X[$k] = '' }
    foreach ($k in $Lists) { $X[$k] = @() }
    $file = Join-Path $Folder $From
    if (-not (Test-File $file)) { return $false }
    $lines = [IO.File]::ReadAllLines($file)
    if ($lines[0] -ne '1') { return $false }
    foreach ($line in $lines) {
        $k, $v = $line -split ' ', 2
        if ($k -cin $Keys) { $X[$k] = "$v" }
        elseif ($k -cin 'dir', 'other', 'yes') { $a, $b = $v -split ' ', 2; $X[$k] += @{ Was = $a; Path = $b } }
        elseif ($k -ceq 'way') { $a, $b, $c = $v -split ' ', 3; $X.way += @{ To = $a; Was = $b; Path = $c } }
        elseif ($k -ceq 'file') { $a, $b, $c = $v -split ' ', 3; $X.file += @{ Mode = $a; Hash = $b; File = $c } }
        elseif ($k -ceq 'old') { $a, $b = $v -split ' ', 2; $X.old += @{ Hash = $a; File = $b } }
        elseif ($k -ceq 'base') { $a, $b, $c = $v -split ' ', 3; $X.base += @{ Version = $a; How = $b; Path = $c } }
        elseif ($k -ceq 'base_files') { $a, $b, $c = $v -split ' ', 3; $X.base_files += @{ Version = $a; Hash = $b; File = $c } }
    }
    $true
}
function Test-Gone { -not (Test-File (Join-Path $X.Folder 'state')) }   # was the skill removed meanwhile?
function Save-State([switch]$First) {
    if (-not $First -and (Test-Gone)) { throw 'removed' }
    # A name from a repository may hold a line break: it must not become a line of its own. The mark of Get-Unbroken, 31, stays.
    $lines = @('1') + @(@($Keys | ForEach-Object { "$_ $($X[$_])" }) +
        @($X.dir | ForEach-Object { "dir $($_.Was) $($_.Path)" }) + @($X.other | ForEach-Object { "other $($_.Was) $($_.Path)" }) + @($X.yes | ForEach-Object { "yes $($_.Was) $($_.Path)" }) +
        @($X.way | ForEach-Object { "way $($_.To) $($_.Was) $($_.Path)" }) +
        @($X.file | ForEach-Object { "file $($_.Mode) $($_.Hash) $($_.File)" }) + @($X.old | ForEach-Object { "old $($_.Hash) $($_.File)" }) +
        @($X.base | ForEach-Object { "base $($_.Version) $($_.How) $($_.Path)" }) + @($X.base_files | ForEach-Object { "base_files $($_.Version) $($_.Hash) $($_.File)" }) + 'end' | ForEach-Object { $_ -replace '[\x00-\x1e]', '?' })
    $file = Join-Path $X.Folder 'state'
    Write-Bytes "$file.new" $Utf8.GetBytes(($lines -join "`n") + "`n")
    Move-Over "$file.new" $file
}
function Write-Bytes($File, [byte[]]$Bytes) {   # through to the disk: the power may go
    $f = [IO.File]::Create($File)
    try { $f.Write($Bytes, 0, $Bytes.Length); $f.Flush($true) } finally { $f.Dispose() }
}
function Move-Over($From, $To) {
    if (Test-File $To) { try { [IO.File]::Replace($From, $To, [NullString]::Value, $true); return } catch { [IO.File]::Delete($To) } }   # some file systems cannot replace
    [IO.File]::Move($From, $To)
}

function Lock-Folder($Folder) {   # Windows frees the lock by itself if the script dies
    try { $G.Lock = [IO.File]::Open((Join-Path $Folder 'lock'), 'OpenOrCreate', 'ReadWrite', 'None'); $true } catch { $false }
}
function Unlock-Folder {
    if (-not $G.Lock) { return }
    $file = $G.Lock.Name; $G.Lock.Dispose(); $G.Lock = $null
    try { [IO.File]::Delete($file) } catch { }
}
function Wait-Lock($Folder) {
    foreach ($i in 1..15) { if (Lock-Folder $Folder) { return $true }; if (-not (Test-Folder $Folder)) { return $false }; Start-Sleep -Seconds 1 }
    $false
}

# ---- The hosts ----
function Send-Many($Addresses, $AtOnce = 20, $Seconds = 300, $Method = 'GET', [byte[]]$Body, [switch]$Git) {   # an answer for each: Code, Bytes, Headers, and Path, from where it came in the end
    $all = @($Addresses); $more = @{ AtOnce = $AtOnce; Seconds = $Seconds; Method = $Method; Body = $Body; Git = $Git }
    $answers = @(Send-Once $all @more)
    # No answer, or an error of the host's: once more.
    $open = @(for ($i = 0; $i -lt $answers.Count; $i++) { if ($answers[$i].Code -eq 0 -or $answers[$i].Code -ge 500) { $i } })
    if ($open.Count) {
        Start-Sleep -Seconds $SecondTry
        $second = @(Send-Once $all[$open] @more)
        for ($i = 0; $i -lt $open.Count; $i++) { $answers[$open[$i]] = $second[$i] }
    }
    $answers
}
function Send-Once($Addresses, $AtOnce, $Seconds, $Method, [byte[]]$Body, [switch]$Git) {
    if (-not $G.Client) {
        Add-Type -AssemblyName System.Net.Http, System.Web.Extensions
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        [Net.ServicePointManager]::DefaultConnectionLimit = 20
        [Net.ServicePointManager]::Expect100Continue = $false
        $G.Client = New-Object Net.Http.HttpClient
        $G.Client.Timeout = [TimeSpan]::FromSeconds(310)
        $G.Client.MaxResponseContentBufferSize = 100000000
        [void]$G.Client.DefaultRequestHeaders.TryAddWithoutValidation('User-Agent', $Name)
    }
    $all = @($Addresses)
    for ($i = 0; $i -lt $all.Count; $i += $AtOnce) {
        $stop = New-Object Threading.CancellationTokenSource ([int]($Seconds * 1000))
        $tasks = @(foreach ($a in $all[$i..([Math]::Min($i + $AtOnce, $all.Count) - 1)]) {
            $q = New-Object Net.Http.HttpRequestMessage ([Net.Http.HttpMethod]$Method), "$Web$a"
            if ($Body -or $Git) { [void]$q.Headers.TryAddWithoutValidation('Git-Protocol', 'version=2') }
            if ($Body) {
                $q.Method = [Net.Http.HttpMethod]::Post
                $q.Content = New-Object Net.Http.ByteArrayContent (, $Body)
                [void]$q.Content.Headers.TryAddWithoutValidation('Content-Type', 'application/x-git-upload-pack-request')
            }
            $G.Client.SendAsync($q, $(if ($Method -eq 'HEAD') { [Net.Http.HttpCompletionOption]::ResponseHeadersRead } else { [Net.Http.HttpCompletionOption]::ResponseContentRead }), $stop.Token)
        })
        foreach ($t in $tasks) { while (-not $t.IsCompleted) { [void]$t.AsyncWaitHandle.WaitOne(200) } }   # in small steps: a Ctrl+C is heard only between them
        foreach ($t in $tasks) {
            if ($t.Status -ne 'RanToCompletion') { @{ Code = 0; Bytes = [byte[]]@(); Headers = @{} }; continue }
            $h = @{}
            foreach ($e in @($t.Result.Headers) + @($t.Result.Content.Headers)) { $h[$e.Key] = @($e.Value)[0] }
            @{ Code = [int]$t.Result.StatusCode; Bytes = $(if ($Method -ne 'HEAD') { , $t.Result.Content.ReadAsByteArrayAsync().Result }); Headers = $h; Path = $t.Result.RequestMessage.RequestUri.AbsolutePath }
            $t.Result.Dispose()
        }
        $stop.Dispose()
    }
}
function Get-Limit($Answer) {   # until when it refuses, 0 if it does not say; nothing if it does not refuse. By this machine's clock: a person looks at that one, right or wrong
    if ($Answer.Code -notin 403, 429) { return }
    $until = [long]"0$($Answer.Headers['x-ratelimit-reset'])"; $answered = Get-Seconds $Answer.Headers['Date']
    if ($until -and $answered) { $until - $answered + (Get-Now) } else { $until }
}
function Send-One($Address, [byte[]]$Body) {   # the answer if it is 200, else nothing; $G.Code tells
    $r = Send-Many $Address -Seconds 120 -Body $Body
    $G.Code = $r.Code; $G.Limit = Get-Limit $r
    if ($r.Code -eq 200) { $r }
}
function Get-Json($Answer) {
    $j = New-Object Web.Script.Serialization.JavaScriptSerializer
    $j.MaxJsonLength = [int]::MaxValue
    $j.DeserializeObject($Utf8.GetString($Answer.Bytes))
}
function Get-Site($Of) { switch ($Of) { 'github.com' { 'GitHub' } 'gitlab.com' { 'GitLab' } 'codeberg.org' { 'Codeberg' } default { $Of } } }
function Get-Label($Of = $X) { "$(Get-Site $Of.host): $($Of.repo)" }   # GitHub: exa-labs/agent-skills
function Get-WhyNot {   # why did the host not answer?
    if ($null -eq $G.Limit) { "$(Get-Site $X.host) did not answer, or there is no network" }
    elseif (-not $G.Limit) { "$(Get-Site $X.host) asks to wait: too many requests from this internet address; try again in an hour" }
    else { "$(Get-Site $X.host) asks to wait until $(Get-Text $G.Limit 'HH:mm'): too many requests from this internet address" }
}
function Get-Api {   # by the repository's number where the host can: a renamed one goes on, a stranger's under the old name does not
    switch ($X.host) {
        'github.com' { if ($X.id) { "api.github.com/repositories/$($X.id)" } else { "api.github.com/repos/$($X.repo)" } }
        'gitlab.com' { if ($X.id) { "gitlab.com/api/v4/projects/$($X.id)" } else { "gitlab.com/api/v4/projects/$($X.repo -replace '/', '%2F')" } }
        default { "codeberg.org/api/v1/repos/$($X.repo)" }
    }
}
function Get-Raw($Commit, $File) {   # the address of one file
    $f = ConvertTo-Address $File
    switch ($X.host) {
        'github.com' { "raw.githubusercontent.com/$($X.repo)/$Commit/$f" }
        'gitlab.com' { "gitlab.com/$($X.repo)/-/raw/$Commit/$f" }
        default { "codeberg.org/$($X.repo)/raw/commit/$Commit/$f" }
    }
}
function Test-NoRepository($Repository) {   # is it so? After too many questions GitHub says 401 to all of them, but not to this one
    $r = Send-Many "$Repository.git/info/refs?service=git-upload-pack" -Seconds 60 -Git
    $r.Code -in 401, 404, 451 -or ($r.Code -eq 403 -and $Latin.GetString($r.Bytes) -match 'disabled')   # any other 403 is a refusal
}
function Get-Refs {   # sets Commit, the latest one, Branch, the main one, and HostNow; not limited
    $r = Send-Many "$($X.host)/$($X.repo).git/git-upload-pack" -Seconds 120 -Body ([Text.Encoding]::ASCII.GetBytes("0014command=ls-refs`n00010009peel`n000csymrefs`n0014ref-prefix HEAD`n0000"))
    if ($r.Code -in 401, 404 -and -not (Test-NoRepository "$($X.host)/$($X.repo)")) { $r.Code = 429 }
    $G.Code = $r.Code; $G.Limit = Get-Limit $r
    if ($r.Headers['Date']) { $X.HostNow = [DateTimeOffset]::Parse($r.Headers['Date'], [Globalization.CultureInfo]::InvariantCulture).ToUnixTimeSeconds() }
    if ($r.Code -ne 200 -or $Latin.GetString($r.Bytes) -cnotmatch '(?m)^....([0-9a-f]{40}) HEAD(?: symref-target:refs/heads/(\S+))?' -or -not $r.Headers['Date']) { return $false }
    $X.Commit = $Matches[1]; $X.Branch = $Matches[2]
    $true
}
function Get-About([switch]$Known) {   # sets id, repo, its present name, Created, and on GitHub Forked; -Known: what was asked before will do
    $key = "$($X.host)/$($X.repo)"
    if (-not $Known -or -not $G.Repos[$key]) {
        $r = Send-One (Get-Api)
        if (-not $r) { return $false }
        $j = Get-Json $r
        $G.Repos[$key] = "$($j['id'])", $(if ($X.host -eq 'gitlab.com') { $j['path_with_namespace'] } else { $j['full_name'] }), "$($j['created_at'])", ($X.host -eq 'github.com' -and $j['fork'])
    }
    $now, $repo, $born, $forked = $G.Repos[$key]
    # Codeberg cannot be asked by number: another repository may stand under the name by now.
    if ($X.id -and $X.id -ne $now) { $G.Code = 404; return $false }
    $X.id = $now; $X.repo = $repo; $X.Created = $born; $X.Forked = $forked
    $true
}
function Test-Renamed { $was = $X.repo; (Get-About) -and $X.repo -cne $was }

# The files of a folder with git's hash of each: Mode, Hash, File. $null: no answer; an empty list: there is no such folder.
# $G.Cut: GitHub had too many files to name them all, and these are a part; the answer is $null then.
function Get-List($Commit, $Folder) {
    $G.Cut = $null
    $key = "$($X.host)/$($X.repo)@$Commit"
    if ($G.Trees.ContainsKey($key)) {
        $all = $G.Trees[$key]
        if ($Folder) { $all = @($all | Where-Object { $_.File.StartsWith("$Folder/", 'Ordinal') } | ForEach-Object { @{ Mode = $_.Mode; Hash = $_.Hash; File = $_.File.Substring($Folder.Length + 1) } }) }
        return , @($all)
    }
    $f = ConvertTo-Address $Folder; $rows = New-Object Collections.ArrayList
    $of = if ($Folder) { ":$f" } else { '' }
    for ($page = 1; $page -lt 40; $page++) {
        $url, $hash, $per = switch ($X.host) {
            'github.com' { "git/trees/$Commit$($of)?recursive=1", 'sha', 0 }
            'gitlab.com' { "repository/tree?path=$f&ref=$Commit&recursive=true&per_page=100&page=$page", 'id', 100 }
            default { "git/trees/$Commit$($of)?recursive=true&per_page=1000&page=$page", 'sha', 1000 }
        }
        $r = Send-One "$(Get-Api)/$url"
        if (-not $r) { if ($G.Code -in 404, 422) { return , @() } else { return $null } }
        $j = Get-Json $r
        $part = @(if ($X.host -eq 'gitlab.com') { $j } else { $j['tree'] })
        foreach ($e in $part) {
            if ($e['type'] -eq 'tree') { continue }
            $file = $e['path']; if ($Folder -and $X.host -eq 'gitlab.com') { $file = $file.Substring($Folder.Length + 1) }
            [void]$rows.Add(@{ Mode = $e['mode']; Hash = $e[$hash]; File = $file })
        }
        if (-not $per) { if ($j['truncated']) { $G.Cut = @($rows); return $null }; break }
        if ($part.Count -lt $per) { break }
    }
    if ($page -ge 40) { return $null }
    $names = [string[]]@($rows | ForEach-Object { $_.File }); $rows = @($rows)
    [Array]::Sort($names, $rows, [StringComparer]::Ordinal)
    if (-not $Folder -and $rows.Count) { $G.Trees[$key] = $rows }
    , $rows
}
# What the main branch has now, as one moment: the author may push between two requests. Sets Commit and HostNow.
function Get-Whole($Commit) { $list = Get-List $Commit ''; if ($null -eq $list) { $list = $G.Cut }; , $list }   # of a list that was cut short the part that came
function Get-Moment($Folder) {   # answers as Get-List does
    $G.Cut = $null   # it may be left from another repository
    $key = "$($X.host)/$($X.repo)@HEAD"
    foreach ($i in 1..3) {
        if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { return , @() } else { return $null } }
        $at = $X.Commit
        if ($G.Trees.ContainsKey($key) -and $G.TreeAt[$key] -eq $at) { return , (Get-List 'HEAD' $Folder) }
        $G.Trees.Remove($key)
        # For many skills at once the whole repository is asked for: one request serves all that it has.
        if ($G.Patient -and $Folder -and $X.host -eq 'github.com' -and -not $G.Big[$key] -and $null -eq (Get-List 'HEAD' '')) { $G.Big[$key] = 1 }
        $list = Get-List 'HEAD' $Folder
        if ($null -eq $list -or -not (Get-Refs)) { return $null }
        if ($X.Commit -eq $at) { $G.TreeAt[$key] = $at; return , $list }
    }
    $G.Trees.Remove($key)
    $null
}
function Get-Version($List) { Get-Sha $Utf8.GetBytes((@($List | ForEach-Object { "$($_.Mode) $($_.Hash) $($_.File)`n" }) -join '')) }

# ---- Where a copy comes from: the history of its SKILL.md ----
function Get-Seconds($Date) {   # of 2026-12-27T10:00:00Z, or of the date in an answer's headers; 0: it is none
    $d = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse("$Date", [Globalization.CultureInfo]::InvariantCulture, 'AssumeUniversal', [ref]$d)) { $d.ToUnixTimeSeconds() } else { 0L }
}
function Read-Feed($Answer) {   # the commits of an Atom feed
    foreach ($m in [regex]::Matches($Latin.GetString($Answer.Bytes), 'Commit/([0-9a-f]{40})[\s\S]*?<updated>([^<]*)')) { @{ Commit = $m.Groups[1].Value; At = Get-Seconds $m.Groups[2].Value } }
}
function Get-FileIn($Folder) { if ($Folder) { "$Folder/SKILL.md" } else { 'SKILL.md' } }
function Get-History($Commit, $File, [switch]$More) {   # the commits that changed it, Commit and At, the newest first; sets $G.Rest, where to go on. $null: no answer
    $f = ConvertTo-Address $File; $G.Rest = ''
    if ($X.host -eq 'github.com' -and -not $More) {   # not counted, 20 changes
        $r = Send-One "github.com/$($X.repo)/commits/$Commit/$f.atom"
        if ($r) {
            $found = @(Read-Feed $r)
            if ($found.Count -ge 20) { $G.Rest = $found[-1].Commit }
            return , $found
        }
    }
    $all = @()
    foreach ($page in 1..10) {
        $url, $hash, $per = switch ($X.host) {
            'github.com' { "commits?sha=$Commit&path=$f&per_page=100&page=$page", 'sha', 100 }
            'gitlab.com' { "repository/commits?ref_name=$Commit&path=$f&per_page=100&page=$page", 'id', 100 }
            default { "commits?sha=$Commit&path=$f&limit=50&page=$page&stat=false&files=false&verification=false", 'sha', 50 }
        }
        $r = Send-One "$(Get-Api)/$url"
        if (-not $r) { return $null }
        $part = @(Get-Json $r | ForEach-Object { @{ Commit = $_[$hash]; At = Get-Seconds $(if ($X.host -eq 'gitlab.com') { $_['committed_date'] } else { $_['commit']['committer']['date'] }) } }); $all += $part
        if ($part.Count -lt $per) { break }
    }
    , $all
}
function Get-Before([switch]$Free) {   # the latest commit that is as old as the wait, by the host's own log; '' if it does not tell, or if with -Free it would cost a counted request; $null: no answer
    $n = if ("$($X.days)") { $X.days } elseif ("$($G.Days)") { $G.Days } else { $Wait }
    $key = "$($X.host)/$($X.repo)@$n"
    if (-not $G.Before.ContainsKey($key)) {
        $old = Get-Logged $n
        # A branch younger than that answers with its oldest state, like one that nobody has touched since. GitLab's log is a real list.
        if ($old -and $X.host -ne 'gitlab.com') {
            $first = Get-Logged 9999
            if ($null -eq $first) { return $null }
            if ($first -eq $old) { if ($Free) { return '' }; $is = Test-BranchOld $n; if ($null -eq $is) { return $null }; if (-not $is) { $old = '' } }
        }
        if ($null -eq $old) { return $null }
        $G.Before[$key] = $old
    }
    $G.Before[$key]
}
function Get-Logged($Days) {   # the commit of so many days ago
    $at = "HEAD%40%7B$Days.days.ago%7D"
    if ($X.host -eq 'gitlab.com') {
        if (-not $X.HostNow -and -not (Get-Refs)) { return $null }
        return Get-Pushed ($X.HostNow - [int]$Days * $Day)
    }
    $r = Send-One $(if ($X.host -eq 'github.com') { "github.com/$($X.repo)/commits/$at.atom" } else { "$(Get-Api)/commits?sha=$at&limit=1&stat=false&files=false&verification=false" })
    if (-not $r) { if ($G.Code -in 404, 422) { return '' } else { return $null } }
    if ($X.host -eq 'github.com') { [regex]::Match($Latin.GetString($r.Bytes), 'Commit/([0-9a-f]{40})').Groups[1].Value } else { "$(@(Get-Json $r)[0]['sha'])" }
}
function Get-Pushed($At) {   # what GitLab's main branch had at that time, in seconds, by its list of pushes; '' if they do not tell, $null: no answer; $G.GaveUp: the list goes on
    $G.GaveUp = $false
    if (-not $G.Main[$X.repo]) { if (-not (Get-Refs)) { return $null }; $G.Main[$X.repo] = $X.Branch }
    foreach ($page in 1..3) {
        $url = "events?action=pushed&per_page=100&before=$([DateTimeOffset]::FromUnixTimeSeconds($At + $Day).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture))&page=$page"; $key = "$($X.repo)/$url"
        if (-not $G.Pushes.ContainsKey($key)) {
            $r = Send-One "$(Get-Api)/$url"
            if (-not $r) { if ($G.Code -eq 404) { return '' } else { return $null } }
            $G.Pushes[$key] = @(Get-Json $r | ForEach-Object { @{ At = Get-Seconds $_['created_at']; Commit = $_['push_data']['commit_to']; Ref = $_['push_data']['ref'] } })
        }
        foreach ($p in $G.Pushes[$key]) { if ($p.At -le $At -and $p.Commit -and $p.Ref -ceq $G.Main[$X.repo]) { return $p.Commit } }
        if (@($G.Pushes[$key]).Count -lt 100) { return '' }
    }
    $G.GaveUp = $true; ''
}
function Get-BranchBorn {   # when the main branch was made, in seconds; 0 if the host does not tell, $null: no answer
    if ($X.host -ne 'github.com') { return 0L }
    if (-not $X.Branch -and -not (Get-Refs)) { return $null }
    $k = "$($X.host)/$($X.repo)"; if ($G.BranchBorn.ContainsKey($k)) { return $G.BranchBorn[$k] }   # the choice asks, and turning on does too
    $r = Send-One "$(Get-Api)/activity?ref=refs/heads/$(ConvertTo-Address $X.Branch)&activity_type=branch_creation"
    if (-not $r) { if ($G.Code -in 404, 422) { return 0L } else { return $null } }
    $G.BranchBorn[$k] = [long](@(Get-Json $r | ForEach-Object { Get-Seconds $_['timestamp'] }) + 0L | Measure-Object -Maximum).Maximum
    $G.BranchBorn[$k]
}
function Test-BranchOld($Days) {   # was the main branch made before the last days? $false: no, or the host does not tell; $null: no answer
    $since = Get-BranchBorn
    if ($null -eq $since) { return $null }
    $since -and $since -lt $X.HostNow - [int]$Days * $Day
}
function Test-Older($Date, $Days) { $born = Get-Seconds $Date; $born -and $born -lt $X.HostNow - [int]$Days * $Day }
function Get-BySize($Changes, $Asked, $Folder, $Of, $Like) {   # the same for a file that lies in the folder, Like: only a version of its size can be it, as it lies there or without its CRs. GitHub tells the size without the file; of a large one the list of that commit has the hash
    $sizes = @(Get-Sizes $Like); $rows = @(); $need = @(); $i = 0
    foreach ($a in @(if ($Asked) { Send-Many $Asked -Method HEAD })) {
        if ($a.Code -notin 200, 404) { return $null }
        $r = @{ Hash = '-'; Commit = $Changes[$i].Commit; At = $Changes[$i].At; Folder = $Folder; Page = @($Asked)[$i] }; $rows += $r; $i++
        if ($a.Code -eq 200 -and [long]"0$($a.Headers['Content-Length'])" -in $sizes) { $need += $r }
    }
    if ($need -and $sizes[0] -ge 1000000) {
        foreach ($r in $need) { $then = Get-List $r.Commit $Folder; if ($null -eq $then) { return $null }; $r.Hash = "$(@($then | Where-Object { $_.File -ceq $Of } | ForEach-Object { $_.Hash })[0])" }
    } elseif ($need) {
        $answers = @(Send-Many @($need | ForEach-Object { $_.Page }))
        for ($i = 0; $i -lt $need.Count; $i++) { if ($answers[$i].Code -ne 200) { return $null }; $need[$i].Hash = Get-Blob $answers[$i].Bytes }
    }
    , $rows
}
function Get-Sizes($File) {   # in bytes, as it lies there and without its CRs
    $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete')
    try { $b = New-Object byte[] 1048576; $crs = 0; while (($n = $f.Read($b, 0, $b.Length)) -gt 0) { $crs += $Latin.GetString($b, 0, $n).Split([char]13).Length - 1 }; $f.Length; $f.Length - $crs } finally { $f.Dispose() }
}
function Get-Versions($Changes, $Folder, $Of = 'SKILL.md', $Like) {   # Hash, Commit, At, Folder of SKILL.md, or of another file, at each commit, "-" where there was none. $null: no answer
    $file = if ($Folder) { "$Folder/$Of" } else { $Of }; $rows = @(); $i = 0
    $asked = @(foreach ($c in $Changes) {
        if ($X.host -eq 'gitlab.com') { "$(Get-Api)/repository/files/$((ConvertTo-Address $file) -replace '/', '%2F')?ref=$($c.Commit)" } else { Get-Raw $c.Commit $file }
    })
    if ($Like -and $X.host -eq 'github.com') { return Get-BySize $Changes $asked $Folder $Of $Like }
    $answers = @(if ($asked) { switch ($X.host) { 'github.com' { Send-Many $asked } 'gitlab.com' { Send-Many $asked -Method HEAD } default { Send-Many $asked 4 -Method HEAD } } })   # these two tell the hash without the file
    foreach ($a in $answers) {
        if ($a.Code -notin 200, 404) { return $null }
        $hash = if ($a.Code -ne 200) { '-' } else { switch ($X.host) { 'github.com' { Get-Blob $a.Bytes } 'gitlab.com' { $a.Headers['X-Gitlab-Blob-Id'] } default { "$($a.Headers['ETag'])".Trim('"') } } }
        $rows += @{ Hash = $hash; Commit = $Changes[$i].Commit; At = $Changes[$i].At; Folder = $Folder }; $i++
    }
    , $rows
}
# What is known of the history of a SKILL.md is in $G.Past: All, its versions, the newest first, and what is still to be read: Next,
# then First, the first change, before which the folder may have been elsewhere.
function Get-PastKey { "$($X.host)/$($X.repo)/$($X.path)" }
function Read-Further($Past, $Hashes) {   # reads one part more. $false: there is no more, $null: no answer
    if ($Past.Next) {
        $n = $Past.Next
        $changes = Get-History $n.From (Get-FileIn $n.Folder) -More:([bool]$n.More); $rest = $G.Rest
        if ($null -eq $changes) { return $null }
        $rows = Get-Versions $changes $n.Folder
        if ($null -eq $rows) { return $null }
        $Past.All += $rows; if ($rows) { $Past.First = $rows[-1] }
        $Past.Next = if ($rest) { @{ From = $rest; Folder = $n.Folder; More = $true } }
        return $true
    }
    if (-not $Past.First) { return $false }
    $n = $Past.First   # where was it before its first change here?
    $then = Get-Whole "$($n.Commit)%5E"
    if ($null -eq $then) { return $null }
    $in = Find-Folder $then (@($Hashes) + $n.Hash) -Not $n.Folder
    $Past.First = $null
    if ($null -eq $in) { if ($G.Cut) { $Past.Cut = $true }; return $false }   # perhaps it was there, and was not named
    $Past.Next = @{ From = "$($n.Commit)%5E"; Folder = $in }
    $true
}
function Add-Past {   # $false: no answer
    $old = Get-Before
    if ($null -eq $old) { return $false }
    # A version younger than the wait is not downloaded here either.
    $next = if ($old) { @{ From = $old; Folder = $X.path } } elseif ($X.host -ne 'github.com') { @{ From = 'HEAD'; Folder = $X.path } }
    $G.Past[(Get-PastKey)] = @{ All = @(); Next = $next; First = $null; Young = $false }
    $true
}
# Is one of these hashes a version that SKILL.md ever had in the source? Follows the folder where it moved. Returns
# Commit and Folder, or $false, or $null: no answer. What was read stays for the next copy.
function Find-Proof($Hashes) {
    $key = Get-PastKey
    if (-not $G.Past.ContainsKey($key) -and -not (Add-Past)) { return $null }
    $past = $G.Past[$key]
    while ($true) {
        $hit = @($past.All | Where-Object { $_.Hash -in $Hashes })
        if ($hit) { return $hit[0] }
        $more = Read-Further $past $Hashes
        if ($null -eq $more) { return $null } elseif (-not $more) { break }
    }
    # What came out within the days of the wait: ask for the hashes alone. Each costs one of the 60 requests.
    if ($X.host -ne 'github.com' -or $past.Young) { return $false }
    $changes = Get-History 'HEAD' (Get-FileIn $X.path)
    if ($null -eq $changes) { return $null }
    $known = @($past.All | ForEach-Object { $_.Commit }); $young = @()
    foreach ($c in @($changes | Where-Object { $_.Commit -notin $known } | Select-Object -First 5)) {
        $then = Get-List $c.Commit $X.path
        if ($null -eq $then) { return $null }
        $young += @($then | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { @{ Hash = $_.Hash; Commit = $c.Commit; At = $c.At; Folder = $X.path; Young = $true } })
    }
    $past.All = @($young) + @($past.All); $past.Young = $true
    $hit = @($past.All | Where-Object { $_.Hash -in $Hashes })
    if ($hit) { $hit[0] } else { $false }
}
# The folder of the skill in the list of a whole repository: the one written down, the same SKILL.md, a folder of its
# name, the whole repository if it is one skill. $null: none of these.
function Find-Folder($List, $Hashes, $Not, $First) {
    $rows = @(foreach ($e in $List) {
        if ($e.File -cnotmatch '^(?:(.*)/)?SKILL\.md$') { continue }
        $d = "$($Matches[1])"; if ($Not -and $d -ceq $Not) { continue }
        $rank = if ($First -and $d -ceq $First) { 0 } elseif ($e.Hash -in $Hashes) { 1 } elseif (($d -split '/')[-1] -eq $X.Skill) { 2 } else { 3 }
        [pscustomobject]@{ Rank = $rank; Length = $d.Length; Folder = $d }
    })
    $best = $rows | Sort-Object Rank, Length | Select-Object -First 1
    if ($best -and ($best.Rank -lt 3 -or ($best.Folder -eq '' -and $rows.Count -eq 1 -and -not $Not))) { $best.Folder }
}
function Find-Skill($Hashes, $First) {   # sets path to where the skill is now; $false: it is not there, $G.TooMany: or was not found among too many files; $null: no answer
    $all = Get-Moment ''; $G.TooMany = $false
    if ($null -eq $all -and $G.Cut) {
        $in = Find-Folder $G.Cut $Hashes -First $First
        if ($null -eq $in -and $First) { $then = Get-List 'HEAD' $First; if ($null -eq $then) { return $null }; if (@($then | Where-Object { $_.File -ceq 'SKILL.md' })) { $in = $First } }
        if ($null -ne $in) { $X.path = $in; return $true }
        $G.TooMany = $true; return $false
    }
    if ($null -eq $all) { return $null }
    if (-not $all.Count) { $G.Missing = $true; return $false }
    $in = Find-Folder $all $Hashes -First $First
    if ($null -ne $in) { $X.path = $in; return $true }
    # The folder may have another name than the skill: look inside, but not into what is younger than the wait.
    $in = Find-ByName $all
    if ($null -eq $in) { return $null }
    if (-not $in.Count) { return $false }
    $X.path = $in[0]; $true
}
function Find-ByName($List, [switch]$Free) {   # the folders whose SKILL.md had the skill's name inside before the days of the wait. $null: no answer
    $old = Get-Before -Free:$Free
    if ($null -eq $old) { return $null } elseif (-not $old) { return , @() }
    $files = @($List | Where-Object { $_.File -cmatch '(^|/)SKILL\.md$' } | ForEach-Object { $_.File })
    $answers = @(Send-Many @($files | ForEach-Object { Get-Raw $old $_ }))
    if (@($answers | Where-Object { $_.Code -notin 200, 404 })) { $G.Limit = $null; return $null }
    , @(for ($i = 0; $i -lt $files.Count; $i++) {
        if ($answers[$i].Code -eq 200 -and (Get-InnerName $answers[$i].Bytes) -eq $X.Skill) { $files[$i] -replace '/?SKILL\.md$' }
    })
}
function Get-InnerName([byte[]]$Bytes) {
    $head = @($Utf8.GetString($Bytes) -split '\r?\n' | Select-Object -First 30) -join "`n"
    if ($head -match '(?m)^name: *["'']*([^"'' \n]*)') { $Matches[1] }
}

function Read-Address($Address) {   # sets host, repo and Ref, "branch/folder"; says what is wrong with it
    $a = ($Address -replace '[?#].*$' -replace '^\w+://' -replace '^[^/@]*@' -replace '^www\.').TrimEnd('/')
    $X.host, $a = $a -split '/', 2; $a = "$a"; $X.host = $X.host.ToLowerInvariant(); $X.Ref = ''; $X.id = ''; $X.Created = ''
    $cut = switch ($X.host) {
        'github.com' { '/(?:tree|blob)/' } 'gitlab.com' { '/-/(?:tree|blob)/' } 'codeberg.org' { '/src/branch/' }
        default { throw "the address must be a page on github.com, gitlab.com or codeberg.org: $Address. Nothing was changed." }
    }
    $a, $ref = $a -split $cut, 2
    if ($ref) { $X.Ref = [Uri]::UnescapeDataString($ref) }
    $X.repo = $a -replace '\.git$'
    $parts = @($X.repo -split '/')
    if ($X.repo -notmatch '^[A-Za-z0-9._/-]+$' -or $parts -contains '' -or $parts -contains '..' -or $parts -contains '-' -or $parts.Count -lt 2 -or ($parts.Count -gt 2 -and $X.host -ne 'gitlab.com')) {
        throw "this is not the page of a repository or of a folder in it: $Address. Nothing was changed."
    }
    if ($X.Ref -match '[\x00-\x1f\x7f\\]|(^|/)\.\.(/|$)') { throw "this address cannot be read: $Address. Nothing was changed." }
}
# What the program that installed the skill wrote down: sets host, repo and path. $false: nothing, or it is from a place
# that is not one of the three hosts, Elsewhere.
function Get-Recorded($Folder) {
    $X.path = ''; $X.FromGh = $false; $X.Elsewhere = ''
    $e = Get-Record $Folder 'github-repo'
    if ($e) { $X.path = "$(Get-Record $Folder 'github-path')"; $X.FromGh = $true }
    elseif (Test-Path -LiteralPath "$Folder\.git") {
        $e = "$((Invoke-Git $Folder 'config remote.origin.url').Out)".Trim()
    } else {
        try {
            Add-Type -AssemblyName System.Web.Extensions
            $j = (Get-Json @{ Bytes = [IO.File]::ReadAllBytes("$UserHome\.agents\.skill-lock.json") })['skills'][$X.Skill]
            $e = $j['sourceUrl']; $X.path = $j['skillPath'] -replace '/?SKILL\.md$'
        } catch { }
    }
    if (-not $e) { return $false }
    $e = $e -replace '^(\w+://)[^/@]*@', '$1'   # there may be a password in it, and it is shown
    try { Read-Address (Get-AsPage $e); $true } catch { $X.Elsewhere = $e; $false }
}
function Get-AsPage($Remote) { $Remote -replace '^git@([^:]*):', 'https://$1/' -replace '^ssh://', 'https://' }   # the address of a git remote as that of a page
function Get-Record($Folder, $Key) {
    try { $head = ([IO.File]::ReadAllText("$Folder\SKILL.md") -split '(?m)^---\s*$', 3)[1] } catch { return }
    if ($head -match "(?m)^ *${Key}: *(.*?)\s*$") { $Matches[1].Trim("'", '"') }
}

# ---- The search ----
$Usual = 'skills/N N . .claude/skills/N .agents/skills/N .agent/skills/N .openclaw/skills/N skills/engineering/N skills/.curated/N plugins/N/skills/N' -split ' '   # where skills mostly are

# Asks everyone at once who may have the skill, keeps those that ever had this very file, and proves them by their
# history. Leaves in $G: Proved, Similar (had it, not proved) and Lost (had it, but have no such skill now), Silent, if a search
# gave no answer, and Muted, the candidates that gave none: no answer is not a no.
function Search-Source($File) {   # $false: GitHub's limit of requests stopped it
    $G.Wanted = @(Get-Hashes $File); $G.Proved = @(); $G.Similar = @(); $G.Lost = @(); $G.Unseen = @(); $G.Muted = @(); $G.Silent = $null
    $all = @(Get-Candidates $File)
    foreach ($later in $false, $true) {
        if (-not (Add-Proved @($all | Where-Object { $_.Later -eq $later }) -Few:$later)) { return $false }
        if ($G.Proved) { break }
    }
    $true
}
# No answer is not a no. Whoever has the file, by the quick question, leaves the search only as proved, similar, lost, unseen
# (too many files to look through) or muted.
function Set-Silent($On, $Limit = $G.Limit) {   # a search: whoever it knows is not known here, so nobody can be chosen
    if (-not $G.Silent) { $G.Silent = @{ host = $On; Limit = $Limit } }
}
function Add-Muted($C, $Limit) { $G.Muted += @{ C = $C; Limit = $Limit }; $G.Limit = $null }   # this candidate alone. Whether it matters is for the choice to say (Test-InTheWay)
function Test-InTheWay($Minutes, [switch]$All) {   # may one of those that gave no answer be the author? With Minutes not if it is too young to be chosen, answer or not, nor if its host made it after the chosen one had both the version and the folder, so many minutes ago; an hour is left, because the log counts back from the moment it is asked, which is later than Now. A fork's parent is not known, and a link counts for itself. Sets host and Limit
    foreach ($m in $G.Muted) {
        $c = $m.C; if (-not $All -and -not $c.Link -and -not $c.Fork -and $c.Born -and ($null -eq $Minutes -or $c.Born -ge $G.Now - $Month -or ($G.Now - $c.Born) / 60 -lt $Minutes - 60)) { continue }
        $X.host = $c.host; $G.Limit = $m.Limit; return $true
    }
    $false
}
# Born: the birthday in seconds, 0 if not known; Link: SKILL.md itself links to it; Later: it is asked only when nobody of the first is proved;
# Stays: a fork that has been asked for its parent and is still there; Orphan: its parent had the version and has removed it.
function New-Candidate($On, $Repo) { [pscustomobject]@{ Later = $true; Installs = 0L; Stars = 0L; Born = 0L; Fork = $false; Stays = $false; Orphan = $false; Link = $false; Hand = $false; host = $On; repo = "$Repo"; path = '' } }
function Set-Details($C, $J) { $C.Stars = [long]$J[$(if ($C.host -eq 'gitlab.com') { 'star_count' } else { 'stargazers_count' })]; $C.Born = Get-Seconds $J['created_at']; $C.Fork = [bool]$J['fork'] }
function Get-Candidates($File) {   # whoever may have it: three searches by name, the links in the file, the repositories at hand
    $n = $X.Skill; $G.Now = 0L; $all = @{}
    function Add($On, $Repo) {
        if ($Repo -cnotmatch '^[A-Za-z0-9._-]+/[A-Za-z0-9._/-]*[A-Za-z0-9._-]$') { return }
        $k = "$On/$Repo".ToLowerInvariant(); if (-not $all[$k]) { $all[$k] = New-Candidate $On $Repo }
        $all[$k]
    }
    $a = $G.Asked[$n].Answers
    foreach ($try in 1, 2) {
        if ($G.LooksAgain) { break }
        $a = @(Send-Many "skills.sh/api/search?q=$n&limit=100", "api.github.com/search/repositories?q=$n+in:name&per_page=30", "gitlab.com/api/v4/projects?search=$n&per_page=30&order_by=star_count" -Seconds 20)
        # GitHub takes ten searches a minute: a place that refused may know the skill. GitLab is left out if it does not answer: it
        # refuses whole networks for hours, and few skills are there.
        if ($try -eq 2 -or -not $G.Patient -or -not @($a[0, 1] | Where-Object { $_.Code -in 403, 429 })) { break }
        Start-Sleep -Seconds 61
    }
    $G.Asked[$n] = @{ Answers = $a; Hand = @(Get-AtHand) }
    $j = @($a | ForEach-Object { if ($_.Code -eq 200) { try { , (Get-Json $_) } catch { , $null } } else { , $null } })
    foreach ($m in [regex]::Matches($Latin.GetString([IO.File]::ReadAllBytes($File)), 'https?://(?:www\.)?(github\.com|gitlab\.com|codeberg\.org)/([A-Za-z0-9._/-]+)')) {
        $p = @($m.Groups[2].Value -replace '/-/.*$' -split '/' | Where-Object { $_ }); if ($p.Count -lt 2) { continue }
        $c = Add $m.Groups[1].Value ((@(if ($m.Groups[1].Value -eq 'gitlab.com') { $p } else { $p[0..1] }) -join '/') -replace '\.+$' -replace '\.git$')
        if ($c) { $c.Link = $true; $c.Later = $false }
        if ($all.Count -ge 20) { break }
    }
    # A repository read for another skill may have this very file: no search names it, but it is at hand.
    foreach ($k in $G.Asked[$n].Hand) { $h, $r = ($k -replace '@HEAD$') -split '/', 2; $c = Add $h $r; if ($c) { $c.Later = $false; $c.Hand = $true } }
    foreach ($i in 0, 1) {
        if ($j[$i] -is [Collections.IDictionary] -and $j[$i].ContainsKey(('skills', 'items')[$i])) { continue }
        $j[$i] = $null; Set-Silent ('skills.sh', 'github.com')[$i] $(if ($a[$i].Code -in 403, 429) { (0L, ((Get-Now) + 60))[$i] })
    }
    if ($j[0]) {
        foreach ($e in @($j[0]['skills'] | Where-Object { $_['name'] -eq $n } | Sort-Object { -[long]$_['installs'] })) { $c = Add 'github.com' $e['source']; if ($c) { $c.Installs += [long]$e['installs']; } }
    }
    $i = 0; if ($j[1]) { foreach ($e in $j[1]['items']) { $c = Add 'github.com' $e['full_name']; if ($c) { Set-Details $c $e; if ($i -lt 5) { $c.Later = $false } }; $i++ } }
    $i = 0; if ($j[2]) { foreach ($e in $j[2]) { $c = Add 'gitlab.com' $e['path_with_namespace']; if ($c) { Set-Details $c $e; if ($i -lt 5) { $c.Later = $false } }; $i++ } }
    # The stars and the birthday of those that are not known yet, up to 40 with one request, which is not one of the 60.
    $q = @($all.Values | Where-Object { $_.host -eq 'github.com' -and -not $_.Born -and $_.repo -cmatch '^[^/]+/[^/]+$' } | Sort-Object @{ e = 'Link'; Descending = $true }, @{ e = 'Installs'; Descending = $true } | Select-Object -First 40 | ForEach-Object { "repo:$($_.repo)+" }) -join ''
    foreach ($try in 1, 2) {
        if (-not $q) { break }
        $r = Send-One "api.github.com/search/repositories?q=$($q)fork:true&per_page=100"
        if ($r) { $G.Now = Get-Seconds $r.Headers['Date']; $G.NowHere = Get-Now; foreach ($e in (Get-Json $r)['items']) { $c = $all["github.com/$($e['full_name'])".ToLowerInvariant()]; if ($c) { Set-Details $c $e } }; break }
        if ($G.Code -eq 422) { break }
        if ($null -eq $G.Limit -or -not $G.Patient -or $try -eq 2) { Set-Silent 'github.com'; break }
        Start-Sleep -Seconds 61
    }
    $order = [string[]]@($all.Keys | ForEach-Object { '{0:D15} {1}' -f (999999999999999 - $all[$_].Installs), $_ }); [Array]::Sort($order, [StringComparer]::Ordinal)
    $rows = @($order | ForEach-Object { $all[$_.Substring(16)] })
    foreach ($c in Get-FirstFive @($rows | Where-Object { $_.Installs })) { $c.Later = $false }
    $rows
}
function Get-AtHand { foreach ($k in @($G.TreeAt.Keys)) { if (@($G.Trees[$k] | Where-Object { $_.Hash -in $G.Wanted -and $_.File -cmatch '(^|/)SKILL\.md$' })) { $k } } }   # the repositories read so far that have the wanted file
function Get-FirstFive($Rows) {   # the first five by installs, by stars and by age: by installs alone, five copies with bought installs would push the author out before any comparison
    $chosen = @{}
    foreach ($worth in { $args[0].Installs }, { $args[0].Stars }, { if ($args[0].Born) { 9999999999 - $args[0].Born } else { 0 } }) {
        $taken = @{}
        foreach ($n in 1..5) {
            $best = -1; $most = -1
            for ($i = 0; $i -lt $Rows.Count; $i++) { if (-not $taken[$i]) { $w = & $worth $Rows[$i]; if ($w -gt $most) { $most = $w; $best = $i } } }
            if ($best -ge 0) { $taken[$best] = $chosen[$best] = 1 }
        }
    }
    for ($i = 0; $i -lt $Rows.Count; $i++) { if ($chosen[$i]) { $Rows[$i] } }
}
function Get-Holders($Found) {   # which of them have a file that is wanted? $null: refused
    # The no is certain, the yes is not: GitHub keeps a repository's files together with those of its forks.
    $yes = @{}
    foreach ($h in $G.Wanted) {
        $a = @(Send-Many @($Found | ForEach-Object { "$($_.host)/$($_.repo).git/git-upload-pack" }) -Seconds 30 -Body ([Text.Encoding]::ASCII.GetBytes("0012command=fetch`n00010010no-progress`n0032want $h`n0009done`n0000")))
        $still = @()
        for ($i = 0; $i -lt $a.Count; $i++) {
            $one = @($Found)[$i]; $c = $a[$i].Code; $of = "$($one.host)/$($one.repo)"
            if ($c -eq 200) { if ($Latin.GetString($a[$i].Bytes, 0, [Math]::Min(64, $a[$i].Bytes.Length)) -cmatch 'PACK') { $yes[$of] = 1 } }
            elseif ($c -lt 400 -or $c -ge 500) { $still += $one }
            elseif ($c -eq 429 -or -not (Test-NoRepository $of)) {
                if ($one.host -eq 'github.com') { $X.host = 'github.com'; $G.Limit = 0L; return $null }
                # Left out, as GitLab's search is; but not one that SKILL.md links to, or that is known to have the file.
                if ($one.Link -or $one.Hand) { Add-Muted $one 0L }
            }
        }
        foreach ($c in $still) { Add-Muted $c $null }
    }
    , @($Found | Where-Object { $yes["$($_.host)/$($_.repo)"] })
}
# Reads the first part of the history of all of them at once, where the skill is in a usual folder: so nothing of it is counted, and
# it takes seconds. Whoever is left out here is asked one by one by Find-Skill and Find-Proof. Of a branch made anew it may read texts
# younger than the wait: they are hashed and thrown away.
function Read-Ahead($Maybe) {   # $false: nobody tells the time, so none of them can be looked into
    $G.Places = @{}; $n = if ("$($G.Days)") { [int]$G.Days } else { $Wait }; $at = if ($n) { "HEAD%40%7B$n.days.ago%7D" } else { 'HEAD' }
    if (-not (Set-Clock $Maybe)) {
        $last = $X.host; $limit = if ($last -ne 'github.com') { $G.Limit }
        foreach ($c in $Maybe) { Add-Muted $c $(if ($c.host -eq $last) { $limit }) }
        return $false
    }
    $ahead = @($Maybe | Where-Object { $_.host -eq 'github.com' -and $_.Born -and $_.Born -lt $G.Now - $n * $Day - 3600 })
    $folders = @($Usual | ForEach-Object { if ($_ -eq '.') { '' } else { $_ -creplace 'N', $X.Skill } })
    $a = @(Send-Many @(foreach ($c in $ahead) { foreach ($d in $folders) { "raw.githubusercontent.com/$($c.repo)/$at/$(ConvertTo-Address (Get-FileIn $d))" } })); $i = 0
    # The very file, wherever it is; else every folder of the skill's name: there may be several, each with its own text.
    $there = @(foreach ($c in $ahead) {
        $in = @(); $sure = $false
        foreach ($d in $folders) { $r = $a[$i++]; if ($r.Code -eq 200 -and -not $sure) { $sure = (Get-Blob $r.Bytes) -in $G.Wanted; if ($sure) { $in = @($d) } elseif ($d) { $in += $d } } }
        foreach ($d in $in) { @{ repo = $c.repo; path = $d } }
    })
    $a = @(Send-Many @($there | ForEach-Object { "github.com/$($_.repo)/commits/$at/$(ConvertTo-Address (Get-FileIn $_.path)).atom" }) 10); $i = 0
    foreach ($t in $there) { $t.Changes = @(if ($a[$i].Code -eq 200) { Read-Feed $a[$i] }); $i++ }
    $a = @(Send-Many @(foreach ($t in $there) { foreach ($c in $t.Changes) { "raw.githubusercontent.com/$($t.repo)/$($c.Commit)/$(ConvertTo-Address (Get-FileIn $t.path))" } })); $i = 0
    foreach ($t in $there) {
        $ok = [bool]$t.Changes
        $rows = @(foreach ($c in $t.Changes) {
            $r = $a[$i++]; if ($r.Code -notin 200, 404) { $ok = $false }
            @{ Hash = $(if ($r.Code -eq 200) { Get-Blob $r.Bytes } else { '-' }); Commit = $c.Commit; At = $c.At; Folder = $t.path }
        })
        if (-not $ok) { continue }
        $G.Places[$t.repo] += @($t.path); $key = "github.com/$($t.repo)/$($t.path)"
        if (-not $G.Past.ContainsKey($key)) { $G.Past[$key] = @{ All = $rows; Next = $(if ($rows.Count -ge 20) { @{ From = $rows[-1].Commit; Folder = $t.path; More = $true } }); First = $rows[-1]; Young = $false } }
    }
    $true
}
function Add-Proved($Found, [switch]$Few) {   # finds out which of them had the file, and proves them. $false: GitHub's limit of requests stopped it; that of another host silences the one that was asked
    $maybe = Get-Holders $Found
    if ($null -eq $maybe) { return $false }
    if (-not $maybe) { return $true }
    if ($Few) { $maybe = @(Get-FirstFive $maybe) }   # there may be dozens, and each can cost several of the 60 requests
    if (-not (Read-Ahead $maybe)) { return $true }
    foreach ($c in $maybe) {
        Use-Source $c; $G.Limit = $null
        $in = @($G.Places[$c.repo] | Where-Object { $null -ne $_ -and $c.host -eq 'github.com' -and @($G.Past["github.com/$($c.repo)/$_"].All | Where-Object { $_.Hash -in $G.Wanted }) })
        if ($in) { $c.path = $in[0]; $G.Proved += $c; continue }
        $there = Find-Skill $G.Wanted
        if ($null -eq $there) { if ($null -ne $G.Limit -and $c.host -eq 'github.com') { return $false }; Add-Muted $c $G.Limit; continue }
        if (-not $there) { if ($G.TooMany) { $G.Unseen += $c } else { $G.Lost += $c }; continue }
        $c.path = $X.path
        if ($c.Born -gt $G.Now - $Month) {   # too young to be chosen, so its history is not worth counted requests: is the file there now?
            # One that SKILL.md links to is not passed over, even if it may only have had the file: it keeps others from being chosen.
            $all = Get-Whole 'HEAD'
            if ($c.Link -or @($all | Where-Object { $_.File -ceq (Get-FileIn $c.path) -and $_.Hash -in $G.Wanted })) { $G.Proved += $c } else { $G.Similar += $c }
            continue
        }
        $proof = Find-Proof $G.Wanted
        if ($proof -eq $false) { $proof = Find-InOtherFolders $c; $X.path = $c.path }
        if ($null -eq $proof) { if ($null -ne $G.Limit -and $c.host -eq 'github.com') { return $false }; Add-Muted $c $G.Limit }
        elseif ($proof) { $G.Proved += $c } else { $G.Similar += $c }
    }
    $true
}
function Find-InOtherFolders($C) {   # does the repository keep the skill in other folders too, one of them with this text? $null: no answer
    $all = Get-Whole 'HEAD'   # not into the pipe at once: it would go there as one thing
    $others = @($all | Where-Object { $_.File -cmatch '^(.*)/SKILL\.md$' } | ForEach-Object { $_.File -creplace '/SKILL\.md$' } | Where-Object { ($_ -split '/')[-1] -eq $X.Skill -and $_ -cne $C.path } | Select-Object -First 5)
    foreach ($d in $others) {
        $X.path = $d; $key = Get-PastKey
        if (-not $G.Past.ContainsKey($key)) { if (-not (Add-Past)) { return $null }; if ($null -eq (Read-Further $G.Past[$key] $G.Wanted)) { return $null } }
        $hit = @($G.Past[$key].All | Where-Object { $_.Hash -in $G.Wanted }); if ($hit) { $C.path = $d; return $hit[0] }
    }
    $false
}
function Set-Clock($Rows) {   # sets $G.Now by the clock of a host: this machine's may be wrong. $false: none of the first three answers
    if ($G.Now) { return $true }
    foreach ($c in @(@($Rows | Where-Object { $_.host -eq 'github.com' }) + @($Rows | Where-Object { $_.host -ne 'github.com' }) | Select-Object -First 3)) {   # GitLab may refuse for hours
        Use-Source $c; if (Get-Refs) { $G.Now = $X.HostNow; $G.NowHere = Get-Now; return $true }
    }
    $false
}
function Use-Source($C) { $X.host = $C.host; $X.repo = $C.repo; $X.path = "$($C.path)"; $X.id = ''; $X.Created = ''; $X.Branch = ''; $X.HostNow = 0L }

# ---- The choice among the proved sources. Whoever was the first to show this very version of SKILL.md, if the same
# owner has the oldest folder of the skill too and has had it for 30 days, all by the host's own log. Installs, stars and the
# dates of commits decide nothing: they are bought or written at will. What SKILL.md links to does not decide either: the author
# may have another name now, and the old one be a stranger's. But if that is somebody else, nobody is chosen.
# A source goes by its number in the list, $Pool. ----
function Select-Proved {   # sets the source and $G.Reason. $false: nobody, a person has to choose, $null: no answer
    $G.Reason = ''; $forks = 0
    while ($true) {
        $G.Untold = $false; $G.ForkWon = $null; $chosen = Select-ByLog
        if ($chosen) { return $true } elseif ($null -eq $chosen -and -not $G.Untold) { return $null }
        # A fork gives way to its parent: one that would be chosen, and those that may keep the others from it.
        $fork = $G.ForkWon
        if (-not $fork -and -not $G.Hidden -and $forks -lt 5) { $fork = $G.Proved | Where-Object { $_.Fork -and -not $_.Stays -and $_.Born -lt $G.Now - $Month } | Select-Object -First 1 }
        if (-not $fork) { if (Test-InTheWay -All) { return $null }; return $false }   # then whoever gave no answer may be the author
        $forks++; if (-not (Step-Fork $fork)) { return $null }
    }
}
function Select-ByLog {
    if ($G.Silent) { $X.host = $G.Silent.host; $G.Limit = $G.Silent.Limit; return $null }
    if (Test-InTheWay) { return $null }
    $G.Hidden = [bool]@($G.Unseen | Where-Object { $_.Link -or $_.Born -lt $G.Now - $Month })   # those that may be the source
    if (-not $G.Proved -or $G.Hidden) { return $false }
    foreach ($try in 1..4) {
        $all = Get-Settled $G.Proved
        if ($null -eq $all) { return $null }
        $G.Proved = $all; if (-not $all -or $try -eq 4) { break }
        $more = Step-FirstFork
        if ($null -eq $more) { return $null } elseif (-not $more) { break }
    }
    $pool = @($G.Proved); if (-not $pool) { return $false }
    if (-not (Set-Clock $pool)) { return $null }
    $pool = @($pool | Where-Object { $_.Born -lt $G.Now - $Month })
    $G.Followed = @{}; $G.Branches = @{}; $G.Remade = @()
    for ($try = 1; $try -le 6; $try++) {
        if (-not $pool) { return $false }
        # Had they the folder 30 days ago, and is it in the first state that the log knows?
        $told = Get-Then $pool @(for ($i = 0; $i -lt $pool.Count; $i++) { @{ Of = $i; Minutes = 43200; Point = 'month' }; @{ Of = $i; Minutes = 14398560; Point = 'start' } })
        if ($null -eq $told) { if (Skip-Shy) { $pool = @($pool | Where-Object { $_ -ne $G.Shy }); $try--; continue }; return $null }
        $had = @($told | Where-Object { $_.Point -eq 'month' -and $_.State } | ForEach-Object { $_.Of }); $G.Start = @{}; $told | Where-Object { $_.Point -eq 'start' } | ForEach-Object { $G.Start[$_.Of] = $_.State }
        $a = $b = $null
        if ($had.Count -eq 1 -and $pool.Count -eq 1 -and -not $G.Remade -and -not $G.Muted) { $a = $b = @{ Of = 0; Since = 0 } }
        elseif ($had.Count) {   # not "if ($had)": a list of the one number 0 is no
            $a = Find-First $pool $had 'version'; if ($null -ne $a) { $b = Find-First $pool $had 'folder' }
            if ($null -eq $b) { if (Skip-Shy) { $pool = @($pool | Where-Object { $_ -ne $G.Shy }); $try--; continue }; return $null }
            if (-not $a -or -not $b) { return $false }
        }
        $more = Read-Moves $pool $a $b
        if ($null -eq $more) { return $null } elseif ($more) { continue }
        if (-not $a) { return $false }
        $G.ForkWon = $pool[$a.Of], $pool[$b.Of] | Where-Object { $_.Fork -and -not $_.Stays } | Select-Object -First 1
        if ($G.ForkWon -or $pool[$a.Of].Orphan -or $pool[$b.Of].Orphan) { return $false }   # of an orphan there is no parent any more to compare it with
        $young = Get-YoungBranch $pool $a.Of 2; if ($false -eq $young) { $young = Get-YoungBranch $pool $b.Of 1 }
        if ($null -eq $young) { return $null }
        if ($young) { $pool = @($pool | Where-Object { $_.Born -lt $G.Now - $Month }); continue }
        $whose = Get-Owner $pool[$a.Of]; if ($whose -ne (Get-Owner $pool[$b.Of])) { return $false }
        # Of all, the young ones too: they are not in the pool.
        $linked = @($G.Proved | Where-Object { $_.Link } | ForEach-Object { Get-Owner $_ }); if ($linked -and $whose -notin $linked) { return $false }
        # Whose main branch was made anew may be the author: of the time before it the log does not tell.
        if (@($G.Remade | Where-Object { $_.Since -gt $a.Since -and $_.Owner -ne $whose })) { return $false }
        if ($G.Muted) {
            if (Test-InTheWay) { return $null }
            $later = [Math]::Min($a.Since, $b.Since)
            $before = -not (Test-InTheWay $later) -or (Test-Before $pool $a.Of $b.Of)
            if (-not $before -or (Get-Now) - $G.NowHere -ge 1800) { if (-not (Test-InTheWay $later)) { [void](Test-InTheWay -All) }; return $null }   # the computer may have slept meanwhile
        }
        Use-Source $pool[$a.Of]; $G.Reason = 'the first to publish this version, and has had the skill the longest'; return $true
    }
    $false
}
function Skip-Shy {   # one of the pool on another host than GitHub gave no answer, $G.Shy: it goes over to those that gave none. $false: it was not so
    if (-not $G.Shy -or $G.Untold) { return $false }
    Add-Muted $G.Shy $G.Limit; $true
}
function Get-Owner($C) { "$($C.host)/$(($C.repo -split '/')[0])".ToLowerInvariant() }
function Get-Settled($Rows) {   # gives those without a birthday theirs, and each repository one row. $null: no answer
    $seen = @{}
    $rows = @(foreach ($c in $Rows) {
        if (-not $c.Born) {
            Use-Source $c
            if (-not (Get-About -Known)) { if ($G.Code -eq 404) { continue }; return $null }
            $past = $G.Past["$($c.host)/$($c.repo)/$($c.path)"]   # it may have another name now, and what was read of it stands under the old one
            $c.repo = $X.repo; $c.Born = Get-Seconds $X.Created; $c.Fork = $c.Fork -or $X.Forked; if ($past) { $G.Past[(Get-PastKey)] = $past }
        }
        # It may be there under its old name too, which SKILL.md links to: the link counts for the row that is left.
        $k = "$($c.host)/$($c.repo)".ToLowerInvariant(); if (-not $seen[$k]) { $seen[$k] = $c; $c } elseif ($c.Link) { $seen[$k].Link = $true }
    })
    , $rows
}
function Get-Claims($Pool, $Numbers, $Kind) {   # Of, Since, Until, Last: minutes ago, by the dates of commits; Last: it is so from the first change on
    foreach ($i in $Numbers) {
        $c = $Pool[$i]; $past = $G.Past["$($c.host)/$($c.repo)/$($c.path)"]
        if (-not $past) { @{ Of = $i; Since = [long][Math]::Truncate(($G.Now - $c.Born) / 60); Until = 0L; Last = $true }; continue }   # too young to be read
        $v = @($past.All); $good = @($v | ForEach-Object { $Kind -eq 'folder' -or $_.Hash -in $G.Wanted })
        for ($j = $v.Count - 1; $j -ge 0 -and -not $good[$j]; $j--) { }
        if ($j -lt 0) { continue }
        $s = $v[$j].At; $last = $j -eq $v.Count - 1; if (($last -and $past.Next) -or $s -lt $c.Born) { $s = $c.Born }   # nobody can have had it before
        if ($Kind -eq 'folder') { $j = 0 } else { while ($j -gt 0 -and $good[$j - 1]) { $j-- } }
        @{ Of = $i; Since = [long][Math]::Truncate(($G.Now - $s) / 60); Until = $(if ($j) { [long][Math]::Truncate(($G.Now - $v[$j - 1].At) / 60) + 2 } else { 0L }); Last = $last }
    }
}
function Test-Before($Pool, $A, $B) {   # had the one the version and the other the folder before any of those that gave no answer was made? Find-First tells the moment only to within a day
    $oldest = [long](@($G.Muted | ForEach-Object { [Math]::Floor(($G.Now - $_.C.Born) / 60) + 60 }) | Measure-Object -Maximum).Maximum
    $told = Get-Then $Pool @(@{ Of = $A; Minutes = $oldest; Point = 'version' }, @{ Of = $B; Minutes = $oldest; Point = 'folder' })
    $null -ne $told -and $told[0].State -eq 2 -and $told[1].State -ge 1
}
# The dates of commits say where to look, the log whether it is true: all are asked at a day after the oldest claim, then that day is
# narrowed down among those who had it. "This version or a later one" is not enough, it can be forged: so a version is asked for while
# it was the present one.
function Find-First($Pool, $Numbers, $Kind) {   # Of, a number, and Since, for how many minutes it has had it at least. $false: the log confirms nobody, or two are equal, $null: no answer
    $claims = @(Get-Claims $Pool $Numbers $Kind); $need, $sure = $(if ($Kind -eq 'folder') { 1, 44640 } else { 2, 0 })   # at the last they had it for certain
    $held = @(); $hi = $null
    # Nothing younger than the wait is read, unless the copy at hand is itself so young.
    $least = $(if ("$($G.Days)") { [int]$G.Days } else { $Wait }) * 1440; if (@($claims | Where-Object { $_.Since -lt $least })) { $least = 0 }
    $sure = [Math]::Max($sure, $least)
    $ask = { param($Of, $Points) , @(foreach ($c in $claims) { if ($c.Of -in $Of) { foreach ($p in $Points) { @{ Of = $c.Of; Minutes = [Math]::Max($p, $c.Until); Point = $p } } } }) }
    foreach ($t in @(@($claims | ForEach-Object { $_.Since }) + $sure | Sort-Object -Unique -Descending)) {
        $lo = [Math]::Max($t - 1440, $least); if ($null -ne $hi -and $lo -ge $hi) { continue }
        $told = Get-Then $Pool (& $ask $Numbers $lo); if ($null -eq $told) { return $null }
        $held = @($told | Where-Object { $_.State -ge $need } | ForEach-Object { $_.Of })
        # One that was replaced may have stood there at another time than between the dates of the two commits, as after a rewritten history.
        $between = @(foreach ($c in $claims) { if ($c.Of -notin $held -and $c.Until -gt $lo -and $c.Since -ge $lo -and ($null -eq $hi -or $c.Since -lt $hi)) { foreach ($j in 1..7) { $p = $c.Until + [long][Math]::Truncate(($c.Since - $c.Until) * $j / 8); if ($p -gt $c.Until) { @{ Of = $c.Of; Minutes = $p; Point = $p } } } } })
        if ($between) {
            $told = Get-Then $Pool $between; if ($null -eq $told) { return $null }
            $held += @($told | Where-Object { $_.State -ge $need } | ForEach-Object { $_.Of } | Sort-Object -Unique)
        }
        if ($held.Count) { break }
        $hi = $lo
    }
    if (-not $held.Count) { return $false }
    if ($null -eq $hi) { $hi = $t + 144 }
    while (@($held | ForEach-Object { if ($Kind -eq 'folder') { Get-Owner $Pool[$_] } else { $_ } } | Sort-Object -Unique).Count -gt 1) {
        # Two repositories of one owner may well get it at the same minute.
        if ($hi - $lo -le 2) { if (@($held | ForEach-Object { Get-Owner $Pool[$_] } | Sort-Object -Unique).Count -eq 1) { break }; return $false }
        $points = @(1..7 | ForEach-Object { $lo + [long][Math]::Floor(($hi - $lo) * $_ / 8) } | Where-Object { $_ -gt $lo } | Sort-Object -Unique)
        $told = Get-Then $Pool (& $ask $held $points); if ($null -eq $told) { return $null }
        $yes = @($told | Where-Object { $_.State -ge $need }); $best = [long]($yes | ForEach-Object { $_.Point } | Measure-Object -Maximum).Maximum
        if ($yes) { $held = @($yes | Where-Object { $_.Point -eq $best } | ForEach-Object { $_.Of }) }
        $next = @($points | Where-Object { $_ -gt $best }); if ($next) { $hi = $next[0] }
        if ($yes) { $lo = $best }
    }
    @{ Of = $held[0]; Since = $lo }
}
function Get-Then($Pool, $Questions) {   # what had they so many Minutes ago? Adds State: 2, this very version, 1, another one, 0, none. $null: no answer; $G.Shy: who gave none, if it was not GitHub
    $G.Shy = $null
    $wish = @(foreach ($q in $Questions) {
        $q.State = 0; $c = $Pool[$q.Of]; $at = if ($q.Minutes -gt 0) { "HEAD%40%7B$($q.Minutes).minutes.ago%7D" } else { 'HEAD' }
        # Before its birthday a repository answers with its first state.
        if ($q.Point -ne 'start') { if ($G.Now - $q.Minutes * 60 -le $c.Born) { continue } } elseif ($c.host -eq 'gitlab.com') { continue }
        Use-Source $c
        if ($c.host -eq 'gitlab.com') {
            if ($q.Point -eq 'month') { $at = Get-Pushed $G.Now; if ($null -eq $at) { $G.Shy = $c; return $null }; if (-not $at) { $G.Untold = $true; return $null } }   # its list of pushes tells nothing
            $at = Get-Pushed ($G.Now - $q.Minutes * 60); if ($null -eq $at) { $G.Shy = $c; return $null }; if ($G.GaveUp) { $G.Untold = $true; return $null }; if (-not $at) { continue }
        }
        foreach ($d in @($G.Past[(Get-PastKey)].All | ForEach-Object { $_.Folder } | Sort-Object -Unique -CaseSensitive)) { @{ Of = $q; host = $c.host; Url = Get-Raw $at (Get-FileIn $d) } }
    })
    $a = @(if ($wish) { Send-Many @($wish | ForEach-Object { $_.Url }) -Seconds 60 })
    for ($i = 0; $i -lt $wish.Count; $i++) {
        $q = $wish[$i].Of; $c = $a[$i].Code
        if ($c -eq 200) { $q.State = [Math]::Max($q.State, $(if ((Get-Blob $a[$i].Bytes) -in $G.Wanted) { 2 } else { 1 })) }
        elseif ($c -ne 404) {
            $X.host = $wish[$i].host; $G.Shy = if ($X.host -ne 'github.com') { $Pool[$q.Of] }
            $G.Limit = if ($c -ge 400 -and $c -lt 500) { 0L }
            return $null
        }
    }
    , @($Questions)
}
function Read-Moves($Pool, $A, $B) {   # looks where the folder was before, if that can matter: only a repository older than the first one's folder can have been earlier. $true: found something, $null: no answer
    $found = $false
    foreach ($v in @(Get-Claims $Pool (0..($Pool.Count - 1)) 'version')) {
        $c = $Pool[$v.Of]; $k = "$($c.host)/$($c.repo)"; if ($G.Followed[$k]) { continue }
        $age = [Math]::Truncate(($G.Now - $c.Born) / 60)
        if ($B -and ((Get-Owner $c) -eq (Get-Owner $Pool[$B.Of]) -or -not ($age -gt $B.Since -or ($v.Last -and $age -gt $A.Since)))) { continue }
        Use-Source $c; $G.Followed[$k] = 1; $past = $G.Past[(Get-PastKey)]; $count = $past.All.Count
        do { $more = Read-Further $past $G.Wanted; if ($null -eq $more) { return $null } } while ($more)
        if ($past.All.Count -ne $count) { $found = $true }
    }
    $found
}
function Get-YoungBranch($Pool, $Of, $State) {   # a branch made anew answers with its first state too: is it younger than it seems? $true: yes, its row says so now, $null: no answer
    $c = $Pool[$Of]; $k = "$($c.host)/$($c.repo)"
    if ($G.Start[$Of] -lt $State -or $G.Branches[$k]) { return $false }
    if ($c.host -ne 'github.com') { $G.Untold = $true; return $null }   # Codeberg does not say when a branch was made
    Use-Source $c; $since = Get-BranchBorn; if ($null -eq $since) { return $null }
    $G.Branches[$k] = 1
    # GitHub's log of such things begins in March 2023, and does not name the branches that a fork was made with.
    if (-not $since -and -not $c.Fork -and $c.Born -gt 1678147200) { $G.Untold = $true; return $null }
    if ($since -le $c.Born + 60) { return $false }
    $G.Remade += @{ Since = @(Get-Claims $Pool $Of 'version')[0].Since; Owner = Get-Owner $c }
    $c.Born = $since; $true
}
function Step-FirstFork {   # if by the dates of commits a fork had this version before every proved source that is none, it is asked for its parent: some authors are found only so. $false: there is none, $null: no answer
    $all = $G.Proved; if (-not (Set-Clock $all)) { return $null }
    $claims = @(Get-Claims $all (0..($all.Count - 1)) 'version')
    $fork = $claims | Where-Object { $all[$_.Of].Fork -and -not $all[$_.Of].Stays } | Sort-Object @{ e = { $_.Since }; Descending = $true }, @{ e = { $_.Of } } | Select-Object -First 1
    if (-not $fork -or @($claims | Where-Object { (-not $all[$_.Of].Fork -or $all[$_.Of].Stays) -and $_.Since -ge $fork.Since })) { return $false }
    if (Step-Fork $all[$fork.Of]) { $true } else { $null }
}
# Takes the fork out of $G.Proved if its parent is proved, which comes there, or once had this very version and has removed the skill;
# else it Stays: it counts like any other.
function Step-Fork($Fork) {   # a fork leaves the field to its parent, if that is proved. One that SKILL.md links to stays beside it. $false: no answer
    Use-Source $Fork; $r = Send-One (Get-Api)
    if (-not $r -and $G.Code -ne 404) { return $false }
    $j = if ($r) { (Get-Json $r)['parent'] }
    $same = { $_.host -eq 'github.com' -and $_.repo -eq $j['full_name'] }
    if ($j -and -not @($G.Proved + $G.Similar + $G.Lost | Where-Object $same)) {
        $c = New-Candidate 'github.com' $j['full_name']; Set-Details $c $j; $muted = $G.Muted; $G.Muted = @()
        if (-not (Add-Proved @($c)) -or (Test-InTheWay -All)) { return $false }
        $G.Muted = $muted
    }
    $had = $j -and @($G.Proved | Where-Object $same)
    $gone = $G.Lost | Where-Object { $j -and (& $same) } | Select-Object -First 1
    if ($gone) { Use-Source $gone; $X.path = $Fork.path; $proof = Find-Proof $G.Wanted; if ($null -eq $proof) { return $false }; if ($proof) { $had = $Fork.Orphan = $true } }
    if ($had -and -not $Fork.Link) { $G.Proved = @($G.Proved | Where-Object { $_ -ne $Fork }) } else { $Fork.Stays = $true }
    $true
}

# ---- Folders ----
function Get-Shown($File) { Get-Unbroken ($File -replace '[^ -~]+', '?') }   # a name from a repository, safe for the screen
function Test-InGit($Path) {   # is it inside a git checkout?
    for ($p = $Path; $p; $p = [IO.Path]::GetDirectoryName($p)) { if (Test-Path -LiteralPath (Join-Path $p '.git')) { return $true } }
    $false
}
function Test-Link($Item) { $Item.Attributes -band [IO.FileAttributes]::ReparsePoint -and $Item.LinkType -in 'Junction', 'SymbolicLink' }   # by type: files kept in a cloud folder have the reparse attribute too
function Test-LinkAt($Path) { try { [bool](Test-Link $(if ([IO.File]::GetAttributes($Path) -band [IO.FileAttributes]::Directory) { [IO.DirectoryInfo]$Path } else { [IO.FileInfo]$Path })) } catch { $false } }
function Get-RealPath($Path) {   # follows links anywhere in the path; the last part may be missing. $null: the drive is not there
    foreach ($i in 1..16) {
        $real = [IO.Path]::GetPathRoot($Path)
        if (-not (Test-Folder $real)) { return $null }
        $parts = @($Path.Substring($real.Length) -split '\\' | Where-Object { $_ }); $link = $null
        for ($n = 0; $n -lt $parts.Count; $n++) {
            $item = Get-Item -LiteralPath (Join-Path $real $parts[$n]) -Force -ErrorAction SilentlyContinue
            if ($item -and (Test-Link $item)) { $link = @($item.Target)[0] }
            # A drive mounted as a folder is a junction too, but has no path to go to.
            if ($link -and $link -notmatch 'Volume\{') { break }
            $link = $null; $real = Join-Path $real $parts[$n]
        }
        if (-not $link) { return $real }
        $Path = [IO.Path]::GetFullPath([IO.Path]::Combine($real, $link, ($parts[($n + 1)..$parts.Count] -join '\')))
    }
    $null
}
function Save-Moved {   # the scheduler's starts do not have a shell's variables, so the folders they name are written down: "own|also FOLDER_OF_THE_LIST NEW_PLACE"
    $was = @(Get-Moved); $new = @()
    foreach ($m in $Moved) {
        $k, $m = $m -split '='; $v = ("$([Environment]::GetEnvironmentVariable($k))" -replace '/', '\').TrimEnd('\')
        if ($v -notmatch '^([a-z]:\\|\\\\)[^\r\n]+$' -or $v -eq "$UserHome\$m" -or -not (Test-Folder $v)) { continue }
        foreach ($p in @($Own | ForEach-Object { "own $_" }) + @($Also | ForEach-Object { "also $_" })) {
            $kind, $d, $null = $p -split ' ', 3; if ($d.StartsWith("$m/")) { $new += "$kind $d $v$($d.Substring($m.Length) -replace '/', '\')" }
        }
    }
    $new = @($new | Where-Object { $_ -notin $was })
    if ($new) { [IO.File]::WriteAllLines("$Itself\folders", [string[]]($was + $new)) }
}
function Get-Moved { try { [IO.File]::ReadAllLines("$Itself\folders") } catch { } }
function Get-Programs {   # every program with its folder: Kind, own or also, Name, and Folder, empty if it has none
    $names = @{}
    foreach ($p in @($Own | ForEach-Object { "own $_" }) + @($Also | ForEach-Object { "also $_" })) {
        $kind, $d, $n = $p -split ' ', 3; $names[$d] = $n
        @{ Kind = $kind; Name = $n; Folder = $(if ($d -ne '-') { "$UserHome\$($d -replace '/', '\')" }) }
    }
    foreach ($m in Get-Moved) { $kind, $d, $f = $m -split ' ', 3; if ($names[$d]) { @{ Kind = $kind; Name = $names[$d]; Folder = $f } } }
}
function Test-Here($Folder) {   # is the program on this computer? Installers of skills make the folders of programs that are not, so something else has to lie beside the skills
    $up = [IO.Path]::GetDirectoryName($Folder); $it = [IO.Path]::GetFileName($Folder)
    try { [bool]@([IO.Directory]::GetFileSystemEntries($up) | Where-Object { [IO.Path]::GetFileName($_) -notin $it, '.DS_Store', '.localized', 'desktop.ini', 'Thumbs.db' }) } catch { $false }
}
function Get-Installable {   # where a skill can be installed: Name and Folder, the shared one first, then of the programs that do not read it those that are here, each once
    @{ Name = $Universal; Folder = $Common }
    $was = @{}; Get-Programs | Where-Object { $_.Kind -eq 'own' -and -not $was[$_.Name] -and (Test-Here $_.Folder) } | ForEach-Object { $was[$_.Name] = 1; $_ }
}
function Get-Plain($Text) { $Text.ToLowerInvariant() -replace '[^a-z0-9]' }
function Find-Programs($Words) {   # which programs are meant? The name, or "? word" for one that is none. A run of words is one name, the longest first; only letters and digits count
    $names = @{ universal = $Universal; universalfolder = $Universal }
    foreach ($p in Get-Programs) { $k = Get-Plain $p.Name; if (-not $names[$k]) { $names[$k] = $p.Name } }
    $words = @("$Words" -split '[,\s]+' | Where-Object { $_ -match '[a-z0-9]|[^ -~]' })   # a word in other letters is no name, but must not be passed over
    @(for ($i = 0; $i -lt $words.Count; $i = $last + 1) {
        $last = -1; $s = ''; for ($j = $i; $j -lt $words.Count -and (Get-Plain $words[$j]); $j++) { $s += Get-Plain $words[$j]; if ($names[$s]) { $last = $j; $hit = $names[$s] } }
        if ($last -lt 0) { $hit = "? $($words[$i])"; $last = $i }
        $hit
    }) | Select-Object -Unique
}
function Get-Folders {   # every folder that skills may be in
    foreach ($d in @("$Shared ") + $Own + $Also) { $d = ($d -split ' ')[0]; if ($d -ne '-') { "$UserHome\$($d -replace '/', '\')" } }
    Get-Moved | ForEach-Object { ($_ -split ' ', 3)[2] }
}
function Get-Places($Skill) {   # where the skill is or could be: At, and Straight, the same without links above the home folder
    $straight = Get-RealPath $UserHome
    foreach ($d in Get-Folders) { @{ At = "$d\$Skill"; Straight = "$(if ($d.StartsWith("$UserHome\")) { $straight + $d.Substring($UserHome.Length) } else { $d })\$Skill" } }
}
function Test-ByLink($Real, $Straight) {   # is it in a checkout behind a link, or is its SKILL.md a link? Somebody develops the skill there
    (Test-LinkAt "$Real\SKILL.md") -or ($Real -ne $Straight -and -not (Test-Path -LiteralPath "$Real\.git") -and (Test-InGit $Real))
}
function Get-Skills {   # the names of all skills in the folders
    $names = @{}
    foreach ($p in Get-Folders) {
        if (Test-Folder $p) { try { foreach ($s in [IO.Directory]::GetDirectories($p)) { if ((Test-File "$s\SKILL.md") -and -not [IO.Path]::GetFileName($s).StartsWith('.')) { $n = [IO.Path]::GetFileName($s); if (-not $names[$n]) { $names[$n] = $n } } } } catch { } }
    }
    $sorted = [string[]]@($names.Values); [Array]::Sort($sorted, [StringComparer]::OrdinalIgnoreCase); $sorted
}
function Get-Copy($Skill, [switch]$Straight) {   # its first copy that nobody develops behind a link, else the first one
    $first = $null
    foreach ($p in Get-Places $Skill) {
        if (-not (Test-File "$($p.At)\SKILL.md")) { continue }
        $r = Get-RealPath $p.At
        if (-not $r) { continue }
        if (-not (Test-ByLink $r $p.Straight)) { return $r }
        if (-not $first) { $first = $r }
    }
    if (-not $Straight) { $first }
}
function Test-Name($N) { $N -cmatch '^[A-Za-z0-9_][A-Za-z0-9._-]*$' }

# Goes over the folders: drops those that are gone, takes new ones with this very skill, leaves others alone.
function Update-Folders {   # sets Unasked, if there was no answer about a new one: it is asked about the next time
    $X.Unasked = $false; $dir = @(); $other = @(); $seen = @{}; $adding = @($X.dir | Where-Object { $_.Was -eq 'add' }).Count
    foreach ($p in Get-Places $X.Skill) {
        if ($X.way) {
            $real = "$(Get-RealPath ([IO.Path]::GetDirectoryName($p.At)))\$($X.Skill)"
            if ((Test-GivesWay $real 'in') -or (Test-GivesWay $real 'on')) { if (-not $seen[$real]) { $seen[$real] = 1; $dir += @{ Was = 'add'; Path = $real } }; continue }
        }
        if (-not $adding -and -not (Test-Folder $p.At)) { continue }
        $real = Get-RealPath $p.At
        if (-not $real -or $seen[$real]) { continue }
        $was = "$(@($X.dir | Where-Object { $_.Path -eq $real } | ForEach-Object { $_.Was })[0])"
        if (-not (Test-File "$real\SKILL.md") -and $was -ne 'add' -and -not ($was -and (Test-Folder "$real\.$Name"))) { continue }
        $seen[$real] = 1
        if (Test-ByLink $real $p.Straight) { $other += @{ Was = 'link'; Path = $real }; continue }
        $mine = Test-Ours $real $was
        if ($null -eq $mine) { $X.Unasked = $true; continue }
        if ($mine) { $dir += @{ Was = $(if ($was) { $was } else { 'new' }); Path = $real } }
        else { $other += @{ Was = $(try { @(Get-Hashes "$real\SKILL.md")[0] } catch { '-' }); Path = $real } }
    }
    $X.dir = $dir; $X.other = $other
}
function Test-Copies {   # which copies of a skill that is not on are not from the source? Their folders into $G.Strange. 'some' are from there, 'strange': none is, 'silent': no answer, 'none' can be updated, says in $G.Wrong why
    foreach ($k in $Lists + 'Now') { $X[$k] = @() }
    Update-Folders
    $G.Strange = @($X.other | Where-Object { $_.Was -ne 'link' -and -not (Test-Path -LiteralPath "$($_.Path)\.git") } | ForEach-Object { $_.Path })
    if ($X.Unasked) { return 'silent' }
    if ($X.dir) { return 'some' }
    if ($G.Strange -or -not $X.other) { return 'strange' }
    $o = $X.other[0]
    $G.Wrong = if ($o.Was -eq 'link') { "$(Get-Short $o.Path) is a link to where somebody develops the skill, so it is left alone." }
        elseif (Get-Command git.exe -ErrorAction SilentlyContinue) { "$(Get-Short $o.Path) is a git clone of something else than $(Get-Label)$(if ($X.path) { ", folder $(Get-Shown $X.path)" })." }
        else { "$(Get-Short $o.Path) is a git clone, and git is not installed." }
    'none'
}
function Add-Old($List) { $X.old += @($List | ForEach-Object { @{ Hash = $_.Hash; File = $_.File } }) }
function Test-Ours($Folder, $Was) {   # is the skill in it the one from the source? $null: no answer
    if (-not (Test-File "$Folder\SKILL.md")) { return $true }
    try { $all = @(Get-Hashes "$Folder\SKILL.md") } catch { return [bool]$Was }   # one that cannot be read is no reason to leave the others
    $hash = $all[0]
    if (Test-Path -LiteralPath "$Folder\.git") {
        if ($X.path -or -not (Get-Command git.exe -ErrorAction SilentlyContinue)) { return $false }
        if ($Was) { return $true }
        $r = Invoke-Git $Folder 'rev-parse -q --verify HEAD:SKILL.md'; if ($r.Code -eq 0) { $all = @($r.Out.Trim()) }
    }
    if (@(@($X.file) + $X.old + $X.Now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $all })) { return $true }
    if (@($X.yes | Where-Object { $_.Was -eq $hash -and $_.Path -eq $Folder })) { return $true }
    # A person has edited it, or has put another skill in its place? It is the same one while most of its lines are there.
    if ($Was -and (Test-Alike (Join-Path $X.Folder 'SKILL.md') "$Folder\SKILL.md")) { return $true }
    if ($Was -and (Test-Spoilt "$Folder\SKILL.md")) { return $true }
    if (-not $X.Adding -and @($X.other | Where-Object { $_.Was -eq $hash -and $_.Path -eq $Folder })) { return $false }
    if ($null -ne (Get-GhTree $Folder)) { return $true }
    $proof = Find-Proof $all
    if ($null -eq $proof) { return $null }
    if ($proof) { $X.Proof = $proof.Commit; return $true }
    (Test-Path -LiteralPath "$Folder\.git") -and [bool]@(Get-RemotesThere $Folder)   # a clone of the source is one whatever is committed on top, and the author may have rewritten the history since
}
function Get-Aside($Folder) { "$([IO.Path]::GetDirectoryName($Folder))\.$Name.$([IO.Path]::GetFileName($Folder))" }   # where a skill that gives way waits until the new one is in its place
function Test-Aside($Folder) { $a = Get-Aside $Folder; (Test-Path -LiteralPath $a) -or (Test-LinkAt $a) }
function Test-OnlyOurs($Folder) {   # what stood there was put aside. Is there nothing in its place but what this program has begun? A person may have put a skill of theirs there since, and nobody has agreed that this one may go
    $md = "$Folder\SKILL.md"; if ((Test-LinkAt $Folder) -or (Test-Path -LiteralPath "$Folder\.git")) { return $false }
    if (-not (Test-File $md) -or (Test-Spoilt $md)) { return $true }
    $its = @(try { Get-Hashes $md } catch { }); [bool]@($X.file | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $its })
}
function Test-GivesWay($Folder, $To) {   # To: in, out or on. Is it still the one that is to give way, or has that begun?
    $w = @($X.way | Where-Object { $_.Path -eq $Folder -and $_.To -eq $To })[0]; if (-not $w) { return $false }
    if ($To -eq 'on') { return (Invoke-Git $Folder 'rev-parse HEAD').Out.Trim() -eq $w.Was }
    if (Test-Aside $Folder) { return Test-OnlyOurs $Folder }
    if ($w.Was -eq 'link') { return Test-LinkAt $Folder }
    (-not (Test-LinkAt $Folder)) -and (Test-File "$Folder\SKILL.md") -and @(Get-Hashes "$Folder\SKILL.md")[0] -eq $w.Was
}
function Find-Older([switch]$Careful) {   # every text that SKILL.md has had, one of each, the newest first: Hash, Commit, Folder. Careful: only what need not wait, for nothing else may be downloaded, not even to compare it. $null: no answer, or there may be more: then $G.Uncertain says why
    $key = "$(Get-PastKey) $Careful"; if ($G.Older -and $G.Older.Key -ceq $key) { return $G.Older }
    $starts = @(); $known = $null; $kept = $X.days
    if (-not $Careful) { $starts += @{ From = 'HEAD'; Folder = $X.path } }
    else {
        $was = @{}; if (Test-OnFromHere) { foreach ($l in [IO.File]::ReadAllLines("$Root\$($X.Skill)\state")) { $k, $v = $l -split ' ', 2; if ($k -cin 'days', 'version_at', 'path') { $was[$k] = $v } } }
        if (-not "$($X.days)$($G.Days)" -and $was.days) { $X.days = $was.days }
        $old = try { Get-Before } finally { $X.days = $kept }
        if ($null -eq $old) { return $null }
        if ($old) { $starts += @{ From = $old; Folder = $X.path } }
        if ($was.version_at) { $starts += @{ From = $was.version_at; Folder = "$($was.path)" } }
        $doubt = "$(Get-Label) does not tell yet how old its versions are, so it is not certain whether what lies there is a changed copy of one of them"
        if (-not $starts) {   # the host does not tell how old they are. What is older than a copy at hand need not wait, but GitHub gives no hash without the file
            if ($X.host -eq 'github.com') { $G.Uncertain = $doubt; return $null }
            $known = @(foreach ($d in $X.dir) { if ($d.Was -ne 'add' -and (Test-File "$($d.Path)\SKILL.md")) { Get-Hashes "$($d.Path)\SKILL.md" } })
            if (-not $known) { $G.Uncertain = $doubt; return $null }
            $starts += @{ From = 'HEAD'; Folder = $X.path }
        }
    }
    $all = @()
    foreach ($s in $starts) {
        $past = @{ All = @(); Next = $s; First = $null }
        while ($true) { $more = Read-Further $past 'none'; if ($null -eq $more) { return $null } elseif (-not $more) { break } }
        $all += $past.All
        if ($past.Cut) { $G.Uncertain = "$(Get-Label) has too many files to see where the skill was before, so it is not certain whether what lies there is a changed copy of it; move it elsewhere first"; return $null }
    }
    $seen = @{}; $rows = @(foreach ($v in $all) {
        if ($v.Hash -eq '-') { continue }
        if ($null -ne $known) { if ($v.Hash -notin $known) { continue }; $known = $null }
        if (-not $seen[$v.Hash]) { $seen[$v.Hash] = 1; $v }
    })
    if ($Careful -and -not $rows) { $G.Uncertain = $doubt; return $null }
    $G.Older = @{ Key = $key; Rows = $rows; All = $all; Texts = @{} }; $G.Older
}
function Find-Like($Folder, [switch]$Careful) {   # which version is its SKILL.md most like? More than half of that version has to be there. $false: none, $null: no answer, or nobody can tell: then $G.Uncertain says why
    $G.Uncertain = ''
    $linesOf = { param($Text) , (New-Object 'Collections.Generic.HashSet[string]' (, [string[]]@($Text -split '\r?\n' | Where-Object { $_.Trim() -and $_ -cnotmatch '^(---$|name:)' }))) }
    try { $mine = & $linesOf ([IO.File]::ReadAllText("$Folder\SKILL.md")) } catch { $G.Uncertain = 'its SKILL.md cannot be read, so it is not certain whose it is'; return $null }
    $older = Find-Older -Careful:$Careful; if ($null -eq $older) { return $null }
    $best = 0; $like = $false
    for ($i = 0; $i -lt $older.Rows.Count; $i += 40) {
        $part = @($older.Rows[$i..([Math]::Min($i + 40, $older.Rows.Count) - 1)])
        $need = @($part | Where-Object { -not $older.Texts.ContainsKey($_.Hash) })
        $answers = @(if ($need) { Send-Many @($need | ForEach-Object { Get-Raw $_.Commit (Get-FileIn $_.Folder) }) })
        for ($n = 0; $n -lt $need.Count; $n++) { if ($answers[$n].Code -ne 200) { return $null }; $older.Texts[$need[$n].Hash] = $Utf8.GetString($answers[$n].Bytes) }
        foreach ($v in $part) {
            $its = & $linesOf $older.Texts[$v.Hash]; $count = $its.Count; $its.IntersectWith($mine)
            if (2 * $its.Count -gt $count -and $its.Count / ($count + $mine.Count) -gt $best) { $best = $its.Count / ($count + $mine.Count); $like = $v }
        }
    }
    $like
}
function Test-Alike($Ours, $File) {   # is more than half of it there? What every skill of the name has does not count
    try { $a = @($(if ($Ours.Lines) { $Ours.Lines } else { [IO.File]::ReadAllLines($Ours) }) | Where-Object { $_.Trim() -and $_ -cnotmatch '^(---$|name:)' } | Select-Object -Unique); $b = @{}; [IO.File]::ReadAllLines($File) | ForEach-Object { $b[$_] = 1 } } catch { return $false }
    @($a | Where-Object { $b.ContainsKey($_) }).Count * 2 -gt $a.Count
}
function Get-NoRoom($Skills) {   # why the skill cannot be put into this folder of skills; nothing if it can
    $p = $Skills; $can = $false; while ($p -and -not (Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue)) { $p = [IO.Path]::GetDirectoryName($p) }
    if ($p -and (Test-Folder $p)) { try { $probe = [IO.Directory]::CreateDirectory("$p\.$Name-$PID"); $can = $true; $probe.Delete() } catch { } }   # Windows does not tell in any other way whether one may write there
    if (-not $can) { return "$(Get-Short $Skills) cannot be written to, so $($X.Skill) is not there." }
    $t = @(Get-Places $X.Skill | Where-Object { $_.At -eq "$Skills\$($X.Skill)" })[0]
    if ($t -and (Test-ByLink (Get-RealPath $t.At) $t.Straight)) { "$(Get-Short $Skills) is a link into a git checkout, so it is left alone and $($X.Skill) is not there." }
}
function Add-Places {   # puts the skill down for the folders of $G.Into where there is nothing yet: it is to be installed there
    foreach ($skills in $G.Into) {
        $t = "$skills\$($X.Skill)"
        if ((Test-LinkAt $t) -or -not (Test-Empty $t) -or (Get-NoRoom $skills)) { continue }
        $real = Get-RealPath $t
        # It may be in the list still, though somebody has deleted it.
        if ($real) { $X.dir = @($X.dir | Where-Object { $_.Path -ne $real }) + @{ Was = 'add'; Path = $real } }
    }
}
function Test-There($Path) { (Test-File $Path) -or (Test-Folder $Path) -or (Test-LinkAt $Path) }
function Test-Empty($Path) { try { -not (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue) -or ((Test-Folder $Path) -and -not @([IO.Directory]::GetFileSystemEntries($Path) | Where-Object { [IO.Path]::GetFileName($_) -ne $NoteName })) } catch { $false } }   # is there nothing, or an empty folder? Our note does not count
function Remove-Folder($Path) {   # does not follow links, unlike Remove-Item in 5.1
    if (-not (Test-Folder $Path)) { return }
    $folder = [IO.DirectoryInfo]$Path; $folder.Attributes = 'Directory'
    foreach ($i in $folder.GetFileSystemInfos()) {
        if (Test-Link $i) { $i.Delete() } elseif ($i -is [IO.DirectoryInfo]) { Remove-Folder $i.FullName } else { try { $i.Attributes = 'Normal' } catch { }; $i.Delete() }
    }
    $folder.Delete()
}

# ---- An update ----
function Get-Unfit($List) { "$(Get-Reason $List)" -replace '[^ -~]+', '?' }   # why this version cannot be installed; nothing if it can
function Get-Reason($List) {
    if ($List.Count -gt 2000) { return 'it has too many files' }
    $seen = @{}; $ok = $false
    foreach ($e in $List) {
        $f = $e.File
        if ($f -ceq 'SKILL.md') { $ok = $true }
        if ($e.Mode -eq '120000') { return "it has a link in it, $f" }
        if ($e.Mode -eq '160000') { return "it has another repository in it, $f" }
        if ($f -match '[\x00-\x1f\x7f\\<>:"|?*]' -or "/$f/" -match '/\.\.?/|//|/\.git/|[ .]/|/(con|prn|aux|nul|com\d|lpt\d)(\.[^/]*)?/' -or $f -like ".$Name/*" -or $f -eq $NoteName -or $f -match '^ ') { return "it has a file with a name that is not allowed, $f" }
        if ($seen[$f]) { return "two of its files differ only in case, $f" }
        $seen[$f] = 1
    }
    if (-not $ok) { 'it has no SKILL.md' }
}
function Get-Touch {   # the last commit that touched the folder there: GitHub's feed is not counted. '': it does not tell
    if ($X.host -ne 'github.com' -or -not $X.Commit -or -not $X.there) { return '' }   # of a whole repository the head tells it
    $r = Send-One "github.com/$($X.repo)/commits/$($X.Commit)/$(ConvertTo-Address $X.there).atom"
    # Led on to another address: the repository has a new name, which has to be learnt.
    if ($r -and $r.Path -match "/$([regex]::Escape($X.repo))/commits/") { [regex]::Match($Latin.GetString($r.Bytes), 'Commit/([0-9a-f]{40})').Groups[1].Value } else { '' }
}
function Test-Skill($List) { [bool]@($List | Where-Object { $_.File -ceq 'SKILL.md' }) }
function Select-Newcomer($Folders) {   # those that were not there yet when the skill was last seen in its place: another skill of the name may have been beside it all along. $null: no answer
    $at = if ($X.waiting_at) { $X.waiting_at } else { $X.version_at }
    if (-not $at) { return , @() }   # it was not on yet: nothing is known
    $was = if ($X.waiting_at) { $X.there } else { $X.path }
    $answers = @(Send-Many @(@($was) + $Folders | ForEach-Object { Get-Raw $at (Get-FileIn $_) }) -Method HEAD)
    if (@($answers | Where-Object { $_.Code -notin 200, 404 })) { $G.Limit = $null; return $null }
    if ($answers[0].Code -ne 200) { return , @() }   # a host that has dropped the commit says 404 to everything
    , @(for ($i = 1; $i -lt $answers.Count; $i++) { if ($answers[$i].Code -eq 404) { @($Folders)[$i - 1] } })
}
function Find-Moved {   # to where has its author moved the skill? Sets there and returns the list; $false: nowhere, or it may be any of several, $null: no answer
    # A clone is always the whole repository, wherever the skill is in it.
    if (-not $X.there -and @(@($X.dir | ForEach-Object { $_.Path }) + (Get-Copy $X.Skill) | Where-Object { $_ -and (Test-Path -LiteralPath "$_\.git") })) { return $false }
    $all = Get-Moment ''
    if ($null -eq $all) { if ($G.Cut) { return $false } else { return $null } }
    $hashes = @($X.file | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { $_.Hash })
    $md = Join-Path $X.Folder 'SKILL.md'; if (-not (Test-File $md)) { $md = "$(Get-Copy $X.Skill)\SKILL.md" }
    if (-not $hashes -and (Test-File $md)) { try { $hashes = @(Get-Hashes $md) } catch { } }
    # In its place after all, for the author was still pushing; the same file in a folder of its name; the same file; a folder of its name.
    $best = 4; $found = @(); $files = 0
    foreach ($e in $all) {
        if ($e.File -cnotmatch '^(?:(.*)/)?SKILL\.md$') { continue }
        $d = "$($Matches[1])"; $files++
        $rank = 4 - 2 * ($e.Hash -in $hashes) - (($d -split '/')[-1] -eq $X.Skill)
        if ($d -ceq $X.there) { $rank = 0 }
        if ($rank -lt $best) { $best = $rank; $found = @() }
        if ($rank -lt 4 -and $rank -eq $best) { $found += $d }
    }
    # The folder may have another name than the skill. In a big collection every push would have hundreds of files read.
    if ($best -eq 3) { $found = Select-Newcomer $found; if ($null -eq $found) { return $null } }
    if (-not $found.Count -and $files -le 200) {
        $found = Find-ByName $all -Free; if ($null -eq $found) { return $null }
        if ($found.Count) { $found = Select-Newcomer $found; if ($null -eq $found) { return $null } }
    }
    if ($found.Count -ne 1) { return $false }
    $X.there = $found[0]
    , (Get-List 'HEAD' $X.there)
}
function Update-Knowledge {   # asks what is new. $false: no answer
    $X.error = ''; if (-not $X.there) { $X.there = $X.path }
    if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { $X.Commit = '' } else { return $false } }
    $first = $X.Commit; $touch = if ($first -eq $X.head) { $X.touched } else { Get-Touch }
    if ($touch -and $touch -eq $X.touched -and -not (Test-Due)) {   # whatever was pushed, it was not this skill
        $X.head = $X.Commit; if ($X.waiting) { $X.waiting_at = $X.Commit } else { $X.version_at = $X.Commit }
    }
    elseif (-not $X.Commit -or $X.Commit -ne $X.head -or (Test-Due)) {
        # The commit was asked for by name, and the name may be a stranger's by now.
        $gone = ''
        if (Get-About -Known) {
            $list = Get-Moment $X.there
            if ($null -eq $list) { return $false }
            if (-not (Test-Skill $list)) {
                $touch = ''; $found = Find-Moved
                if ($null -eq $found) { return $false }
                if ($false -ne $found) { $list = $found } elseif (-not $list.Count) { $gone = 'its author has removed it, or has moved it and it is not certain where' }
            }
        } elseif ($G.Code -eq 404) { $gone = 'the repository is no longer there'; $X.Commit = '' } else { return $false }
        $X.gone = $gone; $X.touched = if ($gone -or $X.Commit -ne $first) { '' } else { $touch }
        $X.head = $X.Commit
        if ($X.gone) { $X.waiting = ''; $X.refused = '' }
        else {
            $X.Now = $list; $v = Get-Version $list
            if ($v -eq $X.version) { $X.waiting = ''; $X.waiting_at = ''; $X.refused = ''; $X.version_at = $X.Commit; $X.path = $X.there }
            else {
                if ($v -ne $X.waiting) { $X.waiting = $v; $X.seen = $X.HostNow; $X.refused = "$(Get-Unfit $list)" }
                if (Test-Skill $list) { $X.waiting_at = $X.Commit }
            }
        }
    }
    $X.checked = Get-Today
    if (-not $X.gone) { Add-Places }
    Update-Folders
    if ($X.gone) { $X.Unasked = $false }   # nobody can answer
    if ($X.dir) { $X.missing = '' } elseif (-not $X.missing) { $X.missing = $X.HostNow }
    $true
}
# Three hours short: with one check a day, a few minutes earlier than the day before, it would end a day late.
function Get-WaitEnd { [long]"0$($X.seen)" + [int]$X.days * $Day - $(if ([int]$X.days) { 10800 } else { 0 }) }
function Test-Due { $X.waiting -and -not $X.refused -and $X.HostNow -ge (Get-WaitEnd) }

function Test-WholeFolder($Folder) { -not (Test-LinkAt $Folder) -and -not (Test-Path -LiteralPath "$Folder\.git") -and -not (Test-Path -LiteralPath (Get-Aside $Folder)) }   # would it go with all that lies in it?
function Test-PutOff($Folder) { [bool](($Folder -in $G.Unsure -or ($X.waiting -and -not (Test-Due))) -and (Test-WholeFolder $Folder)) }   # is it to give way while a version waits? It may be a changed copy of that one, and nobody can tell until it may be downloaded, or until the host answers
function Set-Wrong($Folder, $Why) { $X.error = "$(if ($Why[0] -ne ' ') { '!' })$(Get-Unbroken $Folder): $($Why.TrimStart())" }   # "!" stands before what only the person can put right; a reason where trying again may help begins with a blank
function Clear-Overtaken {   # what was put aside goes if ours is whole in its place, or if somebody has put another skill there since: that one is not touched
    $X.way = @(foreach ($w in @($X.way)) {
        if ((Test-Aside $w.Path) -and ((Test-File "$($w.Path)\SKILL.md") -or -not (Test-OnlyOurs $w.Path))) { $why = Remove-Aside $w.Path; if (-not $why) { continue }; Set-Wrong $w.Path $why }
        $w
    })
}
function Set-Arrived($Folder) {   # it has the version now
    Set-Base $Folder
    # An edited copy is known by the author's text, not by that of another edited one.
    $kept = Join-Path $X.Folder 'SKILL.md'; if (Test-Path -LiteralPath "$Folder\.git") { return }
    try { if (-not (Test-File $kept) -or @($X.file | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in @(Get-Hashes "$Folder\SKILL.md") })) { [IO.File]::Copy("$Folder\SKILL.md", $kept, $true) } } catch { }
}
function Update-Copies {   # brings the folders to the version whose time has come. $false: no answer
    Clear-Overtaken; foreach ($d in $X.dir) { Clear-Note $d.Path }
    if ($X.dir -and $X.Now -and (Test-Due)) {
        Add-Old $X.file; foreach ($d in $X.dir) { Set-HasVersion $d }
        $got = Get-Files $X.Now $X.waiting_at $X.there
        if ($null -eq $got) { return $false }
        if ($X.refused) { Save-State; return $true }
        # Written down before the first file is replaced: whatever is cut short now is finished at the next start,
        # even if a newer version has come out by then.
        $from = if ($X.version_at) { $X.version_at } else { $X.Proof }; $X.changed = if ($from) { "$from...$($X.waiting_at)" }
        $X.file = $X.Now; $X.version = $X.waiting; $X.version_at = $X.waiting_at; $X.path = $X.there; $X.waiting = ''; $X.waiting_at = ''
        foreach ($d in $X.dir) { if ($d.Was -eq 'ok') { $d.Was = 'new' } }
        Save-State
    } elseif ($X.version -and ($X.way -or @($X.dir | Where-Object { $_.Was -ne 'ok' }))) {
        $unfit = $X.refused; $X.refused = ''; $got = Get-Files $X.file $X.version_at $X.path -New
        if ($null -eq $got) { $X.refused = $unfit; return $false }
        if ($X.refused) { $X.error = "!$($X.refused)"; $X.refused = $unfit; Save-State; return $true }
        $X.refused = $unfit
    } else { Save-State; return $true }
    foreach ($d in $X.dir) {
        if (Test-Gone) { throw 'removed' }
        $gives = @('in', 'on' | Where-Object { Test-GivesWay $d.Path $_ })[0]
        if ($gives -eq 'in' -and -not $d.Plan) { continue }   # it is put off
        $why = if ($d.Plan) { if ($gives -eq 'in') { Switch-Skill $d.Path $d.Plan $got } else { Set-Files $d.Path $d.Plan $got } } elseif ($d.Was -ne 'ok') { if (Test-Path -LiteralPath "$($d.Path)\.git") { Update-Clone $d.Path -Gives:($gives -eq 'on') } else { continue } }   # else nobody can tell yet what is there
        if ($why) { Set-Wrong $d.Path $why } elseif ($d.Plan -or $d.Was -ne 'ok') { $d.Was = 'ok'; if ($gives) { $X.way = @($X.way | Where-Object { $_.Path -ne $d.Path }) } }   # done, once and for all
        if ($d.Was -ne 'ok') { continue }
        Set-Arrived $d.Path
    }
    $X.base = @($X.base | Where-Object { $_.Path -in @($X.dir | ForEach-Object { $_.Path }) }); $X.base_files = @($X.base_files | Where-Object { $_.Version -in @($X.base | ForEach-Object { $_.Version }) })
    if (-not @($X.dir | Where-Object { $_.Was -ne 'ok' })) {
        $X.old = @(); $X.yes = @()
        # What gives way with nothing in its place goes last, when ours is everywhere.
        $X.way = @(foreach ($w in $X.way) {
            if ($w.To -ne 'out' -or -not (Test-GivesWay $w.Path 'out')) { if (Test-Aside $w.Path) { $w }; continue }
            if (Test-PutOff $w.Path) { $w; continue }
            $led = Get-RealPath $w.Path; $why = Switch-Skill $w.Path
            if ($why) { Set-Wrong $w.Path $why; $w } else { $X.other = @($X.other | Where-Object { $_.Path -ne $led }) }
        })
    }
    Save-State
    $true
}
function Get-Files($List, $Commit, $At, [switch]$New) {   # At: the folder at the host. Compares the folders with the list and downloads what differs: the bytes by hash
    $got = Get-Ready $List $Commit $At -New:$New
    # Not what the list says: perhaps the repository has another name now, and a stranger has taken the old one.
    if ($null -eq $got) { $G.Limit = $null; if (Test-Renamed) { $X.head = ''; Save-State } }
    $got
}
function Test-NoPointer($Hash) {   # a Git LFS pointer that the folder's version had already does not come: the real file lies there, or the person has deleted it. $false: it is new in one of them
    foreach ($d in $X.dir) {
        if (-not $d.Plan -or -not $d.Plan.Had -or -not $d.Plan.Had[$Hash]) { continue }
        $d.Plan.Put = @($d.Plan.Put | Where-Object { $_.Hash -ne $Hash })
        $told = "$(Get-Short $d.Plan.Had[$Hash]) is left as it is: its author keeps it by Git LFS, and what this program can get is only a pointer to it."
        if ($told -notin $G.Odd) { $G.Odd += $told }
    }
    -not @($X.dir | Where-Object { $_.Plan -and @($_.Plan.Put | Where-Object { $_.Hash -eq $Hash }) })
}
function Get-Ready($List, $Commit, $At, [switch]$New) {   # the same without writing anything down. What was downloaded stays in $X.Got
    $seen = @{}; $X.old = @($X.old | Where-Object { $k = "$($_.Hash) $($_.File)"; -not $seen[$k]; $seen[$k] = 1 })
    $need = @{}; if (-not $X.Got) { $X.Got = @{} }
    foreach ($d in $X.dir) {
        $d.Plan = $null
        if ($New -and $d.Was -eq 'ok') { continue }
        if (Test-GivesWay $d.Path 'in') { if (Test-PutOff $d.Path) { continue }; $d.Plan = Get-Plan "$($X.Folder)\nothing" $List } elseif ((Test-Path -LiteralPath "$($d.Path)\.git") -or -not (Get-Base $d.Path)) { continue } else { $d.Plan = Get-Plan $d.Path $List }
        foreach ($p in $d.Plan.Put) { if (-not $X.Got.ContainsKey($p.Hash)) { $need[$p.Hash] = $p.File } }
    }
    $hashes = @($need.Keys)
    $answers = @(Send-Many @($hashes | ForEach-Object { Get-Raw $Commit $(if ($At) { "$At/$($need[$_])" } else { $need[$_] }) }))
    for ($i = 0; $i -lt $hashes.Count; $i++) {
        if ($answers[$i].Code -ne 200 -or (Get-Blob $answers[$i].Bytes) -ne $hashes[$i]) { return $null }
        $b = $answers[$i].Bytes
        if ($Latin.GetString($b, 0, [Math]::Min(42, $b.Length)) -like 'version https://git-lfs*') {
            if (Test-NoPointer $hashes[$i]) { continue }
            $X.refused = "it has a Git LFS pointer in place of a file, $(Get-Shown $need[$hashes[$i]])"; return $X.Got
        }
        $X.Got[$hashes[$i]] = $b
    }
    $X.Got
}
# ---- What a folder had before: its base. By it an edit of the person's is told from a change of the author's ----
function Get-Base($Folder) { @($X.base | Where-Object { $_.Path -eq $Folder -and $_.Version -ne '?' })[0] }   # nothing if it is not known yet. "? all" is kept until it is: the person wants the author's files
function Clear-Wish {   # that the author's files are wanted in place of edited ones holds for the start that it was said to, and while a version waits. Was that start broken off, the person may have edited something since: that stays
    if ($X.error -or $X.refused -or ($X.waiting -and "$($X.seen)" -ne '0')) { return }
    $X.base = @($X.base | Where-Object { $_.Version -ne '?' }); foreach ($b in $X.base) { $b.How = 'edits' }
}
function Set-Base($Folder, $Id, $How = 'edits', $List) {   # what the state says of its base; the files of the version are in List. Without Id it is not needed any more
    if (@($X.base | Where-Object { $_.Path -eq $Folder -and $_.Version -eq '?' })) { $How = 'all' }
    $X.base = @($X.base | Where-Object { $_.Path -ne $Folder }) + @(if ($Id) { @{ Version = "$Id"; How = $How; Path = $Folder } })
    if ($List -and -not @($X.base_files | Where-Object { $_.Version -eq $Id })) { $X.base_files += @($List | ForEach-Object { @{ Version = $Id; Hash = $_.Hash; File = $_.File } }) }
}
function Set-HasVersion($Dir) { if ($Dir.Was -eq 'ok' -and -not (Test-Path -LiteralPath "$($Dir.Path)\.git")) { Set-Base $Dir.Path $X.version 'edits' $X.file } }   # a folder that is up to date has the installed version for its base
function Test-Spoilt($File, $Hash) {   # is it empty, or nothing but zero bytes, as a sudden power-off leaves it, and the author's is not?
    if ($Hash -eq 'e69de29bb2d1d6434b8b29ae775ad8c2e48c5391') { return $false }
    try { $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete') } catch { return $false }
    try { $b = New-Object byte[] 65536; while (($n = $f.Read($b, 0, $b.Length)) -gt 0) { if ($Latin.GetString($b, 0, $n).Trim([char]0)) { return $false } }; $true } catch { $false } finally { $f.Dispose() }
}
function Test-Lacks($Folder) {   # is a file of the version not there, or empty though the author's is not?
    foreach ($e in $X.file) { $f = New-Object IO.FileInfo (Join-File $Folder $e.File); if (-not $f.Exists -or (-not $f.Length -and $e.Hash -ne 'e69de29bb2d1d6434b8b29ae775ad8c2e48c5391')) { return $true } }
    $false
}
function Find-Bases {   # for each folder that is not known yet: what does it have? One that gives no answer is left as it is today: sets Unasked, $false
    $careful = [bool]($X.waiting -and -not (Test-Due)); $all = $true; $G.Unsure = @()
    foreach ($d in $X.dir) {   # a file is missing or empty where nothing else is to be done: it comes again
        if (-not $X.gone -and $d.Was -eq 'ok' -and (Test-File "$($d.Path)\SKILL.md") -and -not (Test-Path -LiteralPath "$($d.Path)\.git") -and (Test-Lacks $d.Path)) { Set-HasVersion $d; $d.Was = 'new' }
    }
    foreach ($w in @($X.way)) {   # to give way, but nobody could compare it so far with the version that waited?
        if ($w.To -eq 'on' -or $w.Was -eq 'link' -or -not (Test-GivesWay $w.Path $w.To) -or -not (Test-WholeFolder $w.Path) -or (Test-PutOff $w.Path)) { continue }
        $like = Find-Like $w.Path -Careful:$careful
        if ($like) {
            if (Get-Base $w.Path) { Set-Base $w.Path }; $X.way = @($X.way | Where-Object { $_.Path -ne $w.Path }); $X.yes += @{ Was = $w.Was; Path = $w.Path }
            $X.dir = @($X.dir | Where-Object { $_.Path -ne $w.Path }) + @{ Was = 'new'; Path = $w.Path }; $X.other = @($X.other | Where-Object { $_.Path -ne $w.Path })
        } elseif ($null -eq $like) {
            $G.Unsure += $w.Path
            if (-not $G.Uncertain) { $all = $false } elseif (-not $careful) { Set-Wrong $w.Path $G.Uncertain }
        }
    }
    foreach ($d in @($X.dir)) {
        if ($d.Was -eq 'ok' -or (Get-Base $d.Path) -or (Test-Path -LiteralPath "$($d.Path)\.git")) { continue }
        if ($careful -and -not $X.version) { continue }   # there is nothing yet that could be put there
        if ($d.Was -eq 'add' -or -not (Test-File "$($d.Path)\SKILL.md")) { Set-Base $d.Path '0'; continue }
        if ($null -eq (Find-Base $d.Path -Careful:$careful)) { $all = $false; $X.dir = @($X.dir | Where-Object { $_.Path -ne $d.Path }) }
    }
    if (-not $all) { $X.Unasked = $true }
    $all
}
# Which version did somebody else put there? By SKILL.md alone nobody can tell: authors change scripts without touching it. So of the versions with
# this text the one is taken that has most files in common with the folder, the latest of equals. A file that does not fit is asked about by itself:
# whatever the author ever had there is an old version (into $X.old), the rest is the person's. $null: no answer, $false: nobody can tell while a version waits.
function Find-Base($Folder, [switch]$Careful) {
    Show-Busy "$($X.Skill): finding out which version you have"
    try { $texts = @(Get-Hashes "$Folder\SKILL.md") } catch { return $false }
    $c = @{ Folder = $Folder; Texts = $texts; Careful = $Careful; Its = @{}; Names = @(); Best = -1; Fits = @(); Lists = 0; Asked = @{}; Spans = @(); Rows = $null; AllRead = $false }
    $tree = Get-GhTree $Folder
    if ($tree) { $then = Get-List $tree ''; if ($null -eq $then) { return $null }; if ($then.Count) { Set-Base $Folder (Get-Version $then) 'edits' $then; return $true } }
    $bare = Test-Spoilt "$Folder\SKILL.md"   # then the other files have to tell
    foreach ($k in 'file', 'Now') {
        if (-not $X[$k] -or (-not $bare -and -not @($X[$k] | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $texts }))) { continue }
        Join-Fit $c $X[$k]
        if ($k -eq 'file') { if ($X.version_at) { $c.Spans += @{ From = $X.version_at; Folder = $X.path } } } elseif (-not $Careful -and $X.waiting_at) { $c.Spans += @{ From = $X.waiting_at; Folder = $X.there } }
    }
    if ($bare) {
        $old = Get-Before; if ($null -eq $old) { return $null }
        if ($old) { $c.Spans += @{ From = $old; Folder = $X.path } }
        if ($c.Best -lt 0) { Set-Base $Folder '-'; return $true }
    }
    if ($c.Best -lt 0) {
        $hit = Find-Proof $texts; if ($null -eq $hit) { return $null }
        if (-not $hit) {
            $hit = Find-Like $Folder -Careful:$Careful
            if ($null -eq $hit) { if (-not $G.Uncertain) { return $null }; if ($Careful) { return $false } }
            if (-not $hit) { Set-Base $Folder '-'; return $true }
            $c.Like = $true; $c.Texts = @($hit.Hash); $c.Rows = $G.Older.All
        }
        $more = Add-Spans $c; if (-not $more) { return $more }
        $s = $c.Spans[0]
        if (-not (Join-FitOf $c $s.From $s.Folder)) { return $null }
        if ($c.Best -lt 0 -and -not (Join-FitOf $c $hit.Commit $s.Folder)) { return $null }   # the commit after it has removed the skill, or moved it
        if ($c.Best -lt 0) { Set-Base $Folder '-'; return $true }
    }
    Add-Names $c $X.file; Add-Names $c $X.Now
    if (-not $bare -and (Test-Unnamed $c)) {   # the author may have taken a file away and left SKILL.md as it was: what was there when this text came?
        $rows = $c.Rows
        if (-not $rows) { if ($null -eq (Find-Proof $c.Texts)) { return $null }; $rows = $G.Past[(Get-PastKey)].All }
        $first = @($rows | Where-Object { $_.Hash -in $c.Texts })[0]
        if ($first) {
            $withText = Get-Version $c.Fits; $c.Lists++; $then = Get-List $first.Commit $first.Folder; if ($null -eq $then) { return $null }
            if ($then.Count) { Join-Fit $c $then; Add-Old $then; if ((Get-Version $then) -ne $withText -and (Test-Unnamed $c)) { $G.NotSure += $Folder } }   # one that came and went between the two
        }
    }
    while ($file = Get-OddOne $c) {
        $c.Asked[$file] = 1
        $ever = Test-AuthorEver $c $file; if ($null -eq $ever) { return $null }
        if (-not $ever -and $Careful) { return $false }   # a version that still waits may have had it so
        if ($ever -and $c.Lists -lt 5 -and -not (Join-FitOf $c $c.From $c.In)) { return $null }
    }
    # If SKILL.md is only like it, or damaged, and most of the other files were never so, the version is not found: perhaps the author has rewritten the history.
    if (($bare -or $c.Like) -and -not (Test-HalfFits $c $bare)) { Set-Base $Folder '-' } else { Set-Base $Folder (Get-Version $c.Fits) 'edits' $c.Fits }
    $true
}
function Test-HalfFits($C, $Bare) {   # were at least half of the files, each counted once, ever so? Only those count that tell something: not SKILL.md, damaged and very small ones. If there are none, SKILL.md decides, unless it is damaged (Bare)
    $known = Get-Known $C; $all = 0; $so = 0
    foreach ($f in $C.Names) {
        $p = Join-File $C.Folder $f; if ($f -ceq 'SKILL.md' -or '-' -in $C.Its[$f] -or (New-Object IO.FileInfo $p).Length -lt $Telling -or (Test-Spoilt $p)) { continue }
        $all++; if (@($C.Its[$f] | Where-Object { $known["$_ $f"] })) { $so++ }
    }
    if ($all) { $so * 2 -ge $all } else { -not $Bare }
}
function Test-Unnamed($C) {   # is there a file that no list read so far names?
    $skip = "$($C.Folder)\.git", "$($C.Folder)\.$Name"; $stack = @($C.Folder)
    while ($stack) {
        $at, $stack = $stack; $stack = @($stack | Where-Object { $_ })
        try { $files = [IO.Directory]::GetFiles($at); $folders = [IO.Directory]::GetDirectories($at) } catch { continue }   # what may not be read does not count
        foreach ($f in $files) { if ($f -notin $skip -and -not $C.Its.ContainsKey($f.Substring($C.Folder.Length + 1).Replace('\', '/'))) { return $true } }
        foreach ($d in $folders) { if ($d -notin $skip -and -not (Test-LinkAt $d)) { $stack += $d } }
    }
    $false
}
function Get-GhTree($Folder) {   # gh writes lines of its own into the file, so its hash is in no history, but these lines tell where it is from. The hash of its folder, '' if they do not have it; $null: it is not from this source
    if ("$(Get-Record $Folder 'github-repo')" -replace '^[^:]*://' -ne "$($X.host)/$($X.repo)" -or ("$(Get-Record $Folder 'github-path')" -split '/')[-1] -ne ($X.path -split '/')[-1]) { return $null }
    $tree = "$(Get-Record $Folder 'github-tree-sha')"; if ($tree -match '^[0-9a-f]+$') { $tree } else { '' }
}
function Add-Names($C, $List) {   # what the folder has under these names
    foreach ($e in $List) {
        if ($C.Its.ContainsKey($e.File)) { continue }
        $p = Join-File $C.Folder $e.File; $C.Its[$e.File] = @(if (Test-File $p) { try { Get-Hashes $p } catch { '-' } }); if ($C.Its[$e.File]) { $C.Names += $e.File }
    }
}
function Join-Fit($C, $List) {   # has the folder more in common with it than with those before? Then it is the one that fits
    Add-Names $C $List
    $n = @($List | Where-Object { $_.Hash -in $C.Its[$_.File] }).Count
    if ($n -gt $C.Best) { $C.Best = $n; $C.Fits = $List }
}
function Join-FitOf($C, $Commit, $Folder) { $C.Lists++; $then = Get-List $Commit $Folder; if ($null -eq $then) { return $false }; if ($then.Count) { Join-Fit $C $then }; $true }   # $false: no answer
function Get-Known($C) { $known = @{}; foreach ($e in @($C.Fits) + $X.file + $X.Now + $X.old) { $known["$($e.Hash) $($e.File)"] = 1 }; $known }
function Get-OddOne($C) {   # the first file that no version known so far had like that, and that nobody has asked about
    $known = Get-Known $C
    foreach ($f in $C.Names) { if (-not $C.Asked[$f] -and $f -cne 'SKILL.md' -and -not @($C.Its[$f] | Where-Object { $known["$_ $f"] }) -and -not (Test-Spoilt (Join-File $C.Folder $f))) { return $f } }
}
function Add-Spans($C) {   # the times at which SKILL.md had this text: for each folder that it was in then the last commit of such a time. $null: no answer, $false: the host does not tell what need not wait
    $past = $G.Past[(Get-PastKey)]; $rows = if ($C.Rows) { $C.Rows } else { $past.All }
    $since = Get-Before; if ($null -eq $since) { return $null }
    if (-not $since) { $since = $X.version_at }; if (-not $C.Careful -or (-not $since -and $X.host -ne 'github.com')) { $since = 'HEAD' }
    if (-not $since) { return $false }
    $newer = $null; $was = @{}
    foreach ($v in $rows) {
        if ($v.Hash -in $C.Texts -and -not $was["/$($v.Folder)"]) {
            $was["/$($v.Folder)"] = 1   # what still waits is not downloaded: the files are followed from before it
            if (-not @($C.Spans | Where-Object { $_.Folder -ceq $v.Folder })) { $C.Spans += @{ From = $(if ($newer -and -not ($C.Careful -and $newer.Young)) { "$($newer.Commit)%5E" } else { $since }); Folder = $v.Folder } }
        }
        $newer = $v
    }
    $true
}
function Test-AuthorEver($C, $File) {   # did the author ever have it as it is in the folder? Then it is an old version, and From and In say where the last one with it is. $null: no answer
    $n = 0
    while ($true) {
        for (; $n -lt $C.Spans.Count; $n++) {
            $s = $C.Spans[$n]; $start = $s.From; $newer = $null
            while ($start) {
                $changes = Get-History $start $(if ($s.Folder) { "$($s.Folder)/$File" } else { $File }); $rest = $G.Rest; if ($null -eq $changes) { return $null }
                $rows = Get-Versions $changes $s.Folder $File (Join-File $C.Folder $File); if ($null -eq $rows) { return $null }
                foreach ($v in $rows) {
                    if ($v.Hash -in $C.Its[$File]) {
                        $X.old += @($C.Its[$File] | ForEach-Object { @{ Hash = $_; File = $File } })
                        $C.From = if ($newer) { "$($newer.Commit)%5E" } else { $s.From }; $C.In = $s.Folder
                        return $true
                    }
                    $newer = $v
                }
                $start = if ($rest -ne $start) { $rest }
            }
        }
        # Not in this folder. Was the skill in another one before, with the same text?
        if ($C.AllRead) { return $false }
        $C.AllRead = $true
        if (-not $C.Rows) {
            if ($null -eq (Find-Proof $C.Texts)) { return $null }
            while ($true) { $more = Read-Further $G.Past[(Get-PastKey)] $C.Texts; if ($null -eq $more) { return $null } elseif (-not $more) { break } }
        }
        $more = Add-Spans $C; if ($null -eq $more) { return $null }
        if (-not $more -or $C.Spans.Count -le $n) { return $false }
    }
}

function Get-Plan($Folder, $List) {   # what is to be done there; SKILL.md comes last, when what it tells of is in place. An edit of the person's stays until the author changes the file, and so does a file of their own under a name that the author brings only now: see base
    $base = Get-Base $Folder; $known = Get-AuthorsFiles $List; $names = @{}; $had = @{}; $put = @(); $last = @(); $kept = @{}
    foreach ($e in $X.base_files) { if ($base -and $e.Version -eq $base.Version) { $had[$e.File] = $e.Hash } }
    foreach ($e in $List) {
        $names[$e.File] = 1; $p = Join-File $Folder $e.File
        if (Test-File $p) {
            if ((Get-FileBlob $p) -eq $e.Hash) { continue }
            $new = $base -and $base.Version -ne '-' -and -not $had[$e.File]
            if (($new -or $had[$e.File] -eq $e.Hash) -and $base.How -ne 'all' -and -not (Test-Authors $Folder $e.File $known)) { continue }
        }
        if ($had[$e.File] -eq $e.Hash) { $kept[$e.Hash] = $p }
        if ($e.File -ceq 'SKILL.md') { $last += $e } else { $put += $e }
    }
    $drop = @(foreach ($k in $known.Keys) {
        $hash, $file = $k -split ' ', 2; $p = Join-File $Folder $file
        if ("/$file/" -notmatch '/\.\./' -and -not $names[$file] -and (Test-File $p) -and -not (Test-LinkAt $p) -and -not (Test-Behind $Folder $file) -and (Test-Same $p $hash)) { $names[$file] = 1; @{ Hash = $hash; File = $file } }
    })
    @{ Put = $put + $last; Drop = $drop; Had = $kept }
}
function Get-AuthorsFiles($List) {   # whatever the author is known to have had: "hash file"
    $known = @{}; foreach ($e in @($X.old) + $X.base_files + $X.file + $List) { if ($e) { $known["$($e.Hash) $($e.File)"] = 1 } }; $known
}
function Test-Authors($Folder, $File, $Known) {   # may it be deleted there? Only what is exactly as the author once had it, or empty, or nothing but zeros; a folder, if there is nothing else in it
    $p = Join-File $Folder $File; if (Test-LinkAt $p) { return $false }
    if (Test-Folder $p) { foreach ($i in [IO.Directory]::GetFileSystemEntries($p)) { if (-not (Test-Authors $Folder "$File/$([IO.Path]::GetFileName($i))" $Known)) { return $false } }; return $true }
    (Test-Spoilt $p) -or [bool]@(try { Get-Hashes $p | Where-Object { $Known["$_ $File"] } } catch { })
}
function Test-Same($File, $Hash) { try { @(Get-Hashes $File) -contains $Hash } catch { $false } }
function Test-Behind($Folder, $File) {   # is there a link on the way to the file?
    $p = $File -replace '/', '\'
    while ($p = [IO.Path]::GetDirectoryName($p)) { if (Test-LinkAt "$Folder\$p") { return $true } }
    $false
}
function Set-Files($Folder, $Plan, $Got) {   # all that is new goes into the working folder first, and then the list of what is to be done; from there on Complete-Broken does it, now or at the next start. Returns why not
    $stage = "$Folder\.$Name"; if (-not $Plan.Put -and -not $Plan.Drop) { return '' }
    try {
        Remove-Folder $stage; [void][IO.Directory]::CreateDirectory($stage)
        $n = 0; $list = @(foreach ($e in $Plan.Drop) { $n++; "drop $($e.Hash) $($e.File)" }) + @(foreach ($e in $Plan.Put) { $n++; Write-Bytes "$stage\$n" $Got[$e.Hash]; "put $($e.Hash) $($e.File)" })
        Write-Bytes "$stage\part" $Utf8.GetBytes($list -join "`n"); [IO.File]::Move("$stage\part", "$stage\plan")
    } catch { $why = " cannot write there: $($_.Exception.GetBaseException().Message)"; try { Remove-Folder $stage } catch { }; return $why }
    Complete-Broken $Folder
}
function Complete-Broken($Folder) {   # does what the list in its working folder says, as far as it is not done; no host is asked. Without the list nothing had begun. Returns why not
    $stage = "$Folder\.$Name"; if (-not (Test-Folder $stage)) { return '' }
    Suspend-Break
    try {
        if (-not (Test-File "$stage\plan")) { Remove-Folder $stage; if (-not [IO.Directory]::GetFileSystemEntries($Folder)) { [IO.Directory]::Delete($Folder) }; return '' }
        $n = 0; $todo = @(foreach ($line in [IO.File]::ReadAllLines("$stage\plan")) { $n++; $what, $hash, $file = $line -split ' ', 3; if ($what -eq 'drop' -or (Test-File "$stage\$n")) { @{ What = $what; Hash = $hash; File = $file; From = "$stage\$n"; To = Join-File $Folder $file } } })
        $why = ''; foreach ($t in $todo) { $why = Get-Obstacle $Folder $t.File; if ($why) { break } }
        $goes = @(if (-not $why) { Get-WhatGoes $Folder $todo })
        if ($goes) { $why = Move-Out $Folder $goes }
        if ($why) { Remove-Folder $stage; return $why }
        foreach ($t in $todo) {
            $p = $t.To
            if ($t.What -eq 'drop') {
                if (-not (Test-Same $p $t.Hash)) { continue }   # it may have been edited since
                [IO.File]::Delete($p)
                while (($p = [IO.Path]::GetDirectoryName($p)) -ne $Folder -and -not [IO.Directory]::GetFileSystemEntries($p)) { [IO.Directory]::Delete($p) }
                continue
            }
            # What still stands in the way is the author's.
            while (($p = [IO.Path]::GetDirectoryName($p)) -ne $Folder) { if (Test-File $p) { [IO.File]::Delete($p) } }
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($t.To))
            Remove-Folder $t.To; Move-Over $t.From $t.To
        }
        Remove-Folder $stage; ''
    } catch { " cannot write there: $($_.Exception.GetBaseException().Message)" } finally { Resume-Break }
}
function Get-WhatGoes($Folder, $Todo) {   # what stands in the place of the files in its working folder and is not the author's now
    $known = Get-AuthorsFiles; $was = @{}
    foreach ($t in $Todo) {
        if ($t.What -eq 'drop') { continue }
        $f = $t.File; while (-not (Test-There (Join-File $Folder $f)) -and $f.Contains('/')) { $f = $f.Substring(0, $f.LastIndexOf('/')) }
        $p = Join-File $Folder $f; if ($was[$f] -or -not (Test-There $p) -or ($f -ne $t.File -and (Test-Folder $p))) { continue }
        $was[$f] = 1; if (-not (Test-Authors $Folder $f $known)) { $f }
    }
}
function Get-Obstacle($Folder, $File) {   # why nothing can be put there or taken away
    $shown = Get-Shown $File
    if (Test-Behind $Folder $File) { return "$shown is behind a link; put a folder in the place of the link, and it goes on" }
    $p = Join-File $Folder $File
    if ($p.Length -ge 260 -and (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -ErrorAction SilentlyContinue).LongPathsEnabled -ne 1) { return "the path of $shown is too long for this Windows" }
    if ((Test-File $p) -and -not (Test-LinkAt $p)) {
        try {
            if ([IO.File]::GetAttributes($p) -band [IO.FileAttributes]::ReadOnly) { [IO.File]::SetAttributes($p, 'Normal') }
            [IO.File]::Open($p, 'Open', 'ReadWrite', 'None').Dispose()
        } catch { return " $shown is in use by another program, or may not be changed" }
    }
}

# ---- What stands in the way is moved to the computer's folder for temporary files, and a note in the skill's folder says so ----
$NoteName = 'WHERE_ARE_MY_OLD_FILES.txt'; $AtNow = 'is now in '; $AllThere = 'all that was there'
function Get-AwayFor($Folder) {   # where the things of this folder go: one folder for each start and skill, in it one for each place
    if (-not $G.Away -or $G.Away.Skill -ne $X.Skill) { $G.Away = @{ Skill = $X.Skill; Path = "$AwayTo\$Name-$($X.Skill)-$(Get-Today)-$([IO.Path]::GetRandomFileName().Substring(0, 6))" } }
    $at = if ($Folder.StartsWith("$UserHome\", 'OrdinalIgnoreCase')) { $Folder.Substring($UserHome.Length + 1) } else { $Folder }
    $to = $first = "$($G.Away.Path)\$($at -replace '^\.+' -replace '[:\\]+\.*', '-' -replace '\s', '-')"   # without the dots, so that all of them look alike
    for ($n = 2; Test-There $to; $n++) { $to = "$first-$n" }
    $to
}
function Get-Things($Folder, $In = '') {   # whatever lies in it and is no folder, by its path from there; links are not followed
    foreach ($i in ([IO.DirectoryInfo]"$Folder\$In").GetFileSystemInfos()) { if ($i -isnot [IO.DirectoryInfo] -or (Test-Link $i)) { "$In$($i.Name)" } else { Get-Things $Folder "$In$($i.Name)\" } }
}
function Send-Away($From, $To) {   # whole, or not at all: then it throws
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($To))
    if (Test-File $From) { [IO.File]::Move($From, $To) }
    else {
        try { [IO.Directory]::Move($From, $To) } catch {
            if ([IO.Path]::GetPathRoot($From) -eq [IO.Path]::GetPathRoot($To) -and $_.Exception.GetBaseException().HResult -ne 0x80070011) { throw }
            # To another disk: it is copied, the copy is held against what is there, and only then that is deleted.
            try { Copy-Folder $From $To; if (-not (Test-Copied $From $To)) { throw 'the copy is not the same' } } catch { $why = $_; Remove-Folder $To; throw $why }
            foreach ($i in 1..5) { try { Remove-Folder $From; break } catch { if ($i -eq 5) { throw }; [Threading.Thread]::Sleep(1000) } }
        }
    }
    foreach ($f in @(if (Test-Folder $To) { Get-Things $To | ForEach-Object { "$To\$_" } } else { $To })) { try { [IO.File]::SetLastAccessTimeUtc($f, [DateTime]::UtcNow) } catch { } }   # the system clears by the last use: what is old already would be gone tomorrow
}
function Copy-Folder($From, $To) {
    [void][IO.Directory]::CreateDirectory($To)
    foreach ($i in ([IO.DirectoryInfo]$From).GetFileSystemInfos()) {
        $new = "$To\$($i.Name)"
        if (Test-Link $i) { [void](New-Item -ItemType $i.LinkType -Path $new -Target ([Management.Automation.WildcardPattern]::Escape(@($i.Target)[0])) -ErrorAction Stop) } elseif ($i -is [IO.DirectoryInfo]) { Copy-Folder $i.FullName $new } else { [IO.File]::Copy($i.FullName, $new) }
    }
}
function Test-Copied($From, $To) {
    $all = @(Get-Things $From | Sort-Object); if (($all -join '|') -cne (@(Get-Things $To | Sort-Object) -join '|')) { return $false }
    foreach ($f in $all) { if (-not (Test-LinkAt "$From\$f") -and ($(Get-FileBlob "$From\$f") -ne (Get-FileBlob "$To\$f") -or -not (Get-FileBlob "$To\$f"))) { return $false } }
    $true
}
function Move-Out($Folder, $Things) {   # all of them. First the note, so that nothing is ever moved without one. Returns why not: then all is as it was
    $note = "$Folder\$NoteName"; $was = if (Test-File $note) { [IO.File]::ReadAllBytes($note) }; $to = Get-AwayFor $Folder; $f = ''
    try {
        $names = Get-FirstTen @($Things | ForEach-Object { if ((Test-Folder (Join-File $Folder $_)) -and -not (Test-LinkAt (Join-File $Folder $_))) { Get-Things $Folder "$_\" } else { $_ } } | ForEach-Object { $_ -replace '\\', '/' } | Sort-Object)
        Write-Note $Folder $names $to
        foreach ($f in $Things) { Send-Away (Join-File $Folder $f) (Join-File $to $f) }
        $G.Moved += @{ Folder = $Folder; Names = $names; To = $to }; ''
    } catch {
        $why = " $(if ($f) { "$(Get-Shown $f) cannot be moved to $(Get-Short $AwayTo)" } else { 'cannot write there' }): $($_.Exception.GetBaseException().Message)"
        foreach ($f in $Things) { $a = Join-File $to $f; $b = Join-File $Folder $f; if ((Test-There $a) -and -not (Test-There $b)) { try { if (Test-File $a) { [IO.File]::Move($a, $b) } else { [IO.Directory]::Move($a, $b) } } catch { } } }
        try {
            if ((Test-Folder $to) -and @(Get-Things $to)) { return $why }   # something is there still, and the note says so
            if ($was) { Write-Bytes $note $was } else { [IO.File]::Delete($note) }
            Remove-Folder $to; [IO.Directory]::Delete($G.Away.Path)   # if nothing of another folder has gone there before
        } catch { }
        $why
    }
}
function Write-Note($Folder, $Names, $To, $In = "$Folder\.$Name") {   # what goes now, and to where, after what the note says already. In: a folder of ours where it is made
    $lines = @("Written by $Name, for the person whose computer this is. Nothing has to be done."
        "What stood in the way of the author's files was moved out of this folder, not deleted. It is in the computer's folder for temporary files, which the system may clear at any time: what is not there any more is gone. This note may be deleted.")
    foreach ($s in @(Get-StillAway $Folder) + @{ At = [DateTime]::Now.ToString('yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture); Names = $Names; To = $To }) { $lines += "$($s.At): $($s.Names)", "$AtNow$($s.To)" }
    Write-Bytes "$In\note" $Utf8.GetBytes(($lines -join "`r`n").Replace([char]31, ' ') + "`r`n"); Move-Over "$In\note" "$Folder\$NoteName"
}
function Get-StillAway($Folder) {   # what its note tells of and what is still there
    if (-not (Test-File "$Folder\$NoteName")) { return }
    $said = ''; foreach ($line in [IO.File]::ReadAllLines("$Folder\$NoteName")) {
        if (-not $line.StartsWith($AtNow)) { $said = $line; continue }
        $to = $line.Substring($AtNow.Length); $things = @(if (Test-Folder $to) { Get-Things $to }); if (-not $things) { continue }
        $at, $names = $said -split ': ', 2
        @{ At = $at; Names = $(if ($names -eq $AllThere) { $names } else { Get-FirstTen @($things -replace '\\', '/' | Sort-Object) }); To = $to }   # a break may have come before all of them had gone
    }
}
function Clear-Note($Folder) { try { if ((Test-File "$Folder\$NoteName") -and -not @(Get-StillAway $Folder)) { [IO.File]::Delete("$Folder\$NoteName") } } catch { } }   # is nothing that it tells of there any more?
function Get-MovedText($From, $Names, $To) { "Moved out of $(Get-Short $From): $Names. Now in $(Get-Unbroken $To), until the system clears it." }
function Show-Moved { foreach ($m in $G.Moved) { Get-MovedText $m.Folder $m.Names $m.To }; $G.Moved = @() }   # what this start has moved, once

function Switch-Skill($Folder, $Plan, $Got) {   # the skill there gives way as a whole: it is put aside, ours comes in its place, then it goes. Without Plan nothing comes. Returns why not
    $away = Get-Aside $Folder; $begun = Test-Path -LiteralPath $away
    if (-not $begun) {
        if (-not (Test-LinkAt $Folder) -and (Test-Path -LiteralPath "$Folder\.git")) {
            $why = Get-Unpushed $Folder; if (-not $why) { $why = Get-Tied $Folder }; if (-not $why) { $why = Get-Crowd $Folder $Plan }; if ($why) { return $why }
        }
        try { if (Test-Folder $Folder) { [IO.Directory]::Move($Folder, $away) } else { [IO.File]::Move($Folder, $away) } }
        catch {
            if (Test-LinkAt $Folder) { try { Remove-Link $Folder; $why = if ($Plan) { Set-Files $Folder $Plan $Got }; return $why } catch { } }   # one that leads nowhere cannot be moved
            return ' it cannot be replaced: nothing may be written there, or something is at work in this folder'
        }
    }
    Suspend-Break
    try {
        $why = if ($Plan) { Set-Files $Folder $Plan $Got }
        if (-not $why) { return Remove-Aside $Folder }
        if (-not $begun) { Remove-Folder $Folder; [IO.Directory]::Move($away, $Folder) }   # nothing but ours is there yet
        $why
    } catch { " cannot write there: $($_.Exception.GetBaseException().Message)" } finally { Resume-Break }
}
function Remove-Link($Path) { (Get-Item -LiteralPath $Path -Force).Delete() }   # itself, and nothing of what it leads to
function Get-Crowd($Clone, $Plan) {   # is a new file of the person's in the way of the version? Returns the reason to leave it alone, or nothing
    $new = Invoke-Git $Clone 'ls-files -o'; if ($new.Code) { return 'git gives no answer about this folder, so it is left as it is' }
    $files = @{}; $folders = @{}
    foreach ($f in $new.Out -split '\n') {
        if ($f -like '"*') { return 'there are new files with unusual names in this folder, so it is left as it is' }
        $f = $f.TrimEnd('/'); if ($f) { $files[$f] = 1; while ($f.Contains('/')) { $f = $f.Substring(0, $f.LastIndexOf('/')); $folders[$f] = 1 } }
    }
    foreach ($e in $Plan.Put) {
        $p = $e.File; $hit = $files[$p] -or $folders[$p]
        while (-not $hit -and $p.Contains('/')) { $p = $p.Substring(0, $p.LastIndexOf('/')); $hit = $files[$p] }
        if ($hit) { return "there is a new file of yours in the place of $(Get-Shown $e.File); move it elsewhere first" }
    }
}
function Remove-Aside($Folder) {   # deletes what was put aside for it. The new files of a clone come back first: they are nowhere else. Returns why not
    $away = Get-Aside $Folder
    if (Test-LinkAt $away) { Remove-Link $away; return }
    if (Test-Path -LiteralPath "$away\.git") {
        foreach ($way in @(if (Test-OnlyOurs $Folder) { 'ls-files -o --directory', 'ls-files -o' })) {   # they do not go into a skill that somebody has put there since; whole folders first, then what is in those that both have
            foreach ($f in (Invoke-Git $away $way).Out -split '\n') {
                $f = $f.TrimEnd('/'); if (-not $f) { continue }
                $from = Join-File $away $f; $to = Join-File $Folder $f; if ((Test-Path -LiteralPath $to) -or -not (Test-Path -LiteralPath $from)) { continue }
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
                if (Test-Folder $from) { [IO.Directory]::Move($from, $to) } else { [IO.File]::Move($from, $to) }
            }
        }
        $left = Invoke-Git $away 'ls-files -o'; if ($left.Code -or $left.Out.Trim()) { return "new files of yours are still in $(Get-Short $away)" }
        # Broken off from here on, it is not asked for new files any more.
        if (Test-Folder "$away\.git") { [IO.Directory]::Move("$away\.git", "$away\.$Name") } else { [IO.File]::Delete("$away\.git") }
    }
    try { Remove-Folder $away } catch { " what was there before could not be deleted: $(Get-Short $away)" }
}
function Invoke-Git($Folder, $Arguments, [switch]$Breakable, [switch]$Bytes) {   # asks this very folder's repository, whatever the environment says or lies above it. Git's index is left to the person's own git, and whether a file may be started is no edit. Breakable: a Ctrl+C may end it, even where nothing else may be broken off
    $i = New-Object Diagnostics.ProcessStartInfo 'git.exe', "-C `"$Folder`" --work-tree=. -c core.fileMode=false -c core.quotePath=false -c diff.renames=false $Arguments"
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardInput = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true
    $i.StandardOutputEncoding = $Utf8; $i.StandardErrorEncoding = $Utf8; $i.EnvironmentVariables['LC_ALL'] = 'C'; $i.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'; $i.EnvironmentVariables['GIT_ASKPASS'] = 'false'; $i.EnvironmentVariables['GIT_SSH_COMMAND'] = "$(if ($env:GIT_SSH_COMMAND) { $env:GIT_SSH_COMMAND } else { 'ssh' }) -oBatchMode=yes -oConnectTimeout=20"; $i.EnvironmentVariables['GIT_OPTIONAL_LOCKS'] = '0'
    foreach ($v in 'GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_COMMON_DIR', 'GIT_OBJECT_DIRECTORY') { $i.EnvironmentVariables.Remove($v) }
    $i.EnvironmentVariables['GIT_CEILING_DIRECTORIES'] = [IO.Path]::GetDirectoryName($Folder)
    try { $p = [Diagnostics.Process]::Start($i) } catch { return @{ Code = -1; Out = ''; Said = '' } }
    $p.StandardInput.Close(); $said = $p.StandardError.ReadToEndAsync(); $raw = New-Object IO.MemoryStream
    $out = if ($Bytes) { $p.StandardOutput.BaseStream.CopyToAsync($raw) } else { $p.StandardOutput.ReadToEndAsync() }
    try { while (-not $p.WaitForExit(200)) { if ($Breakable -and $G.Held -and (Test-Break)) { break } } } finally { $ErrorActionPreference = 'Continue'; if (-not $p.HasExited) { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null } }   # with its helpers: they would go on, and hold the folder. It complains of those that have just ended by themselves, and in 5.1 a complaint is thrown
    $p.WaitForExit()
    if ($Bytes) { $out.Wait(); return @{ Code = $p.ExitCode; Out = $raw.ToArray() } }
    @{ Code = $p.ExitCode; Out = $out.Result; Said = $said.Result }
}
function Get-GitLines($Clone, $Arguments) { @((Invoke-Git $Clone $Arguments).Out -split '\n' | Where-Object { $_ }) }
function Get-GitFile($Clone, $Kept) {   # where git keeps it; nothing if there is no answer
    $r = Invoke-Git $Clone "rev-parse --git-path $Kept"; if (-not $r.Code) { $f = $r.Out.Trim() -replace '/', '\'; if ([IO.Path]::IsPathRooted($f)) { $f } else { "$Clone\$f" } }
}
function Get-Unpushed($Clone, $Commit) {   # is there something in it that is nowhere else? An edit of a file that git knows, a commit, a stash; in its submodules too. New files do not count: they stay in any case. Whatever git cannot tell counts. Returns the reason to leave it alone, or nothing. Commit: one that is known to be published
    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { return 'git is not installed, so nobody can tell whether all in this folder is pushed, and it is left as it is' }
    $silent = 'git gives no answer about this folder, so it is left as it is'
    if ((Invoke-Git $Clone 'rev-parse -q --verify "HEAD^{commit}"').Code) { return $silent }
    $why = Get-Stuck $Clone; if ($why) { return $why }
    $edits = Invoke-Git $Clone 'status --porcelain --untracked-files=no --ignore-submodules=none'; $marked = Invoke-Git $Clone 'ls-files -v'
    if ($edits.Code -or $marked.Code) { return $silent }
    $why = 'there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first'
    # Of a file that git was told to pass over it does not say that it has been edited.
    foreach ($m in $marked.Out -split '\n') { if ($m -cmatch '^[a-zS] (.+)$' -and (Test-Path -LiteralPath (Join-File $Clone $Matches[1]))) { return $why } }
    if ($edits.Out -and -not (Test-Begun $Clone)) { return $why }
    if (Test-Alone $Clone $Commit) { return $why }
    $rows = @(Get-GitLines $Clone 'ls-files -s' | Where-Object { $_ -like '160000 *' })
    # The repository of a submodule that is not checked out now is in there too.
    $inThere = Get-GitFile $Clone 'modules'
    if ($inThere -and (Test-Folder $inThere)) {
        $parts = "$($rows | ForEach-Object { ($_ -split ' ')[1] })"
        foreach ($h in [IO.Directory]::GetFiles($inThere, 'HEAD', 'AllDirectories')) { $d = [IO.Path]::GetDirectoryName($h); if ((Test-Folder "$d\objects") -and (Test-Alone $d $parts)) { return $why } }
    }
    foreach ($m in $rows) {
        if ($m -match '^160000 (\w+) \d\t(.+)$') { $sub = Join-File $Clone $Matches[2]; if ((Test-Path -LiteralPath "$sub\.git") -and (Get-Unpushed $sub $Matches[1])) { return $why } }
    }
}
function Get-WereThere($Clone) {   # commits that are published, though no remote branch may have them now: what this program has brought, and what the remote branches had before, by their journals
    $log = Get-GitFile $Clone 'logs/HEAD'; $first = if ($log -and (Test-File $log)) { @([IO.File]::ReadAllLines($log))[0] }
    $log = Get-GitFile $Clone 'shallow'; $cut = @(if ($log -and (Test-File $log)) { [IO.File]::ReadAllLines($log) })
    "$(@(Get-Brought) + @(Get-Journal $Clone) + @(if ($first -match '^[0-9a-f]+ ([0-9a-f]+) .*\tclone: from ') { $Matches[1] }) + $cut | Select-Object -Unique)"   # a clone of one commit at a tag has no remote branch
}
function Get-Brought {   # the versions that this program has brought
    $at = $X.version_at; if (-not $at) { $at = try { [IO.File]::ReadAllLines("$Root\$($X.Skill)\state") | Where-Object { $_ -cmatch '^version_at ' } | ForEach-Object { $_.Substring(11) } } catch { } }
    @($at, ("$($X.changed)" -split '\.\.\.')[0]) | Where-Object { $_ -match '^[0-9a-f]{40,64}$' }
}
function Get-Journal($Clone, $Remote) {   # which commits its remote branches have had
    $j = Get-GitFile $Clone "logs/refs/remotes$(if ($Remote) { "/$Remote" })"
    $files = @(if ($j -and (Test-Folder $j)) { [IO.Directory]::GetFiles($j, '*', 'AllDirectories') } elseif ($j -and (Test-File $j)) { $j })
    if ($files) { $files | ForEach-Object { [IO.File]::ReadAllLines($_) } | ForEach-Object { ($_ -split ' ')[0, 1] } | Where-Object { $_ -match '^[0-9a-f]{40,64}$' -and $_ -notmatch '^0+$' } | Select-Object -Last 300 }
}
function Test-Ancestor($Clone, $First, $Then) { (Invoke-Git $Clone "merge-base --is-ancestor $First $Then").Code -eq 0 }   # does the history of the second have the first?
$Cannot = ' some of its files could not be replaced: another program is using them, or they may not be changed'
function Get-ByWhom($Clone, $Commit) {   # which files are not as in HEAD, and which of these, Persons, are not as in this commit either? $null: no answer
    if ((Invoke-Git $Clone "rev-parse -q --verify `"$Commit^{commit}`"").Code) { return }
    $names = @{}
    foreach ($k in @('edits', 'HEAD'), @('staged', '--cached HEAD'), @('differ', $Commit), @('stagedBy', "--cached $Commit")) {
        $r = Invoke-Git $Clone "diff --name-only $($k[1]) --"; if ($r.Code) { return }
        $names[$k[0]] = @($r.Out -split '\n' | Where-Object { $_ })
    }
    $staged = @($names.staged | Where-Object { $_ -cin $names.stagedBy }); $all = @($names.edits + $names.staged | Select-Object -Unique)
    $persons = @($all | Where-Object { $_ -cin $names.differ -or $_ -cin $staged })
    # Git deletes a file before it writes the new one: whoever ended it there has left nothing, or the beginning.
    if ((Invoke-Git $Clone "rev-parse -q --verify refs/$Name/$Commit").Code -eq 0) {
        $changes = @(Get-GitLines $Clone "diff --name-only HEAD $Commit"); $persons = @($persons | Where-Object { $_ -cnotin $changes -or $_ -cin $staged -or -not (Test-CutOff $Clone $Commit $_) })
    }
    @{ Edits = $all; Persons = $persons }
}
function Test-CutOff($Clone, $Commit, $File) {   # is it not there, or only the beginning of what the commit has?
    $q = Join-File $Clone $File; if (-not (Test-Path -LiteralPath $q) -and -not (Test-LinkAt $q)) { return $true }
    if (-not (Test-File $q) -or (Test-LinkAt $q) -or (Test-Behind $Clone $File)) { return $false }
    try { $is = [IO.File]::ReadAllBytes($q) } catch { return $false }
    if (-not $is.Length) { return $true }
    $whole = (Invoke-Git $Clone "cat-file --filters `"$($Commit):$File`"" -Bytes).Out; if ($whole.Length -lt $is.Length) { return $false }
    [BitConverter]::ToString($whole, 0, $is.Length) -ceq [BitConverter]::ToString($is)
}
function Test-Begun($Clone) {   # are the edits nothing but files that this program was putting there when it was broken off?
    $unknown = $null
    foreach ($c in @($X.version_at) + @(Get-BegunAt $Clone) | Where-Object { $_ }) {
        $who = Get-ByWhom $Clone $c; if (-not $who) { continue }
        $unknown = @($who.Persons | Where-Object { $null -eq $unknown -or $_ -cin $unknown }); if (-not $unknown.Count) { return $true }
    }
    $false
}
function Get-BegunAt($Clone) { Get-GitLines $Clone "for-each-ref --format=%(objectname) refs/$Name" }   # the versions that it was being brought to and has not come to. The clone itself remembers them: by then the state may know of a later one only
function Clear-Begun($Clone) { foreach ($r in @(Get-GitLines $Clone "for-each-ref --format=%(refname) refs/$Name")) { [void](Invoke-Git $Clone "update-ref -d $r") } }
function Undo-Begun($Clone) {   # files that another version had brought when it was broken off, there or on the way back, are again as in HEAD; else they would pass for the person's edits. Returns why not, if not all of them are
    foreach ($c in @(Get-BegunAt $Clone)) {
        $who = Get-ByWhom $Clone $c; if (-not $who) { continue }
        foreach ($f in $who.Edits) {
            if ($f -cin $who.Persons) { continue }
            if (-not (Test-SameAs $Clone $c $f) -and -not (Test-CutOff $Clone $c $f)) { continue }   # one that both have taken out of git is not named, though the person has kept their own
            [void](Invoke-Git $Clone "--literal-pathspecs reset -q HEAD -- `"$f`""); [void](Invoke-Git $Clone "--literal-pathspecs checkout -q -- `"$f`"")
            if ((Invoke-Git $Clone "--literal-pathspecs diff --quiet HEAD -- `"$f`"").Code) { return $Cannot }
        }
        foreach ($f in @(Get-GitLines $Clone "diff --name-only --diff-filter=A HEAD $c")) { if ((Test-SameAs $Clone $c $f) -or (Test-CutOff $Clone $c $f)) { try { [IO.File]::Delete((Join-File $Clone $f)) } catch { return $Cannot } } }
        [void](Invoke-Git $Clone "update-ref -d refs/$Name/$c")
    }
}
function Test-SameAs($Clone, $Commit, $File) {   # is this file there, and as in the commit?
    $q = Join-File $Clone $File
    (Test-File $q) -and -not (Test-LinkAt $q) -and -not (Test-Behind $Clone $File) -and (Invoke-Git $Clone "hash-object -- `"$File`"").Out -ceq (Invoke-Git $Clone "rev-parse `"$($Commit):$File`"").Out
}
function Test-Alone($Clone, $Known) {   # is there a stash in its repository, or a commit that no remote branch has? One on no branch may be only in another folder that works with it. Known: commits known to be published. No answer counts as yes
    if ((Invoke-Git $Clone 'rev-parse -q --verify refs/stash').Code -eq 0) { return $true }
    $heads = @(Get-GitLines $Clone 'worktree list --porcelain' | Where-Object { $_ -cmatch '^HEAD ' -and $_ -notmatch '^HEAD 0+$' } | ForEach-Object { $_.Substring(5) })
    $but = "$("$Known" -split ' ' | Where-Object { $_ } | ForEach-Object { "^$_" })"
    (Test-Unpublished $Clone anywhere "HEAD $heads --branches $but") -or (Test-TaggedHere $Clone $but)
}
function Test-TaggedHere($Clone, $But) {   # is there a commit that only a tag has, and none that its remotes have too? They are asked only then: the author may have deleted the branch of a release
    if (-not (Test-Unpublished $Clone anywhere "--tags $But")) { return $false }
    $loose = @{}; $theirs = @{}
    $r = Invoke-Git $Clone "rev-list --ignore-missing --tags $But --not --remotes $(Get-WereThere $Clone) --"; if ($r.Code) { return $true }
    foreach ($l in $r.Out -split '\n') { $loose[$l] = 1 }
    $r = Invoke-Git $Clone 'remote'; if ($r.Code) { return $true }
    foreach ($n in @($r.Out -split '\n' | Where-Object { $_ })) {
        $a = Invoke-Git $Clone "$FromRemote ls-remote --tags `"$n`"" -Breakable; if ($a.Code) { return $true }
        foreach ($l in $a.Out -split '\n') { $theirs[($l -split '\t')[0]] = 1 }
    }
    $r = Invoke-Git $Clone 'show-ref --tags -d'; if ($r.Code) { return $true }
    foreach ($l in @($r.Out -split '\n' | Where-Object { $_ })) { $c = ($l -split ' ')[0]; if ($loose[$c] -and -not $theirs[$c]) { return $true } }
    $false
}
$FromRemote = '-c credential.helper= -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60'   # for what needs the network: no window for a login, and an end to waiting
function Get-Tied($Clone) {   # are there other folders that live from its repository? Without it they would be dead. One on a drive that is not there now is locked. Returns the reason to leave it alone
    if (Test-Folder "$Clone\.git") {
        $others = @(Get-GitLines $Clone 'worktree list --porcelain' | Where-Object { $_ -cmatch '^(worktree|locked)\b' } | Select-Object -Skip 1 | Where-Object { $_ -clike 'locked*' -or (Test-Folder $_.Substring(9)) })
        if ($others) { 'other folders work with the repository in this one (git worktree), so it is left as it is until those are gone' }
    }
}
function Get-Stuck($Clone) {   # is git at work there, did it leave its lock, or is something of the person's half done? Returns what to say
    $lock = Get-GitFile $Clone 'index.lock'
    if ($lock -and (Test-Path -LiteralPath $lock)) { "git is at work in this folder, or was broken off there; if no git is running, delete $(Get-Short $lock)"; return }
    foreach ($k in 'MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD', 'BISECT_LOG', 'rebase-merge', 'rebase-apply') {
        $f = Get-GitFile $Clone $k; if ($f -and (Test-Path -LiteralPath $f)) { 'a merge, rebase or the like is not finished in this folder, so it is left as it is; finish it or break it off first'; return }
    }
}
function Get-ChangedByBoth($Clone) {   # a file that the version changes and the person has edited in another way, or may have: of one that git was told to pass over it would not say so, and would write over it
    $new = @(Get-GitLines $Clone "diff --name-only HEAD $($X.version_at)"); $differ = @(Get-GitLines $Clone "diff --name-only $($X.version_at)")
    $marked = @(Get-GitLines $Clone 'ls-files -v' | Where-Object { $_ -cmatch '^[a-zS] .' } | ForEach-Object { $_.Substring(2) })
    @(@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $differ }) + $marked | Where-Object { $_ -and $_ -cin $new -and ((Test-Path -LiteralPath (Join-File $Clone $_)) -or (Test-LinkAt (Join-File $Clone $_))) })[0]
}
function Test-Ahead($Clone) {   # is there more of the source in it than the version that is to come? It never goes back
    if (-not (Test-Ancestor $Clone $X.version_at 'HEAD')) { return $false }
    foreach ($r in @($X.waiting_at) + @(Get-RemotesThere $Clone | ForEach-Object { "`"refs/remotes/$_/$($X.Branch)`"" }) | Where-Object { $_ }) {
        $both = Invoke-Git $Clone "merge-base HEAD $r"; if (-not $both.Code -and -not (Test-Ancestor $Clone $both.Out.Trim() $X.version_at)) { return $true }
    }
    $false
}
function Update-Clone($Folder, [switch]$Gives) {   # a clone belongs to git: it brings the version, and what the person has edited stays, or it is refused. Gives: an address was given, so commits of the person's that are pushed somewhere are left for the version. Returns why not
    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { return Get-Unpushed $Folder }
    $at = $X.version_at
    # A clone is whole at any moment of this, so this one may be broken off.
    if ((Invoke-Git $Folder "$FromRemote fetch -q $Web$($X.host)/$($X.repo).git $at" -Breakable).Code) { return ' git could not fetch the new version' }
    $rows = @((Invoke-Git $Folder "ls-tree -r -z $at").Out -split "`0" | Where-Object { $_ -match '^(\d+) \w+ (\w+)\t([\s\S]*)$' } | ForEach-Object { @{ Mode = $Matches[1]; Hash = $Matches[2]; File = $Matches[3] } })
    [Array]::Sort([string[]]@($rows | ForEach-Object { $_.File }), $rows, [StringComparer]::Ordinal)
    if ((Get-Version $rows) -ne $X.version) { return ' git has fetched something else than the version expected' }
    $leaves = $Gives -and (Test-Unpublished $Folder source HEAD) -and -not (Test-Unpublished $Folder anywhere HEAD)
    if ($leaves -and (Test-Ahead $Folder)) { return ' you have pulled a version there that still waits, so it is left as it is until then' }
    if ($leaves -or -not (Test-Ancestor $Folder $at 'HEAD')) {   # else it has this version, or a person has pulled a later one
        $why = Get-Stuck $Folder; if (-not $why) { $why = Undo-Begun $Folder }; if ($why) { return $why }
        $from = (Invoke-Git $Folder 'rev-parse HEAD').Out.Trim(); $branch = (Invoke-Git $Folder 'symbolic-ref -q --short HEAD').Out.Trim(); $toBranch = $branch
        if (-not (Test-Ancestor $Folder 'HEAD' $at)) {
            if (-not $leaves) {
                if (Test-Unpublished $Folder source HEAD) { return "it has commits that are not in $(Get-Shown $X.Branch) of $(Get-Label), so it is left as it is; merge the new version into them, or give the address of the skill to go over to its version, once all that is yours is pushed" }
                # The author has rewritten the history. Which of the two is later only the dates can tell, and it never goes back.
                $when = { param($Of) [long](Invoke-Git $Folder "log --no-show-signature -1 --format=%ct $Of").Out }
                if ((& $when 'HEAD') -gt (& $when $at)) { return }
            }
            if ($branch -cne $X.Branch) { $toBranch = '' }   # another branch of the person's stays where it is
        }
        $f = Get-ChangedByBoth $Folder; if ($f) { return "you have changed $(Get-Shown $f) in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash" }
        # All or nothing: else a file that could not be replaced would pass for one that the person has edited.
        [void](Invoke-Git $Folder "update-ref refs/$Name/$at $at")
        $why = Set-Commit $Folder $at $toBranch; if ($why) { [void](Invoke-Git $Folder "update-ref refs/$Name/$from $from"); if (-not (Set-Commit $Folder $from $branch)) { Clear-Begun $Folder }; return $why }
    } elseif (@(Get-BegunAt $Folder)) { $why = Get-Stuck $Folder; if (-not $why) { $why = Undo-Begun $Folder }; if ($why) { return $why } }
    Clear-Begun $Folder
    # Its own remote branch goes on to the version too, as with git pull, or its git would call what we have brought not pushed.
    if ($X.Branch) {
        foreach ($r in @(Get-RemotesThere $Folder)) {
            $ref = "refs/remotes/$r/$($X.Branch)"
            if ((Invoke-Git $Folder "rev-parse -q --verify `"$ref`"").Code -eq 0 -and -not (Test-Ancestor $Folder $at "`"$ref`"")) { [void](Invoke-Git $Folder "update-ref --create-reflog -m $Name `"$ref`" $at") }
        }
    }
}
function Set-Commit($Clone, $At, $Branch) {   # goes to this commit. What the person has edited or added stays, and where that is not possible it is refused. Returns why not
    $others = @(Get-GitLines $Clone "diff --name-only HEAD $At"); $tracked = @(Get-GitLines $Clone 'ls-files')
    $dropped = @(Get-GitLines $Clone "diff --name-only --diff-filter=D HEAD $At" | Where-Object { $_ -cin $tracked })   # one that the person has taken out of git themselves stays
    # What is of that commit already, because it was broken off, is no obstacle for git once it is in its index.
    $there = @(@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $others }) + @(Get-GitLines $Clone "diff --name-only --diff-filter=A HEAD $At") | Select-Object -Unique | Where-Object { Test-SameAs $Clone $At $_ })
    foreach ($f in $there) { [void](Invoke-Git $Clone "--literal-pathspecs reset -q $At -- `"$f`"") }
    $r = Invoke-Git $Clone "checkout -q --no-overwrite-ignore $(if ($Branch) { '-B "{0}"' -f $Branch } else { '--detach' }) $At"
    if ($r.Code) {
        foreach ($f in $there) { [void](Invoke-Git $Clone "--literal-pathspecs reset -q -- `"$f`"") }
        # Its own words: only git knows what was in its way.
        $all = ''; $n = 0
        foreach ($l in $r.Said -split '\r?\n' | Where-Object { $_ -and $_ -notlike 'Aborting*' }) {
            if ($l[0] -eq "`t") { if (++$n -lt 6) { $all += "$(if ($n -gt 1) { ', ' } else { ' ' })$($l.Substring(1))" }; continue }
            if ($n -gt 5) { $all += " and $($n - 5) more" }
            $all += "$(if ($n) { '. ' } elseif ($all) { ' ' })$($l -creplace '^[a-z]*: ')"; $n = 0
        }
        return "git cannot put the new version there: $($all -replace '[\x00-\x1f\x7f]' -replace '[. ]+$')"
    }
    # Git says that all went well even if it could not replace a file or delete it.
    if (@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $others }) -or @($dropped | Where-Object { (Invoke-Git $Clone "--literal-pathspecs ls-files -o -- `"$_`"").Out })) {
        $Cannot
    }
}
function Get-RemotesThere($Clone) {   # those of its remotes that are the source
    foreach ($r in @(Get-GitLines $Clone 'remote')) {
        $keep = $X.Clone(); $mine = $false
        try { Read-Address (Get-AsPage (Invoke-Git $Clone "config remote.$r.url").Out.Trim()); $mine = "$($X.host) $($X.repo)" -eq "$($keep.host) $($keep.repo)" } catch { } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
        if ($mine) { $r }
    }
}
function Get-SourceHas($Clone) {   # what the source has published for everybody: what its main branch has or had, under the name of today or of when it was cloned, and what this program has brought. Another branch is not what a version comes from
    foreach ($r in @(Get-RemotesThere $Clone)) {
        $was = (Invoke-Git $Clone "symbolic-ref -q --short `"refs/remotes/$r/HEAD`"").Out.Trim(); if ($was) { $was = $was.Substring($r.Length + 1) }
        foreach ($b in @($X.Branch, $was | Where-Object { $_ } | Select-Object -Unique)) {
            $tip = Invoke-Git $Clone "rev-parse -q --verify `"refs/remotes/$r/$b`""; if (-not $tip.Code) { $tip.Out.Trim(); Get-Journal $Clone "$r/$b" }
        }
    }
    Get-Brought
}
function Test-Unpublished($Clone, $Where, $Revisions) {   # has one of these a commit that the source does not have, or that is not known to be anywhere else? Where: source or anywhere. No answer counts as yes
    $has = if ($Where -eq 'source') { "$(@(Get-SourceHas $Clone))" } else { "--remotes $(Get-WereThere $Clone)" }
    $r = Invoke-Git $Clone "rev-list --ignore-missing -n 1 $Revisions --not $has --"   # "--": in the repository of a submodule HEAD is a file too
    [bool]($r.Code -or $r.Out.Trim())
}

function Update-Self($Today, $File) {   # the program itself, by the same steps. File: the state of the skill whose run this is
    [void](Read-State $Itself)
    if ($X.day -eq $Today -or -not (Lock-Folder $Itself)) { return }
    try {
        $X.host = 'github.com'; $X.repo = "$Owner/$Name"; $X.id = $Number; $X.path = ''; $X.days = $Wait
        if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { $X.Commit = '' } else { return } }
        if ($X.Commit -ne $X.head -or (Test-Due)) {
            if (-not (Get-About -Known)) { return }
            $list = Get-Moment ''
            if ($null -eq $list) { return }
            $v = "$(@($list | Where-Object { $_.File -ceq "$Name.ps1" } | ForEach-Object { $_.Hash })[0])"
            $X.head = $X.Commit
            if (-not $v -or $v -eq (Get-FileBlob $Self)) { $X.waiting = '' }
            else { if ($v -ne $X.waiting) { $X.waiting = $v; $X.seen = $X.HostNow; $X.refused = '' }; $X.waiting_at = $X.Commit }
        }
        if (Test-Due) {
            $r = Send-One (Get-Raw $X.waiting_at "$Name.ps1")
            if (-not $r -or (Get-Blob $r.Bytes) -ne $X.waiting) { return }
            if (-not (Test-File $File)) { return }   # turned off, and the program perhaps deleted
            if ((Get-Number $r.Bytes) -ge $Version) { Install-Program $r.Bytes; $X.waiting = '' } else { $X.refused = '1' }
        }
        if (Test-File $File) { $X.day = $Today; Save-State -First }
    } finally { Unlock-Folder }
}
function Get-Number([byte[]]$Bytes) {   # the version of a program; nothing if it is none, or not a whole one
    $text = $Utf8.GetString($Bytes); $errors = $null
    if ($text -cnotmatch "(?m)^\`$Version = '(\d{1,5}\.\d{1,5}\.\d{1,5})'\r?`$") { return }
    $n = [version]$Matches[1]
    [void][Management.Automation.Language.Parser]::ParseInput($text, [ref]$null, [ref]$errors)
    if (-not $errors) { $n }
}
function Install-Program([byte[]]$Bytes) { [void][IO.Directory]::CreateDirectory($Itself); Write-Bytes "$Self.$PID" $Bytes; Move-Over "$Self.$PID" $Self }

# ---- The scheduler ----
function Get-TaskName($Skill) { "$Name.$Skill.$env:USERNAME" }   # task names are shared by all users of the machine
function Register-Task {   # at login and at noon
    $system = [Environment]::SystemDirectory
    # conhost --headless: without it a console window flashes at every start.
    $action = New-ScheduledTaskAction -Execute "$system\conhost.exe" -Argument "--headless `"$Shell`" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$Self`" run $($X.Skill)"
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $logon = New-ScheduledTaskTrigger -AtLogOn -User $user
    $logon.Delay = "PT$(20 * @(Get-TurnedOn | Where-Object { $_ -ne $X.Skill }).Count)S"   # not all at once: each start costs a second of the processor
    $daily = New-ScheduledTaskTrigger -Daily -At '12:00' -RandomDelay (New-TimeSpan -Minutes 15)
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Hours 2)
    $who = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    [void](Register-ScheduledTask -TaskName (Get-TaskName $X.Skill) -Action $action -Trigger $logon, $daily -Settings $settings -Principal $who -Description "Keeps the agent skill $($X.Skill) up to date" -Force)
}
function Unregister-Task($Skill) {
    if (Get-ScheduledTask -TaskName (Get-TaskName $Skill) -ErrorAction SilentlyContinue) { Unregister-ScheduledTask -TaskName (Get-TaskName $Skill) -Confirm:$false }
}
function Test-Off($Skill) {   # will the scheduler not start it? If it cannot be asked, nothing is claimed. Get-ScheduledTask would take half a second
    try {
        if (-not $G.Tasks) { $s = New-Object -ComObject Schedule.Service; $s.Connect(); $G.Tasks = $s.GetFolder('\') }
        -not $G.Tasks.GetTask((Get-TaskName $Skill)).Enabled
    } catch { $_.Exception.GetBaseException().HResult -eq 0x80070002 }   # there is none
}

# ---- Commands ----
function Test-Machine {   # whatever a silent run needs is checked before anything is installed: later nobody would see an error
    if ([Environment]::OSVersion.Version.Build -lt 17763) { throw 'Windows 10 version 1809 or newer is needed. Nothing was installed.' }
    foreach ($scope in 'MachinePolicy', 'UserPolicy') {
        if ((Get-ExecutionPolicy -Scope $scope) -in 'Restricted', 'AllSigned') { throw 'a policy forbids scripts on this machine. Nothing was installed.' }
    }
    if ((Get-Service Schedule -ErrorAction SilentlyContinue).Status -ne 'Running') { throw 'Task Scheduler is not running. Nothing was installed.' }
}
function Invoke-Run($Skill) {   # what the scheduler calls
    $folder = Join-Path $Root $Skill; $file = Join-Path $folder 'state'; $today = Get-Today
    if (-not (Test-File $file)) { if (Test-File "$folder\leaving") { [void](Remove-Skill $Skill) }; return }
    if ([IO.File]::ReadAllLines($file) -ccontains "day $today") { return }
    $G.Exit = 1
    try { Update-Self $today $file } catch { }
    foreach ($pause in @(0) + $Pauses) {
        # Nothing is locked while it waits: a person may turn the skill off or change its settings.
        if ($pause) { Start-Sleep -Seconds $pause }
        if (-not (Test-File $file) -or -not (Lock-Folder $folder)) { $G.Exit = 0; return }
        try {
            if (-not (Read-State $folder) -or $X.day -eq $today) { $G.Exit = 0; return }
            if ($X.task -ne $Task) { Register-Task; $X.task = $Task; Save-State }
            $G.Trees.Clear(); $G.Past.Clear(); $G.Before.Clear(); $G.Repos.Clear(); $G.BranchBorn.Clear(); $G.Pushes.Clear(); $G.Older = $null   # what was read a while ago
            Clear-Wish; foreach ($d in $X.dir) { [void](Complete-Broken $d.Path) }   # what was broken off comes to its end, whether the host answers or not
            if ((Update-Knowledge) -and (& { [void](Find-Bases); Update-Copies }) -and -not $X.Unasked) {
                $G.Exit = 0
                if ($X.missing -and $X.HostNow - [long]$X.missing -ge 30 * $Day) { Move-Over $file "$folder\leaving"; Unregister-Task $Skill; return }
                $X.day = $today; Save-State; return
            }
            $X.error = Get-WhyNot; Save-State
        } catch {
            if (Test-Gone) { return }
            $X.error = $_.Exception.GetBaseException().Message; Save-State
        } finally {
            Unlock-Folder
            if (-not (Test-File $file)) { Remove-Rest $folder }
        }
    }
}
function Remove-Rest($Folder) {   # of a skill that was removed while it was being updated
    try { Remove-Folder $Folder; if ((Test-Folder $Root) -and -not [IO.Directory]::GetFileSystemEntries($Root)) { [IO.Directory]::Delete($Root) } } catch { }
}
function Stop-NoAnswer { $G.Refusal = @{ Host = $X.host; Limit = $G.Limit }; throw "$(Get-WhyNot). Nothing was changed." }   # whoever turns on several skills looks there
function Get-BegunWays { $X.way | Where-Object { Test-Path -LiteralPath (Get-Aside $_.Path) } }   # the agreement that a folder may give way was for the source of that time. For another one only what has begun is left
function Get-BegunAdds($Begun) {   # the folders that a broken off start has begun; in one that was still to give way lies the other skill
    $not = @($X.way | Where-Object { $_.Path -notin @($Begun | ForEach-Object { $_.Path }) } | ForEach-Object { $_.Path }); $X.dir | Where-Object { $_.Was -eq 'add' -and $_.Path -notin $not }
}
function Switch-Source($To, $Folder, $Days) {   # the state at hand is of another source, or there is none: begins one of the new source. Returns the files of the old one, sets UntilNow
    $until = ''; $page = ''; $adds = @(); $ways = @(); $base = @(); $baseFiles = @()
    if ($X.host) {
        $until = Get-Label; $was = $X.path; if ($X.head) { $X.path = $X.there }   # where it is now, though that version may still wait
        $page = Get-WayBack "$folder\SKILL.md"; $X.path = $was
    }
    $earlier = @($X.file)
    if ($G.Replacing -and $X.host) {   # its folders go over to the new source, and its days stay
        $days = $X.days; $earlier += $X.old
        if ($until -eq (Get-Label $to)) { $until = "$(Get-SourceInFull)$(if ($X.id -and $to.id -and $X.id -ne $to.id) { ', another repository, which has this name no longer' })" }
        $ways = @(Get-BegunWays); $adds = @(Get-BegunAdds $ways); $over = @(Get-OursSoFar $folder); $G.Agreed = @(@($G.Agreed) + $over | Select-Object -Unique)
        # What this program has put there it knows by its list: only that goes, and what the person has beside it stays.
        $G.Gives = @($G.Gives | Where-Object { $_.Path -notin $over })
        $base = $X.base; $baseFiles = $X.base_files
    }
    [void](Read-State "$folder\none"); $X.Folder = $folder; $X.Skill = $to.Skill; $X.dir = $adds; $X.way = $ways; $X.base = $base; $X.base_files = $baseFiles
    foreach ($k in 'host', 'repo', 'path', 'id') { $X[$k] = "$($to[$k])" }
    $X.days = $days
    if ($page -and $page -eq (Get-Page $X)) { $page = '' }   # the repository has another name now, and this one is somebody else's
    $X.UntilNow = $until; $X.UntilPage = $page; $earlier
}
function Stop-NoneThere {   # none of the copies is from the source: says whose they are, and ends
    foreach ($o in $X.other) {
        Write-Out -Bad $(if ($o.Was -eq 'link') { "$(Get-Unbroken $o.Path) is a link to where somebody develops the skill." }
            else { "$(Get-Unbroken $o.Path) is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there." })
    }
    if ($X.Unasked) { Stop-NoAnswer }
    if (-not $X.other) { throw "$($X.Skill) is in no folder of a known program: install it first. Nothing was changed." }
    throw "none of the copies of $($X.Skill) is from $(Get-Label). Nothing was changed."
}
function Add-Superfluous($Folder) {   # names what is in it and not in the version, whole folders by their own name: a file of an older version cannot be told from one that the person or the skill has saved, a login for example
    $files = @{}; $folders = @{ '' = 1 }; foreach ($e in $X.file) { $f = $e.File; $files[$f] = 1; while ($f.Contains('/')) { $f = $f.Substring(0, $f.LastIndexOf('/')); $folders[$f] = 1 } }
    $look = { param($In) foreach ($i in [IO.Directory]::GetFileSystemEntries((Join-File $Folder $In))) {
        $f = "$(if ($In) { "$In/" })$([IO.Path]::GetFileName($i))"; if ($f -in '.git', ".$Name", $NoteName -or $files[$f]) { continue }
        if (-not (Test-Folder $i) -or (Test-LinkAt $i)) { $f } elseif ($folders[$f]) { & $look $f } elseif (-not (Test-Empty $i)) { "$f/" }
    } }
    $more = @(& $look '')
    if ($more) { $G.Odd += "In $(Get-Short $Folder), but not in this version: $(Get-FirstTen $more). Perhaps left over from an older one, perhaps something that you or the skill have saved there: delete only what you know to be left over." }
}
function Enable-Skill {   # Skill, host, repo, path, Ref and id are set in $X
    $to = $X.Clone(); $folder = Join-Path $Root $to.Skill; $held = $false; $locked = $false
    try {
        [void][IO.Directory]::CreateDirectory($folder)
        if (-not (Wait-Lock $folder)) { throw "$($to.Skill) is being updated right now. Try again in a few minutes." }
        $locked = $true; $earlier = @(); $wasOn = $false; $days = $Wait; $before = try { [IO.File]::ReadAllBytes("$folder\state") } catch { }
        if ((Read-State $folder) -and "$($X.host) $($X.repo)" -eq "$($to.host) $($to.repo)" -and (-not $G.Replacing -or -not $to.id -or $X.id -eq $to.id)) {
            $days = $X.days
            $wasOn = $to.path -in $X.path, $X.there
            if (-not $wasOn) {   # is it the address of before it was moved?
                $then = Get-Moment $to.path
                if ($null -eq $then -and -not $G.Cut) { Stop-NoAnswer }
                $wasOn = $null -ne $then -and -not (Test-Skill $then)
            }
        }
        $had = $X.version; if ($wasOn) { Clear-Wish }
        if (-not $wasOn) {
            $earlier = Switch-Source $to $folder $days
        }
        $X.Adding = $true; $X.WasOn = $wasOn; $X.UntilNow = "$($X.UntilNow)"; $until = $X.UntilNow; $X.Given = "$($to.path)"; $X.Created = $to.Created; $X.head = ''; $X.touched = ''
        if ("$($G.Days)") { $X.days = $G.Days }
        if ($G.Replacing) { $new = @($G.Gives | ForEach-Object { $_.Path }); $X.way = @($X.way | Where-Object { $_.Path -notin $new }) + $G.Gives }   # what is agreed to now takes the place of what was before
        foreach ($d in $G.Agreed) { $X.yes += @{ Was = @(Get-Hashes "$d\SKILL.md")[0]; Path = $d } }
        # What is missing in a copy or was damaged is put right.
        $md = "$(@($X.file | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { $_.Hash })[0])"
        foreach ($d in $X.dir) { if ($d.Was -eq 'ok' -and (Test-File "$($d.Path)\SKILL.md") -and (-not (Test-Path -LiteralPath "$($d.Path)\.git") -or (Test-Same "$($d.Path)\SKILL.md" $md))) { Set-HasVersion $d; $d.Was = 'new' } }
        if (-not ($X.id -and $X.Created) -and -not (Get-About -Known)) {
            if ($G.Code -eq 404) {
                if ($X.id) { $X.id = ''; if (Get-About) { throw "the repository that $($X.Skill) is from has the name $($X.repo) no longer: another one on $($X.host) has it now. Nothing was changed." }; if ($G.Code -ne 404) { Stop-NoAnswer } }
                throw "there is no public repository $($X.repo) on $($X.host). Nothing was changed."
            }
            Stop-NoAnswer
        }
        if (-not (Update-Knowledge)) { Stop-NoAnswer }
        $in = if ($X.path) { ", folder $(Get-Shown $X.path)" }
        if ($X.gone) { throw "there is no such skill at $(Get-Label)$($in): $($X.gone). Nothing was changed." }
        if ($X.refused -like '*no SKILL.md') { throw "the folder $(if ($X.path) { Get-Shown $X.path } else { 'of the repository' }) at $(Get-Label) has no SKILL.md, so it is no skill. Nothing was changed." }
        if (-not $X.dir) {
            if ($wasOn -and -not $X.Unasked) { $X.days = $days; Save-State }   # so that status does not call it up to date
            Stop-NoneThere
        }
        Add-Old @($earlier | Where-Object { $_.File -cne 'SKILL.md' })   # of the source it had until now. By its SKILL.md the next run would take a copy for ours that is left alone now
        $fresh = $G.Into -and -not $wasOn -and ($command -eq 'install' -or -not $G.FromThere)   # to be installed at once. If the skill is on already, the new folder gets what the others have, and what waits goes on waiting
        if ($X.waiting -and ($fresh -or $X.waiting -eq $had -or (-not $X.version -and (Test-OldEnough)))) { $X.seen = 0 }   # had: it was installed before, from another folder
        # All that the network is needed for comes before anything is written down: so far a Ctrl+C changes nothing.
        Show-Busy "$($X.Skill): downloading the latest version"
        $G.NotSure = @(); if (-not (Find-Bases) -and ($G.Into -or -not $X.dir)) { Stop-NoAnswer }
        if ($G.Repair) { foreach ($p in @($G.Into | ForEach-Object { Get-RealPath "$_\$($X.Skill)" }) + $G.Agreed) { $b = Get-Base $p; if ($b) { $b.How = 'all' } else { Set-Base $p '?' 'all' } } }   # there edited files too are replaced by the author's
        $unfit = "$($X.refused)"; $late = ''; $got = @{}; if ($X.dir -and $X.Now -and (Test-Due)) { $got = Get-Ready $X.Now $X.waiting_at $X.there; $late = $unfit = "$($X.refused)" } elseif ($X.version) { $X.refused = ''; $got = Get-Ready $X.file $X.version_at $X.path -New; $late = "$($X.refused)" }
        if ($G.Into) { if ($null -eq $got) { Stop-NoAnswer }; $why = if ($late) { $late } elseif ($fresh) { $unfit }; if ($why) { throw "the latest version cannot be installed: $why. Nothing was changed." } }
        $X.refused = $unfit   # of the version that waits
        Show-Busy "$($X.Skill): turning updates on"
        $X.task = $Task
        if (-not (Test-File $Self)) { throw 'the program was deleted meanwhile. Nothing was changed.' }
        if (-not (Test-File "$folder\SKILL.md")) { try { [IO.File]::Copy("$($X.dir[0].Path)\SKILL.md", "$folder\SKILL.md") } catch { } }
        Suspend-Break; $held = $true
        Save-State -First
        try { Register-Task } catch {
            if ($until -and $G.Replacing) { [IO.File]::WriteAllBytes("$folder\state.was", $before); Move-Over "$folder\state.was" "$folder\state"; throw "the scheduler refused the task. $($X.Skill) stays as it was, from $until." }
            [IO.File]::Delete("$folder\state"); Unregister-Task $X.Skill; throw "the scheduler refused the task. $($X.Skill) is not kept up to date." }
        Set-InPlace
        if ($null -eq $got -or -not (Update-Copies) -or $X.Unasked) { $X.error = Get-WhyNot; Save-State }
        if (-not $X.error) { $X.day = Get-Today; Save-State }
        foreach ($d in @(@($G.Agreed) + $G.NotSure | Where-Object { $_ } | Sort-Object -Unique)) { if (@($X.dir | Where-Object { $_.Path -eq $d -and $_.Was -eq 'ok' })) { Add-Superfluous $d } }
        foreach ($d in $X.dir) {
            if ($d.Was -ne 'ok' -or (Test-Path -LiteralPath "$($d.Path)\.git")) { continue }
            $G.Odd += @(Get-Unlike $d.Path)
        }
        $G.Odd += @(Show-Moved)
    } finally { if ($held) { Resume-Break }; Unlock-Folder; if ($locked -and -not (Test-File "$folder\state")) { try { Remove-Folder $folder } catch { } } }
}
$NotAs = 'these files are not as the author has them'
function Get-Unlike($Folder) {   # names the files there that are not as in the version. No host is asked, and whether one was edited or damaged nobody can tell
    $odd = @(); $bad = @()
    foreach ($e in $X.file) {
        $p = Join-File $Folder $e.File
        if (-not (Test-File $p) -or (Test-Spoilt $p $e.Hash)) { $bad += $e.File } elseif (-not (Test-Same $p $e.Hash)) { $odd += $e.File }
    }
    if ($bad) { "In $(Get-Short $Folder) these files are missing or empty: $(Get-FirstTen $bad). To have them again: $(Get-How add $X.Skill)" }
    if ($odd) {
        $page = $X.Clone(); $page.path = $X.there
        "In $(Get-Short $Folder) $NotAs, edited or damaged: $(Get-FirstTen $odd). They stay until the author changes them; to have the author's now: $(Get-How install (Get-Page $page) @(Get-ProgramsWith $Folder)[0])"
    }
}
function Get-FirstTen($Names) { "$(@($Names | Select-Object -First 10 | ForEach-Object { Get-Shown $_ }) -join ', ')$(if (@($Names).Count -gt 10) { " and $(@($Names).Count - 10) more" })" }
function Add-LetsGo($Folder) {   # it lies in one of the known folders, or a link leads there from one: into $G.Gives. Of a link only the link goes, and that is told
    foreach ($p in Get-Places $X.Skill) {
        if ((Get-RealPath $p.At) -ne $Folder) { continue }
        $w = @{ To = 'in'; Was = 'link'; Path = "$(Get-RealPath ([IO.Path]::GetDirectoryName($p.At)))\$($X.Skill)" }
        if (Test-LinkAt $p.At) { if ($w.Path -notin @($G.WasThere | Where-Object { $_.Led } | ForEach-Object { $_.Folder })) { $G.WasThere += @{ Folder = $w.Path; Led = $Folder } } }
        else { $w.Was = @(Get-Hashes "$Folder\SKILL.md")[0]; $w.Path = $Folder }
        if (-not @($G.Gives | Where-Object { $_.To -eq 'in' -and $_.Was -eq $w.Was -and $_.Path -eq $w.Path })) { $G.Gives += $w }
    }
}
function Get-OursSoFar($Folder) {   # the folders of the state at hand that still have the skill of its source, as we put it there or with a few changes; the clones among them, and links to a folder elsewhere, into $G.Gives
    $places = @(Get-Folders | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" })
    foreach ($d in $X.dir) {
        if (-not (Test-File "$($d.Path)\SKILL.md")) { continue }
        Set-HasVersion $d
        $h = try { @(Get-Hashes "$($d.Path)\SKILL.md") } catch { continue }
        if (Test-Path -LiteralPath "$($d.Path)\.git") {
            if ($d.Was -ne 'add' -and -not (Get-Unpushed $d.Path) -and -not (Get-Tied $d.Path)) { Add-LetsGo $d.Path }
            continue
        }
        if (@(@($X.file) + $X.old | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h }) -or (Test-Alike "$Folder\SKILL.md" "$($d.Path)\SKILL.md")) {
            # A link that waits to give way is written down by its own path.
            if ($d.Path -in $places -and -not (Test-LinkAt $d.Path)) { $d.Path } else { Add-LetsGo (Get-RealPath $d.Path) }
        }
    }
}
function Get-ProgramsWith($Folders) {   # the names of the programs whose copies of the skill lie in these folders
    @(@{ Name = $Universal; Folder = $Common }) + @(Get-Programs) | Where-Object { $_.Folder -and (Test-Folder "$($_.Folder)\$($X.Skill)") -and (Get-RealPath "$($_.Folder)\$($X.Skill)") -in $Folders } | ForEach-Object { $_.Name } | Select-Object -Unique
}
function Test-OldEnough {   # by the host's own log, were the files the same when the wait would have begun?
    if ([int]$X.days -eq 0) { return $true }
    if (-not (Test-Older $X.Created $X.days)) { return $false }
    $old = Get-Before
    if (-not $old) { return $false }
    if ($old -eq $X.Commit) { return $true }
    # When the whole repository was asked for, for the search, one request more serves all its skills.
    if ($G.Trees.ContainsKey("$($X.host)/$($X.repo)@HEAD")) { [void](Get-List $old '') }
    foreach ($p in @($X.there, $X.path | Select-Object -Unique)) {   # it may have been moved since
        $then = Get-List $old $p
        if ($then -and (Get-Version $then) -eq $X.waiting) { return $true }
    }
    $false
}
function Get-Outcome {   # what a person wants to know about a skill, in a line
    if ($X.gone) { "$($X.gone); your copies stay as they are" }
    elseif (Test-Off $X.Skill) { "its task in the scheduler is switched off or gone, so nothing is updated; to turn it on again: $(Get-How add $X.Skill)" }
    elseif ($X.error -like '!*') { "not finished: $($X.error.Substring(1))" }
    elseif ($X.error) { "not finished, it will be tried again by itself: $($X.error)" }
    elseif ($X.missing) { "$(if ($X.other) { 'none of its copies can be updated' } else { 'it is in no folder' }) now; after a month this turns itself off" }
    elseif ($X.waiting -and $X.refused) { "the latest version cannot be installed: $($X.refused); waiting for the next one" }
    elseif ($X.waiting -and "$($X.seen)" -eq '0') { 'not finished, it will be tried again by itself: it was broken off' }
    elseif ($X.waiting -and (Get-Now) -ge (Get-WaitEnd)) { 'a new version has waited long enough and comes at the next check' }
    elseif ($X.waiting) { "a new version waits until $(Get-Text (Get-WaitEnd) 'yyyy-MM-dd HH:mm')" }
    elseif (@($X.dir | Where-Object { $_.Was -ne 'ok' })) { 'not finished, it will be tried again by itself: it was broken off' }
    else { 'up to date' }
}
function Get-Standing { $o = Get-Outcome; "$(Get-Capital $(if ($o -eq 'up to date') { "the latest version is installed$(if (@($G.Odd) -match $NotAs) { ', but not all its files are the author''s' })" } else { $o }))." }   # the same as a sentence
function Set-InPlace {   # the first skill is on: the program stays, and gets its name
    Remove-Folder "$Itself\fresh"
    $new = Write-Starters $Bin
    # The PATH that new windows get. What only this process has may come from a profile of PowerShell, which cmd does not read.
    $old = Get-UserPath; $all = "$old;$((Get-ItemProperty $MachineKey -ErrorAction SilentlyContinue).Path)"
    if (-not $new -or (Test-InPath $all $Bin)) { return }   # only with new starters: whoever takes the entry out does not get it back
    if ((Test-InPath $all $HomeBin) -and -not (Get-ForeignStarters)) { try { [void](Write-Starters $HomeBin); $G.NewName = $true; return } catch { } }
    Set-UserPath $(if ($old) { $old.TrimEnd(';') + ";$PathEntry" } else { $PathEntry }); $G.NewName = $true
}
function Write-NewName {   # said once, when the first skill has been turned on and this window does not know the name yet
    if ($G.NewName -and (Get-How) -ne $Name) { Write-Out "In a new terminal window this program is called by its name: $Name" }
    $G.NewName = $false
}
function Get-Starter($File) {   # the text of ours at this place; if it is ever changed, Test-Starter has to know the earlier one too. "(goto)" ends the file before the program starts, so it may be deleted meanwhile
    $atHome = [IO.Path]::GetDirectoryName($File) -eq $HomeBin
    if ($File -like '*.cmd') { return "@(goto) 2>nul & `"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe`" -NoProfile -ExecutionPolicy Bypass -File `"%~dp0..\$(if ($atHome) { "..\.$Name\" }).program\$Name.ps1`" %*`r`n" }
    (@('#!/bin/sh'
        'command -v cygpath >/dev/null || { echo "NAME: this one is for Windows. In WSL install the one for Linux." >&2; exit 1; }'   # Windows's PATH is seen there too
        'exec "$SYSTEMROOT/System32/WindowsPowerShell/v1.0/powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "PLACE/.program/NAME.ps1")" "$@"'
        # Git Bash follows a link before it goes up: from ~/.local/bin, which may be one, the way goes by the home folder.
        '') -join "`n").Replace('PLACE', $(if ($atHome) { '$USERPROFILE/.NAME' } else { '$(dirname "$0")/..' })).Replace('NAME', $Name)
}
function Write-Starters($Folder) {   # both or none; $true if there is a new one
    [void][IO.Directory]::CreateDirectory($Folder); $made = @()
    try {
        foreach ($f in "$Folder\$Name.cmd", "$Folder\$Name") { if (-not (Test-File $f)) { $made += $f; [IO.File]::WriteAllText($f, (Get-Starter $f)) } }
    } catch { foreach ($f in $made) { try { [IO.File]::Delete($f) } catch { } }; throw }
    [bool]$made
}
function Test-Starter($File) { try { [IO.File]::ReadAllText($File) -ceq (Get-Starter $File) } catch { $false } }   # is it one of ours? One that a person has written or changed is theirs
function Get-ForeignStarters { try { [IO.Directory]::GetFiles($HomeBin) | Where-Object { $n = [IO.Path]::GetFileName($_); ($n -eq $Name -or $n -like "$Name.*") -and -not (Test-Starter $_) } } catch { } }   # somebody else's of our name, which must not be touched, and may win over ours
function Test-InPath($Paths, $Folder) {   # with variables, quotes, slashes of the other kind and one at the end
    foreach ($p in "$Paths" -split ';') { if ([Environment]::ExpandEnvironmentVariables($p).Trim(' "').Replace('/', '\').TrimEnd('\') -eq $Folder) { return $true } }
    $false
}
function Get-UserPath { "$((Get-Item $EnvKey -ErrorAction SilentlyContinue | ForEach-Object { $_.GetValue('Path', '', 'DoNotExpandEnvironmentNames') }))" }
function Set-UserPath($Value) {
    if (-not (Test-Path $EnvKey)) { [void](New-Item $EnvKey -Force) }
    if ($Value) { Set-ItemProperty $EnvKey Path $Value -Type ExpandString } else { Remove-ItemProperty $EnvKey Path }
    [Environment]::SetEnvironmentVariable("$Name-none", $null, 'User')   # tells the running programs that something has changed
}
function Get-TurnedOn { if (Test-Folder $Root) { foreach ($d in [IO.Directory]::GetDirectories($Root)) { if (Test-File "$d\state") { $n = [IO.Path]::GetFileName($d); if ($n -ne '.program') { $n } } } } }

function Test-Reach {   # is the repository there and open? Sets Branch too. $false: says in $G.Wrong why not
    if (Get-Refs) { return $true }
    $G.Wrong = if ($G.Code -in 401, 404) { "the repository $(Get-Label) was not found, or it is closed" } else { Get-WhyNot }
    $false
}
function Set-PathOfRef {   # the folder that the address names, into path. $false: it cannot be followed, says in $G.Wrong why
    $r = "$($X.Ref)/"
    if ($r.StartsWith("$($X.Branch)/", 'Ordinal')) { $r = $r.Substring($X.Branch.Length) } elseif ($r.StartsWith('HEAD/', 'Ordinal')) { $r = $r.Substring(4) }
    else { $G.Wrong = "this address is of another branch or of one commit, and only the main branch, $($X.Branch), is followed"; return $false }
    $X.path = ($r.TrimEnd('/') -creplace '/SKILL\.md$').Trim('/')
    $true
}
function Get-TooMany { "$(Get-Label) has too many files to look through: give the address of the skill's own folder" }
function Get-FoldersIn($List) { @($List | Where-Object { $_.File -cmatch '^(?:(.*)/)?SKILL\.md$' } | ForEach-Object { "$($Matches[1])" }) }   # those of skills
function Stop-Unchanged($Why) { throw "$Why. Nothing was changed." }
function Stop-NotInstalled($Skill, $Address, $Into) { throw "$Skill is in no folder of a known program. Nothing was changed. To install it and keep it up to date: $(Get-How install $Address @Into)" }
function Get-WrittenName($Skill) { [IO.Path]::GetFileName((Get-Item -LiteralPath (Get-Places $Skill | Where-Object { Test-File "$($_.At)\SKILL.md" } | Select-Object -First 1).At).FullName) }   # as its folder has it
function Find-OtherName($Now) {   # a skill may be installed under another name than its folder has: looks for the same file, now or ever. Sets Skill
    foreach ($s in Get-Skills) {
        if (-not (Test-Name $s)) { continue }
        $X.Skill = $s; $h = @(Get-Hashes "$(Get-Copy $s)\SKILL.md")
        if (@($Now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h }) -or (Find-Proof $h)) { return $true }
    }
    $X.Skill = ''; $false
}
function Find-Given {   # the skill in hand at an address that a person has pasted: this very one, by what is in it, then by its name, and never another. Sets path. $false: says in $G.Wrong why not
    if (-not (Test-Reach)) { return $false }
    $in = ''; if ($X.Ref) { if (-not (Set-PathOfRef)) { return $false }; $in = $X.path }
    $all = Get-Moment ''
    if ($null -eq $all) {
        if (-not $G.Cut) { $G.Wrong = Get-WhyNot; return $false } elseif (-not $in) { $G.Wrong = Get-TooMany; return $false }
        $all = Get-List 'HEAD' $in
        if ($null -eq $all) { $G.Wrong = if ($G.Cut) { Get-TooMany } else { Get-WhyNot }; return $false }
        $all = @($all | ForEach-Object { @{ Mode = $_.Mode; Hash = $_.Hash; File = "$in/$($_.File)" } })
    } elseif (-not $all.Count) { $G.Wrong = Get-WhyNot; return $false }
    $G.Wrong = "$(Get-Label)$(if ($in) { ", folder $(Get-Shown $in)," }) has no skill $($X.Skill)"
    if ($in) { $all = @($all | Where-Object { $_.File.StartsWith("$in/", 'Ordinal') }) }
    $wanted = @(Get-Hashes "$(Get-Copy $X.Skill)\SKILL.md"); $top = ($X.repo -split '/')[-1]
    # The same file in a folder of its name; the same file; a folder of its name, the very one of the address first; any other.
    $rows = @(foreach ($e in $all) {
        if ($e.File -cnotmatch '^(?:(.*)/)?SKILL\.md$') { continue }
        $d = "$($Matches[1])"; $named = $(if ($d) { ($d -split '/')[-1] } else { $top }) -eq $X.Skill
        [pscustomobject]@{ Rank = $(if ($e.Hash -in $wanted) { 2 - $named } elseif (-not $named) { 5 } elseif ($d -ceq $in) { 3 } else { 4 }); Length = $d.Length; Folder = $d }
    }) | Sort-Object Rank, Length, Folder
    $rows = @($rows); if (-not $rows) { return $false }
    $best = $rows[0].Rank; $X.path = $rows[0].Folder
    if ($best -lt 4) { return $true }
    $both = @($rows | Where-Object { $_.Rank -eq $best } | ForEach-Object { $_.Folder })
    if ($best -eq 4 -and $both.Count -eq 1) { return $true }
    # Which of them has ever had this text?
    if ($best -eq 4 -or $both.Count -le 5) {
        foreach ($d in @($both | Select-Object -First 5)) {
            $X.path = $d; $proof = Find-Proof $wanted
            if ($null -eq $proof) { $G.Wrong = Get-WhyNot; return $false } elseif ($proof) { return $true }
        }
    }
    if ($best -eq 5) {   # the folder may have another name than the skill
        $both = Find-ByName $all; if ($null -eq $both) { $G.Wrong = Get-WhyNot; return $false }
        if (-not $both.Count) { return $false }
    }
    if ($both.Count -gt 1) { $G.Wrong = "$(Get-Label) has $($X.Skill) in several folders: $(@($both | ForEach-Object { Get-Shown $_ }) -join ', '). Paste the address of one of them"; return $false }
    $X.path = $both[0]; $true
}
function New-Skill($Skill) { [void](Read-State (Join-Path $Root '.none')); $X.Skill = $Skill }
function Clear-Address { $G.Replacing = $false; $G.Repair = $false; $G.FromThere = $false; $G.Everywhere = $false; $G.Latest = $null; foreach ($k in 'Agreed', 'Into', 'Gives', 'WasThere', 'Notes', 'Odd') { $G[$k] = @() } }   # the skill in hand is taken without one: nothing gives way
function Start-Skill($Skill) { New-Skill $Skill; Clear-Address }
function Test-On($Skill) { Test-File "$Root\$Skill\state" }
function Add-One($What) {   # an address or a name
    Start-Skill ''
    if ($What -match '://') {
        Read-Address $What; foreach ($s in @(Get-TurnedOn)) { Restore-Skill $s }   # a folder put aside is not found by its name
        Set-NewName
        switch (Find-WhereItLies) {
            'silent' { Stop-Unchanged (Get-WhyNot) }
            'nowhere' { Write-Out -Bad $G.Taken; Stop-Unchanged "$($X.Skill) cannot be kept up to date from $(Get-Label)" }
        }
    }
    else {
        if (-not (Test-Name $What)) { Stop-Unchanged "$What is neither the name of a skill nor an address, which begins with https://" }
        $skill = @(Get-Skills | Where-Object { $_ -eq $What })[0]
        if (-not $skill) { Restore-Skill $What; $skill = @(Get-Skills | Where-Object { $_ -eq $What })[0] }   # broken off half way it has no SKILL.md
        if (-not $skill) {
            if ((Test-On $What) -and (Lock-Folder "$Root\$What")) {   # so that status does not call it up to date
                try { [void](Read-State "$Root\$What"); $X.dir = @(); if (-not $X.missing) { $X.missing = "$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" }; Save-State } finally { Unlock-Folder }
            }
            Stop-NotInstalled $What '<address of its page>' @()
        }
        Start-Skill $skill
        if (Test-On $skill) { [void](Read-State "$Root\$skill") }
        else {
            $found = Find-Source
            if ($null -eq $found) { Stop-Unchanged (Get-WhyNot) }
            if (-not $found) { throw "$(if ($X.Elsewhere) { "$(Get-Foreign), so it cannot be kept up to date. " } else { "$((Get-Unknown) -join "`r`n")`r`n" })Nothing was changed." }
        }
    }
    Enable-Skill; Write-Result; Assert-NotBroken
    if ($X.error -and -not @($X.dir | Where-Object { $_.Was -eq 'ok' })) { $G.Exit = 1; return }   # as with install
    Write-Out "To see how it goes: $(Get-How status)"; Write-NewName
}
function Get-SourceInFull { "$(Get-Label)$(if ($X.path) { ", folder $(Get-Shown $X.path)" })" }
function Write-Result {   # what a command says when a skill is on
    Write-Out "$($X.Skill) is kept up to date from $(Get-Label)$(if ($X.there -ne $X.Given) { ", now in $(if ($X.there) { "folder $(Get-Shown $X.there)" } else { 'the root of the repository' })" }). $(Get-Standing)"
    Write-Before; $rest = @($G.Notes) + $G.Odd; if ($rest) { Write-Out $rest }; Write-LeftAlone
}
function Write-LeftAlone($Indent) {
    $going = @($X.way | ForEach-Object { Get-RealPath $_.Path })   # what is about to give way is not left alone
    foreach ($o in $X.other) {
        if ($o.Path -in $going) { continue }
        $why = if ($o.Was -ne 'link' -and (Test-Path -LiteralPath "$($o.Path)\.git") -and ($G.Replacing -or -not (Get-Command git.exe -ErrorAction SilentlyContinue) -or @(Get-RemotesThere $o.Path))) { $w = Get-Unpushed $o.Path; if (-not $w -and $G.Replacing) { $w = Get-Tied $o.Path }; $w }
        Write-Out "${Indent}Left alone: $(Get-Short $o.Path)$(if ($why) { ". $(Get-Capital $why)" } elseif ($o.Was -eq 'link') { ', a link to where somebody develops the skill' } else { ', another skill of the same name or one changed by hand' })."
    }
    if ($X.UntilNow -and -not $G.Replacing -and @($X.other | Where-Object { $_.Was -ne 'link' })) { Write-Out "${Indent}Until now $($X.Skill) was kept up to date from $($X.UntilNow). It can have one source only, so what is from there is not updated any more." }
}

# ---- Installing a new skill ----
function Install-Skill {   # install: the address is $target, the names of programs $programs
    Start-Skill ''; $G.Replacing = $true; $G.Repair = $true   # the address is the truth: whatever is in the folders of the programs named gives way to it
    $G.Meant = @(Find-Programs $programs)
    $none = @($G.Meant | Where-Object { $_ -like '`? *' } | ForEach-Object { $_.Substring(2) })
    if ($none) { throw "there is no program $($none -join ', '). $(Get-OnThisComputer)`r`nNothing was changed." }
    if ($toAll) { $G.Meant += @(Get-Installable | ForEach-Object { $_.Name }); $G.Everywhere = $true }
    Read-Address $target
    Show-Busy 'Checking the address'; Set-NewName; Restore-Skill $X.Skill
    $some = @(Get-Example); $span = @(if ("$($G.Days)") { '--safe-days', $G.Days })
    $example = Get-How install (Get-AsGiven) @some @span
    if ($G.Meant) {
        Set-Targets; if (-not (Test-Targets)) { Stop-Unchanged (Get-WhyNot) }
        $G.Agreed = $G.Strange; if (-not $G.Free) { Write-Out -Bad $G.Taken; Stop-Unchanged "$($X.Skill) was not installed" }
    } elseif (-not $G.Asking) {
        throw "where to install $($X.Skill)? Name the programs in the command, or start it in a terminal. $(Get-OnThisComputer)`r`nFor example: $example`r`nTo install it into all of them write --all in place of the names. Nothing was changed."
    } elseif (-not (Read-Where $example)) { return }
    if ($G.Asking) { if (-not (Start-Updates 'Write-Places')) { $G.Exit = 1 } }
    else { Enable-Skill; $well = Write-Places; Assert-NotBroken; if ($well) { Write-Out "To see how it goes: $(Get-How status)" } else { $G.Exit = 1 } }
    if (-not $G.Exit) { Write-NewName }
}
function Get-OnThisComputer { (@('On this computer there are:') + @(Get-Installable | ForEach-Object { if ($_.Name -eq $Universal) { '  {0,-13} {1}' -f $Universal, (Get-WhatUniversalIs) } else { "  $($_.Name)" } })) -join "`r`n" }
function Get-WhatUniversalIs { "the folder ~\$($Shared -replace '/', '\'): Codex, Cline and dozens of other programs read it" }
function Get-Example {   # programs of this computer, in the order that teaches how to write them: one word after Universal, so that it does not read as a part of the next name; then the last one with a blank in its name
    $here = @(Get-Installable | ForEach-Object { $_.Name })
    $here[0]; $here | Select-Object -Skip 1 | Where-Object { $_ -notlike '* *' } | Select-Object -First 1; $here | Select-Object -Skip 1 | Where-Object { $_ -like '* *' } | Select-Object -Last 1
}
function Set-NewName {   # the skill at the address, by one way for add and install: sets path and Skill. What may have to wait is not looked at
    if (-not (Test-Reach)) { Stop-Unchanged $G.Wrong }
    $X.path = ''; if ($X.Ref -and -not (Set-PathOfRef)) { Stop-Unchanged $G.Wrong }
    $now = Get-List 'HEAD' $X.path
    if ($null -eq $now) { Stop-Unchanged $(if ($G.Cut) { Get-TooMany } else { Get-WhyNot }) }
    if (-not (Test-Skill $now) -and (Test-ByFolder $now)) { return }   # the address of before it was moved
    if (-not $now.Count) { Stop-Unchanged "there is no folder $(Get-Shown $X.path) at $(Get-Label)" }
    if (-not (Test-Skill $now)) {   # the page of a whole collection, perhaps of one skill
        $names = @(Get-FoldersIn $now)
        if (-not $names) { Stop-Unchanged "the folder $(if ($X.path) { Get-Shown $X.path } else { 'of the repository' }) at $(Get-Label) has no SKILL.md, so it is no skill" }
        if ($command -eq 'add' -and $names.Count -gt 1) {   # the one that is installed
            $mine = @(Get-Skills); $both = @($names | Where-Object { ($_ -split '/')[-1] -in $mine }); if ($both.Count -eq 1) { $names = $both }
        }
        if ($names.Count -gt 1) { Stop-Unchanged "there is not one skill there, but $($names.Count): $(@($names | Select-Object -First 20 | ForEach-Object { Get-Shown $_ }) -join ', '). Give the address of the skill's own folder" }
        $X.path = (@($X.path, $names[0]) -ne '') -join '/'
        $now = Get-List 'HEAD' $X.path; if (-not $now) { Stop-Unchanged (Get-WhyNot) }
    }
    # One that is on from there has a name already, and its latest version may have to wait.
    $s = Get-OnFrom; if ($null -eq $s) { Stop-Unchanged (Get-WhyNot) }; if ($s) { $X.Skill = $s; return }
    $path = $X.path; $tail = if ($path) { ($path -split '/')[-1] } else { ($X.repo -split '/')[-1] }
    if ($command -eq 'add') {   # a copy from there waits for its versions too: it is looked for by what is known of it
        if ((Test-ByFolder $now) -or (Find-OtherName $now)) { return }; $X.path = $path
    } else { $refused = Get-Unfit $now; if ($refused) { Stop-Unchanged "this skill cannot be installed: $refused" } }
    # Nothing is from there, so it is about to be installed: its latest version may be looked at.
    $called = "$(Get-InnerName (Get-TextOfIt))"; if (-not (Test-Name $called)) { $called = $tail }
    if (-not (Test-Name $called)) { Stop-Unchanged "the name $(Get-Shown $called) has characters that are not allowed" }
    if (Get-Copy $called) { $X.Skill = Get-WrittenName $called }
    elseif ($command -eq 'install') { if (-not (Find-OtherName $now)) { $X.path = $path; $X.Skill = $called } }
    elseif ((Test-Name $tail) -and (Get-Copy $tail)) { $X.Skill = Get-WrittenName $tail }
    else { Stop-NotInstalled $called (Get-AsGiven) @(Get-Example) }
}
function Get-TextOfIt {   # the latest SKILL.md, also kept to know by it an edited copy
    $r = Send-One (Get-Raw $X.Commit (Get-FileIn $X.path)); if (-not $r) { Stop-Unchanged (Get-WhyNot) }
    $G.Latest = @{ Lines = $Utf8.GetString($r.Bytes) -split '\r?\n' }
    , $r.Bytes
}
function Test-ByFolder($Now) {   # for add: is there a copy from there under the name of the folder at the address? Sets Skill
    $tail = if ($X.path) { ($X.path -split '/')[-1] } else { ($X.repo -split '/')[-1] }
    if ($command -eq 'add' -and (Test-Name $tail) -and (Get-Copy $tail)) {
        $X.Skill = Get-WrittenName $tail; $X.Now = @($Now); if (Test-OnFromHere) { return $true }
        $h = @(Get-Hashes "$(Get-Copy $tail)\SKILL.md"); if (@($Now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h })) { return $true }
        switch (Test-Copies) { 'some' { return $true } 'silent' { Stop-Unchanged (Get-WhyNot) } }
    }
    $X.Skill = ''; $false
}
function Test-OnFromHere {   # is the skill in hand on, from the source in hand?
    $keep = $X.Clone()
    try { (Read-State "$Root\$($keep.Skill)") -and "$($X.host) $($X.repo)" -eq "$($keep.host) $($keep.repo)" -and (-not $keep.id -or $X.id -eq $keep.id) } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
}
function Get-OnFrom {   # the skill that is on from this very folder; '' if there is none, $null: no answer
    $keep = $X.Clone(); $same = @()
    try {
        foreach ($s in Get-TurnedOn) {
            if ((Read-State "$Root\$s") -and $X.host -eq $keep.host -and $keep.path -in $X.path, $X.there) { $same += @{ Skill = $s; Repo = $X.repo; Id = $X.id } }
        }
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    if (-not $same) { return '' }
    # The same folder: of a repository with another name it may be the same one, renamed; of one with this name, one made anew. The number tells.
    if (-not (Get-About -Known)) { return $null }
    foreach ($s in $same) { if ($s.Id -eq $X.id) { $X.repo = $s.Repo; return $s.Skill } }
    $X.repo = $keep.repo; ''
}
function Set-Targets {   # the folders of the programs of $G.Meant into $G.Into, with their programs into $G.NamedFor, what is to be told of them into $G.Notes, and into $G.Copies where they have the skill beside the shared folder that they read. $G.Everywhere: all programs are meant
    $all = @(Get-Programs); $G.Into = @(); $G.NamedFor = @(); $G.Notes = @(); $G.Copies = @()
    foreach ($m in @($G.Meant | Select-Object -Unique)) {
        $its = @($all | Where-Object { $_.Name -eq $m }); $places = @($its | Where-Object { $_.Kind -eq 'own' } | ForEach-Object { $_.Folder })
        $here = @($its | Where-Object { $_.Folder -and (Test-Here $_.Folder) } | ForEach-Object { $_.Folder })
        Add-Copies $its $(if ($places) { 'own' } else { 'none' })
        if (-not $places) {
            if (@($G.Copies | Where-Object { $_.Name -eq $m })) { continue }   # Test-Targets says whose that copy is, and what follows from it
            if ($m -ne $Universal) {
                if (-not $here -and -not @($its | Where-Object { -not $_.Folder })) { $G.Notes += "$m was not found on this computer." }
                $G.Notes += Get-ReadsShared $m
            }
            $m = $Universal; $to = @($Common)
        } else {
            $to = @($places | Where-Object { $_ -in $here })
            if (-not $to) { $to = @($places[0]); $G.Notes += "$m was not found on this computer. The skill is there for it all the same, in $(Get-Short $places[0])." }
        }
        foreach ($d in $to) { Add-Into $m $d }
    }
    if ($G.Everywhere) { Add-Copies $all 'all' }
}
function Get-ReadsShared($Program) { "$Program reads the universal folder, so the skill has no copy of its own there." }
function Add-Into($Program, $Folder) { if ($Folder -notin $G.Into) { $G.Into += $Folder; $G.NamedFor += @{ Name = $Program; Folder = $Folder } } }
function Add-Copies($From, $Has) {   # Has: have they a folder of their own too? own, none, or all if nobody has named them
    foreach ($p in $From) {
        $t = "$($p.Folder)\$($X.Skill)"; if ($p.Kind -eq 'also' -and $p.Folder -and -not (Test-File "$t\SKILL.md") -and ((Test-LinkAt $t) -or -not (Test-Empty $t))) { $told = Get-NoSkill $t; if ($told -notin $G.Notes) { $G.Notes += $told } }
        if ($p.Kind -eq 'also' -and $p.Folder -and (Test-File "$($p.Folder)\$($X.Skill)\SKILL.md") -and $p.Folder -notin @($G.Copies | ForEach-Object { $_.Folder })) { $G.Copies += @{ Has = $Has; Name = $p.Name; Folder = $p.Folder } }
    }
}
function Get-NoSkill($Place) { "$(Get-Short $Place) is there, but has no SKILL.md: left alone." }
function Test-Targets {   # what is in the folders of $G.Into already? Those that ours can go into, into $G.Free. Another skill's copy gives way as a whole: into $G.Gives, as the state's way has it. A copy of this one that somebody has edited, into $G.Strange. Why the rest is left alone, into $G.Taken, and into $G.Odd what Write-LeftAlone does not know. What is to be said of what was there, into $G.WasThere. $G.FromThere: a copy from the source is here already. $false: no answer
    $keep = $X.Clone(); $folder = "$Root\$($keep.Skill)"; $last = @()
    try {
        # What is known of the skill, if it is on from the same source; Enable-Skill reads it anew.
        if (Test-OnFromHere) { [void](Read-State $folder); $last += "$folder\SKILL.md"; $before = @() }
        else {
            [void](Read-State $folder); $before = @($X.dir | ForEach-Object { $_.Path })
            $ways = @(if ($G.Replacing) { Get-BegunWays }); $begun = @(if ($G.Replacing) { Get-BegunAdds $ways }); [void](Read-State "$folder\none"); $X.Skill = $keep.Skill; $X.dir = $begun; $X.way = $ways   # what a broken off start has begun is ours
        }
        foreach ($k in 'host', 'repo', 'path', 'id', 'Now') { $X[$k] = $keep[$k] }
        $X.Adding = $true; Update-Folders
        $dir = @($X.dir); $links = @($X.other | Where-Object { $_.Was -eq 'link' } | ForEach-Object { $_.Path }); $silent = $X.Unasked; $ways = $X.way
        $begun = @($ways | Where-Object { $_.To -eq 'in' -and (Test-GivesWay $_.Path 'in') } | ForEach-Object { $_.Path })
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    if ($silent) { return $false }
    $G.Free = @(); $G.Strange = @(); $G.Taken = @(); $G.Odd = @(); $G.Gives = @(); $kept = @($dir | ForEach-Object { $_.Path })
    $there = @($dir | Where-Object { $_.Was -ne 'add' }); $G.FromThere = [bool]$there
    # A SKILL.md of this skill, to know by it an edited copy: of a copy from there, else the latest one, which will be installed at once then.
    if ($G.Replacing -and -not $G.Latest -and -not $last) {
        foreach ($d in $there) { if (Test-File "$($d.Path)\SKILL.md") { $last += "$($d.Path)\SKILL.md"; break } }
        if (-not $last) { $r = Send-One (Get-Raw $X.Commit (Get-FileIn $X.path)); if (-not $r) { return $false }; $G.Latest = @{ Lines = $Utf8.GetString($r.Bytes) -split '\r?\n' } }
    }
    # Is it this very skill, with changes of somebody's, or an older one of which most is still there? A clone is not looked at so: git tells what it is.
    # Else it gives way with all that lies in it, a login too, so it is held against every version before as well. One whose SKILL.md is empty says nothing of whose it is, so nothing is deleted for it.
    # $null: no answer, or nobody can tell, and $G.Uncertain says why; $false also if it will be looked at once more when nothing waits (Find-Bases).
    $edited = { param($Real)
        if ($Real -in $links -or (Test-Path -LiteralPath "$Real\.git") -or -not (Test-File "$Real\SKILL.md")) { return $false }
        if (@(@($G.Latest) + $last | Where-Object { $_ -and (Test-Alike $_ "$Real\SKILL.md") })) { return $true }
        if (Test-Spoilt "$Real\SKILL.md") { return $true }
        if (-not $G.Replacing) { return $false }
        Show-Busy "$($X.Skill): comparing what is there with the older versions"
        $careful = (Test-OnFromHere) -or ($command -ne 'install' -and $G.FromThere)   # else the latest is installed at once
        $X.dir = $there; $like = Find-Like $Real -Careful:$careful; $X.dir = $keep.dir
        if ($null -ne $like) { [bool]$like } elseif ($careful -and $G.Uncertain) { $false } else { $null }
    }
    $known = @(Get-Folders | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" }); $out = @()
    foreach ($c in $G.Copies) {
        $real = Get-RealPath "$($c.Folder)\$($X.Skill)"
        $same = if ($real -in $kept) { $true } else { & $edited $real }; if ($null -eq $same) { if (-not $G.Uncertain) { return $false }; $G.Odd += "$(Get-Short "$($c.Folder)\$($X.Skill)"): $($G.Uncertain)."; continue }
        if ($same) {   # this very skill: that copy is meant. With another one in the shared folder it would show twice, so what is there is brought to the same
            if ($c.Has -ne 'all' -or (Test-Here $c.Folder)) { Add-Into $c.Name $c.Folder }   # all are those that are on this computer
            if ($c.Has -eq 'none' -and (Test-File "$Common\$($X.Skill)\SKILL.md")) { Add-Into $Universal $Common }
        } else {
            if ($c.Has -eq 'none') { Add-Into $Universal $Common }
            $out += $c
        }
    }
    $meant = @($G.Into | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" })
    foreach ($p in $G.Into) {
        $t = "$p\$($X.Skill)"
        if ("$(Get-RealPath $p)\$($X.Skill)" -in $begun) { $G.Free += $p; continue }
        if ((Test-Empty $t) -and -not (Test-LinkAt $t)) { $why = Get-NoRoom $p; if ($why) { $G.Odd += $why } else { $G.Free += $p }; continue }
        $real = Get-RealPath $t; $d = @($dir | Where-Object { $_.Path -eq $real })[0]
        # A link has to go, so that the skill can be kept up to date there; but one to a copy in a known folder stays, if there is one, and one to a clone of this very repository, which git updates.
        $leadsOut = (Test-LinkAt $t) -and -not ($real -in $known -and (Test-Path -LiteralPath $real)) -and -not (-not $X.path -and $d -and (Test-Path -LiteralPath "$real\.git") -and @(Get-RemotesThere $real))
        if ($leadsOut) { if (Add-Way 'in' $p $links $meant) { $G.Free += $p } }
        elseif ($d) {
            $G.Free += $p
            if ($G.Replacing -and (Test-Path -LiteralPath "$real\.git") -and (Test-Unpublished $real source HEAD) -and -not (Test-Unpublished $real anywhere HEAD)) { $G.Gives += @{ To = 'on'; Was = (Invoke-Git $real 'rev-parse HEAD').Out.Trim(); Path = $real } }
        } elseif (-not (Test-File "$t\SKILL.md")) { $G.Odd += Get-NoSkill $t }
        else {
            $same = & $edited $real; if ($null -eq $same) { if (-not $G.Uncertain) { return $false }; $G.Taken += "$(Get-Short $t): $($G.Uncertain)."; continue }   # no answer is not a no: then nothing gives way
            if ($same) { $G.Strange += $real; $G.Free += $p } elseif (Add-Way 'in' $p $links $meant) { $G.Free += $p }
        }
    }
    # The other skill in a program's second folder goes only if ours has a place that this program shows.
    foreach ($c in $out) {
        $at = @(if ($c.Has -eq 'own') { $G.NamedFor | Where-Object { $_.Name -eq $c.Name } | ForEach-Object { $_.Folder } } else { $Common })
        if (-not @($at | Where-Object { $_ -in $G.Free })) { continue }
        if ($c.Has -ne 'own') { $G.Notes += Get-ReadsShared $c.Name }
        if ((Get-RealPath "$($c.Folder)\$($X.Skill)") -ne (Get-RealPath "$Common\$($X.Skill)")) { [void](Add-Way 'out' $c.Folder $links $meant) }
    }
    $G.Taken += $G.Odd
    $G.WasThere = @(Get-WhatWasThere $before $kept)
    $true
}
function Add-Way($To, $Folder, $Links, $Meant) {   # may the other skill in this folder of skills be put out of the way? Into $G.Gives, or into $G.Taken why not. Links: those that lead into a checkout; Meant: where ours is to come
    $t = "$Folder\$($X.Skill)"; $real = Get-RealPath $t; $straightOne = @(Get-Places $X.Skill | Where-Object { $_.At -eq $t } | ForEach-Object { [IO.Path]::GetDirectoryName($_.Straight) })[0]
    if ("$(Get-RealPath $Folder)\$($X.Skill)" -in $G.Came) { $G.Taken += "$(Get-Short $t): something was put there after the last start had been broken off, so it is left alone. If it may go, give the same command once more."; return $false }   # the agreement was for what lay there before
    if ((Get-RealPath $Folder) -ne $straightOne -and (Test-InGit (Get-RealPath $Folder))) { $G.Taken += "$(Get-Short $Folder) leads into a git checkout: left alone."; return $false }
    if ((Test-LinkAt $t) -and ($To -eq 'out' -or $real -notin $Meant -or -not (Test-Path -LiteralPath $real))) { $w = @{ To = $To; Was = 'link'; Path = "$(Get-RealPath $Folder)\$($X.Skill)" } }   # the link goes, what it leads to is not touched
    elseif ($real -in $Links -and -not (Test-LinkAt "$real\SKILL.md")) { $G.Taken += "$(Get-Short $Folder) leads into a git checkout: left alone."; return $false }
    else {
        $why = if (Test-Path -LiteralPath "$real\.git") { $u = Get-Unpushed $real; if (-not $u) { $u = Get-Tied $real }; $u }; if ($why) { $G.Taken += "$(Get-Short $t): $why."; return $false }
        $w = @{ To = $To; Was = @(Get-Hashes "$real\SKILL.md")[0]; Path = $real }
    }
    if ($To -eq 'out' -and @($G.Gives | Where-Object { $_.Path -eq $w.Path })) { return $true }
    $G.Gives = @($G.Gives | Where-Object { $_.Path -ne $w.Path }) + $w   # one folder of two programs: ours comes in its place
    $true
}
function Get-WhatWasThere($Before, $Kept) {   # for the answer: whose were the copies that give way, as far as it is written down here? Before: the folders of the source until now, which is said by itself; Kept: those that have this very skill
    foreach ($d in @(@($G.Gives | Where-Object { $_.Was -ne 'link' } | ForEach-Object { $_.Path }) + $G.Strange | Select-Object -Unique)) {
        if ((Get-RealPath $d) -in $Kept) { if (@($G.Gives | Where-Object { $_.To -eq 'on' -and $_.Path -eq $d })) { @{ Folder = $d; Own = $true } }; continue }   # commits on top of this very skill; else a link to it
        if ($d -in $Before) { continue }
        $keep = $X.Clone()
        try {
            $told = Get-Recorded $d
            # An installer's record is one of the past: nobody has looked since whether the skill is still from there.
            $how = if (Test-Path -LiteralPath "$d\.git") { 'the skill from' } elseif ($X.FromGh -or $d -eq (Get-RealPath "$Common\$($X.Skill)")) { 'a skill once installed from' }
            if ($how -and $told -and "$($X.host) $($X.repo)" -ne "$($keep.host) $($keep.repo)") { @{ Folder = $d; From = "$how $(Get-SourceInFull)"; Page = Get-WayBack "$d\SKILL.md" } }
            elseif ($how -and -not $told -and $X.Elsewhere) { @{ Folder = $d; From = "$how $($X.Elsewhere)" } } elseif (Test-Spoilt "$d\SKILL.md") { @{ Folder = $d; Empty = $true } } elseif ($d -notin $G.Strange) { @{ Folder = $d } }   # of an edited copy of this very skill the answer names the files
        } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    }
    foreach ($w in $G.Gives) { if ($w.Was -eq 'link') { @{ Folder = $w.Path; Led = Get-RealPath $w.Path } } }
}
function Get-WayBack($File) {   # the address for the command that brings the skill in hand back; nothing if add would not know it there by its name. File: its SKILL.md
    $tail = if ($X.path) { ($X.path -split '/')[-1] } else { ($X.repo -split '/')[-1] }
    if ($tail -eq $X.Skill -or $(try { Get-InnerName ([IO.File]::ReadAllBytes($File)) } catch { }) -eq $X.Skill) { Get-Page $X }
}
function Write-Before($Indent) {   # what was there before, and how to take it back; and what is still there, because the version has to wait or cannot be put there yet
    if (-not $G.Replacing) { return }
    if ($X.UntilNow) { Write-Out "${Indent}Until now it was kept up to date from $($X.UntilNow).$(if ($X.UntilPage) { " To take that back, in its latest version: $(Get-How add $X.UntilPage)" })" }
    $said = @(); $gone = @(); $staying = @(); $done = @($X.dir | Where-Object { $_.Was -eq 'ok' } | ForEach-Object { $_.Path })
    foreach ($b in $G.WasThere) {
        if ($b.Folder -notin $done -and ((Test-File "$($b.Folder)\SKILL.md") -or (Test-LinkAt $b.Folder))) {   # the new files of a clone stay without it
            if ($b.Own) { Write-Out "${Indent}The commits of $(Get-Short $b.Folder) that are not in $(Get-Shown $X.Branch) of $(Get-Label) stay there until the new version comes. Then they are only where they are pushed to; one made until then stops it." }
            elseif ($b.Page) { Write-Out "${Indent}$(Get-Short $b.Folder) still has $($b.From), until the new version can be put there. To keep that one: $(Get-How add $b.Page)" } else { $staying += Get-Short $b.Folder }
            continue
        }
        if ((Test-Folder $b.Folder) -and -not (Test-LinkAt $b.Folder) -and -not (Test-File "$($b.Folder)\SKILL.md")) { Write-Out "${Indent}In $(Get-Short $b.Folder) there are only new files of your own now." }
        if ($b.From) {
            if ($b.From -notin $said) { $said += $b.From; Write-Out "${Indent}In its place was $($b.From).$(if ($b.Page) { " To take that back, in its latest version: $(Get-How add $b.Page)" })" }
        } elseif ($b.Own) { Write-Out "${Indent}$(Get-Short $b.Folder) had commits that are not in $(Get-Shown $X.Branch) of $(Get-Label). They are only where they are pushed to now."
        } elseif ($b.Led) { Write-Out "${Indent}$(Get-Short $b.Folder) was only a link to $(Get-Short $b.Led), which stays as it is." }
        elseif ($b.Empty) { Write-Out "${Indent}The SKILL.md of $(Get-Short $b.Folder) was empty or damaged." }
        else { $gone += Get-Short $b.Folder }
    }
    if ($gone) { Write-Out "${Indent}What was there before was another skill of the same name, or one changed by hand: $($gone -join ', ')." }
    # A copy of this very skill whose version nobody can tell before the wait is over goes then too, and the daily run is silent.
    if ($X.version -and $X.waiting) { $staying = @(@($staying) + @($X.dir | Where-Object { $_.Was -eq 'new' -and (Test-File "$($_.Path)\SKILL.md") -and -not (Test-Path -LiteralPath "$($_.Path)\.git") } | ForEach-Object { Get-Short $_.Path }) | Select-Object -Unique) }
    if ($staying) { Write-Out "${Indent}What lies there now stays until the new version can be put in its place: $($staying -join ', '). Until then you can move away what you want to keep." }
}
function Find-WhereItLies {   # an address was given, and it is the truth: ours goes wherever something of the skill's name lies. What is from there already goes on as it is. 'yes'; 'silent': no answer, 'nowhere': there is no place where it can go, $G.Taken says why
    $G.Replacing = $true; $G.Copies = @(); $G.NamedFor = @(); $G.Notes = @(); Restore-Skill $X.Skill
    $G.Into = @(Get-Folders | Where-Object { $t = "$_\$($X.Skill)"; (Test-LinkAt $t) -or -not (Test-Empty $t) })
    if (-not (Test-Targets)) { return 'silent' }
    if (-not $G.Free) { return 'nowhere' }
    $G.Agreed = $G.Strange; $new = @($G.Gives | ForEach-Object { $_.Path }) + $G.Strange
    $G.Into = @($G.Free | Where-Object { "$(Get-RealPath $_)\$($X.Skill)" -in $new -or (Get-RealPath "$_\$($X.Skill)") -in $new })
    'yes'   # a switch over nothing would run no branch, not even the default
}
function Read-Where($Example) {   # the question of install. $false: the person has left
    while ($true) {
        New-Question "Where to install $($X.Skill)?"
        $names = @(Get-Installable | ForEach-Object { $_.Name })
        foreach ($n in $names) { Add-Row $n $(if ($n -eq $Universal) { Get-WhatUniversalIs }) }
        Add-Row 'Choose all'; $G.Ask.Back = 'Exit'; $G.Ask.Wants = 'many'; $G.Ask.Help = 'Get-HelpWhere'
        $G.Ask.Under = 'Type the number of each program to install it into.', "The same without questions: $Example"
        if (-not (Read-Reply)) { return $false }
        $G.Everywhere = @($G.Chosen | Where-Object { $_ -gt $names.Count }).Count -gt 0
        $G.Meant = @(foreach ($n in $G.Chosen) { if ($n -le $names.Count) { $names[$n - 1] } else { $names } })
        Set-Targets; Show-Busy 'Looking at what is there'; if (-not (Test-Targets)) { Stop-Unchanged (Get-WhyNot) }
        $G.Agreed = $G.Strange; if ($G.Free) { return $true }
        Write-Out $G.Taken
    }
}
function Write-Places {   # what is said when a new skill is installed. $false: it is in none of the folders
    $have = @($X.dir | Where-Object { $_.Was -eq 'ok' } | ForEach-Object { $_.Path })
    $in = @($G.NamedFor | Where-Object { (Get-RealPath "$($_.Folder)\$($X.Skill)") -in $have } | ForEach-Object { $_.Name } | Select-Object -Unique)
    if ($X.UntilNow) { $in = @($in) + @(Get-ProgramsWith $have) | Select-Object -Unique }   # with another source than before, all its folders have changed
    $rest = @($G.Notes) + $G.Odd
    if (-not $in) {
        if (-not $X.waiting -or $X.refused -or $X.error -or -not @($X.dir | Where-Object { $_.Was -ne 'ok' })) { Write-Out "$($X.Skill): $(Get-Outcome)."; Write-Before; return $false }
        Write-Out "Done. $($X.Skill) will be there as soon as its version has waited, as in the other folders: $(Get-Outcome)."
        Write-Before; if ($rest) { Write-Out $rest }; Write-LeftAlone; return $true
    }
    Write-Out "Done. $($X.Skill) is installed: $($in -join ', '). It will update itself from now on."
    Write-Before
    if ($X.error -or $X.waiting) { Write-Out "$(Get-Capital (Get-Outcome))." }
    if ($rest) { Write-Out $rest }; Write-LeftAlone
    $true
}

# ---- Several at once, and where a skill is from ----
function Get-Foreign { "it was installed from $($X.Elsewhere), which is not on GitHub, GitLab or Codeberg" }
function Get-Unknown {   # what to do when no source was chosen
    if ($G.Proved) {
        "not certain where it is from. These have published this very version; look which one is the author's:"
        foreach ($c in $G.Proved) { "    $(Get-How add (Get-Page $c))" }
    } else { "not found where it is from. If you know it: $(Get-How add '<address of its page>')" }
    Get-NotSeen
}
function Get-NotSeen { foreach ($c in $G.Unseen) { "It may also be from $(Get-Page $c), which has too many files to look through." } }
function Get-Page($C) {   # the address of the skill's page
    $tree = switch ($C.host) { 'gitlab.com' { '/-/tree/HEAD/' } 'codeberg.org' { '/src/branch/HEAD/' } default { '/tree/HEAD/' } }
    "https://$($C.host)/$($C.repo)$(if ($C.path) { $tree + (ConvertTo-Address $C.path) })"
}
function Get-AsGiven { if ($target -match '^[A-Za-z0-9._/:-]+$') { $target } else { Get-Page $X } }   # the address for a command to be copied: the one that was typed, if it needs no quotes
function Find-Source {   # the source without questions. $false: none, $null: no answer
    switch (Find-Recorded) { 'yes' { return $true } 'silent' { return $null } }
    Find-Searched
}
function Find-Recorded {   # what is written down, if the copy is from there: 'yes', 'no', nothing, 'silent', no answer, 'unlike', the skill is there, but it never had this very text
    $c = Get-Copy $X.Skill; $all = @(Get-Hashes "$c\SKILL.md"); $G.GoneFrom = ''
    if (-not (Get-Recorded $c)) { return 'no' }
    if (Test-Path -LiteralPath "$c\.git") { return 'yes' }
    $G.Code = 0; $there = Find-Skill $all $X.path
    if ($null -eq $there) { return 'silent' }
    if ($there) {
        if ($X.FromGh) { return 'yes' }
        $proof = Find-Proof $all
        if ($null -eq $proof) { return 'silent' } elseif ($proof) { return 'yes' } else { return 'unlike' }
    }
    if (-not $G.TooMany) { $G.GoneFrom = Get-Label }
    'no'
}
function Find-Searched {   # the chosen one of those who are proved. $false: none, $null: no answer
    $G.Limit = $null; $G.Proved = @(); $G.Similar = @(); $G.Unseen = @(); $G.Lost = @()
    if ($X.Elsewhere) { return $false }
    if (-not (Search-Source "$(Get-Copy $X.Skill)\SKILL.md")) { return $null }
    $chosen = Select-Proved
    if ($null -eq $chosen) { return $null } elseif ($chosen) { return $true }
    if (-not $G.Proved -and $G.Lost) { $G.GoneFrom = Get-Label $G.Lost[0] }
    $false
}
function Search-Again {   # for one that was not found: it may lie in a repository that has been read for another skill since. What the searches by name have said is not asked again. As Find-Searched; 'same': there is nothing new
    $was = $G.Asked[$X.Skill]; if (-not $was) { return 'same' }
    $G.Wanted = @(Get-Hashes "$(Get-Copy $X.Skill)\SKILL.md"); if (-not @(Get-AtHand | Where-Object { $_ -notin $was.Hand })) { return 'same' }
    $G.LooksAgain = $true; try { Find-Searched } finally { $G.LooksAgain = $false }
}
function Get-WhyLeft($Result) {   # Result of Find-Source: why one without a proved source cannot be turned on; nothing if it was only not found
    if ($X.Elsewhere) { "$(Get-Foreign), so it cannot be kept up to date." }
    elseif ($G.GoneFrom) { "$($G.GoneFrom) had it, but has no such skill now. Your copy stays as it is." }
    elseif ($null -eq $Result -or $null -ne $G.Limit) { "$(Get-WhyNot).$(if ($null -eq $G.Limit) { ' Try again later.' })" }
}
function Add-All {
    $later = [ordered]@{}; $stopped = ''; $G.Patient = $true; $skills = @(Get-Skills)
    if (-not $skills) { Stop-Unchanged 'no skills were found in the folders of known programs' }
    foreach ($s in $skills) {
        if (-not (Test-Name $s)) { Write-Out "$($s): left out, its name has characters that are not allowed."; continue }
        Start-Skill $s
        if (Test-On $s) {
            [void](Read-State "$Root\$s"); $X.id = ''
            if (-not "$($G.Days)" -and -not (@($X.dir | Where-Object { $_.Was -ne 'ok' }) -and (-not $X.waiting -or "$($X.seen)" -eq '0'))) { Write-Out "$($s): is on already, from $(Get-Label)."; continue }   # else it was broken off
        } elseif (-not (Get-Copy $s -Straight)) { Write-Out "$($s): left out, it is a link to where somebody develops it."; continue }
        else {
            $found = Find-Source
            if ($null -eq $found -and $null -ne $G.Limit -and $X.host -notin 'gitlab.com', 'codeberg.org') { $stopped = "$($s): $(Get-WhyNot). The same command will go on from here."; break }   # the other skills hardly ever need those two
            if (-not $found) {
                $text = @(Get-WhyLeft $found); if (-not $text) { $text = @(Get-Unknown) }
                # Of one that nobody was proved for it is said at the end: another skill's repository may have it.
                if ($X.Elsewhere -or $G.Proved) { $text[0] = "$($s): $($text[0])"; Write-Out $text } else { $later[$s] = $text }
                continue
            }
        }
        Enable-OneOfAll
    }
    foreach ($s in @($later.Keys)) {
        Start-Skill $s; $G.Limit = $null; $G.GoneFrom = ''; $found = Search-Again; $text = @()
        if ($found -eq $true) { Enable-OneOfAll; continue }
        if ('same' -ne $found) { $text = @(Get-WhyLeft $found); if (-not $text -and $G.Proved) { $text = @(Get-Unknown) } }
        if (-not $text) { $text = @($later[$s]) }
        $text[0] = "$($s): $($text[0])"; Write-Out $text
    }
    if ($stopped) { Write-Out $stopped; $G.Exit = 1 }
}
function Enable-OneOfAll {
    try { Enable-Skill; Write-Out "$($X.Skill) is kept up to date from $(Get-Label). $(Get-Standing)"; Write-LeftAlone '    ' } catch { Write-Refusal $_ }
    Assert-NotBroken
}
function Show-Status {
    $on = @(Get-TurnedOn)
    if (-not $on) { Write-Out "No skill is kept up to date yet. To begin: $(Get-How)"; return }
    foreach ($s in $on) {
        if (-not (Read-State "$Root\$s")) { Write-Out "$($s): its state cannot be read. Turn it on again: $(Get-How add $s)"; continue }
        Write-Out "$s   $(Get-Label)$(if ($X.there) { ", folder $(Get-Shown $X.there)" })", "    $(Get-Outcome); the wait is $($X.days) $(Get-DayWord); last checked $(if ($X.checked) { $X.checked } elseif ($X.day) { $X.day } else { 'never' })"
        if ($X.host -eq 'github.com' -and $X.changed) { Write-Out "    $(if (@($X.dir | Where-Object { $_.Was -eq 'ok' })) { 'the last update' } else { 'the new version' }): https://github.com/$($X.repo)/compare/$($X.changed)" }
        Write-LeftAlone '    '
        foreach ($d in $X.dir) { if ($d.Was -eq 'ok' -and -not (Test-Path -LiteralPath "$($d.Path)\.git")) { foreach ($l in @(Get-Unlike $d.Path)) { Write-Out "    $l" } } }
        foreach ($d in $X.dir) { foreach ($m in @(Get-StillAway $d.Path)) { Write-Out "    $(Get-MovedText $d.Path $m.Names $m.To)" } }
    }
    Write-Out '', "$Name $Version"
}
# Whatever moment it is killed at, "leaving" is still there, the state under another name, and the next command goes on from it: without it nobody
# would know of the task, nor of a folder put aside. Returns what to say if the skill is in none of its folders.
function Remove-Skill($Skill) {
    Suspend-Break; $keep = $X.Clone()
    try {
        $folder = "$Root\$Skill"
        if (Test-File "$folder\state") { Move-Over "$folder\state" "$folder\leaving" }   # a run that is going on stops when it sees this
        # If it is still downloading after that, it clears the folder away itself.
        $quiet = Wait-Lock $folder
        [void](Read-State $folder 'leaving'); $X.Skill = $Skill
        if ($quiet) { foreach ($d in $X.dir) { if ($d.Was -ne 'ok' -and -not (Test-Path -LiteralPath "$($d.Path)\.git")) { $why = Complete-Broken $d.Path; if ($why) { Write-Out "$($Skill): $(Get-Unbroken $d.Path): $($why.TrimStart())."; try { Remove-Folder "$($d.Path)\.$Name" } catch { } } } } }
        Restore-Aside $Skill
        if ($X.dir -and -not @($X.dir | Where-Object { Test-File "$($_.Path)\SKILL.md" })) { if (@($X.dir | Where-Object { $_.Was -ne 'add' })) { 'It is in none of its folders any more.' } else { 'It had not been installed yet.' } }
        Unregister-Task $Skill
        if ($quiet) { Unlock-Folder; try { foreach ($f in [IO.Directory]::GetFiles($folder)) { if ($f -ne "$folder\leaving") { [IO.File]::Delete($f) } }; Remove-Folder $folder } catch { } }   # leaving last
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; Resume-Break }
}
function Restore-Former($Folder) {   # what was put aside for it comes back, and what a person has put there meanwhile goes into it. $false: it cannot
    $away = Get-Aside $Folder
    if ((Test-Path -LiteralPath $Folder) -or (Test-LinkAt $Folder)) {
        if (-not (Test-Folder $Folder) -or -not (Test-OnlyOurs $Folder)) { return $false }
        $its = @{}; foreach ($e in $X.file) { $p = Join-File $Folder $e.File; if ((Test-File $p) -and (Test-Same $p $e.Hash)) { $its[$p] = 1 } }
        $stage = "$Folder\.$Name"; $stack = @($Folder); $theirs = @()
        while ($stack) {
            $at, $stack = $stack; $stack = @($stack | Where-Object { $_ })
            $theirs += @([IO.Directory]::GetFiles($at) | Where-Object { -not $its[$_] })
            foreach ($d in [IO.Directory]::GetDirectories($at)) { if ($d -eq $stage) { } elseif (Test-LinkAt $d) { return $false } else { $stack += $d } }
        }
        if ($theirs -and (Test-LinkAt $away)) { return $false }
        $to = @($theirs | ForEach-Object { $away + $_.Substring($Folder.Length) }); if (@($to | Where-Object { Test-Path -LiteralPath $_ })) { return $false }
        for ($i = 0; $i -lt $theirs.Count; $i++) { [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to[$i])); [IO.File]::Move($theirs[$i], $to[$i]) }
        if ($theirs) { $G.Came = @($G.Came) + $Folder }   # see Add-Way
        Remove-Folder $Folder
    }
    if (Test-LinkAt $away) { try { [IO.Directory]::Move($away, $Folder) } catch { [IO.File]::Move($away, $Folder) } } else { [IO.Directory]::Move($away, $Folder) }
    $true
}
function Restore-Aside($Skill) {   # what was put aside goes if the new one is whole in its place, else it comes back
    foreach ($w in $X.way) {
        $d = $w.Path; $away = Get-Aside $d; if (-not (Test-Aside $d)) { continue }
        # Without SKILL.md, which comes last, it is a beginning of ours.
        try { if ($w.To -eq 'out' -or (Test-File "$d\SKILL.md")) { $why = Remove-Aside $d; if ($why) { Write-Out "$($Skill): $why." } } elseif (-not (Restore-Former $d)) { Write-Out "$($Skill): what was there before cannot come back, for something else is there now; it is in $(Get-Short $away)." } } catch { }
    }
}
function Restore-Skill($Skill) {   # before an address is given, for the last word of the person holds: what was broken off is finished or put back. No host is asked
    $folder = "$Root\$Skill"; if (-not (Test-File "$folder\state") -or -not @([IO.File]::ReadAllLines("$folder\state") -match '^(dir (new|add)|way) ')) { return }
    Suspend-Break; $keep = $X.Clone(); $quiet = $false
    try {
        $quiet = Wait-Lock $folder; if (-not $quiet) { return }
        [void](Read-State $folder); $X.Skill = $Skill
        $G.Came = @($G.Came) + @($X.way | Where-Object { (Test-Aside $_.Path) -and -not (Test-OnlyOurs $_.Path) } | ForEach-Object { $_.Path })   # see Add-Way
        foreach ($d in $X.dir) {
            if ($d.Was -ne 'ok' -and -not (Test-Path -LiteralPath "$($d.Path)\.git") -and ((Test-File "$($d.Path)\SKILL.md") -or -not (Test-Aside $d.Path))) { [void](Complete-Broken $d.Path) }
        }
        Restore-Aside $Skill
        # What has come to its end is written down, or the files of this version would pass for the person's edits of the one before.
        $done = $false
        foreach ($w in $X.way) {   # what stands there again, or still, was not put there by us: which version it is, is not known
            $b = Get-Base $w.Path; if ($w.To -eq 'in' -and $b -and $b.Version -eq '0' -and -not (Test-Aside $w.Path) -and (Test-File "$($w.Path)\SKILL.md")) { Set-Base $w.Path; $done = $true }
            if ($w.Path -in $G.Came -and -not (Test-Aside $w.Path)) { $X.way = @($X.way | Where-Object { $_.Path -ne $w.Path }); foreach ($d in $X.dir) { if ($d.Path -eq $w.Path) { $d.Was = 'new' } }; $done = $true }   # what is there was not begun by us
        }
        if ($X.version) { foreach ($d in $X.dir) {
            if ($d.Was -eq 'ok' -or (Test-Aside $d.Path) -or (Test-GivesWay $d.Path 'in') -or (Test-GivesWay $d.Path 'on') -or -not (Test-File "$($d.Path)\SKILL.md") -or (Test-Path -LiteralPath "$($d.Path)\.git") -or (Get-Plan $d.Path $X.file).Put.Count) { continue }
            $d.Was = 'ok'; $done = $true; Set-Arrived $d.Path; $X.way = @($X.way | Where-Object { $_.Path -ne $d.Path })
        } }
        if ($done) { try { Save-State } catch { } }
    } finally { if ($quiet) { Unlock-Folder }; $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; Resume-Break }
}
function Complete-Leaving { if (Test-Folder $Root) { foreach ($d in [IO.Directory]::GetDirectories($Root)) { if (Test-File "$d\leaving") { [void](Remove-Skill ([IO.Path]::GetFileName($d))) } } } }   # what a remove that was killed has left
function Remove-One($Skill) {
    $on = @(Get-TurnedOn)
    if (-not $Skill -or $on -notcontains $Skill) {
        if (-not $on) { throw 'no skill is kept up to date.' }
        throw "$(if ($Skill) { "$Skill is not kept up to date. " })Say which one: $(Get-How remove '<skill>'). These are on: $on"
    }
    $nowhere = Remove-Skill $Skill; Write-Out "$Skill is no longer kept up to date. $(if ($nowhere) { $nowhere } else { 'The skill itself stays where it is.' })"; Write-Out @(Show-Moved)
}
function Remove-All { foreach ($s in @(Get-TurnedOn)) { $nowhere = Remove-Skill $s; Write-Out "$s is no longer kept up to date.$(if ($nowhere) { " $nowhere" })"; Write-Out @(Show-Moved) } }
function Uninstall-Program {
    Remove-All
    $old = Get-UserPath; $new = @($old -split ';' | Where-Object { $_ -ne $PathEntry }) -join ';'
    if ($new -cne $old) { Set-UserPath $new }
    foreach ($i in 1..10) { try { Remove-Folder $Itself; break } catch { Start-Sleep -Seconds 1 } }
    if (Test-Folder $Itself) { throw "$(Get-Unbroken $Itself) is in use and could not be deleted. Repeat the command in a few minutes." }
    Remove-Folder $Bin
    $took = $false; foreach ($f in "$HomeBin\$Name.cmd", "$HomeBin\$Name") { if (Test-Starter $f) { [IO.File]::Delete($f); $took = $true } }
    if ($took -and -not (Test-LinkAt $HomeBin)) { try { [IO.Directory]::Delete($HomeBin) } catch { } }   # if it is empty; of a link it would delete the link
    Remove-Rest "$Root\.none"
    Write-Out 'The program is gone. The skills stay where they are.'
}

# ---- The screen. Only the dialogue and install without programs draw on it: whatever is started by an agent neither asks nor moves ----
function Write-Screen($Text) {   # what Get-Green has marked is green
    $green = $false
    foreach ($part in $Text -split '[\x01\x02]') {
        if ($part) { try { if ($green) { [Console]::ForegroundColor = 'DarkGreen' }; $Host.UI.Write($part) } finally { if ($green) { [Console]::ResetColor() } } }
        $green = -not $green
    }
}
function Get-Green($Text) { if ($G.Asking -and -not $env:NO_COLOR) { "$([char]1)$Text$([char]2)" } else { $Text } }
# What is being done, on a line in which something moves, until anything else is written. A second runspace moves it: this one
# mostly waits for an answer of the network. Whoever draws holds the lock of the table that the two share.
$Frame = 'param($m) $line = "$("-\|/"[$m.Turn++ % 4]) $($m.Text)"; [Console]::Write("`r" + $line.PadRight($m.Drawn)); $m.Drawn = $line.Length'
function Show-Busy($Text) {
    if (-not $G.Asking) { return }
    if (-not $G.Moving) {
        $G.Moving = [hashtable]::Synchronized(@{ Text = ''; Drawn = 0; Turn = 0; End = $false })
        $G.Draw = [scriptblock]::Create($Frame); $G.Mover = [PowerShell]::Create()
        [void]$G.Mover.AddScript("param(`$m) `$draw = { $Frame }; while (-not `$m.End) { [Threading.Thread]::Sleep(150); [Threading.Monitor]::Enter(`$m); try { if (`$m.Text) { & `$draw `$m } } finally { [Threading.Monitor]::Exit(`$m) } }").AddArgument($G.Moving)
        $G.Run = $G.Mover.BeginInvoke()
    }
    $m = $G.Moving; $width = try { [Console]::WindowWidth - 4 } catch { 70 }; if ($width -lt 10) { $width = 70 }
    [Threading.Monitor]::Enter($m)
    try { $m.Text = $Text.Substring(0, [Math]::Min($width, $Text.Length)); & $G.Draw $m } finally { [Threading.Monitor]::Exit($m) }
}
function Hide-Busy {
    $m = $G.Moving; if (-not $m) { return }
    [Threading.Monitor]::Enter($m)
    try { $m.Text = ''; if ($m.Drawn) { [Console]::Write("`r" + ' ' * $m.Drawn + "`r"); $m.Drawn = 0 } } finally { [Threading.Monitor]::Exit($m) }
}
function Stop-Screen {   # the terminal as it was
    if ($G.Held) { try { [Console]::TreatControlCAsInput = $false } catch { }; $G.Held = 0 }
    if ($G.Moving) { Hide-Busy; $G.Moving.End = $true; try { [void]$G.Mover.EndInvoke($G.Run) } catch { }; $G.Mover.Dispose(); $G.Moving = $null }
    if ($G.Waiting) { $G.Waiting = $false; [Console]::WriteLine() }
}
# What must not stop halfway: a Ctrl+C is passed over. They may stand one in the other.
function Suspend-Break { $G.Held++; if ($G.Held -eq 1) { try { [Console]::TreatControlCAsInput = $true } catch { } } }
function Resume-Break {
    $G.Held--; if ($G.Held -gt 0) { return }
    # The dialogue has noted the key: it says how it went, and leaves (Assert-NotBroken).
    if ($G.Asking) { [void](Test-Break) }
    try { [Console]::TreatControlCAsInput = $false } catch { }
}
function Test-Break { try { while ([Console]::KeyAvailable) { if ([int][Console]::ReadKey($true).KeyChar -eq 3) { $G.Broken = $true } } } catch { }; $G.Broken }   # was Ctrl+C pressed while it is held?
function Assert-NotBroken { if ($G.Broken) { throw [OperationCanceledException]::new() } }

# A question: "New-Question LINES", then an "Add-Row" for each answer that has a number, $G.Ask.Under for what stands below them, and
# "Read-Reply". Back: the words for -1; Wants: one number, many, or days, a number from 0 to 30; Address: may it be an address? Help:
# the function that explains this question.
function New-Question { $G.Ask = @{ Lead = @('') + @($args | ForEach-Object { $_ }); Rows = @(); Under = @(); Back = 'Back'; Wants = 'one'; Address = $false; Help = '' } }
function Add-Row($Text, $Remark) { $G.Ask.Rows += @{ Name = $Text; Remark = $Remark } }
function Show-Question {
    $a = $G.Ask; $n = 0
    $w = [int]($a.Rows | Where-Object { $_.Remark } | ForEach-Object { $_.Name.Length } | Measure-Object -Maximum).Maximum
    Write-Out (@($a.Lead) + @(if ($a.Back) { "  -1) $($a.Back) (or Esc)" }) + @($a.Rows | ForEach-Object {
        $n++; if ($_.Remark) { '{0,4}) {1}   {2}' -f $n, $_.Name.PadRight($w), $(if ($_.Remark -like 'kept up to date*') { Get-Green $_.Remark } else { $_.Remark }) } else { '{0,4}) {1}' -f $n, $_.Name }
    }) + @($a.Under))
}
function Read-Keys {   # a line, $null for Esc. A Ctrl+C does not break off a ReadKey that waits, so it looks for a key again and again
    while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }   # what was typed while the program was busy was not meant for this question
    $Host.UI.Write('> '); $G.Waiting = $true; $s = ''
    while ($true) {
        if (-not [Console]::KeyAvailable) { [Threading.Thread]::Sleep(20); continue }
        $k = [Console]::ReadKey($true)
        if ($k.Key -in 'Escape', 'Enter') { [Console]::WriteLine(); $G.Waiting = $false; return $(if ($k.Key -eq 'Enter') { $s }) }
        if ($k.Key -eq 'Backspace') {
            if (-not $s) { continue }
            $s = $s.Substring(0, $s.Length - 1)
            if ([Console]::CursorLeft) { [Console]::Write("`b `b") }
            else { $y = [Console]::CursorTop - 1; $end = [Console]::BufferWidth - 1; [Console]::SetCursorPosition($end, $y); [Console]::Write(' '); [Console]::SetCursorPosition($end, $y) }
        } else {
            $more = if ([int]$k.KeyChar -eq 22) { "$(try { Get-Clipboard } catch { })" } else { "$($k.KeyChar)" }   # Ctrl+V, where the window itself does not paste
            $more = $more -replace '[\x00-\x1f\x7f]'; $s += $more; $Host.UI.Write($more)
        }
    }
}
function Read-Reply([switch]$Again) {   # asks until there is an answer; Again: the question is on the screen already. Sets $G.Chosen, the numbers, or $G.Given, an address. $false: back
    Hide-Busy; $a = $G.Ask; if (-not $Again) { Show-Question }
    while ($true) {
        $line = Read-Keys; $G.Chosen = @(); $G.Given = ''
        if ($null -eq $line) { return $false }
        $line = $line.Trim()
        if (-not $line) { continue } elseif ($line -eq '-1') { return $false }
        if ($line -eq '?') { if ($a.Help) { Show-Help }; Show-Question; continue }
        if ($line -match '://|^((github|gitlab)\.com|codeberg\.org)/|^www\.|^git@') {   # before the numbers: there may be some in it
            if ($a.Address) { $G.Given = $line -replace '\s' -replace '^git@([^:]*):', 'https://$1/' -replace '^ssh://', 'https://'; return $true }
            Write-Out "An address is not asked for here. $(Get-Expected)"; continue
        }
        $low, $high = if ($a.Wants -eq 'days') { 0, 30 } else { 1, $a.Rows.Count }
        $numbers = @([regex]::Matches($line, '[0-9]+') | ForEach-Object { $_.Value -replace '^0+(?=.)' } | Select-Object -Unique)
        $wrong = @($numbers | Where-Object { $_.Length -gt 6 -or [int]$_ -lt $low -or [int]$_ -gt $high })
        if (-not $numbers.Count -or ($a.Wants -eq 'days' -and $wrong.Count)) { Write-Out (Get-Expected) }
        elseif ($wrong.Count) { Write-Out "There is no $($wrong -join ', ') in the list, so nothing was chosen. $(Get-Expected)" }
        elseif ($a.Wants -ne 'many' -and $numbers.Count -gt 1) { Write-Out "Only one number is needed here. $(Get-Expected)" }
        else { $G.Chosen = @($numbers | ForEach-Object { [int]$_ }); return $true }
    }
}
function Get-Expected {
    if ($G.Ask.Wants -eq 'days') { 'Type a number from 0 to 30.' } elseif ($G.Ask.Wants -eq 'many') { 'Type the numbers from the list.' }
    elseif (-not $G.Ask.Rows) { 'Paste an address that begins with https://.' } else { "Type a number from the list$(if ($G.Ask.Address) { ' or paste an address that begins with https://' })." }
}
function Show-Help {   # what helps with this question, then what helps with all of them
    Write-Out (@('') + @(& $G.Ask.Help))
    if (Test-On $Name) { Write-Out "Or leave it to your agent: it has the skill for this already. Say `"turn on automatic updates of my skills with $Name`"."; return }
    $ask = $G.Ask
    New-Question "It is easier to leave this to an agent: install this program for it as a skill and say `"turn on automatic updates of $(if ($X.Skill) { $X.Skill } else { 'browser-use' }) with $Name`". It will do everything for you."
    Add-Row 'Install the program as a skill for agents'; $G.Ask.Back = 'Back to the question'
    if (Read-Reply) { Add-OwnSkill }
    $G.Ask = $ask
}

# ---- The dialogue ----
$Perhaps = 'Perhaps it is another skill of the same name, somebody has changed it by hand, or its author has uploaded the skill anew.'
$Replace = 'Replace it with the published one and keep it up to date. Files of your own in the folder stay'
$IfNotKnown = 'If you do not know it, type ?'
function Get-Capital($S) { $S.Substring(0, 1).ToUpperInvariant() + $S.Substring(1) }
function Get-CopiesIn($Folders) {   # the beginning of a sentence
    $f = @($Folders | ForEach-Object { Get-Short $_ })
    if ($f.Count -gt 1) { "The copies in $($f -join ', ') match no version that" } else { "The copy in $f matches no version that" }
}
function Get-HelpStart {
    'These are the skills that lie in the folders of your agent programs. Type the numbers of those that are to be kept up to date by themselves, or of those whose updates you want to change or turn off: for example 1 3.'
    'Nothing changes on this computer until you have answered the questions that follow.'
}
function Get-HelpAction { 'With automatic updates the program looks once a day, in the background, whether the author has published a new version, and installs it when it has stood for some days. When they are turned off, the skill stays as it is now.' }
function Get-HelpSource { 'Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search' }
function Get-HelpStrange { 'Every version that was ever published there was compared with what lies in the folder, and none is the same. If it is another skill, or if you want to keep what was changed in it, go back. If you only want the skill as its author publishes it, replace it.' }
function Get-HelpDays { 'With 0 days a new version is installed at the next daily check. The more days, the surer it is that its mistakes have been corrected, and the longer you go without what is new in it. You can change the number at any time.' }
function Get-HelpWhere { "Many programs read skills from one folder that they share: in the list it is $Universal. Those that have a number of their own do not read it and need a copy in their own folder. Choose the programs in which you want to use the skill." }
function Get-HelpAgent { 'An agent that has this skill knows the commands of this program. It uses them only when you ask it to keep skills up to date.' }

function Get-DayWord { if ([int]$X.days -eq 1) { 'day' } else { 'days' } }
function Test-Hourly($Of, $Limit) { $Of -eq 'github.com' -and $null -ne $Limit -and -not ($Limit -and $Limit -lt (Get-Now) + 90) }   # GitHub's limit of an hour: nothing can be turned on without it either. That of its search is over in a minute
function Get-WhenOver($Limit) { if ($Limit) { "after $(Get-Text $Limit 'HH:mm')" } else { 'in an hour' } }
function Start-Updates($Report) {   # turns the skill on and says how it went. $false: it was refused
    $G.Refusal = $null; Show-Busy "$($X.Skill): turning updates on"; $skill = $X.Skill
    $well = try { Enable-Skill; (& $Report) -ne $false } catch { Write-Out "$($skill): $($_.Exception.Message)"; $false }
    Assert-NotBroken; $well
}
function Test-Well { -not ($X.error -or $X.gone -or $X.refused -or (Test-Off $X.Skill)) }   # is there nothing about the skill in hand that a person has to know?
function Write-One {
    if (-not (Test-Well)) { Write-Out "$(Get-Capital $X.Skill): $(Get-Outcome)." }
    elseif ($X.WasOn) { Write-Out (Get-Closing $X.Skill) }
    else { Write-Out "$(Get-Closing $X.Skill -New) $(Get-Standing)" }
    Write-Before; if ($G.Odd) { Write-Out $G.Odd }; Write-LeftAlone
}
function Write-Row {   # one of many. Of one that was on already there is something to say only if it does not go well
    if ($X.WasOn -and (Test-Well) -and -not $G.WasThere) { return }
    $said = Get-Outcome; $said = if ($said -ne 'up to date') { "; $said" }
    Write-Out "$($X.Skill.PadRight($G.Column))   $(Get-Green "kept up to date from $(Get-Label)")$said"; Write-Before '    '; Write-LeftAlone '    '
}
function Get-Closing($Skills, [switch]$New) {   # how it went, in the same words for one skill and for many. New: some of them were not on before
    if ($New) { "Done. Automatic updates are on: $($Skills -join ', ')." } else { "Done. New versions now wait $($X.days) $(Get-DayWord): $($Skills -join ', ')." }
}
function Add-OwnSkill {   # the program's own skill for agents. It may be asked for in the middle of another question, so what is in hand stays as it is
    $keep = $X.Clone(); $kept = @{}; $of = 'Ask', 'Days', 'Into', 'NamedFor', 'Notes', 'Meant', 'Free', 'Strange', 'Taken', 'Odd', 'Agreed', 'Limit', 'Refusal', 'Proved', 'Similar', 'Unseen', 'Lost', 'GoneFrom', 'Patient', 'Replacing', 'FromThere', 'Everywhere', 'Latest', 'Gives', 'WasThere', 'Copies'
    foreach ($k in $of) { $kept[$k] = $G[$k] }
    try {
        Show-Busy 'Installing the skill for agents'
        Start-Skill $Name; $X.host = 'github.com'; $X.repo = "$Owner/$Name"; $X.path = "skills/$Name"; $G.Days = $null
        $G.Meant = @(Get-Installable | ForEach-Object { $_.Name }); Set-Targets; [void](Test-Targets)
        [void](Start-Updates 'Write-Places')
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; foreach ($k in $of) { $G[$k] = $kept[$k] } }
}
function Confirm-Copies {   # the program itself proposes this source. Are the copies at hand from there? If not, a person has to say what to do with them. 'yes', 'back', 'no': this source cannot be taken, it has been said why
    Show-Busy "$($X.Skill): comparing your copy with what is published"; Clear-Address
    switch (Test-Copies) {
        'silent' { Write-Out "$(Get-WhyNot)."; return 'no' }
        'none' { Write-Out $G.Wrong; return 'no' }
        'some' {
            if (-not $G.Strange) { return 'yes' }
            New-Question "$(Get-CopiesIn $G.Strange) $(Get-Label) has ever published. Your other copies are from there." $Perhaps
            Add-Row $Replace; Add-Row 'Leave it as it is'
        }
        'strange' {
            New-Question "$(Get-CopiesIn $G.Strange) $(Get-Label) has ever published." $Perhaps
            Add-Row $Replace; $G.Ask.Back = 'Back, change nothing'
        }
    }
    $G.Ask.Help = 'Get-HelpStrange'; if (-not (Read-Reply)) { return 'back' }
    if ($G.Chosen[0] -eq 1) { $G.Repair = $true; $G.Agreed = $G.Strange }
    'yes'
}
function Save-Offers($Result) {   # Result of Find-Searched: keeps what is to be shown in $G.Found: the sources in Offer, their Rows, and what is to be said before them
    $first = if ($Result) { "$($X.host)/$($X.repo)" }; $before = @(); $offer = @()
    if (-not $Result -and ($null -eq $Result -or $null -ne $G.Limit)) { $before += "$(Get-WhyNot)." }
    if ($X.Elsewhere) { $before += Get-Capital "$(Get-Foreign)." }
    if ($G.GoneFrom) { $before += "$($G.GoneFrom) had it, but has no such skill now." }
    if ($G.Proved) {
        $offer = @($G.Proved)
        if (-not $first) { $before += if ($offer.Count -gt 1) { 'All of these have published this very version, but it is not certain which of them is the author.' } else { 'This one has published this very version, but it is not certain that it is the author.' } }
    } elseif ($G.Similar) {
        $offer = @($G.Similar)
        $before += 'These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one.'
    }
    if (-not $first) { $before += @(Get-NotSeen) }
    $us = [Globalization.CultureInfo]::InvariantCulture
    $offer = @($offer | Sort-Object @{ e = { "$($_.host)/$($_.repo)" -ne $first } }, @{ e = 'Installs'; Descending = $true }, repo)
    $rows = @($offer | ForEach-Object {
        $l = @(if ($_.Installs) { "$($_.Installs.ToString('N0', $us)) install$(if ($_.Installs -ne 1) { 's' })" }; if ($_.Stars) { "$($_.Stars.ToString('N0', $us)) star$(if ($_.Stars -ne 1) { 's' })" }
            if ($_.Born) { "since $(Get-Text $_.Born 'yyyy-MMM')"; if ($_.Born -ge $G.Now - $Month) { 'new' } }; if ($_.Fork) { 'a fork' }; if ($_.Link) { 'your copy links to it' }) -join ', '
        if ("$($_.host)/$($_.repo)" -eq $first) { $l += ": $($G.Reason)" }
        @{ Name = Get-Label $_; Remark = $l }
    })
    $G.Found[$X.Skill] = @{ Offer = $offer; Rows = $rows; Before = $before; Proved = [bool]($G.Proved -and -not $X.Elsewhere); Why = "$(Get-WhyLeft $Result)" }
}
function Select-Source([switch]$Skip) {   # finds out, with the person, where the skill is updated from; Skip: it is one of several. 'yes', 'back', 'skip', 'no': it cannot be done, it has been said why
    $skill = $X.Skill; $G.AskedSource = $false
    if (-not $G.Found[$skill] -or $Skip) {
        Show-Busy "$($skill): looking for where to update it from"
        switch (Find-Recorded) {
            'yes' { Write-Out '', (Get-Green "$skill will be kept up to date from $(Get-Label)"); $a = Confirm-Copies; if ($a -ne 'no') { return $a } }
            'silent' { Write-Out "$(Get-WhyNot)."; if (Test-Hourly $X.host $G.Limit) { return 'no' } }
            'unlike' { $G.AskedSource = $true; if ((Confirm-Copies) -eq 'yes') { return 'yes' } }   # it is written down, but the copy is not like it: another source may be
        }
    }
    if (-not $G.Found[$skill]) {
        Show-Busy "$($skill): looking for where to update it from"
        $result = Find-Searched
        if (-not $result -and (Test-Hourly $X.host $G.Limit)) { Write-Out "$(Get-WhyNot).", 'Nothing was changed.'; return 'no' }
        Save-Offers $result
    }
    $found = $G.Found[$skill]; $G.AskedSource = $true; $again = $false
    while ($true) {
        if (-not $again) {
            New-Question $found.Before "Where to update $skill from?$(if (-not $found.Rows) { ' It was not found.' })"
            $G.Ask.Rows = @($found.Rows); $G.Ask.Address = $true; $G.Ask.Help = 'Get-HelpSource'
            if ($Skip) { Add-Row 'Skip this skill'; $G.Ask.Back = 'Back to the list of skills' }
            $G.Ask.Under = "$(if ($G.Ask.Rows) { 'Or paste' } else { 'Paste' }) the address of the skill's page.$(if (-not $found.Rows) { " $IfNotKnown" })"
        }
        if (-not (Read-Reply -Again:$again)) { return 'back' }
        $again = $false
        if ($G.Given) {
            Show-Busy 'Checking the address'
            try { Read-Address $G.Given } catch { Write-Out "$(Get-Capital ($_.Exception.Message -replace ' Nothing was changed\.$')) $IfNotKnown"; $again = $true; continue }
            if (-not (Find-Given)) {
                $more = if ($G.Wrong -ceq (Get-WhyNot)) { 'Paste it again in a while.' } elseif ($G.Wrong -like '*was not found*') { "Check the address and paste it again. $IfNotKnown" } elseif ($G.Wrong -like '*the address of*') { $IfNotKnown } else { "Paste another address. $IfNotKnown" }
                Write-Out "$(Get-Capital $G.Wrong). $more"; $again = $true; continue
            }
            Show-Busy "$($X.Skill): comparing your copy with what is published"; Clear-Address; $a = 'no'
            switch (Find-WhereItLies) {
                'silent' { Write-Out "$(Get-WhyNot)." }
                'nowhere' { Write-Out $G.Taken }
                'yes' { $G.Repair = -not $G.FromThere; Write-Out "$(if ($G.FromThere) { 'It fits' } else { 'Your copy is not from there, it will be replaced' }): $(Get-SourceInFull)"; $a = 'yes' }
            }
        } elseif ($G.Chosen[0] -gt $found.Rows.Count) { return 'skip' }
        else { Use-Source $found.Offer[$G.Chosen[0] - 1]; $a = Confirm-Copies }
        if ($a -eq 'yes') { return 'yes' }
    }
}
function Read-Days($Before) {   # Before: lines to be said first. $false: back
    New-Question @(if ($Before) { $Before }) 'New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.'
    $G.Ask.Wants = 'days'; $G.Ask.Help = 'Get-HelpDays'; $G.Ask.Under = "We recommend $Wait days. How many days to wait? From 0 to 30"
    if (-not (Read-Reply)) { return $false }
    $G.Days = $G.Chosen[0]; $true
}
function Test-Days($N) { "$N" -match '^([0-9]|[12][0-9]|30)$' }
function Disable-Skills($Skills) {
    $never = @{}; $gone = @(foreach ($s in $Skills) { if (-not $G.Broken -and (Test-On $s)) { Show-Busy "$($s): turning updates off"; $nowhere = Remove-Skill $s; if ($nowhere) { $never[$s] = $nowhere }; if (-not (Test-On $s)) { $s } } })
    if ($gone) { Write-Out '', "Done. Automatic updates are off: $($gone -join ', '). $(if ($gone.Count -eq 1) { if ($never.Count) { @($never.Values)[0] } else { 'The skill itself stays in its place.' } } else { "The skills themselves stay in their places.$(foreach ($s in $never.Keys) { " $($s): $($never[$s])" })" })" }
    Write-Out @(Show-Moved)
    Assert-NotBroken
}
function Set-One {   # one skill, which is not on. $false: back
    if (-not (Get-Copy $X.Skill -Straight)) { Write-Out '', "$($X.Skill) is a link to where somebody develops it, so it is left alone."; return $false }
    while ($true) {
        if ((Select-Source) -ne 'yes') { return $false }
        if (Read-Days) { break }
        if (-not $G.AskedSource) { return $false }   # there was no question before this one
    }
    [void](Start-Updates 'Write-One'); $true
}
function Edit-One($Skill) {   # one that is on. $false: back
    while ($true) {
        Start-Skill $Skill; [void](Read-State "$Root\$Skill")
        New-Question (Get-Green "$Skill is kept up to date from $(Get-Label)") "$(Get-Standing) New versions wait $($X.days) $(Get-DayWord)."
        Add-Row 'Change how long they wait'; Add-Row 'Turn automatic updates off'; $G.Ask.Help = 'Get-HelpAction'
        if (-not (Read-Reply)) { return $false }
        if ($G.Chosen[0] -eq 2) { Disable-Skills $Skill; return $true }
        if (Read-Days) { [void](Start-Updates 'Write-One'); return $true }
    }
}
function Split-Unclear($Unclear) {   # of these skills: into $G.ToAsk those that a person is to be asked about, into $G.Unfound the others; one that is found after all is turned on
    $G.ToAsk = @(); $G.Unfound = @()
    foreach ($s in $unclear) {
        if ($G.StoppedBy) { break }
        Start-Skill $s; $G.Limit = $null
        if (-not $G.Found[$s].Proved) {
            $G.GoneFrom = ''; $found = Search-Again
            if ('same' -ne $found) {   # in this order: a yes on the left would make a yes of the word
                if ($found) { [void](Start-OneOfMany); continue }
                if (Test-Hourly $X.host $G.Limit) { $G.StoppedBy = @{ Limit = $G.Limit }; break }
                if ($G.Proved) { Save-Offers $found }
            }
        }
        if (-not $G.AllMeant -or $G.Found[$s].Proved) { $G.ToAsk += $s } elseif ($G.Found[$s].Why) { Write-Out "$($s): $($G.Found[$s].Why)" } else { $G.Unfound += $s }
    }
}
function Write-ManyClosing {   # what is said at the end
    $unfound = @($G.Unfound)
    if ($unfound.Count -gt 1) { Write-Out "It was not found where these come from, so they were left out: $($unfound -join ', '). To turn one on, choose it by its number." }
    elseif ($unfound) { Write-Out "It was not found where this one comes from, so it was left out: $unfound. To turn it on, choose it by its number." }
    if ($G.StoppedBy) {
        $X.host = 'github.com'; $G.Limit = $G.StoppedBy.Limit
        Write-Out "$(Get-WhyNot).", "$(if ($G.Turned) { "Automatic updates are on: $($G.Turned -join ', '). " })Choose the rest again $(Get-WhenOver $G.Limit): the program will go on from the same place."
    } elseif ($G.Turned) { $X.days = $G.Days; Write-Out (Get-Closing $G.Turned -New:$G.TurnedNew) } else { Write-Out 'Nothing was changed.' }
}
function Enable-Many($Picked, $Before) {   # turns them on, by itself as far as it can. Before: lines to be said first. $G.AllMeant: nobody has named them one by one, so only those are asked about whose source is proved but not certain. $false: back
    if (-not (Read-Days $Before)) { return $false }
    $G.Patient = $true; $G.StoppedBy = $null; $G.Turned = @(); $G.TurnedNew = $false; $unclear = @(); $nth = 0
    $G.Column = ($Picked | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum; Write-Out ''
    foreach ($s in $Picked) {
        $nth++; Start-Skill $s; $G.Limit = $null
        if (Test-On $s) { [void](Read-State "$Root\$s"); $X.id = '' }
        elseif (-not (Get-Copy $s -Straight)) { Write-Out "$($s): left out, it is a link to where somebody develops it."; continue }
        else {
            Show-Busy "$($s): looking for where to update it from, $nth of $($Picked.Count)"
            $found = Find-Source
            if (-not $found) {
                if (Test-Hourly $X.host $G.Limit) { $G.StoppedBy = @{ Limit = $G.Limit }; break }
                Save-Offers $found; $unclear += $s; continue
            }
        }
        if (-not (Start-OneOfMany)) { break }
    }
    Split-Unclear $unclear
    foreach ($s in $G.ToAsk) {
        if ($G.StoppedBy) { break }
        Start-Skill $s; $G.Limit = $null; $a = Select-Source -Skip
        if ($a -eq 'back') { break } elseif ($a -eq 'yes') { [void](Start-OneOfMany) }
        elseif ($a -eq 'no' -and (Test-Hourly $X.host $G.Limit)) { $G.StoppedBy = @{ Limit = $G.Limit } }
    }
    Write-ManyClosing
    $true
}
function Start-OneOfMany {   # $false: GitHub's limit has come
    $on = Test-On $X.Skill
    if (Start-Updates 'Write-Row') { $G.Turned += $X.Skill; if (-not $on) { $G.TurnedNew = $true } }
    elseif ($G.Refusal -and (Test-Hourly $G.Refusal.Host $G.Refusal.Limit)) { $G.StoppedBy = @{ Limit = $G.Refusal.Limit }; return $false }
    $true
}
function Select-Everyone($Mine) {   # all skills, but as Add-All does: without those that are nothing but links to where somebody develops them
    foreach ($s in $Mine) { if ((Test-On $s) -or (Get-Copy $s -Straight)) { $s } }
}
function Get-LeftOut($Mine, $Picked) {
    $out = @($Mine | Where-Object { $_ -cnotin $Picked })
    if (-not $out) { return '' }
    if ($out.Count -eq 1) { "Left out: $out, a link to where somebody develops it." } else { "Left out: $($out -join ', '), links to where somebody develops them." }
}
function Edit-Many($Picked) {   # what to do with several skills. $false: back
    $on = @($Picked | Where-Object { Test-On $_ }); $note = @(if ($G.LeftOut) { $G.LeftOut })
    if (-not $on) { return (Enable-Many $Picked (@("Turning automatic updates on: $($Picked -join ', ').") + $note)) }   # nothing to choose: as with a single one
    while ($true) {
        New-Skill ''
        New-Question "Chosen skills: $($Picked -join ', '). What to do with them?" $note
        Add-Row $(if ($on.Count -eq $Picked.Count) { 'Change how long new versions wait' } else { 'Turn automatic updates on' })
        Add-Row 'Turn automatic updates off'
        $G.Ask.Help = 'Get-HelpAction'; if (-not (Read-Reply)) { return $false }
        if ($G.Chosen[0] -eq 2) { Disable-Skills $on; return $true }
        if (Enable-Many $Picked) { return $true }
    }
}
function Read-OfferSkill {   # once, when the first skill has been turned on
    New-Question 'Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?'
    Add-Row 'Yes'; Add-Row 'No'; $G.Ask.Back = ''; $G.Ask.Help = 'Get-HelpAgent'
    if ((Read-Reply) -and $G.Chosen[0] -eq 1) { Add-OwnSkill }
}
function Start-Talk {
    $first = -not @(Get-TurnedOn); $all = $false
    while ($true) {
        Show-Busy 'Looking for installed skills'; New-Skill ''; $G.LeftOut = ''; $G.Days = $null; $G.Patient = $false; $G.AllMeant = $false; $G.Found = @{}; $G.Asked = @{}
        $mine = @(Get-Skills | Where-Object { Test-Name $_ })
        if (-not $mine) { Write-Out 'No skills were found in the folders of known programs. Install a skill first, then start this again.'; return }
        $rows = @(foreach ($s in $mine) { @{ Name = $s; Remark = $(if (Test-On $s) { [void](Read-State "$Root\$s"); "kept up to date from $(Get-Label)" }) } })
        $on = @($rows | Where-Object { $_.Remark } | ForEach-Object { $_.Name }); New-Skill ''
        if ($mine.Count -gt 20 -and -not $all) {
            New-Question "Installed skills: $($mine.Count), of them kept up to date: $($on.Count)."
            Add-Row 'Show all skills, to choose among them'; Add-Row 'Turn automatic updates on for all skills'; if ($on) { Add-Row 'Turn automatic updates off for all skills' }
            $G.Ask.Back = 'Exit'; $G.Ask.Help = 'Get-HelpStart'; if (-not (Read-Reply)) { return }
            if ($G.Chosen[0] -eq 1) { $all = $true; continue }
            elseif ($G.Chosen[0] -eq 2) {
                $G.AllMeant = $true; $picked = @(Select-Everyone $mine); $G.LeftOut = Get-LeftOut $mine $picked
                if (-not $picked) { Write-Out '', $G.LeftOut; continue }
                if (-not (Enable-Many $picked $G.LeftOut)) { continue }
            } else {
                New-Question "Turn automatic updates off for all skills? Kept up to date now: $($on -join ', ')."
                Add-Row 'Turn them off'; $G.Ask.Help = 'Get-HelpAction'; if (-not (Read-Reply)) { continue }
                Disable-Skills $on
            }
        } else {
            New-Question 'Installed skills found:'; $G.Ask.Rows = $rows; Add-Row 'Choose all'; $G.Ask.Wants = 'many'; $G.Ask.Help = 'Get-HelpStart'
            $G.Ask.Back = if ($all) { 'Back' } else { 'Exit' }; $G.Ask.Under = 'Choose skills. If you need several, type the number of each.'
            if (-not (Read-Reply)) { if ($all) { $all = $false; continue }; return }
            $numbers = @($G.Chosen); $G.AllMeant = $numbers -contains $mine.Count + 1
            $picked = @(if ($G.AllMeant) { Select-Everyone $mine }) + @($numbers | Where-Object { $_ -le $mine.Count } | ForEach-Object { $mine[$_ - 1] })   # a clone that is chosen by its number is meant
            $picked = @($mine | Where-Object { $_ -cin $picked }); if ($G.AllMeant) { $G.LeftOut = Get-LeftOut $mine $picked }
            if (-not $picked) { Write-Out '', $G.LeftOut; continue }
            if ($picked.Count -gt 1 -or ($G.AllMeant -and -not (Test-On $picked[0]))) { $done = Edit-Many $picked }
            else {
                if ($G.LeftOut) { Write-Out '', $G.LeftOut; $G.LeftOut = '' }
                if (Test-On $picked[0]) { $done = Edit-One $picked[0] } else { Start-Skill $picked[0]; $done = Set-One }
            }
            if (-not $done) { continue }
        }
        Write-NewName
        if (-not $first -or -not @(Get-TurnedOn)) { continue }
        $first = $false; if (-not (Test-On $Name)) { New-Skill ''; Read-OfferSkill }
    }
}

function Write-Refusal($Record) { Write-Out -Bad "$($Name): $($Record.Exception.Message)" }

# ---- The start ----
# While nothing has been turned on yet, each start has its mark; the last one of them clears up, as if there was none.
function Set-Mark { if (Test-Folder "$Itself\fresh") { try { [IO.File]::WriteAllText("$Itself\fresh\$PID", '') } catch { } } }
function Remove-Mark {
    if (-not (Test-Folder "$Itself\fresh")) { return }
    [IO.File]::Delete("$Itself\fresh\$PID")
    try { [IO.Directory]::Delete("$Itself\fresh") } catch { return }
    if (-not @(Get-TurnedOn)) { Remove-Folder $Root }
}
function Install-Itself {   # the program goes into its folder, if there is none there or an older one
    $have = try { Get-Number ([IO.File]::ReadAllBytes($Self)) } catch { }
    if ($have -ge $Version) { Set-Mark; return }
    if ($Me) { $b = [IO.File]::ReadAllBytes($Me) }
    else {   # it came through a pipe: there is no file to copy
        $r = Invoke-WebRequest "${Web}raw.githubusercontent.com/$Owner/$Name/main/$Name.ps1" -UseBasicParsing
        $b = if ($r.Content -is [byte[]]) { $r.Content } else { $Utf8.GetBytes($r.Content) }
        if (-not (Get-Number $b)) { throw 'the program could not be downloaded once more. Nothing was installed.' }
    }
    if (-not (Test-File $Self)) { [void][IO.Directory]::CreateDirectory("$Itself\fresh") }
    Set-Mark
    Install-Program $b
}
$usage = "$Name $Version keeps the skills of AI agents up to date, in the background.", '',
    "  $Name                                asks what to do: for people, in a terminal",
    "  $Name add <skill>                    keeps an installed skill up to date from now on",
    "  $Name add-all                        the same for every installed skill",
    "  $Name install <address> <programs>   installs a new skill into these programs, keeps it up to date",
    "  $Name status                         what is kept up to date and from where, what waits or failed",
    "  $Name remove <skill>                 turns the updates of a skill off; the skill stays",
    "  $Name remove-all                     the same for all skills; this program stays",
    "  $Name uninstall                      turns all updates off and deletes this program",
    "  $Name --version                      the version of this program",
    "",
    "  <skill>                                        the name of its folder; with add its address will do too",
    "  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg",
    "  <programs>                                     their names, for example Universal Antigravity LM Studio;",
    "                                                 Universal is the folder that most programs read. Without any,",
    "                                                 install asks, or lists those found here",
    "  --all                                          with install: all programs found here",
    "  --safe-days N                                  with install, add, add-all: how many days a new version waits,",
    "                                                 from 0 to 30; without it $Wait"
function Start-Copy($Given) {   # hands the command over to the copy in its folder, and waits for its end even after a Ctrl+C: it has to clear up, and to write to this very screen. Returns the exit code
    $list = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Self) + $Given | ForEach-Object { if ($_ -match '[\s"]|^$') { "`"$($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1')`"" } else { $_ } }
    $i = New-Object Diagnostics.ProcessStartInfo $Shell, ($list -join ' '); $i.UseShellExecute = $false
    $p = [Diagnostics.Process]::Start($i)
    try { while (-not $p.WaitForExit(200)) { } } finally { [void]$p.WaitForExit(20000) }
    $p.ExitCode
}

$modules = $env:PSModulePath
try {
    # Started by a program that PowerShell 7 has started, 5.1 would look for its own commands among the modules of 7.
    if ($PSVersionTable.PSVersion.Major -lt 6) { $env:PSModulePath = "$PSHOME\Modules" }
    $given = @($args | Where-Object { $null -ne $_ } | ForEach-Object { "$_" }); $command = "$($given[0])"; $target = ''; $programs = @(); $toAll = $false; $bad = $false
    if ("$given" -ceq '--version') { Write-Out "$Name $Version"; return }
    if ("$given" -ceq 'help' -or $given -ccontains '--help' -or $given -ccontains '-h') { Write-Out -AsItIs $usage; return }
    for ($i = 1; $i -lt $given.Count; $i++) {
        if ($given[$i] -eq '--safe-days') { $i++; if (-not (Test-Days $given[$i])) { throw '--safe-days takes a number from 0 to 30. Nothing was changed.' }; $G.Days = $given[$i] }
        elseif ($given[$i] -eq '--all') { $toAll = $true }
        elseif ($given[$i] -like '-*') { $bad = $true } elseif (-not $target) { $target = $given[$i] } elseif ($command -eq 'install') { $programs += $given[$i] } else { $bad = $true }
    }
    $form = "$($command):$([int][bool]$target)$([int][bool]"$($G.Days)")$([int]$toAll)"
    if ($bad -or $form -cnotmatch '^(add:1.0|add-all:0.0|install:1..|run:100|remove:.00|(|status|remove-all|uninstall):000)$') { Write-Out -Bad -AsItIs $usage; $G.Exit = 2; return }
    if (-not $UserHome -or -not (Test-Folder $UserHome)) { throw 'there is no home folder.' }
    $starts = $command -in 'add', 'add-all', 'install', ''
    if ($starts) {
        if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') { throw 'PowerShell is restricted on this machine. Nothing was installed.' }
        if (-not $command -and -not $Terminal) { throw "it asks questions only in a terminal. Without one say what to do: $(Get-Unbroken "$Name add <skill>"), or add-all." }
        $G.Asking = $Terminal -and (-not $command -or ($command -eq 'install' -and -not $programs -and -not $toAll))
        if (-not $command -and $Me -eq $Self) { Write-Out "$Name $Version" }
        Show-Busy 'Getting ready'; Test-Machine; Set-Mark
    } elseif (-not (Test-File $Self)) { throw 'it is not installed.' }
    if ($Me -ne $Self) {
        if ($starts) { Install-Itself }
        Stop-Screen
        if ($G.Asking) { $G.Exit = Start-Copy $given } else { & $Shell -NoProfile -ExecutionPolicy Bypass -File $Self @given; $G.Exit = $LASTEXITCODE }
        return
    }
    [Environment]::CurrentDirectory = $env:SystemRoot; Set-Location -LiteralPath $env:SystemRoot   # not to hold a folder that may have to go
    if ($starts) { Save-Moved }
    if ($command -ne 'run') { Complete-Leaving }
    switch ($command) {
        '' { Start-Talk }
        'add' { Add-One $target }
        'add-all' { Add-All; Write-NewName }
        'install' { Install-Skill }
        'status' { Show-Status }
        'remove' { Remove-One $target }
        'remove-all' { Remove-All }
        'uninstall' { Uninstall-Program }
        'run' { try { Invoke-Run $target } catch { } }
    }
} catch [OperationCanceledException] {
    $G.Exit = 1
} catch {
    Write-Refusal $_; $G.Exit = 1
} finally {
    Stop-Screen; if ($Itself) { try { Remove-Mark } catch { } }; $env:PSModulePath = $modules
    if ($Me) { exit $G.Exit }
    # From the web it runs inside a session that must not be closed. Only one that was started for this command, so that its own
    # command line names the script, is told of a refusal: it ends by itself.
    $line = [Environment]::GetCommandLineArgs() -join ' '
    if ($G.Exit -and $line -match "$Name\.ps1" -and $line -notmatch ' -noe') { $Host.SetShouldExit($G.Exit) }
}
} @args
