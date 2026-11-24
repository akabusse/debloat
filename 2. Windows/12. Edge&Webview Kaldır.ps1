# ============================================================
# EDGE VE WEBVIEW KALDIR - WINDOWS 26H2 UYUMLU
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

Write-Log "Edge ve Webview kaldirma betigi baslatildi."

# INTERNET BAGLANTISI KONTROLU
try {
    Invoke-WebRequest -Uri "https://www.microsoft.com" -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop | Out-Null
} catch {
    Write-Log "Internet baglantisi yok." "HATA"
    Write-Host "Internet baglantisi gerekli.`n" -ForegroundColor Red
    Pause
    exit
}

$ProgressPreference = 'SilentlyContinue'

Write-Host "1. Edge ve WebView: Kaldir (Onerilen)"
Write-Host "2. Edge ve WebView: Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "Edge ve WebView kaldiriliyor..."
                try {
                    $Region = Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Control Panel\DeviceRegion' -Name DeviceRegion -ErrorAction SilentlyContinue

                    Copy-Item (Get-Command reg.exe).Source .\reg1.exe -Force -EA 0
                    & .\reg1.exe add 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Control Panel\DeviceRegion' /v DeviceRegion /t REG_DWORD /d 244 /f >$null

                    $stop = "backgroundTaskHost", "Copilot", "CrossDeviceResume", "GameBar", "MicrosoftEdgeUpdate", "msedge", "msedgewebview2", "OneDrive", "OneDrive.Sync.Service", "OneDriveStandaloneUpdater", "Resume", "RuntimeBroker", "Search", "SearchHost", "Setup", "StoreDesktopExtension", "WidgetService", "Widgets"
                    $stop | ForEach-Object { Stop-Process -Name $_ -Force -ErrorAction SilentlyContinue }
                    Get-Process | Where-Object { $_.ProcessName -like "*edge*" } | Stop-Process -Force -ErrorAction SilentlyContinue

                    $edgeupdate = @()
                    $folders = "LocalApplicationData", "ProgramFilesX86", "ProgramFiles"
                    foreach ($folderType in $folders) {
                        $folder = [Environment]::GetFolderPath($folderType)
                        $edgeupdate += Get-ChildItem "$folder\Microsoft\EdgeUpdate\*.*.*.*\MicrosoftEdgeUpdate.exe" -Recurse -ErrorAction SilentlyContinue
                    }

                    $global:REG = "HKCU:\SOFTWARE", "HKLM:\SOFTWARE", "HKCU:\SOFTWARE\Policies", "HKLM:\SOFTWARE\Policies", "HKCU:\SOFTWARE\WOW6432Node", "HKLM:\SOFTWARE\WOW6432Node", "HKCU:\SOFTWARE\WOW6432Node\Policies", "HKLM:\SOFTWARE\WOW6432Node\Policies"
                    foreach ($location in $REG) {
                        Remove-Item "$location\Microsoft\EdgeUpdate" -Recurse -Force -ErrorAction SilentlyContinue
                    }

                    foreach ($path in $edgeupdate) {
                        if (Test-Path $path) {
                            Start-Process -Wait $path -Args "/unregsvc" | Out-Null
                        }
                        do { Start-Sleep 3 } while ((Get-Process -Name "setup", "MicrosoftEdge*" -ErrorAction SilentlyContinue).Path -like "*\Microsoft\Edge*")
                        if (Test-Path $path) {
                            Start-Process -Wait $path -Args "/uninstall" | Out-Null
                        }
                        do { Start-Sleep 3 } while ((Get-Process -Name "setup", "MicrosoftEdge*" -ErrorAction SilentlyContinue).Path -like "*\Microsoft\Edge*")
                    }

                    New-Item -Path "$env:SystemRoot\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe" -ItemType Directory -ErrorAction SilentlyContinue | Out-Null
                    New-Item -Path "$env:SystemRoot\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe" -ItemType File -Name "MicrosoftEdge.exe" -ErrorAction SilentlyContinue | Out-Null

                    $regview = [Microsoft.Win32.RegistryView]::Registry32
                    $microsoft = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $regview).OpenSubKey("SOFTWARE\Microsoft", $true)
                    $uninstallregkey = $microsoft.OpenSubKey("Windows\CurrentVersion\Uninstall\Microsoft Edge")

                    try {
                        $uninstallstring = $uninstallregkey.GetValue("UninstallString") + " --force-uninstall"
                    } catch {
                        $uninstallstring = ""
                    }

                    if ($uninstallstring) {
                        Start-Process cmd.exe "/c $uninstallstring" -WindowStyle Hidden -Wait
                    }

                    Remove-Item -Recurse -Force "$env:SystemRoot\SystemApps\Microsoft.MicrosoftEdge_8wekyb3d8bbwe" -ErrorAction SilentlyContinue | Out-Null

                    cmd /c "reg delete `"HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft EdgeWebView`" /f >nul 2>&1"

                    Remove-Item -Recurse -Force "$env:SystemDrive\Windows\System32\config\systemprofile\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\Microsoft Edge.lnk" -ErrorAction SilentlyContinue | Out-Null
                    Remove-Item -Recurse -Force "$env:SystemDrive\Program Files (x86)\Microsoft" -ErrorAction SilentlyContinue

                    $services = Get-Service | Where-Object { $_.Name -match 'Edge' }
                    foreach ($service in $services) {
                        cmd /c "sc stop `"$($service.Name)`" >nul 2>&1"
                        cmd /c "sc delete `"$($service.Name)`" >nul 2>&1"
                    }

                    $EdgeLegacyPackage = (Get-ChildItem "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -like "*Microsoft-Windows-Internet-Browser-Package*~~*" }).PSChildName
                    if ($EdgeLegacyPackage) {
                        $regPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages\$EdgeLegacyPackage"
                        cmd /c "reg add `"$($regPath.Replace('HKLM:\', 'HKLM\'))`" /v Visibility /t REG_DWORD /d 1 /f >nul 2>&1"
                        cmd /c "reg delete `"$($regPath.Replace('HKLM:\', 'HKLM\'))\Owners`" /va /f >nul 2>&1"
                        dism /online /Remove-Package /PackageName:$EdgeLegacyPackage /quiet /norestart 2>$null | Out-Null
                    }

                    if ($Region) {
                        & .\reg1.exe add 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Control Panel\DeviceRegion' /v DeviceRegion /t REG_DWORD /d $Region /f >$null
                    }
                    Remove-Item .\reg1.exe -ErrorAction SilentlyContinue

                    Write-Log "Edge ve WebView kaldirildi."
                    Write-Host "`nEdge ve WebView kaldirma islemi tamamlandi." -ForegroundColor Green
                } catch {
                    Write-Log "Edge kaldirma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }

            2 {
                Clear-Host
                Write-Host "Edge ve WebView varsayilan kuruluma geri yukleniyor..."
                try {
                    $stop = "backgroundTaskHost", "Copilot", "CrossDeviceResume", "GameBar", "MicrosoftEdgeUpdate", "msedge", "msedgewebview2", "OneDrive", "OneDrive.Sync.Service", "OneDriveStandaloneUpdater", "Resume", "RuntimeBroker", "Search", "SearchHost", "Setup", "StoreDesktopExtension", "WidgetService", "Widgets"
                    $stop | ForEach-Object { Stop-Process -Name $_ -Force -ErrorAction SilentlyContinue }
                    Get-Process | Where-Object { $_.ProcessName -like "*edge*" } | Stop-Process -Force -ErrorAction SilentlyContinue

                    Write-Host "Microsoft Edge resmi yukleyicisi indiriliyor..."
                    $EdgeInstaller = "$env:SystemRoot\Temp\MicrosoftEdgeEnterpriseX64.msi"
                    Invoke-WebRequest -Uri "https://go.microsoft.com/fwlink/?linkid=2093437" -OutFile $EdgeInstaller -UseBasicParsing

                    if (Test-Path $EdgeInstaller) {
                        Write-Host "Microsoft Edge yukleyicisi baslatiliyor..."
                        Start-Process -Wait msiexec.exe -ArgumentList "/i `"$EdgeInstaller`" /qn /norestart"
                    }

                    Write-Host "Microsoft Edge WebView2 kurulumu baslatiliyor..."
                    $WebViewInstaller = "$env:SystemRoot\Temp\MicrosoftEdgeWebView2Setup.exe"
                    Invoke-WebRequest -Uri "https://go.microsoft.com/fwlink/p/?LinkId=2124703" -OutFile $WebViewInstaller -UseBasicParsing

                    if (Test-Path $WebViewInstaller) {
                        Write-Host "WebView2 kuruluyor..."
                        Start-Process -FilePath $WebViewInstaller -ArgumentList "/silent /install" -Wait
                    }

                    Write-Host "Edge ayarlari uygulaniyor..."
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Edge\ExtensionInstallForcelist`" /v `"1`" /t REG_SZ /d `"odfafepnkmbhccpbejgmiehpchacaeak;https://edge.microsoft.com/extensionwebstorebase/v1/crx`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Edge`" /v `"HardwareAccelerationModeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Edge`" /v `"BackgroundModeEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Edge`" /v `"StartupBoostEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    Remove-Item $EdgeInstaller -Force -ErrorAction SilentlyContinue
                    Remove-Item $WebViewInstaller -Force -ErrorAction SilentlyContinue

                    Write-Log "Edge ve WebView2 geri yuklendi."
                    Write-Host "`nEdge ve WebView2 kurulumu tamamlandi." -ForegroundColor Green
                } catch {
                    Write-Log "Edge geri yukleme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                exit
            }
        }
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 veya 2 secin." -ForegroundColor Red
    }
}
