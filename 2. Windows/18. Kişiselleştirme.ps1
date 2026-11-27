# ============================================================
# KISISELLESTIRME VE CIHAZLAR - WINDOWS 26H2 UYUMLU
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

function Write-Log {
    param([string]$Mesaj, [string]$Seviye = "BILGI")
    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"
    try {
        Add-Content -Path $LogFile -Value $Satir -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch {}
}

# YONETICI YETKISI KONTROLU

$IsAdmin = ([Security.Principal.WindowsPrincipal]::new(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    try {
        Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList (
            "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        )
    }
    catch {
        Write-Host "Yonetici izni alinamadi: $_" -ForegroundColor Red
        Pause
    }
    exit
}

$Host.UI.RawUI.WindowTitle = $MyInvocation.MyCommand.Definition + " (Yonetici)"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.PrivateData.ProgressBackgroundColor = "Black"
$Host.PrivateData.ProgressForegroundColor = "White"

Clear-Host

Write-Log "Kisisellestirme betigi baslatildi."

Write-Host "1. Kisisellestirme ve Cihazlar: Ozellestirilmis ve Performans (Onerilen)"
Write-Host "2. Kisisellestirme ve Cihazlar: Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {

                    cmd /c "reg add `"HKCU\Control Panel\Desktop`" /v `"Wallpaper`" /t REG_SZ /d `"`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Wallpapers`" /v `"BackgroundType`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize`" /v `"AppsUseLightTheme`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize`" /v `"ColorPrevalence`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize`" /v `"EnableTransparency`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize`" /v `"SystemUsesLightTheme`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize`" /v `"AppsUseLightTheme`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent`" /v `"StartColorMenu`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent`" /v `"AccentColorMenu`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\DWM`" /v `"EnableWindowColorization`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    # SIYAH RENK AYARLARI

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\DWM`" /v `"AccentColor`" /t REG_DWORD /d `"4278190080`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\DWM`" /v `"ColorizationColor`" /t REG_DWORD /d `"4278190080`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\DWM`" /v `"ColorizationAfterglow`" /t REG_DWORD /d `"4278190080`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Control Panel\Colors`" /v `"Background`" /t REG_SZ /d `"0 0 0`" /f >nul 2>&1"

                    # MASAUSTU SIMGELERI

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\ClassicStartMenu`" /v `"{645FF040-5081-101B-9F08-00AA002F954E}`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel`" /v `"{645FF040-5081-101B-9F08-00AA002F954E}`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    # BASLAT MENUSU

                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer`" /v `"ShowOrHideMostUsedApps`" /t REG_DWORD /d `"2`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Start`" /v `"HideRecommendedSection`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Education`" /v `"IsEducationEnvironment`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer`" /v `"HideRecommendedSection`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"Start_Layout`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer`" /v `"HideRecentlyAddedApps`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer`" /v `"HideRecentlyAddedApps`" /t REG_DWORD /d `"1`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"Start_AccountNotifications`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"Start_RecoPersonalizedSites`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"Start_TrackDocs`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    # GOREV CUBUGU

                    cmd /c "reg add `"HKCU\Software\Microsoft\TabletTip\1.7`" /v `"TipbandDesiredVisibility`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"IconSizePreference`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"TaskbarAl`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"TaskbarSd`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"TaskbarMn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"ShowTaskViewButton`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Search`" /v `"SearchboxTaskbarMode`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Dsh`" /v `"AllowNewsAndInterests`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"ShowCopilotButton`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"IsEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer`" /v `"HideSCAMeetNow`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds`" /v `"EnableFeeds`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer`" /v `"EnableAutoTray`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    # AYDINLATMA VE KLAVYE

                    cmd /c "reg add `"HKCU\Software\Microsoft\Lighting`" /v `"AmbientLightingEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Lighting`" /v `"ControlledByForegroundApp`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Lighting`" /v `"UseSystemAccentColor`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\TabletTip\1.7`" /v `"IsKeyBackgroundEnabled`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"Start_IrisRecommendations`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Start`" /v `"ShowRecentList`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced`" /v `"TaskbarSn`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    # INTENT AYARLARI

                    $intents = @("developer", "gaming", "family", "creative", "schoolwork", "entertainment", "business")

                    foreach ($intent in $intents) {
                        cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\CloudExperienceHost\Intent\$intent`" /v `"Intent`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                        cmd /c "reg add `"HKCU\Software\Microsoft\Windows\CurrentVersion\CloudExperienceHost\Intent\$intent`" /v `"Priority`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    }

                    # USB, YAZICI VE DOKUNMATIK

                    cmd /c "reg add `"HKCU\Software\Microsoft\Shell\USB`" /v `"NotifyOnUsbErrors`" /t REG_DWORD /d `"0`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\Windows NT\CurrentVersion\Windows`" /v `"LegacyDefaultPrinterMode`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Software\Microsoft\TabletTip\EmbeddedInkControl`" /v `"EnableInkingWithTouch`" /t REG_DWORD /d `"0`" /f >nul 2>&1"

                    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue

                    Write-Log "Kisisellestirme ve cihaz ayarlari uygulandi."
                    Write-Host "Kisisellestirme ve cihaz ayarlari basariyla uygulandi." -ForegroundColor Green
                }
                catch {
                    Write-Log "Kisisellestirme ayarlama hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }

                Pause
                exit
            }
 2 {
                Clear-Host

                try {

                    $regKeys = @(
                        "HKCU\Control Panel\Desktop\Wallpaper",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Wallpapers\BackgroundType",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize\ColorPrevalence",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize\EnableTransparency",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize\SystemUsesLightTheme",
                        "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent\StartColorMenu",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent\AccentColorMenu",
                        "HKCU\Software\Microsoft\Windows\DWM\EnableWindowColorization",
                        "HKCU\Software\Microsoft\Windows\DWM\AccentColor",
                        "HKCU\Software\Microsoft\Windows\DWM\ColorizationColor",
                        "HKCU\Software\Microsoft\Windows\DWM\ColorizationAfterglow",
                        "HKCU\Control Panel\Colors\Background",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\ClassicStartMenu\{645FF040-5081-101B-9F08-00AA002F954E}",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel\{645FF040-5081-101B-9F08-00AA002F954E}",
                        "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer\ShowOrHideMostUsedApps",
                        "HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Start\HideRecommendedSection",
                        "HKLM\SOFTWARE\Microsoft\PolicyManager\current\device\Education\IsEducationEnvironment",
                        "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer\HideRecommendedSection",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_Layout",
                        "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer\HideRecentlyAddedApps",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer\HideRecentlyAddedApps",
                        "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_AccountNotifications",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_RecoPersonalizedSites",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_TrackDocs",
                        "HKCU\Software\Microsoft\TabletTip\1.7\TipbandDesiredVisibility",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\IconSizePreference",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarAl",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarSd",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarMn",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowTaskViewButton",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Search\SearchboxTaskbarMode",
                        "HKLM\SOFTWARE\Policies\Microsoft\Dsh\AllowNewsAndInterests",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\ShowCopilotButton",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\IsEnabled",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\HideSCAMeetNow",
                        "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds\EnableFeeds",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\EnableAutoTray",
                        "HKCU\Software\Microsoft\Lighting\AmbientLightingEnabled",
                        "HKCU\Software\Microsoft\Lighting\ControlledByForegroundApp",
                        "HKCU\Software\Microsoft\Lighting\UseSystemAccentColor",
                        "HKCU\Software\Microsoft\TabletTip\1.7\IsKeyBackgroundEnabled",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\Start_IrisRecommendations",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Start\ShowRecentList",
                        "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarSn",
                        "HKCU\Software\Microsoft\Shell\USB\NotifyOnUsbErrors",
                        "HKCU\Software\Microsoft\Windows NT\CurrentVersion\Windows\LegacyDefaultPrinterMode",
                        "HKCU\Software\Microsoft\TabletTip\EmbeddedInkControl\EnableInkingWithTouch"
                    )

                    # DUZELTILMIS KAYIT DEFTERI SILME DONGUSU

                    foreach ($key in $regKeys) {

                        $parts = $key -split '\\'

                        $valueName = $parts[-1]

                        $regPath = $parts[0..($parts.Length - 2)] -join '\'

                        cmd /c "reg delete `"$regPath`" /v `"$valueName`" /f >nul 2>&1"
                    }

                    # INTENT AYARLARINI SIL

                    $intents = @("developer", "gaming", "family", "creative", "schoolwork", "entertainment", "business")

                    foreach ($intent in $intents) {
                        cmd /c "reg delete `"HKCU\Software\Microsoft\Windows\CurrentVersion\CloudExperienceHost\Intent\$intent`" /f >nul 2>&1"
                    }

                    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue

                    Write-Log "Kisisellestirme ve cihaz ayarlari varsayilana donduruldu."
                    Write-Host "Kisisellestirme ve cihaz ayarlari varsayilan ayarlara donduruldu." -ForegroundColor Green
                }
                catch {
                    Write-Log "Kisisellestirme varsayilana dondurme hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }

                Pause
                exit
            }
        }
    }
    else {
        Write-Host "Gecersiz secim. Lutfen 1 veya 2 secin." -ForegroundColor Red
    }
}
