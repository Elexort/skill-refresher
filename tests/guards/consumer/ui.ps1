# what windows say, and a picture of the screen: . ui.ps1; Shot name; Tree [name of process]; Press 'text' [process]
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing
New-Item -ItemType Directory C:\t -Force | Out-Null
function Shot([string]$Name) {
    try { $b = [Windows.Forms.SystemInformation]::VirtualScreen; $m = New-Object Drawing.Bitmap $b.Width, $b.Height; $g = [Drawing.Graphics]::FromImage($m); $g.CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size); $m.Save("C:\t\$Name.png") } catch { "no picture: $_" }
}
function Get-Parts([string]$Process) {
    $root = [Windows.Automation.AutomationElement]::RootElement
    foreach ($w in $root.FindAll('Children', [Windows.Automation.Condition]::TrueCondition)) {
        $p = (Get-Process -Id $w.Current.ProcessId -ErrorAction SilentlyContinue).Name
        if ($Process -and "$p $($w.Current.Name)" -notmatch $Process) { continue }
        $w; $w.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition)
    }
}
function Tree([string]$Process) { Get-Parts $Process | ForEach-Object { $c = $_.Current; "$($c.ControlType.ProgrammaticName -replace 'ControlType.') | $($c.Name -replace '\s+', ' ') | $($c.AutomationId) | $($c.BoundingRectangle) | on=$($c.IsEnabled)" } | Select-Object -First 250 }
function Press([string]$Text, [string]$Process) {
    foreach ($e in Get-Parts $Process) {
        if ($e.Current.Name -notmatch $Text -or $e.Current.ControlType.ProgrammaticName -match 'Text|Window|Pane|Document') { continue }
        "press: $($e.Current.Name) ($($e.Current.ControlType.ProgrammaticName))"; $o = $null
        if ($e.TryGetCurrentPattern([Windows.Automation.InvokePattern]::Pattern, [ref]$o)) { $o.Invoke(); return }
        if ($e.TryGetCurrentPattern([Windows.Automation.TogglePattern]::Pattern, [ref]$o)) { $o.Toggle(); return }
        if ($e.TryGetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern, [ref]$o)) { $o.Select(); return }
    }
    "not found: $Text"
}
function Texts([string]$Process) { foreach ($e in Get-Parts $Process) { $o = $null; if ($e.TryGetCurrentPattern([Windows.Automation.TextPattern]::Pattern, [ref]$o)) { $s = $o.DocumentRange.GetText(-1); if ($s.Length -gt 300) { $s } } elseif ($e.TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern, [ref]$o) -and $o.Current.Value.Length -gt 300) { $o.Current.Value } } }
$global:Told = @{}
function News([string]$Process) { foreach ($l in Tree $Process | Where-Object { $_ -match '^(Button|Text|CheckBox|RadioButton|Hyperlink|TreeItem|ListItem|DataItem|Edit|ComboBox) \| \S' }) { $k = $l -replace '\| [-\d,]+ \|', '|' -replace '\d\d?:\d\d(:\d\d)?'; if (-not $Told[$k]) { $Told[$k] = 1; "    $l" } } }
Add-Type -Namespace Win -Name Mouse -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, System.UIntPtr e); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
function Click([int]$X, [int]$Y) { [Win.Mouse]::SetCursorPos($X, $Y) | Out-Null; Start-Sleep -Milliseconds 300; [Win.Mouse]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [Win.Mouse]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero) }
function Send-Text([string]$Keys) { [Windows.Forms.SendKeys]::SendWait($Keys); Start-Sleep -Milliseconds 400 }
function Clear-Screen11 { Get-Process WWAHost, UserOOBEBroker, CloudExperienceHost*, SystemPropertiesPerformance, WebExperienceHost*, FirstLogonAnim -ErrorAction SilentlyContinue | ForEach-Object { "ended: $($_.Name)"; Stop-Process $_ -Force -ErrorAction SilentlyContinue } }
Add-Type -Namespace Win -Name Text -UsingNamespace System.Text, System.Collections.Generic -MemberDefinition @'
public delegate bool Each(System.IntPtr h, System.IntPtr l);
[DllImport("user32.dll")] static extern bool EnumWindows(Each e, System.IntPtr l);
[DllImport("user32.dll")] static extern bool EnumChildWindows(System.IntPtr p, Each e, System.IntPtr l);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(System.IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(System.IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern System.IntPtr SendMessageTimeout(System.IntPtr h, uint m, System.IntPtr w, StringBuilder s, uint f, uint t, out System.IntPtr r);
public static List<string> All(string title) {
    var all = new List<string>(); var tops = new List<System.IntPtr>();
    EnumWindows((h, l) => { var s = new StringBuilder(500); GetWindowText(h, s, 500); if (s.ToString().IndexOf(title, System.StringComparison.OrdinalIgnoreCase) >= 0) tops.Add(h); return true; }, System.IntPtr.Zero);
    foreach (var t in tops) EnumChildWindows(t, (h, l) => { var c = new StringBuilder(200); GetClassName(h, c, 200); var s = new StringBuilder(400000); System.IntPtr r; SendMessageTimeout(h, 0x000D, (System.IntPtr)400000, s, 2, 5000, out r); all.Add(h + " " + c + " | " + s); return true; }, System.IntPtr.Zero);
    return all;
}
'@
