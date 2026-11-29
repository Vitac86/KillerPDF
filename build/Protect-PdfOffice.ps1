#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
Blocks inbound/outbound network access for the extracted PDF Office candidate executables.
Run from the fixed-path distribution, before starting the editor. Does not launch the editor.
Does not change global firewall settings. Moving the folder requires rerunning the script.
This does not constrain Windows services, network drives, cloud KSPs or arbitrary other processes.
#>
[CmdletBinding()]
param([string]$PayloadDirectory = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = (Resolve-Path -LiteralPath $PayloadDirectory).Path
$main = Join-Path $root 'KillerPDF.App.exe'
if (-not (Test-Path -LiteralPath $main -PathType Leaf)) {
    throw "Expected the extracted PDF Office payload: $main"
}
if (@(Get-NetFirewallProfile -PolicyStore ActiveStore | Where-Object { $_.Enabled -ne 'True' }).Count -gt 0) {
    throw 'At least one Windows Firewall profile is disabled. Ask your administrator to enable it.'
}
$executables = @(Get-ChildItem -LiteralPath $root -Filter '*.exe' -File -Recurse)
if ($executables.Count -eq 0) { throw 'No executables found.' }
$sha = [Security.Cryptography.SHA256]::Create()
try {
    foreach ($exe in $executables) {
        $digest = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($exe.FullName.ToUpperInvariant()))).Replace('-', '')
        foreach ($direction in @('Outbound','Inbound')) {
            $name = "PDFOffice-Offline-$direction-$digest"
            $existing = Get-NetFirewallRule -Name $name -PolicyStore PersistentStore -ErrorAction SilentlyContinue
            if (-not $existing) {
                New-NetFirewallRule -Name $name -DisplayName "PDF Office offline: $direction $($exe.Name)" -Group 'PDF Office offline' -Program $exe.FullName -Direction $direction -Action Block -Profile Any -Enabled True -PolicyStore PersistentStore | Out-Null
            }
            $active = Get-NetFirewallRule -Name $name -PolicyStore ActiveStore -ErrorAction Stop
            $filter = $active | Get-NetFirewallApplicationFilter
            if ($active.Enabled -ne 'True' -or $active.Action -ne 'Block' -or $active.Direction -ne $direction -or $active.Profile -ne 'Any' -or $filter.Program -ine $exe.FullName) {
                throw "Effective firewall rule does not match expected policy: $name"
            }
            Write-Host "$direction blocked: $($exe.FullName)"
        }
    }
}
finally { $sha.Dispose() }
Write-Host 'Rules verified in ActiveStore. Close this elevated shell and launch KillerPDF.App.exe as a normal user. Use a disconnected VM for security validation.'
