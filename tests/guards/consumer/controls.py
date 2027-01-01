import subprocess, sys, time
sys.path.insert(0, r'.github\workflows'); import antivirus; antivirus.news()
e = 'X5O!P%@AP[4\\PZX54(P^)7CC)7}', '$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
def ps(what, text):
    p = subprocess.run(['powershell', '-NoProfile', '-Command', text], capture_output=True, timeout=60); time.sleep(5)
    print(f'CONTROL\t{what}\texit {p.returncode}\t{(p.stdout + p.stderr).decode("utf-8", "replace").strip()[:400]!r}\t{antivirus.news() or "silent"}', flush=True); antivirus.picture('control-' + what)
ps('the test virus in the text of a script', f"$a = '{e[0]}' + '{e[1]}'; iex ('''' + $a + '''')")
ps('the test line of AMSI', "$a = 'AMSI Test Sample: 7e72c3ce-861b-4339-' + '8740-0ac1484c1386'; iex ('''' + $a + '''')")
ps('the test virus as a file', f"[IO.File]::WriteAllText('C:\\d\\eicar.com', '{e[0]}' + '{e[1]}'); Start-Sleep 4; Test-Path C:\\d\\eicar.com")
ps('the test virus as a script file', f"[IO.File]::WriteAllText('C:\\d\\eicar.ps1', '{e[0]}' + '{e[1]}'); Start-Sleep 4; Test-Path C:\\d\\eicar.ps1")
