#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $root 'Resources\OcrModels'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
# Upstream's own pinned tessdata_best revision. Network access is build-time only.
$revision = 'e12c65a915945e4c28e237a9b52bc4a8f39a0cec'
$base = "https://raw.githubusercontent.com/tesseract-ocr/tessdata_best/$revision"
foreach ($name in @('eng.traineddata','rus.traineddata','LICENSE')) {
    $target = Join-Path $dir $name
    Invoke-WebRequest -Uri "$base/$name" -OutFile "$target.part" -UseBasicParsing
    if ((Get-Item -LiteralPath "$target.part").Length -le 0) { throw "Empty model or license: $name" }
    Move-Item -LiteralPath "$target.part" -Destination $target -Force
}
Get-ChildItem -LiteralPath $dir -File | Where-Object Name -in @('eng.traineddata','rus.traineddata','LICENSE') |
    Sort-Object Name | ForEach-Object { "{0}  {1}" -f (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant(), $_.Name } |
    Set-Content -LiteralPath (Join-Path $dir 'SHA256SUMS.txt') -Encoding ascii
