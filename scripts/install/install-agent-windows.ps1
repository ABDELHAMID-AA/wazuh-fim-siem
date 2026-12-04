<#
.SYNOPSIS
  Install and enroll a Wazuh agent on Windows (run in an elevated PowerShell).

.NOTES
  Follows the standard Wazuh MSI install. Verify the URL/version for your release.

.EXAMPLE
  .\install-agent-windows.ps1 -Manager <manager address> -AgentName DC01 -Version 4.7.5
#>
param(
  [Parameter(Mandatory = $true)][string]$Manager,
  [string]$AgentName = $env:COMPUTERNAME,
  [string]$Version   = "4.7.5"
)
$ErrorActionPreference = "Stop"

$msi = Join-Path $env:TEMP "wazuh-agent.msi"
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-$Version-1.msi" -OutFile $msi

Start-Process msiexec.exe -Wait -ArgumentList @(
  "/i", "`"$msi`"", "/q",
  "WAZUH_MANAGER=$Manager",
  "WAZUH_AGENT_NAME=$AgentName"
)

Start-Service -Name "WazuhSvc"
Get-Service -Name "WazuhSvc"
Write-Host "Agent '$AgentName' installed. Confirm it is Active in the Wazuh dashboard."
