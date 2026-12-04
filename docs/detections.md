# Detections

All custom rules are in [`detection-rules/local_rules.xml`](../detection-rules/local_rules.xml). Severity follows Wazuh (3 low to 15 critical); Telegram forwards level >= 8.

**Status:** *Validated* = fired during a lab attack run (single run). *Untested* = reconstructed or changed after the lab; check with `wazuh-logtest` before relying on it.

| Rule | Level | Detects | ATT&CK | Status |
|---|---|---|---|---|
| 100110 | 5 | Failed logon (4625) | T1110 | Validated |
| 100200 | 8 | 5 failures / 300 s, same target user | T1110 | Validated |
| 100100 | 3 | Successful logon (4624) | - | Informational |
| 100900 | 0 | Base rule: process creation (4688) | - | Untested |
| 120100 | 6 | PowerShell started | T1059.001 | Untested |
| 120101 | 12 | PowerShell download cradle | T1105 | Untested |
| 120102 | 12 | PowerShell using curl | T1105 | Untested |
| 120103 | 10 | Executable started from Downloads/Temp/Desktop | T1204 | Untested |
| 101100 | 12 | Encoded PowerShell command | T1059.001 | Untested |
| 110152 | 10 | AD user created (4720) | T1136.002 | Validated |
| 102020 | 12 | Member added to a security group (4728/4732/4756) | T1098 | Validated |
| 120104 | 6 | Any FIM event | - | Used by 120105 |
| 120105 | 14 | 30 FIM events / 60 s on the same agent | T1486 | Validated |

Stock rules relied on for Linux: sshd/PAM authentication failures, 5715 (SSH success), 5902 (new user), and the syscheck rules (e.g. 550 on a changed web-root file).

## Changes made after the lab

- **Process rules rebuilt on Event 4688.** The lab alerts for process execution used rules that were not saved. 120100-120103 and 101100 are rebuilt on a new base rule 100900 (4688 with command line). They match the intent of the lab detections but have not been run against live telemetry.
- **120105** now uses `same_agent`, so events from different hosts no longer add up.
- **120100** lowered from 8 to 6 so every PowerShell start does not page Telegram.
- **102020** description corrected: it matches any security group, not only privileged ones.
- ATT&CK `<mitre>` tags added to the rules.
- **100700** (success after brute force, "account compromise") was removed: it mixed `if_matched_sid` and `if_sid` without a `frequency`, and never fired in the lab. A correct version needs a rule on 4624 that uses `if_matched_sid 100200` with `same_field` on the user; write it and test it with `wazuh-logtest` before adding it.

## Known weaknesses

- 100200 counts per user, so password spraying from one IP across many accounts is only partly covered. A per-source-IP rule is the next step.
- 120104 fires on every FIM event and overrides the stock level of syscheck alerts. Real-time FIM on `C:\Users` is noisy; tune with `<ignore>` entries.
- 120105 can be triggered by updates or backups, and a slow encryptor can stay under 30 events a minute.
- 120103 only looks at three user-writable locations.

## Ideas not implemented

Success after failed logons for SSH and Windows, SSH config / `authorized_keys` changes via FIM, LOLBin execution (certutil, mshta, rundll32), GPO changes, AD user deletion, Sysmon-based telemetry, per-IP brute-force correlation.
