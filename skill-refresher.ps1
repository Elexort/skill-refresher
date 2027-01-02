# skill-refresher: keeps the skills of AI agents up to date in the folders of all their programs, in the background.
# What it does to the computer, only when a command has asked for it: it copies itself into ~\.skill-refresher, makes its name known to the terminal (starters
# in ~\.local\bin, or its own folder in the user's PATH) and gives the system a task for each skill, at login and at noon. It needs no administrator. It asks
# GitHub, GitLab, Codeberg and skills.sh and puts files of skills, checked by their hashes, into folders of skills; it never starts them. What gives way there
# is moved to the folder for temporary files, with a note. "skill-refresher uninstall" takes all of it back but the skills. More: SECURITY.md.
# Windows 10 and newer, the built-in PowerShell 5.1. macOS and Linux have its twin, skill-refresher.sh: change both
# together. How it works: ARCHITECTURE.md. The file stays ASCII: PowerShell 5.1 reads it in the local code page.
& {   # One block: half a download does nothing, and "irm ... | iex" leaves nothing behind in the user's session.
$Version = '0.8.1'
$Name = 'skill-refresher'
# Where a guard of the computer restricts PowerShell (App Control, AppLocker for scripts), every call of .NET is refused, and with it nearly all that
# follows. So one is tried before anything else, and what is said then does with commands alone. The name of the language does not tell: PowerShell 7 has
# the restricted one also where the guard only watches. The daily start says nothing. From the web there is no exit code: "exit" would close the session
# of whoever typed it, and what sets the code at the end of this script is refused here.
try { [void][IO.Path]::GetFullPath('x') } catch {
    if ("$args" -notlike 'run *') {
        $byHand = if (Test-Path -LiteralPath "$env:USERPROFILE\.$Name\.bin") {   # the folder of the starters is there as long as the program stays
            " It is installed, but it updates nothing any more and cannot uninstall itself. To delete it by hand: its tasks in Task Scheduler, $Name.*, the folder ~\.$Name, and its entry in the PATH variable of your account or its starters in ~\.local\bin. The skills stay where they are."
        }
        Write-Host "$($Name): PowerShell is restricted on this computer, so the program cannot work here. Nothing was changed.$byHand"
    }
    if ($MyInvocation.MyCommand.ScriptBlock.File) { exit 1 } else { return }
}
# The language of Windows must not matter: to -like, -match, -replace and the tables "i" and "I" are two letters in Turkish. As LC_ALL=C in the sh script.
# It stands before the first table, which keeps the language it was made in; the end of the script puts it back, for the session of whoever typed irm | iex
$language = [Threading.Thread]::CurrentThread.CurrentCulture
[Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture
$Owner = 'Elexort'; $Number = 1513520631   # the repository the program renews itself from; the number outlives a renaming
$Web = 'https://'
$Task = '3'                                # the form of the scheduler's task; another number has every task made anew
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
# Written out in full, as PowerShell does with the name of a script: by a short name (NAME~1) the installed copy would not know itself
$UserHome = if ($env:USERPROFILE) { [IO.Path]::GetFullPath($env:USERPROFILE) }
$Root = Join-Path $UserHome ".$Name"
$Itself = Join-Path $Root '.program'          # the program and its own state; no skill has a name that begins with a dot
$Self = Join-Path $Itself "$Name.ps1"
# What every start of the installed copy asks of PowerShell, and nobody asks anywhere else. Its file never has the mark of the web, so RemoteSigned is
# enough. But that refuses a file on a share whose name has a dot, by its address and under a drive letter, and the updates would stop in silence
$Policy = if ($Root.StartsWith('\\') -or ([IO.DriveInfo]$Root).DriveType -eq 'Network') { 'Bypass' } else { 'RemoteSigned' }
# goes into the user's PATH: only what the name starts. PowerShell would take a .ps1 of the name first, and its policy forbids that
$Bin = Join-Path $Root '.bin'
$Starter = Join-Path $Bin "$Name.cmd"
$BashStarter = Join-Path $Bin $Name            # Git Bash, where many agents are, finds no .cmd by its bare name; cmd and PowerShell do not take this one
$Common = "$UserHome\$($Shared -replace '/', '\')"   # the shared folder itself
$HomeBin = Join-Path $UserHome '.local\bin'   # some other tools put this one into PATH: then the starters go there, and the name works at once
$EnvKey = 'HKCU:\Environment'
$MachineKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
$PathEntry = "%USERPROFILE%\.$Name\.bin"      # holds whatever the home folder's name has in it
$Shell = "$([Environment]::SystemDirectory)\WindowsPowerShell\v1.0\powershell.exe"
$Terminal = -not ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected)
$Painted = -not ($env:NO_COLOR -or [Console]::IsOutputRedirected -or [Console]::IsErrorRedirected)
$Day = 86400; $Month = 30 * $Day
$Wait = 2                                     # days before a new version is installed, unless a person says another number
# where things of the person's go that stand in the way. Not %TEMP%, which may have a short name that nobody finds again, and
# is another one in some sessions
$AwayTo = "$([Environment]::GetFolderPath('LocalApplicationData'))\Temp"
$Utf8 = New-Object Text.UTF8Encoding $false
$Latin = [Text.Encoding]::GetEncoding(28591)  # a letter for a byte
$Me = $MyInvocation.MyCommand.ScriptBlock.File # empty when it came from the web
$G = @{ Limit = $null; Code = 0; Cannot = ''; Lock = $null; Exit = 0; Asking = $false; Days = $null; Into = @(); Broken = $false
    Found = @{}; Kept = @{}; ARun = $false; NoLock = ''; Starts = $null
    Held = 0; Moving = $null; Waiting = $false; Asked = @{}; ToAsk = @(); Nowhere = @(); NewName = ''; GitShows = @(); StateWas = @(); NameIn = @{}
    ToldThen = @(); MovedHere = @{}; NowCut = $false; Ended = $false
    Did = @(); Mixed = @(); Tried = @(); Incomplete = ''; ToDo = @(); Former = @(); GaveWay = @(); Finished = $false; AnyMoved = $false; Something = $false
    AllMeant = $false; Replacing = $false; Everywhere = $false; Gives = @(); Copies = @(); WasThere = @(); Notes = @()
    Odd = @(); Moved = @(); Away = $null; FromThere = $false; Placing = $false; HasCome = $false; Latest = $null
    Drawn = @(); Notices = @(); BlankFirst = $false; FromMenu = $false
    Untold = ''; Repos = @{}; BranchBorn = @{}; Trees = @{}; TreeAt = @{}; Past = @{}; Before = @{}
    Big = @{}; Main = @{}; Sha256 = @{}; Pushes = @{}; Now = 0L; Silent = $null
    NamedRefs = (New-Object Collections.Hashtable ([StringComparer]::Ordinal)); Pin = $null; LeftPinned = [ordered]@{}; Unheard = @{}
    Lists = (New-Object Collections.Hashtable ([StringComparer]::Ordinal)); ListsOf = @{}; Fetched = $false }
$X = @{}                                      # the skill in hand: see "State"

# Whatever is told is written as whole paragraphs: only Get-Broken breaks a line, and only on a screen, between words, where the window ends.
# What is written stays on the screen for good, in the dialogue too, where the answered question goes first. What belongs to a question: Add-Notice and
# Write-Remark. OfQuestion: it goes with the question; only Show-Question and Write-Remark say so. A program that reads us gets UTF-8, a console every
# letter, whatever its code page
function Write-Out($Lines, [switch]$Bad, [switch]$AsItIs, [switch]$OfQuestion) {
    if (-not @($Lines).Count) { return }
    Hide-Busy
    if ($G.Asking -and -not $OfQuestion) { Clear-Question; $G.Notices = @(); if ($G.BlankFirst) { $Lines = @('') + $Lines; $G.BlankFirst = $false } }
    $text = (@($Lines) -join "`r`n") + "`r`n"
    $screen = -not ([Console]::IsOutputRedirected -or [Console]::IsErrorRedirected)
    if ($Bad) { $to = [Console]::Error; $piped = [Console]::IsErrorRedirected } else { $to = [Console]::Out; $piped = [Console]::IsOutputRedirected }
    if (-not $AsItIs) { $text = Get-Broken $text $(if (-not $piped) { try { [Console]::WindowWidth } catch { } }) }
    if ($OfQuestion) { Add-Drawn ($text.TrimEnd() -split "`r?`n") }
    if ($screen) { Write-Screen $text; return }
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
# what must not be broken: a command to be copied, a path. Its blanks are marked until Write-Out
function Get-Unbroken($Text) { "$Text".Replace(' ', [string][char]31) }
# Get-How ARGUMENTS: the command to be typed here. It is the one from the web while the program is not in its folder, or
# goes away when it ends
function Get-How {
    $with = if ($args) { " $args" }
    if ((Test-Folder "$Itself\fresh") -or -not (Test-File $Self)) {
        # Spelled just so: with -c, or as "irm ... | iex", Windows Defender takes it for a trojan. The same in README, in the skill and in the sh script.
        $from = "${Web}raw.githubusercontent.com/$Owner/$Name/main/$Name.ps1"
        return Get-Unbroken "powershell -NoProfile -Command `"& ([scriptblock]::Create((irm $from)))$with`""
    }
    $called = Get-NameIn $env:Path
    $c = if ($called -and -not $called.Theirs) { $Name }
        # it is Git Bash that will read it
        elseif ($env:MSYSTEM) { $p = $BashStarter -replace '\\', '/'; if ($p -match '^[\w:/.-]+$') { $p } else { "'$($p -replace "'", "'\''")'" } }
        elseif ($Starter -match '^[\w:\\.-]+$') { $Starter }
        # a path in quotes: PowerShell wants a "&" before it, which the command prompt does not take. This form both do
        else { "powershell -NoProfile -ExecutionPolicy $Policy -File `"$Self`"" }
    Get-Unbroken "$c$with"
}
# Get-HowAgain enable|install ...: a command to be given in place of this one, with the same wait
function Get-HowAgain { $span = @(if ("$($G.Days)") { '--safe-days', $G.Days }); Get-How @args @span }
# a path as people write it
function Get-Short($Path) {
    Get-Unbroken $(if ($Path.StartsWith("$UserHome\", 'OrdinalIgnoreCase')) { "~$($Path.Substring($UserHome.Length))" } else { $Path })
}
function Get-Now { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Get-Text($Seconds, $Format) {
    [DateTimeOffset]::FromUnixTimeSeconds($Seconds).LocalDateTime.ToString($Format, [Globalization.CultureInfo]::InvariantCulture)
}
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
            if ($NoReturns) { $p = $Latin.GetBytes($Latin.GetString($b, 0, $n).Replace("`r", '')); [void]$s.TransformBlock($p, 0, $p.Length, $p, 0) }
            else { [void]$s.TransformBlock($b, 0, $n, $b, 0) }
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
function Get-FileBlob($File) {
    try { $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete') } catch { return '' }
    try { Get-BlobOf $f $f.Length } catch { '' } finally { $f.Dispose() }
}
# slashes stay
function ConvertTo-Address($Path) {
    [Uri]::EscapeDataString($Path).Replace('%2F', '/').Replace("'", '%27').Replace('(', '%28').Replace(')', '%29').Replace('!', '%21').Replace('*', '%2A')
}
function Test-File($Path) { [IO.File]::Exists($Path) }
function Test-Folder($Path) { [IO.Directory]::Exists($Path) }
# Rows in the order of By, a text for each, by the numbers of its letters in every language. Both as [Array]: of an array of objects PowerShell else
# hands over a copy, and the rows stay as they were
function Get-Ordered($Rows, $By) {
    $sorted = @($Rows); $texts = [string[]]@($By)
    if ($sorted.Count) { [Array]::Sort([Array]$texts, [Array]$sorted, [StringComparer]::Ordinal) }
    , $sorted
}
function Join-File($Folder, $File) { "$($Folder.TrimEnd('\'))\$($File -replace '/', '\')" }

# ---- State: "key value" lines in one file for each skill; the first line is the number of the format ----
# Version, Waiting: the version is the hash of the list of the skill's files; _at is a commit to take it from, the
# latest one known to have it. waiting_at is empty if the latest version is the installed one, and is left as it was if
# what is there now has no SKILL.md: the one of the two that is asked first is where the skill was last seen in its place.
# Seen: since when the version that waits has been there without a break, in whole days before we first saw it, by the host's clock and log:
# this machine's clock may be wrong, and the date in a commit is set by its author. 0: it is to be installed at once. Day: when we last
# asked, by this machine's clock; it only decides when to ask.
# file: the version's files, now: those of the one that waits. former: the version before the installed one, or what a copy had when the skill was enabled.
# changed: the commits before and after the last update, for people.
# path: the folder of the version that is installed; there: that of the latest one. Empty: the root of the repository. They differ only while a skill
# that its author has moved and changed waits: until then unfinished copies are completed from the old folder.
# moved_from: "commit folder", where the installed version, or the one before it, lay until its author moved the skill.
# touched: the last commit that touched the folder there, by GitHub's feed; empty if it is not known.
# main: the main branch when we last saw what is there. Another one may have had for long what is new to us.
# dir: a folder that is ours, "word with folder", one line for each. The words:
#   ok -        it is updated and has the version
#   new BASE    it is to be brought to the version. BASE is the version that it has, a hash that had knows; - if that was not found; ? if nobody has looked
#               yet; ?BASE the same, and that is the one it had before the state was lost: it counts if looking finds none
#   all BASE    the same, but edited files too are to be the author's: the person has said so
#   add -       there is nothing yet
#   yes HASH    it has another text, and a person has agreed that this skill comes over it, file by file. HASH: of its SKILL.md; with
#               another one nobody has agreed
#   in HASH     quite another skill, which gives way as a whole to this one; HASH as before, or "link" if only a link goes
#   out HASH    the same, but nothing comes in its place
# had: what the author is known to have had, "version hash file"; the version is - where it is not known. With ~ before it, it is of the source that the
# skill had before; with + it came after the installed one, but something later waits by now, or it was withdrawn. By it an edit of the person's is told from a
# change of the author's. Kept while a folder is not ok, or has a version with +; that of the former version always.
# edit: "version hash file", a text that lies somewhere and that the author never had, as the host said when this version was the installed one; with + before
# the version: nobody can tell while that one waits.
# other: a folder left alone, with the hash of its SKILL.md, or with why somebody develops the skill there: "link", "source", "unsure" (Get-WhyApart).
# wrong: why a folder has not got the version yet, "word folder<TAB>why". The word: again, if trying again may help, else self: only the person can put it
# right. Without a folder it holds for all of them.
$Lists = 'dir', 'other', 'file', 'now', 'had', 'edit', 'wrong'
# id: the repository's number at the host, by which one that was renamed is known again. renamed_from: its former names, as far as we have seen. days: how
# long a version waits. task: the form of the scheduler's task that this skill has. head: the latest commit when we last asked. refused: why the version that
# waits cannot be installed. gone: why there is none any more. missing: since when the skill is in no folder, in seconds of the host's clock; after a month
# its updates are disabled. error: why the host gave no answer. checked: when we last got one.
$Keys =
    'host repo id renamed_from path there moved_from touched days task day main head version version_at waiting waiting_at seen refused former gone missing error changed checked' -split ' '
# Is it a state as Save-State writes it, from the first line to the last? The power may have gone while it was written. Whoever reads one without
# Read-State looks for its last line too.
function Test-Whole($Lines) { [bool]($Lines -and $Lines[0] -ceq '2' -and $Lines[-1] -ceq 'end') }
# A state that is not whole gives way to the one beside it. That one may be older, and what has been done since nobody knows any more: so it tells only where
# the skill comes from, where it is and what its author had before. Which version the folders have is asked anew, as if they had just been enabled: by the
# version of then they would be taken back to it. Only where that cannot be found, for the person has edited SKILL.md, the one of then is their base. If that
# state is not whole either, the skill counts as not enabled, and Show-Status says so
function Restore-State($Folder) {
    foreach ($f in "$Folder\state", "$Folder\leaving") {
        try {
            if (-not (Test-File $f) -or (Test-Whole @(Read-Lines $f))) { continue }
            $lines = @(Read-Lines "$Folder\state.before"); if (-not (Test-Whole $lines)) { continue }
            $then = $waits = ''; $lines = foreach ($line in $lines) {
                if ($line -cmatch '^version (.*)$') { $then = $Matches[1] } elseif ($line -cmatch '^waiting (.*)$') { $waits = $Matches[1] }
                if ($line -cmatch '^(version|version_at|waiting|waiting_at|seen|refused|former|gone|error|changed|head|touched|day) ') { $Matches[0] }
                elseif ($line -cmatch '^file \S* (.*)$') { "had $then $($Matches[1])", "had - $($Matches[1])" }
                elseif ($line -cmatch '^now \S* (.*)$') { "had +$waits $($Matches[1])" }   # it may have been installed since then
                elseif ($line -cmatch '^dir (ok|new|all) \??(\S*) (.*)$') {
                    $base = if ($Matches[1] -ceq 'ok') { $then } else { $Matches[2] }; $path = $Matches[3]
                    "dir new ?$(if ($base -cmatch '^\+?[0-9a-f]+$') { $base }) $path"
                } elseif ($line -cnotmatch '^(edit|wrong) ') { $line }
            }
            Write-Bytes "$Folder\state.new" $Utf8.GetBytes(($lines -join "`n") + "`n")
            Move-Over "$Folder\state.new" $f
        } catch { }   # somebody has it open: nobody knows what is in it
    }
}
# what a person has decided, of the lines of a state: where the skill comes from, how long a version waits, and which folders are ours
function Get-Decided($Lines) { @($Lines -cmatch '^(host|repo|path|days|dir) ' -creplace '^dir \S+ \S+ ', 'dir ' | Sort-Object) -join "`n" }
function Read-State($Folder, $From = 'state') {   # into $X. $false: there is none, or not a whole one
    $X.Clear(); $X.Folder = $Folder; $X.Skill = [IO.Path]::GetFileName($Folder)
    foreach ($k in $Keys) { $X[$k] = '' }
    foreach ($k in $Lists) { $X[$k] = @() }
    $file = Join-Path $Folder $From
    if (-not (Test-File $file)) { return $false }
    $lines = @(Read-Lines $file); if (-not (Test-Whole $lines)) { return $false }
    foreach ($line in $lines) {
        $k, $v = $line -split ' ', 2; $a, $b, $c = $v -split ' ', 3
        if ($k -cin $Keys) { $X[$k] = "$v" }
        elseif ($k -cin 'file', 'now') { $X[$k] += @{ Mode = $a; Hash = $b; File = $c } }
        elseif ($k -ceq 'other') { $a, $b = $v -split ' ', 2; $X.other += @{ Was = $a; Path = $b } }
        elseif ($k -ceq 'wrong') { $a, $b = $v -split "`t", 2; $X.wrong += @{ Word = ($a -split ' ', 2)[0]; Path = ($a -split ' ', 2)[1]; Why = $b } }
        elseif ($k -ceq 'dir') { $X.dir += New-Dir $a $b $c }
        elseif ($k -cin 'had', 'edit') { $X[$k] += @{ Version = $a; Hash = $b; File = $c } }
    }
    # Up to 0.8.1 the reasons stood in error, behind a mark: these two are not the host's.
    if ($X.error -match '^([! ])(.*)$') {
        $X.error = ''; $X.wrong += @{ Word = $(if ($Matches[1] -eq '!') { 'self' } else { 'again' }); Path = ''; Why = $Matches[2] }
    }
    $true
}
function New-Dir($Was, $With, $Path) { @{ Was = $Was; With = $With; Path = $Path } }   # a record of dir
function Set-Dir($List, $Record) { @($List | Where-Object { $_ -and $_.Path -ne $Record.Path }) + $Record }   # the list with this record: a folder has one
function Get-Unfinished { $X.dir | Where-Object { $_.Was -ne 'ok' } }
# What is asked about a folder's word, each question with the words for which the answer is yes: does this very skill lie there, and is it updated?
# has a person agreed that what lies there gives way? is the skill still to come there? does what lies there give way as a whole?
$Holds = 'ok', 'new', 'all'; $Agreed = 'yes', 'in', 'out'; $ToCome = 'add', 'in'; $Giving = 'in', 'out'
# had the folder of this record, where the skill is still to be put, the version that it names? Then an update of it was given up when its SKILL.md had been
# moved away already. Else nothing of the skill has been there yet
function Test-HalfUpdated($Record) { $Record.Was -eq 'add' -and $Record.With -match '^[0-9a-f]+$' }
function Add-Had($Id, $List) {   # remembers these files as those of a version
    if ($Id -notin '-', '~-' -and @($X.had | Where-Object { $_.Version -eq $Id })) { return }
    $X.had += @($List | Where-Object { $_ } | ForEach-Object { @{ Version = "$Id"; Hash = $_.Hash; File = $_.File } })
}
function Test-Gone { -not (Test-File (Join-Path $X.Folder 'state')) }   # was the skill disabled meanwhile?
# If it was, a run ends. A command that enables it goes on to its end and only writes no state any more: it came first, and what it says has to be whole
function Assert-GoAhead { if (-not $X.Adding -and (Test-Gone)) { throw 'disabled' } }
function Save-State([switch]$First) {
    if (-not $First) { Assert-GoAhead; if (Test-Gone) { return } }
    $file = Join-Path $X.Folder 'state'
    # What this start has found is kept beside it: that has been on the disk for long, and what is written now may not be there yet when the power goes.
    # What waits of the program itself the host can tell again.
    if ($X.Folder -ne $Itself -and -not $G.Kept[$X.Folder]) {
        $G.Kept[$X.Folder] = $true
        try { $was = @(Read-Lines $file); if (Test-Whole $was) { Write-Bytes "$file.before" $Utf8.GetBytes(($was -join "`n") + "`n") } } catch { }
    }
    # A name from a repository may hold a line break: it must not become a line of its own. The mark of Get-Unbroken, 31, stays, and so does the tab.
    $lines = @('2') + @(@($Keys | ForEach-Object { "$_ $($X[$_])" }) +
        @($X.dir | ForEach-Object { "dir $($_.Was) $($_.With) $($_.Path)" }) + @($X.other | ForEach-Object { "other $($_.Was) $($_.Path)" }) +
        @(foreach ($k in 'file', 'now') { $X[$k] | ForEach-Object { "$k $($_.Mode) $($_.Hash) $($_.File)" } }) +
            @(foreach ($k in 'had', 'edit') { $X[$k] | ForEach-Object { "$k $($_.Version) $($_.Hash) $($_.File)" } }) +
            @($X.wrong | ForEach-Object { "wrong $($_.Word) $($_.Path)`t$($_.Why)" }) +
            'end' | ForEach-Object { $_ -replace '[\x00-\x08\x0a-\x1e]', '?' })
    $bytes = $Utf8.GetBytes(($lines -join "`n") + "`n"); Write-Bytes "$file.new" $bytes
    Move-Over "$file.new" $file
    # By the one beside it nothing may come back that a person has just decided otherwise.
    if (-not $G.ARun -and $X.Folder -ne $Itself) {
        try {
            $then = if (Test-File "$file.before") { Get-Decided @(Read-Lines "$file.before") }
            if ($then -cne (Get-Decided $lines)) { Write-Bytes "$file.new" $bytes; Move-Over "$file.new" "$file.before" }
        } catch { }
    }
    # If it was disabled between the two, it stays so.
    if (Test-File (Join-Path $X.Folder 'leaving')) {
        try { Invoke-Patiently { [IO.File]::Delete($file) } } catch { }
        Assert-GoAhead
        if ($First) { throw "automatic updates of $($X.Skill) were disabled by another command meanwhile. Nothing was changed." }
    }
}
function Write-Bytes($File, [byte[]]$Bytes) {   # through to the disk: the power may go
    $f = [IO.File]::Create($File)
    try { $f.Write($Bytes, 0, $Bytes.Length); $f.Flush($true) } finally { $f.Dispose() }
}
# Somebody may have a file or a folder open, a reader or a scanner: then nobody can delete, move or replace it, mostly for a moment only.
function Test-Held($Record) {   # by the kind of the error: PowerShell 7 does not number each. Not: to another disk, and what .NET refuses by itself
    $e = $Record.Exception.GetBaseException()
    $e.GetType().Name -in 'IOException', 'UnauthorizedAccessException' -and $e.HResult -notin 0x80070011, 0x800700B7, 0x80131620
}
function Invoke-Patiently([scriptblock]$Do, $Seconds = 5) {
    foreach ($attempt in 1..(16 * $Seconds)) {   # one takes some 60 ms
        try { return & $Do } catch { if ($attempt -eq 16 * $Seconds -or -not (Test-Held $_)) { throw } }
        [Threading.Thread]::Sleep(50)
    }
}
# Another start of the program may look for the file at this very moment. By MoveFile it finds the former one or the new one; by Replace there is none
# for some milliseconds, and if the program is ended just then the file is lost.
function Move-Over($From, $To) {
    try { Invoke-Patiently { Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.FileIO.FileSystem]::MoveFile($From, $To, $true) } }
    catch {
        if (Test-Held $_) { throw (Get-InUse (Get-Short $To)) }
        # PowerShell 7 finds no path of 260 letters or more by it
        if (Test-File $To) { [IO.File]::Replace($From, $To, [NullString]::Value, $true) } else { [IO.File]::Move($From, $To) }
    }
}
function Get-InUse($What) { "$What is in use by another program, or may not be changed" }
function Read-Lines($File) {   # of a file that another start may be replacing or taking away: neither hinders the other
    try { $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete') } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] { return }
    try { $r = New-Object IO.StreamReader $f; while ($null -ne ($line = $r.ReadLine())) { $line } } finally { $f.Dispose() }
}

# Windows frees the lock by itself if the script dies. It may be locked by this start already. $false: somebody else has it, or nothing can be written there:
# $G.NoLock says why
function Lock-Folder($Folder) {
    if ($G.Lock -and $G.Locked -eq $Folder) { return $true }
    $at = Join-Path $Folder 'lock'; $G.NoLock = ''
    foreach ($again in $false, $true) {
        try { $G.Lock = [IO.File]::Open($at, 'OpenOrCreate', 'ReadWrite', 'None'); $G.Locked = $Folder; return $true }
        catch {
            $e = $_.Exception.GetBaseException(); if ($e.HResult -in 0x80070020, 0x80070021) { break }   # in use
            if ($again) { $G.NoLock = Get-Said $_; break }
            # one that is not as we make it is nobody's
            try { if (Test-Folder $at) { Remove-Folder $at } elseif (Test-File $at) { [IO.File]::SetAttributes($at, 'Normal') } } catch { }
        }
    }
    $false
}
function Test-Writable($Folder) {
    try { [IO.File]::Create("$Folder\try.$PID", 1, 'DeleteOnClose').Dispose(); $true } catch { $false }
}
function Unlock-Folder {
    if (-not $G.Lock) { return }
    $file = $G.Lock.Name; $G.Lock.Dispose(); $G.Lock = $null
    try { [IO.File]::Delete($file) } catch { }
}
function Wait-Lock($Folder, [switch]$ToEnable) {
    foreach ($i in 1..15) {
        if ($ToEnable) { [void][IO.Directory]::CreateDirectory($Folder) }
        if (Lock-Folder $Folder) {
            if (-not $ToEnable -or -not (Test-File "$Folder\leaving")) { return $true }
            Exit-Skill $Folder   # what a disable that was killed has left
            if (Test-File "$Folder\leaving") { throw "$(Get-InUse (Get-Short "$Folder\leaving")). Nothing was changed." }
            continue
        }
        if (-not $ToEnable -and -not (Test-Folder $Folder)) { return $false }
        Start-Sleep -Seconds 1
    }
    $false
}
# The end of a start that has worked on a skill. If that was disabled meanwhile, whoever did it may not have waited: then the rest of it is done here
function Exit-Skill($Folder) {
    if (Test-File "$Folder\leaving") {
        $before = $G.Did, $G.Finished   # a command has still to tell of that
        try { [void](Disable-Skill ([IO.Path]::GetFileName($Folder)) -Begun) } catch { }
        $G.Did, $G.Finished = $before; Unlock-Folder
    } elseif (Test-File "$Folder\state") { Unlock-Folder } else { Remove-Rest $Folder }
}
# Our own folder of a skill that is not enabled, or no longer. "leaving" goes last, and only then the lock: else another start, which has just
# enabled the skill anew, could lose its state
function Remove-Rest($Folder) {
    try { Invoke-Patiently { Remove-Folder $Folder 'lock', 'leaving'; [IO.File]::Delete("$Folder\leaving") } } catch { }
    Unlock-Folder; Remove-Empty $Folder; Remove-Empty $Root
}
function Remove-Empty($Folder) {
    try {
        Invoke-Patiently { if ((Test-Folder $Folder) -and -not [IO.Directory]::GetFileSystemEntries($Folder)) { [IO.Directory]::Delete($Folder) } }
    } catch { }
}

# ---- The hosts ----
# an answer for each: Code, Bytes, Headers, and Path, from where it came in the end
function Send-Many($Addresses, $AtOnce = 20, $Seconds = 300, $Method = 'GET', [byte[]]$Body, [switch]$Git, [switch]$Plain) {
    $all = @($Addresses); $more = @{ AtOnce = $AtOnce; Seconds = $Seconds; Method = $Method; Body = $Body; Git = $Git; Plain = $Plain }
    $answers = @(Send-Once $all @more)
    # No answer, or an error of the host's: once more.
    $open = @(for ($i = 0; $i -lt $answers.Count; $i++) { if ($answers[$i].Code -le 1 -or $answers[$i].Code -ge 500) { $i } })
    if ($open.Count) {
        Start-Sleep -Seconds $SecondTry
        $second = @(Send-Once $all[$open] @more)
        for ($i = 0; $i -lt $open.Count; $i++) { $answers[$open[$i]] = $second[$i] }
    }
    if ($all.Count) {   # the one place that notes a refusal
        $refused = @($answers | Where-Object { $_.Code -in 403, 429 })[0]; $G.Limit = if ($refused) { Get-Limit $refused }; $G.Cannot = ''
    }
    $answers
}
# Of these answers the one to be told of, for $G.Limit is that of its host: the number of the first that was refused, else of the first that
# is none. $null: all are answers
function Get-FirstBad($Answers) {
    $bad = @(for ($i = 0; $i -lt @($Answers).Count; $i++) { if (@($Answers)[$i].Code -notin 200, 404) { $i } })
    @(@($bad | Where-Object { @($Answers)[$_].Code -in 403, 429 }) + $bad)[0]
}
# A 200 that holds another thing than was asked for is no answer: the login page of a network, say. No host gives a file or an answer as a
# web page, and each answer but a file has a form of its own, also where there is nothing to tell.
function Test-Shape($Address, $Type, $Method, $Bytes) {   # is this what was asked for?
    if ($Type -like 'text/html*') { return $false }
    if ($Method -eq 'HEAD') { return $true }
    $form = switch -Wildcard ($Address) {
        '*.git/git-upload-pack' { '(?m)PACK| HEAD|not our ref|^0000'; break }
        'skills.sh/*' { '"skills" *:'; break }
        'api.github.com/search/*' { '"items" *:'; break }
        'api.github.com/*/git/trees/*' { '"truncated" *:'; break }
        'codeberg.org/api/*/git/trees/*' { '"truncated" *:'; break }
        'api.github.com/*[?]*' { '^\['; break }
        'gitlab.com/api/v4/*[?]*' { '^\['; break }
        'codeberg.org/api/*[?]*' { '^\['; break }
        'api.github.com/*' { '"full_name" *:'; break }
        'gitlab.com/api/v4/*' { '"path_with_namespace" *:'; break }
        'codeberg.org/api/*' { '"full_name" *:'; break }
        'github.com/*.atom' { '<feed'; break }
    }
    -not $form -or $Latin.GetString($Bytes) -cmatch $form
}
function Expand-Gzip([byte[]]$Bytes) {
    $out = New-Object IO.MemoryStream
    (New-Object IO.Compression.GZipStream ((New-Object IO.MemoryStream (, $Bytes)), [IO.Compression.CompressionMode]::Decompress)).CopyTo($out)
    , $out.ToArray()
}
function Send-Once($Addresses, $AtOnce, $Seconds, $Method, [byte[]]$Body, [switch]$Git, [switch]$Plain) {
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
        $batch = @($all[$i..([Math]::Min($i + $AtOnce, $all.Count) - 1)]); $nth = 0
        $tasks = @(foreach ($a in $batch) {
            $q = New-Object Net.Http.HttpRequestMessage ([Net.Http.HttpMethod]$Method), "$Web$a"
            if ($Body -or $Git) { [void]$q.Headers.TryAddWithoutValidation('Git-Protocol', 'version=2') }
            # what is asked for comes compressed where the host can; without the file, the headers say its size and hash as it lies there
            if ($Method -ne 'HEAD' -and -not $Plain) { [void]$q.Headers.TryAddWithoutValidation('Accept-Encoding', 'gzip') }
            if ($Body) {
                $q.Method = [Net.Http.HttpMethod]::Post
                $q.Content = New-Object Net.Http.ByteArrayContent (, $Body)
                [void]$q.Content.Headers.TryAddWithoutValidation('Content-Type', 'application/x-git-upload-pack-request')
            }
            $G.Client.SendAsync($q, $(
                if ($Method -eq 'HEAD') { [Net.Http.HttpCompletionOption]::ResponseHeadersRead } else { [Net.Http.HttpCompletionOption]::ResponseContentRead }
            ), $stop.Token)
        })
        foreach ($t in $tasks) { while (-not $t.IsCompleted) { [void]$t.AsyncWaitHandle.WaitOne(200) } }   # in small steps: a Ctrl+C is heard only between them
        foreach ($t in $tasks) {
            $address = $batch[$nth++]
            if ($t.Status -ne 'RanToCompletion') {   # the number is the buffer's size above, in every language of Windows
                @{ Code = $(if ("$($t.Exception)" -match '100000000') { 413 } else { 0 }); Bytes = [byte[]]@(); Headers = @{} }; continue
            }
            $h = @{}
            foreach ($e in @($t.Result.Headers) + @($t.Result.Content.Headers)) { $h[$e.Key] = @($e.Value)[0] }
            $code = [int]$t.Result.StatusCode; $bytes = $null
            if ($Method -ne 'HEAD') { $bytes = $t.Result.Content.ReadAsByteArrayAsync().Result }
            if ($bytes -and $h['Content-Encoding'] -eq 'gzip') { try { $bytes = Expand-Gzip $bytes } catch { $code = 0 } }
            if ($code -eq 200 -and -not (Test-Shape $address $h['Content-Type'] $Method $bytes)) { $code = 1 }
            @{ Code = $code; Bytes = $bytes; Headers = $h; Path = $t.Result.RequestMessage.RequestUri.AbsolutePath }
            $t.Result.Dispose()
        }
        $stop.Dispose()
    }
}
# until when it refuses, 0 if it does not say; nothing if it does not refuse. By this machine's clock: a person
# looks at that one, right or wrong
function Get-Limit($Answer) {
    if ($Answer.Code -notin 403, 429) { return }
    if ($Answer.Headers['Retry-After'] -match '^\d+$') { return (Get-Now) + [long]$Answer.Headers['Retry-After'] }
    $until = [long]"0$($Answer.Headers['x-ratelimit-reset'])"; $answered = Get-Seconds $Answer.Headers['Date']
    if ($until -and $answered) { $until - $answered + (Get-Now) } else { $until }
}
function Send-One($Address, [byte[]]$Body) {   # the answer if it is 200, else nothing; $G.Code tells
    $r = Send-Many $Address -Seconds 120 -Body $Body
    $G.Code = $r.Code
    if ($r.Code -eq 200) { $r }
}
function Get-Json($Answer) {
    $j = New-Object Web.Script.Serialization.JavaScriptSerializer
    $j.MaxJsonLength = [int]::MaxValue
    $j.DeserializeObject($Utf8.GetString($Answer.Bytes))
}
function Get-Site($Of) { switch ($Of) { 'github.com' { 'GitHub' } 'gitlab.com' { 'GitLab' } 'codeberg.org' { 'Codeberg' } default { $Of } } }
function Get-Label($Of = $X) { "$(Get-Site $Of.host): $($Of.repo)" }   # GitHub: exa-labs/agent-skills
function Get-WhyNot {   # why did the host not answer? Or Cannot, if it did and that is of no use: a sentence
    if ($G.Cannot) { $G.Cannot }
    elseif ($null -eq $G.Limit) { "$(Get-Site $X.host) did not answer, or there is no network" }
    elseif (-not $G.Limit) { "$(Get-Site $X.host) asks to wait: too many requests from this internet address; try again in an hour" }
    else { "$(Get-Site $X.host) asks to wait until $(Get-Text $G.Limit 'HH:mm'): too many requests from this internet address" }
}
function Get-Api {   # by the repository's number where the host can: a renamed one goes on, a stranger's under the old name does not
    switch ($X.host) {
        'github.com' { if ($X.id) { "api.github.com/repositories/$($X.id)" } else { "api.github.com/repos/$($X.repo)" } }
        'gitlab.com' { if ($X.id) { "gitlab.com/api/v4/projects/$($X.id)" } else { "gitlab.com/api/v4/projects/$($X.repo -replace '/', '%2F')" } }
        default { "$($X.host)/api/v1/repos/$($X.repo)" }
    }
}
function Get-Raw($Commit, $File) {   # the address of one file
    $f = ConvertTo-Address $File
    switch ($X.host) {
        'github.com' { "raw.githubusercontent.com/$($X.repo)/$Commit/$f" }
        'gitlab.com' { "gitlab.com/$($X.repo)/-/raw/$Commit/$f" }
        default { "$($X.host)/$($X.repo)/raw/commit/$Commit/$f" }
    }
}
function Test-NoRepository($Repository) {   # is it so? After too many questions GitHub says 401 to all of them, but not to this one
    $r = Send-Many "$Repository.git/info/refs?service=git-upload-pack" -Seconds 60 -Git
    $r.Code -in 401, 404, 451 -or ($r.Code -eq 403 -and $Latin.GetString($r.Bytes) -match 'disabled')   # any other 403 is a refusal
}
$OtherFormat = 'is a SHA-256 repository, and those are not supported'
function Test-OtherFormat($Repository) {   # does it keep its files under SHA-256? git says so itself. Those that do are noted in $G.Sha256
    if ($G.Sha256[$Repository]) { return $true }
    $r = Send-Many "$Repository.git/info/refs?service=git-upload-pack" -Seconds 60 -Git
    if ($r.Code -ne 200 -or -not $Latin.GetString($r.Bytes).Contains('object-format=sha256')) { return $false }
    $G.Sha256[$Repository] = 1; $true
}
function Send-Git($Question) {   # to git, about the repository in hand, which is not limited. Code 404: there is no such repository
    $r = Send-Many "$($X.host)/$($X.repo).git/git-upload-pack" -Seconds 120 -Body ([Text.Encoding]::UTF8.GetBytes($Question))
    if ($r.Code -in 401, 404 -and -not (Test-NoRepository "$($X.host)/$($X.repo)")) { $r.Code = 429 }
    $G.Code = $r.Code; $G.Limit = Get-Limit $r
    # such a repository answers with nothing
    $G.Cannot = if ($r.Code -eq 1 -and (Test-OtherFormat "$($X.host)/$($X.repo)")) { "$(Get-Label) $OtherFormat" }
    $r
}
function Get-Refs {   # sets Commit, the latest one, Branch, the main one, and HostNow
    $r = Send-Git "0014command=ls-refs`n00010009peel`n000csymrefs`n0014ref-prefix HEAD`n0000"
    if ($r.Headers['Date']) { $X.HostNow = [DateTimeOffset]::Parse($r.Headers['Date'], [Globalization.CultureInfo]::InvariantCulture).ToUnixTimeSeconds() }
    if ($r.Code -ne 200 -or $Latin.GetString($r.Bytes) -cnotmatch '(?m)^....([0-9a-f]{40}) HEAD(?: symref-target:refs/heads/(\S+))?' -or
        -not $r.Headers['Date']) { return $false }
    $X.Commit = $Matches[1]; $X.Branch = $Matches[2]
    $true
}
# What has this name in the repository in hand? Asked once in a start: 'branch', be there a tag too, 'tag', or 'neither'; $null: no answer
function Get-BranchOrTag($Ref) {
    $key = "$($X.host)/$($X.repo) $Ref"; if ($G.NamedRefs[$key]) { return $G.NamedRefs[$key] }
    $r = Send-Git ("0014command=ls-refs`n0001" + (-join @('heads', 'tags' | ForEach-Object {
        $line = "ref-prefix refs/$_/$Ref`n"; '{0:x4}{1}' -f ([Text.Encoding]::UTF8.GetByteCount($line) + 4), $line })) + '0000')
    if ($r.Code -in 401, 404) { $G.Cannot = "there is no public repository $($X.repo) on $($X.host)" }
    if ($r.Code -ne 200) { return $null }
    $there = @([Text.Encoding]::UTF8.GetString($r.Bytes) -split "`n" | ForEach-Object { $_ -replace '^\S+ ' })
    $G.NamedRefs[$key] = if ($there -ccontains "refs/heads/$Ref") { 'branch' } elseif ($there -ccontains "refs/tags/$Ref") { 'tag' } else { 'neither' }
    $G.NamedRefs[$key]
}
function Get-About([switch]$Known) {   # sets id, repo, its present name, Created, and on GitHub Forked; -Known: what was asked before will do
    $key = "$($X.host)/$($X.repo)"
    if (-not $Known -or -not $G.Repos[$key]) {
        $r = Send-One (Get-Api)
        if (-not $r) { return $false }
        $j = Get-Json $r
        $G.Repos[$key] = "$($j['id'])", $(if ($X.host -eq 'gitlab.com') { $j['path_with_namespace'] } else { $j['full_name'] }),
            "$($j['created_at'])", ($X.host -eq 'github.com' -and $j['fork'])
    }
    $now, $repo, $born, $forked = $G.Repos[$key]
    # Codeberg cannot be asked by number: another repository may stand under the name by now.
    if ($X.id -and $X.id -ne $now) { $G.Code = 404; return $false }
    if ($X.id -and $X.repo -ne $repo -and $X.repo -notin "$($X.renamed_from)" -split ' ') { $X.renamed_from = "$($X.renamed_from) $($X.repo)".Trim() }
    $X.id = $now; $X.repo = $repo; $X.Created = $born; $X.Forked = $forked
    $true
}
function Test-Renamed { $was = $X.repo; (Get-About) -and $X.repo -cne $was }

# The files of a folder with git's hash of each: Mode, Hash, File. $null: no answer; an empty list: there is no such folder.
# $G.Cut: GitHub had too many files to name them all, and these are a part; the answer is $null then.
function Get-List($Commit, $Folder) {
    $G.Cut = $null
    $key = "$($X.host)/$($X.repo)@$Commit"
    # What has been asked for in this start is not asked for again: a list may have tens of megabytes. Those of HEAD: see Get-Moment.
    if ($G.Trees.ContainsKey($key)) {
        $all = $G.Trees[$key]
        if ($Folder) {
            $all = @($all | Where-Object { $_.File.StartsWith("$Folder/", 'Ordinal') } | ForEach-Object {
                @{ Mode = $_.Mode; Hash = $_.Hash; File = $_.File.Substring($Folder.Length + 1) }
            })
        }
        return , @($all)
    }
    $kept = "$key|$Folder"; $was = $G.Lists[$kept]
    if ($was) { if ($was.Cut) { $G.Cut = $was.Rows; return $null }; return , @($was.Rows) }
    $G.Fetched = $true
    $f = ConvertTo-Address $Folder; $rows = New-Object Collections.ArrayList
    $of = if ($Folder) { ":$f" } else { '' }
    for ($page = 1; $page -lt 40; $page++) {
        $url, $hash, $per = switch ($X.host) {
            'github.com' { "git/trees/$Commit$($of)?recursive=1", 'sha', 0 }
            'gitlab.com' { "repository/tree?path=$f&ref=$Commit&recursive=true&per_page=100&page=$page", 'id', 100 }
            # Codeberg takes a folder below the first level only with its slashes escaped, and says 400 of one that is not there.
            default { "git/trees/$Commit$($of -replace '/', '%2F')?recursive=true&per_page=1000&page=$page", 'sha', 1000 }
        }
        $r = Send-One "$(Get-Api)/$url"
        if (-not $r) {
            if ($G.Code -in 404, 422 -or ($G.Code -eq 400 -and $X.host -eq 'codeberg.org')) { $G.Lists[$kept] = @{ Rows = @() }; return , @() }
            return $null
        }
        $j = Get-Json $r
        $part = @(if ($X.host -eq 'gitlab.com') { $j } else { $j['tree'] })
        foreach ($e in $part) {
            if ($e['type'] -eq 'tree') { continue }
            $file = $e['path']; if ($Folder -and $X.host -eq 'gitlab.com') { $file = $file.Substring($Folder.Length + 1) }
            [void]$rows.Add(@{ Mode = $e['mode']; Hash = $e[$hash]; File = $file })
        }
        if (-not $per) { if ($j['truncated']) { $G.Cut = @($rows); $G.Lists[$kept] = @{ Rows = $G.Cut; Cut = $true }; return $null }; break }
        if ($part.Count -lt $per) { break }
    }
    if ($page -ge 40) { return $null }
    $rows = Get-Ordered $rows ($rows | ForEach-Object { $_.File })
    if ($Folder -and -not $rows.Count) { return $null }   # a folder that is there has files, and of one that is not the host says so
    if (-not $Folder -and $rows.Count) { $G.Trees[$key] = $rows }
    $G.Lists[$kept] = @{ Rows = $rows }
    , $rows
}
# of a list that was cut short the part that came
function Get-Whole($Commit) { $list = Get-List $Commit ''; if ($null -eq $list) { $list = $G.Cut }; , $list }
# What the main branch has now, as one moment: the author may push between two requests. Sets Commit and HostNow.
function Get-Moment($Folder) {   # answers as Get-List does
    $G.Cut = $null   # it may be left from another repository
    $key = "$($X.host)/$($X.repo)@HEAD"
    foreach ($i in 1..3) {
        if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { return , @() } else { return $null } }
        $at = $X.Commit; $G.Fetched = $false
        # What was listed when HEAD was another commit is thrown away.
        if ($G.ListsOf[$key] -ne $at) {
            $G.ListsOf[$key] = $at; $G.Trees.Remove($key)
            foreach ($k in @($G.Lists.Keys)) { if ($k.StartsWith("$key|", 'Ordinal')) { $G.Lists.Remove($k) } }
        }
        # For many skills at once the whole repository is asked for: one request serves all that it has.
        if ($G.Patient -and $Folder -and $X.host -eq 'github.com' -and -not $G.Big[$key] -and $null -eq (Get-List 'HEAD' '')) { $G.Big[$key] = 1 }
        $list = Get-List 'HEAD' $Folder
        # Was the author pushing while it was asked for?
        if ($G.Fetched -and ($null -eq $list -or -not (Get-Refs))) { return $null }
        if ($X.Commit -eq $at) { $G.TreeAt[$key] = $at; return , $list }
    }
    $G.Trees.Remove($key); $G.ListsOf.Remove($key)
    $null
}
function Get-Version($List) { Get-Sha $Utf8.GetBytes((@($List | ForEach-Object { "$($_.Mode) $($_.Hash) $($_.File)`n" }) -join '')) }

# ---- Where a copy comes from: the history of its SKILL.md ----
function Get-Seconds($Date) {   # of 2026-12-27T10:00:00Z, or of the date in an answer's headers; 0: it is none
    $d = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse("$Date", [Globalization.CultureInfo]::InvariantCulture, 'AssumeUniversal', [ref]$d)) { $d.ToUnixTimeSeconds() } else { 0L }
}
function Read-Feed($Answer) {   # the commits of an Atom feed
    foreach ($m in [regex]::Matches($Latin.GetString($Answer.Bytes), 'Commit/([0-9a-f]{40})[\s\S]*?<updated>([^<]*)')) {
        @{ Commit = $m.Groups[1].Value; At = Get-Seconds $m.Groups[2].Value }
    }
}
function Get-FileIn($Folder) { if ($Folder) { "$Folder/SKILL.md" } else { 'SKILL.md' } }
# the commits that changed it, Commit and At, the newest first; sets $G.Rest, where to go on. $null: no answer
function Get-History($Commit, $File, [switch]$More) {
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
        $r = Send-Many "$(Get-Api)/$url" -Seconds 120; $G.Code = $r.Code
        if ($r.Code -ne 200) {   # of a file that has no commits Codeberg says 404, and says why: that is an empty history
            if ($X.host -eq 'codeberg.org' -and $r.Code -eq 404 -and $Latin.GetString($r.Bytes).Contains('FileCommitsCount')) { break }
            return $null
        }
        $part = @(Get-Json $r | ForEach-Object {
            @{ Commit = $_[$hash]; At = Get-Seconds $(if ($X.host -eq 'gitlab.com') { $_['committed_date'] } else { $_['commit']['committer']['date'] }) }
        })
        $all += $part
        if ($part.Count -lt $per) { break }
    }
    , $all
}
# the latest commit that is as old as the wait, or as Days, by the host's own log; '' if it does not tell, or if with -Free it would cost a
# counted request; $null: no answer
function Get-Before([switch]$Free, $Days) {
    $n = if ($Days) { $Days } elseif ("$($X.days)") { $X.days } elseif ("$($G.Days)") { $G.Days } else { $Wait }
    $old = Get-Logged $n
    # A branch younger than that answers with its oldest state, like one that nobody has touched since. GitLab's log is a real list.
    if (-not $old -or $X.host -eq 'gitlab.com') { return $old }
    $first = Get-Logged 9999
    if ($null -eq $first) { return $null } elseif ($first -ne $old) { return $old } elseif ($Free) { return '' }
    $is = Test-BranchOld $n
    if ($null -eq $is) { $null } elseif ($is) { $old } else { '' }
}
function Get-Logged($Days) {   # the commit of so many days ago; '' if the host does not tell, $null: no answer
    $key = "$($X.host)/$($X.repo)@$Days"; if ($G.Before.ContainsKey($key)) { return $G.Before[$key] }
    $at = "HEAD%40%7B$Days.days.ago%7D"
    if ($X.host -eq 'gitlab.com') {
        if (-not $X.HostNow -and -not (Get-Refs)) { return $null }
        return Get-Pushed ($X.HostNow - [int]$Days * $Day)
    }
    $r = Send-One $(if ($X.host -eq 'github.com') { "github.com/$($X.repo)/commits/$at.atom" } else {
        "$(Get-Api)/commits?sha=$at&limit=1&stat=false&files=false&verification=false"
    })
    if (-not $r -and $G.Code -notin 404, 422) { return $null }
    $G.Before[$key] = if (-not $r) { '' } elseif ($X.host -eq 'github.com') { Get-FirstCommit $r } else { "$(@(Get-Json $r)[0]['sha'])" }
    $G.Before[$key]
}
# what GitLab's main branch had at that time, in seconds, by its list of pushes; '' if they do not tell, $null: no
# answer; $G.GaveUp: the list goes on
function Get-Pushed($At) {
    $G.GaveUp = $false
    if (-not $G.Main[$X.repo]) { if (-not (Get-Refs)) { return $null }; $G.Main[$X.repo] = $X.Branch }
    foreach ($page in 1..3) {
        $url = "events?action=pushed&per_page=100&before=$(
            [DateTimeOffset]::FromUnixTimeSeconds($At + $Day).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture))&page=$page"
        $key = "$($X.repo)/$url"
        if (-not $G.Pushes.ContainsKey($key)) {
            $r = Send-One "$(Get-Api)/$url"
            if (-not $r) { if ($G.Code -eq 404) { return '' } else { return $null } }
            $G.Pushes[$key] = @(Get-Json $r | ForEach-Object {
                @{ At = Get-Seconds $_['created_at']; Commit = $_['push_data']['commit_to']; Ref = $_['push_data']['ref'] }
            })
        }
        foreach ($p in $G.Pushes[$key]) { if ($p.At -le $At -and $p.Commit -and $p.Ref -ceq $G.Main[$X.repo]) { return $p.Commit } }
        if (@($G.Pushes[$key]).Count -lt 100) { return '' }
    }
    $G.GaveUp = $true; ''
}
function Get-BranchBorn {   # when the main branch was made, in seconds; 0 if the host does not tell, $null: no answer
    if ($X.host -ne 'github.com') { return 0L }
    if (-not $X.Branch -and -not (Get-Refs)) { return $null }
    $k = "$($X.host)/$($X.repo)"; if ($G.BranchBorn.ContainsKey($k)) { return $G.BranchBorn[$k] }   # the choice asks, and enabling does too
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
# the same for a file that lies in the folder, Like: only a version of its size can be it, as it lies there or without its CRs. GitHub tells
# the size without the file; of a large one the list of that commit has the hash
function Get-BySize($Changes, $Asked, $Folder, $Of, $Like) {
    $sizes = @(Get-Sizes $Like); $rows = @(); $need = @(); $i = 0
    foreach ($a in @(if ($Asked) { Send-Many $Asked -Method HEAD })) {
        if ($a.Code -notin 200, 404) { return $null }
        $r = @{ Hash = '-'; Commit = $Changes[$i].Commit; At = $Changes[$i].At; Folder = $Folder; Page = @($Asked)[$i] }; $rows += $r; $i++
        if ($a.Code -eq 200 -and [long]"0$($a.Headers['Content-Length'])" -in $sizes) { $need += $r }
    }
    if ($need -and $sizes[0] -ge 1000000) {
        foreach ($r in $need) {
            $then = Get-List $r.Commit $Folder; if ($null -eq $then) { return $null }
            $r.Hash = "$(@($then | Where-Object { $_.File -ceq $Of } | ForEach-Object { $_.Hash })[0])"
        }
    } elseif ($need) {
        $answers = @(Send-Many @($need | ForEach-Object { $_.Page }))
        for ($i = 0; $i -lt $need.Count; $i++) { if ($answers[$i].Code -ne 200) { return $null }; $need[$i].Hash = Get-Blob $answers[$i].Bytes }
    }
    , $rows
}
function Get-Sizes($File) {   # in bytes, as it lies there and without its CRs
    $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        $b = New-Object byte[] 1048576; $crs = 0
        while (($n = $f.Read($b, 0, $b.Length)) -gt 0) { $crs += $Latin.GetString($b, 0, $n).Split([char]13).Length - 1 }; $f.Length; $f.Length - $crs
    } finally { $f.Dispose() }
}
# Hash, Commit, At, Folder of SKILL.md, or of another file, at each commit, "-" where there was none. $null: no answer
function Get-Versions($Changes, $Folder, $Of = 'SKILL.md', $Like) {
    $file = if ($Folder) { "$Folder/$Of" } else { $Of }; $rows = @(); $i = 0
    $asked = @(foreach ($c in $Changes) {
        if ($X.host -eq 'gitlab.com') { "$(Get-Api)/repository/files/$((ConvertTo-Address $file) -replace '/', '%2F')?ref=$($c.Commit)" }
        else { Get-Raw $c.Commit $file }
    })
    if ($Like -and $X.host -eq 'github.com') { return Get-BySize $Changes $asked $Folder $Of $Like }
    # these two tell the hash without the file
    $answers = @(if ($asked) {
        switch ($X.host) { 'github.com' { Send-Many $asked } 'gitlab.com' { Send-Many $asked -Method HEAD } default { Send-Many $asked 4 -Method HEAD } }
    })
    foreach ($a in $answers) {
        if ($a.Code -notin 200, 404) { return $null }
        $hash = if ($a.Code -ne 200) { '-' }
        else {
            switch ($X.host) {
                'github.com' { Get-Blob $a.Bytes } 'gitlab.com' { $a.Headers['X-Gitlab-Blob-Id'] } default { "$($a.Headers['ETag'])".Trim('"') }
            }
        }
        $rows += @{ Hash = $hash; Commit = $Changes[$i].Commit; At = $Changes[$i].At; Folder = $Folder }; $i++
    }
    , $rows
}
# What is known of the history of a SKILL.md is in $G.Past: All, its versions, the newest first, and what is still to be read: Next,
# then First, the first change, before which the folder may have been elsewhere.
function Get-PastKey { "$($X.host)/$($X.repo)/$($X.path)" }
# of a list only the skills that can have been this one, which began in its folder with the text of this hash: those with the same text, and those whose
# folder has none now. One that lives on beside it with another text is another skill, whatever its name. $null: no answer
function Select-GivenUp($List, $Hash) {
    $now = Get-Whole 'HEAD'; if ($null -eq $now) { return $null }
    $G.NowCut = [bool]$G.Cut; $here = @{}; foreach ($e in $now) { $here["=$($e.File)"] = 1 }
    , @($List | Where-Object { $_.File -cnotmatch '(^|/)SKILL\.md$' -or $_.Hash -eq $Hash -or -not $here["=$($_.File)"] })
}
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
    $cut = $G.Cut; $in = Find-Folder $then (@($Hashes) + $n.Hash) -Not $n.Folder
    if ($null -ne $in) {   # only if there was one that it can have been, the host is asked what became of it
        $then = Select-GivenUp $then $n.Hash; if ($null -eq $then) { return $null }
        $in = Find-Folder $then (@($Hashes) + $n.Hash) -Not $n.Folder
    }
    if ($null -ne $in -and $G.NowCut -and -not @($then | Where-Object { $_.File -ceq (Get-FileIn $in) -and $_.Hash -eq $n.Hash })) {
        $now = Get-List 'HEAD' $in; if ($null -eq $now -and -not $G.Cut) { return $null }   # the same for one that a list cut short did not name
        if ($now -and (Test-Skill $now)) { $in = $null }
    }
    $Past.First = $null
    if ($null -eq $in) { if ($cut) { $Past.Cut = $true }; return $false }   # perhaps it was there, and was not named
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
# Commit and Folder, or $false, also if there is none, or $null: no answer. What was read stays for the next copy.
function Find-Proof($Hashes) {
    if (-not @($Hashes).Count) { return $false }
    $key = Get-PastKey
    if (-not $G.Past.ContainsKey($key) -and -not (Add-Past)) { return $null }
    $past = $G.Past[$key]
    while ($true) {
        $hit = @($past.All | Where-Object { $_.Hash -in $Hashes })
        if ($hit) { return $hit[0] }
        $more = Read-Further $past $Hashes
        if ($null -eq $more) { return $null } elseif (-not $more) { break }
    }
    # What came out within the days of the wait: ask for the hashes alone. At GitHub each costs one of the 60 requests.
    if ($past.Young) { return $false }
    $changes = Get-History 'HEAD' (Get-FileIn $X.path)
    if ($null -eq $changes) { return $null }
    $known = @($past.All | ForEach-Object { $_.Commit }); $young = @()
    foreach ($c in @($changes | Where-Object { $_.Commit -notin $known } | Select-Object -First 5)) {
        $then = Get-List $c.Commit $X.path
        if ($null -eq $then) { return $null }
        $young += @($then | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object {
            @{ Hash = $_.Hash; Commit = $c.Commit; At = $c.At; Folder = $X.path; Young = $true }
        })
    }
    $past.All = @($young) + @($past.All); $past.Young = $true
    $hit = @($past.All | Where-Object { $_.Hash -in $Hashes })
    if ($hit) { $hit[0] } else { $false }
}
# The one way to find the skill in the list of a whole repository: the folders with a SKILL.md, the likeliest first, Rank and Folder.
# 0, Known; 1, the same file in a folder of the skill's name, for the root that of the repository; 2, the same file; 3, a folder of its name; 4, any other.
# What is taken of several that fit equally well, or whether any is, is for whoever asks.
function Get-Ranked($List, $Hashes, $Known, $Not) {
    $rows = @(foreach ($e in $List) {
        if ($e.File -cnotmatch '^(?:(.*)/)?SKILL\.md$') { continue }
        $d = "$($Matches[1])"; if ($null -ne $Not -and $d -ceq $Not) { continue }
        $named = $(if ($d) { ($d -split '/')[-1] } else { ($X.repo -split '/')[-1] }) -eq $X.Skill
        [pscustomobject]@{
            Rank = $(if ($null -ne $Known -and $d -ceq $Known) { 0 } elseif ($e.Hash -in $Hashes) { 2 - $named } else { 4 - $named })
            Folder = $d
        }
    })
    # the shorter path first, and of two that are as long the one whose bytes come first, as sort has it
    $order = $rows | ForEach-Object { $b = $Latin.GetString($Utf8.GetBytes($_.Folder)); '{0}{1:D6}{2}' -f $_.Rank, $b.Length, $b }
    (Get-Ordered $rows $order)
}
function Get-Equals($Rows) { $Rows | Where-Object { $_.Rank -eq $Rows[0].Rank } | ForEach-Object { $_.Folder } }   # the folders of the best rank
function Find-Folder($List, $Hashes, $Known, $Not) {   # of those that fit equally well the one with the shortest path. $null: none fits
    $rows = @(Get-Ranked $List $Hashes $Known $Not)
    # the whole repository is one skill
    if ($rows -and ($rows[0].Rank -lt 4 -or (-not $rows[0].Folder -and $rows.Count -eq 1 -and $null -eq $Not))) { $rows[0].Folder }
}
# sets path to where the skill is now; $false: it is not there, $G.TooMany: or was not found among too many files; $null: no answer
function Find-Skill($Hashes, $Known) {
    $all = Get-Moment ''; $G.TooMany = $false; if (-not $Known) { $Known = $null }
    if ($null -eq $all -and $G.Cut) {
        $in = Find-Folder $G.Cut $Hashes $Known
        if ($null -eq $in -and $Known) {
            $then = Get-List 'HEAD' $Known; if ($null -eq $then) { return $null }; if (@($then | Where-Object { $_.File -ceq 'SKILL.md' })) { $in = $Known }
        }
        if ($null -ne $in) { $X.path = $in; return $true }
        $G.TooMany = $true; return $false
    }
    if ($null -eq $all) { return $null }
    if (-not $all.Count) { return $false }
    $in = Find-Folder $all $Hashes $Known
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
    if (@($answers | Where-Object { $_.Code -notin 200, 404 })) { return $null }
    , @(for ($i = 0; $i -lt $files.Count; $i++) {
        if ($answers[$i].Code -eq 200 -and (Get-InnerName $answers[$i].Bytes) -eq $X.Skill) { $files[$i] -replace '/?SKILL\.md$' }
    })
}
# the name in the head of a SKILL.md, the whole of it: whether it can be the name of a folder is for whoever asks (Test-Name)
function Get-InnerName([byte[]]$Bytes) {
    $line = @($Utf8.GetString($Bytes) -split '\r?\n' | Select-Object -First 30 | Where-Object { $_ -cmatch '^name:' })[0]
    if (-not $line) { return }
    $said = $line -creplace '^name:[ \t]*'
    if ($said -match '^(["''])([^"'']*)\1[ \t]*(#.*)?$') { $Matches[2] } else { $said -replace '[ \t]#.*$' -replace '[ \t]+$' }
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
    if ($X.repo -notmatch '^[A-Za-z0-9._/-]+$' -or $parts -contains '' -or $parts -contains '..' -or
        $parts -contains '-' -or $parts.Count -lt 2 -or ($parts.Count -gt 2 -and $X.host -ne 'gitlab.com')) {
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
    } else { $e = Get-InstallerSays 'sourceUrl'; $X.path = "$(Get-InstallerSays 'skillPath')" -replace '/?SKILL\.md$' }
    if (-not $e) { return $false }
    $e = $e -replace '^(\w+://)[^/@]*@', '$1'   # there may be a password in it, and it is shown
    try { Read-Address (Get-AsPage $e); $true } catch { $X.Elsewhere = $e; $false }
}
function Get-InstallerSays($Key) {   # what npx skills has written down of the skill in hand; nothing if it has not
    try {
        Add-Type -AssemblyName System.Web.Extensions
        (Get-Json @{ Bytes = [IO.File]::ReadAllBytes("$UserHome\.agents\.skill-lock.json") })['skills'][$X.Skill][$Key]
    } catch { }
}
# the address of a git remote as that of a page
function Get-AsPage($Remote) { $Remote -replace '^git@([^:]*):', 'https://$1/' -replace '^ssh://', 'https://' }
function Get-Record($Folder, $Key) {
    try { $head = ([IO.File]::ReadAllText("$Folder\SKILL.md") -split '(?m)^---\s*$', 3)[1] } catch { return }
    if ($head -match "(?m)^ *${Key}: *(.*?)\s*$") { $Matches[1].Trim("'", '"') }
}

# Has the person pinned the skill in hand to a version, in the program that installed it into one of these folders? gh skill writes that into the head
# (--pin). npx skills writes down what stood behind the # of an address, but the branch in the address of a page too, and a branch is no pin.
# Of: only what is written down of one of these repositories counts: npx goes by the name of the skill, and its record may be of another copy, which lay there
# before. Pin; Unsure, if it is neither a branch nor a tag; Unheard, why the host did not say which, and Later, if that may help. $null: it was not pinned
function Get-Pin($Folders, $Of) {
    $pin = $null; $keep = $X.Clone(); $said = $G.Code, $G.Limit, $G.Cannot
    try {
        foreach ($d in $Folders) {
            $byGh = [bool](Get-Record $d 'github-repo')
            $ref = if ($byGh) { Get-Record $d 'github-pinned' }
                elseif (-not (Test-Path -LiteralPath "$d\.git") -and (Test-File "$d\SKILL.md")) { Get-InstallerSays 'ref' }
            # what is from none of the three hosts cannot be updated anyway
            if (-not $ref -or -not (Get-Recorded $d) -or ($Of -and "$($X.host)/$($X.repo)" -notin $Of)) { continue }
            $X.id = ''; $X.renamed_from = ''; if (Get-Apart $d $X.Skill) { continue }   # it is left alone for that, pinned or not
            $is = 'tag'; $silent = @{}
            if (-not $byGh) {
                $silent = $G.Unheard[$X.host]; $is = if (-not $silent) { Get-BranchOrTag $ref }   # it is not waited for with each skill
                if (-not $is -and -not $silent) {
                    $silent = @{ Why = Get-WhyNot; Later = $(if ($null -eq $G.Limit -and -not $G.Cannot) { ' Try again later.' }) }
                    # what is wrong with one repository says nothing of the host
                    if (-not $G.Cannot -and ($G.Code -lt 100 -or $G.Code -ge 500 -or $G.Code -eq 429)) { $G.Unheard[$X.host] = $silent }
                }
            }
            if ($is -eq 'branch') { continue }
            $pin = @{ Pin = "$ref"; Unsure = $is -eq 'neither'; Unheard = "$($silent.Why)"; Later = "$($silent.Later)" }; if ($is -eq 'tag') { break }
        }
    } finally {
        $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; $G.Code, $G.Limit, $G.Cannot = $said
    }
    $pin
}
function Get-PinTold($Pin) {
    $to = Get-Shown $Pin.Pin
    if ($Pin.Unheard) { "whether it was pinned to $to when it was installed could not be found out: $($Pin.Unheard)" }
    else { "it $(if ($Pin.Unsure) { 'may have been' } else { 'was' }) pinned to $to when it was installed" }
}

# ---- The search ----
# where skills mostly are
$Usual =
    'skills/N N . .claude/skills/N .agents/skills/N .agent/skills/N .openclaw/skills/N skills/engineering/N skills/.curated/N plugins/N/skills/N' -split ' '
# the same for the skill in hand, the root empty
function Get-UsualFolders { foreach ($d in $Usual) { if ($d -eq '.') { '' } else { $d -creplace 'N', $X.Skill } } }

# Asks everyone at once who may have the skill, keeps those that ever had this very file, and proves them by their
# history. Leaves in $G: Proved, Similar (had it, not proved) and Lost (had it, but have no such skill now), Silent, if a search
# gave no answer, and Muted, the candidates that gave none: no answer is not a no.
function Search-Source($File) {   # $false: GitHub's limit of requests stopped it
    $G.Proved = @(); $G.Similar = @(); $G.Lost = @(); $G.Unseen = @(); $G.Muted = @(); $G.Silent = $null
    if (-not (Get-FileBlob $File) -or (Test-Textless $File)) { return $true }   # nobody can be proved for a text that cannot be read, or that is none
    $G.Wanted = @(Get-Hashes $File)
    $all = @(Get-Candidates $File)
    foreach ($later in $false, $true) {
        if (-not (Add-Proved @($all | Where-Object { $_.Later -eq $later }) -Few:$later)) { return $false }
        if ($G.Proved) { break }
    }
    $true
}
# No answer is not a no. Whoever has the file, by the quick question, leaves the search only as proved, similar, lost, unseen
# (nobody can look into it: too many files, or they are kept under SHA-256) or muted.
function Set-Silent($On, $Limit = $G.Limit) {   # a search: whoever it knows is not known here, so nobody can be chosen
    if (-not $G.Silent) { $G.Silent = @{ host = $On; Limit = $Limit } }
}
# this candidate alone. Whether it matters is for the choice to say (Test-InTheWay)
function Add-Muted($C, $Limit) { $G.Muted += @{ C = $C; Limit = $Limit }; $G.Limit = $null }
# may one of those that gave no answer be the author? With Minutes not if it is too young to be chosen, answer or not, nor if its host made
# it after the chosen one had both the version and the folder, so many minutes ago; an hour is left, because the log counts back from the
# moment it is asked, which is later than Now. A fork's parent is not known, and a link counts for itself. Sets host and Limit
function Test-InTheWay($Minutes, [switch]$All) {
    foreach ($m in $G.Muted) {
        $c = $m.C
        if (-not $All -and -not $c.Link -and -not $c.Fork -and $c.Born -and
            ($null -eq $Minutes -or $c.Born -ge $G.Now - $Month -or ($G.Now - $c.Born) / 60 -lt $Minutes - 60)) { continue }
        $X.host = $c.host; $G.Limit = $m.Limit; return $true
    }
    $false
}
# Born: the birthday in seconds, 0 if not known; Link: SKILL.md itself links to it; Later: it is asked only when nobody of the first is proved;
# Stays: a fork that has been asked for its parent and is still there.
function New-Candidate($On, $Repo) {
    [pscustomobject]@{
        Later = $true; Installs = 0L; Stars = 0L; Born = 0L; Fork = $false; Stays = $false
        Link = $false; Hand = $false; host = $On; repo = "$Repo"; path = ''
    }
}
function Set-Details($C, $J) {
    $C.Stars = [long]$J[$(if ($C.host -eq 'gitlab.com') { 'star_count' } else { 'stargazers_count' })]
    $C.Born = Get-Seconds $J['created_at']; $C.Fork = [bool]$J['fork']
}
function Get-Candidates($File) {   # whoever may have it: three searches by name, the links in the file, the repositories at hand
    $n = $X.Skill; if ($G.Now) { $G.LastNow = $G.Now }; $G.Now = 0L; $all = @{}
    function Add($On, $Repo) {
        if ($Repo -cnotmatch '^[A-Za-z0-9._-]+/[A-Za-z0-9._/-]*[A-Za-z0-9._-]$') { return }
        $k = "$On/$Repo".ToLowerInvariant(); if (-not $all[$k]) { $all[$k] = New-Candidate $On $Repo }
        $all[$k]
    }
    # What the searches by name have said of this skill is not asked again, for another copy of it neither.
    $known = $G.Asked[$n]; $a = $known.Answers
    foreach ($try in 1, 2) {
        if ($known) { break }
        $a = @(Send-Many "skills.sh/api/search?q=$n&limit=100", "api.github.com/search/repositories?q=$n+in:name&per_page=30",
            "gitlab.com/api/v4/projects?search=$n&per_page=30&order_by=star_count" -Seconds 20)
        # GitHub takes ten searches a minute: a place that refused may know the skill. GitLab is left out if it does not answer: it
        # refuses whole networks for hours, and few skills are there.
        if ($try -eq 2 -or -not $G.Patient -or -not @($a[0, 1] | Where-Object { $_.Code -in 403, 429 })) { break }
        Start-Sleep -Seconds 61
    }
    $G.Limit = $null   # whose refusal counts is said below: that of GitLab, which is left out, does not
    $hand = @(Get-AtHand); if (-not $known) { $known = $G.Asked[$n] = @{ Answers = $a; Hand = @{}; Asks = ''; More = @() } }; $known.Hand[$G.Wanted[0]] = $hand
    $j = @($a | ForEach-Object { if ($_.Code -eq 200) { try { , (Get-Json $_) } catch { , $null } } else { , $null } })
    foreach ($m in [regex]::Matches($Latin.GetString([IO.File]::ReadAllBytes($File)),
        'https?://(?:www\.)?(github\.com|gitlab\.com|codeberg\.org)/([A-Za-z0-9._/-]+)')) {
        $p = @($m.Groups[2].Value -replace '/-/.*$' -split '/' | Where-Object { $_ }); if ($p.Count -lt 2) { continue }
        $c = Add $m.Groups[1].Value ((@(if ($m.Groups[1].Value -eq 'gitlab.com') { $p } else { $p[0..1] }) -join '/') -replace '\.+$' -replace '\.git$')
        if ($c) { $c.Link = $true; $c.Later = $false }
        if ($all.Count -ge 20) { break }
    }
    # A repository read for another skill may have this very file: no search names it, but it is at hand.
    foreach ($k in $hand) { $h, $r = ($k -replace '@HEAD$') -split '/', 2; $c = Add $h $r; if ($c) { $c.Later = $false; $c.Hand = $true } }
    foreach ($i in 0, 1) {
        if ($j[$i] -is [Collections.IDictionary] -and $j[$i].ContainsKey(('skills', 'items')[$i])) { continue }
        $j[$i] = $null; Set-Silent ('skills.sh', 'github.com')[$i] $(if ($a[$i].Code -in 403, 429) { (0L, ((Get-Now) + 60))[$i] })
    }
    if ($j[0]) {
        foreach ($e in @($j[0]['skills'] | Where-Object { $_['name'] -eq $n } | Sort-Object { -[long]$_['installs'] })) {
            $c = Add 'github.com' $e['source']; if ($c) { $c.Installs += [long]$e['installs']; }
        }
    }
    $i = 0
    if ($j[1]) {
        foreach ($e in $j[1]['items']) { $c = Add 'github.com' $e['full_name']; if ($c) { Set-Details $c $e; if ($i -lt 5) { $c.Later = $false } }; $i++ }
    }
    $i = 0
    if ($j[2]) {
        foreach ($e in $j[2]) { $c = Add 'gitlab.com' $e['path_with_namespace']; if ($c) { Set-Details $c $e; if ($i -lt 5) { $c.Later = $false } }; $i++ }
    }
    # The stars and the birthday of those that are not known yet, up to 40 with one request, which is not one of the 60.
    $q = @($all.Values | Where-Object { $_.host -eq 'github.com' -and -not $_.Born -and $_.repo -cmatch '^[^/]+/[^/]+$' } |
        Sort-Object @{ e = 'Link'; Descending = $true }, @{ e = 'Installs'; Descending = $true } | Select-Object -First 40 |
        ForEach-Object { "repo:$($_.repo)+" }) -join ''
    foreach ($try in 1, 2) {
        if (-not $q -or $known.Asks -ceq $q) { break }
        $r = Send-One "api.github.com/search/repositories?q=$($q)fork:true&per_page=100"
        if ($r) {
            $known.Now = Get-Seconds $r.Headers['Date']; $known.NowHere = Get-Now; $known.More = @((Get-Json $r)['items']); $known.Asks = $q
            break
        }
        if ($G.Code -eq 422) { break }
        if ($null -eq $G.Limit -or -not $G.Patient -or $try -eq 2) { Set-Silent 'github.com'; break }
        Start-Sleep -Seconds 61
    }
    if ($q -and $known.Asks -ceq $q) {
        $G.Now = $known.Now; $G.NowHere = $known.NowHere
        foreach ($e in $known.More) { $c = $all["github.com/$($e['full_name'])".ToLowerInvariant()]; if ($c) { Set-Details $c $e } }
    }
    $order = [string[]]@($all.Keys | ForEach-Object { '{0:D15} {1}' -f (999999999999999 - $all[$_].Installs), $_ })
    [Array]::Sort($order, [StringComparer]::Ordinal)
    $rows = @($order | ForEach-Object { $all[$_.Substring(16)] })
    foreach ($c in Get-FirstFive @($rows | Where-Object { $_.Installs })) { $c.Later = $false }
    $rows
}
# the repositories read so far that have the wanted file
function Get-AtHand {
    foreach ($k in @($G.TreeAt.Keys)) { if (@($G.Trees[$k] | Where-Object { $_.Hash -in $G.Wanted -and $_.File -cmatch '(^|/)SKILL\.md$' })) { $k } }
}
# the first five by installs, by stars and by age: by installs alone, five copies with bought installs would push the
# author out before any comparison
function Get-FirstFive($Rows) {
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
        $a = @(Send-Many @($Found | ForEach-Object { "$($_.host)/$($_.repo).git/git-upload-pack" }) -Seconds 30 -Body (
            [Text.Encoding]::ASCII.GetBytes("0012command=fetch`n00010010no-progress`n0032want $h`n0009done`n0000")))
        $still = @()
        for ($i = 0; $i -lt $a.Count; $i++) {
            $one = @($Found)[$i]; $c = $a[$i].Code; $of = "$($one.host)/$($one.repo)"
            if ($c -eq 200) { if ($Latin.GetString($a[$i].Bytes, 0, [Math]::Min(64, $a[$i].Bytes.Length)) -cmatch 'PACK') { $yes[$of] = 1 } }
            # One that keeps its files under SHA-256 answers with nothing: it cannot be asked for a hash of ours. See below.
            elseif ($G.Sha256[$of] -or ($c -eq 1 -and (Test-OtherFormat $of))) { }
            elseif ($c -lt 400 -or $c -ge 500) { $still += $one }
            elseif ($c -eq 429 -or -not (Test-NoRepository $of)) {
                $told = Get-Limit $a[$i]; if ($null -eq $told) { $told = 0L }
                if ($one.host -eq 'github.com') { $X.host = 'github.com'; $G.Limit = $told; return $null }
                # Left out, as GitLab's search is; but not one that SKILL.md links to, or that is known to have the file.
                if ($one.Link -or $one.Hand) { Add-Muted $one $told }
                $G.Limit = $null
            }
        }
        foreach ($c in $still) { Add-Muted $c $null }
    }
    $G.Limit = $null   # whoever refused and is not there, or is left out, is no reason for anything
    # Whether one under SHA-256 has the file nobody can tell: it may be the author's.
    $G.Unseen += @($Found | Where-Object { $G.Sha256["$($_.host)/$($_.repo)"] })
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
    $folders = @(Get-UsualFolders)
    $a = @(Send-Many @(foreach ($c in $ahead) { foreach ($d in $folders) { "raw.githubusercontent.com/$($c.repo)/$at/$(ConvertTo-Address (Get-FileIn $d))" } }))
    $i = 0
    # The very file, wherever it is; else every folder of the skill's name: there may be several, each with its own text.
    $there = @(foreach ($c in $ahead) {
        $in = @(); $sure = $false
        foreach ($d in $folders) {
            $r = $a[$i++]
            if ($r.Code -eq 200 -and -not $sure) { $sure = (Get-Blob $r.Bytes) -in $G.Wanted; if ($sure) { $in = @($d) } elseif ($d) { $in += $d } }
        }
        foreach ($d in $in) { @{ repo = $c.repo; path = $d } }
    })
    $a = @(Send-Many @($there | ForEach-Object { "github.com/$($_.repo)/commits/$at/$(ConvertTo-Address (Get-FileIn $_.path)).atom" }) 10); $i = 0
    foreach ($t in $there) { $t.Changes = @(if ($a[$i].Code -eq 200) { Read-Feed $a[$i] }); $i++ }
    $a = @(Send-Many @(foreach ($t in $there) {
        foreach ($c in $t.Changes) { "raw.githubusercontent.com/$($t.repo)/$($c.Commit)/$(ConvertTo-Address (Get-FileIn $t.path))" }
    }))
    $i = 0
    foreach ($t in $there) {
        $ok = [bool]$t.Changes
        $rows = @(foreach ($c in $t.Changes) {
            $r = $a[$i++]; if ($r.Code -notin 200, 404) { $ok = $false }
            @{ Hash = $(if ($r.Code -eq 200) { Get-Blob $r.Bytes } else { '-' }); Commit = $c.Commit; At = $c.At; Folder = $t.path }
        })
        if (-not $ok) { continue }
        $G.Places[$t.repo] += @($t.path); $key = "github.com/$($t.repo)/$($t.path)"
        if (-not $G.Past.ContainsKey($key)) {
            $G.Past[$key] = @{
                All = $rows; Next = $(if ($rows.Count -ge 20) { @{ From = $rows[-1].Commit; Folder = $t.path; More = $true } })
                First = $rows[-1]; Young = $false
            }
        }
    }
    $G.Limit = $null   # whoever was refused here is asked again one by one
    $true
}
# finds out which of them had the file, and proves them. $false: GitHub's limit of requests stopped it; that of another host
# silences the one that was asked
function Add-Proved($Found, [switch]$Few) {
    $maybe = Get-Holders $Found
    if ($null -eq $maybe) { return $false }
    if (-not $maybe) { return $true }
    if ($Few) { $maybe = @(Get-FirstFive $maybe) }   # there may be dozens, and each can cost several of the 60 requests
    if (-not (Read-Ahead $maybe)) { return $true }
    foreach ($c in $maybe) {
        Use-Source $c; $G.Limit = $null
        $in = @($G.Places[$c.repo] | Where-Object {
            $null -ne $_ -and $c.host -eq 'github.com' -and @($G.Past["github.com/$($c.repo)/$_"].All | Where-Object { $_.Hash -in $G.Wanted })
        })
        if ($in) { $c.path = $in[0]; $G.Proved += $c; continue }
        $there = Find-Skill $G.Wanted
        if ($null -eq $there) { if ($null -ne $G.Limit -and $c.host -eq 'github.com') { return $false }; Add-Muted $c $G.Limit; continue }
        if (-not $there) { if ($G.TooMany) { $G.Unseen += $c } else { $G.Lost += $c }; continue }
        $c.path = $X.path
        if ($c.Born -gt $G.Now - $Month) {   # too young to be chosen, so its history is not worth counted requests: is the file there now?
            # One that SKILL.md links to is not passed over, even if it may only have had the file: it keeps others from being chosen.
            $all = Get-Whole 'HEAD'
            if ($c.Link -or @($all | Where-Object { $_.File -ceq (Get-FileIn $c.path) -and $_.Hash -in $G.Wanted })) { $G.Proved += $c }
            else { $G.Similar += $c }
            continue
        }
        $proof = Find-Proof $G.Wanted
        if ($proof -eq $false) { $proof = Find-InOtherFolders $G.Wanted; if ($proof) { $c.path = $X.path } }
        if ($null -eq $proof) { if ($null -ne $G.Limit -and $c.host -eq 'github.com') { return $false }; Add-Muted $c $G.Limit }
        elseif ($proof) { $G.Proved += $c } else { $G.Similar += $c }
    }
    $true
}
# does the repository keep the skill in other folders of its name too, or is it at the root, whose name is the repository's, and had one of them this
# text? Sets path. $false: no, $null: no answer
function Find-InOtherFolders($Hashes) {
    $all = Get-Whole 'HEAD'   # not into the pipe at once: it would go there as one thing
    $main = $X.path; $rows = @(Get-Ranked $all $Hashes -Not "$main")
    $others = @($rows | Where-Object { $_.Rank -in 1, 3 } | Select-Object -First 5) + @($rows | Where-Object { $_.Rank -eq 4 -and -not $_.Folder })
    foreach ($d in @($others | ForEach-Object { $_.Folder })) {
        $X.path = $d; $key = Get-PastKey
        if (-not $G.Past.ContainsKey($key)) { if (-not (Add-Past)) { return $null }; if ($null -eq (Read-Further $G.Past[$key] $Hashes)) { return $null } }
        $hit = @($G.Past[$key].All | Where-Object { $_.Hash -in $Hashes }); if ($hit) { return $hit[0] }
    }
    $X.path = $main; $false
}
function Set-Clock($Rows) {   # sets $G.Now by the clock of a host: this machine's may be wrong. $false: none of the first three answers
    if ($G.Now) { return $true }
    # GitLab may refuse for hours
    foreach ($c in @(@($Rows | Where-Object { $_.host -eq 'github.com' }) + @($Rows | Where-Object { $_.host -ne 'github.com' }) | Select-Object -First 3)) {
        Use-Source $c; if (Get-Refs) { $G.Now = $X.HostNow; $G.NowHere = Get-Now; return $true }
    }
    $false
}
function Use-Source($C) {
    $X.host = $C.host; $X.repo = $C.repo; $X.path = "$($C.path)"; $X.id = ''; $X.Created = ''; $X.Branch = ''; $X.Commit = ''; $X.HostNow = 0L
}

# ---- The choice among the proved sources. Whoever was the first to show this very version of SKILL.md, if the same
# owner has the oldest folder of the skill too and has had it for 30 days, all by the host's own log. Installs, stars and the
# dates of commits decide nothing: they are bought or written at will. What SKILL.md links to does not decide either: the author
# may have another name now, and the old one be a stranger's. But if that is somebody else, nobody is chosen.
# A source goes by its number in the list, $Pool. Whatever keeps it from choosing says so in $G.Doubt, a sentence for whoever has to
# choose then. ----
function Select-Proved {   # sets the source and $G.Reason. $false: nobody, a person has to choose, $G.Doubt says why, $null: no answer
    $G.Reason = ''; $forks = 0
    while ($true) {
        $G.Untold = $false; $G.ForkWon = $null; $chosen = Select-ByLog
        if ($chosen) { return $true } elseif ($null -eq $chosen -and -not $G.Untold) { $G.Doubt = ''; return $null }
        # A fork gives way to its parent: one that would be chosen, and those that may keep the others from it.
        $fork = $G.ForkWon
        if (-not $fork -and -not $G.Hidden -and $forks -lt 5) {
            $fork = $G.Proved | Where-Object { $_.Fork -and -not $_.Stays -and $_.Born -lt $G.Now - $Month } | Select-Object -First 1
        }
        if (-not $fork) { if (Test-InTheWay -All) { return $null }; Find-HadFirst; return $false }   # then whoever gave no answer may be the author
        $forks++; if (-not (Step-Fork $fork)) { return $null }
    }
}
function Select-ByLog {
    $G.Doubt = ''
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
        $G.Doubt = 'None of those that have it now has had it for 30 days.'
        if (-not $pool) { return $false }
        # Had they the folder 30 days ago, and is it in the first state that the log knows?
        $told = Get-Then $pool @(for ($i = 0; $i -lt $pool.Count; $i++) {
            @{ Of = $i; Minutes = 43200; Point = 'month' }; @{ Of = $i; Minutes = 14398560; Point = 'start' }
        })
        if ($null -eq $told) { if (Skip-Shy) { $pool = @($pool | Where-Object { $_ -ne $G.Shy }); $try--; continue }; Set-UntoldByLog; return $null }
        $had = @($told | Where-Object { $_.Point -eq 'month' -and $_.State } | ForEach-Object { $_.Of })
        $G.Start = @{}; $told | Where-Object { $_.Point -eq 'start' } | ForEach-Object { $G.Start[$_.Of] = $_.State }
        $a = $b = $null
        if ($had.Count -eq 1 -and $pool.Count -eq 1 -and -not $G.Remade -and -not $G.Muted) { $a = $b = @{ Of = 0; Since = 0 } }
        elseif ($had.Count) {   # not "if ($had)": a list of the one number 0 is no
            Set-UntoldByLog
            $a = Find-First $pool $had 'version'; if ($null -ne $a) { $b = Find-First $pool $had 'folder' }
            if ($null -eq $b) { if (Skip-Shy) { $pool = @($pool | Where-Object { $_ -ne $G.Shy }); $try--; continue }; return $null }
            if (-not $a -or -not $b) { return $false }
        }
        $more = Read-Moves $pool $a $b
        if ($null -eq $more) { return $null } elseif ($more) { continue }
        if (-not $a) { return $false }
        Set-UntoldByLog
        $G.ForkWon = $pool[$a.Of], $pool[$b.Of] | Where-Object { $_.Fork -and -not $_.Stays } | Select-Object -First 1
        if ($G.ForkWon) { return $false }
        $young = Get-YoungBranch $pool $a.Of 2; if ($false -eq $young) { $young = Get-YoungBranch $pool $b.Of 1 }
        if ($null -eq $young) { return $null }
        if ($young) { $pool = @($pool | Where-Object { $_.Born -lt $G.Now - $Month }); continue }
        $whose = Get-Owner $pool[$a.Of]; $who = Get-Label $pool[$a.Of]
        if ($whose -ne (Get-Owner $pool[$b.Of])) {
            $G.Doubt = "$who was the first to publish this version, but $(Get-Label $pool[$b.Of]) has had the skill the longest."; return $false
        }
        # Of all, the young ones too: they are not in the pool.
        $linked = @($G.Proved | Where-Object { $_.Link })
        if ($linked -and $whose -notin @($linked | ForEach-Object { Get-Owner $_ })) {
            $G.Doubt = "Your copy links to $(Get-Label $linked[0]), but $who was the first to publish this version."; return $false
        }
        # Whose main branch was made anew may be the author: of the time before it the log does not tell.
        if (@($G.Remade | Where-Object { $_.Since -gt $a.Since -and $_.Owner -ne $whose })) {
            $G.Doubt = 'One of them has begun its history anew, so nobody can tell who was the first to publish this version.'; return $false
        }
        if ($G.Muted) {
            if (Test-InTheWay) { return $null }
            $later = [Math]::Min($a.Since, $b.Since)
            $before = -not (Test-InTheWay $later) -or (Test-Before $pool $a.Of $b.Of)
            # the computer may have slept meanwhile
            if (-not $before -or (Get-Now) - $G.NowHere -ge 1800) { if (-not (Test-InTheWay $later)) { [void](Test-InTheWay -All) }; return $null }
        }
        $gone = Test-GoneBefore @($pool[$a.Of]) $a.Since
        if ($gone -eq 'silent') { return $null } elseif ($gone -ne 'no') { return $false }
        Use-Source $pool[$a.Of]; $G.Reason = 'the first to publish this version, and has had the skill the longest'; return $true
    }
    $false
}
function Set-UntoldByLog { $G.Doubt = "The site's own log does not tell who was the first to publish this version." }
# Nobody is chosen. If somebody had this version before all of them and has it no more, that is what a person has to know first
function Find-HadFirst {
    if (-not $G.Proved -or -not $G.Now) { return }
    $doubt = $G.Doubt; if ((Test-GoneBefore @($G.Proved)) -ne 'yes') { $G.Doubt = $doubt; $G.Limit = $null }
}
# Had somebody else this very version before Those: the one that would be chosen, or all that are proved, and has it no more? Its author may have removed
# the skill or moved it to another repository, and whoever has it now may be anybody: then a person chooses. Asked are those that had the file by the
# quick question but are not proved, in the folders where skills mostly are and in those of the proved ones, which is not counted. Minutes: for so long the
# chosen one has had the version, 0 if that was not asked; without it, if nobody is chosen, no counted question is asked only to name somebody. 'no',
# 'yes', 'silent': no answer, 'unsure': nobody can tell. $G.Doubt says it
function Test-GoneBefore($Those, $Minutes) {
    $whose = @($Those | ForEach-Object { Get-Owner $_ }); $there = @(); $G.NotAsked = $false
    $all = @($G.Lost + $G.Similar | Where-Object { (Get-Owner $_) -notin $whose }); $had = [long]$Minutes
    if (-not $all) { return 'no' }
    if ($null -ne $Minutes -and -not $Minutes) {
        # whoever was made later was not before it
        $first = Find-First $Those @(0) 'version'; $had = if ($first) { [long]$first.Since } else { 0L }; $G.Untold = $false; $G.Limit = $null
    }
    $all = @($all | Where-Object { -not $had -or -not $_.Born -or ($G.Now - $_.Born) / 60 -gt $had }); if (-not $all) { return 'no' }
    $gone = @(Get-FirstFive $all); if (@($all | Where-Object { -not $_.Fork -and $_ -notin $gone })) { $G.NotAsked = $true }
    $folders = @(@(Get-UsualFolders) + @($G.Proved | ForEach-Object { "$($_.path)" }) | Select-Object -Unique)
    $rows = @(foreach ($c in $gone) { foreach ($d in $folders) { $r = $c.PSObject.Copy(); $r.path = $d; $r } })
    $answers = @(Send-Many @($rows | ForEach-Object { Use-Source $_; Get-ChangesPage (Get-FileIn $_.path) }) 10)
    $bad = Get-FirstBad $answers; if ($null -ne $bad) { $X.host = $rows[$bad].host; return 'silent' }
    for ($i = 0; $i -lt $rows.Count; $i++) { if (Test-Changes $answers[$i]) { $there += $rows[$i] } }
    $joint = Join-Gone @($Those) $there; if ($null -eq $joint) { return 'silent' }
    $in = @($joint | ForEach-Object { "$($_.host) $($_.repo)" })
    if ($null -ne $Minutes) {
        $more = Get-UnusualPlaces $Those @($gone | Where-Object { "$($_.host) $($_.repo)" -notin $in }); if ($null -eq $more) { return 'silent' }
        $joint = Join-Gone $joint $more; if ($null -eq $joint) { return 'silent' }
    }
    $joint = Get-Settled $joint; if ($null -eq $joint) { return 'silent' }
    $of = @($Those).Count
    if ($joint.Count -gt $of) {
        if ($null -eq (Read-Moves $joint)) { return 'silent' }   # where the folder was before counts for all of them, as above
        $first = Find-First $joint (0..($joint.Count - 1)) 'version'
        if ($null -eq $first) { return 'silent' }
        if (-not $first) {
            $G.Doubt = "$(Get-Label $joint[$of]) has published this version too, but does not have it any more, and the site's own log does not tell who was the first."
            return 'unsure'
        }
        if ($first.Of -ge $of) { $G.Doubt = "$(Get-Label $joint[$first.Of]) was the first to publish this version, but does not have it any more."; return 'yes' }
    }
    if (-not $G.NotAsked) { return 'no' }
    $G.Doubt = 'Many others may have published this version before: they could not all be asked.'; 'unsure'
}
function Join-Gone($Joint, $Gone) {   # and those of Gone that had it there, each repository once. $null: no answer
    foreach ($r in $Gone) {
        if (@($Joint | Where-Object { $_.host -eq $r.host -and $_.repo -eq $r.repo })) { continue }
        Use-Source $r; $hit = Find-InFolder $G.Wanted
        if ($null -eq $hit) { return $null } elseif ($hit) { $Joint += $r }
    }
    , $Joint
}
function Get-ChangesPage($File) {   # the address that tells whether there has ever been such a file in the source. At GitHub it is not counted
    $f = ConvertTo-Address $File
    switch ($X.host) {
        'github.com' { "github.com/$($X.repo)/commits/HEAD/$f.atom" }
        'gitlab.com' { "$(Get-Api)/repository/commits?ref_name=HEAD&path=$f&per_page=1&page=1" }
        default { "$(Get-Api)/commits?sha=HEAD&path=$f&limit=1&page=1&stat=false&files=false&verification=false" }
    }
}
function Test-Changes($Answer) { $Answer.Code -eq 200 -and $Latin.GetString($Answer.Bytes) -cmatch 'Commit/|"(sha|id)"' }   # the answer to that
# Of those that are asked and are not among the joint ones yet, where was it when the first of Those got it? A counted question for each, so only three
# are asked, and forks last: they pass for having it if a relative has. $G.NotAsked: another one has not been asked. $null: no answer
function Get-UnusualPlaces($Those, $Gone) {
    $then = [long]@(Get-Claims $Those (0..($Those.Count - 1)) 'version' | ForEach-Object { $_.Since } | Sort-Object -Descending)[0]; $found = @()
    $asked = @(@($Gone | Where-Object { -not $_.Fork }) + @($Gone | Where-Object { $_.Fork }) |
        Where-Object { $_.host -eq 'github.com' } | Select-Object -First 3)
    if (@($Gone | Where-Object { -not $_.Fork -and $_ -notin $asked })) { $G.NotAsked = $true }
    foreach ($c in $asked) {
        Use-Source $c; $r = Send-One "github.com/$($c.repo)/commits/HEAD%40%7B$then.minutes.ago%7D.atom"
        if (-not $r) { if ($G.Code -eq 404) { continue }; return $null }
        $commit = Get-FirstCommit $r; if (-not $commit) { continue }
        $list = Get-Whole $commit; if ($null -eq $list) { return $null }
        $d = Find-Folder $list $G.Wanted; if ($null -ne $d) { $r = $c.PSObject.Copy(); $r.path = $d; $found += $r }
    }
    , $found
}
function Find-InFolder($Hashes) {   # as Find-Proof, but only in this very folder, which may be gone
    $key = Get-PastKey; if (-not $G.Past.ContainsKey($key) -and -not (Add-Past)) { return $null }
    $past = $G.Past[$key]
    while ($true) {
        $hit = @($past.All | Where-Object { $_.Hash -in $Hashes }); if ($hit) { return $hit[0] }
        if (-not $past.Next) { return $false }
        if ($null -eq (Read-Further $past $Hashes)) { return $null }
    }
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
        @{
            Of = $i; Since = [long][Math]::Truncate(($G.Now - $s) / 60)
            Until = $(if ($j) { [long][Math]::Truncate(($G.Now - $v[$j - 1].At) / 60) + 2 } else { 0L }); Last = $last
        }
    }
}
# had the one the version and the other the folder before any of those that gave no answer was made? Find-First tells
# the moment only to within a day
function Test-Before($Pool, $A, $B) {
    $oldest = [long](@($G.Muted | ForEach-Object { [Math]::Floor(($G.Now - $_.C.Born) / 60) + 60 }) | Measure-Object -Maximum).Maximum
    $told = Get-Then $Pool @(@{ Of = $A; Minutes = $oldest; Point = 'version' }, @{ Of = $B; Minutes = $oldest; Point = 'folder' })
    $null -ne $told -and $told[0].State -eq 2 -and $told[1].State -ge 1
}
# The dates of commits say where to look, the log whether it is true: all are asked at a day after the oldest claim, then that day is
# narrowed down among those who had it. "This version or a later one" is not enough, it can be forged: so a version is asked for while
# it was the present one.
# Of, a number, and Since, for how many minutes it has had it at least. $false: the log confirms nobody, or two are equal, $null: no answer
function Find-First($Pool, $Numbers, $Kind) {
    $claims = @(Get-Claims $Pool $Numbers $Kind); $need, $sure = $(if ($Kind -eq 'folder') { 1, 44640 } else { 2, 0 })   # at the last they had it for certain
    $held = @(); $hi = $null
    # Nothing younger than the wait is read, unless the copy at hand is itself so young.
    $least = $(if ("$($G.Days)") { [int]$G.Days } else { $Wait }) * 1440; if (@($claims | Where-Object { $_.Since -lt $least })) { $least = 0 }
    $sure = [Math]::Max($sure, $least)
    $ask = {
        param($Of, $Points)
        , @(foreach ($c in $claims) { if ($c.Of -in $Of) { foreach ($p in $Points) { @{ Of = $c.Of; Minutes = [Math]::Max($p, $c.Until); Point = $p } } } })
    }
    foreach ($t in @(@($claims | ForEach-Object { $_.Since }) + $sure | Sort-Object -Unique -Descending)) {
        $lo = [Math]::Max($t - 1440, $least); if ($null -ne $hi -and $lo -ge $hi) { continue }
        $told = Get-Then $Pool (& $ask $Numbers $lo); if ($null -eq $told) { return $null }
        $held = @($told | Where-Object { $_.State -ge $need } | ForEach-Object { $_.Of })
        # One that was replaced may have stood there at another time than between the dates of the two commits, as after a rewritten history.
        $between = @(foreach ($c in $claims) {
            if ($c.Of -notin $held -and $c.Until -gt $lo -and $c.Since -ge $lo -and ($null -eq $hi -or $c.Since -lt $hi)) {
                foreach ($j in 1..7) {
                    $p = $c.Until + [long][Math]::Truncate(($c.Since - $c.Until) * $j / 8); if ($p -gt $c.Until) { @{ Of = $c.Of; Minutes = $p; Point = $p } }
                }
            }
        })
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
# what had they so many Minutes ago? Adds State: 2, this very version, 1, another one, 0, none. $null: no answer; $G.Shy: who
# gave none, if it was not GitHub
function Get-Then($Pool, $Questions) {
    $G.Shy = $null
    $wish = @(foreach ($q in $Questions) {
        $q.State = 0; $c = $Pool[$q.Of]; $at = if ($q.Minutes -gt 0) { "HEAD%40%7B$($q.Minutes).minutes.ago%7D" } else { 'HEAD' }
        # Before its birthday a repository answers with its first state.
        if ($q.Point -ne 'start') { if ($G.Now - $q.Minutes * 60 -le $c.Born) { continue } } elseif ($c.host -eq 'gitlab.com') { continue }
        Use-Source $c
        if ($c.host -eq 'gitlab.com') {
            # its list of pushes tells nothing
            if ($q.Point -eq 'month') {
                $at = Get-Pushed $G.Now; if ($null -eq $at) { $G.Shy = $c; return $null }; if (-not $at) { $G.Untold = $true; return $null }
            }
            $at = Get-Pushed ($G.Now - $q.Minutes * 60); if ($null -eq $at) { $G.Shy = $c; return $null }
            if ($G.GaveUp) { $G.Untold = $true; return $null }; if (-not $at) { continue }
        }
        foreach ($d in @(@("$($c.path)") + @($G.Past[(Get-PastKey)].All | ForEach-Object { $_.Folder }) | Sort-Object -Unique -CaseSensitive)) {
            @{ Of = $q; host = $c.host; Url = Get-Raw $at (Get-FileIn $d) }
        }
    })
    $a = @(if ($wish) { Send-Many @($wish | ForEach-Object { $_.Url }) -Seconds 60 })
    $bad = Get-FirstBad $a
    if ($null -ne $bad) { $X.host = $wish[$bad].host; $G.Shy = if ($X.host -ne 'github.com') { $Pool[$wish[$bad].Of.Of] }; return $null }
    for ($i = 0; $i -lt $wish.Count; $i++) {
        if ($a[$i].Code -ne 200) { continue }
        $q = $wish[$i].Of; $q.State = [Math]::Max($q.State, $(if ((Get-Blob $a[$i].Bytes) -in $G.Wanted) { 2 } else { 1 }))
    }
    , @($Questions)
}
# looks where the folder was before, if that can matter: only a repository older than the first one's folder can have been earlier.
# $true: found something, $null: no answer
function Read-Moves($Pool, $A, $B) {
    $found = $false
    foreach ($v in @(Get-Claims $Pool (0..($Pool.Count - 1)) 'version')) {
        $c = $Pool[$v.Of]; $k = "$($c.host)/$($c.repo)"; if ($G.Followed[$k]) { continue }
        $age = [Math]::Truncate(($G.Now - $c.Born) / 60)
        if ($B -and ((Get-Owner $c) -eq (Get-Owner $Pool[$B.Of]) -or -not ($age -gt $B.Since -or ($v.Last -and $age -gt $A.Since)))) { continue }
        Use-Source $c; $G.Followed[$k] = 1; $past = $G.Past[(Get-PastKey)]; if (-not $past) { continue }   # too young to be read
        $count = $past.All.Count
        do { $more = Read-Further $past $G.Wanted; if ($null -eq $more) { return $null } } while ($more)
        if ($past.All.Count -ne $count) { $found = $true }
    }
    $found
}
# a branch made anew answers with its first state too: is it younger than it seems? $true: yes, its row says so now, $null: no answer
function Get-YoungBranch($Pool, $Of, $State) {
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
# if by the dates of commits a fork had this version before every proved source that is none, it is asked for its parent: some authors are
# found only so. $false: there is none, $null: no answer
function Step-FirstFork {
    $all = $G.Proved; if (-not (Set-Clock $all)) { return $null }
    $claims = @(Get-Claims $all (0..($all.Count - 1)) 'version')
    $fork = $claims | Where-Object { $all[$_.Of].Fork -and -not $all[$_.Of].Stays } |
        Sort-Object @{ e = { $_.Since }; Descending = $true }, @{ e = { $_.Of } } | Select-Object -First 1
    if (-not $fork -or @($claims | Where-Object { (-not $all[$_.Of].Fork -or $all[$_.Of].Stays) -and $_.Since -ge $fork.Since })) { return $false }
    if (Step-Fork $all[$fork.Of]) { $true } else { $null }
}
# Takes the fork out of $G.Proved if its parent is proved, which comes there; else it Stays: it counts like any other. A parent that had this very
# version and has removed the skill is for Test-GoneBefore.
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
    if ($had -and -not $Fork.Link) { $G.Proved = @($G.Proved | Where-Object { $_ -ne $Fork }) } else { $Fork.Stays = $true }
    $true
}

# ---- Folders ----
# what the system says, to stand within a sentence of ours
function Get-Said($Record) { ($Record.Exception.GetBaseException().Message -replace '\s+', ' ').TrimEnd('. ') }
# what ended a command: a sentence of ours as it is, or that of the system within one
function Get-Refusal($Record) {
    $e = $Record.Exception
    if ($e.WasThrownFromThrowStatement -and -not $e.InnerException) { $e.Message } else { "this could not be done. Windows says: $(Get-Said $Record)." }
}
# of a file, a folder or a branch. Somebody else has chosen the name, so it stays one line of a sensible length without colours or the like, and one that
# could pass for words of ours stands in quotes
function Get-Shown($File) {
    $f = ($File -replace '[^ -~]+', '?').Replace('"', "'"); if ($f.Length -gt 120) { $f = "$($f.Substring(0, 80))...$($f.Substring($f.Length - 37))" }
    Get-Unbroken $(if ($f -match '^[A-Za-z0-9._/@+~:\\-]*$') { $f } else { "`"$f`"" })
}
function Get-GitTop($Path) {   # the git checkout that it is in; nothing if it is in none
    for ($p = $Path; $p; $p = [IO.Path]::GetDirectoryName($p)) { if (Test-Path -LiteralPath (Join-Path $p '.git')) { return $p } }
}
# by type: files kept in a cloud folder have the reparse attribute too
function Test-Link($Item) { $Item.Attributes -band [IO.FileAttributes]::ReparsePoint -and $Item.LinkType -in 'Junction', 'SymbolicLink' }
function Test-LinkAt($Path) {
    try {
        [bool](Test-Link $(if ([IO.File]::GetAttributes($Path) -band [IO.FileAttributes]::Directory) { [IO.DirectoryInfo]$Path } else { [IO.FileInfo]$Path }))
    } catch { $false }
}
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
# the scheduler's starts do not have a shell's variables, so the folders they name are written down: "own|also FOLDER_OF_THE_LIST NEW_PLACE"
function Save-Moved {
    $was = @(Get-Moved); $new = @()
    foreach ($m in $Moved) {
        $k, $m = $m -split '='; $v = ("$([Environment]::GetEnvironmentVariable($k))" -replace '/', '\').TrimEnd('\')
        if ($v -notmatch '^([a-z]:\\|\\\\)[^\r\n]+$' -or -not (Test-Folder $v)) { continue }
        $v = [IO.Path]::GetFullPath($v); if ($v -eq "$UserHome\$m") { continue }
        foreach ($p in @($Own | ForEach-Object { "own $_" }) + @($Also | ForEach-Object { "also $_" })) {
            $kind, $d, $null = $p -split ' ', 3; if ($d.StartsWith("$m/")) { $new += "$kind $d $v$($d.Substring($m.Length) -replace '/', '\')" }
        }
    }
    $new = @($new | Where-Object { $_ -notin $was })
    if ($new) { Write-Bytes "$Itself\folders.$PID" $Utf8.GetBytes((($was + $new) -join "`r`n") + "`r`n"); Move-Over "$Itself\folders.$PID" "$Itself\folders" }
}
function Get-Moved { try { Read-Lines "$Itself\folders" } catch { } }
function Get-Programs {   # every program with its folder: Kind, own or also, Name, and Folder, empty if it has none
    $names = @{}
    foreach ($p in @($Own | ForEach-Object { "own $_" }) + @($Also | ForEach-Object { "also $_" })) {
        $kind, $d, $n = $p -split ' ', 3; $names[$d] = $n
        @{ Kind = $kind; Name = $n; Folder = $(if ($d -ne '-') { "$UserHome\$($d -replace '/', '\')" }) }
    }
    foreach ($m in Get-Moved) { $kind, $d, $f = $m -split ' ', 3; if ($names[$d]) { @{ Kind = $kind; Name = $names[$d]; Folder = $f } } }
}
# has the program a folder on this computer? Whatever lies in it: whether the program itself is there nobody can tell (ARCHITECTURE.md, "The programs")
function Test-Here($Folder) { Test-Folder ([IO.Path]::GetDirectoryName($Folder)) }
# where a skill can be installed: Name and Folder, the shared one first, then of the programs that do not read it
# those that are here, each once
function Get-Installable {
    @{ Name = $Universal; Folder = $Common }
    $was = @{}; Get-Programs | Where-Object { $_.Kind -eq 'own' -and -not $was[$_.Name] -and (Test-Here $_.Folder) } | ForEach-Object { $was[$_.Name] = 1; $_ }
}
function Get-Plain($Text) { $Text.ToLowerInvariant() -replace '[^a-z0-9]' }
# which programs are meant? The name, or "? word" for one that is none. A run of words is one name, the longest
# first; only letters and digits count
function Find-Programs($Words) {
    $names = @{ universal = $Universal; universalfolder = $Universal }
    foreach ($p in Get-Programs) { $k = Get-Plain $p.Name; if (-not $names[$k]) { $names[$k] = $p.Name } }
    $words = @("$Words" -split '[,\s]+' | Where-Object { $_ -match '[a-z0-9]|[^ -~]' })   # a word in other letters is no name, but must not be passed over
    @(for ($i = 0; $i -lt $words.Count; $i = $last + 1) {
        $last = -1; $s = ''
        for ($j = $i; $j -lt $words.Count -and (Get-Plain $words[$j]); $j++) { $s += Get-Plain $words[$j]; if ($names[$s]) { $last = $j; $hit = $names[$s] } }
        if ($last -lt 0) { $hit = "? $($words[$i])"; $last = $i }
        $hit
    }) | Select-Object -Unique
}
function Get-Folders {   # every folder that skills may be in
    foreach ($d in @("$Shared ") + $Own + $Also) { $d = ($d -split ' ')[0]; if ($d -ne '-') { "$UserHome\$($d -replace '/', '\')" } }
    Get-Moved | ForEach-Object { ($_ -split ' ', 3)[2] }
}
# the same place without the links above the home folder
function Get-Straight($Path) { if ($Path.StartsWith("$UserHome\")) { "$(Get-RealPath $UserHome)$($Path.Substring($UserHome.Length))" } else { $Path } }
# Does this folder of skills lead, by a link, into a checkout of the very repository that the skill in hand is from? 'source'; 'unsure' if git does not tell;
# nothing if not: any other repository there is the person's own, and the folder is one like all others
function Get-OfTheSource($Folder) {
    $is = Get-RealPath $Folder; if (-not $is -or -not $X.host -or $is -eq (Get-Straight $Folder)) { return }
    $top = Get-GitTop $is; if (-not $top) { return }
    if (-not (Test-Git) -or ($r = Invoke-Git $top 'remote -v').Code) { return 'unsure' }
    # By all the names that we know of it: what is in hand may come from an address, and the former ones stand in the state.
    $names = "$($X.repo) $($X.renamed_from)"; $noted = Get-Noted; $itsNames = "$($noted.repo) $($noted.renamed_from)"
    # Is it that repository? By its number; while nobody has asked for that, by any of those names.
    if ($noted -and $(if ($X.id) { $noted.id -eq $X.id } else { $noted.host -eq $X.host -and $X.repo -in ($itsNames -split ' ') })) { $names += " $itsNames" }
    # Whatever the host is called there: with two accounts people give it other names in the settings of ssh.
    $names = @($names -split ' ' | Where-Object { $_ } | ForEach-Object { [regex]::Escape($_) }) -join '|'
    if ($r.Out -split '\n' -replace '^[^\t]*\t' -replace ' \((fetch|push)\).*$' -match "[/:]($names)(\.git)?/*$") { 'source' }
}
# Is it left alone, for somebody develops the skill there? Returns why: 'link' if it is a link out of the folders of skills into a checkout, or its SKILL.md is
# one; else as Get-OfTheSource, but not with AnySource. Folder: the folder of skills where it was found
function Get-Apart($Real, $Skill, $Folder, [switch]$AnySource) {
    if (Test-LinkAt "$Real\SKILL.md") { return 'link' }
    if ((Test-Path -LiteralPath "$Real\.git") -or -not (Get-GitTop $Real)) { return }
    $in = @(if ($Folder -and -not (Test-LinkAt "$Folder\$Skill")) { $Folder } else { Get-Folders }) |
        Where-Object { "$(Get-RealPath $_)\$Skill" -eq $Real } | Select-Object -First 1
    if (-not $in) { 'link' } elseif (-not $AnySource) { Get-OfTheSource $in }
}
function Get-Skills {   # the names of all skills in the folders
    $names = @{}
    foreach ($p in Get-Folders) {
        if (Test-Folder $p) {
            try {
                foreach ($s in [IO.Directory]::GetDirectories($p)) {
                    if ((Test-File "$s\SKILL.md") -and -not [IO.Path]::GetFileName($s).StartsWith('.')) {
                        $n = [IO.Path]::GetFileName($s); if (-not $names[$n]) { $names[$n] = $n }
                    }
                }
            } catch { }
        }
    }
    $sorted = [string[]]@($names.Values); [Array]::Sort($sorted, [StringComparer]::OrdinalIgnoreCase); $sorted
}
# its copies, in the order of the folders. One that somebody develops behind a link only if there is no other, and never with Straight
function Get-Copies($Skill, [switch]$Straight) {
    $linked = $null; $was = @{}
    foreach ($d in Get-Folders) {
        if (-not (Test-File "$d\$Skill\SKILL.md")) { continue }
        $r = Get-RealPath "$d\$Skill"
        if (-not $r -or $was[$r]) { continue }
        # where the skill is from is another question: Update-Folders asks it
        if (-not (Get-Apart $r $Skill $d -AnySource)) { $was[$r] = 1; $r } elseif (-not $linked) { $linked = $r }
    }
    if ($linked -and -not $was.Count -and -not $Straight) { $linked }
}
function Get-Copy($Skill, [switch]$Straight) { Get-Copies $Skill -Straight:$Straight | Select-Object -First 1 }   # the first of them
# the hashes of all of them that prove anything
function Get-TextsAt($Skill) {
    Get-Copies $Skill | ForEach-Object { if (-not (Test-Textless "$_\SKILL.md")) { Get-Hashes "$_\SKILL.md" } } | Select-Object -Unique
}
function Test-Name($N) { $N -cmatch '^[A-Za-z0-9_][A-Za-z0-9._-]*$' }
# which programs have it, and is it updated there? Without Skill of all skills, and then the folders are gone over once for all. Into $G.Lie, for each skill
# its copies: Program, At, the folder in the program's, Real, the one that this really is, and Word: there, for one that is not enabled; updated; comes, for
# one that is not there yet; else what lies under the name of one that is enabled: other, goes (as agreed, when the version has waited), stuck (only the
# person can put it right) or unseen. Into $G.State for each skill that is enabled: enabled, or asleep if the scheduler does not start it: then none is
# updated. Into $G.Instead what Get-Outcome says, if no copy of it is
function Find-WhereTheyLie($Skill) {
    $G.Lie = @{}; $G.State = @{}; $G.Instead = @{}; $word = @{}; $comes = @{}
    foreach ($s in @(if ($Skill) { $Skill } else { Get-Enabled })) {
        if (-not (Test-Enabled $s)) { continue }   # one whose state is not whole counts as none
        $sleeps = Test-Asleep $s; $G.State[$s] = if ($sleeps) { 'asleep' } else { 'enabled' }
        $lines = @(try { Read-Lines "$Root\$s\state" } catch { })
        $stuck = @($lines -cmatch '^wrong self ' | ForEach-Object { ($_.Substring(11) -split "`t", 2)[0] })   # only the person can put it right
        foreach ($line in $lines) {
            if ($line -cmatch '^other (\S+) (.+)$') { $word["$s $($Matches[2])"] = 'other'; continue }
            if ($line -cnotmatch '^dir (\S+) (\S+) (.+)$') { continue }
            $was = $Matches[1]; $at = "$s $($Matches[3])"
            if ($was -eq 'ok' -or ($was -in $Holds + 'yes' -and $Matches[3] -notin $stuck -and '' -notin $stuck)) { $word[$at] = 'updated' }
            elseif ($was -in $Holds + 'yes') { $word[$at] = 'stuck' } elseif ($was -ne 'add') { $word[$at] = 'goes' }
            if ($was -in $ToCome -and -not $sleeps) { $comes[$at] = 1 }
        }
    }
    foreach ($p in @(@{ Name = $Universal; Folder = $Common }) + @(Get-Programs)) {
        if (-not $p.Folder -or -not (Test-Folder $p.Folder)) { continue }
        $real = Get-RealPath $p.Folder; if (-not $real) { continue }
        $names = @(if ($Skill) { $Skill } else { try { [IO.Directory]::GetDirectories($p.Folder) | ForEach-Object { [IO.Path]::GetFileName($_) } } catch { } })
        foreach ($n in $names) {
            if (-not (Test-Name $n) -or -not (Test-File "$($p.Folder)\$n\SKILL.md")) { continue }
            $its = if (Test-LinkAt "$($p.Folder)\$n") { Get-RealPath "$($p.Folder)\$n" } else { "$real\$n" }
            $k = if (-not $G.State[$n]) { 'there' } else { @(@($word["$n $its"], $word["$n $real\$n"], 'unseen') -ne $null)[0] }
            $G.Lie[$n] += @(@{ Program = $p.Name; Word = $k; At = "$real\$n"; Real = $its })
        }
        foreach ($s in $G.State.Keys) {
            if ($comes["$s $real\$s"]) { $G.Lie[$s] += @(@{ Program = $p.Name; Word = 'comes'; At = "$real\$s"; Real = "$real\$s" }) }
        }
    }
    foreach ($s in $G.State.Keys) {
        $good = @($G.Lie[$s] | Where-Object { $_.Word -eq 'updated' })
        # Somebody has copied the folder of one that is updated: the next check takes it in.
        foreach ($c in @($G.Lie[$s] | Where-Object { $_.Word -eq 'unseen' })) {
            $keep = $X.Clone()
            try { [void](Read-State "$Root\$s"); $apart = Get-Apart $c.Real $s } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
            if ($apart) { continue }
            try {
                $text = @(Get-Hashes "$($c.Real)\SKILL.md")[0]
                if (@($good | Where-Object { @(Get-Hashes "$($_.Real)\SKILL.md")[0] -eq $text })) { $c.Word = 'updated' }
            } catch { }
        }
        if ($good -or $G.State[$s] -eq 'asleep') { continue }
        $keep = $X.Clone()   # what is wrong with one that is updated nowhere?
        try { [void](Read-State "$Root\$s"); $X.Skill = $s; $G.Instead[$s] = Get-Outcome }
        finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    }
}
$Another = 'another skill of this name or one changed by hand'; $Developed = 'a link to where somebody develops it'
function Get-WhyApart($Word) {   # by the word in a record of other
    switch ($Word) {
        'link' { $Developed }
        'source' { 'in a git checkout of the very repository that the skill comes from' }
        'unsure' {
            if (Test-Git) { 'in a git repository, and git does not tell whether the skill is developed there' }
            else { 'in a git repository, and git is not installed, so nobody can tell whether the skill is developed there' }
        }
    }
}
# each of the skills as a person sees it everywhere, by $G.Lie: with the programs in whose folders it is updated. What else lies under its name is not said
# here. Short: of more than ten programs nine are named; Updated: for a sentence that says itself that it is
function Get-Rows($Skills, [switch]$Short, [switch]$Updated) {
    $named = {
        param($Copies)
        $names = @($Copies | ForEach-Object { $_.Program } | Select-Object -Unique)
        if ($Short -and $names.Count -gt 10) { $names = @($names[0..7]) + "$($names[8]) and $($names.Count - 9) more" }
        if ($names) { " ($($names -join ', '))" }
    }
    foreach ($s in $Skills) {
        $its = @($G.Lie[$s] | Where-Object { $_ -and $_.Word -ne 'comes' }); $all = & $named $its
        $good = & $named @($its | Where-Object { $_.Word -eq 'updated' })
        if ($Updated) { "$s$good" }
        elseif (-not $G.State[$s]) { "$s$all" }
        elseif ($G.State[$s] -eq 'asleep') { "$s$(if ($good) { $good } else { $all }): its task is disabled in the system's scheduler, or gone" }
        elseif (-not $good) { "$s$($all): $($G.Instead[$s])" }
        else { "$s$good $(Get-Green 'ENABLED')" }
    }
}
function Get-StandingToo { if (-not $G.Instead[$X.Skill]) { " $(Get-Standing)" } }   # unless the row of the skill in hand has said it

# Goes over the folders: drops those that are gone, takes new ones with this very skill, leaves others alone.
function Update-Folders {   # sets Unasked, if there was no answer about a new one: it is asked about the next time
    $X.Unasked = $false; $dir = @(); $other = @(); $seen = @{}; $adding = @($X.dir | Where-Object { $_.Was -eq 'add' }).Count
    foreach ($d in $X.dir) {   # what a person has agreed to is only what lay there then
        if ($d.Was -notin $Agreed) { continue }
        if ((Test-GivesWay $d.Path $d.With) -or (Test-There (Get-Beside $d.Path))) { $dir += $d }
        elseif ($d.Was -eq 'in' -and -not (Test-LinkAt $d.Path) -and -not (Test-File "$($d.Path)\SKILL.md")) { $dir += New-Dir 'add' '-' $d.Path }
        else { continue }
        $seen[$d.Path] = 1
    }
    foreach ($folder in Get-Folders) {
        $at = "$folder\$($X.Skill)"; if (-not $adding -and -not (Test-There $at)) { continue }
        $real = Get-RealPath $at
        if (-not $real -or $seen[$real] -or $seen["$(Get-RealPath $folder)\$($X.Skill)"]) { continue }
        $was = @($X.dir | Where-Object { $_.Path -eq $real })[0]; $text = Test-File "$real\SKILL.md"
        if (-not $text -and $was.Was -ne 'add' -and -not ($was -and (Test-IsCopy $real))) { continue }
        $seen[$real] = 1
        # one that is updated already stays so while git is silent
        $why = Get-Apart $real $X.Skill $folder; if ($why -and ($why -ne 'unsure' -or -not $was)) { $other += @{ Was = $why; Path = $real }; continue }
        if ($text -and (Test-HalfUpdated $was)) { $was = New-Dir 'new' $was.With $real }   # somebody has put it back
        if ($was.Was -in $Agreed -or ($was.Was -eq 'add' -and $text)) { $was = $null }   # something else than what was agreed to
        $mine = Test-Ours $real $was
        if ($null -eq $mine) { $X.Unasked = $true; continue }
        if ($mine) { $dir += if ($was) { New-Dir $was.Was $was.With $real } else { New-Dir 'new' '?' $real } }
        else {
            $other += @{
                Was = $(if ((Test-Path -LiteralPath "$real\.git") -and -not (Test-Git)) { '-' }
                    else { try { @(Get-Hashes "$real\SKILL.md")[0] } catch { '-' } })
                Path = $real
            }
        }
    }
    $X.dir = $dir; $X.other = $other
}
function Test-Copies {   # is a copy of a skill that is not enabled from the source at hand? 'some'; 'none' is, 'silent': no answer
    foreach ($k in $Lists) { $X[$k] = @() }
    Update-Folders
    if ($X.Unasked) { 'silent' } elseif ($X.dir) { 'some' } else { 'none' }
}
function Test-Ours($Folder, $Was) {   # is the skill in it the one from the source? Was: its record so far. $null: no answer
    if (-not (Test-File "$Folder\SKILL.md")) { return $true }
    try { $all = @(Get-Hashes "$Folder\SKILL.md") } catch { return [bool]$Was }   # one that cannot be read is no reason to leave the others
    $hash = $all[0]
    if (-not $Was -and -not (Test-Path -LiteralPath "$Folder\.git") -and (Test-Textless "$Folder\SKILL.md")) { return $false }
    if (Test-Path -LiteralPath "$Folder\.git") {
        if ($X.path) { return $false }
        if ($Was) { return $true }
        if (-not (Test-Git)) { return $false }   # nobody can tell; without a hash it is asked about again when git is there
        $r = Invoke-Git $Folder 'rev-parse -q --verify HEAD:SKILL.md'; if ($r.Code -eq 0) { $all = @($r.Out.Trim()) }
    }
    # by a text of the source before, only a folder that is still to go over
    $had = @($X.had | Where-Object { "$($Was.With)".StartsWith('~') -or -not $_.Version.StartsWith('~') })
    if (@(@($X.file) + $had + $X.now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $all })) { return $true }
    # A person has edited it, or has put another skill in its place? It is the same one while most of its lines are there.
    if ($Was -and (Test-Alike (Join-Path $X.Folder 'SKILL.md') "$Folder\SKILL.md")) { return $true }
    if ($Was -and (Test-Spoilt "$Folder\SKILL.md")) { return $true }
    if (-not $X.Adding -and @($X.other | Where-Object { $_.Was -eq $hash -and $_.Path -eq $Folder })) { return $false }
    if ($null -ne (Get-GhTree $Folder)) { return $true }
    $proof = Find-Proof $all
    if ($null -eq $proof) { return $null }
    if ($proof) { $X.Proof = $proof.Commit; return $true }
    # a clone of the source is one whatever is committed on top, and the author may have rewritten the history since
    (Test-Path -LiteralPath "$Folder\.git") -and [bool]@(Get-RemotesThere $Folder)
}
function Test-GivesWay($Folder, $With) {   # is it still what a person has agreed to replace? With: the hash of its SKILL.md, or link
    if ($With -eq 'link') { return Test-LinkAt $Folder }
    (-not (Test-LinkAt $Folder)) -and (Test-File "$Folder\SKILL.md") -and @(try { Get-Hashes "$Folder\SKILL.md" } catch { })[0] -eq $With
}
function Test-Alike($Ours, $File) {   # is more than half of it there? What every skill of the name has does not count
    try {
        $a = @($(if ($Ours.Lines) { $Ours.Lines } else { [IO.File]::ReadAllLines($Ours) }) |
            Where-Object { $_.Trim() -and $_ -cnotmatch '^(---$|name:)' } | Select-Object -Unique)
        $b = @{}; [IO.File]::ReadAllLines($File) | ForEach-Object { $b[$_] = 1 }
    } catch { return $false }
    @($a | Where-Object { $b.ContainsKey($_) }).Count * 2 -gt $a.Count
}
# has it nothing but what every skill of the name has? Many a repository has had such a SKILL.md, so it proves nothing. Zeros and the mark at the
# beginning do not count, nor does what gh writes. $false: it has a text, or it cannot be read
function Test-Textless($File, $Text) {   # Text: that of a file which git has
    if ($File) { try { $Text = $Latin.GetString([IO.File]::ReadAllBytes($File)) } catch { return $false } }
    -not @($Text -replace '[\x00\r\f\v\xEF\xBB\xBF\xFE\xFF\uFEFF]' -split '\n' |
        Where-Object { $_ -match '[^ \t]' -and $_ -cnotmatch '^(---[ \t]*$|name:|[A-Za-z_-]+:[ \t]*("")?('''')?[ \t]*$| *github-[a-z-]*:)' }).Count
}
function Get-NoRoom($Skills) {   # why the skill cannot be put into this folder of skills; nothing if it can
    $p = $Skills; $can = $false; while ($p -and -not (Get-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue)) { $p = [IO.Path]::GetDirectoryName($p) }
    # Windows does not tell in any other way whether one may write there
    if ($p -and (Test-Folder $p)) { try { $probe = [IO.Directory]::CreateDirectory("$p\.$Name-$PID"); $can = $true; $probe.Delete() } catch { } }
    if (-not $can) { return "$(Get-Short $Skills) cannot be written to, so $($X.Skill) is not there." }
    $why = Get-OfTheSource $Skills; if ($why) { "$(Get-Short $Skills) is $(Get-WhyApart $why), so it is left alone and $($X.Skill) is not there." }
}
function Test-There($Path) { (Test-File $Path) -or (Test-Folder $Path) -or (Test-LinkAt $Path) }
# is there nothing, or an empty folder? What is ours does not count: the note, and the working folder of a start that was killed
function Test-Empty($Path) {
    try {
        -not (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue) -or
            ((Test-Folder $Path) -and
                -not @([IO.Directory]::GetFileSystemEntries($Path) | Where-Object { [IO.Path]::GetFileName($_) -notin $NoteName, ".$Name" }))
    } catch { $false }
}
function Test-Filled($Path) { (Test-LinkAt $Path) -or -not (Test-Empty $Path) }
function Remove-Folder($Path, $But = @()) {   # does not follow links, unlike Remove-Item in 5.1. But: names of what stays there, and then the folder does too
    if (-not (Test-Folder $Path)) { return }
    $folder = [IO.DirectoryInfo]$Path; $folder.Attributes = 'Directory'
    foreach ($i in $folder.GetFileSystemInfos()) {
        if ($i.Name -in $But) { continue }
        if (Test-Link $i) { $i.Delete() }
        elseif ($i -is [IO.DirectoryInfo]) { Remove-Folder $i.FullName }
        else { try { $i.Attributes = 'Normal' } catch { }; $i.Delete() }
    }
    if (-not $But) { $folder.Delete() }
}

# ---- An update ----
# Is it a name that no list may use in a skill's folder, be it that of a version or one that we have written down ourselves? It leads out of it, or means what
# is ours there, or git's: in any case of the letters, with a blank or dot behind it, which Windows drops, as a stream of it, or by the short name that
# Windows gives beside a long one: at least its first two letters, some signs and a number
function Test-OddName($File) {
    $File -match '[\x00-\x1f\x7f\\<>:"|?*]' -or $File -match '^ ' -or $File -eq $NoteName -or "/$File/" -like "/.$Name/*" -or
        "/$File/" -match '/\.\.?/|//|/\.git/|[ .]/|/(con|prn|aux|nul|(com|lpt)[\d\u00b9\u00b2\u00b3])(\.[^/]*)?/|/(gi|sk|wh)[^/.~]{0,4}~\d+(\.[^/.]{0,3})?/'
}
function Get-Unfit($List) {   # why this version cannot be installed; nothing if it can
    if ($List.Count -gt 2000) { return 'it has too many files' }
    $seen = @{}; $ok = $false
    foreach ($e in $List) {
        $f = $e.File
        if ($f -ceq 'SKILL.md') { $ok = $true }
        if ($e.Mode -eq '120000') { return "it has a link in it, $(Get-Shown $f)" }
        if ($e.Mode -eq '160000') { return "it has another repository in it, $(Get-Shown $f)" }
        if (Test-OddName $f) { return "it has a file with a name that is not allowed, $(Get-Shown $f)" }
        if ($seen[$f]) { return "two of its files differ only in case, $(Get-Shown $f)" }
        $seen[$f] = 1
    }
    if (-not $ok) { 'it has no SKILL.md' }
}
function Get-FirstCommit($Answer) { [regex]::Match($Latin.GetString($Answer.Bytes), 'Commit/([0-9a-f]{40})').Groups[1].Value }   # of a feed: the latest
function Get-Touch {   # the last commit that touched the folder there: GitHub's feed is not counted. '': it does not tell
    if ($X.host -ne 'github.com' -or -not $X.Commit -or -not $X.there) { return '' }   # of a whole repository the head tells it
    $r = Send-One "github.com/$($X.repo)/commits/$($X.Commit)/$(ConvertTo-Address $X.there).atom"
    # Led on to another address: the repository has a new name, which has to be learnt.
    if ($r -and $r.Path -match "/$([regex]::Escape($X.repo))/commits/") { Get-FirstCommit $r } else { '' }
}
function Test-Skill($List) { [bool]@($List | Where-Object { $_.File -ceq 'SKILL.md' }) }
# those that were not there yet when the skill was last seen in its place: another skill of the name may have been beside
# it all along. $null: no answer
function Select-Newcomer($Folders) {
    $at = if ($X.waiting_at) { $X.waiting_at } else { $X.version_at }
    if (-not $at) {   # it is not on yet: what was there before the commit that took it away?
        $changes = Get-History 'HEAD' (Get-FileIn $X.there)
        if ($null -eq $changes) { return $null } elseif (-not $changes) { return , @() }
        $then = Get-List "$($changes[0].Commit)%5E" ''
        if ($null -eq $then -and -not $G.Cut) { return $null } elseif (-not $then) { return , @() }
        $were = @(Get-FoldersIn $then); return , @($Folders | Where-Object { $_ -cnotin $were })
    }
    $was = if ($X.waiting_at) { $X.there } else { $X.path }
    $answers = @(Send-Many @(@($was) + $Folders | ForEach-Object { Get-Raw $at (Get-FileIn $_) }) -Method HEAD)
    if (@($answers | Where-Object { $_.Code -notin 200, 404 })) { return $null }
    if ($answers[0].Code -ne 200) { return , @() }   # a host that has dropped the commit says 404 to everything
    , @(for ($i = 1; $i -lt $answers.Count; $i++) { if ($answers[$i].Code -eq 404) { @($Folders)[$i - 1] } })
}
# to where has its author moved the skill? Sets there and returns the list; $false: nowhere, or it may be any of several, $null: no answer
function Find-Moved {
    # A clone is always the whole repository, wherever the skill is in it.
    if (-not $X.there -and
        @(@($X.dir | ForEach-Object { $_.Path }) + (Get-Copy $X.Skill) | Where-Object { $_ -and (Test-Path -LiteralPath "$_\.git") })) { return $false }
    $all = Get-Moment ''
    if ($null -eq $all) { if ($G.Cut) { return $false } else { return $null } }
    $hashes = @($X.file | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { $_.Hash })
    $md = "$($X.Folder)\SKILL.md"; if (-not $X.Folder -or -not (Test-File $md)) { $md = "$(Get-Copy $X.Skill)\SKILL.md" }
    if (-not $hashes -and (Test-File $md)) { try { $hashes = @(Get-Hashes $md) } catch { } }
    $rows = @(Get-Ranked $all $hashes "$($X.there)")   # in its place after all, for the author was still pushing?
    $best = if ($rows) { $rows[0].Rank } else { 4 }; $found = @(if ($best -lt 4) { Get-Equals $rows })
    # The folder may have another name than the skill. In a big collection every push would have hundreds of files read.
    if ($best -eq 3) { $found = Select-Newcomer $found; if ($null -eq $found) { return $null } }
    if (-not $found.Count -and $rows.Count -le 200) {
        $found = Find-ByName $all -Free; if ($null -eq $found) { return $null }
        if ($found.Count) { $found = Select-Newcomer $found; if ($null -eq $found) { return $null } }
    }
    if ($found.Count -ne 1) { return $false }
    $X.there = $found[0]
    , (Get-List 'HEAD' $X.there)
}
function Find-Now {   # the files of the skill of the state at hand, where it is now. Sets there, and gone, the reason if it is nowhere. $null: no answer
    # The commit was asked for by name, and the name may be a stranger's by now.
    if (-not (Get-About -Known)) {
        if ($G.Code -ne 404) { return $null }
        $X.gone = 'the repository is no longer there'; $X.Commit = ''; return , @()
    }
    $list = Get-Moment $X.there; $why = ''
    if ($null -eq $list) { return $null }
    if (-not (Test-Skill $list)) {
        $found = Find-Moved
        if ($null -eq $found) { return $null }
        if ($false -ne $found) { $list = $found }
        elseif (-not $list.Count) { $why = 'its author has removed it, or has moved it and it is not certain where' }
    }
    $X.gone = $why; , $list
}
# It was gone at the last look and nothing new has been pushed: is its SKILL.md there after all? A look that was wrong must not stand until
# the next push. Asking for a file's headers is not counted.
function Test-Back {   # $null: no answer
    if (-not ($X.gone -and $X.Commit -and $X.Commit -ceq $X.head)) { return $false }
    $code = (Send-Many (Get-Raw $X.Commit (Get-FileIn $X.there)) -Method HEAD).Code
    if ($code -le 1 -or $code -ge 500 -or $code -in 403, 429) { return $null }
    $code -eq 200
}
function Update-Knowledge {   # asks what is new. $false: no answer
    $X.error = ''; $X.wrong = @()
    if ($X.waiting -and -not $X.now) { $X.head = ''; $X.touched = '' }   # 0.8.1 did not write down what that version has
    if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { $X.Commit = '' } else { return $false } }
    $behind = Test-Back; if ($null -eq $behind) { return $false }
    $first = $X.Commit; $touch = if ($first -eq $X.head) { $X.touched } else { Get-Touch }
    if ($touch -and $touch -eq $X.touched -and -not (Test-Due)) {   # whatever was pushed, it was not this skill
        $X.head = $X.Commit; if ($X.waiting) { $X.waiting_at = $X.Commit } else { $X.version_at = $X.Commit }
    }
    elseif (-not $X.Commit -or $X.Commit -ne $X.head -or (Test-Due) -or $behind) {
        $was = $X.there; $list = Find-Now; if ($null -eq $list) { return $false }
        $X.touched = if ($X.gone -or $X.Commit -ne $first -or $X.there -cne $was -or -not (Test-Skill $list)) { '' } else { $touch }
        $X.head = $X.Commit; $v = if (-not $X.gone) { Get-Version $list }
        # Something else may have put it somewhere while it waited, and it is a later one than the installed all the same.
        if ($X.waiting -and $v -ne $X.waiting) { Add-Had "+$($X.waiting)" $X.now }
        if ($X.gone) { $X.waiting = ''; $X.refused = '' }
        else {
            if ($v -eq $X.version) { $X.waiting = ''; $X.waiting_at = ''; $X.refused = ''; Set-NowThere; $X.version_at = $X.Commit }
            else {
                # Not asked again when its time has come: where the log does not answer the wait would begin anew, and a computer that is on
                # once a week would never have a version.
                if ($v -ne $X.waiting) { $X.waiting = $v; $X.refused = "$(Get-Unfit $list)"; $X.seen = $X.HostNow - $Day * (Get-Lain) }
                if (Test-Skill $list) { $X.waiting_at = $X.Commit }
            }
        }
        $X.now = @(if ($X.waiting) { $list })
    }
    $X.checked = Get-Today; if ($X.Commit) { $X.main = $X.Branch }
    Update-Folders
    if ($X.gone) { $X.Unasked = $false }   # nobody can answer
    foreach ($d in $X.dir) { if ($d.Was -eq 'ok') { $why = Get-LeftOver $d.Path; if ($why) { Set-Wrong $d.Path $why } } }
    if ($X.dir) { $X.missing = '' } elseif (-not $X.missing) { $X.missing = $X.HostNow }
    $true
}
# where the latest one is, the installed one is too
function Set-NowThere {
    if ($X.path -cne $X.there -and $X.version_at) { $X.moved_from = "$($X.version_at) $($X.path)" }; $X.path = $X.there
}
# For how many whole days, up to the wait, has what waits been there without a break? The host's own log is asked for each day, for a hacked
# version may come, be taken back and come again; what it does not tell counts as a break. At GitHub the last commit that touched the folder
# tells it, which is not counted.
function Get-Lain {
    $n = [int]$X.days; if ($X.refused -or $G.Fresh -or $n -le 0) { return 0 }
    # Another branch may be the main one now, and may have had the version for long: GitLab's log goes by the name of the branch.
    if (($X.version -or $X.main) -and (-not $X.Branch -or $X.main -cne $X.Branch)) { return 0 }
    $places = @("$($X.there)", "$($X.path)" | Select-Object -Unique); $nth = 0; $lain = 0; $feeds = $X.host -eq 'github.com'
    if ($feeds) {   # for each place that of now and of each day
        $ask = foreach ($p in $places) {
            foreach ($i in 0..$n) {
                "github.com/$($X.repo)/commits/$(if ($i) { "HEAD%40%7B$i.days.ago%7D" } else { $X.Commit })$(if ($p) { "/$(ConvertTo-Address $p)" }).atom"
            }
        }
        $touched = @(Send-Many $ask -AtOnce 10 | ForEach-Object { if ($_.Code -eq 200) { Get-FirstCommit $_ } else { '' } }); $by = $touched[0]
    }
    while ($lain -lt $n) {
        $i = $nth * ($n + 1) + $lain + 1
        if (-not $(if ($feeds) { $touched[$i] -and $touched[$i] -eq $by } else { Test-WasThere ($lain + 1) $places[$nth] })) {
            if ($nth -or $places.Count -eq 1 -or -not (Test-WasThere ($lain + 1) $places[1])) { break }
            $nth = 1; if ($feeds) { $by = $touched[$i + $n + 1] }   # it has been moved since
        }
        $lain++
    }
    if (-not $feeds) { return $lain }
    # A merge brings in commits of any date, and a branch made anew answers with its oldest state: so for the earliest day the files themselves are looked at.
    while ($lain -gt 0 -and -not (Test-WasThere $lain $places[$nth])) {
        $since = if (-not (Get-Before -Days $lain)) { Get-BranchBorn }; $less = if ($since) { [int][Math]::Floor(($X.HostNow - $since - 1) / $Day) } else { 0 }
        $lain = if ($less -lt $lain) { $less } else { 0 }
    }
    [Math]::Max($lain, 0)
}
function Test-WasThere($Days, $Folder) {   # did the main branch have what waits in this folder so many days ago? $false: no, or nobody tells
    $old = Get-Before -Days $Days
    if (-not $old) { return $false } elseif ($old -eq $X.Commit -and $Folder -ceq "$($X.there)") { return $true }
    # When the whole repository was asked for, for the search, one request more serves all its skills.
    if ($G.Trees.ContainsKey("$($X.host)/$($X.repo)@HEAD")) { [void](Get-List $old '') }
    $then = Get-List $old $(if ($X.Folder -ne $Itself) { $Folder })
    [bool]$then -and (Get-WhatItIs $then) -eq $X.waiting
}
# the version; of the program itself it is the hash of its one file
function Get-WhatItIs($List) {
    if ($X.Folder -eq $Itself) { "$(@($List | Where-Object { $_.File -ceq "$Name.ps1" } | ForEach-Object { $_.Hash })[0])" } else { Get-Version $List }
}
# Three hours short: with one check a day, a few minutes earlier than the day before, the wait would end a day late.
function Get-WaitEnd { [long]"0$($X.seen)" + [int]$X.days * $Day - $(if ([int]$X.days) { 10800 } else { 0 }) }
function Test-Due { $X.waiting -and -not $X.refused -and $X.HostNow -ge (Get-WaitEnd) }

# writes down why it has not got the version; a reason where trying again may help begins with a blank
function Set-Wrong($Folder, $Why) { $X.wrong += @{ Word = $(if ($Why[0] -eq ' ') { 'again' } else { 'self' }); Path = $Folder; Why = $Why.TrimStart() } }
function Get-Reasons($Word) {   # for people
    @($X.wrong | Where-Object { $_.Word -eq $Word } | ForEach-Object { "$(if ($_.Path) { "$(Get-Unbroken $_.Path): " })$($_.Why)" }) -join '; '
}
function Test-AllWell { -not $X.error -and -not @($X.wrong | Where-Object { $_ }).Count }
function Set-Arrived($Folder) {   # it has the version now. An edited copy is known by the author's text, not by that of another edited one
    $kept = Join-Path $X.Folder 'SKILL.md'; if (Test-Path -LiteralPath "$Folder\.git") { return }
    try {
        if (-not (Test-File $kept) -or
            @($X.file | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in @(Get-Hashes "$Folder\SKILL.md") })) {
            [IO.File]::Copy("$Folder\SKILL.md", $kept, $true)
        }
    } catch { }
}
function Update-Copies {   # brings the folders to the version whose time has come. $false: no answer
    foreach ($d in $X.dir) { if ($d.Was -notin $Giving) { Clear-Note $d.Path } }
    if ($X.dir -and $X.now -and (Test-Due)) {
        if ($X.version) { Add-Had $X.version $X.file; Add-Had '-' $X.file }
        $got = Get-Files $X.now $X.waiting_at $X.there
        if ($null -eq $got) { return $false }
        if ($X.refused) { Save-State; return $true }
        # Written down before the first file is replaced: whatever is cut short now is finished at the next start,
        # even if a newer version has come out by then.
        $from = if ($X.version_at) { $X.version_at } else { $X.Proof }; $X.changed = if ($from) { "$from...$($X.waiting_at)" }
        # From now on whatever came before this version is an earlier one.
        foreach ($d in $X.dir) { if ($d.Was -eq 'ok') { $d.Was = 'new'; $d.With = $X.version } else { $d.With = $d.With -replace '^(\??)\+', '$1' } }
        foreach ($e in $X.had) { $e.Version = $e.Version.TrimStart('+') }
        Set-NowThere; $X.former = $X.version; $X.file = $X.now; $X.now = @()
        $X.version = $X.waiting; $X.version_at = $X.waiting_at; $X.waiting = ''; $X.waiting_at = ''
        Save-State
    } elseif ($X.version -and @(Get-Unfinished)) {
        $unfit = $X.refused; $X.refused = ''; $got = Get-Files $X.file $X.version_at $X.path -New
        if ($null -eq $got) { $X.refused = $unfit; return $false }
        if ($X.refused) { Set-Wrong '' $X.refused; $X.refused = $unfit; Save-State; return $true }
        $X.refused = $unfit; Save-State   # a folder that something else has worked on is known for one only since this check
    } else { Save-State; return $true }
    foreach ($d in $X.dir) {
        Assert-GoAhead
        $done = $d.Was -eq 'ok'; $why = ''
        if ($d.Was -eq 'in') {
            $why = Resume-Switch $d.Path
            if (-not $why -and $d.Plan -and (Test-GivesWay $d.Path $d.With)) { $why = Switch-Skill $d.Path $d.Plan $got; $done = -not $why -and $G.HasCome }
        } elseif ($d.Was -in 'ok', 'out') { }
        elseif ($d.Plan) { $why = Set-Files $d.Path $d.Plan $got; $done = -not $why }
        elseif (-not (Test-Unlooked $d) -and (Test-Path -LiteralPath "$($d.Path)\.git")) { $why = Update-Clone $d.Path; $done = -not $why }
        if ($done -and $d.Was -ne 'ok') { $why = Get-LeftOver $d.Path }   # of those that were up to date Update-Knowledge has asked it
        if ($why) { Set-Wrong $d.Path $why }
        if ($done) {
            $known = $d.With -match '^[0-9a-f]+$' -and @($X.had | Where-Object { $_.Version -eq $d.With })
            if ($known -and -not $X.former -and $d.With -ne $X.version) { $X.former = $d.With }
            $d.Was = 'ok'; $d.With = '-'; Set-Arrived $d.Path
        }
    }
    # Of what the author had before, only what is still to be compared with stays.
    $of = @($X.dir | Where-Object { $_.Was -notin 'ok', 'out' } | ForEach-Object { $_.With.TrimStart('?'), '-', '~-' })
    if (-not (Test-SomeUnlooked)) { $X.had = @($X.had | Where-Object { $_.Version -in $of -or $_.Version -eq $X.former -or $_.Version[0] -eq '+' }) }
    Save-State
    if (@($X.dir | Where-Object { $_.Was -eq 'out' }) -and -not @($X.dir | Where-Object { $_.Was -notin 'ok', 'out' })) { Switch-Out; Save-State }
    $true
}
# At: the folder at the host. Compares the folders with the list and downloads what differs: the bytes by hash
function Get-Files($List, $Commit, $At, [switch]$New) {
    $got = Get-Ready $List $Commit $At -New:$New
    # Not what the list says: perhaps the repository has another name now, and a stranger has taken the old one. What is wrong with the
    # download is still to be told after that question.
    if ($null -eq $got) { $then = $G.Limit, $G.Cannot; if (Test-Renamed) { $X.head = ''; Save-State }; $G.Limit, $G.Cannot = $then }
    $got
}
# a Git LFS pointer that the folder's version had already does not come: the real file lies there, or the person has deleted it. $false: it
# is new in one of them
function Test-NoPointer($Hash) {
    foreach ($d in $X.dir) {
        if (-not $d.Plan -or -not $d.Plan.Had -or -not $d.Plan.Had[$Hash]) { continue }
        $d.Plan.Put = @($d.Plan.Put | Where-Object { $_.Hash -ne $Hash })
        $told = "$(Get-Shown (Get-Short $d.Plan.Had[$Hash]).Replace([char]31, ' ')) is left as it is: its author keeps it by Git LFS, and what this program can get is only a pointer to it."
        if ($told -notin $G.Odd) { $G.Odd += $told }
    }
    -not @($X.dir | Where-Object { $_.Plan -and @($_.Plan.Put | Where-Object { $_.Hash -eq $Hash }) })
}
function Get-Ready($List, $Commit, $At, [switch]$New) {   # the same without writing anything down. What was downloaded stays in $X.Got
    $seen = @{}; $X.had = @($X.had | Where-Object { $k = "$($_.Version) $($_.Hash) $($_.File)"; -not $seen[$k]; $seen[$k] = 1 })
    $need = @{}; if (-not $X.Got) { $X.Got = @{} }
    foreach ($d in $X.dir) {
        $d.Plan = $null
        if ($d.Was -eq 'out' -or ($New -and $d.Was -eq 'ok')) { continue }
        if ($d.Was -eq 'in') { if (-not (Test-GivesWay $d.Path $d.With)) { continue }; $d.Plan = Get-Plan "$($X.Folder)\nothing" $List '-' }
        else {
            $base = switch ($d.Was) { 'ok' { $X.version } 'add' { if (Test-HalfUpdated $d) { $d.With } else { '0' } } 'yes' { '-' } default { $d.With } }
            if ((Test-Unlooked $d) -or (Test-Path -LiteralPath "$($d.Path)\.git")) { continue }
            $d.Plan = Get-Plan $d.Path $List $base $d.Was
        }
        foreach ($p in $d.Plan.Put) { if (-not $X.Got.ContainsKey($p.Hash)) { $need[$p.Hash] = $p.File } }
    }
    $hashes = @($need.Keys)
    # as they lie there: one that is too large is known by its size before it comes
    $answers = @(Send-Many @($hashes | ForEach-Object { Get-Raw $Commit $(if ($At) { "$At/$($need[$_])" } else { $need[$_] }) }) -Plain)
    for ($i = 0; $i -lt $hashes.Count; $i++) {
        if ($answers[$i].Code -eq 413) { $X.refused = "it has a file of more than 100 MB, $(Get-Shown $need[$hashes[$i]])"; return $X.Got }
        if ($answers[$i].Code -ne 200) { return $null }
        $b = $answers[$i].Bytes
        if ((Get-Blob $b) -ne $hashes[$i]) {
            $G.Cannot = "a file that came from $(Get-Site $X.host) is not what its checksum says, $(Get-Shown $need[$hashes[$i]])"; return $null
        }
        if ($Latin.GetString($b, 0, [Math]::Min(42, $b.Length)) -like 'version https://git-lfs*') {
            if (Test-NoPointer $hashes[$i]) { continue }
            $X.refused = "it has a Git LFS pointer in place of a file, $(Get-Shown $need[$hashes[$i]])"; return $X.Got
        }
        $X.Got[$hashes[$i]] = $b
    }
    $X.Got
}
# ---- What a folder had before: its base. By it an edit of the person's is told from a change of the author's ----
function Test-Spoilt($File, $Hash) {   # is it empty, or nothing but zero bytes, as a sudden power-off leaves it, and the author's is not?
    if ($Hash -eq 'e69de29bb2d1d6434b8b29ae775ad8c2e48c5391') { return $false }
    try { $f = [IO.File]::Open($File, 'Open', 'Read', 'ReadWrite, Delete') } catch { return $false }
    try {
        $b = New-Object byte[] 65536; while (($n = $f.Read($b, 0, $b.Length)) -gt 0) { if ($Latin.GetString($b, 0, $n).Trim([char]0)) { return $false } }; $true
    } catch { $false }
    finally { $f.Dispose() }
}
# What lies there is held against the versions that are known here; no host is asked. Returns Fit, the one of them that has most files in common with
# the folder. Only those count that the installed one has too: one that the author has dropped says nothing of the others. But while a version waits, what
# a later one alone has does, if it has been read. Of equals the installed one, unless another is there exactly.
# Large, what was not read; and Rows, for each thing Hash, File and Kind:
#   bad       a file of the installed version is missing or empty, or nothing but zeros. The others are not as in it:
#   old       as the author once had it there
#   later     as in a version that came after the installed one. The names of all those have a + here, that of the one that waits too
#   edit      the author never had it, as the host has said
#   strange   nobody has asked about it yet
# Quick: into large files it is not looked. As: this version stands for the installed one, for the folder is believed to have it.
function Get-WhatLies($Folder, [switch]$Quick, $As = $X.version) {
    $text = [ordered]@{ "$As" = @{} }; $old = @{}; $later = @{}; $asked = @{}; $is = [ordered]@{}; $same = @{}; $counts = @{}; $its = [ordered]@{}
    foreach ($e in @(foreach ($k in 'file', 'now') {
        $of = if ($k -eq 'file') { "$($X.version)" } else { "+$($X.waiting)" }; foreach ($f in $X[$k]) { @{ Version = $of; Hash = $f.Hash; File = $f.File } }
    }) + $X.had) {
        if (-not $e -or $e.Version[0] -eq '~') { continue }
        if ($e.Version[0] -eq '+') { $later["$($e.Hash) $($e.File)"] = 1 } else { $old["$($e.Hash) $($e.File)"] = 1 }
        if ($e.Version -eq '-') { continue }
        if (-not $text.Contains($e.Version)) { $text[$e.Version] = @{} }; $text[$e.Version][$e.File] = $e.Hash
        if ($e.Version -eq $As) { $its[$e.File] = 1 }
    }
    foreach ($e in $X.edit) { $asked["$($e.Hash) $($e.File)"] = if ($e.Version[0] -eq '+') { 'later' } else { 'edit' } }
    foreach ($file in @($text.Values | ForEach-Object { $_.Keys } | Sort-Object -Unique)) {
        $p = Join-File $Folder $file; if (-not (Test-File $p)) { continue }
        if ($Quick -and (New-Object IO.FileInfo $p).Length -gt 1000000) { $is[$file] = 'large'; continue }
        try { $hashes = @(Get-Hashes $p) } catch { $is[$file] = 'unread'; continue }
        $known = @($hashes | Where-Object { $old["$_ $file"] -or $later["$_ $file"] })   # with other line ends it is the same
        $is[$file] = if ($known) { $known[0] } elseif (Test-Spoilt $p) { 'bad' } else { $hashes[0] }
    }
    foreach ($v in $text.Keys) {
        $same[$v] = 0; $counts[$v] = 0
        foreach ($file in $text[$v].Keys) {
            if (-not $is[$file] -or $is[$file] -notin $text[$v][$file], 'large') { continue }
            $same[$v]++; if ($its[$file] -or ($X.waiting -and "$v"[0] -eq '+' -and $is[$file] -eq $text[$v][$file])) { $counts[$v]++ }
        }
    }
    $fit = "$As"
    foreach ($v in $text.Keys) {
        if ($counts[$v] -gt $counts[$fit] -or
            ($counts[$v] -eq $counts[$fit] -and $same[$v] -eq $text[$v].Count -and $same[$fit] -lt $text[$fit].Count)) { $fit = $v }
    }
    $rows = @(foreach ($file in @($its.Keys) + @($is.Keys | Where-Object { -not $its[$_] })) {
        $hash = $is[$file]
        $kind = if (-not $hash -or $hash -eq 'bad') { 'bad' } elseif ($hash -in $text[0][$file], 'large') { continue } elseif ($hash -eq 'unread') { 'edit' }
            elseif ($old["$hash $file"]) { 'old' } elseif ($later["$hash $file"]) { 'later' }
            elseif ($asked["$hash $file"]) { $asked["$hash $file"] } else { 'strange' }
        if ($its[$file] -or $kind -in 'old', 'later') { @{ Kind = $kind; Hash = $hash; File = $file } }
    })
    @{ Fit = $fit; Rows = $rows; Large = @($is.Keys | Where-Object { $is[$_] -eq 'large' }) }
}
function Get-Lying($Lies, $Kinds) { @($Lies.Rows | Where-Object { $_.Kind -in $Kinds }) }
# A folder that has the version: is it not as it was left? Something else works on the same folders: git, a backup, an installer, a second computer.
# Returns the version that lies there now. Only a text that is not known here is asked about, once for each version that is installed; without an
# answer Unasked is set, and nothing that is of another version is touched: both may be of the same one, and the folder is not to have a bit of each.
# Nothing: nothing is to be done
function Find-Strayed($Folder, [switch]$Careful) {
    $c = @{
        Folder = $Folder; Texts = @(); Careful = $Careful; Its = @{}; Names = @()
        Best = -1; Fits = @(); Lists = 0; Asked = @{}; Spans = @(@{ From = $X.version_at; Folder = $X.path }); AllRead = $true
    }
    if ($X.moved_from) { $from, $in = $X.moved_from -split ' ', 2; $c.Spans += @{ From = $from; Folder = $in; Moved = $true } }
    $silent = $false
    do {   # with one text a whole version may have become known, and with it the others
        $lies = Get-WhatLies $Folder -Quick:(-not $X.Adding); $whose = ''
        foreach ($file in $lies.Large) { $X.EditsHere["large $file"] = 1 }   # not read: whatever is known of it stays
        foreach ($one in Get-Lying $lies 'strange' | Where-Object { -not $c.Asked["$($_.Hash) $($_.File)"] }) {
            Show-Busy "$($X.Skill): comparing your copy with what is published"
            $c.Asked["$($one.Hash) $($one.File)"] = 1; $before = $X.had; $whose = Find-Whose $c $one
            if ($whose -eq 'silent') { $silent = $true; $X.had = $before; break }   # half an answer is none: it would not be asked again
            if ($whose -eq 'known') { break }
            Add-NeverHad $(if ($whose -eq 'never') { $X.version } else { "+$($X.waiting)" }) $one
        }
    } while ($whose -eq 'known')
    foreach ($e in Get-Lying $lies 'edit', 'later') { $X.EditsHere["$($e.Hash) $($e.File)"] = 1 }
    # As long as something of a later version lies there, that version has to be known, or nobody could tell what it is.
    if (Get-Lying $lies 'later') { foreach ($e in $X.had) { if ($e.Version[0] -eq '+') { $X.InUse[$e.Version] = 1 } } }
    $later = $lies.Fit[0] -eq '+'; if ($later) { $X.InUse[$lies.Fit] = 1 }
    $ofAnother = [bool](Get-Lying $lies $(if ($Careful) { 'old' } else { 'old', 'later' }))
    if ($silent) {
        $X.Unasked = $true
        # A version that is due is installed all the same: without its base an edit that was made on that very version would be moved away.
        if ($ofAnother -and -not (Test-Due) -and -not ($later -and $Careful)) { return }
    }
    if ($lies.Fit -eq $X.version -and -not $ofAnother -and -not (Get-Lying $lies 'bad')) { return }
    $lies.Fit
}
function Add-NeverHad($At, $E) {   # a line of edit
    $X.edit += @{ Version = $At; Hash = $E.Hash; File = $E.File }; $X.EditsHere["$($E.Hash) $($E.File)"] = 1
}
# Is this text an earlier version's? 'known': then it is known from now on, with all that this version had. 'never': the author never had it,
# 'silent': no answer, 'waits': nobody can tell while that version waits
function Find-Whose($C, $E) {
    if ($E.File -ceq 'SKILL.md') { $tree = Get-GhTree $C.Folder; if ($tree) { return (Find-FromGh $C.Folder $tree $C.Careful).Whose } }
    try { $C.Its[$E.File] = @(Get-Hashes (Join-File $C.Folder $E.File)) } catch { return 'silent' }
    $ever = Test-AuthorEver $C $E.File
    if ($null -eq $ever) { return 'silent' } elseif (-not $ever) { return 'never' }
    if ($C.Lists -lt 5) {
        $C.Lists++; $then = Get-List $C.From $C.In; if ($null -eq $then -and -not $G.Cut) { return 'silent' }
        if ($then) { [void](Add-Base $then) }
    }
    'known'
}
function Test-Unlooked($Record) { "$($Record.With)".StartsWith('?') }   # has nobody looked yet which version the folder of this record has?
# is there a folder of which only the state of before tells the version? All that is known is still needed then
function Test-SomeUnlooked { [bool]@($X.dir | Where-Object { $_.With -match '^\?.' }) }
# which version does each folder have, of those that are not known yet, and of those that were left with the installed one? $false: one of the first gives
# no answer, it is left as it is today; sets Unasked
function Find-Bases {
    $careful = [bool]($X.waiting -and -not (Test-Due)); $all = $true; if ($X.gone) { return $true }
    $X.edit = @($X.edit | Where-Object { $_.Version -eq $X.version -or ($careful -and $_.Version -eq "+$($X.waiting)") }); $X.InUse = @{}; $X.EditsHere = @{}
    foreach ($d in $X.dir) {
        $clone = Test-Path -LiteralPath "$($d.Path)\.git"; $there = ''
        if ($X.version -and $d.Was -in $Holds -and ($d.Was -eq 'ok' -or $d.With -eq $X.version)) {
            if (-not $clone) { $there = Find-Strayed $d.Path -Careful:$careful }
            elseif ($d.Was -eq 'ok' -and (Test-Git) -and (Test-HasVersion $d.Path) -eq $false) { $d.Was = 'new'; $d.With = '-' }
        } elseif (Test-Unlooked $d) {
            if ($clone) { $d.With = '-' }
            elseif (-not $careful -or $X.version) {   # else there is nothing yet that could be put there
                $there = Find-Base $d.Path -Careful:$careful; if ($null -eq $there) { $all = $false }
                # SKILL.md was edited: if the state was lost, all the files have to tell whether it is still the one of then
                elseif ($there -eq '-' -and $d.With -ne '?') { $there = (Get-WhatLies $d.Path -As $d.With.Substring(1)).Fit; $X.InUse[$there] = 1 }
            }
        }
        # it is ahead, and left alone until the wait is over
        if ($there -and $careful -and $there[0] -eq '+' -and $d.Was -in 'ok', 'new') { $d.Was = 'ok'; $d.With = '-' }
        elseif ($there) { if ($d.Was -eq 'ok') { $d.Was = 'new' }; $d.With = $there }
        if ($d.With -eq $X.version) { Add-Had $X.version $X.file } elseif ($d.With -eq "+$($X.waiting)") { Add-Had $d.With $X.now }
    }
    # What no folder has any more need not be known: a later version that does not wait any more, and the edits that have gone.
    foreach ($d in $X.dir) { $X.InUse[$d.With] = 1 }
    if (-not (Test-SomeUnlooked)) { $X.had = @($X.had | Where-Object { $_.Version[0] -ne '+' -or $X.InUse[$_.Version] }) }
    $X.edit = @($X.edit | Where-Object { $X.EditsHere["$($_.Hash) $($_.File)"] -or $X.EditsHere["large $($_.File)"] })
    if (-not $all) { $X.Unasked = $true }
    $all
}
# Which version did somebody else put there? By SKILL.md alone nobody can tell: authors change scripts without touching it. So of the versions with
# this text the one is taken that has most files in common with the folder, the latest of equals. A file that does not fit is asked about by itself:
# whatever the author ever had there is an old version (into $X.had), the rest is the person's. Returns the base; $null: no answer,
# $false: it has the text of the version that waits, so it stays until then.
function Find-Base($Folder, [switch]$Careful) {
    Show-Busy "$($X.Skill): finding out which version you have"
    $askedAt = if ($Careful -or -not $X.waiting) { $X.version } else { $X.waiting }   # up to which version is the host asked?
    $tree = Get-GhTree $Folder
    if ($tree) {
        $gh = Find-FromGh $Folder $tree $Careful; if ($gh.Whose -eq 'silent') { return $null } elseif ($gh.Whose -eq 'waits') { return $false }
        if ($gh.Base -and $gh.Whose -eq 'never') { Add-NeverHad $askedAt @{ Hash = Get-FileBlob "$Folder\SKILL.md"; File = 'SKILL.md' } }
        if ($gh.Base) { return $gh.Base }
    }
    try { $texts = @(Get-Hashes "$Folder\SKILL.md") } catch { return '-' }
    if (Test-Spoilt "$Folder\SKILL.md") { return '-' }
    $c = New-Comparison $Folder $texts $Careful
    foreach ($k in 'file', 'now') {
        if (-not @($X[$k] | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $texts })) { continue }
        if ($k -eq 'now' -and $Careful -and $c.Best -lt 0) { return $false }
        Join-Fit $c $X[$k]
        if ($k -eq 'file') { if ($X.version_at) { $c.Spans += @{ From = $X.version_at; Folder = $X.path } } }
        elseif (-not $Careful -and $X.waiting_at) { $c.Spans += @{ From = $X.waiting_at; Folder = $X.there } }
    }
    if ($c.Best -lt 0) {
        $hit = Find-Proof $texts; if ($null -eq $hit) { return $null }
        if (-not $hit) { return '-' }   # an edited one
        if (-not (Add-Spans $c)) { return $null }
        $s = $c.Spans[0]
        if (-not (Join-FitOf $c $s.From $s.Folder)) { return $null }
        if ($c.Best -lt 0 -and -not (Join-FitOf $c $hit.Commit $s.Folder)) { return $null }   # the commit after it has removed the skill, or moved it
        if ($c.Best -lt 0) { return '-' }
    }
    Add-Names $c $X.file; Add-Names $c $X.now
    if (Test-Unnamed $c) {   # the author may have taken a file away and left SKILL.md as it was: what was there when this text came?
        if ($null -eq (Find-Proof $texts)) { return $null }
        $first = @($G.Past[(Get-PastKey)].All | Where-Object { $_.Hash -in $texts })[0]
        if ($first) {
            $withText = Get-Version $c.Fits; $c.Lists++; $then = Get-List $first.Commit $first.Folder; if ($null -eq $then) { return $null }
            # one that came and went between the two
            if ($then.Count) { Join-Fit $c $then; Add-Had '-' $then; if ((Get-Version $then) -ne $withText -and (Test-Unnamed $c)) { $G.NotSure += $Folder } }
        }
    }
    while ($file = Get-OddOne $c) {
        $c.Asked[$file] = 1
        $ever = Test-AuthorEver $c $file; if ($null -eq $ever) { return $null }
        if (-not $ever) { Add-NeverHad $askedAt @{ Hash = $c.Its[$file][0]; File = $file } }
        if ($ever -and $c.Lists -lt 5 -and -not (Join-FitOf $c $c.From $c.In)) { return $null }
    }
    if ($Careful -and (Get-Version $c.Fits) -eq $X.waiting) { return $false }   # its SKILL.md is that of the installed version too
    Add-Base $c.Fits
}
function New-Comparison($Folder, $Texts, $Careful) {   # of a folder with what the author has had: nothing is known yet
    @{
        Folder = $Folder; Texts = $Texts; Careful = $Careful; Its = @{}; Names = @()
        Best = -1; Fits = @(); Lists = 0; Asked = @{}; Spans = @(); AllRead = $false
    }
}
function Add-Base($List) { $v = Get-Version $List; Add-Had $v $List; $v }
function Test-Unnamed($C) {   # is there a file that no list read so far names?
    $skip = "$($C.Folder)\.git", "$($C.Folder)\.$Name"; $stack = @($C.Folder)
    while ($stack) {
        $at, $stack = $stack; $stack = @($stack | Where-Object { $_ })
        # what may not be read does not count
        try { $files = [IO.Directory]::GetFiles($at); $folders = [IO.Directory]::GetDirectories($at) } catch { continue }
        foreach ($f in $files) { if ($f -notin $skip -and -not $C.Its.ContainsKey($f.Substring($C.Folder.Length + 1).Replace('\', '/'))) { return $true } }
        foreach ($d in $folders) { if ($d -notin $skip -and -not (Test-LinkAt $d)) { $stack += $d } }
    }
    $false
}
# gh writes lines of its own into the file, so its hash is in no history, but these lines tell where it is from. The hash of its folder, ''
# if they do not have it; $null: it is not from this source
function Get-GhTree($Folder) {
    if ("$(Get-Record $Folder 'github-repo')" -replace '^[^:]*://' -ne "$($X.host)/$($X.repo)" -or
        ("$(Get-Record $Folder 'github-path')" -split '/')[-1] -ne ($X.path -split '/')[-1]) { return $null }
    $tree = "$(Get-Record $Folder 'github-tree-sha')"; if ($tree -match '^[0-9a-f]+$') { $tree } else { '' }
}
# Which version has gh put there, and is SKILL.md the author's but for what gh has made of its head? Then that text counts as the author's from now on.
# Base: the version; empty if the host does not know it. Whose: 'known'; 'never': it is not, 'silent': no answer, 'waits': this version still has to
# wait, and is not read
function Find-FromGh($Folder, $Tree, $Careful) {
    $then = Get-List $Tree ''; if ($null -eq $then) { return @{ Whose = 'silent' } } elseif (-not $then.Count) { return @{ Whose = 'never' } }
    $has = Get-Version $then; if ($Careful -and $has -eq $X.waiting) { return @{ Whose = 'waits' } }
    $hash = "$(@($then | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { $_.Hash })[0])"; $author = [byte[]]@()
    if (Test-Same (Join-Path $X.Folder 'SKILL.md') $hash) { $author = [IO.File]::ReadAllBytes((Join-Path $X.Folder 'SKILL.md')) }
    else {
        $hit = Find-Proof @($hash); if ($null -eq $hit) { return @{ Whose = 'silent' } }
        if ($hit) {
            if ($Careful -and $hit.Young) { return @{ Whose = 'waits' } }
            $r = Send-One (Get-Raw $hit.Commit $(if ($hit.Folder) { "$($hit.Folder)/SKILL.md" } else { 'SKILL.md' }))
            if (-not $r) { return @{ Whose = 'silent' } }
            $author = $r.Bytes
        }
    }
    [void](Add-Base $then); try { $its = [IO.File]::ReadAllBytes("$Folder\SKILL.md") } catch { return @{ Whose = 'never'; Base = $has } }
    if ((Get-PlainHead $its) -cne (Get-PlainHead $author -Author)) { return @{ Whose = 'never'; Base = $has } }
    Add-Had '-' @(Get-Hashes "$Folder\SKILL.md" | ForEach-Object { @{ Hash = $_; File = 'SKILL.md' } }); @{ Whose = 'known'; Base = $has }
}
# the same text with its head as gh leaves it, in a form of our own, for gh writes the head anew: sorted, with other quotes, a list on
# lines of its own, without the blank line after it. An entry a line, "key.key: value", and without what gh has added. What is written in a way not known here
# comes out as it stands, so that it differs. gh leaves the author's comments out: one in its own text is the person's
function Get-PlainHead([byte[]]$Bytes, [switch]$Author) {
    $lines = @($Latin.GetString($Bytes) -replace "`r" -split "`n"); $deep = New-Object Collections.ArrayList; $items = @{}; $end = 1; $block = ''
    $entry = { param($Key, $S)
        $S = $S.Trim(' ')
        if ($S -cmatch '^"([^"\\]*)"$') { $S = $Matches[1] }
        elseif ($S.Length -gt 1 -and $S[0] -eq "'" -and $S[$S.Length - 1] -eq "'") { $S = $S.Substring(1, $S.Length - 2).Replace("''", "'") }
        if ($Key -cnotmatch '^metadata\.github-[a-z-]*: $') { "$Key$S" }
    }
    while ($end -lt $lines.Count -and -not $lines[$end].StartsWith('---')) { $end++ }
    $head = [string[]]@(foreach ($line in @($lines[1..$end] | Select-Object -First ($end - 1))) {
        if ($line -match '^\s*$') { continue }
        $t = $line.TrimStart(' '); $at = $line.Length - $t.Length
        if ($block -and $at -gt $blockAt) {   # a text of several lines
            if (-not $row) { $margin = $at }; $row++; "$block$($row): $($line.Substring([Math]::Min($at, $margin)))"; continue
        }
        $block = ''; if ($Author -and $t[0] -eq '#') { continue }
        if ($t.StartsWith('- ')) {
            while ($deep.Count -and $deep[$deep.Count - 1].At -gt $at) { $deep.RemoveAt($deep.Count - 1) }
            $k = if ($deep.Count) { $deep[$deep.Count - 1].Key }; $items["$k"]++; & $entry "$k[$($items["$k"])]: " $t.Substring(2); continue
        }
        while ($deep.Count -and $deep[$deep.Count - 1].At -ge $at) { $deep.RemoveAt($deep.Count - 1) }
        if ($t -cnotmatch '^([A-Za-z0-9_-]+):(?: (.*)|)$') { $other++; "?$k$($other): $line"; continue }
        $k = "$(if ($deep.Count) { "$($deep[$deep.Count - 1].Key)." })$($Matches[1])"; $t = "$($Matches[2])"; $other = 0
        if ($t -match '^[|>][-+0-9]* *$') { $block = $k; $blockAt = $at; $row = 0 }
        if (-not $t) { [void]$deep.Add(@{ At = $at; Key = $k }) }
        elseif ($t -cmatch '^\[([^\]["'']*)\] *$') { $n = 0; foreach ($i in $Matches[1] -split ',') { $n++; & $entry "$k[$n]: " $i } }
        else { & $entry "$($k): " $t }
    })
    [Array]::Sort($head, [StringComparer]::Ordinal)
    ($head -join "`n") + "`n---`n" + ((@($lines | Select-Object -Skip ($end + 1)) -join "`n") -replace '\A(?:[ \t]*\n)+' -replace '\n\z')
}
function Add-Names($C, $List) {   # what the folder has under these names
    foreach ($e in $List) {
        if ($C.Its.ContainsKey($e.File)) { continue }
        $p = Join-File $C.Folder $e.File; $C.Its[$e.File] = @(if (Test-File $p) { try { Get-Hashes $p } catch { '-' } })
        if ($C.Its[$e.File]) { $C.Names += $e.File }
    }
}
function Join-Fit($C, $List) {   # has the folder more in common with it than with those before? Then it is the one that fits
    Add-Names $C $List
    $n = @($List | Where-Object { $_.Hash -in $C.Its[$_.File] }).Count
    if ($n -gt $C.Best) { $C.Best = $n; $C.Fits = $List }
}
# $false: no answer
function Join-FitOf($C, $Commit, $Folder) {
    $C.Lists++; $then = Get-List $Commit $Folder; if ($null -eq $then) { return $false }; if ($then.Count) { Join-Fit $C $then }; $true
}
function Get-Known($C) { $known = @{}; foreach ($e in @($C.Fits) + $X.file + $X.now + $X.had) { $known["$($e.Hash) $($e.File)"] = 1 }; $known }
function Get-OddOne($C) {   # the first file that no version known so far had like that, and that nobody has asked about
    $known = Get-Known $C
    foreach ($f in $C.Names) {
        if (-not $C.Asked[$f] -and $f -cne 'SKILL.md' -and -not @($C.Its[$f] | Where-Object { $known["$_ $f"] }) -and
            -not (Test-Spoilt (Join-File $C.Folder $f))) { return $f }
    }
}
function Add-Spans($C) {   # the times at which SKILL.md had this text: for each folder that it was in then the last commit of such a time. $false: no answer
    $since = Get-Before; if ($null -eq $since) { return $false }
    if (-not $since) { $since = $X.version_at }; if (-not $C.Careful -or -not $since) { $since = 'HEAD' }
    $newer = $null; $was = @{}
    foreach ($v in $G.Past[(Get-PastKey)].All) {
        if ($v.Hash -in $C.Texts -and -not $was["/$($v.Folder)"]) {
            $was["/$($v.Folder)"] = 1   # what still waits is not downloaded: the files are followed from before it
            if (-not @($C.Spans | Where-Object { $_.Folder -ceq $v.Folder })) {
                $C.Spans += @{ From = $(if ($newer -and -not ($C.Careful -and $newer.Young)) { "$($newer.Commit)%5E" } else { $since }); Folder = $v.Folder }
            }
        }
        $newer = $v
    }
    $true
}
# did the author ever have it as it is in the folder? Then it is an old version, and From and In say where the last
# one with it is. $null: no answer
function Test-AuthorEver($C, $File) {
    $n = 0
    while ($true) {
        for (; $n -lt $C.Spans.Count; $n++) {
            $s = $C.Spans[$n]; $start = $s.From; $newer = $null
            while ($start) {
                $changes = Get-History $start $(if ($s.Folder) { "$($s.Folder)/$File" } else { $File })
                $rest = $G.Rest
                if ($null -eq $changes) { if ($s.Moved -and $G.Code -eq 404) { break }; return $null }   # the host has dropped that commit
                $rows = Get-Versions $changes $s.Folder $File (Join-File $C.Folder $File); if ($null -eq $rows) { return $null }
                foreach ($v in $rows) {
                    if ($v.Hash -in $C.Its[$File]) {
                        Add-Had '-' @($C.Its[$File] | ForEach-Object { @{ Hash = $_; File = $File } })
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
        if ($null -eq (Find-Proof $C.Texts)) { return $null }
        while ($true) { $more = Read-Further $G.Past[(Get-PastKey)] $C.Texts; if ($null -eq $more) { return $null } elseif (-not $more) { break } }
        if (-not (Add-Spans $C)) { return $null }
        if ($C.Spans.Count -le $n) { return $false }
    }
}

# what is to be done there; SKILL.md comes last, when what it tells of is in place. An edit of the person's stays until the
# author changes the file, and so does a file of their own under a name that the author brings only now. Base: the version that
# it has, Was: the word of its record
function Get-Plan($Folder, $List, $Base, $Was) {
    $known = Get-AuthorsFiles $List; $names = @{}; $had = @{}; $put = @(); $last = @(); $kept = @{}; $sure = $Base.TrimStart('~') -ne '-'
    if ($sure) { foreach ($e in $X.had) { if ($e.Version -eq $Base) { $had[$e.File] = $e.Hash } } }
    foreach ($e in $List) {
        $names[$e.File] = 1; $p = Join-File $Folder $e.File
        if (Test-File $p) {
            if ((Get-FileBlob $p) -eq $e.Hash) { continue }
            if ($Was -ne 'all' -and ($had[$e.File] -eq $e.Hash -or ($sure -and -not $had[$e.File])) -and
                -not (Test-Authors $Folder $e.File $known)) { continue }
        }
        if ($had[$e.File] -eq $e.Hash) { $kept[$e.Hash] = $p }
        if ($e.File -ceq 'SKILL.md') { $last += $e } else { $put += $e }
    }
    $drop = @(foreach ($k in $known.Keys) {
        $hash, $file = $k -split ' ', 2; $p = Join-File $Folder $file
        if (-not $names[$file] -and (Test-File $p) -and -not (Test-LinkAt $p) -and
            -not (Test-Behind $Folder $file) -and (Test-Same $p $hash)) { $names[$file] = 1; @{ Hash = $hash; File = $file } }
    })
    # With the skill of another source its edited files go too.
    $away = @(if ($Base[0] -eq '~') { foreach ($e in $X.had) {
        if ($e.Version -eq $Base -and -not $names[$e.File] -and -not (Test-OddName $e.File) -and
            (Test-There (Join-File $Folder $e.File)) -and -not (Test-Authors $Folder $e.File $known)) { $names[$e.File] = 1; $e.File }
    } })
    @{ Put = $put + $last; Drop = $drop; Away = $away; Had = $kept }
}
function Get-AuthorsFiles($List) {   # whatever the author is known to have had: "hash file"
    $known = @{}; foreach ($e in @($X.had) + $X.file + $List) { if ($e -and -not (Test-OddName $e.File)) { $known["$($e.Hash) $($e.File)"] = 1 } }; $known
}
# may it be deleted there? Only what is exactly as the author once had it, or empty, or nothing but zeros; a folder,
# if there is nothing else in it
function Test-Authors($Folder, $File, $Known) {
    $p = Join-File $Folder $File; if (Test-LinkAt $p) { return $false }
    if (Test-Folder $p) { try { $in = [IO.Directory]::GetFileSystemEntries($p) } catch { return $false }   # what cannot be read is not the author's
        foreach ($i in $in) { if (-not (Test-Authors $Folder "$File/$([IO.Path]::GetFileName($i))" $Known)) { return $false } }; return $true }
    (Test-Spoilt $p) -or [bool]@(try { Get-Hashes $p | Where-Object { $Known["$_ $File"] } } catch { })
}
function Test-Same($File, $Hash) { try { @(Get-Hashes $File) -contains $Hash } catch { $false } }
function Test-Behind($Folder, $File) {   # is there a link on the way to the file?
    $p = $File -replace '/', '\'
    while ($p = [IO.Path]::GetDirectoryName($p)) { if (Test-LinkAt "$Folder\$p") { return $true } }
    $false
}
# ---- Files are put into a folder. What is to be done there stands in a list in our own folder of the skill, "plan.NUMBER": first the folder, then a line for
# each file, "what hash file", then "end". The new files wait in a working folder of the same number in the skill's folder, each under the number of its line.
# What lies in the skill's folder is only material: somebody else may have put it there. So nothing is done by what stands there, a file counts only if its
# hash is the one in the list, and the working folder of another computer, which may have this folder of skills too, is left to that one ----
# First the list begins, so that what is there is known to be ours, then come the new files, then the rest of the list; from there on Complete-Broken does
# it, now or at the next start. Returns why not
function Set-Files($Folder, $Plan, $Got) {
    if (-not $Plan.Put -and -not $Plan.Drop -and -not $Plan.Away) { return '' }
    $nr = [IO.Path]::GetRandomFileName().Substring(0, 6); $list = "$($X.Folder)\plan.$nr"; $stage = "$Folder\.$Name\$nr"
    try {
        Remove-Plans $Folder; Clear-Stages $Folder
        Write-Bytes $list $Utf8.GetBytes("$Folder`n"); [void][IO.Directory]::CreateDirectory($stage)
        $n = 0
        $lines = @(foreach ($f in $Plan.Away) { $n++; "away - $f" }) +
            @(foreach ($e in $Plan.Drop) { $n++; "drop $($e.Hash) $($e.File)" }) +
            @(foreach ($e in $Plan.Put) { $n++; Write-Bytes "$stage\$n" $Got[$e.Hash]; "put $($e.Hash) $($e.File)" })
        Write-Bytes $list $Utf8.GetBytes(((@($Folder) + $lines + 'end') -join "`n") + "`n")
    } catch { $why = " cannot write there: $(Get-Said $_)"; try { Remove-Plan $Folder $nr; Remove-Empty $Folder } catch { }; return $why }
    Invoke-Plan $Folder (Get-Planned $Folder)
}
# our list for it, if there is one: Number, File, Lines, what stands between the first and the last, and Begun: is it whole? Else nothing had begun
function Get-Planned($Folder) {
    foreach ($f in @(if (Test-Folder $X.Folder) { [IO.Directory]::GetFiles($X.Folder, 'plan.*') })) {
        $lines = @(Read-Lines $f); if ($lines[0] -ne $Folder) { continue }
        return @{
            Number = [IO.Path]::GetExtension($f).TrimStart('.'); File = $f; Begun = $lines.Count -gt 1 -and $lines[-1] -ceq 'end'
            Lines = @($lines | Select-Object -Skip 1 | Select-Object -SkipLast 1)
        }
    }
}
# what is to be done there, or without Folder anywhere, is not to be done any more
function Remove-Plans($Folder) {
    foreach ($f in @(if (Test-Folder $X.Folder) { [IO.Directory]::GetFiles($X.Folder, 'plan.*') })) {
        $its = "$(@(Read-Lines $f)[0])"; if ($its -and (-not $Folder -or $its -eq $Folder)) { Remove-Plan $its ([IO.Path]::GetExtension($f).TrimStart('.')) }
    }
}
function Remove-Plan($Folder, $Nr) {   # first the list says so, then its working folder goes, then the list
    Write-Bytes "$($X.Folder)\plan.$Nr" $Utf8.GetBytes("$Folder`n")
    Invoke-Patiently { Remove-Folder "$Folder\.$Name\$Nr" }; Remove-Empty "$Folder\.$Name"
    Invoke-Patiently { [IO.File]::Delete("$($X.Folder)\plan.$Nr") }
}
# what lies in our name there and is in none of our lists. What version 0.8.1 and those before it have left lay there without a number: the state says already
# that the folder is to be brought to the version, and the files are downloaded once more. A folder with a number is another computer's, or was ours before
# the state was lost: after a day nobody is at work there
function Clear-Stages($Folder) {
    $all = "$Folder\.$Name"; if (Test-LinkAt $all) { Remove-Link $all }; if (-not (Test-Folder $all)) { return }
    foreach ($d in [IO.Directory]::GetDirectories($all)) {
        if (-not (Test-LinkAt $d) -and [IO.Directory]::GetLastWriteTimeUtc($d) -lt [DateTime]::UtcNow.AddDays(-1)) { Clear-Stage $d }
    }
    Clear-Stage $all
}
function Clear-Stage($Folder) {   # only what a start of ours may have put there
    foreach ($f in [IO.Directory]::GetFiles($Folder)) {
        if ([IO.Path]::GetFileName($f) -match '^(\d+|plan|part|note)$') { Invoke-Patiently { [IO.File]::Delete($f) } }
    }
    Remove-Empty $Folder
}
# does what our list for it says, as far as it is not done; no host is asked. Returns why not
function Complete-Broken($Folder) {
    $G.Incomplete = ''
    try {
        $planned = Get-Planned $Folder
        if ($planned.Begun) { return Invoke-Plan $Folder $planned -Later }
        if ($planned) { Remove-Plan $Folder $planned.Number } elseif (-not (Test-Folder "$Folder\.$Name")) { return '' }
        Clear-Stages $Folder; Remove-Empty $Folder; ''
    } catch { " cannot write there: $(Get-Said $_)" }
}
# What that list says. Later: at a later start than the one that made it, so what is not in the working folder any more is in its place already, or was not
# whole. Then $G.Incomplete is set: some, if the rest was done, none, if nothing was. Else something has taken it away. Returns why not
function Invoke-Plan($Folder, $Planned, [switch]$Later) {
    $stage = "$Folder\.$Name\$($Planned.Number)"
    Suspend-Break
    try {
        $n = 0; $someIn = $false; $G.Incomplete = ''; $taken = ''; $known = Get-AuthorsFiles
        $todo = @(foreach ($line in $Planned.Lines) {
            $n++; $what, $hash, $file = $line -split ' ', 3; $from = "$stage\$n"; if (Test-OddName $file) { continue }; $to = Join-File $Folder $file
            if ($what -in 'drop', 'away') { if (-not (Test-There $to)) { $someIn = $true } }
            # one that is not what the list says is another one, or was not on the disk yet when the power went
            elseif (-not (Test-File $from) -or (Test-LinkAt $from) -or (Get-FileBlob $from) -ne $hash) {
                if (-not $Later) { $taken = $file; continue }
                # What is in its place may have been edited since; nothing, what the author had before, or nothing but zeros, is not the new one.
                $isNot = (Test-There $from) -or -not (Test-There $to) -or (Test-Authors $Folder $file $known)
                if ($isNot -and -not (Test-Same $to $hash)) { $G.Incomplete = 'some' } else { $someIn = $true }
                continue
            }
            @{ What = $what; Hash = $hash; File = $file; From = $from; To = $to }
        })
        # As long as nothing is in its place the folder is as it was, and stays so. Else the rest comes too, and what is lacking once a host answers.
        if ($G.Incomplete -and -not $someIn) { $G.Incomplete = 'none'; Remove-Plan $Folder $Planned.Number; return '' }
        $why = ''; foreach ($t in $todo) { $why = Get-Obstacle $Folder $t.File; if ($why) { break } }
        $goes = @(if (-not $why) { Get-WhatGoes $Folder $todo $known })
        if ($goes) { $why = Move-Out $Folder $goes $stage }
        if ($why) { Remove-Plan $Folder $Planned.Number; return $why }
        if ($G.Incomplete) { $G.Mixed += $Folder } elseif ($Planned.Lines) { $G.Did += $Folder }
        foreach ($t in $todo) {
            $p = $t.To
            if ($t.What -cmatch '^put' -and -not $Later -and -not (Test-File $t.From)) { $taken = $t.File; continue }
            if ($t.What -in 'drop', 'away') {
                if ($t.What -eq 'drop') { if (-not (Test-Same $p $t.Hash)) { continue }; [IO.File]::Delete($p) }   # it may have been edited since
                while (($p = [IO.Path]::GetDirectoryName($p)) -ne $Folder -and (Test-Folder $p) -and
                    -not [IO.Directory]::GetFileSystemEntries($p)) { [IO.Directory]::Delete($p) }
                continue
            }
            # it has been edited while others were on their way: it moves at the next start
            if (Get-Theirs $Folder $t.File $known) { return " cannot replace $(Get-Shown $t.File)" }
            # What still stands in the way is the author's.
            while (($p = [IO.Path]::GetDirectoryName($p)) -ne $Folder) { if (Test-File $p) { [IO.File]::Delete($p) } }
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($t.To))
            Remove-Folder $t.To; Move-Over $t.From $t.To
        }
        if ($taken) { return " something took $(Get-Shown $taken) away while it was being put there, perhaps a program against viruses" }
        Remove-Plan $Folder $Planned.Number; ''
    } catch { " cannot write there: $(Get-Said $_)" } finally { Resume-Break }
}
# what stands in the place of the files that come and is not the author's now; and what the list sends away. What lies in a
# folder that goes itself goes with it and is not named again
function Get-WhatGoes($Folder, $Todo, $Known) {
    $all = @(foreach ($t in $Todo) { if ($t.What -ne 'drop') { Get-Theirs $Folder $t.File $Known } }) | Where-Object { $_ } | Select-Object -Unique
    foreach ($f in $all) { $p = $f; do { $p = $p -replace '/?[^/]*$' } while ($p -and $all -notcontains $p); if (-not $p) { $f } }
}
function Get-InWay($Folder, $File) {   # what is in the place of the file or of a folder on the way to it, if anything
    $f = $File; while (-not (Test-There (Join-File $Folder $f)) -and $f.Contains('/')) { $f = $f.Substring(0, $f.LastIndexOf('/')) }
    $p = Join-File $Folder $f; if ((Test-There $p) -and ($f -eq $File -or -not (Test-Folder $p))) { $f }
}
# what stands there and is not the author's now, if anything
function Get-Theirs($Folder, $File, $Known) { $f = Get-InWay $Folder $File; if ($f -and -not (Test-Authors $Folder $f $Known)) { $f } }
function Get-Obstacle($Folder, $File) {   # why nothing can be put there or taken away
    $shown = Get-Shown $File
    if (Test-Behind $Folder $File) { return "$shown is behind a link; put a folder in the place of the link, and it goes on" }
    $p = Join-File $Folder $File
    if ($p.Length -ge 260 -and (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -ErrorAction SilentlyContinue).LongPathsEnabled -ne 1) {
        return "the path of $shown is too long for this Windows"
    }
    if ((Test-File $p) -and -not (Test-LinkAt $p)) {
        try {
            if ([IO.File]::GetAttributes($p) -band [IO.FileAttributes]::ReadOnly) { [IO.File]::SetAttributes($p, 'Normal') }
            [IO.File]::Open($p, 'Open', 'ReadWrite', 'None').Dispose()
        } catch { return " $(Get-InUse $shown)" }
    }
}

# ---- What stands in the way is moved to the computer's folder for temporary files, and a note in the skill's folder says so ----
# These words are read again, from the notes that lie on people's disks (Get-StillAway). With others the program would no longer know what
# those tell of, and delete them: new words only beside these.
$NoteName = 'WHERE_ARE_MY_OLD_FILES.txt'; $AtNow = 'is now in '; $AllThere = 'all that was there'; $AllIn = 'all that was in '
# The folder of skills may be another computer's too, or another system's of the same name: only that one can tell what is still there. Up to 0.8.1 no note
# said whose it was, so that counts as ours.
$NoteOn = ', on '; $NoteHere = "$([Environment]::MachineName) (Windows)"
function Get-AwayFor($Folder) {   # where the things of this folder go: one folder for each start and skill, in it one for each place
    if (-not $G.Away -or $G.Away.Skill -ne $X.Skill) {   # a start that was killed may have left an empty one
        try {
            foreach ($e in [IO.Directory]::GetDirectories($AwayTo, "$Name-$($X.Skill)-????-??-??-??????")) { if (-not @(Get-Things $e)) { Remove-Folder $e } }
        } catch { }
        $G.Away = @{ Skill = $X.Skill; Path = "$AwayTo\$Name-$($X.Skill)-$(Get-Today)-$([IO.Path]::GetRandomFileName().Substring(0, 6))" }
    }
    $at = if ($Folder.StartsWith("$UserHome\", 'OrdinalIgnoreCase')) { $Folder.Substring($UserHome.Length + 1) } else { $Folder }
    $to = $first = "$($G.Away.Path)\$($at -replace '^\.+' -replace '[:\\]+\.*', '-' -replace '\s', '-')"   # without the dots, so that all of them look alike
    for ($n = 2; Test-There $to; $n++) { $to = "$first-$n" }
    $to
}
function Get-Things($Folder, $In = '') {   # whatever lies in it and is no folder, by its path from there; links are not followed
    foreach ($i in ([IO.DirectoryInfo]"$Folder\$In").GetFileSystemInfos()) {
        if ($i -isnot [IO.DirectoryInfo] -or (Test-Link $i)) { "$In$($i.Name)" } else { Get-Things $Folder "$In$($i.Name)\" }
    }
}
function Send-Away($From, $To) {   # whole, or not at all: then it throws
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($To))
    if (Test-File $From) { [IO.File]::Move($From, $To) }
    else {
        try { Move-Folder $From $To } catch {
            if ([IO.Path]::GetPathRoot($From) -eq [IO.Path]::GetPathRoot($To) -and $_.Exception.GetBaseException().HResult -ne 0x80070011) { throw }
            # To another disk: it is copied, the copy is held against what is there, and only then that is deleted. A folder that goes as a whole
            # only gets another name here, and Resume-Switch deletes it: if that is broken off or cannot be done, the half of it must not pass for
            # what was there.
            $whole = $From -like "*\.$Name.*\old"
            try {
                Copy-Folder $From $To; if (-not (Test-Copied $From $To)) { throw 'the copy is not the same' }
                if ($whole) { Move-Folder $From ($From -replace 'old$', 'gone') }
            } catch { $why = $_; Remove-Folder $To; throw $why }
            if (-not $whole) { Invoke-Patiently { Remove-Folder $From } }
        }
    }
    # the system clears by the last use: what is old already would be gone tomorrow
    try {
        foreach ($f in @(if (Test-Folder $To) { Get-Things $To | ForEach-Object { "$To\$_" } } else { $To })) {
            try { [IO.File]::SetLastAccessTimeUtc($f, [DateTime]::UtcNow) } catch { }
        }
    } catch { }
}
function Move-Folder($From, $To) { Invoke-Patiently { [IO.Directory]::Move($From, $To) } }
function Copy-Folder($From, $To) {
    [void][IO.Directory]::CreateDirectory($To)
    foreach ($i in ([IO.DirectoryInfo]$From).GetFileSystemInfos()) {
        $new = "$To\$($i.Name)"
        if (Test-Link $i) {
            [void](New-Item -ItemType $i.LinkType -Path $new -Target ([Management.Automation.WildcardPattern]::Escape(@($i.Target)[0])) -ErrorAction Stop)
        } elseif ($i -is [IO.DirectoryInfo]) { Copy-Folder $i.FullName $new }
        else { [IO.File]::Copy($i.FullName, $new) }
    }
}
function Test-Copied($From, $To) {
    $all = @(Get-Things $From | Sort-Object); if (($all -join '|') -cne (@(Get-Things $To | Sort-Object) -join '|')) { return $false }
    foreach ($f in $all) {
        if (-not (Test-LinkAt "$From\$f") -and ($(Get-FileBlob "$From\$f") -ne (Get-FileBlob "$To\$f") -or -not (Get-FileBlob "$To\$f"))) { return $false }
    }
    $true
}
function Move-Out($Folder, $Things, $In) {   # all of them. In: as for Move-Away. Returns why not: then all is as it was
    $names = @(foreach ($f in $Things) {
        $p = Join-File $Folder $f; if (-not (Test-Folder $p) -or (Test-LinkAt $p)) { $f; continue }
        try { Get-Things $Folder "$f\" } catch { $p = '' }; if (-not $p) { break }
    })
    if ($Things -and -not $p) { return " $(Get-Shown $f) cannot be moved to $(Get-Short $AwayTo): not all of it can be read" }
    Move-Away $Folder $Folder $Folder (Get-FirstTen @($names -replace '\\', '/' | Sort-Object)) $Things $In
}
# the things in From, '' is From itself. First the note, in the folder At, so that nothing is ever moved without one. In: a folder of ours.
# Returns why not: then all is as it was
function Move-Away($Folder, $From, $At, $Names, $Things, $In) {
    $note = "$At\$NoteName"; $was = $null; $to = ''; $f = $null
    try {
        $was = if (Test-File $note) { [IO.File]::ReadAllBytes($note) }; $to = Get-AwayFor $Folder; Write-Note $At $Names $to $In $From
        foreach ($f in $Things) { Send-Away (Join-Thing $From $f) (Join-Thing $to $f) }
        $G.Moved += @{ Folder = $Folder; Names = $Names; To = $to }; return ''
    } catch {
        $why = " $(if ($null -eq $f) { 'cannot write there' }
            else { "$(if ($f) { Get-Shown $f } else { 'it' }) cannot be moved to $(Get-Short $AwayTo)" }): $(Get-Said $_)"
    }
    foreach ($f in $Things) {
        $a = Join-Thing $to $f; $b = Join-Thing $From $f; if ((Test-There $a) -and -not (Test-There $b)) { try { Send-Away $a $b } catch { } }
    }
    try {
        # part of it is there still, and the note has to say so
        if ((Test-Folder $to) -and @(Get-Things $to)) { if ($From -ne $At) { [IO.File]::Copy($note, "$From\$NoteName", $true) }; return $why }
        if ($was) { Write-Bytes $note $was } else { [IO.File]::Delete($note) }
        Remove-Folder $to; [IO.Directory]::Delete($G.Away.Path)   # if nothing of another folder has gone there before
    } catch { }
    $why
}
function Join-Thing($Folder, $Thing) { if ($Thing) { Join-File $Folder $Thing } else { $Folder } }
# what goes now, and to where, after what the note says already, and what that of the folder And says. In: a folder of ours where it is made
function Write-Note($Folder, $Names, $To, $In, $And) {
    $told = @(Get-StillAway $Folder -All) +
        @(if ($And -and $And -ne $Folder) { Get-StillAway $And -All }) +
        @(if ($Names) {
            $now = [DateTime]::Now.ToString('yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture)
            @{ At = "$now$NoteOn$NoteHere"; Names = $Names; To = $To }
        })
    $seen = @{}; $told = @($told | Where-Object { $twice = $seen[$_.To]; $seen[$_.To] = $true; -not $twice }); if (-not $told) { return }
    $lines = @("Written by $Name, for the person whose computer this is."
        "What stood in the way of the author's files was moved out of this folder, not deleted. It is in the computer's folder for temporary files, which the system clears by itself: if you need any of it, copy it back soon. What is not there any more is gone. Otherwise nothing has to be done, and this note may be deleted.")
    foreach ($s in $told) { $lines += "$($s.At): $($s.Names)", "$AtNow$($s.To)" }
    Write-Bytes "$In\note" $Utf8.GetBytes(($lines -join "`r`n").Replace([char]31, ' ') + "`r`n"); Move-Over "$In\note" "$Folder\$NoteName"
}
# what its note tells of and what is still there. All: also what may be there on another computer, for a year: no system keeps it longer. What is there is
# ours, whatever name the computer had when it was moved
function Get-StillAway($Folder, [switch]$All) {
    if (-not (Test-File "$Folder\$NoteName")) { return }
    $said = ''; foreach ($line in [IO.File]::ReadAllLines("$Folder\$NoteName")) {
        if (-not $line.StartsWith($AtNow)) { $said = $line; continue }
        $to = $line.Substring($AtNow.Length); $at, $names = $said -split ': ', 2
        $things = @(if (Test-Folder $to) { try { Get-Things $to } catch { $names } })   # what cannot be read is there
        if (-not $things) {
            $elsewhere = $All -and $at.Contains($NoteOn) -and -not $at.EndsWith("$NoteOn$NoteHere")
            if ($elsewhere -and $at -ge (Get-Date).AddYears(-1).ToString('yyyy-MM-dd')) { @{ At = $at; Names = $names; To = $to } }
            continue
        }
        # a break may have come before all of them had gone
        @{
            At = $at
            Names = $(if ($names -eq $AllThere -or "$names".StartsWith($AllIn)) { $names } else { Get-FirstTen @($things -replace '\\', '/' | Sort-Object) })
            To = $to
        }
    }
}
# is nothing that it tells of there any more?
function Clear-Note($Folder) {
    try { if ((Test-File "$Folder\$NoteName") -and -not @(Get-StillAway $Folder -All)) { [IO.File]::Delete("$Folder\$NoteName") } } catch { }
}
function Get-MovedText($From, $Names, $To, $Whose) {
    $alone = $Names.StartsWith($AllIn)
    if ($alone) { $From = $Names.Substring($AllIn.Length).Replace([char]31, ' ') -replace '^~(?=\\)', $UserHome.Replace('$', '$$') }
    $in = @(Get-ProgramsWith $From) -join ', '; if (-not $in) { $in = Get-Short $From }
    $ours = -not $alone -and @($X.dir | Where-Object { $_.Was -in $Holds -and $_.Path -eq $From })
    $what = if (-not $alone -and $Names -ne $AllThere) { "Moved out of the skill's folder in $($in): $Names" }
    else { "$(if ($ours) { 'Replaced in' } else { 'Taken out of' }) $($in): $(if ($Whose) { $Whose } else { $AllThere })" }
    "$what. Now in $(Get-Unbroken $To), until the system clears it."
}
# the skill there that gives way as a whole
function Get-Whose($Folder) { @($G.WasThere | Where-Object { $_.Whose -and $_.Folder -eq $Folder } | ForEach-Object { $_.Whose })[0] }
# what this start has moved, once
function Show-Moved {
    $G.ToldThen | Where-Object { $_.Skill -eq $X.Skill } | ForEach-Object { $_.Text }; $G.ToldThen = @($G.ToldThen | Where-Object { $_.Skill -ne $X.Skill })
    foreach ($m in $G.Moved) {
        $whose = if ($m.Names -eq $AllThere -or $m.Names.StartsWith($AllIn)) { Get-Whose $m.Folder }
        if (-not $whose -and $X.UntilNow -and $m.Folder -in $G.Former) { $whose = "the skill from $($X.UntilNow)" }
        Get-MovedText $m.Folder $m.Names $m.To $whose
    }
    $G.Moved = @()
}
# The texts are made while this skill is in hand, for its programs are named; they are said with what else is told of it, or by Get-DoneBefore.
function Add-ToldThen { $said = @(Show-Moved); $G.ToldThen += @($said | ForEach-Object { @{ Skill = $X.Skill; Text = $_ } }) }
function Get-ToldThen { @($G.ToldThen | ForEach-Object { $_.Text }); $G.ToldThen = @() }

# ---- Another skill gives way as a whole. All of it happens in a folder beside its place, by renaming: "part", ours that is being built;
# "new", ours that is whole; "old", what was there, on its way to the folder for temporary files; "gone", what has been copied there and is
# only to be deleted. So what lies there tells the next start what is left to do: it always goes on and never back, but for an old one that
# cannot be moved ----
function Get-Beside($Folder) { "$([IO.Path]::GetDirectoryName($Folder))\.$Name.$([IO.Path]::GetFileName($Folder))" }
function Switch-Skill($Folder, $Plan, $Got) {   # ours comes in the place of what is there; without Plan nothing does. Returns why not
    $by = Get-Beside $Folder; $link = Test-LinkAt $Folder
    if (-not $link -and (Test-Path -LiteralPath "$Folder\.git")) { $why = Get-Unsent $Folder; if ($why) { return $why } }
    $why = Get-LeftOver $Folder; if ($why) { return $why }; if (Test-There $by) { return " cannot write there: $(Get-Short $by) is in the way" }
    try {
        [void][IO.Directory]::CreateDirectory($by)
        if ($Plan) {
            $why = Set-Files "$by\part" $Plan $Got; if ($why) { Remove-Plans "$by\part"; Remove-Folder $by; return $why }; Move-Folder "$by\part" "$by\new"
        }
    } catch { $why = " cannot write there: $(Get-Said $_)"; try { Remove-Folder $by } catch { }; return $why }
    Suspend-Break
    try {
        try { if ($link) { Remove-Link $Folder } else { Move-Folder $Folder "$by\old" } }
        catch { try { Remove-Folder $by } catch { }; return ' it cannot be replaced: nothing may be written there, or something is at work in this folder' }
        Resume-Switch $Folder
    } finally { Resume-Break }
}
# is there anything still of a former folder that has been copied away? It is deleted now. Returns why it cannot be; then it is not tried again in
# this start, for where nobody may delete it Windows gives the same answer as where somebody has it open
function Get-LeftOver($Folder) {
    $by = Get-Beside $Folder; if (-not (Test-There "$by\gone")) { return '' }
    if ($by -notin $G.Tried) { try { Invoke-Patiently { Remove-Folder "$by\gone" } } catch { $G.Tried += $by } }
    try {
        if (-not [IO.Directory]::GetFileSystemEntries($by)) { [IO.Directory]::Delete($by) }
    } catch { }
    if (Test-There "$by\gone") { " $(Get-Short $by) cannot be deleted; nothing in it is needed any more" } else { '' }
}
function Resume-Switch($Folder) {   # what is left of that; no host is asked. Sets $G.HasCome, if ours has come there. Returns why not
    $G.HasCome = $false; $by = Get-Beside $Folder; if (-not (Test-There $by)) { return '' }
    Suspend-Break
    try {
        Remove-Plans "$by\part"; Remove-Folder "$by\part"
        $new = Test-Folder "$by\new"; $full = Test-Filled $Folder
        # where the note goes: into what is or will be in the place, else beside ours in another program
        $at = "$(@($X.dir | Where-Object { $_.Was -eq 'ok' } | ForEach-Object { $_.Path })[0])"
        if ($full -and (Test-Folder $Folder) -and -not (Test-LinkAt $Folder)) { $at = $Folder } elseif ($new -and -not $full) { $at = "$by\new" }
        # a start was killed when all of it had gone
        try { if (-not (Test-LinkAt "$by\old") -and -not @(Get-Things "$by\old")) { Remove-Folder "$by\old" } } catch { }
        if (Test-LinkAt "$by\old") { Remove-Link "$by\old" }
        elseif (Test-Folder "$by\old") {
            $why = if ($at) { Move-Away $Folder "$by\old" $at $(if ($new) { $AllThere } else { "$AllIn$(Get-Short $Folder)" }) @('') $by }
            else { ' it stays until the skill is in place elsewhere' }
            if ($why) {   # it comes back to its place
                try { if (Test-Filled $Folder) { throw 'full' }; if (Test-Folder $Folder) { [IO.Directory]::Delete($Folder) }; Move-Folder "$by\old" $Folder }
                catch { $why += "; what was there before is in $(Get-Short "$by\old")" }
                $kept = try { Clear-Beside $by $(if (Test-Folder "$by\old") { "$by\old" } else { $Folder }) } catch { }
                return "$why$(if ($kept) { "; $kept" })"
            }
        }
        $null = Get-LeftOver $Folder; if (-not (Test-There $by)) { return '' }   # there was nothing else
        if ($new -and -not $full) {   # else somebody has put something there since, and it is theirs
            if (Test-Folder $Folder) { Write-Note "$by\new" '' '' $by $Folder; [IO.File]::Delete("$Folder\$NoteName"); [IO.Directory]::Delete($Folder) }
            Move-Folder "$by\new" $Folder; $G.HasCome = $true
        }
        $kept = Clear-Beside $by $at; if ($kept) { " $kept" } else { '' }
    } catch { " cannot write there: $(Get-Said $_)" } finally { Resume-Break }
}
# ours is not needed any more, and nothing else goes. A start that was killed may have moved a part already, and the note in ours alone says
# to where: Folder has to say it before ours goes. Returns where it is said, if it cannot, and ours stays
function Clear-Beside($By, $Folder) {
    if (@(Get-StillAway "$By\new" -All)) {
        try { if (-not $Folder) { throw }; Write-Note $Folder '' '' $By "$By\new" }
        catch { return "where the former files are is said in $(Get-Short "$By\new\$NoteName")" }
    }
    Remove-Folder "$By\new"; [IO.File]::Delete("$By\note"); if (-not [IO.Directory]::GetFileSystemEntries($By)) { [IO.Directory]::Delete($By) }
}
# what had to give way there may have been moved by the start that was killed. It is said now, by the last line of the note
function Add-MovedBefore($Folder) {
    $m = @(Get-StillAway $Folder)[-1]
    if ($m -and -not @($G.Moved | Where-Object { $_.Folder -eq $Folder -and $_.To -eq $m.To })) {
        $G.Moved += @{ Folder = $Folder; Names = $m.Names; To = $m.To }
    }
}
# have any files of it been touched since that was last told?
function Test-WasDone($Skill) { [bool]@($G.Did | Where-Object { [IO.Path]::GetFileName($_) -eq $Skill }) }
# of this one no more is to be said, nor of what an exchange has put together beside its place
function Set-AllTold($Skill) { $G.Did = @($G.Did | Where-Object { [IO.Path]::GetFileName($_) -ne $Skill -and -not $_.EndsWith("\.$Name.$Skill\part") }) }
function Get-DoneBefore {   # of which other skills was that finished, and what had to give way there? To be said whatever comes of the command itself
    $its = @(@($G.Did | ForEach-Object { [IO.Path]::GetFileName($_) }) + @($G.ToldThen | ForEach-Object { $_.Skill }) | Select-Object -Unique); $G.Did = @()
    if ($its) { "What had been broken off is finished: $($its -join ', ')."; Get-ToldThen }
}
function Resume-All {   # whatever was broken off comes to its end; no host is asked. Returns what does not, for people
    $G.Mixed = @(); foreach ($d in $X.dir) {
        if ($d.Was -in $Giving) {
            $by = Get-Beside $d.Path; $begun = (Test-There "$by\old") -or (Test-There "$by\gone")   # else nothing there had been changed yet
            $why = Resume-Switch $d.Path; $come = $G.HasCome
            if (-not $why -and ($come -or ($begun -and -not (Test-There "$by\gone")))) { $G.Did += $d.Path; if ($come) { Add-MovedBefore $d.Path } }
        }
        elseif (Test-Path -LiteralPath "$($d.Path)\.git") { $come = $false; $why = Restore-Clone $d.Path }
        else {
            $planned = try { Get-Planned $d.Path } catch { }; $note = "$($d.Path)\$NoteName"; $come = [bool]$planned.Begun
            # a note that is not older than the list of what is to be done was written for it
            if ($come -and (Test-File $note) -and [IO.File]::GetLastWriteTimeUtc($note) -ge [IO.File]::GetLastWriteTimeUtc($planned.File)) {
                Add-MovedBefore $d.Path
            }
            $former = Test-File "$($d.Path)\.$Name\plan"   # what version 0.8.1 or one before it has left is not gone on with, but begun anew
            $why = Complete-Broken $d.Path
            if ($G.Incomplete -eq 'none') { $come = $false }
            # something is in the way, and the list is no more
            $undone = $why -and $come -and -not (Test-File "$($d.Path)\SKILL.md") -and -not $(try { Get-Planned $d.Path } catch { $true })
            if ($former -and -not $why) { $G.Mixed += $d.Path }
            # Without its SKILL.md it would pass for one whose owner has deleted the skill: it is still to be put there.
            if ($undone -or (-not $why -and ($former -or $G.Incomplete -eq 'some') -and -not (Test-File "$($d.Path)\SKILL.md"))) {
                if (-not $undone -or $d.Was -eq 'yes') { $d.With = '-' }; $d.Was = 'add'; $come = $false
            }
        }
        # What a person changes there from now on is an edit of this version. If the state was lost nobody knows which it is.
        $left = Get-LeftOver $d.Path
        foreach ($w in @($why, $left | Where-Object { $_ })) { "$(Get-Unbroken $d.Path): $($w.TrimStart())." }
        if (-not $why -and $come) {
            $d.Was = 'new'
            if ($X.version) { $d.With = $X.version; Add-Had $X.version $X.file } elseif (-not (Test-Unlooked $d)) { $d.With = '?' }
        }
    }
}
function Switch-Out {   # what gives way with nothing in its place goes last, when ours is everywhere
    $X.dir = @(foreach ($d in $X.dir) {
        if ($d.Was -eq 'out') {
            $why = Resume-Switch $d.Path
            if (-not $why) { if (Test-GivesWay $d.Path $d.With) { $why = Switch-Skill $d.Path }; if (-not $why) { $why = Get-LeftOver $d.Path } }
            if (-not $why) { continue }
            Set-Wrong $d.Path $why
        }
        $d
    })
}
function Remove-Link($Path) { (Get-Item -LiteralPath $Path -Force).Delete() }   # itself, and nothing of what it leads to
# asks this very folder's repository, whatever the environment says or lies above it. Git's index is left to the person's own git, and
# whether a file may be started is no edit. It starts nothing that the clone's own settings or its files name: no hook, no monitor, no filter, no other program
# for the network, and it does not go into submodules, which have settings of their own: they are asked one by one (Get-EditsIn). What the person has set
# up for all their repositories goes on (docs/folders.md). Where it cannot be kept from that, only the addresses are read. Breakable: a Ctrl+C may end it, even
# where nothing else may be broken off
function Invoke-Git($Folder, $Arguments, [switch]$Breakable) {
    Set-Starts $Folder; if ($G.Starts.Why -and $Arguments -notmatch '^(config|remote)\b') { return @{ Code = -1; Out = ''; Said = '' } }
    $all = @('core.fileMode=false', 'core.quotePath=false', 'diff.renames=false', "core.hooksPath=$Itself\no-hooks", 'core.fsmonitor=false',
        'core.alternateRefsCommand=true', 'credential.helper=', 'submodule.recurse=false', 'fetch.recurseSubmodules=false', 'gc.auto=0',
        'maintenance.auto=false', 'http.saveCookies=false') + $G.Starts.Off
    if ($Arguments -match '^(status|diff) (.*)$') { $Arguments = "$($Matches[1]) --ignore-submodules=dirty $($Matches[2])" }
    elseif ($Arguments -match '^(--literal-pathspecs )?checkout ') { $G.Starts = $null }   # its settings may take in a file of the version
    Start-Git $Folder "--work-tree=. $(Join-Arguments @($all | ForEach-Object { '-c', $_ })) $Arguments" -Breakable:$Breakable
}
# which filters, hooks and the like has this clone in settings of its own, and where do they write? Into $G.Starts what turns them off: what the person has
# under the same name for all their repositories, else nothing, and the filters that are turned off so. Asked once. Why: git cannot be kept from it, and what it
# is
function Set-Starts($Clone) {
    if ($G.Starts -and $G.Starts.In -eq $Clone) { return }
    $persons = @{}; $off = @{}; $filters = @(); $why = ''; $takesIn = $false
    $asked = 'filter\..*\.(clean|smudge|process)|hook\..*|http\..*\.savecookies|include(if\..*)?\.path'
    $asked = "^($asked|lfs\.(storage|(extension|customtransfer)\..*|(.*\.)?standalonetransferagent))$"
    foreach ($whose in 'system', 'global', 'local', 'worktree') {
        $said = (Start-Git $Clone "config --$whose --includes -z --get-regexp `"$asked`"").Out
        foreach ($one in $said -split "`0") {
            $key, $value = $one -split "`n", 2; if (-not $key) { continue }; if ($whose -in 'system', 'global') { $persons["=$key"] = $value; continue }
            # With a = in the name git takes no setting from the command line, and Git LFS, which the person may have for all repositories, takes none as
            # empty.
            if ($key -match '^include') { $takesIn = $true; continue }
            if ($key -eq 'lfs.storage') { $off[$key] = $persons["=$key"]; continue }
            if ($key -match '=|^lfs') {
                if (-not $why) {
                    $why = "its own git settings name a program that git could not be kept from starting, $(Get-Shown $key), so it is left as it is; without that setting it would be updated"
                }
                continue
            }
            $its = $key -replace '\.[^.]*$'
            if ($key -match '^http') { $off[$key] = 'false' } elseif ($key -match '^hook') { $off["$its.enabled"] = 'false' }
            else { $off[$key] = $persons["=$key"]; if (-not $off[$key]) { $off["$its.required"] = 'false'; $filters += $its.Substring(7) } }
        }
    }
    # A file of the skill among its settings: what a version brings there would hold in the middle of the checkout already.
    $rows = @(if ($takesIn -and -not $why) {
        foreach ($whose in 'local', 'worktree') {
            $said = (Start-Git $Clone "config --$whose --includes --show-origin -z --get-regexp `"^include(if\..*)?\.path$`"").Out.TrimEnd([char]0)
            if ($said) { $said -split "`0" }   # an empty row would bring the pairs out of step
        }
    })
    if ($takesIn -and -not $why -and -not $rows) { $rows = 'file:', "`ninclude.path"; $unsaid = $true } else { $unsaid = $false }   # a git before 2.8
    for ($i = 0; $i + 1 -lt $rows.Count -and -not $why; $i += 2) {
        $one = "$(($rows[$i + 1] -split "`n", 2)[1])"
        try {
            $from = [IO.Path]::Combine($Clone, ($rows[$i] -replace '^file:'))   # a path counts from the file that says it
            $to = [IO.Path]::Combine([IO.Path]::GetDirectoryName($from), ($one -replace '^~(?=[/\\])', $UserHome.Replace('$', '$$')))
            $to = Get-RealPath ([IO.Path]::GetFullPath($to)); $here = "$(Get-RealPath $Clone)\"
            $inside = $one -match '^~[^/\\]' -or ($to.StartsWith($here, 'OrdinalIgnoreCase') -and -not $to.StartsWith("$here.git\", 'OrdinalIgnoreCase'))
        } catch { $inside = $true }
        if ($inside -or $unsaid) {
            $why = "its own git settings take in a file that a new version may change, $(Get-Shown $one), so it is left as it is; without that setting it would be updated"
        }
    }
    # Git writes through a link, into whatever it leads to. Not among the hooks, nor where the objects lie; each repository within it is asked by itself.
    if (-not $why) {
        foreach ($d in @((Start-Git $Clone 'rev-parse --git-dir --git-common-dir').Out -split '\n' | Where-Object { $_ } | Select-Object -Unique)) {
            try { $link = Get-LinkWithin ([IO.Path]::Combine($Clone, $d)) } catch { $why = 'not all in its .git can be read, so it is left as it is'; break }
            if ($link) {
                $why = "there is a link within its .git, $(Get-Shown $link), and git would write into what it leads to, so it is left as it is; a new clone in its place would be updated"
                break
            }
        }
    }
    $G.Starts = @{ In = $Clone; Off = @(if (-not $why) { $off.Keys | ForEach-Object { "$_=$($off[$_])" } }); Filters = $filters; Why = $why }
}
function Get-LinkWithin($Folder, $In = '') {   # the first one, by its path from there
    foreach ($i in ([IO.DirectoryInfo]"$Folder/$In").GetFileSystemInfos()) {
        if ("$In$($i.Name)" -match '^(hooks|modules|worktrees|objects/(pack|[0-9a-f]{2}))$') { continue }; if (Test-Link $i) { return "$In$($i.Name)" }
        if ($i -is [IO.DirectoryInfo]) { $found = Get-LinkWithin $Folder "$In$($i.Name)/"; if ($found) { return $found } }
    }
}
# to stand behind what is said of edits in the clone that was asked last
function Get-ByFilter {
    if ($G.Starts.Filters) { " (perhaps it is only its own git filter, $(Get-Shown $G.Starts.Filters[0]), that makes it look so: this program does not start it)" }
}
function Start-Git($Folder, $Arguments, [switch]$Breakable) {
    $i = New-Object Diagnostics.ProcessStartInfo 'git.exe', "-C `"$Folder`" $Arguments"
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardInput = $true
    $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true
    $i.StandardOutputEncoding = $Utf8; $i.StandardErrorEncoding = $Utf8; $i.EnvironmentVariables['LC_ALL'] = 'C'
    $i.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'; $i.EnvironmentVariables['GIT_ASKPASS'] = 'false'
    $i.EnvironmentVariables['GIT_SSH_COMMAND'] = "$(if ($env:GIT_SSH_COMMAND) { $env:GIT_SSH_COMMAND } else { 'ssh' }) -oBatchMode=yes -oConnectTimeout=20"
    $i.EnvironmentVariables['GIT_ALLOW_PROTOCOL'] = "$(($Web -split ':')[0]):https:ssh"
    $i.EnvironmentVariables['GIT_HTTP_LOW_SPEED_LIMIT'] = '1000'; $i.EnvironmentVariables['GIT_HTTP_LOW_SPEED_TIME'] = '60'   # an end to waiting
    $i.EnvironmentVariables['GIT_OPTIONAL_LOCKS'] = '0'
    foreach ($v in 'GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_COMMON_DIR', 'GIT_OBJECT_DIRECTORY') { $i.EnvironmentVariables.Remove($v) }
    $i.EnvironmentVariables['GIT_CEILING_DIRECTORIES'] = [IO.Path]::GetDirectoryName($Folder)
    try { $p = [Diagnostics.Process]::Start($i) } catch { return @{ Code = -1; Out = ''; Said = '' } }
    $p.StandardInput.Close(); $said = $p.StandardError.ReadToEndAsync(); $out = $p.StandardOutput.ReadToEndAsync()
    # with its helpers: they would go on, and hold the folder. It complains of those that have just ended by themselves,
    # and in 5.1 a complaint is thrown
    try { while (-not $p.WaitForExit(200)) { if ($Breakable -and $G.Held -and (Test-Break)) { break } } }
    finally { $ErrorActionPreference = 'Continue'; if (-not $p.HasExited) { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null } }
    $p.WaitForExit()
    @{ Code = $p.ExitCode; Out = $out.Result; Said = $said.Result }
}
function Join-Arguments($List) {   # as a program of Windows takes them apart again
    @($List | ForEach-Object { if ($_ -match '[\s"]|^$') { "`"$($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1')`"" } else { $_ } }) -join ' '
}
function Get-GitLines($Clone, $Arguments) { @((Invoke-Git $Clone $Arguments).Out -split '\n' | Where-Object { $_ }) }
function Get-GitFile($Clone, $Kept) {   # where git keeps it; nothing if there is no answer
    $r = Invoke-Git $Clone "rev-parse --git-path $Kept"
    if (-not $r.Code) { $f = $r.Out.Trim() -replace '/', '\'; if ([IO.Path]::IsPathRooted($f)) { $f } else { "$Clone\$f" } }
}
# the edited files in it and in the repositories within it (git submodule), as git status names them. $null: git gives no answer about one of them
function Get-EditsIn($Clone) {
    $here = Invoke-Git $Clone 'status --porcelain --untracked-files=no'; $all = Invoke-Git $Clone 'ls-files -s'; if ($here.Code -or $all.Code) { return $null }
    $edits = $here.Out
    foreach ($line in $all.Out -split '\n') {
        if ($line -notmatch '^160000 [^\t]*\t(.*)$') { continue }
        $one = Join-File $Clone $Matches[1]; if ($Matches[1][0] -eq '"') { return $null }   # a name that git writes in another way
        if (Test-Path -LiteralPath "$one\.git") { $within = Get-EditsIn $one; if ($null -eq $within) { return $null }; $edits += $within }
    }
    $edits
}
function Test-Git { [bool](Get-Command git.exe -ErrorAction SilentlyContinue) }   # is it installed?
# is there something in it that nobody else has, an edit of a file that git knows, a commit or a stash, or does another folder
# live from its repository? Then it stays where it is. New files do not count, they move with it. What git cannot tell counts.
# Returns the reason, or nothing
function Get-Unsent($Clone) {
    if (-not (Test-Git)) { return 'git is not installed, so nobody can tell whether all in this folder is pushed, and it is left as it is' }
    # a clone of one commit at a tag has no remote branch, but git notes where it was cut off
    $cut = if (Test-File "$Clone\.git\shallow") { [IO.File]::ReadAllLines("$Clone\.git\shallow") }
    $edits = Get-EditsIn $Clone; $why = $G.Starts.Why   # of it, or of one within it
    $commits = Invoke-Git $Clone "rev-list -n 1 HEAD --branches --not --remotes $cut --"
    $trees = Invoke-Git $Clone 'worktree list --porcelain'
    if ($null -eq $edits -or $commits.Code -or $trees.Code) {
        return $(if ($why) { $why } else { 'git gives no answer about this folder, so it is left as it is' })
    }
    if ($edits -or $commits.Out -or -not (Invoke-Git $Clone 'rev-parse -q --verify refs/stash').Code) {
        return "there are changes in this folder that are not pushed, so it is left as it is; push them or take them back first$(if ($edits) { Get-ByFilter })"
    }

    if (-not (Test-Folder "$Clone\.git") -or @($trees.Out -split '\n' | Where-Object { $_ -clike 'worktree *' }).Count -ne 1) {
        'it shares its repository with other folders (git worktree or submodule), so it is left as it is; git worktree prune forgets those that are gone'
    }
}
function Get-Brought {   # the versions that this program has brought
    $at = $X.version_at
    if (-not $at) {
        $at = try { Read-Lines "$Root\$($X.Skill)\state" | Where-Object { $_ -cmatch '^version_at ' } | ForEach-Object { $_.Substring(11) } }
        catch { }
    }
    @($at, ("$($X.changed)" -split '\.\.\.')[0]) | Where-Object { $_ -match '^[0-9a-f]{40,64}$' }
}
function Get-Journal($Clone, $Branch) {   # which commits this branch of a remote has had
    $j = Get-GitFile $Clone "logs/refs/remotes/$Branch"
    if ($j -and (Test-File $j)) {
        [IO.File]::ReadAllLines($j) | ForEach-Object { ($_ -split ' ')[0, 1] } |
            Where-Object { $_ -match '^[0-9a-f]{40,64}$' -and $_ -notmatch '^0+$' } | Select-Object -Last 300
    }
}
# does the history of the second have the first?
function Test-Ancestor($Clone, $First, $Then) { (Invoke-Git $Clone "merge-base --is-ancestor $First $Then").Code -eq 0 }
$Cannot = ' some of its files could not be replaced: another program is using them, or they may not be changed'
# the versions that it was being brought to and has not come to. The clone itself remembers them: by then the
# state may know of a later one only. It is asked even where nothing else may be. Where git itself gives no answer, that passes for "nothing was begun"
function Get-BegunAt($Clone) { (Start-Git $Clone "for-each-ref --format=%(objectname) refs/$Name").Out -split '\n' | Where-Object { $_ } }
# is there such a version, in a folder that may be no clone?
function Test-Begun($Clone) { (Test-Path -LiteralPath "$Clone\.git") -and (Test-Git) -and [bool]@(Get-BegunAt $Clone) }
function Clear-Begun($Clone) {
    foreach ($r in @(Get-GitLines $Clone "for-each-ref --format=%(refname) refs/$Name")) { [void](Invoke-Git $Clone "update-ref -d $r") }
}
# an update of it that was broken off is taken back, so that it can begin anew: the files between the two versions are again as in HEAD.
# What is neither's is moved away. Returns why not, if not all of them are
function Restore-Clone($Clone) {
    try { Remove-Plans $Clone; Clear-Stages $Clone } catch { return " cannot write there: $(Get-Said $_)" }
    foreach ($c in @(Get-BegunAt $Clone)) {
        Set-Starts $Clone; if ($G.Starts.Why) { return $G.Starts.Why }
        $why = Get-Stuck $Clone; if ($why) { return $why }
        $came = @(Get-GitLines $Clone "diff --name-only --diff-filter=A HEAD $c"); $leaves = @(Get-GitLines $Clone "diff --name-only --diff-filter=D HEAD $c")
        $theirs = @(); $back = @(foreach ($f in @(Get-GitLines $Clone "diff --name-only HEAD $c")) {
            # Git would delete what stands there without a word, or fail at it: a file that is somebody's, a folder with something in it, a
            # file where the folder has to be.
            $stands = Get-InWay $Clone $f
            if ((Test-Behind $Clone $f) -or ($stands -and -not (Test-OfEither $Clone $stands $c))) {
                # the version does not have it: what the person has made of it is in nobody's way
                if ((Test-File (Join-File $Clone $f)) -and $f -cin $leaves) { continue }
                if ($f -cnotin $came -or (Test-Alone $Clone $f)) { $theirs += $f }   # else it is not in the way of the former version
            }
            $f
        })
        if ($theirs) { $why = Set-Files $Clone @{ Away = $theirs }; if ($why) { return $why } }
        foreach ($f in $came) {
            [void](Invoke-Git $Clone "--literal-pathspecs reset -q HEAD -- `"$f`""); $q = Join-File $Clone $f
            if (Test-Alone $Clone $f) { try { [IO.File]::Delete($q) } catch { return $Cannot } }
            while (($q = [IO.Path]::GetDirectoryName($q)) -ne $Clone) { try { [IO.Directory]::Delete($q) } catch { break } }
        }
        $back = @($back | Where-Object { $_ -cnotin $came })
        foreach ($f in $back) {
            [void](Invoke-Git $Clone "--literal-pathspecs reset -q HEAD -- `"$f`""); [void](Invoke-Git $Clone "--literal-pathspecs checkout -q -- `"$f`"")
        }
        if (@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $back })) { return $Cannot }
        [void](Invoke-Git $Clone "update-ref -d refs/$Name/$c")
    }
}
# does something stand just there, which is no folder?
function Test-Alone($Folder, $File) {
    $p = Join-File $Folder $File; (Test-There $p) -and -not (Test-Behind $Folder $File) -and ((Test-LinkAt $p) -or -not (Test-Folder $p))
}
function Test-OfEither($Clone, $Thing, $Commit) {   # is it as in that commit or in HEAD, or empty? A folder, if all that is in it is
    $p = Join-File $Clone $Thing; $link = Test-LinkAt $p
    if ((Test-Folder $p) -and -not $link) {
        try { $in = [IO.Directory]::GetFileSystemEntries($p) } catch { return $false }   # what cannot be read is somebody's
        foreach ($i in $in) { if (-not (Test-OfEither $Clone "$Thing/$([IO.Path]::GetFileName($i))" $Commit)) { return $false } }
        return $true
    }
    (-not $link -and -not (New-Object IO.FileInfo $p).Length) -or (Test-SameAs $Clone $Commit $Thing) -or (Test-SameAs $Clone 'HEAD' $Thing)
}
function Test-SameAs($Clone, $Commit, $File) {   # is this file there, and as in the commit?
    $q = Join-File $Clone $File
    (Test-File $q) -and -not (Test-LinkAt $q) -and -not (Test-Behind $Clone $File) -and
        (Invoke-Git $Clone "hash-object -- `"$File`"").Out -ceq (Invoke-Git $Clone "rev-parse `"$($Commit):$File`"").Out
}
function Get-Stuck($Clone) {   # is git at work there, did it leave its lock, or is something of the person's half done? Returns what to say
    $lock = Get-GitFile $Clone 'index.lock'
    if ($lock -and (Test-Path -LiteralPath $lock)) {
        "git is at work in this folder, or was broken off there; if no git is running, delete $(Get-Short $lock)"; return
    }
    foreach ($k in 'MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD', 'BISECT_LOG', 'rebase-merge', 'rebase-apply') {
        $f = Get-GitFile $Clone $k
        if ($f -and (Test-Path -LiteralPath $f)) {
            'a merge, rebase or the like is not finished in this folder, so it is left as it is; finish it or break it off first'; return
        }
    }
}
function Get-PassedOver($Clone) {   # the files that git was told not to look at
    Get-GitLines $Clone 'ls-files -v' | Where-Object { $_ -cmatch '^[a-zS] .' } | ForEach-Object { $_.Substring(2) }
}
# a file that the version changes and the person has edited in another way, or may have: of one that git was told to pass over it would not
# say so, and would write over it
function Get-ChangedByBoth($Clone) {
    $new = @(Get-GitLines $Clone "diff --name-only HEAD $($X.version_at)"); $differ = @(Get-GitLines $Clone "diff --name-only $($X.version_at)")
    @(@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $differ }) + @(Get-PassedOver $Clone) | Where-Object {
        $_ -and $_ -cin $new -and ((Test-Path -LiteralPath (Join-File $Clone $_)) -or (Test-LinkAt (Join-File $Clone $_)))
    })[0]
}
function Get-VersionIn($Clone, $Commit) {
    $rows = @((Invoke-Git $Clone "ls-tree -r -z $Commit").Out -split "`0" | Where-Object { $_ -match '^(\d+) \w+ (\w+)\t([\s\S]*)$' } | ForEach-Object {
        @{ Mode = $Matches[1]; Hash = $Matches[2]; File = $Matches[3] }
    })
    $rows = Get-Ordered $rows ($rows | ForEach-Object { $_.File }); Get-Version $rows
}
function Test-GoesOn($Clone) {   # does HEAD stand on the version?
    $met = Invoke-Git $Clone "merge-base $($X.version_at) HEAD"; -not $met.Code -and (Get-VersionIn $Clone $met.Out.Trim()) -eq $X.version
}
function Test-Later($Clone) {   # than the version is HEAD, where the one does not stand on the other? Only the dates can tell
    $when = { param($Of) [long](Invoke-Git $Clone "log --no-show-signature -1 --format=%ct $Of").Out }; (& $when 'HEAD') -gt (& $when $X.version_at)
}
# has its HEAD the version, or a later one, or commits of the person's that stand on it? Nothing is fetched. $false: then something has put it back, or
# only Update-Clone can tell. $null: git gives no answer, or may not be asked
function Test-HasVersion($Clone) {
    if ((Invoke-Git $Clone 'rev-parse -q --verify HEAD').Code) { return $null }
    $has = Get-VersionIn $Clone 'HEAD'; if ($has -eq $X.version -or ($X.waiting -and $has -eq $X.waiting) -or (Test-GoesOn $Clone)) { return $true }
    -not (Invoke-Git $Clone "cat-file -e $($X.version_at)").Code -and -not (Test-Ancestor $Clone 'HEAD' $X.version_at) -and
        -not (Test-OwnCommits $Clone) -and (Test-Later $Clone)
}
function Update-Clone($Folder) {   # a clone belongs to git: it brings the version, and what the person has edited stays, or it is refused. Returns why not
    if (-not (Test-Git)) { return Get-Unsent $Folder }
    Set-Starts $Folder; if ($G.Starts.Why) { return $G.Starts.Why }
    $why = Restore-Clone $Folder; if ($why) { return $why }
    $at = $X.version_at
    # A clone is whole at any moment of this, so this one may be broken off.
    if ((Invoke-Git $Folder "fetch -q $Web$($X.host)/$($X.repo).git $at" -Breakable).Code) { return ' git could not fetch the new version' }
    if ((Get-VersionIn $Folder $at) -ne $X.version) { return ' git has fetched something else than the version expected' }
    # else it has this version, a person has pulled a later one, or their commits stand on this one
    if (-not (Test-Ancestor $Folder $at 'HEAD') -and -not ((Test-OwnCommits $Folder) -and (Test-GoesOn $Folder))) {
        $why = Get-Stuck $Folder; if ($why) { return $why }
        $from = (Invoke-Git $Folder 'rev-parse HEAD').Out.Trim(); $branch = (Invoke-Git $Folder 'symbolic-ref -q --short HEAD').Out.Trim(); $toBranch = $branch
        if (-not (Test-Ancestor $Folder 'HEAD' $at)) {
            if (Test-OwnCommits $Folder) {
                return "it has commits that are not in $(Get-Shown $X.Branch) of $(Get-Label), so it is left as it is; merge the new version into them, or, once all that is yours is pushed, put the version in its place by the command install, with the address of its page and the name of the program"
            }
            if (Test-Later $Folder) { return }   # the author has rewritten the history, and it never goes back
            if ($branch -cne $X.Branch) { $toBranch = '' }   # another branch of the person's stays where it is
        }
        $f = Get-ChangedByBoth $Folder
        if ($f) {
            return "you have changed $(Get-Shown $f) in this folder and the new version changes it too, so it is left as it is; take your change back first, for example with git stash$(Get-ByFilter)"
        }
        # All or nothing: else a file that could not be replaced would pass for one that the person has edited.
        [void](Invoke-Git $Folder "update-ref refs/$Name/$at $at")
        $why = Set-Commit $Folder $at $toBranch
        if ($why) {
            [void](Invoke-Git $Folder "update-ref refs/$Name/$from $from"); if (-not (Set-Commit $Folder $from $branch)) { Clear-Begun $Folder }; return $why
        }
        $G.Did += $Folder
    }
    Clear-Begun $Folder
    # Its own remote branch goes on to the version too, as with git pull, or its git would call what we have brought not pushed.
    if ($X.Branch) {
        foreach ($r in @(Get-RemotesThere $Folder)) {
            $ref = "refs/remotes/$r/$($X.Branch)"
            if ((Invoke-Git $Folder "rev-parse -q --verify `"$ref`"").Code -eq 0 -and -not (Test-Ancestor $Folder $at "`"$ref`"")) {
                [void](Invoke-Git $Folder "update-ref --create-reflog -m $Name `"$ref`" $at")
            }
        }
    }
}
# goes to this commit. What the person has edited or added stays, and where that is not possible it is refused. Returns why not
function Set-Commit($Clone, $At, $Branch) {
    $others = @(Get-GitLines $Clone "diff --name-only HEAD $At"); $tracked = @(Get-GitLines $Clone 'ls-files')
    # one that the person has taken out of git themselves stays
    $dropped = @(Get-GitLines $Clone "diff --name-only --diff-filter=D HEAD $At" | Where-Object { $_ -cin $tracked })
    # What is of that commit already, because it was broken off, is no obstacle for git once it is in its index.
    $there = @(@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $others }) +
        @(Get-GitLines $Clone "diff --name-only --diff-filter=A HEAD $At") |
        Select-Object -Unique | Where-Object { Test-SameAs $Clone $At $_ })
    foreach ($f in $there) { [void](Invoke-Git $Clone "--literal-pathspecs reset -q $At -- `"$f`"") }
    $r = Invoke-Git $Clone "checkout -q --no-overwrite-ignore $(if ($Branch) { '-B "{0}"' -f $Branch } else { '--detach' }) $At"
    if ($r.Code) {
        foreach ($f in $there) { [void](Invoke-Git $Clone "--literal-pathspecs reset -q -- `"$f`"") }
        # Its own words: only git knows what was in its way.
        $all = ''; $n = 0
        foreach ($l in $r.Said -split '\r?\n' | Where-Object { $_ -and $_ -notlike 'Aborting*' }) {
            if ($l[0] -eq "`t") { if (++$n -lt 6) { $all += "$(if ($n -gt 1) { ', ' } else { ' ' })$(Get-Shown $l.Substring(1))" }; continue }
            if ($n -gt 5) { $all += " and $($n - 5) more" }
            $all += "$(if ($n) { '. ' } elseif ($all) { ' ' })$($l -creplace '^[a-z]*: ')"; $n = 0
        }
        return "git cannot put the new version there: $($all -replace '[\x00-\x1e\x7f]' -replace '[. ]+$')"
    }
    # Git says that all went well even if it could not replace a file or delete it.
    if (@(Get-GitLines $Clone 'diff --name-only HEAD' | Where-Object { $_ -cin $others }) -or
        @($dropped | Where-Object { (Invoke-Git $Clone "--literal-pathspecs ls-files -o -- `"$_`"").Out })) {
        $Cannot
    }
}
function Get-RemotesThere($Clone) {   # those of its remotes that are the source
    foreach ($r in @(Get-GitLines $Clone 'remote')) {
        $keep = $X.Clone(); $mine = $false
        try {
            Read-Address (Get-AsPage (Invoke-Git $Clone "config remote.$r.url").Out.Trim())
            $mine = "$($X.host) $($X.repo)" -eq "$($keep.host) $($keep.repo)"
        } catch { }
        finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
        if ($mine) { $r }
    }
}
# what the source has published for everybody: what its main branch has or had, under the name of today or of when it was cloned, and what
# this program has brought. Another branch is not what a version comes from
function Get-SourceHas($Clone) {
    foreach ($r in @(Get-RemotesThere $Clone)) {
        $was = (Invoke-Git $Clone "symbolic-ref -q --short `"refs/remotes/$r/HEAD`"").Out.Trim(); if ($was) { $was = $was.Substring($r.Length + 1) }
        foreach ($b in @($X.Branch, $was | Where-Object { $_ } | Select-Object -Unique)) {
            $tip = Invoke-Git $Clone "rev-parse -q --verify `"refs/remotes/$r/$b`""; if (-not $tip.Code) { $tip.Out.Trim(); Get-Journal $Clone "$r/$b" }
        }
    }
    Get-Brought
}
function Test-OwnCommits($Clone) {   # has it a commit that the source never had for everybody? No answer counts as yes
    $r = Invoke-Git $Clone "rev-list --ignore-missing -n 1 HEAD --not $(@(Get-SourceHas $Clone)) --"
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
            $v = Get-WhatItIs $list
            $X.head = $X.Commit
            if (-not $v -or $v -eq (Get-FileBlob $Self)) { $X.waiting = '' }
            else {
                if ($v -ne $X.waiting) {
                    $X.waiting = $v; $X.refused = ''; $G.Fresh = $false; $X.path = $X.there = "$Name.ps1"
                    $X.seen = $X.HostNow - $Day * (Get-Lain); $X.path = $X.there = ''
                }
                $X.waiting_at = $X.Commit
            }
        }
        if ($X.Commit) { $X.main = $X.Branch }
        if (Test-Due) {
            $r = Send-One (Get-Raw $X.waiting_at "$Name.ps1")
            if (-not $r -or (Get-Blob $r.Bytes) -ne $X.waiting) { return }
            if (-not (Test-File $File)) { return }   # disabled, and the program perhaps deleted
            if ((Get-Number $r.Bytes) -ge $Version) { Install-Program $r.Bytes; $X.waiting = '' } else { $X.refused = '1' }
        }
        if (Test-File $File) { $X.day = $Today; $X.now = @(); Save-State -First }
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
# The place of the skill in hand among the enabled ones, by when they were enabled: so it stays the same when a task is made anew. From the 16th on they
# share the places: a computer that is on for a short time only has to get to every one of them
function Get-PlaceInLine {
    $all = @(@(Get-Enabled) + $X.Skill | Select-Object -Unique | Sort-Object { [IO.Directory]::GetCreationTimeUtc("$Root\$_") }, { $_ })
    [Math]::Max(0, [Array]::IndexOf($all, $X.Skill)) % 15
}
function Register-Task {   # at login and at noon
    $system = [Environment]::SystemDirectory
    # conhost --headless: without it a console window flashes at every start.
    $action = New-ScheduledTaskAction -Execute "$system\conhost.exe" -Argument `
        "--headless `"$Shell`" -NoProfile -NonInteractive -ExecutionPolicy $Policy -File `"$Self`" run $($X.Skill)"
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $logon = New-ScheduledTaskTrigger -AtLogOn -User $user
    $logon.Delay = "PT$(20 * (Get-PlaceInLine))S"   # not all at once: each start costs a second of the processor
    $daily = New-ScheduledTaskTrigger -Daily -At '12:00' -RandomDelay (New-TimeSpan -Minutes 15)
    $daily.StartBoundary = "$(Get-Today)T12:00:00"   # it comes with the zone of today: elsewhere, and in summer, that is another hour
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
        -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Hours 2)
    $who = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    [void](Register-ScheduledTask -TaskName (Get-TaskName $X.Skill) -Action $action -Trigger $logon, $daily `
        -Settings $settings -Principal $who -Description "Automatic updates of the agent skill $($X.Skill)" -Force)
    Update-Starters   # they have the same form, and a former one gives way at the same moment
}
function Unregister-Task($Skill) {
    if (Get-ScheduledTask -TaskName (Get-TaskName $Skill) -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName (Get-TaskName $Skill) -Confirm:$false
    }
}
function Get-Scheduler { if (-not $G.Tasks) { $s = New-Object -ComObject Schedule.Service; $s.Connect(); $G.Tasks = $s.GetFolder('\') }; $G.Tasks }
# The names of all tasks that the scheduler has under our name, whether anything else is known of them or not. Other users' are not ours: it tells by whom
# each is started, as a name or as a number
function Get-Tasks {
    $user = [Security.Principal.WindowsIdentity]::GetCurrent().User
    try { $all = @((Get-Scheduler).GetTasks(1)) } catch { return }   # the hidden ones too
    foreach ($t in $all | Where-Object { $_.Name -like "$Name.*" }) {
        try {
            $who = $t.Definition.Principal.UserId
            if ($who -ne $user.Value) { $who = (New-Object Security.Principal.NTAccount $who).Translate([Security.Principal.SecurityIdentifier]).Value }
            if ($who -eq $user.Value) { $t.Name }
        } catch { }
    }
}
function Test-Asleep($Skill) {   # will the scheduler not start it? If it cannot be asked, nothing is claimed. Get-ScheduledTask would take half a second
    try {
        -not (Get-Scheduler).GetTask((Get-TaskName $Skill)).Enabled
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
    if (-not (Test-File $file)) { if (Test-File "$folder\leaving") { [void](Disable-Skill $Skill -Begun) }; return }
    if (@(Read-Lines $file) -ccontains "day $today") { return }
    $G.Exit = 1; $G.ARun = $true
    try { Update-Self $today $file } catch { }
    foreach ($pause in @(0) + $Pauses) {
        # Nothing is locked while it waits: a person may disable the skill or change its settings.
        if ($pause) { Start-Sleep -Seconds $pause }
        if (-not (Test-File $file)) { $G.Exit = 0; return }
        if (-not (Lock-Folder $folder)) { $G.Exit = [int][bool]$G.NoLock; return }   # Show-Status says that nothing can be written there
        try {
            Restore-State $folder
            if (-not (Read-State $folder)) { $G.Exit = [int](Test-File $file); return }   # that it is damaged Show-Status says
            if ($X.day -eq $today) { $G.Exit = 0; return }
            if ($X.task -ne $Task) { Register-Task; $X.task = $Task; Save-State }
            # what was read a while ago
            foreach ($k in 'Trees', 'Lists', 'ListsOf', 'Past', 'Before', 'Pushes', 'Main', 'Repos', 'BranchBorn') { $G[$k].Clear() }
            [void]@(Resume-All); Save-State
            if ((Update-Knowledge) -and (& { [void](Find-Bases); Update-Copies }) -and -not $X.Unasked) {
                $G.Exit = 0
                if ($X.missing -and $X.HostNow - [long]$X.missing -ge 30 * $Day) { Move-Over $file "$folder\leaving"; return }   # Exit-Skill does the rest
                $X.day = $today; Save-State; return
            }
            $X.error = Get-WhyNot; Save-State
        } catch {
            if (Test-Gone) { return }
            $X.error = Get-Said $_; Save-State
        } finally { Exit-Skill $folder }
    }
}
# whoever enables several skills looks there
function Stop-NoAnswer { $G.Refusal = @{ Host = $X.host; Limit = $G.Limit }; throw "$(Get-WhyNot). Nothing was changed." }
# the state at hand is of another source, or there is none: begins one of the new source, with the days of the old one. Sets UntilNow; what the old one
# leaves to it is in dir and had, its folders are in $G.Former, and the programs where it gives way in $G.GaveWay
function Switch-Source($To, $Folder, $Days) {
    $until = ''; $page = ''; $dir = @(); $had = @(); $G.Former = @(); $G.GaveWay = @()
    if ($X.host) {
        $days = $X.days; $until = Get-Label; $was = $X.path; $X.path = $X.there   # where it is now, though that version may still wait
        $page = Get-WayBack "$folder\SKILL.md"; $X.path = $was
        if ($until -eq (Get-Label $to)) {
            $until = Get-SourceInFull
            # its address leads to somebody else now, so no command may show it
            if ($X.id -and $to.id -and $X.id -ne $to.id) { $until += ', another repository, which has this name no longer'; $page = '' }
        }
        $G.Former = @($X.dir | Where-Object { $_.Was -in $Holds } | ForEach-Object { $_.Path })
    }
    if ($G.Replacing -and $X.host) {   # those of its folders go over to the new source that it was told to go into, and no others
        $told = @($G.Gives | ForEach-Object { $_.Path }); $dir = @(Get-GoesOver $folder | Where-Object { $_.Path -in $told })
        # of a link into a folder of the former one only the link goes, but the program had the skill by it
        $led = @($G.Gives | Where-Object { $_.Was -eq 'in' -and $_.With -eq 'link' -and (Get-RealPath $_.Path) -in $G.Former })
        $G.GaveWay = @(Get-ProgramsWith @(@($dir | Where-Object { $_.Was -ne 'add' }) + $led | ForEach-Object { $_.Path }))
        $had = @(foreach ($e in $X.file) {
            if ($X.version) { @{ Version = "~$($X.version)"; Hash = $e.Hash; File = $e.File } }
            @{ Version = '~-'; Hash = $e.Hash; File = $e.File }
        }) + @(foreach ($e in $X.had) { @{ Version = "~$($e.Version.TrimStart('~'))"; Hash = $e.Hash; File = $e.File } })
    }
    [void](Read-State "$folder\none"); $X.Folder = $folder; $X.Skill = $to.Skill; $X.dir = $dir; $X.had = $had
    foreach ($k in 'host', 'repo', 'path', 'id') { $X[$k] = "$($to[$k])" }
    $X.there = $X.path; $X.days = $days
    $X.UntilNow = $until; $X.UntilPage = $page
}
# the folders of the state at hand that still have the skill of its source go over to another one: their records. What this program has put
# there it knows by its list: only that goes, and what the person has beside it stays
function Get-GoesOver($Folder) {
    $places = @(Get-Folders | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" }); $over = @()
    foreach ($d in $X.dir) {
        $p = $d.Path; $with = $d.With
        if ($d.Was -in 'out', 'yes') { continue }   # what was agreed to was agreed to for that source
        # the skill was to be there, and only a link goes
        if ($d.Was -eq 'in') {
            if ($with -eq 'link' -and (Test-LinkAt $p)) { foreach ($r in @(Get-LetsGo (Get-RealPath $p))) { $over = Set-Dir $over $r } }; continue
        }
        if ($d.Was -eq 'add') { if (-not (Test-Filled $p)) { $over = Set-Dir $over (New-Dir 'add' '-' $p) }; continue }
        if ($d.Was -eq 'ok') { $with = $X.version }
        if (-not (Test-File "$p\SKILL.md")) { continue }
        $go = $p -notin $places
        if (Test-Path -LiteralPath "$p\.git") { if (Get-Unsent $p) { continue }; $go = $true }
        else {
            $h = try { @(Get-Hashes "$p\SKILL.md") } catch { continue }
            if (-not @(@($X.file) + $X.had | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h }) -and
                -not (Test-Alike "$Folder\SKILL.md" "$p\SKILL.md")) { continue }
        }
        if ($go) { foreach ($r in @(Get-LetsGo $p)) { $over = Set-Dir $over $r }; continue }
        $over = Set-Dir $over (New-Dir 'all' "~$(if ($with -eq '?') { '-' } else { $with.TrimStart('?', '~') })" $p)
    }
    $over
}
# it is one of the known folders, or a link leads there from one: it gives way as a whole, but of a link only
# the link goes, and that is told
function Get-LetsGo($Folder) {
    foreach ($d in Get-Folders) {
        $at = "$d\$($X.Skill)"; if ((Get-RealPath $at) -ne $Folder) { continue }
        if (-not (Test-LinkAt $at)) { New-Dir 'in' @(Get-Hashes "$Folder\SKILL.md")[0] $Folder; continue }
        $at = "$(Get-RealPath $d)\$($X.Skill)"
        if (-not @($G.WasThere | Where-Object { $_.Led -and $_.Folder -eq $at })) { $G.WasThere += @{ Folder = $at; Led = $Folder } }
        New-Dir 'in' 'link' $at
    }
}
function Stop-NoneThere {   # none of the copies is from the source: says whose they are, and ends
    $held = @()
    foreach ($o in $X.other) {
        $at = Get-Unbroken $o.Path; $apart = Get-WhyApart $o.Was; $why = if (-not $apart) { Get-HeldByGit $o.Path }
        if ($why -or ($apart -and $o.Was -ne 'link')) { $held += $o.Path }
        Write-Out -Bad $(if ($o.Was -eq 'link') { "$at is a link to where somebody develops the skill." }
            elseif ($apart) { "$at is $apart, so it is left alone." } elseif ($why) { "$($at): $why." }
            elseif ($X.UntilNow -and $o.Path -in $G.Former) { "$at is the skill from $($X.UntilNow), and stays so." }
            else { "$at is another skill of the same name, or somebody has changed it by hand: its SKILL.md was never published there." })
    }
    if ($X.Unasked) { Stop-NoAnswer }
    if (-not $X.other) { Stop-Unchanged "$($X.Skill) is in no folder of a known program: install it first" }
    $names = @(Get-ProgramsWith @($X.other | ForEach-Object { $_.Path } | Where-Object { $_ -notin $held }))
    if (-not $names) { Stop-Unchanged "automatic updates of $($X.Skill) were not enabled" }   # what git holds install does not replace either
    throw "none of the copies of $($X.Skill) is from $(Get-SourceApart). Nothing was changed. To put the one from there in their place: $(Get-HowAgain install (Get-Page $X) @names)"
}
# names what is in it and not in the version, whole folders by their own name: a file of an older version cannot be told from one that the
# person or the skill has saved, a login for example
function Add-Superfluous($Folder) {
    $files = @{}; $folders = @{ '' = 1 }
    foreach ($e in $X.file) { $f = $e.File; $files[$f] = 1; while ($f.Contains('/')) { $f = $f.Substring(0, $f.LastIndexOf('/')); $folders[$f] = 1 } }
    $look = { param($In) foreach ($i in [IO.Directory]::GetFileSystemEntries((Join-File $Folder $In))) {
        $f = "$(if ($In) { "$In/" })$([IO.Path]::GetFileName($i))"; if ($f -in '.git', ".$Name", $NoteName -or $files[$f]) { continue }
        if (-not (Test-Folder $i) -or (Test-LinkAt $i)) { $f } elseif ($folders[$f]) { & $look $f } elseif (-not (Test-Empty $i)) { "$f/" }
    } }
    $more = @(& $look '')
    if ($more) {
        $G.Odd += "In $(Get-Short $Folder), but not in this version: $(Get-FirstTen $more). Perhaps left over from an older one, perhaps something that you or the skill have saved there: delete only what you know to be left over."
    }
}
function Enable-Skill {   # Skill, host, repo, path, Ref and id are set in $X
    $to = $X.Clone(); $folder = Join-Path $Root $to.Skill; $held = $false; $locked = $false
    try {
        $locked = Wait-Lock $folder -ToEnable; if (-not $locked -and $G.NoLock) { Stop-Unchanged "cannot write to $(Get-Short $folder): $($G.NoLock)" }
        if (-not $locked) { throw "$($to.Skill) is being updated right now. Try again in a few minutes." }
        $wasEnabled = $false; $days = $Wait
        $here = Test-EnabledFromHere; if ($null -eq $here) { Stop-NoAnswer }; $on = Read-State $folder
        $G.StateWas = @(); $G.DaysBefore = ''; $G.Woken = $false
        if ($on) {
            $X.Adding = $true; $G.DaysBefore = "$($X.days)"; $G.Woken = Test-Asleep $to.Skill; [void]@(Resume-All); Save-State
            $G.StateWas = @(Read-Lines "$folder\state")   # if it was disabled at this very moment, Save-State -First says so
        }
        if ($on -and $here) { $wasEnabled = $true; $days = $X.days }
        $had = $X.version; if (-not $wasEnabled) { Switch-Source $to $folder $days }
        $X.Adding = $true; $X.WasEnabled = $wasEnabled; $X.UntilNow = "$($X.UntilNow)"; $until = $X.UntilNow
        $X.Given = "$($to.path)"; $X.Created = $to.Created; $X.head = ''; $X.touched = ''
        if ("$($G.Days)") { $X.days = $G.Days }
        foreach ($one in $G.Gives) {   # what is agreed to now takes the place of what was before, but which version a folder has is known already
            $old = @($X.dir | Where-Object { $_.Path -eq $one.Path })[0]; if ("$($old.With)".StartsWith('~')) { continue }
            $with = if ($one.Was -eq 'add' -and $old.Was -eq 'add') { $old.With }
                elseif ($one.Was -ne 'all' -or $old.Was -notin $Holds) { $one.With } elseif ($old.Was -eq 'ok') { $X.version } else { $old.With }
            $X.dir = Set-Dir $X.dir (New-Dir $one.Was $with $one.Path)
        }
        if (-not ($X.id -and $X.Created) -and -not (Get-About -Known)) {
            if ($G.Code -eq 404) {
                if ($X.id) {
                    $X.id = ''
                    if (Get-About) {
                        throw "the repository that $($X.Skill) is from has the name $($X.repo) no longer: another one on $($X.host) has it now. Nothing was changed."
                    }
                    if ($G.Code -ne 404) { Stop-NoAnswer }
                }
                throw "there is no public repository $($X.repo) on $($X.host). Nothing was changed."
            }
            Stop-NoAnswer
        }
        # to be installed at once. If the skill is enabled already, the new folder gets what the others have, and what waits goes on waiting
        $G.Fresh = $G.Placing -and -not $wasEnabled -and ($G.Bring -or -not $G.FromThere)
        if (-not (Update-Knowledge)) { Stop-NoAnswer }
        if ($X.gone -or ($X.refused -and -not (Test-Skill $X.now))) { Stop-Unchanged (Get-NoneThere) }
        if (-not $X.dir) {
            if ($wasEnabled -and -not $X.Unasked) { $X.days = $days; Save-State }   # so that status does not call it up to date
            Stop-NoneThere
        }
        # of one that has been updated so far nobody has to be told that
        $G.Pin = if (-not $G.DaysBefore) {
            Get-Pin @($X.dir | Where-Object { $_.Was -in $Holds } | ForEach-Object { $_.Path }) -Of "$($to.host)/$($to.repo)", "$($X.host)/$($X.repo)"
        }
        if ($X.waiting -and ($G.Fresh -or $X.waiting -eq $had -or (Test-Due))) { $X.seen = 0 }   # had: it was installed before, from another folder
        # All that the network is needed for comes before anything is written down: so far a Ctrl+C changes nothing.
        Show-Busy "$($X.Skill): downloading the latest version"
        # what is left there of another skill is to be named
        $G.NotSure = @($X.dir | Where-Object { $_.Was -eq 'yes' -or $_.With.StartsWith('~') } | ForEach-Object { $_.Path })
        if (-not (Find-Bases) -and ($G.Placing -or -not @($X.dir | Where-Object { -not (Test-Unlooked $_) }))) { Stop-NoAnswer }
        $unfit = "$($X.refused)"; $late = ''; $got = @{}
        if ($X.dir -and $X.now -and (Test-Due)) { $got = Get-Ready $X.now $X.waiting_at $X.there; $late = $unfit = "$($X.refused)" }
        elseif ($X.version) { $X.refused = ''; $got = Get-Ready $X.file $X.version_at $X.path -New; $late = "$($X.refused)" }
        if ($G.Placing) {
            if ($null -eq $got) { Stop-NoAnswer }; $why = if ($late) { $late } elseif ($G.Fresh) { $unfit }
            if ($why) { throw "the latest version cannot be installed: $why. Nothing was changed." }
        }
        $X.refused = $unfit   # of the version that waits
        Show-Busy "$($X.Skill): enabling automatic updates"
        $X.task = $Task
        if (-not (Test-File $Self)) { throw 'the program was deleted meanwhile. Nothing was changed.' }
        if (-not (Test-File "$folder\SKILL.md")) {
            try { [IO.File]::Copy("$(@($X.dir | Where-Object { $_.Was -in $Holds + 'yes' } | ForEach-Object { $_.Path })[0])\SKILL.md", "$folder\SKILL.md") }
            catch { }
        }
        Suspend-Break; $held = $true
        Save-State -First
        try { Register-Task } catch {
            if ($on) {
                Write-Bytes "$folder\state.was" $Utf8.GetBytes(($G.StateWas -join "`n") + "`n"); Move-Over "$folder\state.was" "$folder\state"
                $sleeps = if (Test-Asleep $X.Skill) { " Its former task is disabled in the system's scheduler, or gone, so nothing is updated." }
                throw "the scheduler refused the task. $($X.Skill) stays as it was$(if ($until) { ", from $until" }).$sleeps"
            }
            Invoke-Patiently { [IO.File]::Delete("$folder\state") }; Unregister-Task $X.Skill; throw "the scheduler refused the task. Automatic updates of $($X.Skill) were not enabled." }
        if ($until) {   # an edited copy is known by this text; by that of the former source its copies would pass for edited ones of this one
            $copy = @($X.dir | Where-Object { $_.Was -in $Holds -and -not "$($_.With)".StartsWith('~') })[0]
            # None has it yet: Test-Targets asks the host then. But an edited copy that is still to go over is known by the former text alone (Test-Ours).
            $over = @($X.dir | Where-Object { "$($_.With)".StartsWith('~') })
            try {
                if ($copy) { [IO.File]::Copy("$($copy.Path)\SKILL.md", "$folder\SKILL.md", $true) }
                elseif (-not $over) { [IO.File]::Delete("$folder\SKILL.md") }
            } catch { }
        }
        Set-InPlace
        $G.Finished = Test-WasDone $X.Skill; Set-AllTold $X.Skill   # that was broken off before
        $G.ToDo = @($X.dir | ForEach-Object { New-Dir $_.Was $_.With $_.Path })
        if ($null -eq $got -or -not (Update-Copies) -or $X.Unasked) { $X.error = Get-WhyNot; Save-State }
        if (Test-AllWell) { $X.day = Get-Today; Save-State }
        foreach ($d in @($G.NotSure | Sort-Object -Unique)) { if (@($X.dir | Where-Object { $_.Path -eq $d -and $_.Was -eq 'ok' })) { Add-Superfluous $d } }
        $G.Odd += @(Get-AllUnlike)
        $G.AnyMoved = [bool]($G.Moved + @($G.ToldThen | Where-Object { $_.Skill -eq $X.Skill })); $G.Odd += @(Show-Moved)
    } finally { if ($held) { Resume-Break }; if ($locked) { Exit-Skill $folder } }
}
function Get-NoneThere {   # why there is no skill at the address in hand
    if ($X.gone) { "there is no such skill at $(Get-Label)$(if ($X.path) { ", folder $(Get-Shown $X.path)" }): $($X.gone)" }
    else { "the $(Get-FolderAt $X.path) at $(Get-Label) has no SKILL.md, so it is no skill" }
}
function Get-FolderAt($Path) { if ($Path) { "folder $(Get-Shown $Path)" } else { 'root of the repository' } }
# says what is there not as in the version. No host is asked: whether what nobody has looked at yet was edited, only the next check can tell. Sets NotAs, and
# ToMend if that check, or enable now, has something to do
function Get-Unlike($Folder) {
    if (-not (Test-IsCopy $Folder)) { return }
    $where = Get-Short $Folder
    if (Test-Path -LiteralPath "$Folder\.git") {
        # git itself is asked: it knows what it makes of a file when it puts it there, and what the person has committed
        $tells = if (Test-Git) { Test-HasVersion $Folder }
        if ($null -eq $tells) { $names = @((Get-WhatLies $Folder).Rows | ForEach-Object { $_.File }) }
        elseif (-not $tells) {
            $X.NotAs = $true; $X.ToMend = $true
            "In $where git has an earlier version than the installed one.$(if (-not $X.gone) { " The next check brings it up to date, or says here why it cannot. To do it now: $(Get-How enable $X.Skill)" })"; return
        } else {
            $has = Get-VersionIn $Folder 'HEAD'; $against = $X.version_at
            if ($has -eq $X.version) { $against = 'HEAD' }
            elseif ($has -eq $X.waiting -or ((Test-GoesOn $Folder) -and -not (Test-OwnCommits $Folder))) {   # the author's, too; perhaps one that was withdrawn
                $against = 'HEAD'; $X.NotAs = $true
                "In $where git has a later version than the installed one$(if ($has -eq $X.waiting) { ', for something else has put it there' }). It stays until the next version is installed."
            }
            $names = @(@(Get-GitLines $Folder "diff --name-only --diff-filter=a $against") + @(Get-PassedOver $Folder | Where-Object {
                (Test-Path -LiteralPath (Join-File $Folder $_)) -and -not (Test-SameAs $Folder $against $_)
            }) | Where-Object { $_ } | Sort-Object -Unique)
        }
        if ($names) {
            $X.NotAs = $true
            "In $where these files are not as in the installed version: $(Get-FirstTen $names)$(if ($null -ne $tells) { Get-ByFilter }). This folder belongs to git, so they stay as they are."
        }; return
    }
    $lies = Get-WhatLies $Folder; if ($lies.Fit -eq $X.version -and -not $lies.Rows) { return }
    $X.NotAs = $true; $named = { param($Kinds) Get-FirstTen @(Get-Lying $lies $Kinds | ForEach-Object { $_.File }) }
    if (-not $X.waiting) { foreach ($e in Get-Lying $lies 'later') { $e.Kind = 'old' } }   # it was withdrawn
    elseif ($lies.Fit[0] -eq '+') { $lies.Rows = Get-Lying $lies 'later', 'edit', 'strange' }   # what that version does not have is not missing
    if (Get-Lying $lies 'later') {
        "In $where these files are from a later version than the installed one, for something else has put them there: $(& $named 'later'). They stay as they are until the next version is installed."
    }
    if (Get-Lying $lies 'bad') { $X.ToMend = $true; "In $where these files are missing or empty: $(& $named 'bad').$(if (-not $X.gone) { " To have them again: $(Get-How enable $X.Skill)" })" }
    if (Get-Lying $lies 'edit') {
        $page = $X.Clone(); $page.path = $X.there
        "In $where these files are not as the author has them, edited or damaged: $(& $named 'edit').$(if (-not $X.gone) { " They stay until the author changes them; to have the author's now: $(Get-How install (Get-Page $page) @(Get-ProgramsWith $Folder)[0])" })"
    }
    if (Get-Lying $lies 'old', 'strange') {
        $X.ToMend = $true
        "In $where these files are not as in the installed version: $(& $named 'old', 'strange').$(if (-not $X.gone) { " The next check brings those up to date that are only of another version, but for what is larger than 1 MB; what was edited stays. To check all of them now: $(Get-How enable $X.Skill)" })"
    }
}
# the same for every folder of the skill in hand that is not waiting for anything. Whoever asks Get-Outcome or Get-Standing afterwards gets an answer that fits
function Get-AllUnlike { $X.NotAs = $false; $X.ToMend = $false; foreach ($d in $X.dir) { if ($d.Was -eq 'ok') { Get-Unlike $d.Path } } }
function Get-FirstTen($Names, [switch]$Ours) {   # Ours: those of programs, which are not somebody else's words
    $more = @($Names).Count - 10; $first = @($Names | Select-Object -First 10 | ForEach-Object { if ($Ours) { $_ } else { Get-Shown $_ } })
    "$($first -join ', ')$(if ($more -gt 0) { " and $more more" })"
}
function Get-ProgramsWith($Folders) {   # the names of the programs whose copies of the skill lie, or lay, in these folders
    if (-not @($Folders).Count) { return }
    @(@{ Name = $Universal; Folder = $Common }) + @(Get-Programs) | Where-Object {
        if (-not $_.Folder -or -not (Test-Folder ([IO.Path]::GetDirectoryName($_.Folder)))) { return $false }
        $at = "$(Get-RealPath $_.Folder)\$($X.Skill)"; $at -in $Folders -or ((Test-LinkAt $at) -and (Get-RealPath $at) -in $Folders)
    } | ForEach-Object { $_.Name } | Select-Object -Unique
}
function Get-Outcome {   # what a person wants to know about a skill, in a line
    if ((Test-Folder $X.Folder) -and -not (Test-Writable $X.Folder)) { "nothing is updated: this program cannot write to $(Get-Short $X.Folder)" }
    elseif ($X.gone) { "$($X.gone); your copies stay as they are" }
    elseif (Test-Asleep $X.Skill) { "nothing is updated until it is enabled again$(if (-not $G.Asking) { ": $(Get-How enable $X.Skill)" })" }
    elseif (@($X.wrong | Where-Object { $_.Word -eq 'self' })) {   # first what nobody else will put right
        "not finished: $(Get-Reasons 'self')$(if (Get-Reasons 'again') { ". Will be tried again by itself: $(Get-Reasons 'again')" })"
    }
    elseif (-not (Test-AllWell)) { "not finished, it will be tried again by itself: $(if ($X.error) { $X.error } else { Get-Reasons 'again' })" }
    elseif ($X.missing -and -not $X.other -and (Get-Copy $X.Skill)) { 'it was in no folder for a while and is there again; the next daily check looks at it' }
    elseif ($X.missing -or (Test-NoneLeft)) { "$(if ($X.other) { 'none of its copies can be updated' } else { 'it is in no folder' }) now; after a month its updates are disabled by themselves" }
    elseif ($X.waiting -and ($X.refused -or "$($X.seen)" -ne '0')) { Get-WhatWaits }
    elseif ($X.waiting -or (Get-Unfinished)) { 'not finished, it will be tried again by itself: it was broken off' }
    elseif ($X.NotAs) { 'not all its files are as in the latest version' }
    else { 'up to date' }
}
# Is a copy in the state still one? Somebody may have taken the skill away since the last check: the next one forgets it. Without a SKILL.md it is none,
# unless an update was broken off there: our list tells that, in a clone git does
function Test-IsCopy($Folder) {
    (Test-File "$Folder\SKILL.md") -or (& { try { [bool](Get-Planned $Folder) } catch { $true } }) -or (Test-Begun $Folder)
}
function Test-NoneLeft { $X.dir -and -not (Get-Unfinished) -and -not @($X.dir | Where-Object { Test-IsCopy $_.Path }) }
function Get-WhatWaits {   # how it stands with the version that waits, be it of a skill or of the program itself
    if ($X.refused) { "the latest version cannot be installed: $($X.refused); waiting for the next one" }
    elseif ((Get-Now) -ge (Get-WaitEnd)) { 'a new version has waited long enough and comes at the next check' }
    else { "a new version waits until $(Get-Text (Get-WaitEnd) 'yyyy-MM-dd HH:mm')" }
}
# the same as a sentence
function Get-Standing {
    $o = Get-Outcome; "$(Get-Capital $(if ($o -eq 'up to date') { 'the latest version is installed' } else { $o }))."
}
function Set-InPlace {   # the first skill is enabled: the program stays, and gets its name. What was done for that, into $G.NewName
    $first = Test-Folder "$Itself\fresh"; $it = if ($first) { 'it' } else { 'this program' }
    if ($first) { $G.NewName = "This program is installed now, in $(Get-Short $Root): once a day it looks for new versions, by a task in the system's scheduler for each skill." }
    Remove-Folder "$Itself\fresh"
    $new = Write-Starters $Bin
    # The PATH that new windows get. What only this process has may come from a profile of PowerShell, which cmd does not read.
    $old = Get-UserPath; $all = "$((Get-ItemProperty $MachineKey -ErrorAction SilentlyContinue).Path);$old"   # in this order
    if (-not $new) { return }   # only with new starters: whoever takes the entry out does not get it back
    $called = Get-NameIn $all
    if ($called.Theirs) {
        if ($first) { $G.NewName += " It cannot be called by its name, for something else is there under it: $(Get-Short $called.Theirs)." }
        return
    }
    $where = $Bin; $did = ''
    if (-not (Test-InPath $all $Bin)) {
        if (Test-InPath $all $HomeBin) { try { [void](Write-Starters $HomeBin); $where = $HomeBin } catch { } }
        if ($where -eq $Bin) {
            Set-UserPath $(if ($old) { $old.TrimEnd(';') + ";$PathEntry" } else { $PathEntry })
            $did = "the folder $(Get-Short $Bin) was added to the PATH variable of your account."
        }
    }
    if (-not $did) { $did = "two small starters were put into $(Get-Short $where)." }
    # does this window know the name already?
    $G.NameIn = @{}
    $called = if ((Get-How) -eq $Name) { "$(Get-Capital $it) is called" } else { "In a new terminal window $it is called" }
    $G.NewName = "$(if ($first) { "$($G.NewName) " })$called by its name, $($Name): for that $did"
}
function Write-NewName {   # said once, when the first skill has been enabled; and of the repositories of Add-GitShows
    Write-Out $G.GitShows; $G.GitShows = @(); if ($G.NewName) { Write-Out $G.NewName }; $G.NewName = ''
}
# A skill that is new in a folder within a repository of the person's: what an update changes there git shows as a change. Into $G.GitShows, a line for each
# repository. Not where git is told to pass the folder over
function Add-GitShows {
    $were = @($G.StateWas -cmatch '^dir ' -replace '^dir \S* \S* ')
    foreach ($d in $X.dir | Where-Object { $_.Was -ne 'out' -and $_.Path -notin $were }) {
        $top = if (-not (Test-Path -LiteralPath "$($d.Path)\.git")) { Get-GitTop $d.Path }; if (-not $top) { continue }
        if ((Test-Git) -and -not (Invoke-Git $top "check-ignore -q $(Join-Arguments "$($d.Path)\SKILL.md")").Code) { continue }
        $line = "Updates will change files in the git repository $(Get-Short $top), and git will show them as changed."
        if ($line -notin $G.GitShows) { $G.GitShows += $line }
    }
}
# the text of ours; if it is ever changed, Test-Starter has to know the earlier one too, and $Task to go up. "(goto)" ends the file before the program
# starts, so it may be deleted meanwhile. Both name the home folder: where they lie themselves cmd does not know if their name was typed in quotes, and
# Git Bash follows a link before it goes up
function Get-Starter($File) {
    if ($File -like '*.cmd') {
        return "@(goto) 2>nul & `"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe`" -NoProfile -ExecutionPolicy $Policy -File `"%USERPROFILE%\.$Name\.program\$Name.ps1`" %*`r`n"
    }
    (@('#!/bin/sh'
        # Windows's PATH is seen there too
        'command -v cygpath >/dev/null || { echo "NAME: this one is for Windows. In WSL install the one for Linux." >&2; exit 1; }'
        'exec "$SYSTEMROOT/System32/WindowsPowerShell/v1.0/powershell.exe" -NoProfile -ExecutionPolicy POLICY -File "$(cygpath -w "$USERPROFILE/.NAME/.program/NAME.ps1")" "$@"'
        '') -join "`n").Replace('NAME', $Name).Replace('POLICY', $Policy)
}
function Write-Starters($Folder) {   # both or none; $true if there is a new one
    [void][IO.Directory]::CreateDirectory($Folder); $made = @()
    try {
        foreach ($f in "$Folder\$Name.cmd", "$Folder\$Name") { if (-not (Test-File $f)) { $made += $f; [IO.File]::WriteAllText($f, (Get-Starter $f)) } }
    } catch { foreach ($f in $made) { try { [IO.File]::Delete($f) } catch { } }; throw }
    [bool]$made
}
# is it one of ours? One that a person has written or changed is theirs. Those up to 0.8.1 have Bypass everywhere, and mostly go by their own place
function Test-Starter($File) {
    try { $now = [IO.File]::ReadAllText($File) -creplace '(?<= -ExecutionPolicy )(Bypass|RemoteSigned) ', "$Policy " } catch { return $false }
    foreach ($place in "%~dp0..\..\.$Name\", '%~dp0..\') { $now = $now.Replace("`"$place.program\", "`"%USERPROFILE%\.$Name\.program\") }
    $now.Replace('$(dirname "$0")/..', "`$USERPROFILE/.$Name") -ceq (Get-Starter $File)
}
# Ours that are there get the present text. A missing one stays so: whoever has taken it away does not get it back. One that is in use stays as it
# is: it works too
function Update-Starters {
    foreach ($f in $Bin, $HomeBin | ForEach-Object { "$_\$Name.cmd", "$_\$Name" }) {
        try {
            if (-not (Test-Starter $f) -or [IO.File]::ReadAllText($f) -ceq (Get-Starter $f)) { continue }
            # not beside it: what a start that is killed leaves there would look like somebody else's
            Write-Bytes "$Itself\starter.$PID" $Utf8.GetBytes((Get-Starter $f)); Move-Over "$Itself\starter.$PID" $f
        } catch { try { Invoke-Patiently { [IO.File]::Delete("$Itself\starter.$PID") } } catch { } }   # no fault of a starter may stop what makes the task
    }
}
function Get-PathFolder($Entry) {   # with variables, quotes, slashes of the other kind and one at the end
    [Environment]::ExpandEnvironmentVariables($Entry).Trim(' "').Replace('/', '\').TrimEnd('\')
}
function Test-InPath($Paths, $Folder) { @("$Paths" -split ';' | ForEach-Object { Get-PathFolder $_ }) -contains $Folder }
# What does our name start where PATH is this? Nothing if it starts nothing; else Theirs is the file, if that is somebody else's
function Get-NameIn($Paths) {
    if (-not $G.NameIn.ContainsKey("$Paths")) { $G.NameIn["$Paths"] = Find-NameIn $Paths }   # a command may be shown many times
    $G.NameIn["$Paths"]
}
function Find-NameIn($Paths) {
    foreach ($p in "$Paths" -split ';') {
        $folder = Get-PathFolder $p
        if (-not $folder -or -not (Test-Folder $folder)) { continue }
        $there = @('', '.ps1' + "$env:PATHEXT".ToLowerInvariant() -split ';' | ForEach-Object { "$folder\$Name$_" } | Where-Object { Test-File $_ })
        if ($there) { return @{ Theirs = $there | Where-Object { -not (Test-Starter $_) } | Select-Object -First 1 } }
    }
}
function Get-UserPath { "$((Get-Item $EnvKey -ErrorAction SilentlyContinue | ForEach-Object { $_.GetValue('Path', '', 'DoNotExpandEnvironmentNames') }))" }
function Set-UserPath($Value) {
    if (-not (Test-Path $EnvKey)) { [void](New-Item $EnvKey -Force) }
    if ($Value) { Set-ItemProperty $EnvKey Path $Value -Type ExpandString } else { Remove-ItemProperty $EnvKey Path }
    [Environment]::SetEnvironmentVariable("$Name-none", $null, 'User')   # tells the running programs that something has changed
}
function Get-Enabled {
    if (Test-Folder $Root) {
        foreach ($d in [IO.Directory]::GetDirectories($Root)) { if (Test-File "$d\state") { $n = [IO.Path]::GetFileName($d); if ($n -ne '.program') { $n } } }
    }
}

# is the repository there and open? Sets Branch too. $false: says in $G.Wrong why not, and in $G.Kind, by which Select-Source knows what
# helps: later, look, folder or other
function Test-Reach {
    if (Get-Refs) { return $true }
    if ($G.Code -in 401, 404) { Set-Wrongness look "the repository $(Get-Label) was not found, or it is closed" } else { Set-Wrongness later (Get-WhyNot) }
}
function Set-PathOfRef {   # the folder that the address names, into path. $false: it cannot be followed, says in $G.Wrong why
    $r = "$($X.Ref)/"
    if ($r.StartsWith("$($X.Branch)/", 'Ordinal')) { $r = $r.Substring($X.Branch.Length) } elseif ($r.StartsWith('HEAD/', 'Ordinal')) { $r = $r.Substring(4) }
    else { $G.Wrong = "this address is of another branch or of one commit, and only the main branch, $(Get-Shown $X.Branch), is followed"; return $false }
    $X.path = ($r.TrimEnd('/') -creplace '/SKILL\.md$').Trim('/')
    $true
}
function Set-Wrongness($Kind, $Why) { $G.Kind = if ($Kind -eq 'later' -and $G.Cannot) { 'other' } else { $Kind }; $G.Wrong = $Why; $false }   # later: no help
function Get-TooMany { "$(Get-Label) has too many files to look through: give the address of the skill's own folder" }
function Get-FoldersIn($List) { @($List | Where-Object { $_.File -cmatch '^(?:(.*)/)?SKILL\.md$' } | ForEach-Object { "$($Matches[1])" }) }   # those of skills
function Stop-Unchanged($Why) { throw "$Why. Nothing was changed." }
function Stop-NotInstalled($Skill, $Address, $Into) {
    throw "$Skill is in no folder of a known program. Nothing was changed. To install it and enable its automatic updates: $(Get-HowAgain install $Address @Into)"
}
# as its folder has it
function Get-WrittenName($Skill) {
    $at = Get-Folders | ForEach-Object { "$_\$Skill" } | Where-Object { Test-File "$_\SKILL.md" } | Select-Object -First 1
    [IO.Path]::GetFileName((Get-Item -LiteralPath $at).FullName)
}
function Find-OtherName($Now) {   # a skill may be installed under another name than its folder has: looks for the same file, now or ever. Sets Skill
    foreach ($s in Get-Skills) {
        if (-not (Test-Name $s)) { continue }
        $X.Skill = $s; $h = @(Get-TextsAt $s)
        if (@($Now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h }) -or (Find-Proof $h)) { return $true }
    }
    $X.Skill = ''; $false
}
# the skill in hand at an address that a person has pasted: this very one, by what is in it, then by its name, and never another. Sets path.
# $false: says in $G.Wrong and $G.Kind why not
function Find-Given {
    $G.Kind = 'other'; if (-not (Test-Reach)) { return $false }
    $in = ''; if ($X.Ref) { if (-not (Set-PathOfRef)) { return $false }; $in = $X.path }
    $all = Get-Moment ''
    if ($null -eq $all) {
        if (-not $G.Cut) { return Set-Wrongness later (Get-WhyNot) } elseif (-not $in) { return Set-Wrongness folder (Get-TooMany) }
        $all = Get-List 'HEAD' $in
        if ($null -eq $all) { if ($G.Cut) { return Set-Wrongness folder (Get-TooMany) } else { return Set-Wrongness later (Get-WhyNot) } }
        $all = @($all | ForEach-Object { @{ Mode = $_.Mode; Hash = $_.Hash; File = "$in/$($_.File)" } })
    } elseif (-not $all.Count) { return Set-Wrongness later (Get-WhyNot) }
    $G.Wrong = "$(Get-Label)$(if ($in) { ", folder $(Get-Shown $in)," }) has no skill $($X.Skill)"
    if ($in) { $all = @($all | Where-Object { $_.File.StartsWith("$in/", 'Ordinal') }) }
    $wanted = @(Get-TextsAt $X.Skill)
    $rows = @(Get-Ranked $all $wanted)
    if (-not $rows) {   # the address of before it was moved
        if (-not $in) { return $false }
        $X.there = $in; $now = Find-Moved; if ($null -eq $now) { return Set-Wrongness later (Get-WhyNot) }
        if ($now) { $X.path = $X.there; $X.there = '' }
        return [bool]$now
    }
    $best = $rows[0].Rank; $X.path = $rows[0].Folder
    if ($best -lt 3) { return $true }
    $both = @(Get-Equals $rows); $top = @()
    # Beside a folder of its name there may be the skill at the root, for the repository may have another name.
    if ($best -eq 3 -and @($rows | Where-Object { $_.Rank -eq 4 -and -not $_.Folder })) { $top = @('') }
    if ($best -eq 3) { if ($in -cin $both) { $X.path = $in }; if ($X.path -ceq $in -or ($both.Count -eq 1 -and -not $top.Count)) { return $true } }
    # Which of them has ever had this text?
    if ($best -eq 3 -or $both.Count -le 5) {
        foreach ($d in @($both | Select-Object -First 5) + $top) {
            $X.path = $d; $proof = Find-Proof $wanted
            if ($null -eq $proof) { return Set-Wrongness later (Get-WhyNot) } elseif ($proof) { return $true }
        }
    }
    if ($best -eq 4) {   # the folder may have another name than the skill
        $both = Find-ByName $all; if ($null -eq $both) { return Set-Wrongness later (Get-WhyNot) }
        if (-not $both.Count) { return $false }
    }
    if ($both.Count -gt 1) {
        return Set-Wrongness folder "$(Get-Label) has $($X.Skill) in several folders: $(@($both | ForEach-Object { Get-Shown $_ }) -join ', '). Paste the address of one of them"
    }
    $X.path = $both[0]; $true
}
function New-Skill($Skill) { [void](Read-State (Join-Path $Root '.none')); $X.Skill = $Skill; $G.Fresh = $false }
# the skill in hand is taken without one: nothing gives way
function Clear-Address {
    $G.Replacing = $false; $G.Repair = $false; $G.FromThere = $false; $G.Everywhere = $false; $G.Placing = $false
    $G.Bring = $false; $G.Latest = $null; foreach ($k in 'Into', 'NamedFor', 'Gives', 'WasThere', 'Notes', 'Odd', 'Former', 'GaveWay', 'ToDo') { $G[$k] = @() }
}
function Start-Skill($Skill) { New-Skill $Skill; Clear-Address }
function Test-Enabled($Skill) { $f = "$Root\$Skill\state"; (Test-File $f) -and (& { try { Test-Whole @(Read-Lines $f) } catch { $true } }) }
function Enable-One($What) {   # an address or a name
    Start-Skill ''
    if ($What -match '://') {
        Read-Address $What; foreach ($s in @(Get-Enabled)) { Resume-Skill $s }   # a folder that was broken off is not found by its name
        Set-NewName   # the address only says which source is meant: nothing gives way
    }
    else {
        if (-not (Test-Name $What)) { Stop-Unchanged "$What is neither the name of a skill nor an address, which begins with https://" }
        $skill = @(Get-Skills | Where-Object { $_ -eq $What })[0]
        if (-not $skill) {   # broken off half way it has no SKILL.md
            Resume-Skill $What; $skill = @(Get-Skills | Where-Object { $_ -eq $What })[0]
            if (-not $skill -and (Test-Enabled $What) -and (Read-State "$Root\$What") -and @($X.dir | Where-Object { $_.Was -in $ToCome })) { $skill = $What }
        }
        if (-not $skill) {
            if ((Test-Enabled $What) -and (Lock-Folder "$Root\$What")) {   # so that status does not call it up to date
                try {
                    [void](Read-State "$Root\$What"); $X.dir = @()
                    if (-not $X.missing) { $X.missing = "$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" }; try { Save-State } catch { }
                } finally { Exit-Skill "$Root\$What" }
            }
            Stop-NotInstalled $What '<address of its page>' @()
        }
        Start-Skill $skill
        if (Test-Enabled $skill) { [void](Read-State "$Root\$skill") }
        else {
            $found = Find-Source
            if ($null -eq $found) {
                $more = @(Get-ProvedAnyway); if ($more) { throw "$(Get-WhyNot).`r`n$($more -join "`r`n")`r`nNothing was changed." }
                Stop-Unchanged (Get-WhyNot)
            }
            if (-not $found) {
                $left = Get-WhyLeft $false; throw "$(if ($left) { "$left " } else { "$((Get-Unknown) -join "`r`n")`r`n" })Nothing was changed."
            }
        }
    }
    Enable-Skill; Write-Result; Assert-NotBroken; Write-Out @(Get-DoneBefore)
    if (-not (Test-AllWell) -and -not @($X.dir | Where-Object { $_.Was -eq 'ok' })) { $G.Exit = 1 }   # as with install
    else { Write-Out "To see how it goes: $(Get-How status)" }
    Write-NewName
}
function Get-SourceInFull($Of = $X) { "$(Get-Label $Of)$(if ($Of.path) { ", folder $(Get-Shown $Of.path)" })" }
$FoundLater = "A copy that somebody puts into another program's folder is found at the next daily check, and updated from then on."
# What this command has done with the skill in hand: a short sentence for each thing, and only for what has been done. The one place for these words: every
# command and the dialogue, one skill and many (Many). Two commands that have done different things never get the same answer
function Get-WhatHappened([switch]$Many) {
    $ends = @{ installed = @(); over = @(); brought = @(); found = @(); mended = @() }; $waits = $false
    $known = @($G.StateWas | Where-Object { $_ -cmatch '^dir \S+ \S+ (.+)$' } | ForEach-Object { $Matches[1] })
    $stateHere = @(if (-not $X.UntilNow) { $G.StateWas })   # what was written down of this very source
    $ok = @($X.dir | Where-Object { $_.Was -eq 'ok' } | ForEach-Object { $_.Path })
    foreach ($d in $G.ToDo) {
        if ($d.Path -notin $ok) {   # what was agreed to by this command and has to wait
            if ($d.Was -in $ToCome + $Agreed -and "dir $($d.Was) $($d.With) $($d.Path)" -notin $G.StateWas) { $waits = $true }; continue
        }
        if ($d.Was -in $Giving) { continue }   # Show-Moved and Get-LinksGone say it
        $k = if ($d.Was -eq 'add') { 'installed' } elseif ("$($d.With)".StartsWith('~')) { 'over' }
        # somebody has copied it there since the last check
        elseif ($d.Path -notin $G.Did) { if (-not $X.WasEnabled -or $d.Path -in $known) { continue }; 'found' }
        # one that was not written down as up to date may have had files of another version, whatever its SKILL.md says
        elseif ($d.With -eq $X.version -and "dir ok - $($d.Path)" -in $stateHere -and -not (Test-Path -LiteralPath "$($d.Path)\.git")) { 'mended' }
        else { 'brought' }
        $ends[$k] += $d.Path
    }
    Set-AllTold $X.Skill; foreach ($k in @($ends.Keys)) { $ends[$k] = @(Get-ProgramsWith $ends[$k]) -join ', ' }
    $s = @(if ($G.Finished) { 'What had been broken off is finished.' }
        if ($ends.installed) { "Installed into: $($ends.installed)." }
        if ($ends.over) { "Replaced in $($ends.over): the skill from $(if ($X.UntilNow) { $X.UntilNow } else { 'another source' })." }
        if ($ends.brought) { "Brought to the latest version$(if ($X.waiting) { ' that has waited long enough' }): $($ends.brought)." }
        if ($ends.found) { "Found there since the last check, and updated from now on: $($ends.found)." }
        if ($ends.mended) { "The author's files were put back where they were missing or changed: $($ends.mended)." }
        if ($G.DaysBefore -and $G.DaysBefore -ne "$($X.days)") { "New versions wait $($X.days) $(Get-DayWord) now, until now it was $($G.DaysBefore)." })
    $from = Get-Label; if ("$($X.UntilNow)".StartsWith("$from,", 'OrdinalIgnoreCase')) { $from = Get-SourceInFull }   # another folder of the same repository
    $from = "$from$(if ($X.there -ne $X.Given) { ", now in $(if (-not $X.there) { 'the ' })$(Get-FolderAt $X.there)" })"
    $nothing = $false
    if ($X.UntilNow) { $s = @("It is updated from $from now, and no more from $($X.UntilNow).") + $s }
    elseif (-not $X.WasEnabled) {
        $s = @("Automatic updates are enabled now, from $from."; if ($G.Pin) { "$(Get-Capital (Get-PinTold $G.Pin)); from now on it gets new versions." }) + $s
    }
    elseif ($G.Woken) { $s = @("Automatic updates are enabled again, from $($from): their task had been disabled in the system's scheduler, or was gone.") + $s }
    elseif (-not $s -and -not $G.AnyMoved -and -not $waits -and -not $G.Did -and -not @($G.WasThere | Where-Object { $_.Led })) {
        $nothing = $true; $s = @("Nothing was changed: automatic updates had been enabled before, from $from.")
    } else { $s += "Automatic updates had been enabled before, from $from." }
    if (-not $nothing) {
        $G.Something = $true; if ((Test-AllWell) -and -not ($X.gone -or $X.refused -or $Many)) { $s = @('Done.') + $s }
    }
    "$($s -join ' ')$(if (-not $ends.brought -or (Get-Outcome) -ne 'up to date') { Get-StandingToo })"
}
# the whole answer about the skill in hand. Many: it is one of many. What was only there to be chosen is not said to a person
function Write-Answer([switch]$Many) {
    $in = if ($Many) { '    ' }; Find-WhereTheyLie $X.Skill; Write-Out (Get-Rows $X.Skill), "$in$(Get-WhatHappened -Many:$Many)"
    $more = @(Get-Change) + @(Get-ToCome) + @(Get-LinksGone) + @(Get-StillThere) + @(Get-Deeper) + $G.Notes + $G.Odd + @(if (-not $G.Asking) { Get-LeftAlone })
    Write-Out @($more | Where-Object { $_ } | ForEach-Object { "$in$_" }); Add-GitShows
}
# Some programs look for skills one folder deeper too. Where this command has put the skill and one of its name lies there already, a person has to know;
# nobody else looks there
function Get-Deeper {
    foreach ($one in $G.Gives | Where-Object { $_.Was -ne 'all' }) {   # all: it was there before
        if (-not (Test-File "$($one.Path)\SKILL.md") -or -not @($X.dir | Where-Object { $_.Path -eq $one.Path -and $_.Was -in $Holds })) { continue }
        foreach ($d in [IO.Directory]::GetDirectories([IO.Path]::GetDirectoryName($one.Path))) {
            $n = [IO.Path]::GetFileName($d); if ($n -eq '.git' -or $n -like ".$Name*" -or $n -eq $X.Skill) { continue }   # within the skill: its author's
            if (-not (Test-File "$d\$($X.Skill)\SKILL.md")) { continue }
            "A skill of this name lies one folder deeper too, in $(Get-Short "$d\$($X.Skill)"). A program that looks there as well may show it twice or refuse both, so one of the two should go."
        }
    }
}
function Test-WentThere {   # $false: it was to go into other programs and is in none of them, nor will it be as soon as its version has waited
    -not $G.NamedFor -or @(Get-Placed).Count -gt 0 -or
        [bool]($X.waiting -and -not $X.refused -and (Test-AllWell) -and @($X.dir | Where-Object { $_.Was -ne 'ok' }))
}
function Write-Result {   # what enable says
    Write-Answer
    # No agent may take this for something that is still to be done.
    $names = @(Get-Lacking $X.Skill); $page = $X.Clone(); $page.path = $X.there
    $names = @(Get-Installable | Where-Object { $_.Name -in $names -and -not (Test-There "$($_.Folder)\$($X.Skill)") } | ForEach-Object { $_.Name })
    if ($names) {
        Write-Out "These have a folder here, but not this skill: $($names -join ', '). Only if it is wanted there too: $(Get-How install (Get-Page $page) @names)"
    }
    Write-Out $FoundLater
}
function Get-Lacking($Skills) {   # of the programs that install offers here those that do not have all these skills, by $G.Lie
    foreach ($p in Get-Installable) {
        if (-not (Test-Here $p.Folder)) { continue }
        foreach ($s in $Skills) { if ($p.Name -notin @($G.Lie[$s] | ForEach-Object { $_.Program })) { $p.Name; break } }
    }
}
function Get-ToCome {   # the programs that get it only with the version that waits, for the others have none either that they could get
    if (-not $X.waiting -or $X.version) { return }
    $names = @(Get-ProgramsWith @($X.dir | Where-Object { $_.Was -in $ToCome } | ForEach-Object { $_.Path }))
    if ($names) { "As soon as its version has waited, it comes to these too: $($names -join ', ')." }
}
# why is a clone left alone for what is only there? Nothing if it is not. One of something else is only another skill
function Get-HeldByGit($Folder) {
    if ((Test-Path -LiteralPath "$Folder\.git") -and ($G.Replacing -or -not (Test-Git) -or @(Get-RemotesThere $Folder))) { Get-Unsent $Folder }
}
# what lies under the name of the skill in hand and is not it. Held: only what nobody can choose in the question about programs, which says the rest to a person
function Get-LeftAlone([switch]$Held) {
    foreach ($o in $X.other) {
        if ($X.UntilNow -and $o.Path -in $G.Former) { continue }   # that has been said (Get-Change)
        if (Get-WhyApart $o.Was) { if (-not $Held -or $o.Was -ne 'link') { "Left alone: $(Get-Short $o.Path), $(Get-WhyApart $o.Was)." }; continue }
        $why = Get-HeldByGit $o.Path
        if ($why) { "Left alone: $(Get-Short $o.Path). $(Get-Capital $why)." } elseif (-not $Held) { "Left alone: $(Get-Short $o.Path), $Another." }
    }
}

# ---- Installing a new skill ----
function Install-Skill {   # install: the address is $target, the names of programs $programs
    Start-Skill ''; $G.Replacing = $true; $G.Repair = $true; $G.Bring = $true   # whatever is in the folders of the programs named gives way
    $G.Meant = @(Find-Programs $programs)
    $none = @($G.Meant | Where-Object { $_ -like '`? *' } | ForEach-Object { $_.Substring(2) })
    if ($none) { throw "there is no program $($none -join ', '). $(Get-OnThisComputer)`r`nNothing was changed." }
    if ($forAll) { $G.Meant += @(Get-Installable | ForEach-Object { $_.Name }); $G.Everywhere = $true }
    Read-Address $target
    Show-Busy 'Checking the address'; Set-NewName; Resume-Skill $X.Skill
    if ($X.NoSkillNow) {   # before anybody is asked for programs
        $why = Get-Deleted; if ($null -eq $why) { Stop-Unchanged (Get-WhyNot) } elseif ($why) { Stop-Unchanged $why }
    }
    if ($G.Meant) {
        Set-Targets; if (-not (Test-Targets)) { Stop-Unchanged (Get-WhyNot) }
        if (-not $G.Free) { Write-Out -Bad $G.Taken; Stop-Unchanged "$($X.Skill) was not installed" }
    } elseif ($G.Asking) {
        if ((Read-Where) -eq 'back') { Write-Out (@('Nothing was changed.') + @(Get-DoneBefore)); return }
    } else {
        switch (Test-Choice) {
            'silent' { Stop-Unchanged (Get-WhyNot) }
            'none' {
                Write-Out -Bad $G.Lines; if (-not $G.HasIt) { throw "$NoOther Nothing was changed." }
                throw "$NoOther Nothing was changed.$(if (-not (Test-EnabledFromHere)) { " To enable its automatic updates: $(Get-HowAgain enable (Get-AsGiven))" })"
            }
        }
        throw "where to install $($X.Skill)? Name the programs in the command, or start it in a terminal. $(Get-OnThisComputer)`r`nFor example: $(Get-ForExample)`r`nTo install it into all of them write --for-all in place of the names. Nothing was changed."
    }
    if ($G.Asking) { if (-not (Start-Updates 'Write-One')) { $G.Exit = 1 } }
    else { Enable-Skill; $well = Write-One; Assert-NotBroken; if ($well) { Write-Out "To see how it goes: $(Get-How status)" } else { $G.Exit = 1 } }
    Write-NewName
}
$NoOther = 'There is no other program into which it could go.'
$OnlyHome = 'Only the folders in your home folder are looked at, not those of single projects.'
function Get-OnThisComputer {   # by $G.Offered, if the skill is known already
    $rows = @(if ($G.Offered) { $G.Offered } else { Get-Installable })
    $wide = @($rows | ForEach-Object { $_.Name.Length } | Sort-Object)[-1] + 2
    (@($G.Lines) + 'These programs have a folder on this computer:' + @($rows | ForEach-Object {
        $what = Get-RowText $_; if ($what) { "  $($_.Name.PadRight($wide)) $what" } else { "  $($_.Name)" }
    }) -ne $null) -join "`r`n"
}
function Get-RowText($P) { @(@($P.Remark; if ($P.Name -eq $Universal) { Get-WhatUniversalIs }) -ne $null) -join '; ' }
function Get-WhatUniversalIs { "the folder ~\$($Shared -replace '/', '\'): Codex, Cline and dozens of other programs read it" }
# of these programs some for a command, in the order that teaches how to write them: one word after Universal, so that it does not read as a part of the
# next name; then the last one with a blank in its name
function Get-Example($Names) {
    $Names | Where-Object { $_ -eq $Universal }; $rest = @($Names | Where-Object { $_ -ne $Universal })
    $rest | Where-Object { $_ -notlike '* *' } | Select-Object -First 1; $rest | Where-Object { $_ -like '* *' } | Select-Object -Last 1
}
function Get-ForExample {   # the command for the skill in hand. Whoever copies it as it is must not lose anything by it: only programs that have nothing there
    $some = @(Get-Example @($G.Offered | Where-Object { -not $_.Remark } | ForEach-Object { $_.Name })); if (-not $some) { $some = @('<programs>') }
    Get-HowAgain install (Get-AsGiven) @some
}
function Set-NewName {   # the skill at the address, by one way for enable and install: sets path and Skill. What may have to wait is not looked at
    if (-not (Test-Reach)) { Stop-Unchanged $G.Wrong }
    $X.path = ''; if ($X.Ref -and -not (Set-PathOfRef)) { Stop-Unchanged $G.Wrong }
    $now = Get-List 'HEAD' $X.path
    if ($null -eq $now) { Stop-Unchanged $(if ($G.Cut) { Get-TooMany } else { Get-WhyNot }) }
    if (-not (Test-Skill $now)) {   # the address of before it was moved
        $s = Get-EnabledFrom; if ($null -eq $s) { Stop-Unchanged (Get-WhyNot) }; if ($s) { $X.Skill = $s; $X.NoSkillNow = $true; return }
        if (Test-ByFolder $now) { return }
    }
    if (-not $now.Count) {
        $X.there = $X.path; $X.Skill = "$(($X.path -split '/')[-1])"; $now = if (Test-Name $X.Skill) { Find-Moved } else { $false }
        if ($null -eq $now) { Stop-Unchanged (Get-WhyNot) } elseif (-not $now) { Stop-Unchanged "there is no folder $(Get-Shown $X.path) at $(Get-Label)" }
        Write-Out "There is no folder $(Get-Shown $X.path) at $(Get-Label) now. The skill $($X.Skill) is in $(if (-not $X.there) { 'the ' })$(Get-FolderAt $X.there)."
        $X.path = $X.there; $X.there = ''; $X.Skill = ''
    }
    if (-not (Test-Skill $now)) {   # the page of a whole collection, perhaps of one skill
        $names = @(Get-FoldersIn $now)
        if (-not $names) { Stop-Unchanged (Get-NoneThere) }
        if ($command -eq 'enable' -and $names.Count -gt 1) {   # the one that is installed
            $mine = @(Get-Skills); $both = @($names | Where-Object { ($_ -split '/')[-1] -in $mine }); if ($both.Count -eq 1) { $names = $both }
        }
        if ($names.Count -gt 1) {
            Stop-Unchanged "there is not one skill there, but $($names.Count): $(@($names | Select-Object -First 20 | ForEach-Object { Get-Shown $_ }) -join ', '). Give the address of the skill's own folder"
        }
        $X.path = (@($X.path, $names[0]) -ne '') -join '/'
        $now = Get-List 'HEAD' $X.path; if (-not $now) { Stop-Unchanged (Get-WhyNot) }
    }
    # One that is enabled from there has a name already, and its latest version may have to wait.
    $s = Get-EnabledFrom; if ('' -eq $s) { $s = Get-MovedToIt }; if ($null -eq $s) { Stop-Unchanged (Get-WhyNot) }; if ($s) { $X.Skill = $s; return }
    $path = $X.path; $tail = if ($path) { ($path -split '/')[-1] } else { ($X.repo -split '/')[-1] }; $at = $X.Commit
    if ($command -eq 'enable') {   # a copy from there waits for its versions too: it is looked for by what is known of it
        if ((Test-ByFolder $now) -or (Find-OtherName $now)) { return }; $X.path = $path
        $at = Get-Before; if ($null -eq $at) { Stop-Unchanged (Get-WhyNot) }   # nor is the latest version looked at for the name in it
    } else { $refused = Get-Unfit $now; if ($refused) { Stop-Unchanged "this skill cannot be installed: $refused" } }
    $called = if ($at) {
        $r = Send-One (Get-Raw $at (Get-FileIn $path)); if (-not $r -and $G.Code -ne 404) { Stop-Unchanged (Get-WhyNot) }
        if ($r) { if ($at -eq $X.Commit) { $G.Latest = Get-TextOf $r }; Get-InnerName $r.Bytes }
    }
    if (-not (Test-Name $called)) { $called = $tail }
    if (-not (Test-Name $called)) { Stop-Unchanged "the name $(Get-Shown $called) has characters that are not allowed" }
    if (Get-Copy $called) { $X.Skill = Get-WrittenName $called }
    elseif ($command -eq 'install') { if (-not (Find-OtherName $now)) { $X.path = $path; $X.Skill = $called } }
    elseif ((Test-Name $tail) -and (Get-Copy $tail)) { $X.Skill = Get-WrittenName $tail }   # another one, so it will be refused
    else { Stop-NotInstalled $called (Get-AsGiven) @(Get-Example @(Get-Installable | ForEach-Object { $_.Name })) }
}
function Get-TextOf($Reply) { @{ Lines = $Utf8.GetString($Reply.Bytes) -split '\r?\n' } }   # a SKILL.md, to know by it an edited copy
function Test-ByFolder($Now) {   # for enable: is there a copy from there under the name of the folder at the address? Sets Skill
    $tail = if ($X.path) { ($X.path -split '/')[-1] } else { ($X.repo -split '/')[-1] }
    if ($command -eq 'enable' -and (Test-Name $tail) -and (Get-Copy $tail)) {
        $X.Skill = Get-WrittenName $tail; $X.now = @($Now)
        $here = Test-EnabledFromHere; if ($null -eq $here) { Stop-Unchanged (Get-WhyNot) } elseif ($here) { return $true }
        $h = @(Get-TextsAt $tail); if (@($Now | Where-Object { $_.File -ceq 'SKILL.md' -and $_.Hash -in $h })) { return $true }
        switch (Test-Copies) { 'some' { return $true } 'silent' { Stop-Unchanged (Get-WhyNot) } }
    }
    $X.Skill = ''; $false
}
function Get-Noted {   # what is written down of the skill in hand, nothing if it is not enabled. What is in hand stays as it is
    $keep = $X.Clone()
    try { if (Read-State "$Root\$($keep.Skill)") { $X.Clone() } } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
}
# is it enabled from the repository in hand?
function Test-SameRepository($Noted) { [bool]$Noted -and "$($Noted.host) $($Noted.repo)" -eq "$($X.host) $($X.repo)" }
# is the skill in hand enabled from this very source? Another folder there is another source, but for the one to which the author has moved it since the
# last check; so is a repository made anew under the old name. $null: no answer
function Test-EnabledFromHere {
    $n = Get-Noted; if (-not (Test-SameRepository $n)) { return $false }
    $elsewhere = "$($X.path)" -notin "$($n.path)", "$($n.there)"
    if ($elsewhere -and -not $X.id) {   # Test-MovedHere asks by the number of the author's, and somebody else's repository may have this name by now
        $named = $X.repo; $is = Get-About -Known; $X.repo = $named; if (-not $is) { return $(if ($G.Code -eq 404) { $false } else { $null }) }
    }
    if ($X.id -and $n.id -and $X.id -ne $n.id) { return $false }
    if (-not $elsewhere) { return $true }
    $of = "$($X.Skill) $($X.host) $($X.repo) $($X.path) $($n.there) $($n.head)"   # it is asked for once, as long as this is so
    if ($G.MovedHere.Of -ne $of) { $is = Test-MovedHere $n; if ($null -eq $is) { return $null }; $G.MovedHere = @{ Of = $of; Is = $is } }
    $G.MovedHere.Is
}
# is the folder in hand, another one than Noted has, that of the same skill? $null: no answer
function Test-MovedHere($Noted) {
    $keep = $X.Clone(); $in = "$($X.path)"
    try {
        $X.Clear(); foreach ($k in @($Noted.Keys)) { $X[$k] = $Noted[$k] }
        if ($null -eq (Get-Moment '') -and -not $G.Cut) { return $null }
        $now = Get-List 'HEAD' $in; if ($null -eq $now) { return $(if ($G.Cut) { $false } else { $null }) }
        if (-not (Test-Skill $now)) { return $true }   # no skill is there now: it is the address of before it was moved
        $now = Get-List 'HEAD' $X.there; if ($null -eq $now) { return $(if ($G.Cut) { $false } else { $null }) }
        if (Test-Skill $now) { return $false }
        $now = Find-Moved; if ($null -eq $now) { return $null }; [bool]$now -and "$($X.there)" -eq $in
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
}
# The skill in hand is enabled from the address, and none is there now: why, or '' if its author has only moved it. $null: no answer
function Get-Deleted {
    $keep = $X.Clone(); $n = Get-Noted; if (-not $n) { return '' }
    try {
        $X.Clear(); foreach ($k in @($n.Keys)) { $X[$k] = $n[$k] }
        $G.Cut = $null; $now = Find-Now; if ($null -eq $now) { return $(if ($G.Cut) { '' } else { $null }) }   # of a list cut short nobody can tell
        if (-not $X.gone -and (Test-Skill $now)) { '' } else { Get-NoneThere }
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
}
# the skill that was enabled from another folder and has been moved to this one since the last check; '' if there is none, $null: no answer
function Get-MovedToIt {
    $keep = $X.Skill
    try {
        $its = @(foreach ($s in @(Get-Enabled)) { $X.Skill = $s; $n = Get-Noted; if (Test-SameRepository $n) { @{ Skill = $s; There = "$($n.there)" } } })
        if (-not $its) { return '' }
        # One list serves for all of them. Of one cut short nobody can tell that a folder is gone.
        $all = Get-Moment ''; if ($null -eq $all) { return $(if ($G.Cut) { '' } else { $null }) }
        foreach ($s in $its) {
            $md = Get-FileIn $s.There; if (@($all | Where-Object { $_.File -ceq $md })) { continue }
            $X.Skill = $s.Skill; $is = Test-EnabledFromHere; if ($null -eq $is) { return $null } elseif ($is) { return $s.Skill }
        }
    } finally { $X.Skill = $keep }
    ''
}
# the source in hand, so that it is not taken for the one until now
function Get-SourceApart { if ((Test-SameRepository (Get-Noted)) -and -not (Test-EnabledFromHere)) { Get-SourceInFull } else { Get-Label } }
function Get-EnabledFrom {   # the skill that is enabled from this very folder; '' if there is none, $null: no answer
    $keep = $X.Clone(); $same = @()
    try {
        foreach ($s in Get-Enabled) {
            if ((Read-State "$Root\$s") -and $X.host -eq $keep.host -and $keep.path -in $X.path, $X.there) {
                $same += @{ Skill = $s; Repo = $X.repo; Id = $X.id }
            }
        }
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    if (-not $same) { return '' }
    # The same folder: of a repository with another name it may be the same one, renamed; of one with this name, one made anew. The number tells.
    if (-not (Get-About -Known)) { return $null }
    foreach ($s in $same) { if ($s.Id -eq $X.id) { $X.repo = $s.Repo; return $s.Skill } }
    $X.repo = $keep.repo; ''
}
# the folders of the programs of $G.Meant into $G.Into, with their programs into $G.NamedFor, what is to be told of them into $G.Notes, and
# into $G.Copies where they have the skill beside the shared folder that they read. $G.Everywhere: all programs are meant
function Set-Targets {
    $all = @(Get-Programs); $G.Into = @(); $G.NamedFor = @(); $G.Notes = @(); $G.Copies = @()
    foreach ($m in @($G.Meant | Select-Object -Unique)) {
        $its = @($all | Where-Object { $_.Name -eq $m }); $places = @($its | Where-Object { $_.Kind -eq 'own' } | ForEach-Object { $_.Folder })
        $here = @($its | Where-Object { $_.Folder -and (Test-Here $_.Folder) } | ForEach-Object { $_.Folder })
        Add-Copies $its $(if ($places) { 'own' } else { 'none' })
        if (-not $places) {
            if (@($G.Copies | Where-Object { $_.Name -eq $m })) { continue }   # Test-Targets says whose that copy is, and what follows from it
            if ($m -ne $Universal) {
                if (-not $here -and -not @($its | Where-Object { -not $_.Folder })) { $G.Notes += "$m has no folder on this computer yet." }
                $G.Notes += Get-ReadsShared $m
            }
            $m = $Universal; $to = @($Common)
        } else {
            $to = @($places | Where-Object { $_ -in $here })
            if (-not $to) {
                $to = @($places[0]); $G.Notes += "$m has no folder on this computer yet. The skill is there for it all the same, in $(Get-Short $places[0])."
            }
        }
        foreach ($d in $to) { Add-Into $m $d }
    }
    if ($G.Everywhere) { Add-Copies $all 'all' }
}
function Get-ReadsShared($Program) { "$Program reads the universal folder, so the skill has no copy of its own there." }
function Add-Into($Program, $Folder) { if ($Folder -notin $G.Into) { $G.Into += $Folder; $G.NamedFor += @{ Name = $Program; Folder = $Folder } } }
function Add-Copies($From, $Has) {   # Has: have they a folder of their own too? own, none, or all if nobody has named them
    foreach ($p in $From) {
        $t = "$($p.Folder)\$($X.Skill)"
        if ($p.Kind -eq 'also' -and $p.Folder -and -not (Test-File "$t\SKILL.md") -and ((Test-LinkAt $t) -or -not (Test-Empty $t))) {
            $told = Get-NoSkill $t; if ($told -notin $G.Notes) { $G.Notes += $told }
        }
        if ($p.Kind -eq 'also' -and $p.Folder -and (Test-File "$($p.Folder)\$($X.Skill)\SKILL.md") -and
            $p.Folder -notin @($G.Copies | ForEach-Object { $_.Folder })) {
            $G.Copies += @{ Has = $Has; Name = $p.Name; Folder = $p.Folder }
        }
    }
}
function Get-NoSkill($Place) { "$(Get-Short $Place) is there, but has no SKILL.md: left alone." }
# what is in the folders of $G.Into already? Those that ours can go into, into $G.Free, and what is to be done there, as records of the
# state, into $G.Gives. Why the rest is left alone, into $G.Taken, and into $G.Odd what Get-LeftAlone does not know. What is to be said of
# what was there, into $G.WasThere. $G.Looked: its folders as they are now. $G.FromThere: a copy from the source is here already. $false: no answer
function Test-Targets {
    $keep = $X.Clone(); $folder = "$Root\$($keep.Skill)"; $here = Test-EnabledFromHere; if ($null -eq $here) { return $false }
    try {   # what is known of the skill, if it is enabled from the same source; Enable-Skill reads it anew
        [void](Read-State $folder); $G.EnabledIn = @($X.dir | ForEach-Object { $_.Path }); if (-not $here) { [void](Read-State "$folder\none") }
        foreach ($k in 'Skill', 'host', 'repo', 'path', 'id', 'Now') { $X[$k] = $keep[$k] }
        $X.Adding = $true; Update-Folders
        $dir = @($X.dir); $links = @($X.other | Where-Object { Get-WhyApart $_.Was } | ForEach-Object { $_.Path }); $silent = $X.Unasked
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
    if ($silent) { return $false }
    $G.Looked = $dir; $G.Free = @(); $G.Taken = @(); $G.Odd = @(); $G.Gives = @(); $ours = @($dir | Where-Object { $_.Was -in $Holds + 'add' })
    $there = @($ours | Where-Object { $_.Was -in $Holds }); $G.FromThere = [bool]$there; $kept = @($ours | ForEach-Object { $_.Path })
    # SKILL.mds of this skill, to know by them an edited copy: the latest one, if it is to be installed at once, and those of the copies from there.
    $texts = @(if ($here -and (Test-File "$folder\SKILL.md")) { "$folder\SKILL.md" } elseif ($G.Replacing) {
        foreach ($d in $there) { try { @{ Lines = [IO.File]::ReadAllLines("$($d.Path)\SKILL.md") } } catch { } }
    })
    # with a copy from there it may have to wait
    if ($G.Replacing -and -not $texts -and -not $G.Latest) {
        if ($here) {   # the one installed last lies in our own folder, unless it could be put nowhere yet
            $was = Get-Noted; $at = $was.version_at; $in = $was.path
            if (-not $at -and "$($was.seen)" -eq '0') { $at = $was.waiting_at; $in = $was.there }
        } elseif ($X.Commit -or (Get-Refs)) { $at = $X.Commit; $in = $X.path } else { return $false }
        if ($at) {
            $r = Send-One (Get-Raw $at (Get-FileIn $in)); if (-not $r -and $G.Code -ne 404) { return $false }
            if ($r) { $G.Latest = Get-TextOf $r }
        }
    }
    if ($G.Latest) { $texts += $G.Latest }
    # Is it this very skill, with changes of somebody's in SKILL.md? It is held against the version that is to come, the copies from there
    # and the one that was installed last. Any other gives way as a whole. A clone is not looked at so: git tells what it is.
    $edited = {
        param($Real)
        $Real -notin $links -and -not (Test-Path -LiteralPath "$Real\.git") -and (Test-File "$Real\SKILL.md") -and
            @($texts | Where-Object { Test-Alike $_ "$Real\SKILL.md" }).Count -gt 0
    }
    $known = @(Get-Folders | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" }); $out = @()
    foreach ($c in $G.Copies) {
        $real = Get-RealPath "$($c.Folder)\$($X.Skill)"
        # this very skill: that copy is meant. With another one in the shared folder it would show twice, so what
        # is there is brought to the same
        if ($real -in $kept -or (& $edited $real)) {
            Add-Into $c.Name $c.Folder
            if ($c.Has -eq 'none' -and (Test-File "$Common\$($X.Skill)\SKILL.md")) { Add-Into $Universal $Common }
        } else {
            if ($c.Has -eq 'none') { Add-Into $Universal $Common }
            $out += $c
        }
    }
    $meant = @($G.Into | ForEach-Object { "$(Get-RealPath $_)\$($X.Skill)" })
    foreach ($p in $G.Into) {
        $t = "$p\$($X.Skill)"; $real = Get-RealPath $t; $clone = Test-Path -LiteralPath "$real\.git"; $text = Test-File "$t\SKILL.md"
        # A link has to go, so that the skill can be updated there; but one to a copy in a known folder stays, if there is one, and
        # one to a clone of this very repository, which git updates.
        $leadsOut = (Test-LinkAt $t) -and -not ($real -in $known -and (Test-Path -LiteralPath $real)) -and
            -not (-not $X.path -and $real -in $kept -and $clone -and @(Get-RemotesThere $real))
        if (-not (Test-Filled $t)) { $why = Get-NoRoom $p; if ($why) { $G.Odd += $why; continue }; $G.Gives = Set-Dir $G.Gives (New-Dir 'add' '-' $real) }
        elseif ($leadsOut) { if (-not (Add-Way 'in' $p $links $meant)) { continue } }
        elseif ($real -in $kept) {
            if ($clone) {   # commits of the person's that are pushed elsewhere: git does not bring such a clone to the version
                if ($G.Replacing -and (Test-OwnCommits $real) -and -not (Get-Unsent $real) -and -not (Add-Way 'in' $p $links $meant)) { continue }
            }
            elseif (-not $text) { $G.Gives = Set-Dir $G.Gives (New-Dir 'add' '-' $real) }
            elseif ($G.Repair) { $G.Gives = Set-Dir $G.Gives (New-Dir 'all' '?' $real) }
        } elseif (-not $text) { $G.Odd += Get-NoSkill $t; continue }
        elseif (& $edited $real) { $G.Gives = Set-Dir $G.Gives (New-Dir 'yes' @(Get-Hashes "$real\SKILL.md")[0] $real) }
        elseif (-not (Add-Way 'in' $p $links $meant)) { continue }
        $G.Free += $p
    }
    # The other skill in a program's second folder goes only if ours has a place that this program shows.
    foreach ($c in $out) {
        $at = @(if ($c.Has -eq 'own') { $G.NamedFor | Where-Object { $_.Name -eq $c.Name } | ForEach-Object { $_.Folder } } else { $Common })
        if (-not @($at | Where-Object { $_ -in $G.Free })) { continue }
        if ($c.Has -ne 'own') { $G.Notes += Get-ReadsShared $c.Name }
        if ((Get-RealPath "$($c.Folder)\$($X.Skill)") -ne (Get-RealPath "$Common\$($X.Skill)")) { [void](Add-Way 'out' $c.Folder $links $meant) }
    }
    $G.Taken += $G.Odd
    if (-not $G.Replacing) { $G.Gives = @($G.Gives | Where-Object { $_.Was -eq 'add' }) }   # nobody has agreed that anything gives way
    $G.Placing = [bool]$G.Gives
    $G.WasThere = @(Get-WhatWasThere)
    $true
}
# may the other skill in this folder of skills be put out of the way? Into $G.Gives, or into $G.Taken why not. Links: those where somebody
# develops it; Meant: where ours is to come
function Add-Way($To, $Folder, $Links, $Meant) {
    $t = "$Folder\$($X.Skill)"; $real = Get-RealPath $t
    $why = Get-OfTheSource $Folder; if ($why) { $G.Taken += "$(Get-Short $Folder) is $(Get-WhyApart $why): left alone."; return $false }
    # the link goes, what it leads to is not touched
    if ((Test-LinkAt $t) -and ($To -eq 'out' -or $real -notin $Meant -or -not (Test-Path -LiteralPath $real))) {
        $w = New-Dir $To 'link' "$(Get-RealPath $Folder)\$($X.Skill)"
    }
    elseif ((Test-LinkAt $t) -and $real -in $Links -and -not (Test-LinkAt "$real\SKILL.md")) {
        $G.Taken += "$(Get-Short $t) leads into a git checkout: left alone."; return $false
    }
    else {
        $why = if (Test-Path -LiteralPath "$real\.git") { Get-Unsent $real }; if ($why) { $G.Taken += "$(Get-Short $t): $why."; return $false }
        $w = New-Dir $To @(Get-Hashes "$real\SKILL.md")[0] $real
    }
    # one folder of two programs: ours comes in its place
    if ($To -eq 'in' -or -not @($G.Gives | Where-Object { $_.Path -eq $w.Path })) { $G.Gives = Set-Dir $G.Gives $w }
    $true
}
# for the answer: whose are the copies that give way, as far as it is written down here? Of a link: where it leads to. $G.EnabledIn: the folders in
# which the skill was enabled
function Get-WhatWasThere {
    foreach ($one in $G.Gives) {
        if ($one.Was -notin $Giving) { continue }
        if ($one.With -eq 'link') { @{ Folder = $one.Path; Led = Get-RealPath $one.Path }; continue }
        if ($one.Path -in $G.EnabledIn -and -not (Test-EnabledFromHere)) { continue }   # what was enabled until now is said by itself
        $keep = $X.Clone(); $whose = ''; $clone = Test-Path -LiteralPath "$($one.Path)\.git"
        try {
            $told = Get-Recorded $one.Path; $label = if ($told) { Get-SourceInFull } elseif ($X.Elsewhere) { Get-ShownAddress }
            if ($told -and "$($X.host) $($X.repo)" -eq "$($keep.host) $($keep.repo)") { if ($clone) { $whose = 'a git clone of this very skill' } }
            elseif ($label -and $clone) { $whose = "the skill from $label" }
            # An installer's record is one of the past: nobody has looked since whether the skill is still from there.
            elseif ($label -and ($X.FromGh -or $one.Path -eq (Get-RealPath "$Common\$($X.Skill)"))) { $whose = "a skill once installed from $label" }
        } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] } }
        if (-not $whose) {
            $whose = if (Test-Spoilt "$($one.Path)\SKILL.md") { 'with an empty or damaged SKILL.md' }
            else { $Another }
        }
        @{ Folder = $one.Path; Whose = $whose }
    }
}
# the address for the command that brings the skill in hand back; nothing if enable would not know it there by its name. File: its SKILL.md
function Get-WayBack($File) {
    $tail = if ($X.path) { ($X.path -split '/')[-1] } else { ($X.repo -split '/')[-1] }
    if ($tail -eq $X.Skill -or $(try { Get-InnerName ([IO.File]::ReadAllBytes($File)) } catch { }) -eq $X.Skill) { Get-Page $X }
}
# It was updated from elsewhere until now. What of that is still there is not updated any more. The command that takes it back puts the former one where it
# has given way
function Get-Change {
    if (-not $X.UntilNow) { return }
    $dirs = @($X.dir | ForEach-Object { $_.Path }); $names = @(Get-ProgramsWith @($G.Former | Where-Object { $_ -notin $dirs }))
    if ($names) { "Not updated any more, because a skill can have one source only: the one from $($X.UntilNow) in $($names -join ', '), which stays as it is." }
    if (-not $X.UntilPage) { return }
    $gave = $G.GaveWay
    if ($gave) { "To take that back, in its latest version: $(Get-How install $X.UntilPage @gave)" } else { "To take that back: $(Get-How enable $X.UntilPage)" }
}
function Get-LinksGone {   # those that have given way
    foreach ($b in $G.WasThere) {
        if (-not $b.Led -or (Test-LinkAt $b.Folder)) { continue }
        $in = if (@($X.dir | Where-Object { $_.Was -eq 'ok' -and $_.Path -eq $b.Folder })) { 'Replaced in' } else { 'Taken out of' }
        "$in $(@(Get-ProgramsWith $b.Folder) -join ', '): a link to $(Get-Short $b.Led). What it led to stays as it is."
    }
}
function Get-StillThere {   # what is to give way and is still there, because the version has to wait or cannot be put there yet
    $yet = @(); $stays = @()
    foreach ($d in $X.dir) {
        if ($d.Was -in $Giving) { if (-not (Test-GivesWay $d.Path $d.With)) { continue }   # it has gone, and ours could not come
            $whose = Get-Whose $d.Path; $yet += "$(Get-Short $d.Path)$(if ($whose) { " ($whose)" })" } elseif ($d.Was -eq 'yes') { $stays += Get-Short $d.Path }
    }
    if ($yet) { "What lies there now stays until the new version can be put in its place, and is moved away then: $($yet -join ', ')." }
    if ($stays) { "What lies there now stays until the new version can be put there: $($stays -join ', ')." }
}
# The question into which programs the skill in hand is to go, or if none is in hand those of $G.Picked: one for the dialogue and for install.
# Test-Choice: its rows, with what it will replace there, into $G.Offered, and into $G.Lines what is said before them. $G.HasIt: a copy that is or will be
# updated is there already. 'yes'; 'none': there is nothing to choose, 'silent': no answer
function Test-Choice {
    Find-WhereTheyLie $X.Skill; $offered = @(Get-Installable | ForEach-Object { $_.Name }); $G.Offered = @(); $G.Lines = @(); $G.HasIt = $true
    if (-not $X.Skill) {   # their sources are not known yet, so nothing can be said of what lies there under their names
        $all = @($G.Picked).Count; $on = @($G.Picked | Where-Object { $G.State[$_] -eq 'enabled' })
        $G.Lines = @("Updates $(if ($on.Count -eq $all) { 'are' } else { 'will be' }) enabled wherever these skills are installed.")
        foreach ($p in $offered) {
            $has = @($G.Picked | Where-Object { @($G.Lie[$_] | Where-Object { $_.Program -eq $p }) }).Count
            if ($has -ne $all) { $G.Offered += @{ Name = $p; Remark = $(if ($has) { "has $has of $all" }) } }
        }
        return $(if ($G.Offered) { 'yes' } else { 'none' })
    }
    # All that install would do in each of them is found out: so a row says what will be.
    $copies = @($G.Lie[$X.Skill] | Where-Object { $_ }); $G.Replacing = $true
    $G.Meant = $offered + @($copies | Where-Object { $_.Word -ne 'comes' } | ForEach-Object { $_.Program }); $all = @($G.Meant | Select-Object -Unique)
    Set-Targets; if (-not (Test-Targets)) { return 'silent' }
    $good = @{}; $mine = @{}; $word = @{}; $names = @(); $lost = @{}; $inShared = ''
    $reads = @($G.Copies | Where-Object { $_.Has -eq 'none' } | ForEach-Object { $_.Name })   # what is chosen for them goes into the shared folder
    foreach ($d in $G.Looked) {
        if ($d.Was -in $Agreed) { continue }
        if ((Test-Path -LiteralPath "$($d.Path)\.git") -and (Test-OwnCommits $d.Path)) {   # git does not bring such a clone to a new version
            $mine[$d.Path] = 1; $why = Get-Unsent $d.Path; if ($why) { $G.Taken += "$(Get-Short $d.Path): $why." }
        } else { $good[$d.Path] = 1 }
    }
    foreach ($d in $G.Gives) { $word[$d.Path] = if ($d.With -eq 'link') { 'link' } else { $d.Was } }
    $can = @($G.NamedFor | Where-Object { $_.Folder -in $G.Free } | ForEach-Object { $_.Name })
    foreach ($p in $all) {
        $its = @($copies | Where-Object { $_.Program -eq $p }); $has = $false; $there = ''
        foreach ($c in $its) {
            if ($p -eq $Universal) { $inShared = $c.Real }
            if ($c.Word -eq 'comes') { continue }
            if ($good[$c.Real] -or $good[$c.At]) { $has = $true; continue }
            $k = if ($word[$c.Real]) { $word[$c.Real] } else { $word[$c.At] }
            # what a link leads to gives way only if that place is chosen too, as it is for whoever reads the shared folder
            if ($k -eq 'in' -and $c.Real -ne $c.At -and -not ($c.Real -eq $inShared -and $p -in $reads)) { $k = 'link' }
            if (-not $k -or $k -eq 'add') { continue }; if ($k -ne 'link' -and $c.Real -eq $inShared) { $reads += $p }
            $there = if ($mine[$c.Real]) { 'a git folder with commits of your own' } elseif ($k -eq 'link') { 'a link to another folder' }
                elseif ($k -eq 'yes') { 'a copy changed by hand' } else { 'another skill of this name' }
        }
        # one that leads nowhere is no copy
        if (-not $its -and @($G.NamedFor | Where-Object { $_.Name -eq $p -and $word["$($_.Folder)\$($X.Skill)"] -eq 'link' })) { $there = 'a link to another folder' }
        if ($has) { $names += $p }
        if ($there) {
            $lost[$p] = $there; $too = if ($p -ne $Universal -and $p -in $reads) { $lost[$Universal] }
            $too = if ($too -eq $there) { ", in $Universal too" } elseif ($too) { ", and in $Universal $too" }
            $G.Offered += @{ Name = $p; Remark = "will replace $there$too" }
        } elseif (-not $its -and $p -in $can) { $G.Offered += @{ Name = $p } }
    }
    $here = Test-EnabledFromHere; $noted = Get-Noted
    $G.HasIt = [bool]$names; $is = if ($G.State[$X.Skill] -eq 'enabled' -and $here) { 'are' } else { 'will be' }
    $before = if (-not $noted -or $here) { '' } elseif (Test-SameRepository $noted) { Get-SourceInFull $noted } else { Get-Label $noted }
    $G.Lines = @(if ($before) {
        "Until now $($X.Skill) has been updated from $before. It can have one source only: where you do not replace it, it is not updated any more."
    }) + @(if ($names) { "Updates of $($X.Skill) $is enabled where it is installed: $($names -join ', ')." }) + @(Get-ToCome) + $G.Taken
    if ($G.Offered) { 'yes' } else { 'none' }
}
# into $G.GoesTo the programs that are chosen, none if it is to go nowhere else; for the skill in hand what is to be done there is found out at once
# (Set-GoesTo). Before: lines to be said first. 'yes', 'back'; 'none': there was nothing to choose, and it goes on without
function Read-Where($Before) {
    $G.GoesTo = @(); $installs = $command -eq 'install'; $them = if ($X.Skill) { 'it' } else { 'them' }
    while ($true) {
        if ($X.Skill) { Show-Busy 'Looking at what is there' }
        switch (Test-Choice) {
            'none' {
                if (-not $X.Skill) { return 'none' }
                if ($G.HasIt) { Clear-Address; return 'none' }   # no copy is from the source, and none can be put anywhere
                if ($installs) { Write-Out -Bad $G.Lines; throw "$NoOther Nothing was changed." }
                Add-Notice $G.Lines $NoOther; return 'back'
            }
            'silent' { if ($installs) { Stop-Unchanged (Get-WhyNot) }; Add-Notice "$(Get-WhyNot)."; return 'back' }
        }
        New-Question @(if ($Before) { $Before }) $G.Lines "$(if ($G.HasIt) { "Where else to install $them" } else { "Where to install $($X.Skill)" }) and enable updates?"
        foreach ($p in $G.Offered) { Add-Row $p.Name (Get-RowText $p) }
        $free = @($G.Offered | ForEach-Object { $_.Name }); Add-Row 'Choose all'
        # From the menu of what is enabled it would do the same as "back". Elsewhere it leads on: to the days, or as install does, to what is to be put right
        if ($G.HasIt -and -not $G.FromMenu) { Add-Row 'Nowhere else' }
        $G.Ask.Wants = 'many'; $G.Ask.Help = 'Get-HelpWhere'; $G.Ask.Under = @("Type the number of each program to install $them into.")
        if ($installs) { $G.Ask.Back = 'Exit'; $G.Ask.Under += "The same without questions: $(Get-ForExample)" }
        if (-not (Read-Reply)) { return 'back' }
        $G.GoesTo = @(foreach ($n in $G.Chosen) { if ($n -le $free.Count) { $free[$n - 1] } elseif ($n -eq $free.Count + 1) { $free } })
        if (-not $X.Skill) { return 'yes' }
        if (-not $G.GoesTo) { Clear-Address; return 'yes' }
        Show-Busy 'Looking at what is there'
        switch (Set-GoesTo) { 'yes' { return 'yes' } 'nowhere' { Add-Notice $G.Taken } 'silent' { Add-Notice "$(Get-WhyNot)." } }
    }
}
function Read-WhereElse { $G.FromMenu = $true; try { Read-Where } finally { $G.FromMenu = $false } }   # the same for what is enabled already, from its menu
# the skill in hand is to go into the programs of $G.GoesTo; what lies there under its name gives way, as with install. Gaps: only into those that have
# nothing there. Sets $G.Bring. 'yes'; 'nowhere': it can go into none of them, $G.Taken says why, 'silent': no answer
function Set-GoesTo([switch]$Gaps) {
    $G.Meant = @($G.GoesTo)
    if ($Gaps) {
        Find-WhereTheyLie $X.Skill; $have = @($G.Lie[$X.Skill] | ForEach-Object { $_.Program }); $G.Meant = @($G.GoesTo | Where-Object { $_ -notin $have })
        if (-not $G.Meant) { return 'yes' }
    } else { $G.Replacing = $true }
    $G.Bring = $true; Set-Targets; if (-not (Test-Targets)) { return 'silent' }
    if (@($G.NamedFor | Where-Object { $_.Folder -in $G.Free })) { 'yes' } else { 'nowhere' }
}
function Get-Placed {   # the programs of $G.NamedFor that have the skill now
    $have = @($X.dir | Where-Object { $_.Was -eq 'ok' } | ForEach-Object { $_.Path })
    $G.NamedFor | Where-Object { (Get-RealPath "$($_.Folder)\$($X.Skill)") -in $have } | ForEach-Object { $_.Name } | Select-Object -Unique
}

# ---- Several at once, and where a skill is from ----
function Get-ShownAddress {   # $X.Elsewhere: somebody else may have written it; one that is a single word needs no quotes
    $k = Get-Shown $X.Elsewhere; if ($X.Elsewhere -cmatch '^[!-~]+$') { $k.Trim('"') } else { $k }
}
function Get-Foreign { "it was installed from $(Get-ShownAddress), which is not on GitHub, GitLab or Codeberg" }
# Why no source was chosen, and what to do: all that a person in the dialogue is told (Save-Offers). Partly: some host could not be asked.
function Get-Unknown([switch]$Partly) {
    # $G.Doubt is a reason found among those that could be asked.
    $before = @(if ($G.GoneFrom) { Get-HadItOnce }; if ($G.OtherOne) { Get-NotThen }; if (-not $Partly) { $G.Doubt })
    $before = -join @($before | Where-Object { $_ } | ForEach-Object { " $_" })
    $nowhere = "$(if (-not $G.GoneFrom) { 'not found where it is from.' })$before".TrimStart()
    if ($G.Conflict) {
        'different skills lie under this name, and only one of them can be updated. Look which one is meant:'
        Get-RowsToEnable
    } elseif ($Partly -and $G.Proved) {
        $k = if (@($G.Proved).Count -gt 1) { "These have published this very version, but not all could be asked, so the author's may not be among them:" }
            else { "This one has published this very version, but not all could be asked, so it may not be the author's:" }
        "$before $k".TrimStart()
        Get-RowsToEnable
    } elseif (@($G.Proved).Count -gt 1) {
        "not certain where it is from.$before These have published this very version; look which one is the author's:"
        Get-RowsToEnable
    } elseif ($G.Proved) {
        "not certain where it is from.$before This one has published this very version; look whether it is the author's:"
        Get-RowsToEnable
    } elseif ($G.NoText) {
        "$(Get-WithoutText).$before To install it anew: $(Get-HowAgain install $(if ($G.NoTextAt) { $G.NoTextAt } else { '<address of its page>' }))"
    } elseif ($G.AsWritten) {
        $its = "$($G.AsWritten.path)"; if (-not $its) { $its = $G.AsWritten.repo }
        $again = if ($G.AgainBy -eq 'enable') { 'To update it from there all the same' }
            elseif (($its -split '/')[-1] -eq $X.Skill) { 'To put what is published there in its place' }
            else { 'To install what is published there, under the name that it has there' }
        "it was installed from $(Get-Label $G.AsWritten), but $(Get-UnlikeIt) ${again}: $(Get-HowAgain $G.AgainBy (Get-Page $G.AsWritten))"
    } elseif ($G.Similar) {
        "$nowhere $OnlySimilar"
        foreach ($c in $G.Similar) { $k = Get-SpeaksFor $c; "    $(if ($k) { "${k}: " })$(Get-Page $c)" }
        "To put one of them, or another one that you know, in the place of your copy: $(Get-HowAgain install '<address of its page>')"
    } else { "$nowhere If you know $(if ($G.GoneFrom) { 'where it is now' } else { 'it' }): $(Get-HowAgain enable '<address of its page>')" }
    Get-NotSeen
}
function Get-RowsToEnable {   # each of $G.Proved with what speaks for it and its command
    $rows = @(if ($G.Conflict) { $G.Proved } else { $G.Proved | Sort-Object @{ e = 'Installs'; Descending = $true }, repo })   # as in Save-Offers
    foreach ($c in $rows) { $k = Get-SpeaksFor $c; "    $(if ($k) { "${k}: " })$(Get-HowAgain enable (Get-Page $c))" }
}
function Get-HadItOnce { "$($G.GoneFrom) had it, but has no such skill now." }
function Get-WithoutText {
    if ($G.NoTextOf) { return "it was installed from $($G.NoTextOf), but its SKILL.md has no text of its own, so nobody can tell whether it is still from there" }
    'its SKILL.md has no text of its own, so nobody can tell where it is from'
}
function Get-UnlikeIt {   # why a copy does not count as the one that was installed from there
    if ($G.Unshown) { return 'it cannot be shown that your copy was ever published there.' }
    'no version in the history of its main branch has the text of your copy: it was changed by hand, has got another name, or is of another branch.'
}
$OnlySimilar = 'These are only similar: it is not proved that they have ever published your copy. Take one only if you know that it is the right one.'
function Get-NotThen { "It was installed from $($G.OtherOne), but the repository of this name did not have it then: it is another one, or was made anew." }
function Get-SpeaksFor($C) {   # what speaks for it, one of those that were found, or against it
    $us = [Globalization.CultureInfo]::InvariantCulture
    $now = if ($G.Now) { $G.Now } else { $G.LastNow }   # if another copy was searched last, perhaps nobody was asked for the time
    @(if ($G.Conflict) { "in $(Get-LiesIn $C)" }; if ($C.Installs) { "$($C.Installs.ToString('N0', $us)) install$(if ($C.Installs -ne 1) { 's' })" }
        if ($C.Stars) { "$($C.Stars.ToString('N0', $us)) star$(if ($C.Stars -ne 1) { 's' })" }
        if ($C.Born) { "since $(Get-Text $C.Born 'yyyy-MMM')"; if ($now -and $C.Born -ge $now - $Month) { 'new' } }
        if ($C.Fork) { 'a fork' }; if ($C.Link) { 'your copy links to it' }) -join ', '
}
function Get-NotSeen {   # those of $G.Unseen, with the reason; but the one that Get-WhyNot has told of, if it is written down as the source
    foreach ($c in $G.Unseen) {
        if ($G.Cannot -ceq "$(Get-Label $c) $OtherFormat") { continue }
        "It may also be from $(Get-Page $c), which $(if ($G.Sha256["$($c.host)/$($c.repo)"]) { $OtherFormat } else { 'has too many files to look through' })."
    }
}
function Get-Page($C) {   # the address of the skill's page
    $tree = switch ($C.host) { 'gitlab.com' { '/-/tree/HEAD/' } 'codeberg.org' { '/src/branch/HEAD/' } default { '/tree/HEAD/' } }
    "https://$($C.host)/$($C.repo)$(if ($C.path) { $tree + (ConvertTo-Address $C.path) })"
}
# the address for a command to be copied: the one that was typed, if it needs no quotes
function Get-AsGiven { if ($target -match '^[A-Za-z0-9._/:-]+$') { $target } else { Get-Page $X } }
# The source of the skill in hand, without questions. Different skills may lie under its name, so every copy that is no version of a source found already is
# looked for by itself. What has no source cannot be updated anyway; if there are two sources or more, only a person can say which is meant.
# $true: one source, in hand; $G.Written: it was written down when the skill was installed. $false: none, or a person has to choose, from $G.Proved;
# $G.Conflict: they are of different skills (Get-LiesIn). $null: no answer, about one of the copies at least. 'unlike', only with Asked, that is if a
# person is asked next: none but one that was written down and never had this very text. What is to be told of it, in $G: Doubt, why none of Proved was
# chosen; GoneFrom; OtherOne; AsWritten, the source of that last kind; NoText: no copy has a text to go by
function Find-Source([switch]$Asked) {
    $G.Written = $false; $G.Conflict = $false; $G.AsWritten = $null; $silent = $null; $one = $null; $last = $null; $gone = ''; $elsewhere = ''
    $other = ''; $doubt = ''; $G.Unshown = $false; $G.NoTextOf = ''; $G.NoTextAt = ''
    $texts = @{}; $settled = @{}; $from = @(); $rows = @(); $kept = @{ Similar = @(); Lost = @(); Unseen = @() }; $copies = @(Get-Copies $X.Skill)
    $G.NoText = -not @($copies | Where-Object { -not (Test-Textless "$_\SKILL.md") }).Count
    # the text of a clone counts for nothing: its remote says where it is from
    foreach ($c in $copies) { $texts[$c] = if (Test-Path -LiteralPath "$c\.git") { $c } else { try { @(Get-Hashes "$c\SKILL.md")[0] } catch { '-' } } }
    # Some say by themselves where they are from. If one is from another repository than it says, that one is not chosen for a copy beside it either: so
    # these are asked about first.
    $G.OthersKnown = @(); $say = @($copies | Where-Object { (Test-Path -LiteralPath "$_\.git") -or (Get-Record $_ 'github-repo') })
    if ($say.Count -and $say.Count -lt $copies.Count) {
        foreach ($c in $say) {
            $G.OtherOne = ''; if ((Find-Recorded $c) -eq 'silent' -and -not $silent) { $silent = Get-Silence }
            if (-not $other) { $other = $G.OtherOne }
        }
    }
    $differ = @($texts.Values | Select-Object -Unique).Count -gt 1
    foreach ($copy in $copies) {
        if ($settled[$copy]) { continue }
        $same = @($copies | Where-Object { $texts[$_] -eq $texts[$copy] }); foreach ($s in $same) { $settled[$s] = 1 }
        foreach ($k in 'Proved', 'Similar', 'Lost', 'Unseen') { $G[$k] = @() }
        $G.Limit = $null; $last = $null; $noted = $false; $G.OtherOne = ''; $G.Doubt = ''
        switch (Find-Recorded $copy) {
            'yes' { $found = $noted = $true }
            'silent' {
                $found = $null; if (-not $silent) { $silent = Get-Silence }
                if ($Asked -and -not (Test-Hourly $X.host $G.Limit)) { $found = Find-Searched $copy $same }
            }
            'unlike' {
                $G.AsWritten = Get-SourceRow; $G.AgainBy = if (Test-Path -LiteralPath "$copy\.git") { 'enable' } else { 'install' }
                if ($Asked -and -not $differ) { return 'unlike' }; $found = Find-Searched $copy $same
            }
            default { $found = Find-Searched $copy $same }
        }
        if ($null -eq $found -and -not $silent) { $silent = Get-Silence }
        if ($found) {
            $row = @(@(if (-not $noted) { $G.Proved | Where-Object { "$($_.host) $($_.repo)" -eq "$($X.host) $($X.repo)" } }) + @(Get-SourceRow))[0]
            $rows += $row
            $last = @{ Row = $row; Written = $noted; Reason = $G.Reason; Gone = $G.GoneFrom; Other = $G.OtherOne; Proved = $G.Proved }
            if (-not $one) { $one = $last }
            if ($differ) {
                if ((Test-Copies) -eq 'silent' -and -not $silent) { $silent = Get-Silence }
                $same = @(@($copy) + @($X.dir | ForEach-Object { $_.Path }) | Select-Object -Unique); foreach ($s in $same) { $settled[$s] = 1 }
            }
            foreach ($s in $same) { $from += @{ Sure = $true; Folder = $s; Key = Get-SourceKey $row } }
        } else {
            if (-not $gone) { $gone = $G.GoneFrom }; if (-not $elsewhere) { $elsewhere = $X.Elsewhere }
            if (-not $other) { $other = $G.OtherOne }; if (-not $doubt) { $doubt = $G.Doubt }
            foreach ($k in @($kept.Keys)) { $kept[$k] += $G[$k] }; $rows += $G.Proved
            foreach ($c in $G.Proved) { foreach ($s in $same) { $from += @{ Sure = $false; Folder = $s; Key = Get-SourceKey $c } } }
        }
        if ($silent -and -not ($Asked -and -not (Test-Hourly $X.host $G.Limit))) { break }
    }
    if ($differ) { foreach ($k in $Lists + 'Now') { $X[$k] = @() } }
    # Of a copy whose source is not certain nothing is to be asked if it is a version of a source that is. If all that are left may be from the same one,
    # they are one skill, else they are different ones.
    $sure = @{}; $its = @{}; $left = @{}; $has = @{}
    foreach ($f in $from) { if ($f.Sure) { $sure[$f.Key] = 1; $its[$f.Folder] = 1 } }
    foreach ($f in $from) {
        if ($f.Sure -or $its[$f.Folder]) { continue }
        $left[$f.Folder] = 1; if (-not $has[$f.Key]) { $has[$f.Key] = @{} }; $has[$f.Key][$f.Folder] = 1
    }
    $together = [bool]@($has.Keys | Where-Object { $has[$_].Count -eq $left.Count })
    $G.LieIn = @($from | Where-Object { $_.Sure -or ($left[$_.Folder] -and ($sure.Count -or -not $together -or $has[$_.Key].Count -eq $left.Count)) })
    $shown = @{}; foreach ($f in $G.LieIn) { $shown[$f.Key] = 1 }
    $only = { param($Rows) $was = @{}; foreach ($r in $Rows) { $k = Get-SourceKey $r; if (-not $was[$k]) { $was[$k] = 1; $r } } }
    $G.Proved = @(& $only $rows | Where-Object { $shown[(Get-SourceKey $_)] }); foreach ($k in $kept.Keys) { $G[$k] = @(& $only $kept[$k]) }
    $none = -not $sure.Count -and -not $left.Count; $G.Conflict = -not $none -and ($sure.Count -gt 1 -or ($left.Count -and ($sure.Count -or -not $together)))
    $G.GoneFrom = if (-not $G.Conflict) { $gone } else { '' }; $X.Elsewhere = if ($none) { $elsewhere } else { '' }
    $G.OtherOne = if (-not $G.Conflict -and -not $sure.Count) { $other } else { '' }; $G.Doubt = if (-not $G.Conflict -and $left.Count) { $doubt } else { '' }
    if (-not $none) { $G.AsWritten = $null } elseif ($G.AsWritten -and $Asked) { Use-Source $G.AsWritten; return 'unlike' }
    if ($silent) { $X.host = $silent.Host; $G.Limit = $silent.Limit; $G.Cannot = $silent.Cannot; return $null }
    $G.Cannot = ''
    if ($sure.Count -ne 1 -or $left.Count) { return $false }
    if (-not $last -or -not [object]::ReferenceEquals($last, $one)) { Use-Source $one.Row }
    $G.Reason = $one.Reason; $G.GoneFrom = $one.Gone; $G.OtherOne = $one.Other; $G.Written = $one.Written
    if (-not $one.Written) { $G.Proved = $one.Proved }
    $true
}
function Get-Silence { @{ Host = $X.host; Limit = $G.Limit; Cannot = $G.Cannot } }   # of Find-Source: the first that did not answer
function Get-SourceKey($C) { "$($C.host) $($C.repo) $($C.path)".TrimEnd() }
function Get-SourceRow { $c = New-Candidate $X.host $X.repo; $c.path = "$($X.path)"; $c }   # the source in hand as one of the candidates
function Get-LiesIn($C) {   # the programs in which the copies lie that are from this source
    $k = Get-SourceKey $C; Get-FirstTen -Ours @(Get-ProgramsWith @($G.LieIn | Where-Object { $_.Key -eq $k } | ForEach-Object { $_.Folder }))
}
# What is written down, if the copy is from there. It is believed only if the repository that has the name now had the skill when that was
# written down (Test-HeldThen), for a name can go over to somebody else; else $G.OtherOne names it, and the way is that of a skill of which nothing is
# written down. 'yes', 'no', nothing, 'silent', no answer, 'unlike', the skill is there, but it never had this very text
function Find-Recorded($Copy) {
    $G.GoneFrom = ''; $clone = Test-Path -LiteralPath "$Copy\.git"; $G.ByRemote = $false
    if (-not (Get-Recorded $Copy)) { return 'no' }
    if ($clone) {
        $G.ByRemote = $true; if (-not (Test-MayAsk $Copy)) { if (Test-Textless "$Copy\SKILL.md") { return 'no' } }
        else { $r = Invoke-Git $Copy 'cat-file blob HEAD:SKILL.md'; if (-not $r.Code -and (Test-Textless '' $r.Out)) { return 'no' } }
    }
    elseif (Test-Textless "$Copy\SKILL.md") {   # whether the repository had the skill then the log can tell all the same
        $G.NoTextOf = Get-Label; $G.ItsFiles = @('SKILL.md'); if (-not $X.path) { return 'no' }
        $held = Test-HeldThen $Copy "$($X.path)"
        if ($held) { $G.NoTextAt = Get-Page (Get-SourceRow) } elseif ($null -ne $held) { Set-AnotherOne; $G.NoTextOf = '' }
        return 'no'
    }
    $all = Get-TextsNoted $Copy; if ($null -eq $all) { return 'silent' }
    $G.Code = 0; $hint = "$($X.path)"
    if ($clone) {
        # of one that nobody can get at enabling says so: nothing comes from there
        if (-not (Get-Refs)) { if ($G.Code -in 401, 404) { return 'yes' } else { return 'silent' } }
    } else {
        $there = Find-Skill $all $hint
        if ($null -eq $there) { return 'silent' }
        if (-not $there) { if (-not $G.TooMany) { $G.GoneFrom = Get-Label }; return 'no' }
    }
    $proof = Find-Proof $all; if ($proof -eq $false -and $all.Count -and -not $clone) { $proof = Find-InOtherFolders $all }
    if ($null -eq $proof) { return 'silent' }
    $held = Test-HeldThen $Copy $hint
    if ($null -eq $held) { return 'silent' } elseif (-not $held) { Set-AnotherOne; return 'no' }
    if ($proof -or $G.HadThis) { 'yes' } else { if (-not $all.Count) { $G.Unshown = $true }; 'unlike' }
}
# May git be asked about this clone (Set-Starts)? If not, what lies there tells where it is from: its SKILL.md, and when .git was written
function Test-MayAsk($Clone) { Set-Starts $Clone; -not $G.Starts.Why }
function Get-ItsGitFile($Clone, $Kept) {
    $r = Start-Git $Clone "rev-parse --git-path $Kept"
    if (-not $r.Code) { $f = $r.Out.Trim() -replace '/', '\'; if ([IO.Path]::IsPathRooted($f)) { $f } else { "$Clone\$f" } }
}
function Set-AnotherOne { $G.OtherOne = Get-Label; $G.OthersKnown += $G.OtherIs }   # the repository in hand is not the one that was written down
# The texts by which the copy shows that it is from the source in hand, as Find-Proof takes them. gh has written into the file, so its text is
# asked for in the folder that its lines name; of a clone it is what git knows from there, and its latest commit. $null: no answer
function Get-TextsNoted($Copy) {
    if ($X.FromGh) {
        $G.ItsFiles = @('SKILL.md'); $tree = "$(Get-Record $Copy 'github-tree-sha')"; if ($tree -cnotmatch '^[0-9a-f]+$') { return , @() }
        $then = Get-List $tree ''; if ($null -eq $then) { return $null }
        if ($then) { $G.ItsFiles = @($then | ForEach-Object { $_.File } | Select-Object -First 50) }
        return , @($then | Where-Object { $_.File -ceq 'SKILL.md' } | ForEach-Object { $_.Hash })
    }
    if ((Test-Path -LiteralPath "$Copy\.git") -and (Test-MayAsk $Copy)) {
        $at = @('HEAD') + @(Get-GitLines $Copy 'for-each-ref --count=20 --format=%(refname) refs/remotes/origin')
        return , @($at | ForEach-Object {
            $r = Invoke-Git $Copy "rev-parse -q --verify `"${_}:SKILL.md`""; if (-not $r.Code) { $r.Out.Trim() }
        } | Select-Object -Unique)
    }
    , @(try { Get-Hashes "$Copy\SKILL.md" } catch { })
}
# when was it written down where the copy is from (First), and when was the skill last fetched there (Last)? In seconds; 0: nobody can tell.
# Text: of a clone, what it had then
function Get-NotedWhen($Copy) {
    $first = $last = 0L; $text = @()
    if ($X.FromGh) {   # gh writes no date, but it has written the files, and a person may have changed one since
        $first = $last = [long]($G.ItsFiles | ForEach-Object { Get-TimeOf (Join-File $Copy $_) } | Where-Object { $_ } | Measure-Object -Minimum).Minimum
    } elseif (Test-Path -LiteralPath "$Copy\.git") {
        # its journal begins with the cloning. If the remote is another one by now, nobody can tell since when
        $journal = @(try { [IO.File]::ReadAllLines((Get-ItsGitFile $Copy 'logs/HEAD')) } catch { }); $line = $journal[0]
        if ("$line" -match '^[0-9a-f]* ([0-9a-f]*) .*> ([0-9]+) [-+][0-9]+.clone: from (.*)$') {
            $at = $Matches[1]; $when = [long]$Matches[2]; $from = $Matches[3]; $was = Get-SourceRow
            try { Read-Address (Get-AsPage $from); if ("$($X.host) $($X.repo)" -eq "$($was.host) $($was.repo)") { $first = $when } } catch { }
            Use-Source $was
            if ($first -and -not (Test-MayAsk $Copy)) {   # was it cloned from the main branch, and is what lies there of that day?
                $line = try { @([IO.File]::ReadAllLines((Get-ItsGitFile $Copy 'logs/refs/remotes/origin/HEAD')))[0] } catch { }
                if ("$line" -match '^[0-9a-f]* ([0-9a-f]*) ' -and $Matches[1] -eq $at -and $journal.Count -eq 1) {
                    $last = $first; $text = @(try { Get-Hashes "$Copy\SKILL.md" } catch { })
                }
            } elseif ($first -and -not (Invoke-Git $Copy "rev-parse -q --verify ${at}:SKILL.md").Code -and
                -not (Invoke-Git $Copy "merge-base --is-ancestor $at refs/remotes/origin/HEAD").Code) {
                $last = $first; $text = @(Get-GitLines $Copy "rev-parse -q --verify ${at}:SKILL.md")
            }
        } elseif ("$line" -notmatch '^0000000') {   # git clears it in time; then a file tells that it writes at the beginning and never again
            $first = Get-TimeOf (Get-ItsGitFile $Copy 'description')   # what was begun here is no clone
        }
    } else {
        $last = Get-Seconds (Get-InstallerSays 'updatedAt'); $first = Get-Seconds (Get-InstallerSays 'installedAt'); if (-not $first) { $first = $last }
        if (-not $first) { $first = $last = Get-TimeOf "$Copy\SKILL.md" }
    }
    @{ First = $first; Last = $last; Text = $text }
}
function Get-TimeOf($File) {   # when it was written, in seconds; 0: it is not there
    try { if (Test-File $File) { return ([DateTimeOffset][IO.File]::GetLastWriteTimeUtc($File)).ToUnixTimeSeconds() } } catch { }
    0L
}
# Is the repository in hand the one that was written down? Not if it is younger than that, nor if by its host's log it did not have the skill then. An
# hour is left, for the clock of this computer may be wrong. What nobody can tell is no reason against it. HadThis: it had then the very text that was
# cloned, which its history may have lost since. $null: no answer
function Test-HeldThen($Copy, $Hint) {   # Hint: the folder that was written down
    $G.HadThis = $false; $G.OtherIs = "$($X.host) $($X.repo)"; $noted = Get-NotedWhen $Copy; if (-not $noted.First) { return $true }
    $was = Get-SourceRow; $pool = Get-Settled @(Get-SourceRow); $held = $null; $G.Untold = $false
    if ($pool -and (Set-Clock $pool)) { $held = Test-HeldByLog $pool[0] $noted $Hint }
    Use-Source $was; $held
}
# for Test-HeldThen. It stood then where it is now or was before, as far as that was read, or where it was noted
function Test-HeldByLog($Row, $Noted, $Hint) {
    $G.OtherIs = "$($Row.host) $($Row.repo)"   # it may have another name by now
    if ($Row.Born -gt $Noted.First + 3600) { return $false }
    if (-not $Noted.Last) { return $true }
    $minutes = [Math]::Max(0, [long][Math]::Truncate(($G.Now - $Noted.Last) / 60) - 60); Use-Source $Row
    $rows = @($Row); if ($Hint -cne $Row.path -and ($Hint -or (Get-InstallerSays 'skillPath'))) { $r = $Row.PSObject.Copy(); $r.path = $Hint; $rows += $r }
    if ($X.host -eq 'gitlab.com') { $at = Get-Pushed ($G.Now - $minutes * 60); if ($null -eq $at) { return $null } elseif (-not $at) { return $true } }
    $G.Wanted = $Noted.Text
    $told = Get-Then $rows @(for ($i = 0; $i -lt $rows.Count; $i++) { @{ Of = $i; Minutes = $minutes; Point = 'then' } })
    if ($null -eq $told) { if ($G.Untold) { return $true } else { return $null } }
    if (-not @($told | Where-Object { $_.State })) { return $false }
    $G.HadThis = @($told | Where-Object { $_.State -eq 2 }).Count -gt 0
    # A branch made anew answers with its first state, whenever one asks.
    $days = [long][Math]::Truncate(($G.Now - $Noted.Last) / $Day); if ($X.host -ne 'github.com' -or $days -le 0) { return $true }
    $then = Get-Logged $days; if ($null -eq $then) { return $null }
    $start = Get-Logged 9999; if ($null -eq $start) { return $null }
    if (-not $then -or $then -ne $start) { return $true }
    $since = Get-BranchBorn; if ($null -eq $since) { return $null }
    -not $since -or $since -le $Noted.Last + 3600
}
function Find-Searched($Copy, $Same) {   # the chosen one of those who are proved, for the copies with the Same text. $false: none, $null: no answer
    if ($X.Elsewhere -or $G.ByRemote) { return $false }
    $G.Limit = $null; if (-not (Search-Source "$Copy\SKILL.md")) { return $null }
    $chosen = Select-Proved
    if ($null -eq $chosen) { return $null }
    if ($chosen) {
        if ("$($X.host) $($X.repo)" -notin $G.OthersKnown) { return Test-OtherFiles $Same }
        # one that was called another one than the one written down has not become its author by standing there for long
        $G.Doubt = ''; return $false
    }
    $lost = @($G.Lost | Where-Object { -not $_.Fork })   # a fork passes for having had it if a relative has
    if (-not $G.Proved -and $lost -and -not $G.GoneFrom) { $G.GoneFrom = Get-Label $lost[0] }
    $false
}
# One was chosen by SKILL.md alone. Has a copy another file just as another one of the proved has it, and the chosen one never had it so? Then the
# copy is from there, and nobody is chosen. What neither of them had is the person's own. $false: so it is, $G.Doubt says it, $null: no answer
function Test-OtherFiles($Copies) {
    if (@($G.Proved).Count -lt 2) { return $true }
    $winner = Get-SourceRow   # a counted question for each of the others
    $rivals = @($G.Proved | Where-Object { "$($_.host) $($_.repo)" -ne "$($winner.host) $($winner.repo)" } |
        Sort-Object Installs -Descending | Select-Object -First 5)
    foreach ($copy in $Copies) {
        if (Test-Path -LiteralPath "$copy\.git") { continue }
        $is = Test-FilesOfRivals $copy $winner $rivals
        foreach ($k in $Lists + 'Now') { $X[$k] = @() }   # a person may choose another one, and then nothing of this is true
        if ($null -eq $is) { return $null }   # its host is named then
        Use-Source $winner; if (-not $is) { return $false }
    }
    $true
}
function Test-FilesOfRivals($Copy, $Winner, $Rivals) {   # the same for this copy. What of it the chosen one has or had is found out as in Find-Base
    foreach ($k in $Lists + 'Now') { $X[$k] = @() }
    $c = New-Comparison $Copy $G.Wanted $true; $mine = $false
    Use-Source $Winner; if ($null -eq (Find-Proof $c.Texts) -or -not (Add-Spans $c)) { return $null }
    $now = Get-Moment $X.path; if ($null -eq $now) { if (-not $G.Cut) { return $null }; $now = @() }
    Join-Fit $c $now
    while ($file = Get-OddOne $c) {
        $c.Asked[$file] = 1; $ever = Test-AuthorEver $c $file; if ($null -eq $ever) { return $null } elseif (-not $ever) { $mine = $true }
    }
    if (-not $mine -and -not (Test-Unnamed $c)) { return $true }
    foreach ($r in $Rivals) {
        Use-Source $r; $then = Get-List 'HEAD' $X.path; if ($null -eq $then) { if (-not $G.Cut) { return $null }; $then = @() }
        $file = Find-JustSo $c $Winner $then
        if ($null -ne $file -and -not $file) {   # perhaps it had them when it had this text
            Use-Source $r; $hit = Find-Proof $c.Texts; if ($null -eq $hit) { return $null } elseif (-not $hit) { continue }
            $then = Get-List $hit.Commit $hit.Folder; if ($null -eq $then) { if (-not $G.Cut) { return $null }; $then = @() }
            $file = Find-JustSo $c $Winner $then
        }
        if ($null -eq $file) { return $null } elseif (-not $file) { continue }
        $G.Doubt = "$(Get-Label $Winner) was the first to publish this SKILL.md, but $(Get-Shown $file) of your copy is that of $(Get-Label $r)."
        return $false
    }
    $true
}
# a file in the List of a rival that the copy has just so, and the chosen one never had; '': there is none, $null: no answer
function Find-JustSo($C, $Winner, $List) {
    Add-Names $C $List; Use-Source $Winner; $known = Get-Known $C
    foreach ($e in $List) {
        if ($e.File -ceq 'SKILL.md' -or $e.Hash -notin $C.Its[$e.File] -or $known["$($e.Hash) $($e.File)"]) { continue }
        if (Test-Spoilt (Join-File $C.Folder $e.File)) { continue }
        if ($C.Asked[$e.File]) { return $e.File }
        $C.Asked[$e.File] = 1
        # not by Test-AuthorEver at once: of a file that never was GitHub's feed knows nothing, and the next question would be a counted one
        $r = Send-One (Get-ChangesPage $(if ($X.path) { "$($X.path)/$($e.File)" } else { $e.File }))
        if (-not $r -and $G.Code -ne 404) { return $null }
        if (-not $r -or -not (Test-Changes $r)) { return $e.File }
        $ever = Test-AuthorEver $C $e.File; if ($null -eq $ever) { return $null } elseif (-not $ever) { return $e.File }
    }
    ''
}
# for one that was not found: it may lie in a repository that has been read for another skill since. What the searches by name have said is
# not asked again. As Find-Source; 'same': there is nothing new
function Search-Again {
    $was = $G.Asked[$X.Skill]; if (-not $was) { return 'same' }
    foreach ($c in @(Get-Copies $X.Skill)) {
        $G.Wanted = @(Get-Hashes "$c\SKILL.md"); if (-not $was.Hand.ContainsKey($G.Wanted[0])) { continue }
        $hand = $was.Hand[$G.Wanted[0]]; if (@(Get-AtHand | Where-Object { $_ -notin $hand })) { return Find-Source }
    }
    'same'
}
function Get-WhyLeft($Result) {   # Result of Find-Source: why one without a proved source cannot be updated; nothing if it was only not found
    if ($X.Elsewhere) { "$(Get-Foreign), so it cannot be updated." }
    elseif ($null -eq $Result -or $null -ne $G.Limit) {
        "$(Get-WhyNot).$(if ($null -eq $G.Limit -and -not $G.Cannot) { ' Try again later.' })"
        if ($null -eq $Result) { Get-ProvedAnyway }
    }
}
# Where a host's silence keeps the program from choosing, those that are proved are shown all the same, with their commands.
function Get-ProvedAnyway { if ($G.Proved) { $text = @(Get-Unknown -Partly); $text[0] = Get-Capital $text[0]; $text } }
# one of many: what is written down of it if it is enabled, else its source. 'yes'; 'no': none, $G.Source has what Find-Source said; 'link': left
# out, which has been said; 'limit': GitHub's limit has come
function Start-OneOf($Skill, $Nth) {
    Start-Skill $Skill; $G.Limit = $null
    if (Test-Enabled $Skill) { [void](Read-State "$Root\$Skill"); $X.id = ''; return 'yes' }
    if (-not (Get-Copy $Skill -Straight)) { Write-Out "$($Skill): left out, it is a link to where somebody develops it."; return 'link' }
    Show-Busy "$($Skill): looking for where to update it from$Nth"
    $G.Source = Find-Source
    $why = if ($G.Source) { Get-AllApart }; if ($why) { Write-Out "$($Skill): left out, it is $(Get-WhyApart $why)."; return 'link' }
    if ($G.Source) { 'yes' } elseif (Test-Hourly $X.host $G.Limit) { 'limit' } else { 'no' }
}
function Get-AllApart {   # do all copies of the skill in hand lie in checkouts of its source, which is in hand too? Returns why they are left alone
    $why = ''; foreach ($d in @(Get-Copies $X.Skill -Straight)) { $why = Get-Apart $d $X.Skill; if (-not $why) { return } }; $why
}
# one that is enabled, in hand as if it had been enabled anew and nothing had been done. $false: that would do something
function Test-AsItWas($Skill) {
    Start-Skill $Skill; if (-not (Read-State "$Root\$Skill")) { return $false }
    $G.StateWas = @(Read-Lines "$Root\$Skill\state")
    $X.WasEnabled = $true; $X.Given = $X.there; $G.DaysBefore = ''; $G.Woken = $false; $G.Finished = $false; $G.AnyMoved = $false
    $G.Odd = @(Get-AllUnlike)
    if ("$($G.Days)" -or $X.ToMend -or (Test-Asleep $Skill) -or (Test-OverAWeek $(if ($X.checked) { $X.checked } else { $X.day }))) { return $false }
    if (@($X.dir | Where-Object { $_.Was -ne 'ok' }) -and (-not $X.waiting -or "$($X.seen)" -eq '0')) { return $false }   # it was broken off
    Find-WhereTheyLie $Skill; -not @($G.Lie[$Skill] | Where-Object { $_.Word -eq 'unseen' })
}
function Enable-All {
    $later = [ordered]@{}; $stopped = ''; $G.Patient = $true; $skills = @(Get-Skills)
    if (-not $skills) { throw "no skills were found in the folders of known programs. $OnlyHome Nothing was changed." }
    foreach ($s in $skills) {
        if (-not (Test-Name $s)) { Write-Out "$($s): left out, its name has characters that are not allowed."; continue }
        if ((Test-Enabled $s) -and (Test-AsItWas $s)) { Write-Answer -Many; continue }
        Start-Skill $s; Show-Busy "$($s): looking at what is there"
        if (-not (Test-Enabled $s) -and ($pin = Get-Pin @(Get-Copies $s -Straight))) {
            Write-Out "$($s): left out, $(Get-PinTold $pin).$($pin.Later) To enable its updates all the same: $(Get-HowAgain enable $s)"
            continue
        }
        $a = Start-OneOf $s
        if ($a -eq 'yes') { Enable-OneOfAll } elseif ($a -eq 'limit') { $stopped = "$($s): $(Get-WhyNot). The same command will go on from here."; break }
        if ($a -ne 'no') { continue }
        $text = @(Get-WhyLeft $G.Source); if (-not $text) { $text = @(Get-Unknown) }
        # Of one that nobody was proved for it is said at the end: another skill's repository may have it.
        if ($X.Elsewhere -or $G.Proved) { $text[0] = "$($s): $($text[0])"; Write-Out $text } else { $later[$s] = $text }
    }
    foreach ($s in @($later.Keys)) {
        Start-Skill $s; $G.Limit = $null; $G.GoneFrom = ''; $found = Search-Again; $text = @()
        if ($found -eq $true) { Enable-OneOfAll; continue }
        if ('same' -ne $found) { $text = @(Get-WhyLeft $found); if (-not $text -and $G.Proved) { $text = @(Get-Unknown) } }
        if (-not $text) { $text = @($later[$s]) }
        $text[0] = "$($s): $($text[0])"; Write-Out $text
    }
    if ($stopped) { Write-Out $stopped }
    $names = @($skills | Where-Object { -not (Test-Enabled $_) }); if ($names) { Write-Out "Not enabled, for the reasons above: $($names -join ', ')." }
    # Said once for all of them, without a command that an agent would run.
    Find-WhereTheyLie; $on = @(Get-Enabled); $names = @(Get-Lacking $on)
    if ($names) {
        Write-Out "These have a folder here, but not all of these skills: $($names -join ', '). Only if one is wanted there too: the command install puts it there, with the address of its page and the names of the programs."
    }
    if ($on) { Write-Out $FoundLater }
    if ($stopped -or -not $on) { $G.Exit = 1 }
}
function Enable-OneOfAll {
    try {
        Enable-Skill; Write-Answer -Many; if (-not (Test-AllWell) -and -not @($X.dir | Where-Object { $_.Was -eq 'ok' })) { $G.Exit = 1 }
    } catch { Write-Refusal $_; $G.Exit = 1 }
    Assert-NotBroken
}
function Show-Status {
    $on = @(Get-Enabled)
    if (-not $on) { Write-Out "Automatic updates are not enabled for any skill yet. To begin: $(Get-How)" }
    Find-WhereTheyLie
    foreach ($s in $on) {
        if (-not (Read-State "$Root\$s")) {
            if (Test-File "$Root\$s\state") {
                Write-Out "$($s): what this program has written down about it is damaged, so nothing is updated. To enable its updates again: $(Get-How enable $s)"
            }
            continue
        }
        $unlike = @(Get-AllUnlike)
        Write-Out (Get-Rows $s), "    updated from $(Get-Label)$(if ($X.there) { ", folder $(Get-Shown $X.there)" })",
            "    $(if (-not $G.Instead[$s]) { "$(Get-Outcome); " })the wait is $($X.days) $(Get-DayWord); last checked $(
                if ($X.checked) { $X.checked } elseif ($X.day) { $X.day } else { 'never' })"
        Write-Out @(Get-LongAgo | ForEach-Object { "    $_" })
        if ($X.host -eq 'github.com' -and $X.changed) {
            Write-Out "    $(
                if (@($X.dir | Where-Object { $_.Was -eq 'ok' })) { 'the last update' } else { 'the new version' }
            ): https://github.com/$($X.repo)/compare/$($X.changed)"
        }
        Write-Out @(@(Get-ToCome) + @(Get-LeftAlone) | ForEach-Object { "    $_" })
        foreach ($l in $unlike) { Write-Out "    $l" }
        foreach ($d in $X.dir) {
            if (Test-LinkAt $d.Path) { continue }; $m = @(Get-StillAway $d.Path); if (-not $m.Count) { continue }
            $before = if ($m.Count -gt 1) { " What was moved before that: $(Get-Short "$($d.Path)\$NoteName")." }
            Write-Out "    $(Get-MovedText $d.Path $m[-1].Names $m[-1].To)$before"
        }
    }
    $awake = @($on | Where-Object { -not (Test-Asleep $_) })   # where the scheduler starts none of them there is no next check
    Write-Out '', "$Name $Version$(if ($awake) { Get-OwnNews })"
}
function Test-OverAWeek($Date) { $Date -and [string]::CompareOrdinal($Date, (Get-Text ((Get-Now) - 7 * $Day) 'yyyy-MM-dd')) -lt 0 }   # ago
# the remark on a last check more than a week ago. Of a task that is off the row says it, and unless the author has removed the skill, what helps
function Get-LongAgo {
    $seen = if ($X.checked) { $X.checked } else { $X.day }; $sleeps = Test-Asleep $X.Skill
    if (-not (Test-OverAWeek $seen) -or ($sleeps -and -not $X.gone)) { return }
    # else the reason stands there already: no answer, or the task
    $known = $sleeps -or $X.error -or @($X.wrong | Where-Object { $_.Word -eq 'again' })
    $why = if (-not $known) { ' Perhaps this computer has been off since, or the scheduler does not start its task.' }
    # Enable-Skill checks at once and makes the task anew, but refuses where there is no copy that could be the skill.
    $helps = if (@($G.Lie[$X.Skill] | Where-Object { $_ -and $_.Word -ne 'other' })) { " To check now: $(Get-How enable $X.Skill)" }
    "The last check was more than a week ago.$why$helps"
}
function Get-OwnNews {   # to stand behind the version: what the daily starts have noted of a new one of the program itself. No host is asked
    # a start that was killed may have put it in place without noting that
    if (-not (Read-State $Itself) -or -not $X.waiting -or $X.waiting -eq (Get-FileBlob $Self)) { return }
    $X.days = $Wait; if ($X.refused) { $X.refused = 'it is broken, or older than this one' }
    ": $(Get-WhatWaits). What has changed: https://github.com/$Owner/$Name/commits/main/$Name.ps1"
}
# Whatever moment it is killed at, "leaving" is still there, the state under another name, and whoever has the lock or comes next goes on from it
# (Begun): without it nobody would know of the task, nor of what was broken off. Returns what to say if the skill is in none of its folders.
function Disable-Skill($Skill, [switch]$Begun) {
    Suspend-Break; $keep = $X.Clone(); $G.Finished = $false; Set-AllTold $Skill
    try {
        $folder = "$Root\$Skill"; $file = "$folder\state"
        # A run that is going on stops when it sees this. Another command may be doing the same.
        try { if (-not $Begun -and (Test-File $file)) { Move-Over $file "$folder\leaving" } }
        catch { if (Test-File $file) { throw "automatic updates of $Skill stay enabled: $(Get-InUse (Get-Short $file))." } }
        $quiet = Wait-Lock $folder
        # it was killed between the two steps of Save-State
        if ($quiet -and (Test-File "$folder\leaving") -and (Test-File $file)) { Move-Over $file "$folder\leaving" }
        if ($quiet) { Restore-State $folder }
        $known = Read-State $folder 'leaving'; $X.Skill = $Skill; $G.Ended = $quiet -and $known
        if ($quiet) {   # else somebody may be putting files there
            $lines = @(Resume-All); Add-ToldThen; $G.Finished = Test-WasDone $Skill; Set-AllTold $Skill
            foreach ($line in $lines) { Write-Out "$($Skill): $line" }
            $G.Mixed += @($X.dir | Where-Object { (Test-HalfUpdated $_) -and -not (Test-File "$($_.Path)\SKILL.md") } | ForEach-Object { $_.Path })
            foreach ($d in $G.Mixed) {
                if (-not (Test-File "$d\SKILL.md")) {
                    Write-Out "$($Skill): what was being done in $(Get-Short $d) was broken off, and its SKILL.md is not there, so no program sees the skill. To have it there, look whether anything of yours is in that folder, delete it, and install the skill anew."
                    continue
                }
                Write-Out "$($Skill): an update was broken off in $(Get-Short $d), so some of its files may be of another version, or not there. To have all of one version, enable its updates once more, or install it anew."
            }
            foreach ($d in $X.dir) {
                if (-not (Test-Begun $d.Path)) { continue }
                if (-not (Test-File "$($d.Path)\SKILL.md")) {
                    $G.Mixed += $d.Path
                    Write-Out "$($Skill): an update was broken off in $(Get-Short $d.Path), and its SKILL.md is not there, so no program sees the skill. git status tells there how to bring it back."
                } else {
                    Write-Out "$($Skill): some of the files in $(Get-Short $d.Path) may be of the new version already. To have all of one version, enable the updates once more when nothing is in the way any longer, or see what git status says there."
                }
            }
            # Of the program's own skill it stays known what was put where: by that Uninstall-Program knows it again, after a disable too
            if ($known -and $Skill -eq $Name -and "$($X.id)" -eq $Number) {
                $put = @($X.file | ForEach-Object { "file $($_.Mode) $($_.Hash) $($_.File)" }) + @($X.dir | ForEach-Object { "dir $($_.Path)" })
                try { Write-Bytes "$Itself\own_skill" $Utf8.GetBytes(($put -join "`n") + "`n") } catch { }
            }
            try { Remove-Plans } catch { }
            foreach ($d in $X.dir) { if (-not (Test-Path -LiteralPath "$($d.Path)\.git")) { try { Clear-Stages $d.Path; Remove-Empty $d.Path } catch { } } }
        }
        $its = @($X.dir | Where-Object { $_.Was -notin $Giving })
        if ($known -and -not @($its | Where-Object { Test-File "$($_.Path)\SKILL.md" })) {
            if ($quiet -and $G.Mixed) { 'What is there of it is not whole.' }
            elseif (-not $X.dir -or @($its | Where-Object { $_.Was -ne 'add' })) { 'It is in none of its folders any more.' }
            else { 'It had not been installed yet.' }
        }
        # Not if another start has finished this meanwhile: somebody may have enabled it anew by now.
        if (-not (Test-File $file) -and ($quiet -or (Test-File "$folder\leaving"))) { Unregister-Task $Skill }
        # Where another start is still at work that one does the rest.
        if ($quiet) { if (Test-File $file) { Unlock-Folder } else { Remove-Rest $folder } }
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; Resume-Break }
}
function Resume-Skill($Skill) {   # before an address is given what was broken off comes to its end. No host is asked
    $folder = "$Root\$Skill"; if (-not (Test-File "$folder\state") -or -not @(@(Read-Lines "$folder\state") -cmatch '^dir (?!ok )')) { return }
    Suspend-Break; $keep = $X.Clone(); $quiet = $false
    try { $quiet = Wait-Lock $folder; if ($quiet -and (Read-State $folder)) { [void]@(Resume-All); Add-ToldThen; try { Save-State } catch { } } }
    finally { if ($quiet) { Exit-Skill $folder }; $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; Resume-Break }
}
# states that are not whole, before anybody reads one. If a start is at work on the skill, it has done it itself
function Restore-All {
    if (-not (Test-Folder $Root)) { return }
    foreach ($d in [IO.Directory]::GetDirectories($Root)) {
        if (-not (Test-File "$d\state") -or $d -eq $Itself -or (Test-Enabled ([IO.Path]::GetFileName($d))) -or -not (Lock-Folder $d)) { continue }
        try { Restore-State $d } finally { Exit-Skill $d }
    }
}
# what a Disable-Skill that was killed has left
function Complete-Leaving {
    if (Test-Folder $Root) {
        foreach ($d in [IO.Directory]::GetDirectories($Root)) {
            if (-not (Test-File "$d\leaving")) { continue }
            $s = [IO.Path]::GetFileName($d); $nowhere = Disable-Skill $s -Begun
            # else another command is at it right now
            if ($G.Ended) { Write-Out "Automatic updates of $s are disabled: that had been broken off before.$(if ($nowhere) { " $nowhere" })" }
            Write-Out @(Get-ToldThen)
        }
    }
}
$EndedFirst = 'What had been broken off was finished first'
function Get-HowItStays($Nowhere) { "$(if ($G.Finished) { "$EndedFirst. " })$(if ($Nowhere) { $Nowhere } else { 'The skill itself stays where it is.' })" }
function Disable-One($Skill) {
    $on = @(Get-Enabled)
    if (-not $Skill -or $on -notcontains $Skill) {
        if (-not $on) { throw 'automatic updates are not enabled for any skill.' }
        throw "$(if ($Skill) { "automatic updates of $Skill are not enabled. " })Say which one: $(Get-How disable '<skill>'). They are enabled for: $on"
    }
    $nowhere = Disable-Skill $Skill
    Write-Out "Automatic updates of $Skill are disabled. $(Get-HowItStays $nowhere)"
    Write-Out @(Get-ToldThen); Write-StillHere
}
function Write-StillHere {   # when the last one was disabled
    if (-not @(Get-Enabled)) { Write-Out "This program itself is still there. To delete it too: $(Get-How uninstall)" }
}
function Disable-All {
    $on = @(Get-Enabled); if (-not $on -and $command -eq 'disable') { Write-Out 'Nothing was changed: automatic updates are not enabled for any skill.' }
    foreach ($s in $on) {
        $nowhere = Disable-Skill $s
        Write-Out "Automatic updates of $s are disabled.$(if ($nowhere -or $G.Finished) { " $(Get-HowItStays $nowhere)" })"; Write-Out @(Get-ToldThen)
    }
    if ($on -and $command -eq 'disable') { Write-StillHere }
}
# The program's own skill for agents goes with it where it is still as this program has put it there, file by file. Returns where it went from (Gone) and
# where it still is (Left)
function Remove-OwnSkill {
    $put = @(try { Read-Lines "$Itself\own_skill" } catch { }); $X.Skill = $Name
    $its = @($put -cmatch '^file ' | ForEach-Object { $k = $_ -split ' ', 4; @{ Hash = $k[2]; File = $k[3] } })
    $gone = @(); $left = @(); $unknown = @(); $notes = @()
    foreach ($d in @(Get-Copies $Name -Straight)) {
        if ($put -notcontains "dir $d") { $unknown += $d; continue }
        if (Test-AsPutThere $d $its) {
            Clear-Note $d   # else it stays there alone, for it says where files of the person's are
            foreach ($f in $its) { try { Invoke-Patiently { [IO.File]::Delete((Join-File $d $f.File)) } } catch { } }
            foreach ($in in @([IO.Directory]::GetDirectories($d, '*', 'AllDirectories') | Sort-Object Length -Descending) + $d) { Remove-Empty $in }
            if ((Test-File "$d\$NoteName") -and -not (Test-File "$d\SKILL.md")) { $notes += "$d\$NoteName" }
        }
        if (Test-There "$d\SKILL.md") { $left += $d } else { $gone += $d }
    }
    @{ Gone = $gone; Left = $left; Unknown = $unknown; Notes = $notes }
}
function Test-AsPutThere($Folder, $Its) {   # has it all these files, as they are there, and no other but our note?
    try { $all = @([IO.Directory]::GetFiles($Folder, '*', 'AllDirectories') | Where-Object { $_ -ne "$Folder\$NoteName" }) } catch { return $false }
    if ($all.Count -ne $Its.Count) { return $false }
    -not @($Its | Where-Object { $f = Join-File $Folder $_.File; (Test-LinkAt $f) -or (Test-Behind $Folder $_.File) -or -not (Test-Same $f $_.Hash) })
}
$NotHere = 'the program is not installed, so automatic updates are not enabled for any skill. Nothing was changed.'
function Uninstall-Program {   # of all that may be there, whatever of it is missing: many people delete the folder first
    $wasHere = Test-Path -LiteralPath $Root; $on = @(Get-Enabled); Disable-All
    $tasks = @(Get-Tasks); $went = @(if ($on -or $tasks) { "its tasks in the system's scheduler" })
    foreach ($t in $tasks) { Unregister-ScheduledTask -TaskName $t -Confirm:$false }
    $old = Get-UserPath; $new = @($old -split ';' | Where-Object { (Get-PathFolder $_) -ne $Bin }) -join ';'
    if ($new -cne $old) { Set-UserPath $new; $went += "the folder $(Get-Short $Bin) in the PATH variable of your account" }
    $skill = Remove-OwnSkill
    try { Invoke-Patiently { Remove-Folder $Itself } 10 } catch { }
    if (Test-Folder $Itself) { throw "$(Get-Unbroken $Itself) is in use and could not be deleted. Repeat the command in a few minutes." }
    Remove-Folder $Bin
    $took = $false; foreach ($f in "$HomeBin\$Name.cmd", "$HomeBin\$Name") { if (Test-Starter $f) { [IO.File]::Delete($f); $took = $true } }
    if ($took) { $went += "its starters in $(Get-Short $HomeBin)" }
    if ($took -and -not (Test-LinkAt $HomeBin)) { try { [IO.Directory]::Delete($HomeBin) } catch { } }   # if it is empty; of a link it would delete the link
    if (-not $wasHere -and -not $went) { throw $NotHere }
    $stay = 'The skills stay where they are.'
    if ($skill.Gone) { $went += "its skill for agents in $(@(Get-ProgramsWith $skill.Gone) -join ', ')"; $stay = 'The other skills stay where they are.' }
    $read = ' If it is the skill about this program, agents still read there of a program that is gone; delete it by hand then.'
    foreach ($d in $skill.Left) { Write-Out "$(Get-Short $d) was left: it is not as this program has put it there.$read" }
    foreach ($d in $skill.Unknown) { Write-Out "$(Get-Short $d) was left: nothing tells any more whether this program has put it there.$read" }
    foreach ($f in $skill.Notes) { Write-Out "$(Get-Short $f) was left: it says where your former files are." }
    Remove-Empty $Root
    Write-Out "The program is gone$(if ($went) { ", and with it: $($went -join ', ')" }). $stay"
}

# ---- The screen. Only the dialogue and install without programs draw on it: whatever is started by an agent neither asks nor moves ----
function Write-Screen($Text) {   # what Get-Green has marked is green
    $green = $false
    foreach ($part in $Text -split '[\x01\x02]') {
        if ($part) {
            try { if ($green) { [Console]::ForegroundColor = 'DarkGreen' }; $Host.UI.Write($part) } finally { if ($green) { [Console]::ResetColor() } }
        }
        $green = -not $green
    }
}
function Get-Green($Text) { if ($Painted) { "$([char]1)$Text$([char]2)" } else { $Text } }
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
# was Ctrl+C pressed while it is held?
function Test-Break { try { while ([Console]::KeyAvailable) { if ([int][Console]::ReadKey($true).KeyChar -eq 3) { $G.Broken = $true } } } catch { }; $G.Broken }
function Assert-NotBroken { if ($G.Broken) { throw [OperationCanceledException]::new() } }

# The screen is kept to one place: what comes next takes the place of the question that was answered, and results stay (docs/dialogue.md). $G.Drawn has
# what was written since the last result. Nothing of anybody else's may ever go, so it is counted rather too low than too high: a letter that is
# not ASCII may take no room, and a line that fills the window to its edge does not always begin a new one.
function Get-Wide { try { if ([Console]::WindowWidth -gt 20) { return [Console]::BufferWidth } } catch { }; 0 }   # 0: lines are not broken there
function Add-Drawn($Texts) {
    $wide = Get-Wide; $n = 0
    foreach ($t in $Texts) { $n += 1 + [Math]::Floor([Math]::Max(0, ($t -replace '[^\x20-\x7e]').Length - 1) / [Math]::Max(1, $wide)) }
    $G.Drawn += @{ Wide = $wide; Lines = $n }
}
# the question on the screen goes, with all that belongs to it. Not if the window has another width by now: the lines are others then
function Clear-Question {
    Hide-Busy; $drawn = $G.Drawn; $G.Drawn = @(); $wide = Get-Wide
    if (-not $drawn.Count -or -not $wide -or $env:TERM -eq 'dumb' -or @($drawn | Where-Object { $_.Wide -ne $wide }).Count) { return }
    $end = [Console]::CursorTop; $n = 0; foreach ($d in $drawn) { $n += $d.Lines }; $y = [int][Math]::Max(0, $end - $n)
    [Console]::SetCursorPosition(0, $y); [Console]::Write(' ' * (($end - $y) * $wide)); [Console]::SetCursorPosition(0, $y)
}
function Add-Notice { $G.Notices += @($args | ForEach-Object { $_ }) }   # helps with the next question, stands above it and goes with it
function Write-Remark($Text) { Write-Out $Text -OfQuestion }   # under the question that is on the screen, to a wrong answer

# A question: "New-Question LINES", then an "Add-Row" for each answer that has a number, $G.Ask.Under for what stands below them, and
# "Read-Reply". Back: the words for -1; Wants: one number, many, or days, a number from 0 to 30; Address: may it be an address? Help:
# the function that explains this question.
function New-Question {
    $above = @(if ($G.Notices) { '' }) + $G.Notices; $G.Notices = @()
    $G.Ask = @{ Lead = $above + '' + @($args | ForEach-Object { $_ }); Rows = @(); Under = @(); Back = 'Back'; Wants = 'one'; Address = $false; Help = ''
        Helped = @() }
}
function Add-Row($Text, $Remark) { $G.Ask.Rows += @{ Name = $Text; Remark = $Remark } }
function Show-Question {   # in the place of the last one. Helped: what was explained is seen with it
    Clear-Question; $a = $G.Ask; $n = 0
    $w = [int]($a.Rows | Where-Object { $_.Remark } | ForEach-Object { $_.Name.Length } | Measure-Object -Maximum).Maximum
    Write-Out -OfQuestion (@(if ($a.Helped) { '' }) + $a.Helped + @($a.Lead) + @(if ($a.Back) { "  -1) $($a.Back) (or Esc)" }) + @($a.Rows | ForEach-Object {
        $n++; if ($_.Remark) { '{0,4}) {1}   {2}' -f $n, $_.Name.PadRight($w), $_.Remark } else { '{0,4}) {1}' -f $n, $_.Name }
    }) + @($a.Under))
}
function Read-Keys {   # a line, $null for Esc. A Ctrl+C does not break off a ReadKey that waits, so it looks for a key again and again
    while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }   # what was typed while the program was busy was not meant for this question
    $Host.UI.Write('> '); $G.Waiting = $true; $s = ''
    while ($true) {
        if (-not [Console]::KeyAvailable) { [Threading.Thread]::Sleep(20); continue }
        $k = [Console]::ReadKey($true)
        if ($k.Key -in 'Escape', 'Enter') { [Console]::WriteLine(); $G.Waiting = $false; Add-Drawn "> $s"; return $(if ($k.Key -eq 'Enter') { $s }) }
        if ($k.Key -eq 'Backspace') {
            if (-not $s) { continue }
            $s = $s.Substring(0, $s.Length - 1)
            if ([Console]::CursorLeft) { [Console]::Write("`b `b") }
            else {
                $y = [Console]::CursorTop - 1; $end = [Console]::BufferWidth - 1
                [Console]::SetCursorPosition($end, $y); [Console]::Write(' '); [Console]::SetCursorPosition($end, $y)
            }
        } else {
            # Ctrl+V, where the window itself does not paste
            $more = if ([int]$k.KeyChar -eq 22) { "$(try { Get-Clipboard } catch { })" } else { "$($k.KeyChar)" }
            $more = $more -replace '[\x00-\x1f\x7f]'; $s += $more; $Host.UI.Write($more)
        }
    }
}
# asks until there is an answer. Sets $G.Chosen, the numbers, or $G.Given, an address. $false: back
function Read-Reply {
    $a = $G.Ask; Show-Question
    while ($true) {
        $line = Read-Keys; $G.Chosen = @(); $G.Given = ''
        if ($null -eq $line) { return $false }
        $line = $line.Trim()
        if (-not $line) { continue } elseif ($line -eq '-1') { return $false }
        if ($line -eq '?') { if ($a.Help) { Show-Help }; Show-Question; continue }
        if ($line -match '://|^((github|gitlab)\.com|codeberg\.org)/|^www\.|^git@') {   # before the numbers: there may be some in it
            if ($a.Address) { $G.Given = $line -replace '\s' -replace '^git@([^:]*):', 'https://$1/' -replace '^ssh://', 'https://'; return $true }
            Write-Remark "An address is not asked for here. $(Get-Expected)"; continue
        }
        $low, $high = if ($a.Wants -eq 'days') { 0, 30 } else { 1, $a.Rows.Count }
        $numbers = @([regex]::Matches($line, '[0-9]+') | ForEach-Object { $_.Value -replace '^0+(?=.)' } | Select-Object -Unique)
        $wrong = @($numbers | Where-Object { $_.Length -gt 6 -or [int]$_ -lt $low -or [int]$_ -gt $high })
        if (-not $numbers.Count -or ($a.Wants -eq 'days' -and $wrong.Count)) { Write-Remark (Get-Expected) }
        elseif ($wrong.Count) { Write-Remark "There is no $($wrong -join ', ') in the list, so nothing was chosen. $(Get-Expected)" }
        elseif ($a.Wants -ne 'many' -and $numbers.Count -gt 1) { Write-Remark "Only one number is needed here. $(Get-Expected)" }
        else { $G.Chosen = @($numbers | ForEach-Object { [int]$_ }); return $true }
    }
}
function Get-Expected {
    if ($G.Ask.Wants -eq 'days') { 'Type a number from 0 to 30.' } elseif ($G.Ask.Wants -eq 'many') { 'Type the numbers from the list.' }
    elseif (-not $G.Ask.Rows) { 'Paste an address that begins with https://.' }
    else { "Type a number from the list$(if ($G.Ask.Address) { ' or paste an address that begins with https://' })." }
}
# what helps with this question, then what helps with all of them. It stands above the question from then on, and above the one inside it
function Show-Help {
    $ask = $G.Ask; $ask.Helped = @(& $ask.Help)
    if (Test-Enabled $Name) {
        $ask.Helped += "Or leave it to your agent: it has the skill for this already. Say `"enable automatic updates of my skills with $Name`"."; return
    }
    Add-Notice $ask.Helped
    New-Question "It is easier to leave this to an agent: install this program for it as a skill and say `"enable automatic updates of $(if ($X.Skill) { $X.Skill } else { $G.Mine[0] }) with $Name`". It will do everything for you."
    Add-Row 'Install the program as a skill for agents'; $G.Ask.Back = 'Back to the question'
    if (Read-Reply) { Add-OwnSkill }
    $G.Ask = $ask
}

# ---- The dialogue ----
$IfNotKnown = 'If you do not know it, type ?'
function Get-Capital($S) { $S.Substring(0, 1).ToUpperInvariant() + $S.Substring(1) }
function Get-HelpStart {
    'These are the skills that lie in the folders of your agent programs. Beside each stand the programs that have it. Type the numbers of those whose automatic updates you want to enable, change or disable: for example 1 3.'
    'Nothing changes on this computer until you have answered the questions that follow.'
}
function Get-HelpAction {
    'With automatic updates the program looks once a day, in the background, whether the author has published a new version, and installs it when it has stood for some days, in every program that has the skill. When they are disabled, the skill stays as it is now.'
}
function Get-HelpSource {
    'Remember where you took the skill from, or look for its name in a search engine or on skills.sh. Open its page on GitHub, GitLab or Codeberg and copy the address from the top of the browser. It looks like this: https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'
}
function Get-HelpDays {
    'With 0 days a new version is installed at the next daily check. The more days, the surer it is that its mistakes have been corrected, and the longer you go without what is new in it. You can change the number at any time.'
}
function Get-HelpWhere {
    "Many programs read skills from one folder that they share: in the list it is $Universal. The others do not read it and need a copy in their own folder. Choose the programs in which you want to use the skill: it is installed there and updated from then on. Automatic updates belong to the skill, not to a program: they are enabled wherever it is installed. What will be replaced is not deleted but moved away, and you are told where to."
}
function Get-HelpAgent { 'An agent that has this skill knows the commands of this program. It uses them only when you ask for automatic updates of skills.' }

function Get-DayWord { if ([int]$X.days -eq 1) { 'day' } else { 'days' } }
# GitHub's limit of an hour: nothing can be enabled without it either. That of its search is over in a minute
function Test-Hourly($Of, $Limit) { $Of -eq 'github.com' -and $null -ne $Limit -and -not ($Limit -and $Limit -lt (Get-Now) + 90) }
function Get-WhenOver($Limit) { if ($Limit) { "after $(Get-Text $Limit 'HH:mm')" } else { 'in an hour' } }
function Start-Updates($Report) {   # enables the skill in hand and says how it went. $false: it was refused
    $skill = $X.Skill; $G.Refusal = $null; Show-Busy "$($skill): enabling automatic updates"
    if ($Report -eq 'Write-One') { $G.BlankFirst = $true }   # one of many stands under another
    $well = try { Enable-Skill; (& $Report) -ne $false } catch { Write-Out (@("$($skill): $(Get-Refusal $_)") + @(Get-DoneBefore)); $false }
    Assert-NotBroken; $well
}
function Write-One { Write-Answer; Test-WentThere }   # what is said of one skill. As Test-WentThere
function Write-Row { Write-Answer -Many }   # one of many
# of many. New: with some of them more has been done than to change the days
function Get-Closing($Skills, [switch]$New) {
    if (-not $G.Something) { "Nothing was changed: $($Skills -join ', ')." }
    elseif ($New) { "Done. Automatic updates are enabled: $(@(Get-Rows $Skills -Updated) -join ', ')." }
    else { "Done. New versions now wait $($X.days) $(Get-DayWord): $($Skills -join ', ')." }
}
function Add-OwnSkill {   # the program's own skill for agents. It may be asked for in the middle of another question, so what is in hand stays as it is
    $keep = $X.Clone(); $kept = @{}
    $of = 'Ask', 'Days', 'Into', 'NamedFor', 'Notes', 'Meant', 'Free', 'Taken', 'Odd', 'Limit', 'Refusal', 'Proved', 'Similar',
        'Bring', 'GoesTo', 'Woken', 'Lie', 'State', 'Instead', 'Offered', 'Lines', 'HasIt', 'Looked', 'EnabledIn', 'Conflict', 'LieIn',
        'Former', 'GaveWay', 'Did', 'ToDo', 'StateWas', 'DaysBefore', 'Finished', 'AnyMoved', 'Something', 'Written', 'AsWritten',
        'Unseen', 'Lost', 'GoneFrom', 'Patient', 'Replacing', 'Repair', 'Placing', 'FromThere', 'Everywhere', 'Latest', 'Gives', 'WasThere', 'Copies',
        'BlankFirst', 'NoText', 'NoTextOf', 'NoTextAt', 'Unshown', 'Doubt', 'OtherOne', 'AgainBy'
    foreach ($k in $of) { $kept[$k] = $G[$k] }
    try {
        Show-Busy 'Installing the skill for agents'
        Start-Skill $Name; $X.host = 'github.com'; $X.repo = "$Owner/$Name"; $X.path = "skills/$Name"; $G.Days = $null; $G.Bring = $true
        $G.Meant = @(Get-Installable | ForEach-Object { $_.Name }); Set-Targets; [void](Test-Targets)
        [void](Start-Updates 'Write-One')
    } finally { $X.Clear(); foreach ($k in @($keep.Keys)) { $X[$k] = $keep[$k] }; foreach ($k in $of) { $G[$k] = $kept[$k] } }
}
# Result of Find-Source: keeps what is to be shown in $G.Found: the sources in Offer, their Rows, and what is to be said before them
function Save-Offers($Result) {
    $first = if ($Result) { "$($X.host)/$($X.repo)" }; $before = @(); $offer = @()
    if (-not $Result -and ($null -eq $Result -or $null -ne $G.Limit)) { $before += "$(Get-WhyNot)." }
    if ($X.Elsewhere) { $before += Get-Capital "$(Get-Foreign)." }
    if ($G.GoneFrom) { $before += Get-HadItOnce }
    if ($G.OtherOne) { $before += Get-NotThen }
    if ($G.NoText) { $before += Get-Capital "$(Get-WithoutText)." }
    if ($G.Proved) {
        $offer = @($G.Proved); $why = if ($G.Doubt) { " $($G.Doubt)" }
        if ($G.Conflict) { $before += 'These are different skills under one name, and only one of them can be updated.' }
        elseif (-not $first) {
            $before += if ($offer.Count -gt 1) { "All of these have published this very version, but it is not certain which of them is the author.$why" }
            else { "This one has published this very version, but it is not certain that it is the author.$why" }
        }
    } elseif ($G.Similar) {
        $offer = @($G.Similar)
        $before += $OnlySimilar
    }
    if (-not $first) { $before += @(Get-NotSeen) }
    if (-not $G.Conflict) {   # else they stand in the order of the programs
        $offer = @($offer | Sort-Object @{ e = { "$($_.host)/$($_.repo)" -ne $first } }, @{ e = 'Installs'; Descending = $true }, repo)
    }
    $rows = @($offer | ForEach-Object {
        $l = Get-SpeaksFor $_; if ("$($_.host)/$($_.repo)" -eq $first) { $l += ": $($G.Reason)" }
        @{ Name = Get-Label $_; Remark = $l }
    })
    $G.Found[$X.Skill] = @{ Offer = $offer; Rows = $rows; Before = $before; Proved = [bool]($G.Proved -and -not $X.Elsewhere)
        Why = $(if ($why = Get-WhyLeft $Result) { $why } elseif ($G.Proved) { }
            elseif ($G.GoneFrom) { "$(Get-HadItOnce) Your copy stays as it is. $(@(Get-NotSeen) -join ' ')".TrimEnd() }
            elseif ($k = @(Get-NotSeen) -join ' ') { "not found where it is from. $k To enable its updates, choose it by its number." })
        Written = $G.AsWritten }
}
# finds out, with the person, where the skill is updated from; Skip: it is one of several. 'yes', 'back', 'skip', 'no': it cannot be done,
# it has been said why
function Select-Source([switch]$Skip) {
    $skill = $X.Skill; $G.AskedSource = $false; $takes = $false; $found = $G.Found[$skill]
    if (-not $found) {
        Show-Busy "$($skill): looking for where to update it from"
        $result = Find-Source -Asked:(-not $G.Unlike[$skill])
        if ('unlike' -eq $result) { $takes = $G.AskedSource = $true } elseif ($result) { $takes = $G.Written }
        elseif (Test-Hourly $X.host $G.Limit) { Write-Out "$(Get-WhyNot).", 'Nothing was changed.'; return 'no' }
        if (-not $takes) { Save-Offers $result }
    } elseif ($found.Written -and -not $G.Unlike[$skill]) { Use-Source $found.Written; $takes = $G.AskedSource = $true }
    if ($takes) {   # it is written down. If the copy is not like it, whoever comes back is asked for another one
        if ($G.AskedSource) { $G.Unlike[$skill] = 1 }
        Add-Notice (Get-Green "$skill will be updated from $(Get-Label)"); Clear-Address; return 'yes'
    }
    $found = $G.Found[$skill]; $G.AskedSource = $true
    while ($true) {
        New-Question $found.Before "Where to update $skill from?$(if (-not $found.Rows) { ' It was not found.' })"
        $G.Ask.Rows = @($found.Rows); $G.Ask.Address = $true; $G.Ask.Help = 'Get-HelpSource'
        if ($Skip) { Add-Row 'Skip this skill'; $G.Ask.Back = 'Back to the list of skills' }
        $G.Ask.Under = "$(if ($G.Ask.Rows) { 'Or paste' } else { 'Paste' }) the address of the skill's page.$(if (-not $found.Rows) { " $IfNotKnown" })"
        if (-not (Read-Reply)) { return 'back' }
        if ($G.Given) {
            Show-Busy 'Checking the address'
            try { Read-Address $G.Given }
            catch { Add-Notice "$(Get-Capital ((Get-Refusal $_) -replace ' Nothing was changed\.$')) $IfNotKnown"; continue }
            if (-not (Find-Given)) {
                $more = if ($G.Kind -eq 'later') { 'Paste it again in a while.' }
                elseif ($G.Kind -eq 'look') { "Check the address and paste it again. $IfNotKnown" }
                elseif ($G.Kind -eq 'folder') { $IfNotKnown }
                else { "Paste another address. $IfNotKnown" }
                Add-Notice "$(Get-Capital $G.Wrong). $more"; continue
            }
            Add-Notice "It fits: $(Get-SourceInFull)"
        } elseif ($G.Chosen[0] -gt $found.Rows.Count) { return 'skip' }
        else { Use-Source $found.Offer[$G.Chosen[0] - 1] }
        Clear-Address; return 'yes'
    }
}
function Read-Days($Before) {   # Before: lines to be said first. $false: back
    New-Question @(if ($Before) { $Before }) 'New versions are not installed on the day they come out, but when they have stood for a while: if there is a mistake in one, its author usually corrects it in the first days.'
    $G.Ask.Wants = 'days'; $G.Ask.Help = 'Get-HelpDays'; $G.Ask.Under = "We recommend $Wait days. How many days to wait? From 0 to 30"
    if (-not (Read-Reply)) { return $false }
    $G.Days = $G.Chosen[0]; $true
}
function Test-Days($N) { "$N" -match '^([0-9]|[12][0-9]|30)$' }
function Disable-Many($Skills) {
    $never = @{}; $ended = @()
    $gone = @(foreach ($s in $Skills) {
        if (-not $G.Broken -and (Test-Enabled $s)) {
            Show-Busy "$($s): disabling automatic updates"
            try { $nowhere = Disable-Skill $s } catch { Write-Out "$($s): $(Get-Refusal $_)"; continue }
            if ($G.Finished) { $ended += $s }
            if ($nowhere) { $never[$s] = $nowhere }; if (-not (Test-Enabled $s)) { $s }
        }
    })
    if ($gone) {
        Write-Out "Done. Automatic updates are disabled: $($gone -join ', '). $(
            if ($gone.Count -eq 1) { if ($never.Count) { @($never.Values)[0] } else { 'The skill itself stays in its place.' } }
            else { "The skills themselves stay in their places.$(foreach ($s in $never.Keys) { " $($s): $($never[$s])" })" }
        )$(if ($ended) { " $($EndedFirst): $($ended -join ', ')." })"
    }
    Write-Out @(Get-ToldThen)
    if ($gone) { Write-StillHere }
    Assert-NotBroken
}
function Set-One {   # one skill, which is not enabled. $false: back
    if (-not (Get-Copy $X.Skill -Straight)) { Write-Out "$($X.Skill) is a link to where somebody develops it, so it is left alone."; return $false }
    while ($true) {
        if ((Select-Source) -ne 'yes') { return $false }
        $why = Get-AllApart; if ($why) { Write-Out "$($X.Skill) is $(Get-WhyApart $why), so it is left alone."; return $false }
        if (Read-WhereAndDays) { break }
        if (-not $G.AskedSource) { return $false }   # there was no question before
    }
    [void](Start-Updates 'Write-One'); $true
}
function Read-WhereAndDays($Before) {   # both questions. Before: lines to be said first. $false: back
    while ($true) {
        switch (Read-Where $Before) { 'back' { return $false } 'none' { return (Read-Days $Before) } }
        if (Read-Days) { return $true }
    }
}
function Add-Act($Word, $Text) { Add-Row $Text; $G.Ask.Acts += @($Word) }   # a row of a menu; which one was chosen says Get-Act
function Get-Act { $G.Ask.Acts[$G.Chosen[0] - 1] }
function Edit-Enabled($Skill) {   # one that is enabled. $false: back
    while ($true) {
        Start-Skill $Skill; [void](Read-State "$Root\$Skill"); Find-WhereTheyLie $Skill
        $unlike = @(Get-AllUnlike)
        New-Question (Get-Rows $Skill) "It is updated from $(Get-Label).$(Get-StandingToo) New versions wait $($X.days) $(Get-DayWord)." (
            $unlike + @(Get-ToCome) + @(Get-LeftAlone -Held))
        if ($G.State[$Skill] -eq 'asleep') { Add-Act 'wake' 'Enable automatic updates again' }
        # no host is asked for this menu: only the question itself knows for certain that there is something to choose
        if (@(Get-Lacking $Skill) -or @($G.Lie[$Skill] | Where-Object { $_.Word -in 'other', 'unseen' })) { Add-Act 'go' 'Install into other programs' }
        Add-Act 'days' 'Change how long they wait'; Add-Act 'off' 'Disable automatic updates'; $G.Ask.Help = 'Get-HelpAction'
        if (-not (Read-Reply)) { return $false }
        $act = Get-Act
        if ($act -eq 'off') { Disable-Many $Skill; return $true }
        if ($act -eq 'go') {
            if ((Read-WhereElse) -eq 'none') { Add-Notice $NoOther $G.Lines }; if (-not $G.GoesTo) { continue }
        }
        if ($act -eq 'days' -and -not (Read-Days)) { continue }
        [void](Start-Updates 'Write-One'); return $true
    }
}
# of these skills: into $G.ToAsk those that a person is to be asked about, into $G.Unfound the others; one that
# is found after all is enabled
function Split-Unclear($Unclear) {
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
        if (-not $G.AllMeant -or $G.Found[$s].Proved) { $G.ToAsk += $s }
        elseif ($G.Found[$s].Why) { Write-Out "$($s): $($G.Found[$s].Why)" }
        else { $G.Unfound += $s }
    }
}
function Write-ManyClosing {   # what is said at the end
    $unfound = @($G.Unfound)
    if ($unfound.Count -gt 1) {
        Write-Out "It was not found where these come from, so they were left out: $($unfound -join ', '). To enable the updates of one, choose it by its number."
    }
    elseif ($unfound) { Write-Out "It was not found where this one comes from, so it was left out: $unfound. To enable its updates, choose it by its number." }
    Find-WhereTheyLie
    if ($G.StoppedBy) {
        $X.host = 'github.com'; $G.Limit = $G.StoppedBy.Limit
        Write-Out "$(Get-WhyNot).", "$(if ($G.Enabled) { "Automatic updates are enabled: $(@(Get-Rows $G.Enabled -Updated) -join ', '). " })Choose the rest again $(Get-WhenOver $G.Limit): the program will go on from the same place."
    } elseif ($G.Enabled) { $X.days = $G.Days; Write-Out (Get-Closing $G.Enabled -New:$G.Newly) } else { Write-Out 'Nothing was changed.' }
    if ($G.Undecided) { Write-Out "Not enabled, because no source was chosen: $($G.Undecided -join ', ')." }
    # Where the sources were not known yet nobody could be asked whether something is to be replaced.
    $not = @(foreach ($s in $G.Enabled) {
        if ($s -in $G.AskedAlone) { continue }
        $at = @($G.Lie[$s] | Where-Object { $_.Word -eq 'other' -and $_.Program -in $G.GoesTo } | ForEach-Object { $_.Program } | Select-Object -Unique)
        if ($at) { "$s ($($at -join ', '))" }
    })
    if ($not) { Write-Out "Not installed where another one of the name lies already: $($not -join ', '). To replace it there, choose that skill alone." }
}
# enables the skills of $G.Picked, by itself as far as it can, and puts them into the programs of $G.GoesTo too. $G.AllMeant: nobody has named them one by
# one, so only those are asked about whose source is proved but not certain
function Enable-Many {
    $G.Patient = $true; $G.StoppedBy = $null; $G.Enabled = @(); $G.AskedAlone = @(); $G.Undecided = @(); $G.Newly = $G.Something = $false
    $unclear = @(); $nth = 0
    foreach ($s in $G.Picked) {
        $nth++; $a = Start-OneOf $s ", $nth of $($G.Picked.Count)"
        if ($a -eq 'limit') { $G.StoppedBy = @{ Limit = $G.Limit }; break } elseif ($a -eq 'no') { Save-Offers $G.Source; $unclear += $s }
        if ($a -ne 'yes') { continue }
        if (-not (Start-OneOfMany)) { break }
    }
    Split-Unclear $unclear
    foreach ($s in $G.ToAsk) {
        if ($G.StoppedBy) { break }
        Start-Skill $s; $G.Limit = $null; $a = Select-SourceOfOne
        if ($a -eq 'back') { $G.Undecided += @($G.ToAsk)[[array]::IndexOf(@($G.ToAsk), $s)..(@($G.ToAsk).Count - 1)]; break }
        elseif ($a -eq 'skip') { $G.Undecided += $s } elseif ($a -eq 'yes') { [void](Start-OneOfMany) }
        elseif ($a -eq 'no' -and (Test-Hourly $X.host $G.Limit)) { $G.StoppedBy = @{ Limit = $G.Limit } }
    }
    Write-ManyClosing
}
# one of several, whose source a person is asked for; returns as Select-Source. If no copy is from there, it can only go where that person lets it replace
# something: in $G.AskedAlone, its own question about programs has been answered
function Select-SourceOfOne {
    while ($true) {
        $a = Select-Source -Skip; if ($a -ne 'yes') { return $a }
        Show-Busy "$($X.Skill): comparing your copy with what is published"
        switch (Test-Copies) { 'some' { Clear-Address; return 'yes' } 'silent' { Write-Out "$($X.Skill): $(Get-WhyNot). Its automatic updates were not enabled."; return 'no' } }
        $all = $G.GoesTo; $a = Read-Where; $G.GoesTo = $all
        if ($a -ne 'back') { $G.AskedAlone += $X.Skill; return 'yes' }
    }
}
function Start-OneOfMany {   # $false: GitHub's limit has come
    $on = Test-Enabled $X.Skill
    if ($G.GoesTo -and $X.Skill -notin $G.AskedAlone) {
        Show-Busy "$($X.Skill): looking at what is there"
        switch (Set-GoesTo -Gaps) {
            'nowhere' { Write-Out "$($X.Skill): $($G.Taken -join "`r`n")"; Clear-Address }
            'silent' {
                Write-Out "$($X.Skill): $(Get-WhyNot). Nothing was changed."
                if (Test-Hourly $X.host $G.Limit) { $G.StoppedBy = @{ Limit = $G.Limit }; return $false }; return $true
            }
        }
    }
    if ($on -and -not $G.Bring -and -not "$($G.Days)") { return $true }   # it is everywhere already
    if (Start-Updates 'Write-Row') { $G.Enabled += $X.Skill; if (-not $X.WasEnabled -or $G.Bring -or $G.Woken) { $G.Newly = $true } }
    elseif ($G.Refusal -and (Test-Hourly $G.Refusal.Host $G.Refusal.Limit)) { $G.StoppedBy = @{ Limit = $G.Refusal.Limit }; return $false }
    $true
}
# all skills, but as Enable-All does: without those that are nothing but links to where somebody develops them, and without those that are pinned to a
# version, which go into $G.LeftPinned with what is to be said of them
function Select-Everyone($Mine) {
    foreach ($s in $Mine) {
        Show-Busy "$($s): looking at what is there"
        if (Test-Enabled $s) { $s; continue }
        $copies = @(Get-Copies $s -Straight); if (-not $copies) { continue }
        $X.Skill = $s; $pin = Get-Pin $copies; if ($pin) { $G.LeftPinned[$s] = Get-PinTold $pin } else { $s }
    }
    $X.Skill = ''
}
function Get-LeftOut($Mine, $Picked) {   # what is to be said of those that were not chosen by their number either
    $out = @($Mine | Where-Object { $_ -cnotin $Picked }); $pinned = @($out | Where-Object { $G.LeftPinned[$_] })
    $out = @($out | Where-Object { $_ -cnotin $pinned })
    @(if ($out.Count -eq 1) { "Left out: $out, a link to where somebody develops it." }
        elseif ($out) { "Left out: $($out -join ', '), links to where somebody develops them." }
        if ($pinned) {
            "Left out: $(@($pinned | ForEach-Object { "$_ ($($G.LeftPinned[$_]))" }) -join ', '). To enable the updates of a pinned one all the same, choose it by its number among all skills."
        }) -join ' '
}
function Edit-Many {   # what to do with the skills of $G.Picked, which are more than one. $false: back
    $on = @($G.Picked | Where-Object { Test-Enabled $_ }); $note = @(if ($G.LeftOut) { $G.LeftOut }); New-Skill ''
    if (-not $on) {   # nothing to choose: as with a single one
        if (-not (Read-WhereAndDays (@("Enabling automatic updates: $($G.Picked -join ', ').") + $note))) { return $false }
        Enable-Many; return $true
    }
    while ($true) {
        New-Skill ''; $G.Days = $null; $G.GoesTo = @(); $canGo = Test-Choice
        New-Question "Chosen skills: $($G.Picked -join ', '). What to do with them?" $note
        if ($on.Count -eq $G.Picked.Count -and -not @($on | Where-Object { $G.State[$_] -eq 'asleep' })) {
            if ($canGo -eq 'yes') { Add-Act 'go' 'Install into other programs' }
            Add-Act 'days' 'Change how long new versions wait'
        } else { Add-Act 'on' 'Enable automatic updates' }
        Add-Act 'off' 'Disable automatic updates'
        $G.Ask.Help = 'Get-HelpAction'; if (-not (Read-Reply)) { return $false }
        $act = Get-Act
        if ($act -eq 'off') { Disable-Many $on; return $true }
        if ($act -eq 'go' -and ((Read-WhereElse) -ne 'yes' -or -not $G.GoesTo)) { continue }
        if ($act -eq 'days' -and -not (Read-Days)) { continue }
        if ($act -eq 'on' -and -not (Read-WhereAndDays)) { continue }
        Enable-Many; return $true
    }
}
function Read-OfferSkill {   # once, when the first skill has been enabled
    New-Question 'Install this program as a skill for your agents too, so that next time they can set up automatic updates of any skill themselves when you ask them to?'
    Add-Row 'Yes'; Add-Row 'No'; $G.Ask.Back = ''; $G.Ask.Help = 'Get-HelpAgent'
    if ((Read-Reply) -and $G.Chosen[0] -eq 1) { Add-OwnSkill }
}
function Start-Talk {
    $first = -not @(Get-Enabled); $all = $false
    while ($true) {
        $G.BlankFirst = $true; Show-Busy 'Looking for installed skills'; New-Skill ''; $G.LeftOut = ''; $G.Days = $null
        $G.Patient = $false; $G.AllMeant = $false; $G.Found = @{}; $G.Asked = @{}; $G.Unlike = @{}; $G.LeftPinned = [ordered]@{}; $G.Unheard = @{}
        Find-WhereTheyLie; $on = @(Get-Enabled); $G.Picked = @(); $G.GoesTo = @()
        $mine = [string[]]@($G.Lie.Keys | Where-Object { @($G.Lie[$_] | Where-Object { $_.Word -ne 'comes' }) })
        [Array]::Sort($mine, [StringComparer]::OrdinalIgnoreCase); $G.Mine = $mine
        if (-not $mine) { Write-Out "No skills were found in the folders of known programs. $OnlyHome Install a skill first, then start this again."; return }
        if ($mine.Count -gt 20 -and -not $all) {
            New-Question "Installed skills: $($mine.Count), with automatic updates enabled: $(@($G.State.Values | Where-Object { $_ -eq 'enabled' }).Count)."
            Add-Row 'Show all skills, to choose among them'; Add-Row 'Enable automatic updates for all skills'
            if ($on) { Add-Row 'Disable automatic updates for all skills' }
            $G.Ask.Back = 'Exit'; $G.Ask.Help = 'Get-HelpStart'; if (-not (Read-Reply)) { return }
            if ($G.Chosen[0] -eq 1) { $all = $true; continue }
            elseif ($G.Chosen[0] -eq 2) {
                $G.AllMeant = $true; $G.Picked = @(Select-Everyone $mine); $G.LeftOut = Get-LeftOut $mine $G.Picked
                if (-not $G.Picked) { Write-Out $G.LeftOut; continue }
                if (-not (Read-WhereAndDays $G.LeftOut)) { continue }
                Enable-Many
            } else {
                New-Question "Disable automatic updates for all skills? Enabled now: $($on -join ', ')."
                Add-Row 'Disable them'; $G.Ask.Help = 'Get-HelpAction'; if (-not (Read-Reply)) { continue }
                Disable-Many $on
            }
        } else {
            New-Question 'Installed skills found:'; foreach ($row in Get-Rows $mine -Short) { Add-Row $row }
            Add-Row 'Choose all'; $G.Ask.Wants = 'many'; $G.Ask.Help = 'Get-HelpStart'
            $G.Ask.Back = if ($all) { 'Back' } else { 'Exit' }; $G.Ask.Under = 'Choose skills. If you need several, type the number of each.'
            if (-not (Read-Reply)) { if ($all) { $all = $false; continue }; return }
            $numbers = @($G.Chosen); $G.AllMeant = $numbers -contains $mine.Count + 1
            # a clone that is chosen by its number is meant
            $picked = @(if ($G.AllMeant) { Select-Everyone $mine }) + @($numbers | Where-Object { $_ -le $mine.Count } | ForEach-Object { $mine[$_ - 1] })
            $G.Picked = $picked = @($mine | Where-Object { $_ -cin $picked }); if ($G.AllMeant) { $G.LeftOut = Get-LeftOut $mine $picked }
            if (-not $picked) { Write-Out $G.LeftOut; continue }
            if ($picked.Count -gt 1 -or ($G.AllMeant -and -not (Test-Enabled $picked[0]))) { $done = Edit-Many }
            else {
                if ($G.LeftOut) { Add-Notice $G.LeftOut; $G.LeftOut = '' }
                if (Test-Enabled $picked[0]) { $done = Edit-Enabled $picked[0] } else { Start-Skill $picked[0]; $done = Set-One }
            }
            if (-not $done) { continue }
        }
        Write-NewName
        if (-not $first -or -not @(Get-Enabled)) { continue }
        $first = $false; if (-not (Test-Enabled $Name)) { New-Skill ''; Read-OfferSkill }
    }
}

function Write-Refusal($Record) { Write-Out -Bad (@("$($Name): $(Get-Refusal $Record)") + @(Get-DoneBefore)) }

# ---- The start ----
# While nothing has been enabled yet, each start has its mark; the last one of them clears up, as if there was none.
function Set-Mark { if (Test-Folder "$Itself\fresh") { try { [IO.File]::WriteAllText("$Itself\fresh\$PID", '') } catch { } } }
function Remove-Mark {
    if (-not (Test-Folder "$Itself\fresh")) { return }
    [IO.File]::Delete("$Itself\fresh\$PID")
    try { [IO.Directory]::Delete("$Itself\fresh") } catch { return }
    if (-not @(Get-Enabled)) { Remove-Folder $Root }
}
# the version of the copy in its folder; nothing if that is none, or damaged
function Get-Installed { try { Get-Number ([IO.File]::ReadAllBytes($Self)) } catch { } }
function Install-Itself {   # the program goes into its folder, if there is none there, an older one or a damaged one
    if ((Get-Installed) -ge $Version) { Set-Mark; return }
    if ($Me) { $b = [IO.File]::ReadAllBytes($Me) }
    else {   # it came through a pipe: there is no file to copy
        $r = Send-One "raw.githubusercontent.com/$Owner/$Name/main/$Name.ps1"
        if (-not $r -or -not (Get-Number $r.Bytes)) { throw 'the program could not be downloaded once more. Nothing was installed.' }
        $b = $r.Bytes
    }
    if (-not (Test-File $Self)) { [void][IO.Directory]::CreateDirectory("$Itself\fresh") }
    Set-Mark
    Install-Program $b
    # What waited for the former one may be this very one, or older: the next check begins anew.
    try { [IO.File]::Delete("$Itself\state") } catch { }
}
$usage = "$Name $Version keeps the skills of AI agents up to date, in the background.", '',
    "  $Name                                asks what to do: for people, in a terminal",
    "  $Name enable <skill>                 enables updates of an installed skill, in all programs that have it",
    "  $Name enable --all                   the same for every installed skill",
    "  $Name install <address> <programs>   installs a skill into these programs and enables its updates",
    "  $Name install <address> --for-all    the same, into every program that has a folder here",
    "  $Name status                         what is updated, in which programs, from where, what waits or failed",
    "  $Name disable <skill>                disables updates of a skill; the skill stays",
    "  $Name disable --all                  the same for all skills; this program stays",
    "  $Name uninstall                      disables all updates and deletes this program",
    "",
    "  <skill>                                        the name of its folder; with enable its address will do too",
    "  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg",
    "  <programs>                                     their names, for example Universal Antigravity LM Studio;",
    "                                                 Universal is the folder that most programs read. Without any,",
    "                                                 install asks, or lists those that have a folder here",
    "  --safe-days N                                  with install and enable: how many days a new version waits,",
    "                                                 from 0 to 30; without it $Wait"
# hands the command over to the copy in its folder, and waits for its end even after a Ctrl+C: it has to clear up, and to write to this very
# screen. Returns the exit code
function Start-Copy($Given) {
    $list = Join-Arguments (@('-NoProfile', '-ExecutionPolicy', $Policy, '-File', $Self) + $Given)
    $i = New-Object Diagnostics.ProcessStartInfo $Shell, $list; $i.UseShellExecute = $false
    $p = [Diagnostics.Process]::Start($i)
    try { while (-not $p.WaitForExit(200)) { } } finally { [void]$p.WaitForExit(20000) }
    $p.ExitCode
}

$modules = $env:PSModulePath
try {
    # Started by a program that PowerShell 7 has started, 5.1 would look for its own commands among the modules of 7.
    if ($PSVersionTable.PSVersion.Major -lt 6) { $env:PSModulePath = "$PSHOME\Modules" }
    $given = @($args | Where-Object { $null -ne $_ } | ForEach-Object { "$_" })
    # --all is all skills, in every command: after install that is the one skill at the address. Into all programs is --for-all, which goes with install only
    $command = "$($given[0])"; $target = ''; $programs = @(); $toAll = $false; $forAll = $false; $bad = $false
    if ("$given" -ceq 'help' -or $given -ccontains '--help' -or $given -ccontains '-h') { Write-Out -AsItIs $usage; return }
    for ($i = 1; $i -lt $given.Count; $i++) {
        if ($given[$i] -eq '--safe-days') {
            $i++; if (-not (Test-Days $given[$i])) { throw '--safe-days takes a number from 0 to 30. Nothing was changed.' }; $G.Days = $given[$i]
        }
        elseif ($given[$i] -eq '--all') { $toAll = $true }
        elseif ($given[$i] -eq '--for-all') { $forAll = $true }
        elseif ($given[$i] -like '-*') { $bad = $true }
        elseif (-not $target) { $target = $given[$i] }
        elseif ($command -eq 'install') { $programs += $given[$i] }
        else { $bad = $true }
    }
    $form = "$($command):$([int][bool]$target)$([int][bool]"$($G.Days)")$([int]$toAll)"
    if ($forAll -and $command -cne 'install') { $bad = $true }
    if ($bad -or $form -cnotmatch '^(enable:(1.0|0.1)|install:1..|run:100|disable:(.00|001)|(|status|uninstall):000)$') {
        Write-Out -Bad -AsItIs $usage; $G.Exit = 2; return
    }
    if (-not $UserHome -or -not (Test-Folder $UserHome)) { throw 'there is no home folder.' }
    $starts = $command -in 'enable', 'install', ''
    if ($starts) {
        if (-not $command -and -not $Terminal) {
            throw "it asks questions only in a terminal. Without one say in the command what to do. For an installed skill: $(Get-How enable '<skill>'). For a new one: $(Get-How install '<address>' --for-all)"
        }
        $G.Asking = $Terminal -and (-not $command -or ($command -eq 'install' -and -not $programs -and -not $forAll))
        if (-not $command -and $Me -eq $Self) { Write-Out "$Name $Version" }
        Show-Busy 'Getting ready'; Test-Machine; Set-Mark
    } elseif ($command -ne 'uninstall' -and -not (Test-File $Self)) { throw $NotHere }
    # The mark: whatever name PowerShell has for its file, the copy never hands over again. That would go on without end.
    # To take it all off needs no copy in its place: that one may be gone, damaged, or too old to know all that there can be.
    $elsewhere = $Me -ne $Self -and -not $env:SKILL_REFRESHER_COPY
    if ($elsewhere -and ($command -ne 'uninstall' -or (Get-Installed) -ge $Version)) {
        if ($starts -or -not (Get-Installed)) { Install-Itself }
        Stop-Screen; $env:SKILL_REFRESHER_COPY = 1
        try { if ($G.Asking) { $G.Exit = Start-Copy $given } else { & $Shell -NoProfile -ExecutionPolicy $Policy -File $Self @given; $G.Exit = $LASTEXITCODE } }
        finally { $env:SKILL_REFRESHER_COPY = $null }
        return
    }
    # not to hold a folder that may have to go; but not in the session of whoever takes it all off from the web
    if (-not $elsewhere) { [Environment]::CurrentDirectory = $env:SystemRoot; Set-Location -LiteralPath $env:SystemRoot }
    if ($starts) { Save-Moved }
    if ($command -ne 'run') { Restore-All; Complete-Leaving }
    switch ($command) {
        '' { Start-Talk; Clear-Question }   # the last list goes, and the results are the last thing on the screen
        'enable' { if ($toAll) { Enable-All; Write-NewName } else { Enable-One $target } }
        'install' { Install-Skill }
        'status' { Show-Status }
        'disable' { if ($toAll) { Disable-All } else { Disable-One $target } }
        'uninstall' { Uninstall-Program }
        'run' { try { Invoke-Run $target } catch { } }
    }
} catch [OperationCanceledException] {
    $G.Exit = 1
} catch {
    Write-Refusal $_; $G.Exit = 1
} finally {
    Stop-Screen; if ($Itself) { try { Remove-Mark } catch { } }; $env:PSModulePath = $modules; [Threading.Thread]::CurrentThread.CurrentCulture = $language
    if ($Me) { exit $G.Exit }
    # From the web it runs inside a session that must not be closed. Only one that was started for this command, so that its own
    # command line names the script, is told of a refusal: it ends by itself.
    $line = [Environment]::GetCommandLineArgs() -join ' '
    if ($G.Exit -and $line -match "$Name\.ps1" -and $line -notmatch ' -noe') { $Host.SetShouldExit($G.Exit) }
}
} @args
