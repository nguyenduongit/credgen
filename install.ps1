$ErrorActionPreference = "Stop"

$RepoOwner = "nguyenduongit"
$RepoName  = "credgen"
$InstallDir = "$HOME\.local\bin"
$Asset = "credgen-windows-x86_64.exe"
$Url = "https://github.com/$RepoOwner/$RepoName/releases/latest/download/$Asset"

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$DestPath = Join-Path $InstallDir "credgen.exe"

Write-Host "==> Dang tai credgen cho Windows..."
Invoke-WebRequest -Uri $Url -OutFile $DestPath -UseBasicParsing

Write-Host "Da cai vao: $DestPath"

if ($env:Path -notlike "*$InstallDir*") {
    Write-Host "Them $InstallDir vao PATH..."
    [Environment]::SetEnvironmentVariable("Path", "$InstallDir;$env:Path", "User")
    Write-Host "Mo lai terminal roi go: credgen"
} else {
    Write-Host "Chay ngay bang lenh: credgen"
}
