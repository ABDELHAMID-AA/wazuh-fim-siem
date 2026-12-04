# Deployment

Placeholders: `<WAZUH_MANAGER_IP>` is the address agents use (Tailscale IP in the lab); domain `corp.example.local`; hosts `DC01`, `WS01`, `WEB-SERVER`.

## 1. VMs and connectivity

- Wazuh server: Ubuntu 22.04, 4 vCPU, 8 GB RAM
- Domain controller: Windows Server 2022, 2 vCPU, 4 GB, 60 GB
- Workstation: Windows 10; web server: Ubuntu 22.04 with Apache and SSH
- Hypervisor: VMware Workstation or VirtualBox. Install Tailscale on all four machines and use the server's Tailscale address as `<WAZUH_MANAGER_IP>`.
- Restrict Tailscale ACLs so only the needed ports (1514, 1515, 443, and AD ports to the DC) are reachable.

## 2. Wazuh server (all-in-one)

```bash
curl -sO https://packages.wazuh.com/4.7/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
sudo systemctl status wazuh-manager wazuh-indexer wazuh-dashboard
```

The installer prints the admin credentials: store them in a password manager, never in the repo. Dashboard: `https://<server>:443`.

## 3. Active Directory

1. Add the **AD DS** role on the Windows Server, promote it to a new forest `corp.example.local`, functional level 2016, set and store the DSRM password.
2. Create an OU layout and lab accounts (least privilege: only admins in Domain Admins).
3. Join the workstation: point its DNS at the DC and allow DNS 53, Kerberos 88, LDAP 389, SMB 445 from it.

### Audit and lockout policy (GPO)

Without these categories the rules never get events. Apply to the **Default Domain Controllers Policy** (and a workstation GPO for WS01):

| Category | Setting | Events |
|---|---|---|
| Logon | Success + Failure | 4624, 4625 |
| Credential Validation / Kerberos Authentication | Success + Failure | 4776, 4768, 4771 |
| Account Management | Success + Failure | 4720, 4726, 4728, 4732, 4756 |
| Process Creation | Success | 4688 |
| Policy Change | Success + Failure | 4719 |
| Privilege Use | Success + Failure | 4672, 4673 |
| Object Access (File System) | Success + Failure | 4663 (also needs SACLs) |
| Directory Service Access | Success + Failure | 4662 |

Also enable *Administrative Templates > System > Audit Process Creation > Include command line in process creation events*, otherwise the PowerShell rules have no command line to match. `scripts/windows/enable-audit-policy.ps1` does the local equivalent for quick setups (on a DC prefer the GPO).

Password/lockout policy used in the lab: complexity on, lockout after 5 invalid attempts for 10 minutes. A brute-force test therefore also locks the account.

## 4. Agents

Ports: agents to manager `1514/tcp`, enrollment `1515/tcp`. Keep the agent version equal to or older than the manager.

```bash
# Linux
WAZUH_MANAGER=<WAZUH_MANAGER_IP> WAZUH_AGENT_NAME=WEB-SERVER scripts/install/install-agent-linux.sh
```
```powershell
# Windows (elevated)
.\scripts\install\install-agent-windows.ps1 -Manager <WAZUH_MANAGER_IP> -AgentName DC01
```

Check: Dashboard > Agents shows them Active, or `sudo /var/ossec/bin/agent_control -l` on the manager.

## 5. Collection and FIM

Merge the files in `configs/` into each `ossec.conf` (the stock `<syscheck>` already exists: edit it). Restart:

```bash
sudo systemctl restart wazuh-agent      # Linux
```
```powershell
Restart-Service -Name WazuhSvc          # Windows
```

For per-user Run-key monitoring, replace `<SID>` in the Windows config with the user's SID (`whoami /user`): the agent does not expand `HKCU`.

## 6. Rules

```bash
# merge if /var/ossec/etc/rules/local_rules.xml already has your rules
sudo cp detection-rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo /var/ossec/bin/wazuh-analysisd -t
sudo systemctl restart wazuh-manager
```

Test individual rules first with `sudo /var/ossec/bin/wazuh-logtest`.

## 7. Telegram

See [integrations/telegram/README.md](../integrations/telegram/README.md).

## 8. Dashboards

Five dashboards were used: stock *Security events* and *Integrity monitoring*, plus three custom ones (identity/authentication, process execution/PowerShell, AD users and groups). They were not exported as saved objects; rebuild them on the stock indexes using the rules in [detections.md](detections.md).

## 9. Hardening reminders

Change all default and installer credentials, expose the dashboard only to the VPN/lab network, and back up `/var/ossec/etc` after each tested change.
