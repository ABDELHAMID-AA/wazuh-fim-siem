# Wazuh FIM & SIEM Lab

A hands-on blue-team lab: **Wazuh** as File Integrity Monitoring engine and small centralized SIEM over Windows, Active Directory and Linux, with custom detection rules, dashboards, Telegram alerting, and attack simulations mapped to MITRE ATT&CK.

> **Status:** learning/lab project built in an isolated virtual environment. Results come from single runs, with no latency or false-positive measurements. Read [docs/limitations.md](docs/limitations.md) before drawing conclusions about real-world coverage.

## What it covers

- All-in-one Wazuh (Manager + Indexer + Dashboard) on Ubuntu 22.04, three agents over a Tailscale overlay
- FIM on Windows and Linux (files and persistence registry keys), Windows Event Log and Linux log collection
- Custom rules for brute force, account/group changes, PowerShell and process abuse, ransomware-like mass modification
- Telegram alerts for level >= 8 through a small Python integration (credentials via environment variables)
- Benign, lab-only helper scripts that reproduce each detection

## Architecture

![Architecture](docs/images/architecture-overview.png)

```mermaid
flowchart LR
    DC["DC01 - Windows Server 2022<br/>AD DS + agent"] -->|1514| MGR
    WS["WS01 - Windows 10<br/>agent"] -->|1514| MGR
    WEB["WEB-SERVER - Ubuntu 22.04<br/>Apache + SSH + agent"] -->|1514| MGR
    subgraph WZ["Wazuh server (all-in-one)"]
        MGR["Manager<br/>decoders + rules"] --> IDX["Indexer :9200"] --> DSH["Dashboard :443"]
    end
    MGR -->|"integratord"| TG["Telegram bot"]
```

## Detections

| Scenario | ATT&CK | Rules | Lab result |
|---|---|---|---|
| Windows ransomware-like activity (mass file changes) | T1486 | 120104, 120105 | Detected |
| PowerShell delivery, execution from user directory, Run-key persistence | T1059.001, T1105, T1204, T1547.001 | 120100-120103, 101100, FIM registry alert | Detected |
| AD: brute force, new user, group change | T1110, T1078, T1136, T1098 | 100110, 100200, 110152, 102020 | Detected |
| Linux SSH brute force and new local account | T1110, T1078, T1136 | stock sshd/PAM, 5902 | Detected |

Rule-by-rule status (validated in the lab vs. reconstructed and untested) is in [docs/detections.md](docs/detections.md). Telegram delivery was confirmed for the scenario alerts.

![Alert 120105](screenshots/15-alert-ransomware-correlation.png)
![Telegram 120105](screenshots/19-telegram-ransomware.png)

## Repository layout

```
configs/            agent and manager config excerpts (merge, do not overwrite)
detection-rules/    local_rules.xml, one deployable file
integrations/       Telegram alert forwarder
scripts/            agent install, audit policy, safe test helpers
docs/               deployment, detections, scenarios, limitations
screenshots/        sanitized lab evidence
```

## Quick start

1. Four VMs (Wazuh server 4 vCPU / 8 GB, DC, Windows 10, Ubuntu web server) on an isolated network, joined by Tailscale.
2. Install Wazuh all-in-one, enroll the agents, apply `configs/`.
3. Deploy `detection-rules/local_rules.xml`, validate with `wazuh-analysisd -t`.
4. Optional: install the Telegram integration (`integrations/telegram/README.md`).
5. Reproduce detections with `scripts/testing/`.

Details: [docs/deployment.md](docs/deployment.md), [docs/scenarios.md](docs/scenarios.md).

## Disclaimer

Educational project. Use only on systems you own or are explicitly authorized to test. No malware, payloads or offensive tooling are included, and the test scripts are benign. All hostnames, domains and addresses are placeholders. Nothing here guarantees detection coverage in a real environment.

Released under the MIT License.
