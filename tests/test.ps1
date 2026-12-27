# The same scenarios as test.sh. "-Schedule" also tries the real Task Scheduler, in the real home.
param([switch]$Schedule)
$ErrorActionPreference = 'Continue'   # GitHub sets Stop, and then an expected refusal ends the test
$here = Split-Path $PSScriptRoot
$work = Join-Path ([IO.Path]::GetTempPath()) ('sr-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$ps = "$([Environment]::SystemDirectory)\WindowsPowerShell\v1.0\powershell.exe"
$script:fails = 0; $script:n = 0
function Check($Name, $Ok) { if ($Ok) { "ok    $Name" } else { "FAIL  $Name"; $script:fails++ } }
function Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Setup($All, $Repo = 'https://github.com/exa-labs/agent-skills', $Path = 'skills/exa-search') {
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
function IsNew($D) { (Text "$H\$D\test-skill\SKILL.md") -match 'Exa Search' -and -not (Test-Path "$H\$D\test-skill\gone.txt") }
function IsOld($D) { (Text "$H\$D\test-skill\SKILL.md") -eq 'old' }
function State { (Text "$B\state").Trim() -split ' ' }
function Set-State($S) { [IO.File]::WriteAllText("$B\state", "$S`n") }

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
    $c = "$H\.gemini\skills\test-skill"; git clone -q https://github.com/exa-labs/agent-skills $c
    git -C $c reset -q --hard HEAD~1; Copy-Item "$c\skills\exa-search\SKILL.md" "$c\SKILL.md"; [IO.File]::WriteAllText("$c\README.md", 'mine')
    $k = "$H\.kiro\skills\test-skill"; git clone -q https://github.com/exa-labs/agent-skills $k; $latest = git -C $k rev-parse HEAD
    git -C $k reset -q --hard HEAD~1; [IO.File]::WriteAllText("$k\SKILL.md", 'untracked')
    Set-State "0 1000 0 $version"; Run
    Check 'a clone is updated by git' ((git -C $k rev-parse HEAD) -eq $latest)
    Check 'InstallAll adds it to the shared folder and to harnesses that need their own' ((IsNew .agents\skills) -and (IsNew .claude\skills) -and (IsNew .gemini\config\skills))
    Check 'but not where it would show up twice, nor to absent harnesses' (-not (Test-Path "$H\.codex\skills") -and -not (Test-Path "$H\.trae"))
    Check 'a link stays a link and its folder is updated' ((Get-Item "$H\.bob\skills\test-skill").LinkType -eq 'Junction' -and (IsNew .bob\skills))
    Check 'a link into a checkout is left alone' ((Text "$H\dev\skills\s\SKILL.md") -eq 'old')
    Check 'local changes in a clone survive' ((Text "$c\README.md") -eq 'mine')

    Setup false 'https://github.com/exa-labs/agent-skills' 'skills/no-such'; Skill .agents\skills
    Set-State "0 1000 0 $version"; Run
    Check 'after a failure it tries again in a day' ((IsOld .agents\skills) -and [long](State)[0] - (Now) -lt 72001)

    foreach ($r in @('https://github.com/Elexort/read-page', ''), @('https://gitlab.com/gitlab-org/cli', 'docs'), @('https://codeberg.org/forgejo/forgejo', 'models')) {
        Setup false $r[0] $r[1]; Skill .agents\skills; Run
        Check "a version is found at $r" ("$(State)" -match '^\d+ \d+ 0 [0-9a-f]{40}$')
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
        & $ps -NoProfile -ExecutionPolicy Bypass -File $file remove | Out-Null
    }
} finally { if (Test-Path $work) { & cmd.exe /c rd /s /q "$work" } }
"failures: $script:fails"; exit [int]($script:fails -gt 0)
