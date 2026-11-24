# ============================================================
# COPILOT / WINDOWS AI - WINDOWS 26H2 UYUMLU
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

$ProgressPreference = 'SilentlyContinue'
Write-Log "Copilot/AI betigi baslatildi."

Write-Host "1. Copilot / Windows AI: Kapali (Onerilen)"
Write-Host "2. Copilot / Windows AI: Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "Copilot / Windows AI: Kapatiliyor..."
                try {
                    $stop = "backgroundTaskHost", "Copilot", "CrossDeviceResume", "GameBar", "MicrosoftEdgeUpdate", "msedge", "msedgewebview2", "OneDrive", "OneDrive.Sync.Service", "OneDriveStandaloneUpdater", "Resume", "RuntimeBroker", "Search", "SearchHost", "Setup", "StoreDesktopExtension", "WidgetService", "Widgets"
                    $stop | ForEach-Object { Stop-Process -Name $_ -Force -ErrorAction SilentlyContinue }
                    Get-Process | Where-Object { $_.ProcessName -like "*edge*" } | Stop-Process -Force -ErrorAction SilentlyContinue

                    Get-AppXPackage -AllUsers | Where-Object { $_.Name -like '*Copilot*' } | Remove-AppxPackage -ErrorAction SilentlyContinue

                    cmd /c "reg add `"HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot`" /v `"TurnOffWindowsCopilot`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot`" /v `"TurnOffWindowsCopilot`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    # 26H2: Windows AI / Recall ayarlarini da kapat
                    cmd /c "reg add `"HKCU\Software\Policies\Microsoft\Windows\WindowsAI`" /v `"DisableAIDataAnalysis`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI`" /v `"DisableAIDataAnalysis`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Policies\Microsoft\Windows\WindowsAI`" /v `"TurnOffWindowsCopilot`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI`" /v `"TurnOffWindowsCopilot`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Policies\Microsoft\Windows\WindowsAI`" /v `"AllowRecallEnablement`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI`" /v `"AllowRecallEnablement`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Policies\Microsoft\Windows\WindowsAI`" /v `"DisableClickToDo`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI`" /v `"DisableClickToDo`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    Write-Log "Copilot ve Windows AI kapatildi."
                    Write-Host "Copilot ve Windows AI kapatildi." -ForegroundColor Green
                } catch {
                    Write-Log "Copilot kapatma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }

            2 {
                Clear-Host
                Write-Host "Copilot / Windows AI: Varsayilan ayarlara donduruluyor..."
                try {
                    Get-AppXPackage -AllUsers | Where-Object { $_.Name -like '*Copilot*' } | Foreach {
                        Add-AppxPackage -DisableDevelopmentMode -Register -ErrorAction SilentlyContinue "$($_.InstallLocation)\AppXManifest.xml"
                    }

                    cmd /c "reg delete `"HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot`" /f >nul 2>&1"
                    cmd /c "reg delete `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot`" /f >nul 2>&1"
                    cmd /c "reg delete `"HKCU\Software\Policies\Microsoft\Windows\WindowsAI`" /f >nul 2>&1"
                    cmd /c "reg delete `"HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI`" /f >nul 2>&1"

                    Write-Log "Copilot ve Windows AI varsayilana donduruldu."
                    Write-Host "Copilot ve Windows AI varsayilan ayarlara donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Copilot varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }
        }
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 veya 2 secin." -ForegroundColor Red
    }
}
