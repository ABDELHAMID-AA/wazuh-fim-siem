# Limitations

**Scope**
- Small virtual lab: one server, three endpoints, single all-in-one node (no cluster, no HA). Scalability was not assessed.
- Attacks were deliberately simple compared with real multi-stage intrusions.

**Evidence**
- One run per scenario. No detection-latency, false-positive or volume measurements, no evasion testing.
- Evidence is sanitized screenshots, which cannot be verified independently. Black boxes are redactions.
- Screenshot 10 shows 779 of 1,975 process events flagged as suspicious, which suggests a noisy process rule in the lab that has not been tuned.
- The dashboards were not exported, so they cannot be imported directly.
- Windows scenarios ran on the DC only.

**Rules**
- 100900, 120100-120103 and 101100 were rebuilt after the lab and are untested against live telemetry (see [detections.md](detections.md)).
- Brute-force logic is per user, not per source IP.
- FIM correlation is not path-scoped and can be triggered by legitimate bulk changes.

**Operations**
- The Telegram integration reads credentials from the service environment through a systemd drop-in, which was not tested on a live manager.
- Audit policy must be applied or the rules get no events (4688 and command-line logging in particular).
- Default Wazuh credentials, the DSRM password and lab account passwords must be kept outside the repository.

**Next steps**
Sysmon telemetry, threat-intelligence enrichment, Active Response (IP blocking, host isolation), a clustered deployment, exported dashboards, `wazuh-logtest` fixtures with a CI `xmllint` check, and detection latency / false-positive measurements.
