
# ============================================================
# DOSYA GEZGINI AYARLARI - WINDOWS 11 / 26H2
# HATA KONTROLLU SURUM
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

# ============================================================
# LOG SISTEMI
# ============================================================

function Write-Log {
    param(
        [string]$Mesaj,
        [string]$Seviye = "BILGI"
    )

    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"

    try {
        Add-Content -Path $LogFile -Value $Satir -Encoding UTF8
    }
    catch {
        Write-Warning "Log yazilamadi: $($_.Exception.Message)"
    }
}

# ============================================================
# REGISTRY ISLEM FONKSIYONU
# ============================================================

function Set-RegistryValue {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [object]$Value,

        [string]$Type = "DWord"
    )

    try {
        if (!(Test-Path -LiteralPath $Path)) {
            New-Item -Path $Path -Force -ErrorAction Stop |
                Out-Null
        }

        New-ItemProperty `
            -LiteralPath $Path `
            -Name $Name `
            -Value $Value `
            -PropertyType $Type `
            -Force `
            -ErrorAction Stop |
            Out-Null

        Write-Log "BASARILI: $Path\$Name = $Value"
        return $true
    }
    catch {
        Write-Log "REGISTRY HATASI: $Path\$Name" "HATA"
        Write-Log "HATA DETAYI: $($_.Exception.Message)" "HATA"
        return $false
    }
}

# ============================================================
# EXPLORER YENILEME
# ============================================================

function Restart-Explorer {

    Write-Log "Explorer yenileme islemi baslatildi."

    try {
        Get-Process explorer -ErrorAction SilentlyContinue |
            Stop-Process -Force -ErrorAction Stop

        Start-Sleep -Seconds 2

        Start-Process explorer.exe -ErrorAction Stop

        Write-Log "Explorer yeniden baslatildi."
    }
    catch {
        Write-Log "Explorer yeniden baslatma hatasi: $($_.Exception.Message)" "HATA"

        try {
            Start-Process explorer.exe -ErrorAction Stop
        }
        catch {
            Write-Log "Explorer baslatilamadi: $($_.Exception.Message)" "HATA"
        }
    }
}

# ============================================================
# AYARLARI UYGULA
# ============================================================

function Apply-ExplorerTweaks {

    Write-Log "Dosya gezgini ayarlari uygulanmaya baslandi."

    $Advanced = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    $Explorer = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"
    $Search = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings"
    $Cabinet = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState"
    $Network = "HKCU:\Software\Classes\CLSID\{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}"

    $Errors = 0

    # Dosya Gezgini ayarlari
    $Settings = @(
        @{Path=$Advanced; Name="LaunchTo"; Value=1}
        @{Path=$Advanced; Name="HideFileExt"; Value=0}
        @{Path=$Advanced; Name="FolderContentsInfoTip"; Value=0}
        @{Path=$Advanced; Name="ShowInfoTip"; Value=0}
        @{Path=$Advanced; Name="ShowPreviewHandlers"; Value=0}
        @{Path=$Advanced; Name="ShowStatusBar"; Value=0}
        @{Path=$Advanced; Name="ShowSyncProviderNotifications"; Value=0}
        @{Path=$Advanced; Name="SharingWizardOn"; Value=0}

        @{Path=$Explorer; Name="ShowFrequent"; Value=0}
        @{Path=$Explorer; Name="ShowCloudFilesInQuickAccess"; Value=0}

        @{Path=$Search; Name="IsDeviceSearchHistoryEnabled"; Value=0}

        @{Path=$Cabinet; Name="FullPath"; Value=1}

        @{Path=$Network; Name="System.IsPinnedToNameSpaceTree"; Value=0}
    )

    foreach ($Setting in $Settings) {

        $Result = Set-RegistryValue `
            -Path $Setting.Path `
            -Name $Setting.Name `
            -Value $Setting.Value

        if (!$Result) {
            $Errors++
        }
    }

    Restart-Explorer

    Write-Log "Dosya gezgini ayarlari tamamlandi. Hata sayisi: $Errors"

    if ($Errors -eq 0) {
        Write-Host "`nTum ayarlar basariyla uygulandi." -ForegroundColor Green
    }
    else {
        Write-Host "`nIslem tamamlandi ancak $Errors hata olustu." -ForegroundColor Yellow
        Write-Host "Detaylar log.txt dosyasinda." -ForegroundColor Yellow
    }
}

# ============================================================
# VARSAYILAN AYARLARA DON
# ============================================================

function Restore-ExplorerDefaults {

    Write-Log "Varsayilan ayarlara donme islemi baslatildi."

    $Advanced = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    $Explorer = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer"
    $Search = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings"
    $Cabinet = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState"
    $Network = "HKCU:\Software\Classes\CLSID\{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}"

    $Errors = 0

    $Settings = @(
        @{Path=$Advanced; Name="LaunchTo"; Value=2}
        @{Path=$Advanced; Name="HideFileExt"; Value=1}
        @{Path=$Advanced; Name="FolderContentsInfoTip"; Value=1}
        @{Path=$Advanced; Name="ShowInfoTip"; Value=1}
        @{Path=$Advanced; Name="ShowPreviewHandlers"; Value=1}
        @{Path=$Advanced; Name="ShowStatusBar"; Value=1}
        @{Path=$Advanced; Name="ShowSyncProviderNotifications"; Value=1}
        @{Path=$Advanced; Name="SharingWizardOn"; Value=1}

        @{Path=$Explorer; Name="ShowFrequent"; Value=1}
        @{Path=$Explorer; Name="ShowCloudFilesInQuickAccess"; Value=1}

        @{Path=$Search; Name="IsDeviceSearchHistoryEnabled"; Value=1}

        @{Path=$Cabinet; Name="FullPath"; Value=0}

        @{Path=$Network; Name="System.IsPinnedToNameSpaceTree"; Value=1}
    )

    foreach ($Setting in $Settings) {

        $Result = Set-RegistryValue `
            -Path $Setting.Path `
            -Name $Setting.Name `
            -Value $Setting.Value

        if (!$Result) {
            $Errors++
        }
    }

    Restart-Explorer

    Write-Log "Varsayilan ayarlara donme tamamlandi. Hata sayisi: $Errors"

    if ($Errors -eq 0) {
        Write-Host "`nVarsayilan ayarlar basariyla uygulandi." -ForegroundColor Green
    }
    else {
        Write-Host "`nIslem tamamlandi ancak $Errors hata olustu." -ForegroundColor Yellow
        Write-Host "Detaylar log.txt dosyasinda." -ForegroundColor Yellow
    }
}

# ============================================================
# ANA PROGRAM
# ============================================================

try {

    $Host.UI.RawUI.WindowTitle = "Dosya Gezgini Tweak Yoneticisi"

    Clear-Host

    Write-Log "Dosya gezgini betigi baslatildi."

    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "       DOSYA GEZGINI TWEAK YONETICISI       " -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan

    Write-Host ""
    Write-Host "1. Dosya Gezgini Ayarlarini Uygula" -ForegroundColor Green
    Write-Host "2. Varsayilan Ayarlara Don" -ForegroundColor Yellow
    Write-Host "3. Cikis" -ForegroundColor Red
    Write-Host ""

    while ($true) {

        $Choice = Read-Host "Seciminiz"

        switch ($Choice) {

            "1" {
                Clear-Host
                Apply-ExplorerTweaks
                break
            }

            "2" {
                Clear-Host
                Restore-ExplorerDefaults
                break
            }

            "3" {
                Write-Log "Programdan cikildi."
                exit
            }

            default {
                Write-Host "Gecersiz secim. 1, 2 veya 3 girin." -ForegroundColor Red
            }
        }
    }

}
catch {

    Write-Log "ANA PROGRAM HATASI: $($_.Exception.Message)" "HATA"
    Write-Log "SATIR: $($_.InvocationInfo.ScriptLineNumber)" "HATA"
    Write-Host "`nBeklenmeyen hata: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Read-Host "Cikmak icin Enter tusuna basin"
