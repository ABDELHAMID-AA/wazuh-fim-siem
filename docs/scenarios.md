# Attack scenarios

Simulations run in an isolated, authorized lab to validate the detections. No malware, payloads, delivery URLs or wordlists are included. Where the lab used offensive tooling (a ransomware-like test binary, Hydra) only the resulting telemetry is described, and a benign helper in `scripts/testing/` reproduces it.

All Windows scenarios ran on the domain controller (agent label `windows-server`); the workstation was not exercised.

## 1. Ransomware-like chain (T1059.001, T1105, T1204, T1547.001, T1486)

1. PowerShell downloaded an archive containing a test executable, which ran from the Downloads folder.
2. The program added a Run-key value for persistence.
3. It encrypted 37 files and showed a ransom screen, producing a burst of file modifications.

Result: execution from a user directory and Run-key persistence were detected, then **120105** (level 14) fired with a Telegram message.
Safe reproduction: `windows-run-key-test.ps1` (persistence), `windows-fim-burst.ps1` (mass modification, dummy files only).

![Ransom screen of the test binary (cropped)](../screenshots/16-ransomware-test-screen.png)
![Alert 120105](../screenshots/15-alert-ransomware-correlation.png)
![Process execution dashboard](../screenshots/10-dashboard-process-execution.png)

Takeaway: FIM plus a frequency rule catches the loud part quickly, but it detects impact rather than preventing it. Pair it with early-stage detections and offline backups.

## 2. Active Directory compromise (T1110, T1078, T1136, T1098)

1. Hydra against a domain account until valid credentials were found, then a successful logon.
2. A new domain user was created.
3. Atomic Red Team T1098-2 (*Domain Account and Group Manipulate*) added it to a privileged group.

Result: **100200**, **110152** and **102020** fired, each with a Telegram message, and the AD dashboard showed the new account and group change. Rule 100700 (success after brute force) never fired, which is why it was removed.
Safe reproduction: `windows-failed-logon-burst.ps1` (mind the 5-attempt lockout), `windows-ad-user-group-test.ps1`.

![Brute-force alert](../screenshots/20-telegram-brute-force.png)

## 3. Linux SSH compromise (T1110, T1078, T1136)

1. Hydra against SSH until valid credentials were found, then an SSH login.
2. `useradd` created a secondary local account.

Result: stock PAM "multiple failed logins" alert, then stock rule **5902** (new user), with Telegram messages for level >= 8. Rule 5715 (SSH success) is level 3, so a login right after many failures is easy to miss: a "success after failures" rule is the obvious next step.
Safe reproduction: `linux-failed-ssh-burst.sh`, `linux-create-test-user.sh`.

![FIM alert on the web root](../screenshots/05-fim-alert-linux-webroot.png)

Prevention matters as much as detection: key-only SSH, no password auth, fail2ban or rate limiting, and not exposing SSH.
