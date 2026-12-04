<#
.SYNOPSIS
  Add then remove a benign Run-key value to exercise registry FIM (lab only).

.DESCRIPTION
  Writes a value pointing at notepad.exe under HKLM\...\Run, a key monitored by
  configs/windows/agent-ossec-snippets.xml. Run in an elevated PowerShell.
  For the per-user key use -Hive HKCU and add the matching HKEY_USERS\<SID> entry
  to the agent config (see docs/deployment.md).

.EXAMPLE
  .\windows-run-key-test.ps1 -ConfirmLab
#>
param([ValidateSet("HKLM","HKCU")][string]$Hive = "HKLM", [switch]$ConfirmLab)
if (-not $ConfirmLab) { Write-Error "Refusing to run: pass -ConfirmLab (isolated lab only)."; exit 1 }

$key  = "${Hive}:\Software\Microsoft\Windows\CurrentVersion\Run"
$name = "LabFimTest"
Set-ItemProperty -Path $key -Name $name -Value "C:\Windows\System32\notepad.exe"
Write-Host "Added $name under $Hive. Wait for the next syscheck cycle, then check Integrity monitoring."

Read-Host "Press Enter to remove the value"
Remove-ItemProperty -Path $key -Name $name
Write-Host "Removed $name (the removal is also a registry change and should alert)."
