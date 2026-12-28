function Read-Line {   # a line, or $null for Esc
    $s = ''
    while ($true) {
        $k = [Console]::ReadKey($true)
        if ($k.Key -eq 'Escape') { [Console]::WriteLine(); return $null }
        if ($k.Key -eq 'Enter') { [Console]::WriteLine(); return $s }
        if ($k.Key -eq 'Backspace') { if ($s) { $s = $s.Substring(0, $s.Length - 1); [Console]::Write("`b `b") }; continue }
        if ([int]$k.KeyChar -ge 32) { $s += $k.KeyChar; [Console]::Write($k.KeyChar) }
    }
}
$out = @("redirected: in $([Console]::IsInputRedirected) out $([Console]::IsOutputRedirected)")
foreach ($i in 1..4) { [Console]::Write('> '); $a = Read-Line; $out += if ($null -eq $a) { "$i back" } else { "$i [$a]" } }
[IO.File]::WriteAllLines("$PSScriptRoot\out.txt", $out)
