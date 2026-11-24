# ============================================================
# ARKA PLAN UYGULAMALARI - WINDOWS 26H2 UYUMLU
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

Write-Log "Arkaplan uygulamalari betigi baslatildi."

Write-Host "1. Arka Plan Uygulamalari: Kapali (Onerilir)"
Write-Host "2. Arka Plan Uygulamalari: Varsayilan`n"

while ($true) {
    $choice = Read-Host " "
    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy`" /v `"LetAppsRunInBackground`" /t REG_DWORD /d `"2`" /f >nul 2>&1"
                    Write-Log "Arka plan uygulamalari kapatildi (LetAppsRunInBackground=2)."
                    Write-Host "Arka plan uygulamalari kapatildi." -ForegroundColor Green
                } catch {
                    Write-Log "Arka plan kapatma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                try { Start-Process ms-settings:privacy-backgroundapps } catch { Write-Log "Ayarlari acma hatasi: $_" "HATA" }
                exit
            }
            2 {
                Clear-Host
                try {
                    cmd /c "reg delete `"HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy`" /v `"LetAppsRunInBackground`" /f >nul 2>&1"
                    Write-Log "Arka plan uygulamalari varsayilana donduruldu."
                    Write-Host "Arka plan uygulamalari varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Arka plan varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                try { Start-Process ms-settings:privacy-backgroundapps } catch { Write-Log "Ayarlari acma hatasi: $_" "HATA" }
                exit
            }
        }
    } else {
        Write-Host "Gecersiz giris. Lutfen gecerli bir secenek secin (1-2)." -ForegroundColor Yellow
    }
}
