# ============================================================
# NVIDIA P0 STATE - WINDOWS 26H2 UYUMLU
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

Write-Log "P0 State betigi baslatildi."

Write-Host "NVIDIA En Yuksek Performans Guc Durumu"
Write-Host "Her Zaman Maksimum Hizlandirma Saatini Zorla`n"
Write-Host "1. Acik (Onerilir)"
Write-Host "2. Varsayilan`n"

while ($true) {
    $choice = Read-Host " "
    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "P0 Durumu: Acik..."
                try {
                    $subkeys = (Get-ChildItem -Path "Registry::HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -Force -ErrorAction Stop).Name
                    foreach ($key in $subkeys) {
                        if ($key -notlike '*Configuration') {
                            reg add "$key" /v "DisableDynamicPstate" /t REG_DWORD /d "1" /f | Out-Null
                            Get-ItemProperty -Path "Registry::$key" -Name 'DisableDynamicPstate' -ErrorAction SilentlyContinue
                        }
                    }
                    Write-Log "P0 Durumu acildi (DisableDynamicPstate=1)."
                } catch {
                    Write-Log "P0 Durumu acma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }
            2 {
                Clear-Host
                Write-Host "P0 Durumu: Varsayilan..."
                try {
                    $subkeys = (Get-ChildItem -Path "Registry::HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -Force -ErrorAction Stop).Name
                    foreach ($key in $subkeys) {
                        if ($key -notlike '*Configuration') {
                            reg add "$key" /v "DisableDynamicPstate" /t REG_DWORD /d "0" /f | Out-Null
                            Get-ItemProperty -Path "Registry::$key" -Name 'DisableDynamicPstate' -ErrorAction SilentlyContinue
                        }
                    }
                    Write-Log "P0 Durumu varsayilana donduruldu (DisableDynamicPstate=0)."
                } catch {
                    Write-Log "P0 Durumu varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }
        }
    } else {
        Write-Host "Gecersiz giris. Lutfen gecerli bir secenek secin (1-2)." -ForegroundColor Yellow
    }
}
