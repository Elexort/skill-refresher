# State: arm-machine

## Lead found (before any run)
- Others: `Trojan:Win32/Gracing.I` detected by Defender in GitHub's own agent `...\Temp\provjobd.exe<n>` once exclusions are removed; the job then ends "lost communication", no log.
  actions/runner-images#15272 (Server 2022; closed, "garble" false positive), 3xDevOps/aether PR 517 (windows-11-arm, 1 in 4; fix: one exclusion for that path), preloop PR 2256.
- Our job removes all exclusions. Hypothesis to measure, not yet shown here.

## Rounds
- 1 (branch try-arm-r1, being built): ARM, 2x as the job is now, 3x with Update-MpSignature, 3x update + exclusion for provjobd; each machine sends heartbeats to branch try-arm-hb-r1-<job> by the contents API.

## Results so far
- Round 1 (run 53171257016, deleted; log in scratchpad/arm/r1.log): broke at once (MpCmdRun's exit 2 failed the steps), but `MpCmdRun -Scan -ScanType 3 -DisableRemediation` on the running `C:\Users\RUNNER~1\AppData\Local\Temp\provjobd.exe<n>` said Trojan:Win32/Gracing.I on 3/3 read, already with the image's signatures 1.465.81.0, and with 1.469.74.0 after update. sha256 FB593294…, the same on all. hosted-compute-agent: clean. Image: exclusions C:\ and D:\, platform 4.18.26100.4, signatures 13 Dec, RTP and tamper protection on, machine up ~5 min at job start.
- Round 2 (run 53171633151, branch try-arm-r2, heartbeats try-arm-hb-r2-*): 2x update (expect death), 2x no update but the agent's file is read after 1 min, 3x with the one exclusion (update and read), 1x x64 with update.
- Round 2 (53171633151, deleted): excl (one exception for provjobd.exe*, update + the file read) 3/3 passed, no detection; update: 1/2 silent (1116 with process:_pid, Source: System, ~1 min after the new signatures took; provjobd and Runner.Listener gone, then nothing; "exceeded 16m", no log) - the survivor and the x64 one already had the newest signatures at start; touch (exclusions removed, file read, job step failed on the read): detection at once.
- Round 3 (53173056529, deleted): touch without update, job goes on: file detection + quarantine "restart needed" does not kill (2/2 passed on 1.465.81); 1/3 silent when the machine updated itself to 1.469.74 and Defender then found the *process* (Source: System).
- .github/workflows/test.yml edited (not committed): Update-MpSignature back on ARM, one exception = the running provjobd file, -CheckExclusion.
- Round 4 (53174331942, branch try-arm-r4): that job, 8x ARM + 1x x64.
- Debt to report: tests/guards/defender.yml removes all exclusions the same way (and skips Update on ARM).
- Round 4 (53174331942, to delete): exception = the running file by its long path: 6 of 8 ARM silent (no answer to cancel), 2 ARM and x64 passed (they had the newest signatures at start). So an exception by the long path alone does not hold: the process detection names the short path RUNNER~1.
- Now: exception = C:\Users\*\AppData\Local\Temp\provjobd.exe* (test.yml, not committed; docs edited too, research.md to be brought in line). Round 5 (53176412097, branch try-arm-r5, heartbeats try-arm-hb-r5-<n>), the LAST round: that job 8x ARM + x64.
- Round 5 (deleted): 8/8 ARM and x64 passed, 6 ARM renewed Defender during the job, no detection but the test virus. All try-arm branches and runs deleted.
- Reviewed (sonnet): workflow fine; two corrections in research.md made. Done: commit [skip ci], push arm-machine, report.
