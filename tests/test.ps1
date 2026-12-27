# The same scenarios as test.sh. "-Schedule" also tries the real Task Scheduler, in the real home.
param([switch]$Schedule)
$ErrorActionPreference = 'Continue'   # GitHub sets Stop, and then an expected refusal ends the test
$here = Split-Path $PSScriptRoot
$work = Join-Path ([IO.Path]::GetTempPath()) ('sr-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
[void](New-Item -ItemType Directory $work); Push-Location $work   # PowerShell leaves a cache where it runs with a made-up home
$ps = "$([Environment]::SystemDirectory)\WindowsPowerShell\v1.0\powershell.exe"
$script:fails = 0; $script:n = 0
function Check($Name, $Ok) { if ($Ok) { "ok    $Name" } else { "FAIL  $Name"; $script:fails++ } }
function Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Setup-Fixture($Links) {   # a skill with links, name = target, zipped by git as the hosts do; see also Setup
    $r = "$work\repo"; if (Test-Path $r) { & cmd.exe /c rd /s /q "$r" }
    [void](New-Item -ItemType Directory -Force "$r\docs"); [IO.File]::WriteAllText("$r\SKILL.md", 'name: read-page'); [IO.File]::WriteAllText("$r\docs\guide.md", 'guide')
    git init -q $r; git -C $r add -A
    foreach ($name in $Links.Keys) {
        [IO.File]::WriteAllText("$work\target", $Links[$name])
        git -C $r update-index --add --cacheinfo "120000,$(git -C $r hash-object -w "$work\target"),$name"
    }
    $env:FIXTURE = "$work\fixture.zip"; git -C $r archive --format=zip --prefix=repo-1/ -o $env:FIXTURE (git -C $r write-tree)
    Setup false; Skill .agents\skills; Set-State "0 1000 0 $('1' * 40)"
    $t = [IO.File]::ReadAllText("$B\skilldir-refresh.ps1").Replace('    Invoke-WebRequest -Uri', @'
    if ($OutFile) { return [IO.File]::Copy($env:FIXTURE, $OutFile) }
    return @{ Content = 'aaaa' + '1' * 40 + " HEAD`0caps"; Headers = @{ Date = [DateTime]::UtcNow.ToString('r') } }
    Invoke-WebRequest -Uri
'@.TrimEnd())
    [IO.File]::WriteAllText("$B\skilldir-refresh.ps1", $t)
}
function Setup($All, $Repo = 'https://github.com/Elexort/read-page', $Path = '') {
    $script:n++; $script:H = "$work\home $script:n"; $script:B = "$script:H\.skilldir-refresh\test-skill"
    [void](New-Item -ItemType Directory -Force $script:B)
    $t = [IO.File]::ReadAllText("$here\skilldir-refresh.ps1")
    $t = $t -replace '(?m)^\$Repo = .*$', "`$Repo = '$Repo'" -replace '(?m)^\$SkillPath = .*$', "`$SkillPath = '$Path'"
    $t = $t -replace '(?m)^\$SkillName = .*$', "`$SkillName = 'test-skill'" -replace '(?m)^\$InstallAll = .*$', "`$InstallAll = `$$All" -replace '(?m)^\$Pauses = .*$', '$Pauses = 0, 0'
    [IO.File]::WriteAllText("$script:B\skilldir-refresh.ps1", $t)
}
function Skill($D) { [void](New-Item -ItemType Directory -Force "$H\$D\test-skill"); [IO.File]::WriteAllText("$H\$D\test-skill\SKILL.md", 'old'); [IO.File]::WriteAllText("$H\$D\test-skill\gone.txt", 'x') }
function Run { $keep = $env:USERPROFILE; $env:USERPROFILE = $H; try { & $ps -NoProfile -ExecutionPolicy Bypass -File "$B\skilldir-refresh.ps1" run } finally { $env:USERPROFILE = $keep } }
function Text($P) { if (Test-Path -LiteralPath $P) { [IO.File]::ReadAllText($P) } else { '' } }
function IsNew($D) { (Text "$H\$D\test-skill\SKILL.md") -match 'name: read-page' -and -not (Test-Path "$H\$D\test-skill\gone.txt") }
function IsOld($D) { (Text "$H\$D\test-skill\SKILL.md") -eq 'old' }
function State { (Text "$B\state").Trim() -split ' ' }
function Set-State($S) { [IO.File]::WriteAllText("$B\state", "$S`n") }
function Link($Path, $Target) { [void](New-Item -ItemType Directory -Force (Split-Path $Path), $Target); [void](New-Item -ItemType Junction $Path -Target $Target) }

try {
    Setup false; Skill .agents\skills; Skill .codex\skills; [void](New-Item -ItemType Directory "$H\.claude")
    Run
    Check 'a new version is noted, not installed' ((IsOld .agents\skills) -and (State)[2] -eq '0')
    Check 'nothing of it is left on disk' (-not (Test-Path "$B\tmp") -and -not (Test-Path "$B\lock"))
    $version = (State)[3]
    $before = "$(State)"; Run
    Check 'within the week it does not go online' ("$(State)" -eq $before)
    Set-State "0 $((Now) - 600000) 0 $version"; Run
    Check 'a version under a week old waits' (IsOld .agents\skills)
    Check 'and is looked at again when the week is over' ([long](State)[0] - (Now) -lt 6000)
    Set-State "0 1000 0 $('0' * 40)"; Run
    Check 'another version starts the week anew' ((IsOld .agents\skills) -and (State)[3] -eq $version)
    Set-State "99999999999 1000 0 $version"; Run
    Check 'after a week it is installed, whatever the clock said' ((IsNew .agents\skills) -and (IsNew .codex\skills))
    Check 'harnesses without the skill are left alone' (-not (Test-Path "$H\.claude\skills"))
    Check 'and it is marked as installed' ((State)[2] -eq '1')
    Skill .agents\skills; Set-State "0 1000 1 $version"; Run
    Check 'what is installed is not downloaded again' (IsOld .agents\skills)
    $busy = [IO.File]::Open("$H\.agents\skills\test-skill\SKILL.md", 'Open', 'Read', 'Read')
    Set-State "0 1000 0 $version"; Run; $busy.Dispose()
    Check 'a folder in use stays whole and is tried again in a day' ((IsOld .agents\skills) -and (State)[2] -eq '0' -and [long](State)[0] - (Now) -lt 72001)

    Setup true
    foreach ($d in '.claude', '.codex', '.gemini\config', 'dev\skills\s', 'plain\s', '.cursor\skills', '.bob\skills', '.gemini\skills') { [void](New-Item -ItemType Directory -Force "$H\$d") }
    git init -q "$H\dev"; foreach ($d in 'dev\skills\s', 'plain\s') { [IO.File]::WriteAllText("$H\$d\SKILL.md", 'old') }
    [void](New-Item -ItemType Junction "$H\.cursor\skills\test-skill" -Target "$H\dev\skills\s"); [void](New-Item -ItemType Junction "$H\.bob\skills\test-skill" -Target "$H\plain\s")
    [void](New-Item -ItemType Directory "$H\.kode"); Link "$H\.kode\skills" "$H\dev\more"
    $c = "$H\.gemini\skills\test-skill"; git clone -q https://github.com/Elexort/read-page $c
    git -C $c reset -q --hard HEAD~1; [IO.File]::WriteAllText("$c\README.md", 'mine')
    $k = "$H\.kiro\skills\test-skill"; git clone -q https://github.com/Elexort/read-page $k
    git -C $k reset -q --hard HEAD~1
    Set-State "0 1000 0 $version"; Run
    Check 'a clone is updated by git' $(git -C $k merge-base --is-ancestor $version HEAD; $LASTEXITCODE -eq 0)
    Check 'InstallAll adds it to the shared folder and to harnesses that need their own' ((IsNew .agents\skills) -and (IsNew .claude\skills) -and (IsNew .gemini\config\skills))
    Check 'but not where it would show up twice, nor to absent harnesses' (-not (Test-Path "$H\.codex\skills") -and -not (Test-Path "$H\.trae"))
    Check 'a link stays a link and its folder is updated' ((Get-Item "$H\.bob\skills\test-skill").LinkType -eq 'Junction' -and (IsNew .bob\skills))
    Check 'a link into a checkout is left alone' ((Text "$H\dev\skills\s\SKILL.md") -eq 'old')
    Check 'and nothing is added to a checkout' (-not (Test-Path "$H\dev\more\test-skill"))
    Check 'local changes in a clone survive' ((Text "$c\README.md") -eq 'mine')

    Setup false; foreach ($d in 'dots\skills\test-skill', '.claude', '.agents\skills\test-skill\sub') { [void](New-Item -ItemType Directory -Force "$H\$d") }
    git init -q "$H\dots"; [IO.File]::WriteAllText("$H\dots\skills\test-skill\SKILL.md", 'old')
    [void](New-Item -ItemType Junction "$H\.claude\skills" -Target "$H\dots\skills")
    Skill .agents\skills; (Get-Item "$H\.agents\skills\test-skill\sub").Attributes = 'Directory, ReadOnly'
    [void](New-Item -ItemType Directory "$H\outside"); [IO.File]::WriteAllText("$H\outside\f", 'x'); (Get-Item "$H\outside\f").IsReadOnly = $true
    Link "$H\.agents\skills\test-skill\link" "$H\outside"; Link "$H\.agents\skills\test-skill\loop" "$H\.agents\skills\test-skill"
    Link "$H\.bob\skills\test-skill" "$H\plain\s"; Move-Item "$H\plain\s" "$H\plain\out"; [IO.File]::WriteAllText("$H\plain\out\SKILL.md", 'old')
    [void](New-Item -ItemType Directory "$H\plain\.s.skilldir-refresh"); Move-Item "$H\plain\out" "$H\plain\.s.skilldir-refresh\out"
    Skill .codex\skills; $w = "$H\.codex\skills\.test-skill.skilldir-refresh"; [void](New-Item -ItemType Directory "$w\in"); Move-Item "$H\.codex\skills\test-skill" "$w\out"
    Set-State "$((Now) + 1000) 1000 0 $version"; Run
    Check 'a swap that was cut short is undone' ((IsOld .codex\skills) -and -not (Test-Path $w))
    Check 'behind a link too' ((IsOld .bob\skills) -and "$(Get-ChildItem -Force "$H\plain")" -eq 's')
    Set-State "0 1000 0 $version"; Run
    Check 'a checkout behind a linked parent folder is left alone' (IsOld .claude\skills)
    Check 'a read-only folder and a loop of links in the old skill are no obstacle' ((IsNew .agents\skills) -and -not (Test-Path "$H\.agents\skills\.test-skill.skilldir-refresh") -and (State)[2] -eq '1')
    Check 'files behind a link in the old skill are untouched' ((Get-Item "$H\outside\f").IsReadOnly)
    (Get-Item "$H\outside\f").IsReadOnly = $false

    Setup false 'https://github.com/exa-labs/agent-skills' '.github'; Skill .agents\skills; Run
    Set-State "0 1000 0 $((State)[3])"; Run
    Check 'a version without a SKILL.md is passed over' ((IsOld .agents\skills) -and (State)[2] -eq '1')

    Setup-Fixture @{ 'a.md' = 'b.md'; 'b.md' = 'docs/guide.md'; 'copy' = 'docs'; 'docs/z.md' = 'guide.md' }; Run
    $got = foreach ($f in 'a.md', 'b.md', 'copy\guide.md', 'copy\z.md', 'docs\z.md') { Text "$H\.agents\skills\test-skill\$f" }
    Check 'links within the skill become copies' ((IsNew .agents\skills) -and "$got" -eq 'guide guide guide guide guide')
    Setup-Fixture @{ 'a.md' = 'b.md'; 'b.md' = 'a.md' }; Run
    Check 'a version with links in a circle is passed over' ((IsOld .agents\skills) -and (State)[2] -eq '1')
    Setup-Fixture @{ 'a.md' = '../outside' }; Run
    Check 'a version with a link out of the skill is passed over' ((IsOld .agents\skills) -and (State)[2] -eq '1')

    Setup false; Link "$H\.claude" "$work\not-mounted\claude"; & cmd.exe /c rd /s /q "$work\not-mounted"; Set-State "$((Now) + 1000) 1000 0 $version"; Run
    Check 'a skill on a drive that is not mounted is waited for' (Test-Path "$B\state")
    $free = [char[]](90..68) | Where-Object { -not [IO.Directory]::Exists("${_}:\") -and [IO.DriveInfo]::GetDrives().Name -notcontains "${_}:\" } | Select-Object -First 1
    Setup false; Skill .agents\skills; [void](New-Item -ItemType Directory "$H\.claude", "$H\drive\skills")
    & subst.exe "${free}:" "$H\drive"; & cmd.exe /c mklink /j "$H\.claude\skills" "${free}:\skills" | Out-Null; & subst.exe "${free}:" /d
    Set-State "0 1000 0 $version"; Run
    Check 'a link to a drive that is gone does not stop the others' ((Get-Item "$H\.claude\skills").LinkType -eq 'Junction' -and (IsNew .agents\skills) -and (State)[2] -eq '1')
    Remove-Item -Recurse -Force "$H\.agents"; Run
    Check 'and is waited for' (Test-Path "$B\state")

    Setup false; Skill .agents\skills; $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    [void](New-Item -ItemType Directory "$H\.agents\skills\test-skill\sub"); [IO.File]::WriteAllText("$H\.agents\skills\test-skill\sub\f", 'x')
    & icacls.exe "$H\.agents\skills\test-skill\sub\f" /deny "${me}:(D)" | Out-Null; & icacls.exe "$H\.agents\skills\test-skill\sub" /deny "${me}:(DC)" | Out-Null
    Set-State "0 1000 0 $version"; Run
    Check 'a file that cannot be deleted is set aside' ((IsNew .agents\skills) -and @(Get-ChildItem -Force "$H\.agents\skills" -Filter '.test-skill.skilldir-refresh.*').Count -eq 1)
    Skill .agents\skills; Set-State "0 1000 0 $version"; Run
    Check 'and does not stop later updates' ((IsNew .agents\skills) -and (State)[2] -eq '1')
    & icacls.exe "$H\.agents" /reset /t /c /q | Out-Null

    Setup false; Link "$H\.claude\skills\test-skill" "$H\.agents\skills\test-skill"; Remove-Item "$H\.agents\skills\test-skill"; Run
    Check 'a link to a deleted skill is not' (-not (Test-Path $B))

    Setup false; $keep = $env:USERPROFILE; $env:USERPROFILE = $H; & $ps -NoProfile -ExecutionPolicy Bypass -File "$B\skilldir-refresh.ps1" remove | Out-Null; $env:USERPROFILE = $keep
    Check 'remove works from its own copy' (-not (Test-Path "$H\.skilldir-refresh"))

    Setup false 'https://github.com/exa-labs/agent-skills' 'skills/no-such'; Skill .agents\skills
    Set-State "0 1000 0 $version"; Run
    Check 'after a failure it tries again in a day' ((IsOld .agents\skills) -and [long](State)[0] - (Now) -lt 72001)

    foreach ($r in @('https://github.com/exa-labs/agent-skills', 'skills/exa-search'), @('https://gitlab.com/gitlab-org/cli', 'internal/commands/skills/bundled/assets/glab'), @('https://codeberg.org/caution/agentic-skills', 'fj-codeberg')) {
        Setup false $r[0] $r[1]; Skill .agents\skills; Run
        Check "a version is found at $r" ("$(State)" -match '^\d+ \d+ 0 [0-9a-f]{40}$')
        Set-State "0 1000 0 $((State)[3])"; Run; $t = "$H\.agents\skills\test-skill"
        Check 'and it is installed from there' ((State)[2] -eq '1' -and (Text "$t\SKILL.md") -match '(?m)^name:' -and -not (Test-Path "$t\gone.txt"))
    }

    if ($Schedule) {
        Setup false; $file = "$B\skilldir-refresh.ps1"
        $H = $env:USERPROFILE; $B = "$H\.skilldir-refresh\test-skill"; $task = "skilldir-refresh.test-skill.$env:USERNAME"
        & $ps -NoProfile -ExecutionPolicy Bypass -File $file install 2>&1 | Out-Null
        Check 'without the skill it refuses to install' (-not (Test-Path $B))
        Skill .agents\skills
        & $ps -NoProfile -ExecutionPolicy Bypass -File $file install; & $ps -NoProfile -ExecutionPolicy Bypass -File $file install | Out-Null
        Check 'it installs, twice over, as one task' ((Test-Path "$B\state") -and @(Get-ScheduledTask -TaskName "skilldir-refresh.test-skill*").Count -eq 1)
        Set-State "0 1000 0 $version"; Start-ScheduledTask -TaskName $task
        foreach ($i in 1..60) { Start-Sleep 1; if ((State)[2] -eq '1') { break } }
        Check 'the scheduler''s own start updates the skill' (IsNew .agents\skills)
        while ((Get-ScheduledTask -TaskName $task).State -eq 'Running') { Start-Sleep 1 }
        Remove-Item -Recurse -Force "$env:USERPROFILE\.agents\skills\test-skill"
        Start-ScheduledTask -TaskName $task
        foreach ($i in 1..30) { Start-Sleep 1; if (-not (Test-Path $B)) { break } }; Start-Sleep 3
        Check 'with the skill gone it removes itself' (-not (Test-Path $B) -and -not (Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue))

        Skill .agents\skills; & $ps -NoProfile -ExecutionPolicy Bypass -File $file install | Out-Null
        $t = [IO.File]::ReadAllText($file) -replace '(?m)^\$Repo = .*$', "`$Repo = 'https://github.com/Elexort/no-such-repository'" -replace '(?m)^\$Pauses = .*$', '$Pauses = 60, 60'
        [IO.File]::WriteAllText("$B\skilldir-refresh.ps1", $t)
        Set-State "0 1000 0 $version"; Start-ScheduledTask -TaskName $task
        foreach ($i in 1..20) { Start-Sleep 1; if ((State)[0] -ne '0') { break } }; Start-Sleep 3
        function Get-Runs { @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object CommandLine -like '*test-skill\skilldir-refresh.ps1*run*').Count }
        Check 'a run is waiting for its next attempt' ((Get-Runs) -gt 0)
        & $ps -NoProfile -ExecutionPolicy Bypass -File $file remove | Out-Null
        Check 'remove stops it and leaves nothing' (-not (Test-Path $B) -and (Get-Runs) -eq 0 -and (IsOld .agents\skills) -and -not (Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue))
    }
} finally {
    Pop-Location
    if ($Schedule) { Remove-Item -Recurse -Force "$env:USERPROFILE\.agents\skills\test-skill" -ErrorAction SilentlyContinue }
    if (Test-Path $work) { & cmd.exe /c rd /s /q "$work" }
}
"failures: $script:fails"; exit [int]($script:fails -gt 0)
