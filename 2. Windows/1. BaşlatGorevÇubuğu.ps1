# ============================================================
# BASLAT MENUSU VE GOREV CUBUGU - WINDOWS 26H2 UYUMLU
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
Write-Log "Baslat menusu ve gorev cubugu betigi baslatildi."

Write-Host "1. Baslat Menusu ve Gorev Cubugu: Temiz"
Write-Host "2. Baslat Menusu ve Gorev Cubugu: Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "Baslat Menusu ve Gorev Cubugu: Temiz..."
                Write-Host ""

                $TaskbarClean = @'
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Dsh]
"AllowNewsAndInterests"=dword:00000000

[HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\Windows Feeds]
"EnableFeeds"=dword:00000000

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced]
"TaskbarAl"=dword:00000000
"ShowTaskViewButton"=dword:00000000
"TaskbarMn"=dword:00000000
"TaskbarDa"=dword:00000000
"ShowCopilotButton"=dword:00000000

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Search]
"SearchboxTaskbarMode"=dword:00000000

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer]
"HideSCAMeetNow"=dword:00000001

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\current\device\Start]
"HideRecommendedSection"=dword:00000001

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\current\device\Education]
"IsEducationEnvironment"=dword:00000001

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer]
"HideRecommendedSection"=dword:00000001

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start]
"AllAppsViewMode"=dword:00000002
'@

                try {
                    Set-Content -Path "$env:SystemRoot\Temp\taskbarclean.reg" -Value $TaskbarClean -Force -Encoding Unicode
                    Start-Process -Wait "regedit.exe" -ArgumentList "/S `"$env:SystemRoot\Temp\taskbarclean.reg`"" -WindowStyle Hidden
                    Write-Log "Gorev cubugu registry temizligi uygulandi."
                } catch {
                    Write-Log "Gorev cubugu registry hatasi: $_" "HATA"
                    Write-Host "Registry hatasi: $_" -ForegroundColor Red
                }

                cmd /c "reg delete `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband`" /f >nul 2>&1"
                Remove-Item "$env:USERPROFILE\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null

                $notifyiconsettings = Get-ChildItem -Path 'registry::HKEY_CURRENT_USER\Control Panel\NotifyIconSettings' -Recurse -Force -ErrorAction SilentlyContinue
                foreach ($setreg in $notifyiconsettings) {
                    $properties = Get-ItemProperty -Path "registry::$setreg" -ErrorAction SilentlyContinue
                    if ($null -ne $properties.IsPromoted) {
                        Set-ItemProperty -Path "registry::$setreg" -Name 'IsPromoted' -Value 1 -Force -ErrorAction SilentlyContinue
                    }
                }

                $folders = @(
                    "$env:USERPROFILE\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Accessibility",
                    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Accessibility",
                    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Accessories"
                )
                foreach ($folder in $folders) {
                    if (Test-Path $folder) {
                        cmd /c "attrib +h `"$folder`" >nul 2>&1"
                        cmd /c "attrib +h `"$folder\*.*`" /s /d >nul 2>&1"
                    }
                }

                Write-Host "Start2.bin korunuyor."
                cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Start`" /v `"AllAppsViewMode`" /t REG_DWORD /d `"2`" /f >nul 2>&1"

                Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue
                Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                Start-Process explorer.exe

                Remove-Item "$env:SystemRoot\Temp\taskbarclean.reg" -Force -ErrorAction SilentlyContinue
                Write-Log "Temiz gorev cubugu ayarlari tamamlandi."
                Write-Host ""
                Write-Host "Tamamlandi." -ForegroundColor Green
                exit
            }

            2 {
                Clear-Host
                Write-Host "Baslat Menusu ve Gorev Cubugu: Varsayilan..."
                Write-Host ""

                $TaskbarDefault = @'
Windows Registry Editor Version 5.00

[-HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Dsh]

[-HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\Windows Feeds]

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced]
"TaskbarAl"=-
"ShowTaskViewButton"=-
"TaskbarMn"=-
"TaskbarDa"=-
"ShowCopilotButton"=-

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Search]
"SearchboxTaskbarMode"=-

[-HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer]

[-HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\current\device\Start]

[-HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\current\device\Education]

[HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Explorer]
"HideRecommendedSection"=-

[HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Start]
"AllAppsViewMode"=dword:00000000
'@

                try {
                    Set-Content -Path "$env:SystemRoot\Temp\taskbardefault.reg" -Value $TaskbarDefault -Force -Encoding Unicode
                    Start-Process -Wait "regedit.exe" -ArgumentList "/S `"$env:SystemRoot\Temp\taskbardefault.reg`"" -WindowStyle Hidden
                    Write-Log "Gorev cubugu varsayilan registry uygulandi."
                } catch {
                    Write-Log "Gorev cubugu varsayilan registry hatasi: $_" "HATA"
                    Write-Host "Registry hatasi: $_" -ForegroundColor Red
                }

                $notifyiconsettings = Get-ChildItem -Path 'registry::HKEY_CURRENT_USER\Control Panel\NotifyIconSettings' -Recurse -Force -ErrorAction SilentlyContinue
                foreach ($setreg in $notifyiconsettings) {
                    $properties = Get-ItemProperty -Path "registry::$setreg" -ErrorAction SilentlyContinue
                    if ($null -ne $properties.IsPromoted) {
                        Set-ItemProperty -Path "registry::$setreg" -Name 'IsPromoted' -Value 0 -Force -ErrorAction SilentlyContinue
                    }
                }

                $folders = @(
                    "$env:USERPROFILE\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Accessibility",
                    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Accessibility",
                    "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Accessories"
                )
                foreach ($folder in $folders) {
                    if (Test-Path $folder) {
                        cmd /c "attrib -h `"$folder`" >nul 2>&1"
                        cmd /c "attrib -h `"$folder\*.*`" /s /d >nul 2>&1"
                    }
                }

                Write-Host "Start2.bin korunuyor."
                cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Start`" /v `"AllAppsViewMode`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                Stop-Process -Name StartMenuExperienceHost -Force -ErrorAction SilentlyContinue
                Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                Start-Process explorer.exe

                Remove-Item "$env:SystemRoot\Temp\taskbardefault.reg" -Force -ErrorAction SilentlyContinue
                Write-Log "Varsayilan gorev cubugu ayarlari tamamlandi."
                Write-Host ""
                Write-Host "Varsayilan ayarlar uygulandi." -ForegroundColor Green
                exit
            }
        }
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 veya 2 girin." -ForegroundColor Yellow
    }
}
