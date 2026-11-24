# ============================================================
# GUC PLANI AYARLARI - WINDOWS 26H2 UYUMLU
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

Write-Log "Guc plani betigi baslatildi."

Write-Host "Guc Plani Ayarlari`n"
Write-Host "1. Yuksek Performans (Onerilen)"
Write-Host "2. Varsayilan Windows guc ayarlari`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "Yuksek performans guc ayarlari uygulaniyor...`n"
                try {
                    $ultimateOutput = powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1
                    $ultimateGuid = $null
                    foreach ($line in $ultimateOutput) {
                        if ($line -match '([a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12})') {
                            $ultimateGuid = $matches[1]; break
                        }
                    }
                    if (-not $ultimateGuid) {
                        $plans = powercfg /list
                        foreach ($line in $plans) {
                            if ($line -match 'e9a42b02-d5df-448d-aa00-03f14749eb61') { $ultimateGuid = 'e9a42b02-d5df-448d-aa00-03f14749eb61'; break }
                        }
                    }
                    if (-not $ultimateGuid) {
                        $plans = powercfg /list
                        foreach ($line in $plans) {
                            if ($line -match '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c') { $ultimateGuid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; break }
                        }
                    }

                    if ($ultimateGuid) {
                        powercfg /setactive $ultimateGuid
                        Write-Host "Guc plani etkinlestirildi."
                    } else {
                        Write-Host "Guc plani olusturulamadi."
                        Write-Host "Windows Yuksek Performans plani etkinlestiriliyor..."
                        powercfg /setactive SCHEME_MIN
                    }

                    powercfg /change standby-timeout-ac 0
                    powercfg /change standby-timeout-dc 0
                    powercfg /hibernate off

                    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power`" /v `"HiberbootEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling`" /v `"PowerThrottlingOff`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    if ($ultimateGuid) {
                        powercfg /setacvalueindex $ultimateGuid SUB_PROCESSOR PROCTHROTTLEMIN 5
                        powercfg /setdcvalueindex $ultimateGuid SUB_PROCESSOR PROCTHROTTLEMIN 5
                        powercfg /setacvalueindex $ultimateGuid SUB_PROCESSOR PROCTHROTTLEMAX 100
                        powercfg /setdcvalueindex $ultimateGuid SUB_PROCESSOR PROCTHROTTLEMAX 100
                        powercfg /setacvalueindex $ultimateGuid SUB_PROCESSOR SYSTEMCOOLINGPOLICY 1
                        powercfg /setdcvalueindex $ultimateGuid SUB_PROCESSOR SYSTEMCOOLINGPOLICY 1
                        powercfg /setacvalueindex $ultimateGuid SUB_PROCESSOR CPMINCORES 100
                        powercfg /setdcvalueindex $ultimateGuid SUB_PROCESSOR CPMINCORES 100
                        powercfg /setacvalueindex $ultimateGuid SUB_PROCESSOR CPMAXCORES 100
                        powercfg /setdcvalueindex $ultimateGuid SUB_PROCESSOR CPMAXCORES 100
                        powercfg /setactive $ultimateGuid
                    }

                    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\2a737441-1930-4402-8d77-b2bebba308a3\0853a681-27c8-4100-a2fd-82013e970683`" /v `"Attributes`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    if ($ultimateGuid) {
                        powercfg /setacvalueindex $ultimateGuid SUB_USB USBSELECTIVE 0
                        powercfg /setdcvalueindex $ultimateGuid SUB_USB USBSELECTIVE 0
                        powercfg /setacvalueindex $ultimateGuid SUB_PCIEXPRESS ASPM 0
                        powercfg /setdcvalueindex $ultimateGuid SUB_PCIEXPRESS ASPM 0
                        powercfg /change monitor-timeout-ac 10
                        powercfg /change monitor-timeout-dc 10
                        powercfg /setacvalueindex $ultimateGuid SUB_BUTTONS PBUTTONACTION 3
                        powercfg /setdcvalueindex $ultimateGuid SUB_BUTTONS PBUTTONACTION 3
                        powercfg /setactive $ultimateGuid
                    }

                    Write-Host "`nTamamlandi." -ForegroundColor Green
                    Write-Host "Yuksek performans guc ayarlari etkinlestirildi."
                    Write-Log "Yuksek performans guc ayarlari uygulandi."
                    Start-Process powercfg.cpl
                } catch {
                    Write-Log "Guc plani ayarlama hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }

            2 {
                Clear-Host
                Write-Host "Windows varsayilan guc ayarlari geri yukleniyor...`n"
                try {
                    powercfg -restoredefaultschemes
                    powercfg /hibernate on
                    cmd /c "reg delete `"HKLM\SYSTEM\CurrentControlSet\Control\Power`" /v `"HibernateEnabled`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Power`" /v `"HibernateEnabledDefault`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    powercfg /change standby-timeout-ac 30
                    powercfg /change standby-timeout-dc 15
                    cmd /c "reg add `"HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power`" /v `"HiberbootEnabled`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg delete `"HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\System\ControlSet001\Control\Power\PowerSettings\2a737441-1930-4402-8d77-b2bebba308a3\0853a681-27c8-4100-a2fd-82013e970683`" /v `"Attributes`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    powercfg /setactive SCHEME_BALANCED

                    Write-Host "`nTamamlandi." -ForegroundColor Green
                    Write-Host "Windows varsayilan guc ayarlari geri yuklendi."
                    Write-Log "Varsayilan guc ayarlari geri yuklendi."
                    Start-Process powercfg.cpl
                } catch {
                    Write-Log "Guc plani varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }
        }
    } else {
        Write-Host "Gecersiz giris. Lutfen 1 veya 2 girin." -ForegroundColor Red
    }
}
