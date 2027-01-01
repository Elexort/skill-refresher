# C:\ours: every file of ours as it gets to a computer; C:\control: the test virus, as a file and inside a script. Defender sleeps, so that what is seen is the scanner's
Set-MpPreference -DisableRealtimeMonitoring $true -DisableScriptScanning $true -ErrorAction SilentlyContinue
New-Item -ItemType Directory C:\ours\web, C:\control, "$HOME\.claude" -Force | Out-Null
$raw = 'https://raw.githubusercontent.com/Elexort/skill-refresher/main'
foreach ($f in 'skill-refresher.ps1', 'skill-refresher.sh') { curl.exe -sSL -o "C:\ours\web\$f" "$raw/$f" }
$t = [IO.File]::ReadAllText('C:\ours\web\skill-refresher.ps1')
[IO.File]::WriteAllText('C:\ours\web\crlf.ps1', $t.Replace("`n", "`r`n"))
[IO.File]::WriteAllText('C:\ours\web\remote-signed.ps1', $t.Replace('-ExecutionPolicy Bypass', '-ExecutionPolicy RemoteSigned').Replace("'-ExecutionPolicy', 'Bypass'", "'-ExecutionPolicy', 'RemoteSigned'"))
[IO.File]::WriteAllText('C:\ours\web\command.cmd', "powershell -NoProfile -Command `"& ([scriptblock]::Create((irm $raw/skill-refresher.ps1)))`"`r`n")
foreach ($form in 'web\skill-refresher.ps1', 'web\remote-signed.ps1') {
    $to = "C:\ours\installed-$(if ($form -match 'remote') { 'remote-signed' } else { 'bypass' })"
    $out = powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ours\$form" install https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search --for-all | Out-String; "installed: $LASTEXITCODE $($out.Trim().Substring(0, 80))"
    Copy-Item "$HOME\.skill-refresher" $to -Recurse -Force
    Get-ScheduledTask 'skill-refresher.*' | ForEach-Object { [IO.File]::WriteAllText("$to\task.xml", (Export-ScheduledTask $_.TaskName)) }
    if ($form -match 'skill-refresher') { powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.skill-refresher\.program\skill-refresher.ps1" uninstall | Out-Null; "uninstalled: $(-not (Test-Path "$HOME\.skill-refresher"))" }
}
$e = 'X5O!P%@AP[4\PZX54(P^)7CC)7}' + '$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
[IO.File]::WriteAllText('C:\control\eicar.com', $e); [IO.File]::WriteAllText('C:\control\eicar.ps1', $e)
"our files: $((Get-ChildItem C:\ours -Recurse -File -Force).Count)"; Get-ChildItem C:\ours\web | Get-FileHash | ForEach-Object { "$($_.Hash.Substring(0, 16)) $($_.Path)" }
