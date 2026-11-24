# ============================================================
# POLLING RATE SINIR KALDIR - WINDOWS 26H2 UYUMLU
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

function Write-Log {
    param([string]$Mesaj, [string]$Seviye = "BILGI")
    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"
    try { Add-Content -Path $LogFile -Value $Satir -Encoding UTF8 -ErrorAction SilentlyContinue } catch {}
}

# YONETICI OLARAK CALISTIR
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

Write-Log "PollingRate betigi baslatildi."

Write-Host "Arka Plan Yoklama Hizi Siniri:`n"
Write-Host "1. Kapali (Onerilir)"
Write-Host "2. Varsayilan (125 Hz)`n"

while ($true) {
    $choice = Read-Host " "

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    cmd /c "reg add `"HKCU\Control Panel\Mouse`" /v `"RawMouseThrottleEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    Write-Log "PollingRate siniri kaldirildi (RawMouseThrottleEnabled=0)."
                    Write-Host "Yoklama hizi siniri kaldirildi." -ForegroundColor Green
                } catch {
                    Write-Log "PollingRate sinir kaldirma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }
            2 {
                Clear-Host
                try {
                    cmd /c "reg delete `"HKCU\Control Panel\Mouse`" /v `"RawMouseThrottleEnabled`" /f >nul 2>&1"
                    Write-Log "PollingRate varsayilana donduruldu."
                    Write-Host "Yoklama hizi siniri varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "PollingRate varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }
        }
    } else {
        Write-Host "Gecersiz giris. Lutfen 1 veya 2 seceneklerinden birini secin." -ForegroundColor Yellow
    }
}
