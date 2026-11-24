# ============================================================
# OYUN MODU - WINDOWS 26H2 UYUMLU
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

function Write-Log {
    param([string]$Mesaj, [string]$Seviye = "BILGI")
    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"
    try { Add-Content -Path $LogFile -Value $Satir -Encoding UTF8 -ErrorAction SilentlyContinue } catch {}
}

if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]"Administrator")) {
    Start-Process PowerShell.exe -ArgumentList (
        "-NoProfile -ExecutionPolicy Bypass -File `"{0}`"" -f $PSCommandPath
    ) -Verb RunAs
    Exit
}

$Host.UI.RawUI.WindowTitle = "Oyun Modu Ayarlari"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.PrivateData.ProgressBackgroundColor = "Black"
$Host.PrivateData.ProgressForegroundColor = "White"
Clear-Host

Write-Log "Oyun modu betigi baslatildi."

Write-Host "1. Oyun Modu Ayarlarini Ac"
Write-Host "2. Cikis`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -eq "1") {
        try {
            Start-Process "ms-settings:gaming-gamemode"
            Write-Log "Oyun modu ayarlari acildi."
        } catch {
            Write-Log "Oyun modu ayarlari acma hatasi: $_" "HATA"
            Write-Host "Hata olustu: $_" -ForegroundColor Red
        }
        exit
    } elseif ($choice -eq "2") {
        exit
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 veya 2 secin." -ForegroundColor Red
    }
}
