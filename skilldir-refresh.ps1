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

function Get-Skill($Commit) {   # downloads the skill and returns its folder
    $url = if ($Repo -like 'https://gitlab.com/*') { "$Repo/-/archive/$Commit/archive.zip" } else { "$Repo/archive/$Commit.zip" }
    $new = Join-Path $Tmp ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($new)
    $zip = "$new.zip"
    Get-Web $url $zip
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        # Only the skill's own files are unpacked: a link elsewhere in the repository
        # would need rights that a plain Windows user lacks.
        $prefix = ($archive.Entries[0].FullName -split '/')[0] + '/'
        if ($SkillPath) { $prefix += "$SkillPath/" }
        foreach ($e in $archive.Entries) {
            if (-not $e.FullName.StartsWith($prefix, [StringComparison]::Ordinal) -or $e.FullName.EndsWith('/')) { continue }
            $file = [IO.Path]::GetFullPath((Join-Path $new $e.FullName.Substring($prefix.Length)))
            if (-not $file.StartsWith("$new\", [StringComparison]::OrdinalIgnoreCase)) { throw 'a path leads outside' }
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file))
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $file)
        }
    } finally { $archive.Dispose() }
    $md = Get-Item -LiteralPath (Join-Path $new 'SKILL.md')
    if ($md.Length -eq 0) { throw 'empty SKILL.md' }
    $new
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

function Resolve-Link($Path) {   # follows links and junctions; $null if they lead nowhere
    foreach ($i in 1..8) {
        $item = Get-Item -LiteralPath $Path -Force
        if (-not $item.LinkType -or -not $item.Target) { return $item.FullName }
        $target = @($item.Target)[0]
        $Path = [IO.Path]::GetFullPath([IO.Path]::Combine([IO.Path]::GetDirectoryName($item.FullName), $target))
    }
    $null
}

function Get-Targets {   # real paths, without repeats
    $found = @(foreach ($d in @($Shared) + $Own + $Also) {
        $t = Join-Path $UserHome (($d -replace '/', '\') + "\$SkillName")
        if (Test-Path -LiteralPath (Join-Path $t 'SKILL.md') -PathType Leaf) {
            $real = Resolve-Link $t
            if (-not $real) { continue }
            # A link into a checkout is somebody developing the skill: hands off.
            if ($real -ne $t -and -not (Test-Path -LiteralPath (Join-Path $real '.git')) -and (Test-InGit $real)) { continue }
            $real
        } elseif ($InstallAll -and $Also -notcontains $d -and -not (Test-Path -LiteralPath $t)) {
            $harness = [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($t))
            if ($d -eq $Shared -or (Test-Path -LiteralPath $harness -PathType Container)) { $t }
        }
    })
    $found | Sort-Object -Unique
}

function Test-SkillPresent {
    foreach ($d in @($Shared) + $Own + $Also) {
        if (Test-Path -LiteralPath (Join-Path $UserHome "$d/$SkillName/SKILL.md")) { return $true }
    }
    $false
}

function Remove-Folder($Path) {   # does not follow links, unlike Remove-Item in 5.1
    if (-not [IO.Directory]::Exists($Path)) { return }
    foreach ($f in [IO.Directory]::GetFiles($Path, '*', 'AllDirectories')) { [IO.File]::SetAttributes($f, 'Normal') }
    [IO.Directory]::Delete($Path, $true)
}

function Update-Clone($Target, $Commit) {
    # A clone belongs to git: it refuses by itself when there are local changes.
    if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { return $true }
    $ErrorActionPreference = 'SilentlyContinue'   # git's stderr is not an exception
    $env:GIT_TERMINAL_PROMPT = '0'
    & git.exe -C $Target fetch -q "$Repo.git" HEAD 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { return $false }
    & git.exe -C $Target merge -q --ff-only $Commit 2>&1 | Out-Null
    $true
}

function Update-Target($Target, $New, $Commit) {   # $false: try again tomorrow
    if (Test-Path -LiteralPath (Join-Path $Target '.git')) { return Update-Clone $Target $Commit }
    # The whole folder is swapped by renaming, so it is never left half new. Renaming
    # works only within a drive; on another one the work goes on above the skills folder.
    $skills = [IO.Path]::GetDirectoryName($Target)
    $work = $Tmp
    if ([IO.Path]::GetPathRoot($Target) -ne [IO.Path]::GetPathRoot($Tmp)) {
        $work = Join-Path ([IO.Path]::GetDirectoryName($skills)) ".skilldir-refresh-$SkillName"
    }
    $id = [guid]::NewGuid().ToString('N')
    $in = Join-Path $work "$id.in"
    $out = Join-Path $work "$id.out"
    try {
        [void][IO.Directory]::CreateDirectory($work)
        [void][IO.Directory]::CreateDirectory($skills)
        Copy-Item -LiteralPath $New -Destination $in -Recurse -Force
        $had = [IO.Directory]::Exists($Target)
        if ($had) { [IO.Directory]::Move($Target, $out) }
        try { [IO.Directory]::Move($in, $Target) }
        catch { if ($had) { [IO.Directory]::Move($out, $Target) }; throw }
        $true
    } catch { $false }
    finally { if ($work -ne $Tmp) { try { Remove-Folder $work } catch { } } }
}

function Update-Self($New) {
    $s = Get-ChildItem -LiteralPath $New -Recurse -File -Filter 'skilldir-refresh.ps1' | Select-Object -First 1
    if (-not $s) { return }
    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseFile($s.FullName, [ref]$null, [ref]$errors)
    if (-not $errors) { Copy-Item -LiteralPath $s.FullName -Destination $Self -Force }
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
function Remove-Everything {
    Remove-Base
    Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false
}

function Invoke-Run {
    # The user deleted the skill everywhere: leave too.
    if (-not $InstallAll -and -not (Test-SkillPresent)) { Remove-Everything; return }

    $s = Read-State
    $now = Get-Now
    # A date further off than a week means that the clock was moved.
    if ($now -lt $s.Next -and $s.Next -le $now + $Week + 60) { return }
    $s.Next = $now + $Retry
    Write-State $s

    $latest = $null; $new = $null
    foreach ($pause in @(0) + $Pauses) {
        Start-Sleep -Seconds $pause
        try {
            $latest = Get-Latest
            if ($latest.Version -ne $s.Version) { $s.Version = $latest.Version; $s.Seen = $latest.HostNow; $s.Installed = $false }
            if (Test-Due $s $latest) { $new = Get-Skill $latest.Commit }
            break
        } catch { $latest = $null }
    }
    if (-not $latest) { Write-State $s; exit 1 }

    if ($new) {
        $ok = $true
        foreach ($t in @(Get-Targets)) { if (-not (Update-Target $t $new $latest.Commit)) { $ok = $false } }
        if (-not $ok) { Write-State $s; exit 1 }
        $s.Installed = $true
        Update-Self $new
    }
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
        try { $latest = Get-Latest } catch { throw "cannot find the skill at $Repo" }
        if (-not $had) {
            $next = if ($SafeMode) { (Get-Now) + $Week + 60 } else { 0 }
            Write-State @{ Next = $next; Seen = $latest.HostNow; Installed = $false; Version = $latest.Version }
        }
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
if ("/$SkillPath/" -match '[^A-Za-z0-9._/-]|/\.\./') { Stop-WithMessage 'bad $SkillPath' }
if ($Repo -match '(/|\.git)$|[^A-Za-z0-9._/:-]') { Stop-WithMessage 'bad $Repo: the page''s address, with no .git or / at the end' }
if ($Repo -notmatch '^https://(github\.com|gitlab\.com|codeberg\.org)/[^/]+/.+') { Stop-WithMessage '$Repo must be on github.com, gitlab.com or codeberg.org' }
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

switch ($Command) {
    'install' { Install-Everything }
    'remove' { Remove-Everything; "$SkillName is no longer updated automatically." }
    'run' {
        if (-not (Test-Path -LiteralPath $Base) -or -not (Lock-Base)) { exit 0 }
        try { Invoke-Run } finally { Unlock-Base }
    }
    default { Stop-WithMessage 'usage: skilldir-refresh.ps1 install | remove | run' }
}
