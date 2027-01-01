# Guards other than Windows Defender: what can be tried, and how (web research, 1 January 2027)

Nothing was downloaded, installed or submitted. Marks: **[R]** read on the page, **[S]** search snippet or search summary only, **[H]** only the response headers of the download address, **[I]** inference or general knowledge, not checked. All links checked 1 January 2027; "dated" = the page's own date.

**The one judgement that decides the table.** Most makers' licences say that installing or using the program *is* acceptance (Malwarebytes "by downloading, installing or using" [R], Emsisoft "by installing" [R], websites "by submitting" [R]). I count a silent install, a first run or an upload under such a text as an act of acceptance, so it **needs a person**. If the project's owner's rule means only an explicit tick or `accept` switch, the rows marked **(A)** move to "at once".

## Table

| guard | verdict | how, or what a person must do | why; link |
|---|---|---|---|
| simplewall (Windows firewall) | at once | `winget install Henry++.simplewall`, then `simplewall.exe -install -temp -silent` | GPL-3: "not required to accept this License in order to receive or run" [R]; blocks **all** programs by default [R], so it tells little. https://github.com/henrypp/simplewall |
| ClamAV | at once (other worker does it) | WSL / runners | GPL |
| LuLu, BlockBlock (macOS) | cannot on hosted runners [I]; by reading | their defaults are in point 5 | GPL-3 [R], but need a system-extension / Full Disk Access approval by hand [I; BlockBlock's need for Full Disk Access R] |
| Emsisoft Emergency Kit + a2cmd | needs a person (A), best portable scanner | `https://dl.emsisoft.com/EmsisoftEmergencyKit.exe` [H, 368 MB]; `a2cmd.exe /u`, then `a2cmd.exe /f="C:\dir" /l="C:\log.txt"` [R] | no accept switch documented; EULA "by installing"; freeware "solely for private non-commercial purposes" [R]; **server licence required on Windows Server** [R], so windows-11-arm only (ARM not stated). https://www.emsisoft.com/en/commandline-scanner/ https://www.emsisoft.com/en/company/eula/ |
| Microsoft Safety Scanner | needs a person (A); little new | `https://go.microsoft.com/fwlink/?LinkId=212732` [H, x64, 243 MB]; `msert.exe /Q /N` [S]; log `%SYSTEMROOT%\debug\msert.log` [R] | Defender's engine; no folder option on the command line [S]; Server listed, no ARM64 build offered [R/H]; whether `/Q` shows licence unknown; expires 10 days after download [R]. https://learn.microsoft.com/en-us/defender-endpoint/safety-scanner-download |
| Kaspersky Virus Removal Tool, Windows and Linux | needs a person: `-accepteula` | `https://devbuilds.s.kaspersky-labs.com/devbuilds/KVRT/latest/full/KVRT.exe` [H, dated that day]; `KVRT.exe -accepteula -silent -customonly -custom C:\dir -dontencrypt` [R]; Linux `./kvrt.run -- <same>` [R] (download address: from the maker's page, mine guessed gave 404) | silent mode requires accepting EULA, privacy and KSN [R]; Server 2025 listed [R]; ARM64 not listed, Linux x86_64 only [R]. https://support.kaspersky.com/kvrt-for-windows/2026/269475 |
| AdwCleaner | needs a person: `/eula` | `https://adwcleaner.malwarebytes.com/adwcleaner?channel=release` [H]; `/eula /scan /path C:\x` | `/eula` is the agreement [R]; personal non-commercial [R]; no folder to scan, adware only. https://help.malwarebytes.com/hc/en-us/articles/31589247152027 |
| Trellix (McAfee) Stinger | needs a person: terms page | `https://downloadcenter.trellix.com/products/mcafee-avert/Stinger/stinger64.exe` [H]; the site's link goes through a terms page first | "If You do not agree ... do not install, or download" [R]: do not fetch the direct address; switches only listed in its Help [R]. https://www.trellix.com/downloads/free-tools/stinger/ |
| ESET Online Scanner | needs a person: click Accept | GUI; `https://download.eset.com/com/eset/tools/online_scanner/latest/esetonlinescanner.exe` [H, dated Jul 2026] | "Read the Terms of use and click Accept" [R]; no command line documented; AMD64 named, ARM and Server not [R]. https://support.eset.com/en/kb2921 |
| F-Secure Online Scanner | needs a person (GUI) | `https://download.sp.f-secure.com/tools/F-SecureOnlineScanner.exe` [H, dated Oct 2026] | Windows 10 x64 and **Windows 11 ARM64** [R]; no Server, no command line found. https://www.f-secure.com/en/online-scanner |
| Dr.Web CureIt! | needs a person: request form with licence | form at https://free.drweb.com/download+cureit+free/ [R] | free for a personal computer; manual: custom (folder) scan needs the Pro purchase [R]; Server 2022 listed [R]. https://download.geo.drweb.com/pub/drweb/cureit/doc/drweb-cureit-free-en.pdf |
| Trend Micro HouseCall | needs a person (GUI, licence window [I]) | https://www.trendmicro.com/en_us/forHome/products/housecall.html | page alive [R]; no command line found; ARM and Server unknown; Chocolatey package stale (2021) [R] |
| Sophos Scan & Clean / HitmanPro | needs a person (GUI, licence [I]) | https://www.sophos.com/en-us/products/free-tools/virus-removal-tool | page now calls it HitmanPro: free scan, 30-day licence to remove [R]; command line not verified |
| Norton Power Eraser | cannot | — | discontinued 30 April 2026, no longer works [R]. https://support.norton.com/sp/static/external/tools/npe.html |
| Bitdefender scanner for Unices; Sophos AV for Linux free | cannot | — | end of life (mid-2000s; July 2023) [S]. https://community.bitdefender.com/en/discussion/105275 https://community.sophos.com/free-tools/b/blog/posts/retirement-of-sophos-anti-virus-for-linux-free-edition |
| Comodo Antivirus for Linux | cannot in practice [I] | `http://download.comodo.com/cis/download/installs/linux/cav-linux_x64.deb` [H, still served] | supported systems are from about 2012 (Debian 6, Mint 13) [R]; EULA on install [I]. https://www.comodo.com/home/internet-security/antivirus-for-linux.php |
| Avira / other old free command-line scanners | cannot | — | none found on Avira's site [R search page] |
| Consumer antiviruses (point 2) | needs a person | accept the licence; some also an account | see point 2 |
| VirusTotal, Jotti, OpenTIP, Hybrid Analysis (upload) | needs a person (1 minute) | steps in point 3 | submitting = consent; no unregistered programmatic upload |
| MetaDefender Cloud, FileScan.io | cannot (do not use for this) | — | OPSWAT's terms forbid "using the Free Tools in any way for antivirus scanner testing" [R]. https://www.opswat.com/legal/free-tools-terms-of-use (dated 2 May 2025) |

## 1. Scanners: what the table does not say

- All portable Windows scanners except Emsisoft's and Kaspersky's are GUI-only or undocumented. Only those two have a documented way to scan one given folder with a report file.
- KVRT without `-processlevel` takes no action on what it finds, only reports [R]. Reports go to `C:\KVRT2026_Data`, or `-d` [R].
- Kaspersky may not sell or update to persons in the US since 2024 [S]; GitHub's machines are mostly in US regions, so its downloads or updates may fail there [I].
- No benchmark- or publication-ban clause matched in the Trellix, Emsisoft, Malwarebytes, Kaspersky licence texts (a pattern search, not a full reading); Gen, ESET, Bitdefender licence pages were not reached.

## 2. Consumer antiviruses

A hosted job cannot survive a reboot [I], and installing one may cut the runner off the network [I]. Server = windows-2022/2025; ARM = windows-11-arm.

| product | Server | ARM64 Win 11 | silent / package | account for free or trial |
|---|---|---|---|---|
| Avast Free | **no** ("cannot be installed") [R] | yes [R] | `/silent` (Chocolatey `avastfreeantivirus` 26.12, 9 Dec 2026) [R] | none [I] |
| AVG | as Avast [I] | as Avast [I] | Chocolatey stale (2018) | none [I] |
| Avira | not listed [R] | yes [R] | Chocolatey stale (2014) | none [I] |
| Norton | not listed [R] | yes, some features missing [R] | none found | **required** for a trial [R] |
| Kaspersky | not listed [I] | yes from 21.26, 24H2+ [R] | Chocolatey stale | unverified |
| ESET Home | not listed [I] | yes; Exploit Blocker, behaviour inspection and others missing [R] | winget `ESET.Security` | trial 30 days, no card [R]; e-mail unverified |
| Bitdefender | Server 2016+ only with the paid Small Business subscription [R] | yes, separate installer [R] | winget `Bitdefender.Bitdefender` | **required** (Central account) [R] |
| Malwarebytes Free / 14-day Premium | not stated | yes, native [R] | `/VERYSILENT` (Chocolatey 5.8.0); winget 5.8.3 | none [I] |
| McAfee | not listed [R] | yes [R] | none found | trial is a subscription with an account [R] |
| Sophos Home | not listed | "Windows ARM" listed [R]; an older article says no [S] | none found | **required** [I] |
| Trend Micro | not listed | **free trial not for ARM**, paid only [R] | none found | — |
| Dr.Web Security Space | separate server product [R] | not found | none found | demo key needs registration [I] |
| 360 Total Security | **no** [R] | not stated | `/S` (Chocolatey `360ts` 12.0, 12 Nov 2026) [R] | none [I] |
| Huorong | not stated | **own ARM64 installer** (`https://www.huorong.cn/product/downloadHr60.php?pro=hr60&plat=arm64UrlAll` → 6.0.13.6, 31 Dec 2026) [H] | unverified | none [I] |

Licence acceptance: the installer's button, or, with a silent switch, the fact of installing [R for Malwarebytes, Emsisoft; I for the rest]. `winget` additionally wants `--accept-package-agreements`, an explicit acceptance.
Links: https://support.avast.com/en-us/article/44 · https://support.norton.com/sp/en/us/home/current/solutions/v133891548 · https://support.kaspersky.com/help/Kaspersky/Win21.26/en-US/43520.htm · https://help.eset.com/eis/19/en-US/sysreq.html · https://www.bitdefender.com/consumer/support/answer/88601/ · https://help.malwarebytes.com/hc/en-us/articles/33640051212443 · https://www.mcafee.com/en-us/consumer-support/help/system-requirement.html · https://support.avira.com/hc/en-us/articles/34186031789457 · https://support.home.sophos.com/hc/en-us/articles/115005339243 · https://helpcenter.trendlife.com/en-us/article/tmka-13013 · https://www.360totalsecurity.com/en/features/360-total-security/

**A person's cheapest useful set** [I]: on a Windows 11 ARM machine or VM they may throw away, Avast (stands for AVG, and shares its maker with Norton and Avira), Huorong, Malwarebytes, ESET.

## 3. Websites

A 320 KB `.ps1` is within every limit seen. "By program" for an unregistered visitor: **none** offers it.

| site | unregistered, by hand | by program | shared / public | engines; limit |
|---|---|---|---|---|
| VirusTotal | file, URL, hash lookup [I; "any user can ... send it" R] | API needs an account key [R] | reports public; files go to partners and paying customers [R] | 70+ [R] |
| Jotti | file, "Search hash" [R] | API is paid, on request [R] | "All files are shared with anti-virus companies" [R] | several, Linux builds [R]; 250 MB [R] |
| Kaspersky OpenTIP | file, hash, URL; login only adds functions [R] | API needs token [I]; "must not ... [use] undocumented features" [R] | Kaspersky gets a permanent right to use and distribute [R] | Kaspersky only |
| Hybrid Analysis | free tier "before registration" [R]; anonymous upload not confirmed | API for registered only [R] | "only provide ... content that you wish to publicly share" [R] | sandbox + multi-scan; takes ps1 and sh [R] |
| Dr.Web online | file and URL [R] | no | to Doctor Web [I] | Dr.Web only; 10 MB [R] |
| MetaDefender / FileScan.io | yes (FileScan 100 MB [R]) | key needs account [S] | shared with community [S] | banned use, see table |
| Triage, ANY.RUN, Intezer | **no: account** [R Triage, Intezer "Sign In"; S ANY.RUN] | — | public on free tiers | ANY.RUN free 16 MB [R] |

Terms that bind what may be **written down afterwards**:
- VirusTotal (Google's service terms §3(b), https://cloud.google.com/terms/secops/service-terms; VirusTotal's docs point to Google's terms) [R]: customer will not "(i) ... share or make accessible ... any Platform Security Content or results from GTI ... to any third party"; (ii) use it "for any purpose other than to detect and prevent malware ... in a non-commercial personal or organizational capacity"; "(iii) Publicly attribute the Platform Security Content ... to any Security Partner (including ... any antivirus vendors ...) without the individual Security Partner's express written permission." **So no engine names from VirusTotal in anything committed to the public repository.**
- OpenTIP [R]: "must not ... Use the Website for any purposes other than to detect and prevent malware in a non-commercial capacity"; the uploader confirms they own the sample or may share it. https://opentip.kaspersky.com/terms-of-use
- Hybrid Analysis [R]: "solely for your internal business security purposes and/or legitimate research purposes"; reports are theirs. https://www.hybrid-analysis.com/terms
- Jotti: no terms of service found, only a privacy page and FAQ [R]: the site with the fewest strings. https://virusscan.jotti.org/en-GB/doc/privacy
- Captchas: not determined (would need a browser).

**One minute, by a person** (use the file as raw.githubusercontent.com serves it; a Windows checkout with CRLF is another file with another hash):
1. Open `https://raw.githubusercontent.com/<owner>/<repo>/main/skill-refresher.ps1`, Ctrl+S. Note the SHA-256 (`Get-FileHash`).
2. https://virusscan.jotti.org → "Scan file" → choose it → wait; keep the result's address.
3. https://www.virustotal.com/gui/home/search → paste the hash (someone may have sent it already). If not: https://www.virustotal.com/gui/home/upload → Choose file → confirm → wait.
4. Also the address itself: https://www.virustotal.com/gui/home/url → paste the raw URL → Enter. This rates the **address** (block lists), not the content; the file's own verdicts are behind Details → "Body SHA-256" [I].
Do the same for `skill-refresher.sh` and the two starters.

## 4. AMSI: who sees the script's text and `irm | iex`

A second-opinion scanner registers nothing; this concerns installed real-time products. Definitive test after any install: `Get-ChildItem HKLM:\SOFTWARE\Microsoft\AMSI\Providers` [I].

| product | evidence |
|---|---|
| ESET | "scanning of PowerShell scripts, scripts executed by Windows Script Host" [R] https://help.eset.com/eis/19/en-US/idh_config_detection_engine_advanced.html |
| Dr.Web | module `Dr.Web Amsi-client` checks PowerShell [R, v12 document, Russian] https://st.drweb.com/static/new-www/files/DWCERT-001-Dr.Web-Security-Space-v12_0_ru.pdf |
| Huorong | option "advanced scan of scripts through AMSI", Windows 10+, "will give false positives" [R; whether on by default not stated] manual 6.0.9.0 (5 Feb 2026) https://cdn-www.huorong.cn/Public/Uploads/uploadfile/files/20260205/火绒安全软件%206.0%20用户操作手册（6.0.9.0版本）.pdf |
| Malwarebytes | setting "Advanced script and file-less protection (AMSI)" [R] https://help.malwarebytes.com/hc/en-us/articles/31589473738779 |
| Sophos Home | article "Sophos Antimalware Scan Interface (AMSI) - FAQ" [R title only] https://support.home.sophos.com/hc/en-us/articles/360049430472 |
| AVG / Avast | AMSI support added 2016 [R, archived AVG notes] https://support.avg.com/answers?id=906b00000008oUTAAY |
| Kaspersky | "AMSI Protection" component, on by default, business and Security Cloud documents [S] https://support.kaspersky.com/KESWin/12.5/en-US/173854.htm |
| Bitdefender | AMSI provider in GravityZone (business) [R] https://techzone.bitdefender.com/en/security-layers/protection/fileless-protection.html ; consumer 2016 [S] |
| McAfee, Trend Micro | only a community list (McAfee 2018; Trend's business product) [R] https://github.com/subat0mik/whoamsi |
| Norton, Avira, 360 | no maker's statement found |

## 5. Guards that ask the person (defaults)

| guard | default, for our actions |
|---|---|
| Windows Defender Firewall | outbound allowed [S]: no prompt |
| Kaspersky (consumer) | apps of trusted vendors such as Microsoft are "Trusted", activity not checked [S], so `powershell.exe` asks nothing [I]. https://support.kaspersky.com/help/Kaspersky/Win21.8/en-US/68159.htm |
| Norton Smart Firewall | Automatic Program Control on, "Smart Mode": decides itself; alerts possible for unknown programs [R]. https://support.norton.com/sp/en/us/home/current/solutions/v20240108181338560 |
| **Comodo / Xcitium** | **the riskiest.** Containment on by default; unknown files younger than 3 days, or created by "Pseudo File Downloaders" (their examples include powershell.exe), "Run Virtually" [R]; script analysis on by default [R], PowerShell being among analysed programs is [I]. Our fresh script and starters would likely run in the sandbox, its task and folders never reaching the real system [I]. https://help.comodo.com/topic-72-1-766-9170-.html https://help.comodo.com/topic-72-1-766-13949-Script-Analysis-Settings.html |
| ZoneAlarm | default for programs not found on the maker's pages |
| GlassWire | "Click to block lets all apps connect by default"; "Ask to connect" is paid and off [R]. https://www.glasswire.com/userguide/ |
| simplewall | "By default, simplewall blocks ALL applications" [R] |
| Huorong | network control off by default (on: asks for every program) [R]; "system hardening" prompts by built-in rules, whose list (scheduled tasks? PATH?) the manual does not give [R] |
| 360 | nothing found |
| **LuLu** (macOS) | allows Apple and already installed programs silently [R], **but `curl`, `bash`, `zsh`, `osascript`, `python` are on a "graylist" that alerts although Apple signed** [R, source] → expect an alert for `curl` in the README command and in scheduled runs [I]. https://github.com/objective-see/LuLu/blob/master/LuLu/Extension/GrayList.m https://objective-see.org/products/lulu.html |
| **BlockBlock** (macOS) | alerts whenever anything is made persistent, e.g. each new LaunchAgent: one per enabled skill [R for persistence; I for the count]; "Block" removes the item [R]. https://objective-see.org/products/blockblock.html |
| Little Snitch | factory rules let system processes connect; other connections alert in alert mode; first start offers silent mode [S]; whether `curl` is covered: not found. https://help.obdev.at/littlesnitch6/intro-getting-started |

No maker's page found that says any of these asks about a change to PATH.
