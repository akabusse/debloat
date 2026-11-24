# ============================================================
# DONANIM VE SES AYARLARI - WINDOWS 26H2 UYUMLU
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

Write-Log "Donanim ve ses betigi baslatildi."

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "     Donanim, Ses ve Guc Yoneticisi       " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "1. Ayarlari Uygula (Tum Sesleri Kapat, Fare Ivmesini Kaldir vb.)"
Write-Host "2. Varsayilana Don`n"

while ($true) {
    $choice = Read-Host "Seciminiz"
    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Name "ShowLockOption" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Name "ShowSleepOption" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Multimedia\Audio" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Multimedia\Audio" -Name "UserDuckingPreference" -Value 3 -Type DWord

                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Name "DisableStartupSound" -Value 1 -Type DWord

                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\EditionOverrides" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\EditionOverrides" -Name "UserSetting_DisableStartupSound" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\AppEvents\Schemes" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\AppEvents\Schemes" -Name "(default)" -Value ".None" -Type String

                    $soundEvents = @(
                        ".Default\.Default\.Current",
                        ".Default\CriticalBatteryAlarm\.Current",
                        ".Default\DeviceConnect\.Current",
                        ".Default\DeviceDisconnect\.Current",
                        ".Default\DeviceFail\.Current",
                        ".Default\FaxBeep\.Current",
                        ".Default\LowBatteryAlarm\.Current",
                        ".Default\MailBeep\.Current",
                        ".Default\MessageNudge\.Current",
                        ".Default\Notification.Default\.Current",
                        ".Default\Notification.IM\.Current",
                        ".Default\Notification.Mail\.Current",
                        ".Default\Notification.Proximity\.Current",
                        ".Default\Notification.Reminder\.Current",
                        ".Default\Notification.SMS\.Current",
                        ".Default\ProximityConnection\.Current",
                        ".Default\SystemAsterisk\.Current",
                        ".Default\SystemExclamation\.Current",
                        ".Default\SystemHand\.Current",
                        ".Default\SystemNotification\.Current",
                        ".Default\WindowsUAC\.Current",
                        "sapisvr\DisNumbersSound\.current",
                        "sapisvr\HubOffSound\.current",
                        "sapisvr\HubOnSound\.current",
                        "sapisvr\HubSleepSound\.current",
                        "sapisvr\MisrecoSound\.current",
                        "sapisvr\PanelSound\.current"
                    )

                    foreach ($s in $soundEvents) {
                        $path = "HKCU:\AppEvents\Schemes\Apps\$s"
                        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
                        Set-ItemProperty -Path $path -Name "(default)" -Value "" -Type String
                    }

                    New-Item -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" -Name "DisableAutoplay" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\Control Panel\Mouse" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0" -Type String
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0" -Type String
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0" -Type String

                    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" -Name "PreventDeviceMetadataFromNetwork" -Value 1 -Type DWord

                    Write-Log "Ses ve donanim ayarlari uygulandi."
                    Write-Host "Ses ve donanim ayarlari uygulandi." -ForegroundColor Green
                } catch {
                    Write-Log "Donanim/ses ayarlama hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }
            2 {
                Clear-Host
                try {
                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Name "ShowLockOption" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" -Name "ShowSleepOption" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Multimedia\Audio" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Multimedia\Audio" -Name "UserDuckingPreference" -Value 0 -Type DWord

                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Name "DisableStartupSound" -Value 0 -Type DWord

                    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\EditionOverrides" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\EditionOverrides" -Name "UserSetting_DisableStartupSound" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\AppEvents\Schemes" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\AppEvents\Schemes" -Name "(default)" -Value ".Default" -Type String

                    New-Item -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" -Name "DisableAutoplay" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\Control Panel\Mouse" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "1" -Type String
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "6" -Type String
                    Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "10" -Type String

                    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" -Force | Out-Null
                    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Metadata" -Name "PreventDeviceMetadataFromNetwork" -Value 0 -Type DWord

                    Write-Log "Donanim ve ses ayarlari varsayilana donduruldu."
                    Write-Host "Donanim ve ses ayarlari varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Donanim/ses varsayilana dondurme hatasi: $_" "HATA"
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
