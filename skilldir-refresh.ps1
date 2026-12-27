# skilldir-refresh: keeps one agent skill up to date in every harness folder.
# Windows 10 and newer, the built-in PowerShell 5.1. macOS and Linux have its twin,
# skilldir-refresh.sh: same settings, same folder lists, same rules. Change both together.
#
#   powershell -ExecutionPolicy Bypass -File skilldir-refresh.ps1 install   check this machine, then schedule updates
#   ... remove   unschedule and delete everything of ours
#   ... run      what the scheduler calls; silent
param([string]$Command)

# ---- Settings: the project that embeds this script edits these ----
$Repo = 'https://github.com/OWNER/REPO'   # public, on github.com, gitlab.com or codeberg.org
$SkillPath = ''                           # the skill's folder in the repo; empty = the root
$SkillName = 'SKILL'                      # the skill's folder name in the harnesses
$InstallAll = $false                      # $true: also add the skill to harnesses that lack it
$SafeMode = $true                         # $true: install only what stayed the latest for a week
# -------------------------------------------------------------------

# Folders are relative to the home folder. The lists are the same in both scripts.
$Shared = '.agents/skills'
# Harnesses not known to read the shared folder. $InstallAll adds the skill here.
$Own = @'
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
'@ -split '\r?\n'
# Folders of harnesses that read the shared one too, and older locations.
# The skill is updated here if it is present, never added: it would show up twice.
$Also = @'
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
'@ -split '\r?\n'

$Week = 604800
$Retry = 72000        # 20 hours: a day, less some slack, so that a daily start is never missed
$Pauses = 60, 600     # seconds before the second and the third download attempt

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # the progress bar slows downloads many times over
$UserHome = $env:USERPROFILE
$Root = Join-Path $UserHome '.skilldir-refresh'
$Base = Join-Path $Root $SkillName
$Self = Join-Path $Base 'skilldir-refresh.ps1'
$StateFile = Join-Path $Base 'state'
$Tmp = Join-Path $Base 'tmp'
# Task names are shared by all users of the machine, hence the user in it.
$TaskName = "skilldir-refresh.$SkillName.$env:USERNAME"

function Stop-WithMessage($Text) { [Console]::Error.WriteLine("skilldir-refresh: $Text"); exit 1 }
function Get-Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

# ---- State: one line, "next seen installed version" ----
# next: when to go online again, by this machine's clock; it only decides when to ask.
# seen: when we first saw this version, by the git host's clock, so that moving this
# machine's clock cannot cut the week short. A commit's own date would not do: its
# author sets it and can forge it.
function Read-State {
    $line = if (Test-Path -LiteralPath $StateFile) { [IO.File]::ReadAllText($StateFile) } else { '' }
    if ($line -match '^(\d{1,18}) (\d{1,18}) ([01]) (\S+)\s*$') {
        @{ Next = [long]$Matches[1]; Seen = [long]$Matches[2]; Installed = $Matches[3] -eq '1'; Version = $Matches[4] }
    } else { @{ Next = 0L; Seen = 0L; Installed = $false; Version = '-' } }
}
function Write-State($S) {
    [IO.File]::WriteAllText("$StateFile.new", "$($S.Next) $($S.Seen) $([int]$S.Installed) $($S.Version)`n")
    Move-Item -LiteralPath "$StateFile.new" -Destination $StateFile -Force
}

# ---- The git host ----
function Get-Web($Url, $OutFile) {
    $more = @{}
    if ($OutFile) { $more.OutFile = $OutFile }
    Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 300 @more
}

# The latest commit, the skill's version and the host's time. Downloads nothing of the
# skill itself. The version is the last commit that changed the skill's folder, so
# changes elsewhere in the repository do not count.
function Get-Latest {
    # Every git host answers this without a login or a rate limit.
    $r = Get-Web "$Repo.git/info/refs?service=git-upload-pack"
    $text = if ($r.Content -is [byte[]]) { [Text.Encoding]::ASCII.GetString($r.Content) } else { $r.Content }
    if ($text -notmatch '([0-9a-f]{40}) HEAD\x00') { throw 'no HEAD' }
    $commit = $Matches[1]
    $hostNow = [DateTimeOffset]::Parse($r.Headers['Date'], [Globalization.CultureInfo]::InvariantCulture).ToUnixTimeSeconds()
    $version = $commit
    if ($SkillPath) {
        $p = $Repo -replace '^https://[^/]+/'
        $url = switch -Wildcard ($Repo) {
            'https://github.com/*' { "https://api.github.com/repos/$p/commits?sha=$commit&path=$SkillPath&per_page=1" }
            'https://codeberg.org/*' { "https://codeberg.org/api/v1/repos/$p/commits?sha=$commit&path=$SkillPath&limit=1&stat=false&files=false&verification=false" }
            'https://gitlab.com/*' { "https://gitlab.com/api/v4/projects/$($p -replace '/', '%2F')/repository/commits?ref_name=$commit&path=$SkillPath&per_page=1" }
        }
        if ((Get-Web $url).Content -notmatch '"(?:sha|id)" *: *"([0-9a-f]{40})"') { throw 'no such folder' }
        $version = $Matches[1]
    }
    @{ Commit = $commit; Version = $version; HostNow = $hostNow }
}

# Downloads the skill and returns its folder, or '' if this version is not fit to install.
function Get-Skill($Commit) {
    $url = if ($Repo -like 'https://gitlab.com/*') { "$Repo/-/archive/$Commit/archive.zip" } else { "$Repo/archive/$Commit.zip" }
    $new = Join-Path $Tmp ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($new)
    $zip = "$new.zip"
    Get-Web $url $zip
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $links = @{}
        $prefix = ($archive.Entries[0].FullName -split '/')[0] + '/'
        if ($SkillPath) { $prefix += "$SkillPath/" }
        foreach ($e in $archive.Entries) {
            if (-not $e.FullName.StartsWith($prefix, [StringComparison]::Ordinal) -or $e.FullName.EndsWith('/')) { continue }
            $file = [IO.Path]::GetFullPath((Join-Path $new $e.FullName.Substring($prefix.Length)))
            if (-not $file.StartsWith("$new\", [StringComparison]::OrdinalIgnoreCase)) { throw 'a path leads outside' }
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file))
            if ((($e.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) {
                $reader = New-Object IO.StreamReader($e.Open())
                $links[$file] = $reader.ReadToEnd()
                $reader.Dispose()
            } else { [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $file) }
        }
    } finally { $archive.Dispose() }
    # A plain Windows user may not make links, so each becomes a copy of what it leads to.
    # It may not lead out of the skill: the version says nothing about what is there.
    while ($links.Count) {
        $ready = @{}
        foreach ($link in $links.Keys) {
            $to = [IO.Path]::GetFullPath([IO.Path]::Combine([IO.Path]::GetDirectoryName($link), $links[$link]))
            if (-not $to.StartsWith("$new\", [StringComparison]::OrdinalIgnoreCase) -or
                "$link\".StartsWith("$to\", [StringComparison]::OrdinalIgnoreCase)) { return '' }
            # What it leads to may itself be, or hold, a link that is not a copy yet: that one goes first.
            $waits = $links.Keys | Where-Object { "$_\".StartsWith("$to\", [StringComparison]::OrdinalIgnoreCase) }
            if (-not $waits -and (Test-Path -LiteralPath $to)) { $ready[$link] = $to }
        }
        if (-not $ready.Count) { return '' }
        foreach ($link in $ready.Keys) { Copy-Item -LiteralPath $ready[$link] -Destination $link -Recurse; $links.Remove($link) }
    }
    $md = Get-Item -LiteralPath (Join-Path $new 'SKILL.md') -ErrorAction SilentlyContinue
    if ($md -and $md.Length) { $new } else { '' }
}

function Test-Due($S, $Latest) {   # is it time to install what we have just seen?
    -not $S.Installed -and (-not $SafeMode -or $Latest.HostNow - $S.Seen -ge $Week)
}

# ---- Folders ----
function Test-InGit($Path) {   # is the folder inside a git checkout?
    for ($p = $Path; $p; $p = [IO.Path]::GetDirectoryName($p)) {
        if (Test-Path -LiteralPath (Join-Path $p '.git')) { return $true }
    }
    $false
}

# By type, not by the reparse attribute: files kept in a cloud folder have that one too.
function Test-Link($Item) { $Item.LinkType -in 'Junction', 'SymbolicLink' }

# Follows links anywhere in the path; the last part may be missing. $null: the drive is not there.
function Resolve-RealPath($Path) {
    foreach ($i in 1..16) {
        $real = [IO.Path]::GetPathRoot($Path)
        if (-not [IO.Directory]::Exists($real)) { return $null }
        $parts = @($Path.Substring($real.Length) -split '\\' | Where-Object { $_ })
        $link = $null
        for ($n = 0; $n -lt $parts.Count; $n++) {
            $item = Get-Item -LiteralPath (Join-Path $real $parts[$n]) -Force -ErrorAction SilentlyContinue
            if ($item -and (Test-Link $item)) { $link = @($item.Target)[0] }
            # A drive mounted as a folder is a junction too, but has no path to go to.
            if ($link -and $link -notmatch 'Volume\{') { break }
            $link = $null
            $real = Join-Path $real $parts[$n]
        }
        if (-not $link) { return $real }
        $rest = $parts[($n + 1)..$parts.Count] -join '\'
        $Path = [IO.Path]::GetFullPath([IO.Path]::Combine($real, $link, $rest))
    }
    $null
}

function Get-Places {   # where the skill is or could be, one for each known harness
    foreach ($d in @($Shared) + $Own + $Also) { Join-Path $UserHome (($d -replace '/', '\') + "\$SkillName") }
}

function Get-Targets {   # real paths, without repeats
    $realHome = Resolve-RealPath $UserHome
    $alsoPlaces = @($Also | ForEach-Object { Join-Path $UserHome (($_ -replace '/', '\') + "\$SkillName") })
    $sharedPlace = @(Get-Places)[0]
    $found = @(foreach ($t in Get-Places) {
        if (-not (Test-Path -LiteralPath (Join-Path $t 'SKILL.md') -PathType Leaf)) {
            if (-not $InstallAll -or $alsoPlaces -contains $t -or (Get-Item -LiteralPath $t -Force -ErrorAction SilentlyContinue)) { continue }
            $harness = [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($t))
            if ($t -ne $sharedPlace -and -not (Test-Path -LiteralPath $harness -PathType Container)) { continue }
        }
        $real = Resolve-RealPath $t
        if (-not $real) { continue }
        # A link into a checkout is somebody developing skills: hands off.
        if ($real -ne $realHome + $t.Substring($UserHome.Length) -and
            -not (Test-Path -LiteralPath (Join-Path $real '.git')) -and (Test-InGit $real)) { continue }
        $real
    })
    $found | Sort-Object -Unique
}

function Test-LostLink($Path) {   # is there a link on the way to it that leads nowhere, as to a drive not mounted yet?
    $real = Resolve-RealPath $Path
    if ($real -and [IO.Directory]::Exists([IO.Path]::GetDirectoryName($real))) { return $false }
    for ($p = $Path; $p.Length -gt $UserHome.Length; $p = [IO.Path]::GetDirectoryName($p)) {
        $item = Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
        if ($item -and (Test-Link $item) -and -not [IO.Directory]::Exists((Resolve-RealPath $p))) { return $true }
    }
    $false
}

function Test-SkillPresent {
    foreach ($t in Get-Places) {
        if ((Test-Path -LiteralPath (Join-Path $t 'SKILL.md')) -or (Test-LostLink $t)) { return $true }
    }
    $false
}

function Remove-Folder($Path) {   # does not follow links, unlike Remove-Item in 5.1
    if (-not [IO.Directory]::Exists($Path)) { return }
    $folder = [IO.DirectoryInfo]$Path
    $folder.Attributes = 'Directory'
    foreach ($i in $folder.GetFileSystemInfos()) {
        if (Test-Link $i) { $i.Delete() }
        elseif ($i -is [IO.DirectoryInfo]) { Remove-Folder $i.FullName }
        else { try { $i.Attributes = 'Normal' } catch { }; $i.Delete() }
    }
    $folder.Delete()
}

function Update-Clone($Target, $Version) {
    # A clone belongs to git: it refuses by itself when there are local changes.
    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { return $true }
    $ErrorActionPreference = 'SilentlyContinue'   # git's stderr is not an exception
    $env:GIT_TERMINAL_PROMPT = '0'
    & git.exe -C $Target -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60 fetch -q "$Repo.git" HEAD 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { return $false }
    & git.exe -C $Target merge -q --ff-only $Version 2>&1 | Out-Null
    $true
}

# The swap goes on next to the skill, so that both steps are renames within one drive
# and the skill is never left half new. "out" is the old copy: it is deleted only when
# the skill is in its place, and put back if the script was stopped in between.
function Get-WorkFolder($Target) { Join-Path ([IO.Path]::GetDirectoryName($Target)) ".$([IO.Path]::GetFileName($Target)).skilldir-refresh" }

function Complete-Swap($Target) {
    $work = Get-WorkFolder $Target
    if (-not [IO.Directory]::Exists($work)) { return }
    try {
        if (-not (Test-Path -LiteralPath $Target) -and [IO.Directory]::Exists("$work\out")) { [IO.Directory]::Move("$work\out", $Target) }
        Remove-Folder $work
    } catch {
        # What is in use can be neither deleted nor renamed: next time. What can never be
        # deleted must not stop later updates.
        if (Test-Path -LiteralPath $Target) { try { [IO.Directory]::Move($work, "$work.$(Get-Now)") } catch { } }
    }
}
function Complete-Swaps { foreach ($t in Get-Places) { $real = Resolve-RealPath $t; if ($real) { Complete-Swap $real } } }

# Windows does not move a folder that is in use, so the harnesses may get a version on
# different days: those that have it already must not be moved, and fail, again.
function Test-Same($A, $B) {
    $items = ([IO.DirectoryInfo]$A).GetFileSystemInfos()
    if ($items.Count -ne ([IO.DirectoryInfo]$B).GetFileSystemInfos().Count) { return $false }
    foreach ($i in $items) {
        $other = Join-Path $B $i.Name
        if (Test-Link $i) { return $false }
        if ($i -is [IO.DirectoryInfo]) {
            if (-not [IO.Directory]::Exists($other) -or -not (Test-Same $i.FullName $other)) { return $false }
        } elseif (-not [IO.File]::Exists($other) -or $i.Length -ne ([IO.FileInfo]$other).Length -or
            -not [Linq.Enumerable]::SequenceEqual([IO.File]::ReadAllBytes($i.FullName), [IO.File]::ReadAllBytes($other))) { return $false }
    }
    $true
}

function Update-Target($Target, $New, $Version) {   # $false: try again tomorrow
    if (Test-Path -LiteralPath (Join-Path $Target '.git')) { return Update-Clone $Target $Version }
    $had = [IO.Directory]::Exists($Target)
    try { if ($had -and (Test-Same $Target $New)) { return $true } } catch { }   # unreadable: not the same
    try {
        Complete-Swap $Target
        $work = Get-WorkFolder $Target
        if ([IO.Directory]::Exists($work)) { return $false }
        [void][IO.Directory]::CreateDirectory($work)
        Copy-Item -LiteralPath $New -Destination "$work\in" -Recurse -Force
        if ($had) { [IO.Directory]::Move($Target, "$work\out") }
        [IO.Directory]::Move("$work\in", $Target)
        $true
    } catch { $false }
    finally { Complete-Swap $Target }
}

function Update-Self($New) {
    if (-not (Test-Path -LiteralPath $Self)) { return }   # removed in the meantime
    foreach ($s in Get-ChildItem -LiteralPath $New -Recurse -File -Filter 'skilldir-refresh.ps1') {
        # Under another name it would look for a folder that is not there.
        if ([IO.File]::ReadAllText($s.FullName) -notmatch "(?m)^\`$SkillName = '([^']*)'" -or $Matches[1] -ne $SkillName) { continue }
        $errors = $null
        [void][Management.Automation.Language.Parser]::ParseFile($s.FullName, [ref]$null, [ref]$errors)
        if ($errors) { continue }
        Copy-Item -LiteralPath $s.FullName -Destination "$Self.new" -Force
        Move-Item -LiteralPath "$Self.new" -Destination $Self -Force
        return
    }
}

# ---- Commands ----
$script:LockFile = $null
function Lock-Base {   # Windows frees the lock by itself if the script dies
    try { $script:LockFile = [IO.File]::Open((Join-Path $Base 'lock'), 'OpenOrCreate', 'ReadWrite', 'None'); $true }
    catch { $false }
}
function Unlock-Base {
    if (-not $script:LockFile) { return }
    try { Remove-Folder $Tmp } catch { }
    $script:LockFile.Dispose()
    $script:LockFile = $null
    try { [IO.File]::Delete((Join-Path $Base 'lock')) } catch { }
}

function Remove-Base {
    Unlock-Base
    Remove-Folder $Base
    if ([IO.Directory]::Exists($Root) -and -not [IO.Directory]::GetFileSystemEntries($Root)) { [IO.Directory]::Delete($Root) }
}
function Unregister-Task {
    Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false
}
function Remove-Everything {   # by the user's command; a run may be going on
    Unregister-Task   # this does not end a run
    if (-not [IO.Directory]::Exists($Base)) { return }
    [IO.File]::Delete($Self)   # but the run stops when it sees this
    foreach ($i in 1..10) { if ($script:LockFile -or (Lock-Base)) { break }; Start-Sleep -Seconds 1 }
    if (-not $script:LockFile) { return }   # it is downloading, and deletes the folder itself afterwards
    Complete-Swaps
    try { Remove-Base } catch { [Console]::Error.WriteLine("skilldir-refresh: could not delete $Base, it is in use; delete it by hand") }
}

function Invoke-Run {
    Complete-Swaps
    # The user deleted the skill everywhere: leave too.
    if (-not $InstallAll -and -not (Test-SkillPresent)) { Unregister-Task; Remove-Base; return }

    $s = Read-State
    $now = Get-Now
    # A date further off than a week means that the clock was moved.
    if ($now -lt $s.Next -and $s.Next -le $now + $Week + 60) { return }
    $s.Next = $now + $Retry
    Write-State $s

    $latest = $null; $new = $null   # $new: the unpacked skill
    foreach ($pause in @(0) + $Pauses) {
        # A second at a time, so that "remove" does not have to wait for the end of it.
        for ($i = 0; $i -lt $pause -and (Test-Path -LiteralPath $Self); $i++) { Start-Sleep -Seconds 1 }
        if (-not (Test-Path -LiteralPath $Self)) { return }   # removed in the meantime
        try {
            $latest = Get-Latest
            if ($latest.Version -ne $s.Version) { $s.Version = $latest.Version; $s.Seen = $latest.HostNow; $s.Installed = $false }
            if (Test-Due $s $latest) { $new = Get-Skill $latest.Commit }
            break
        } catch { $latest = $null }
    }
    if (-not (Test-Path -LiteralPath $Self)) { return }
    if (-not $latest) { Write-State $s; exit 1 }

    if ($new) {
        $ok = $true
        foreach ($t in @(Get-Targets)) { if (-not (Update-Target $t $new $latest.Version)) { $ok = $false } }
        Update-Self $new
        if (-not $ok) { Write-State $s; exit 1 }
    }
    # '' is a version not fit to install: wait for the next one.
    if ($null -ne $new) { $s.Installed = $true }
    $s.Next = $now + $Week
    # Not a week old yet: come back when it is, and not a week later.
    if (-not $s.Installed) { $s.Next = $now + $Week - $latest.HostNow + $s.Seen + 60 }
    Write-State $s
}

function Register-Task {
    $system = [Environment]::SystemDirectory
    # conhost --headless: without it a console window flashes at every start.
    $action = New-ScheduledTaskAction -Execute "$system\conhost.exe" -Argument (
        "--headless `"$system\WindowsPowerShell\v1.0\powershell.exe`" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$Self`" run")
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $logon = New-ScheduledTaskTrigger -AtLogOn -User $me
    $logon.Delay = 'PT5M'   # the network may not be up yet
    $daily = New-ScheduledTaskTrigger -Daily -At '12:00' -RandomDelay (New-TimeSpan -Minutes 15)
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
        -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Hours 2)
    $who = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive -RunLevel Limited
    [void](Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $logon, $daily -Settings $settings `
        -Principal $who -Description "Keeps the agent skill $SkillName up to date" -Force)
}

function Install-Everything {
    if ([Environment]::OSVersion.Version.Build -lt 17763) { Stop-WithMessage 'Windows 10 version 1809 or newer is needed; nothing was installed' }
    if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') { Stop-WithMessage 'PowerShell is restricted on this machine; nothing was installed' }
    foreach ($scope in 'MachinePolicy', 'UserPolicy') {
        if ((Get-ExecutionPolicy -Scope $scope) -in 'Restricted', 'AllSigned') { Stop-WithMessage 'a policy forbids scripts on this machine; nothing was installed' }
    }
    if (-not (Get-Command Register-ScheduledTask -ErrorAction SilentlyContinue) -or (Get-Service Schedule).Status -ne 'Running') {
        Stop-WithMessage 'Task Scheduler is not available; nothing was installed'
    }
    if (-not $InstallAll -and -not (Test-SkillPresent)) { Stop-WithMessage "$SkillName is in no known harness folder; nothing was installed" }

    $had = Test-Path -LiteralPath $StateFile
    [void][IO.Directory]::CreateDirectory($Base)
    if (-not (Lock-Base)) { Stop-WithMessage 'an update is running; try again later' }
    try {
        Complete-Swaps
        try { $latest = Get-Latest } catch { throw "cannot find the skill at $Repo" }
        $s = Read-State
        if ($s.Version -eq '-') { $s = @{ Next = (Get-Now) + $Week + 60; Seen = $latest.HostNow; Installed = $false; Version = $latest.Version } }
        if (-not $SafeMode) { $s.Next = 0 }
        Write-State $s
        if ($PSCommandPath -ne $Self) { Copy-Item -LiteralPath $PSCommandPath -Destination $Self -Force }
        Register-Task
    } catch {
        $why = $_.Exception.Message
        if (-not $had) { Remove-Everything }
        Stop-WithMessage "$why; nothing was installed"
    } finally { Unlock-Base }
    "$SkillName will be kept up to date. To stop: powershell -ExecutionPolicy Bypass -File `"$Self`" remove"
}

if ($SkillName -notmatch '^[A-Za-z0-9_][A-Za-z0-9._-]*$') { Stop-WithMessage 'bad $SkillName' }
if ($SkillPath -match '^/|/$|//') { Stop-WithMessage 'bad $SkillPath: no / at the start or the end' }
if ("/$SkillPath/" -match '[^A-Za-z0-9._/-]|/\.\./') { Stop-WithMessage 'bad $SkillPath' }
if ($Repo -match '(/|\.git)$|[^A-Za-z0-9._/:-]') { Stop-WithMessage 'bad $Repo: the page''s address, with no .git or / at the end' }
if ($Repo -notmatch '^https://(github\.com|gitlab\.com|codeberg\.org)/[^/]+/.+') { Stop-WithMessage '$Repo must be on github.com, gitlab.com or codeberg.org' }
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

[Environment]::CurrentDirectory = $UserHome   # not to hold a folder that may have to go
switch ($Command) {
    'install' { Install-Everything }
    'remove' { Remove-Everything; "$SkillName is no longer updated automatically." }
    'run' {
        if (-not (Test-Path -LiteralPath $Base) -or -not (Lock-Base)) { exit 0 }
        try { Invoke-Run } finally {
            if (Test-Path -LiteralPath $Self) { Unlock-Base } else { try { Remove-Base } catch { } }
        }
    }
    default { Stop-WithMessage 'usage: skilldir-refresh.ps1 install | remove | run' }
}
