# ============================================================
# ERISILEBILIRLIK AYARLARI - WINDOWS 26H2 UYUMLU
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

Write-Log "Erisilebilirlik betigi baslatildi."

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "    Erisilebilirlik Ayarlari Yoneticisi    " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "1. Ayarlari Uygula (Ekran Okuyucu & Yardimlari Kapat)"
Write-Host "2. Ayarlari Kapat (Varsayilana Don)`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    New-Item -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "DuckAudio" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "WinEnterLaunchEnabled" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "ScriptingEnabled" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "OnlineServicesEnabled" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Narrator" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator" -Name "NarratorCursorHighlight" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator" -Name "CoupleNarratorCursorKeyboard" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Ease of Access" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Ease of Access" -Name "selfvoice" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Ease of Access" -Name "selfscan" -Value 0 -Type DWord

                    New-Item -Path "HKCU:\Control Panel\Accessibility" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility" -Name "Sound on Activation" -Value 0 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility" -Name "Warning Sounds" -Value 0 -Type DWord

                    $paths = @(
                        @{Path="HKCU:\Control Panel\Accessibility\HighContrast"; Values=@{Flags="4194"}},
                        @{Path="HKCU:\Control Panel\Accessibility\Keyboard Response"; Values=@{Flags="2"; AutoRepeatRate="0"; AutoRepeatDelay="0"}},
                        @{Path="HKCU:\Control Panel\Accessibility\MouseKeys"; Values=@{Flags="130"; MaximumSpeed="39"; TimeToMaximumSpeed="3000"}},
                        @{Path="HKCU:\Control Panel\Accessibility\StickyKeys"; Values=@{Flags="2"}},
                        @{Path="HKCU:\Control Panel\Accessibility\ToggleKeys"; Values=@{Flags="34"}},
                        @{Path="HKCU:\Control Panel\Accessibility\SoundSentry"; Values=@{Flags="0"; FSTextEffect="0"; TextEffect="0"; WindowsEffect="0"}},
                        @{Path="HKCU:\Control Panel\Accessibility\SlateLaunch"; Values=@{ATapp=""; LaunchAT=0}}
                    )

                    foreach ($item in $paths) {
                        New-Item -Path $item.Path -Force | Out-Null
                        foreach ($key in $item.Values.Keys) {
                            $val = $item.Values[$key]
                            $type = if ($val -is [int]) { "DWord" } else { "String" }
                            Set-ItemProperty -Path $item.Path -Name $key -Value $val -Type $type
                        }
                    }

                    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                    Write-Log "Erisilebilirlik ayarlari uygulandi."
                    Write-Host "Erisilebilirlik ayarlari uygulandi." -ForegroundColor Green
                } catch {
                    Write-Log "Erisilebilirlik ayarlama hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }
            2 {
                Clear-Host
                try {
                    New-Item -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "DuckAudio" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "WinEnterLaunchEnabled" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "ScriptingEnabled" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator\NoRoam" -Name "OnlineServicesEnabled" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Narrator" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator" -Name "NarratorCursorHighlight" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Narrator" -Name "CoupleNarratorCursorKeyboard" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\Software\Microsoft\Ease of Access" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Ease of Access" -Name "selfvoice" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Ease of Access" -Name "selfscan" -Value 1 -Type DWord

                    New-Item -Path "HKCU:\Control Panel\Accessibility" -Force | Out-Null
                    Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility" -Name "Sound on Activation" -Value 1 -Type DWord
                    Set-ItemProperty -Path "HKCU:\Control Panel\Accessibility" -Name "Warning Sounds" -Value 1 -Type DWord

                    $pathsDefault = @(
                        @{Path="HKCU:\Control Panel\Accessibility\HighContrast"; Values=@{Flags="126"}},
                        @{Path="HKCU:\Control Panel\Accessibility\Keyboard Response"; Values=@{Flags="58"; AutoRepeatRate="6"; AutoRepeatDelay="400"}},
                        @{Path="HKCU:\Control Panel\Accessibility\MouseKeys"; Values=@{Flags="58"; MaximumSpeed="40"; TimeToMaximumSpeed="3000"}},
                        @{Path="HKCU:\Control Panel\Accessibility\StickyKeys"; Values=@{Flags="506"}},
                        @{Path="HKCU:\Control Panel\Accessibility\ToggleKeys"; Values=@{Flags="58"}},
                        @{Path="HKCU:\Control Panel\Accessibility\SoundSentry"; Values=@{Flags="2"; FSTextEffect="0"; TextEffect="0"; WindowsEffect="0"}},
                        @{Path="HKCU:\Control Panel\Accessibility\SlateLaunch"; Values=@{ATapp=""; LaunchAT=1}}
                    )

                    foreach ($item in $pathsDefault) {
                        New-Item -Path $item.Path -Force | Out-Null
                        foreach ($key in $item.Values.Keys) {
                            $val = $item.Values[$key]
                            $type = if ($val -is [int]) { "DWord" } else { "String" }
                            Set-ItemProperty -Path $item.Path -Name $key -Value $val -Type $type
                        }
                    }

                    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                    Write-Log "Erisilebilirlik ayarlari varsayilana donduruldu."
                    Write-Host "Erisilebilirlik ayarlari varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Erisilebilirlik varsayilana dondurme hatasi: $_" "HATA"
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
