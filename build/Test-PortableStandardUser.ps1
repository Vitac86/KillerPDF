#Requires -Version 5.1
# Run only on a disposable GitHub-hosted Windows VM. Never change the developer's accounts.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ExePath,
    [Parameter(Mandatory)][string]$EvidenceDirectory
)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:PDF_TEST_HOST -ne 'github-hosted') {
    throw 'This integration test requires a GitHub-hosted runner.'
}
$token = [Guid]::NewGuid().ToString('N')
$name = 'pdfci' + $token.Substring(0, 10)
$work = Join-Path $env:PUBLIC "PDF Office $token"
$proof = Join-Path $work 'evidence'
$pass = ConvertTo-SecureString ('T9!' + [Guid]::NewGuid().ToString('N')) -AsPlainText -Force
$user = New-LocalUser -Name $name -Password $pass
try {
    if ((Get-LocalGroupMember -SID 'S-1-5-32-545').SID.Value -notcontains $user.SID.Value) {
        Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $user
    }
    $cred = [pscredential]::new("$env:COMPUTERNAME\$name", $pass)
    New-Item -Path $proof -ItemType Directory -Force | Out-Null
    Copy-Item -LiteralPath $ExePath -Destination "$work\PDF-Office-Portable.exe"
    Copy-Item -LiteralPath "$PSScriptRoot\Test-GuiStartup.ps1" -Destination $work
    & icacls.exe $work /grant "*$($user.SID.Value):(OI)(CI)RX" | Out-Null
    if ($LASTEXITCODE) { throw 'Cannot grant test folder access.' }
    & icacls.exe $proof /grant "*$($user.SID.Value):(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE) { throw 'Cannot grant test evidence access.' }
    $arguments = '-NoProfile -NonInteractive -File "{0}\Test-GuiStartup.ps1" -ExePath "{0}\PDF-Office-Portable.exe" -EvidenceDirectory "{0}\evidence" -TimeoutSeconds 90' -f $work
    $proc = Start-Process -FilePath "$PSHOME\powershell.exe" -ArgumentList $arguments -WorkingDirectory $work -Credential $cred -LoadUserProfile -PassThru -Wait
    if ($proc.ExitCode -ne 0) { throw "Portable smoke test failed ($($proc.ExitCode))." }
    $report = Get-Content -LiteralPath "$proof\startup.log"
    foreach ($line in 'Administrator=False','System.Private.CoreLib app-local=True','PresentationFramework app-local=True','PASS MainWindow startup') {
        if ($report -notcontains $line) { throw "Missing proof of portable launch: $line" }
    }
    $report | Write-Host
}
finally {
    Remove-LocalUser -SID $user.SID
    if (Test-Path $proof) {
        New-Item -ItemType Directory -Path $EvidenceDirectory -Force | Out-Null
        Copy-Item "$proof\*.log" -Destination $EvidenceDirectory
    }
    if (Test-Path $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
