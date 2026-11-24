# ============================================================
# TEMIZLEME ARACI - WINDOWS 26H2 UYUMLU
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

$Host.UI.RawUI.WindowTitle = $myInvocation.MyCommand.Definition + " (Yonetici)"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.PrivateData.ProgressBackgroundColor = "Black"
$Host.PrivateData.ProgressForegroundColor = "White"
Clear-Host

Write-Log "Temizleme araci betigi baslatildi."

Write-Host "Gecici dosyalar ve gereksiz klasorler temizleniyor...`n"

try {
    Write-Host "  %temp% klasoru temizleniyor..."
    Remove-Item -Path "$env:USERPROFILE\AppData\Local\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    Write-Log "Kullanici temp klasoru temizlendi."

    Write-Host "  Windows Temp klasoru temizleniyor..."
    Remove-Item -Path "$env:SystemDrive\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    Write-Log "Windows temp klasoru temizlendi."

    Write-Host "  Gereksiz klasorler siliniyor..."
    Remove-Item "$env:SystemDrive\inetpub" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    Remove-Item "$env:SystemDrive\PerfLogs" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    Remove-Item "$env:SystemDrive\Windows.old" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    Remove-Item "$env:SystemDrive\DumpStack.log" -Force -ErrorAction SilentlyContinue | Out-Null
    Write-Log "Gereksiz klasorler silindi."

    Write-Host "`nDisk Temizleme araci baslatiliyor..." -ForegroundColor Cyan
    Start-Process cleanmgr.exe
    Write-Log "Disk Temizleme araci baslatildi."

    Write-Host "`nTemizleme islemi tamamlandi." -ForegroundColor Green
} catch {
    Write-Log "Temizleme hatasi: $_" "HATA"
    Write-Host "Hata olustu: $_" -ForegroundColor Red
}

Write-Log "Temizleme araci betigi tamamlandi."
