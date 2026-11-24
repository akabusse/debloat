# ============================================================
# BLOATWARE KALDIR - WINDOWS 26H2 UYUMLU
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

Write-Log "Bloatware kaldirma betigi baslatildi."

# INTERNET BAGLANTISINI KONTROL ET
try {
    Invoke-WebRequest -Uri "https://www.microsoft.com" -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop | Out-Null
} catch {
    Write-Log "Internet baglantisi yok." "HATA"
    Write-Host "Internet baglantisi gerekli.`n" -ForegroundColor Red
    Pause
    exit
}

$ProgressPreference = 'SilentlyContinue'

cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\PasswordLess\Device`" /v `"DevicePasswordLessBuildVersion`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

function show-menu {
    Clear-Host
    Write-Host " 1. Cikis"
    Write-Host " 2. Kaldir: Tum Microsoft ve Uygulamalar (Onerilen)"
    Write-Host " 3. Yukle: Microsoft Store"
    Write-Host " 4. Yukle: Tum UWP Uygulamalari"
    Write-Host " 5. Yukle: UWP Ozellikleri"
    Write-Host " 6. Yukle: Eski Ozellikler"
    Write-Host " 7. Yukle: OneDrive"
    Write-Host " 8. Yukle: Windows App"
    Write-Host " 9. Yukle: Ekran Alintisi Araci`n"
}

show-menu

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-9]$') {
        switch ($choice) {
            1 { Clear-Host; exit }

            2 {
                Clear-Host
                Write-Host "UWP uygulamalari kaldiriliyor. Lutfen bekleyin...`n"
                try {
                    Get-AppXPackage -AllUsers | Where-Object {
                        $_.Name -notlike '*CBS*' -and
                        $_.Name -notlike '*Microsoft.AV1VideoExtension*' -and
                        $_.Name -notlike '*Microsoft.AVCEncoderVideoExtension*' -and
                        $_.Name -notlike '*Microsoft.HEIFImageExtension*' -and
                        $_.Name -notlike '*Microsoft.HEVCVideoExtension*' -and
                        $_.Name -notlike '*Microsoft.MPEG2VideoExtension*' -and
                        $_.Name -notlike '*Microsoft.Paint*' -and
                        $_.Name -notlike '*Microsoft.RawImageExtension*' -and
                        $_.Name -notlike '*Microsoft.SecHealthUI*' -and
                        $_.Name -notlike '*Microsoft.VP9VideoExtensions*' -and
                        $_.Name -notlike '*Microsoft.WebMediaExtensions*' -and
                        $_.Name -notlike '*Microsoft.WebpImageExtension*' -and
                        $_.Name -notlike '*Microsoft.Windows.Photos*' -and
                        $_.Name -notlike '*Microsoft.Windows.ShellExperienceHost*' -and
                        $_.Name -notlike '*Microsoft.Windows.StartMenuExperienceHost*' -and
                        $_.Name -notlike '*Microsoft.WindowsNotepad*' -and
                        $_.Name -notlike '*NVIDIACorp.NVIDIAControlPanel*' -and
                        $_.Name -notlike '*windows.immersivecontrolpanel*'
                    } | Remove-AppxPackage -ErrorAction SilentlyContinue
                    Write-Log "UWP uygulamalari kaldirildi."
                } catch { Write-Log "UWP kaldirma hatasi: $_" "HATA" }

                Clear-Host
                Write-Host "UWP ozellikleri kaldiriliyor. Lutfen bekleyin...`n"
                try {
                    Get-WindowsCapability -Online | Where-Object {
                        $_.Name -notlike '*Microsoft.Windows.Ethernet*' -and
                        $_.Name -notlike '*Microsoft.Windows.MSPaint*' -and
                        $_.Name -notlike '*Microsoft.Windows.Notepad*' -and
                        $_.Name -notlike '*Microsoft.Windows.Notepad.System*' -and
                        $_.Name -notlike '*Microsoft.Windows.Wifi*' -and
                        $_.Name -notlike '*NetFX3*' -and
                        $_.Name -notlike '*VBSCRIPT*' -and
                        $_.Name -notlike '*WMIC*' -and
                        $_.Name -notlike '*Windows.Client.ShellComponents*'
                    } | ForEach-Object {
                        try { Remove-WindowsCapability -Online -Name $_.Name | Out-Null } catch {}
                    }
                    Write-Log "UWP ozellikleri kaldirildi."
                } catch { Write-Log "UWP ozellik kaldirma hatasi: $_" "HATA" }

                Clear-Host
                Write-Host "Eski ozellikler kaldiriliyor. Lutfen bekleyin...`n"
                try {
                    Get-WindowsOptionalFeature -Online | Where-Object {
                        $_.FeatureName -notlike '*DirectPlay*' -and
                        $_.FeatureName -notlike '*LegacyComponents*' -and
                        $_.FeatureName -notlike '*NetFx3*' -and
                        $_.FeatureName -notlike '*NetFx4*' -and
                        $_.FeatureName -notlike '*NetFx4-AdvSrvs*' -and
                        $_.FeatureName -notlike '*NetFx4ServerFeatures*' -and
                        $_.FeatureName -notlike '*SearchEngine-Client-Package*' -and
                        $_.FeatureName -notlike '*Server-Shell*' -and
                        $_.FeatureName -notlike '*Windows-Defender*' -and
                        $_.FeatureName -notlike '*Server-Drivers-General*' -and
                        $_.FeatureName -notlike '*ServerCore-Drivers-General*' -and
                        $_.FeatureName -notlike '*ServerCore-Drivers-General-WOW64*' -and
                        $_.FeatureName -notlike '*Server-Gui-Mgmt*' -and
                        $_.FeatureName -notlike '*WirelessNetworking*'
                    } | ForEach-Object {
                        try { Disable-WindowsOptionalFeature -Online -FeatureName $_.FeatureName -NoRestart -WarningAction SilentlyContinue | Out-Null } catch {}
                    }
                    Write-Log "Eski ozellikler kaldirildi."
                } catch { Write-Log "Eski ozellik kaldirma hatasi: $_" "HATA" }

                Clear-Host
                Write-Host "Eski uygulamalar kaldiriliyor. Lutfen bekleyin...`n"
                try {
                    cmd /c "sc stop `"brlapi`" >nul 2>&1"
                    cmd /c "sc delete `"brlapi`" >nul 2>&1"
                    cmd /c "takeown /f `"$env:SystemRoot\brltty`" /r /d y >nul 2>&1"
                    cmd /c "icacls `"$env:SystemRoot\brltty`" /grant *S-1-5-32-544:F /t >nul 2>&1"
                    Remove-Item "$env:SystemRoot\brltty" -Recurse -Force -ErrorAction SilentlyContinue | Out-Null

                    $findmicrosoftgameinput = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
                    $microsoftgameinput = Get-ItemProperty $findmicrosoftgameinput -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Microsoft GameInput*" }
                    if ($microsoftgameinput) {
                        $guid = $microsoftgameinput.PSChildName
                        Start-Process "msiexec.exe" -ArgumentList "/x $guid /qn /norestart" -Wait -NoNewWindow
                    }

                    Stop-Process -Force -Name OneDrive -ErrorAction SilentlyContinue | Out-Null
                    cmd /c "C:\Windows\System32\OneDriveSetup.exe -uninstall >nul 2>&1"

                    Get-ChildItem -Path "C:\Program Files*\Microsoft OneDrive", "$env:LOCALAPPDATA\Microsoft\OneDrive" -Filter "OneDriveSetup.exe" -Recurse -ErrorAction SilentlyContinue |
                        ForEach-Object { Start-Process -Wait $_.FullName -ArgumentList "/uninstall /allusers" -WindowStyle Hidden -ErrorAction SilentlyContinue }

                    cmd /c "C:\Windows\SysWOW64\OneDriveSetup.exe -uninstall >nul 2>&1"

                    Get-ScheduledTask | Where-Object { $_.Taskname -match 'OneDrive' } | Unregister-ScheduledTask -Confirm:$false

                    try { Start-Process "mstsc" -ArgumentList "/Uninstall" -ErrorAction SilentlyContinue } catch {}
                    $processExists = Get-Process -Name mstsc -ErrorAction SilentlyContinue
                    if ($processExists) {
                        $running = $true; $timeout = 0
                        do {
                            $mstscProcess = Get-Process -Name mstsc -ErrorAction SilentlyContinue
                            if ($mstscProcess -and $mstscProcess.MainWindowHandle -ne 0) {
                                Stop-Process -Force -Name mstsc -ErrorAction SilentlyContinue | Out-Null
                                $running = $false
                            }
                            Start-Sleep -Milliseconds 100; $timeout++
                            if ($timeout -gt 100) { Stop-Process -Name mstsc -Force -ErrorAction SilentlyContinue; $running = $false }
                        } while ($running)
                    }
                    Start-Sleep -Seconds 1

                    try { Start-Process "C:\Windows\System32\SnippingTool.exe" -ArgumentList "/Uninstall" -ErrorAction SilentlyContinue } catch {}
                    $processExists = Get-Process -Name SnippingTool -ErrorAction SilentlyContinue
                    if ($processExists) {
                        $running = $true; $timeout = 0
                        do {
                            $snipProcess = Get-Process -Name SnippingTool -ErrorAction SilentlyContinue
                            if ($snipProcess -and $snipProcess.MainWindowHandle -ne 0) {
                                Stop-Process -Force -Name SnippingTool -ErrorAction SilentlyContinue | Out-Null
                                $running = $false
                            }
                            Start-Sleep -Milliseconds 100; $timeout++
                            if ($timeout -gt 100) { Stop-Process -Name SnippingTool -Force -ErrorAction SilentlyContinue; $running = $false }
                        } while ($running)
                    }
                    Start-Sleep -Seconds 1

                    $findupdateforwindows = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
                    $updateforwindows = Get-ItemProperty $findupdateforwindows -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Update for x64-based Windows Systems*" }
                    if ($updateforwindows) { $guid = $updateforwindows.PSChildName; Start-Process "msiexec.exe" -ArgumentList "/x $guid /qn /norestart" -Wait -NoNewWindow }

                    $findupdatehealthtools = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
                    $updatehealthtools = Get-ItemProperty $findupdatehealthtools -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Microsoft Update Health Tools*" }
                    if ($updatehealthtools) { $guid = $updatehealthtools.PSChildName; Start-Process "msiexec.exe" -ArgumentList "/x $guid /qn /norestart" -Wait -NoNewWindow }

                    cmd /c "reg delete `"HKLM\SYSTEM\ControlSet001\Services\uhssvc`" /f >nul 2>&1"
                    Unregister-ScheduledTask -TaskName PLUGScheduler -Confirm:$false -ErrorAction SilentlyContinue | Out-Null

                    Write-Log "Eski uygulamalar kaldirildi."
                } catch { Write-Log "Eski uygulama kaldirma hatasi: $_" "HATA" }

                show-menu
            }

            3 {
                Clear-Host
                Write-Host "Microsoft Store yukleniyor. Lutfen bekleyin..."
                try {
                    Get-AppXPackage -AllUsers | Where-Object { $_.Name -like '*Store*' } | Foreach {
                        Add-AppxPackage -DisableDevelopmentMode -Register -ErrorAction SilentlyContinue "$($_.InstallLocation)\AppXManifest.xml"
                    }
                    Start-Sleep -Seconds 5
                    Clear-Host
                    Write-Host "Microsoft Store ayarlari optimize ediliyor..."
                    try { Start-Process "ms-windows-store:settings" } catch {}
                    Start-Sleep -Seconds 5

                    $stop = "WinStore.App", "backgroundTaskHost", "StoreDesktopExtension"
                    $stop | ForEach-Object { Stop-Process -Name $_ -Force -ErrorAction SilentlyContinue }
                    Start-Sleep -Seconds 2

                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsStore\WindowsUpdate`" /v `"AutoDownload`" /t REG_DWORD /d `"2`" /f >nul 2>&1"

                    $storesettings = @'
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\Settings\LocalState]
"VideoAutoplay"=hex(5f5e10b):00,96,9d,69,8d,cd,93,dc,01
"EnableAppInstallNotifications"=hex(5f5e10b):00,36,d0,88,8e,cd,93,dc,01

[HKEY_LOCAL_MACHINE\Settings\LocalState\PersistentSettings]
"PersonalizationEnabled"=hex(5f5e10b):00,0d,56,a1,8a,cd,93,dc,01
'@
                    Set-Content -Path "$env:SystemRoot\Temp\windowsstore.reg" -Value $storesettings -Force
                    $settingsdat = "$env:LocalAppData\Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\Settings\settings.dat"
                    $regfilewindowsstore = "$env:SystemRoot\Temp\windowsstore.reg"
                    reg load "HKLM\Settings" $settingsdat >$null 2>&1
                    if ($LASTEXITCODE -eq 0) {
                        reg import $regfilewindowsstore >$null 2>&1
                        [gc]::Collect()
                        Start-Sleep -Seconds 2
                        reg unload "HKLM\Settings" >$null 2>&1
                    }
                    Start-Sleep -Seconds 2
                    Start-Process "ms-windows-store:settings"
                    Write-Log "Microsoft Store yuklendi ve ayarlandi."
                } catch { Write-Log "Store yukleme hatasi: $_" "HATA" }
                show-menu
            }

            4 {
                Clear-Host
                Write-Host "Tum UWP uygulamalari yukleniyor. Lutfen bekleyin..."
                try {
                    Get-AppxPackage -AllUsers | Foreach {
                        Add-AppxPackage -DisableDevelopmentMode -Register -ErrorAction SilentlyContinue "$($_.InstallLocation)\AppXManifest.xml"
                    } 2>$null
                    Write-Log "Tum UWP uygulamalari yuklendi."
                } catch { Write-Log "UWP yukleme hatasi: $_" "HATA" }
                show-menu
            }

            5 {
                Clear-Host
                Write-Host "UWP ozellikleri yukleniyor...`n"
                Write-Host "Birden fazla ozelligin ayni anda yuklenmesi basarisiz olabilir."
                Write-Host "Basarisiz olursa her ozellik yuklemesi arasinda bilgisayari yeniden baslatin.`n"
                try { Start-Process "ms-settings:optionalfeatures" } catch { Write-Log "Opsiyonel ozellikler acma hatasi: $_" "HATA" }
                Write-Host ""
                Write-Host "---------------------------------------------"
                Write-Host "      Varsayilan Windows Kurulum Listesi W11"
                Write-Host "---------------------------------------------"
                Write-Host ""
                Write-Host "- Genisletilmis Tema Icerigi"
                Write-Host "- Yuz Tanima (Windows Hello)"
                Write-Host "- Internet Explorer modu"
                Write-Host "- Matematik Tanıyıcı"
                Write-Host "- Not Defteri (sistem)"
                Write-Host "- OpenSSH Istemcisi"
                Write-Host "- Yazdırma Yonetimi"
                Write-Host "- Adim Kaydedici"
                Write-Host "- WMIC"
                Write-Host "- Eski Windows Media Player (Uygulama)"
                Write-Host "- Windows PowerShell ISE"
                Write-Host "- WordPad"
                Write-Host ""
                Pause
                show-menu
            }

            6 {
                Clear-Host
                Write-Host "Eski ozellikler yukleniyor..."
                try { Start-Process "C:\Windows\System32\OptionalFeatures.exe" } catch { Write-Log "Eski ozellikler acma hatasi: $_" "HATA" }
                Write-Host ""
                Write-Host "---------------------------------------------"
                Write-Host "      Varsayilan Windows Kurulum Listesi W11"
                Write-Host "---------------------------------------------"
                Write-Host ""
                Write-Host "- .Net Framework 4.8 Gelismis Hizmetleri +"
                Write-Host "- WCF Hizmetleri +"
                Write-Host "- TCP Baglanti Noktasi Paylasimi"
                Write-Host "- Medya Ozellikleri +"
                Write-Host "- Eski Windows Media Player (Uygulama)"
                Write-Host "- Microsoft PDF'ye Yazdırma"
                Write-Host "- Yazdırma ve Belge Hizmetleri +"
                Write-Host "- Internet Yazdırma Istemcisi"
                Write-Host "- Uzak Farklilik Sikistirma API Destegi"
                Write-Host "- SMB Direct"
                Write-Host "- Windows PowerShell 2.0 +"
                Write-Host "- Windows PowerShell 2.0 Motoru"
                Write-Host "- Is Klasorleri Istemcisi"
                Write-Host ""
                Pause
                show-menu
            }

            7 {
                Clear-Host
                Write-Host "OneDrive yukleniyor. Lutfen bekleyin..."
                try {
                    cmd /c "C:\Windows\SysWOW64\OneDriveSetup.exe >nul 2>&1"
                    cmd /c "C:\Windows\System32\OneDriveSetup.exe >nul 2>&1"
                    Write-Log "OneDrive yuklendi."
                } catch { Write-Log "OneDrive yukleme hatasi: $_" "HATA" }
                show-menu
            }

            8 {
                Clear-Host
                Write-Host "Windows App Microsoft Store'da aciliyor..." -ForegroundColor Cyan
                Write-Host "Buradan Windows App'i yukleyebilirsiniz.`n"
                try { Start-Process "ms-windows-store://search/?query=Windows%20App" } catch { Write-Log "Windows Store acma hatasi: $_" "HATA" }
                Pause
                show-menu
            }

            9 {
                Clear-Host
                Write-Host "Ekran Alintisi Araci Microsoft Store'da aciliyor..." -ForegroundColor Cyan
                Write-Host "Buradan Ekran Alintisi Araci'ni yukleyebilirsiniz.`n"
                try { Start-Process "ms-windows-store://search/?query=Snipping%20Tool" } catch { Write-Log "Store acma hatasi: $_" "HATA" }
                Pause
                show-menu
            }
        }
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 ile 9 arasinda bir secenek secin." -ForegroundColor Red
    }
}
