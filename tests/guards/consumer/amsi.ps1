# Asks the AMSI providers of this computer directly, as PowerShell does: the test virus, the text of our script, and which providers PowerShell has loaded. 0 and 1: clean; 32768 and more: a virus
Add-Type -Namespace Win -Name Amsi -MemberDefinition @'
[DllImport("amsi.dll", CharSet = CharSet.Unicode)] public static extern int AmsiInitialize(string app, out IntPtr context);
[DllImport("amsi.dll", CharSet = CharSet.Unicode)] public static extern int AmsiScanBuffer(IntPtr context, byte[] buffer, uint length, string name, IntPtr session, out int result);
'@
$c = [IntPtr]::Zero; "AMSI`tinitialize $([Win.Amsi]::AmsiInitialize('PowerShell_C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe_10.0', [ref]$c))"
function Ask($What, [byte[]]$Bytes) { $r = -1; $h = [Win.Amsi]::AmsiScanBuffer($c, $Bytes, $Bytes.Length, '', [IntPtr]::Zero, [ref]$r); "AMSI`t$What`treturns $('{0:x}' -f $h)`tresult $r" }
$e = 'X5O!P%@AP[4\PZX54(P^)7CC)7}' + '$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
Ask 'the test virus, one byte a letter' ([Text.Encoding]::ASCII.GetBytes($e))
Ask 'the test virus, two bytes a letter, as PowerShell hands over a script' ([Text.Encoding]::Unicode.GetBytes($e))
Ask 'the test line of AMSI' ([Text.Encoding]::Unicode.GetBytes('AMSI Test Sample: 7e72c3ce-861b-4339-' + '8740-0ac1484c1386'))
$ours = (Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/Elexort/skill-refresher/main/skill-refresher.ps1).Content
Ask "our script from main, $($ours.Length) letters" ([Text.Encoding]::Unicode.GetBytes($ours))
Ask 'our script with RemoteSigned' ([Text.Encoding]::Unicode.GetBytes($ours.Replace('-ExecutionPolicy Bypass', '-ExecutionPolicy RemoteSigned')))
"AMSI`tloaded in this PowerShell: $((Get-Process -Id $PID).Modules | Where-Object ModuleName -match 'amsi|MpOav' | ForEach-Object FileName)"
