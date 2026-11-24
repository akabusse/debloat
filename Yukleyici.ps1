# ============================================================
# TURKCE UYGULAMA YUKLEYICISI - WINDOWS 26H2 UYUMLU
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

function Write-Log {
    param([string]$Mesaj, [string]$Seviye = "BILGI")
    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"
    try { Add-Content -Path $LogFile -Value $Satir -Encoding UTF8 -ErrorAction SilentlyContinue } catch {}
}

# ============================================================
# YONETICI OLARAK CALISTIR
# ============================================================

if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]"Administrator")) {
    Start-Process PowerShell.exe -ArgumentList (
        "-NoProfile -ExecutionPolicy Bypass -File `"{0}`"" -f $PSCommandPath
    ) -Verb RunAs
    Exit
}

# ============================================================
# PENCERE AYARLARI
# ============================================================

$Host.UI.RawUI.WindowTitle = "Turkce Uygulama Yukleyicisi - Yonetici"
$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "White"

Clear-Host

Write-Log "Yukleyici baslatildi."

# SESSIZ MOD
$ProgressPreference = 'SilentlyContinue'

# ============================================================
# INDIRME BAGLANTILARI (URL) - GUNCEL
# ============================================================

$LibreWolfUrl   = "https://librewolf.net/installation/windows/"
$SteamUrl      = "https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe"
$OBSUrl        = "https://cdn-fastly.obsproject.com/downloads/OBS-Studio-32.2.1-Windows-x64-Installer.exe"
$FACEITUrl      = "https://anticheat-client.faceit-cdn.net/FACEITInstaller_64.exe"
$WinRARUrl      = "https://www.win-rar.com/fileadmin/winrar-versions/winrar/winrar-x64-723tr.exe"
$DiscordUrl     = "https://discord.com/api/download?platform=win"
$EpicGamesUrl   = "https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncherInstaller.msi"
$SpotifyUrl     = "https://download.scdn.co/SpotifySetup.exe"
$NotepadPlusUrl = "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9.1/npp.8.9.9.1.Installer.x64.exe"
$VSCodeUrl      = "https://code.visualstudio.com/sha/download?build=stable&os=win32-x64-user"
$GitUrl         = "https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.1/Git-2.56.1-64-bit.exe"
$BraveUrl       = "https://laptop-updates.brave.com/latest/winx64"
$EverythingUrl  = "https://www.voidtools.com/Everything-1.4.1.1032.x64-Setup.exe"
$PowerToysUrl   = "https://github.com/microsoft/PowerToys/releases/download/v0.102.3101/PowerToysSetup-0.102.3101.0-x64.exe"
$DavinciUrl     = "https://www.blackmagicdesign.com/products/davinciresolve"

# ============================================================
# GECICI KLASOR
# ============================================================

$TempFolder = "$env:TEMP\TurkceUygulamaYukleyicisi"

New-Item -ItemType Directory -Path $TempFolder -Force -ErrorAction SilentlyContinue | Out-Null

# ============================================================
# INTERNET KONTROLU
# ============================================================

function InternetKontrol {
    try {
        Invoke-WebRequest -Uri "https://www.microsoft.com" -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# ============================================================
# BASLIK
# ============================================================

function Baslik {
    Clear-Host
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "            TURKCE UYGULAMA YUKLEYICISI            " -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1] LibreWolf    - Internet Tarayici" -ForegroundColor Gray
    Write-Host "  [2] Steam        - Oyun platformu" -ForegroundColor Gray
    Write-Host "  [3] OBS Studio   - Yayin ve ekran kayit programi" -ForegroundColor Gray
    Write-Host "  [4] FACEIT AC    - Anti hile sistemi" -ForegroundColor Gray
    Write-Host "  [5] WinRAR       - Arsiv yoneticisi" -ForegroundColor Gray
    Write-Host "  [6] Discord      - Sesli ve yazili iletisim" -ForegroundColor Gray
    Write-Host "  [7] Epic Games   - Oyun platformu" -ForegroundColor Gray
    Write-Host "  [8] Spotify      - Muzik ve podcast platformu" -ForegroundColor Gray
    Write-Host "  [9] Notepad++    - Gelismis metin duzenleyici" -ForegroundColor Gray
    Write-Host "  [10] VS Code     - Kod duzenleyicisi ve IDE" -ForegroundColor Gray
    Write-Host "  [11] Git         - Surum kontrol sistemi" -ForegroundColor Gray
    Write-Host "  [12] Brave       - Gizlilik odakli internet tarayici" -ForegroundColor Gray
    Write-Host "  [13] Everything  - Hizli dosya arama araci" -ForegroundColor Gray
    Write-Host "  [14] PowerToys   - Windows arac seti" -ForegroundColor Gray
    Write-Host "  [15] DaVinci     - Video duzenleme (Resmi siteye yonlendirir)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
}

# ============================================================
# ORTAK INDIR VE KUR FONKSIYONU
# ============================================================

function ProgramiIndirVeKur {
    param(
        [string]$ProgramAdi,
        [string]$Url,
        [string]$DosyaAdi
    )

    $HedefDosya = "$TempFolder\$DosyaAdi"

    Write-Host ""
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host "$ProgramAdi" -ForegroundColor Cyan
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "$ProgramAdi indiriliyor, lutfen bekleyin..." -ForegroundColor Yellow
    Write-Host ""

    try {
        Invoke-WebRequest -Uri $Url -OutFile $HedefDosya -UseBasicParsing -ErrorAction Stop
        Write-Host "$ProgramAdi basariyla indirildi!" -ForegroundColor Green
        Write-Log "$ProgramAdi indirildi."
        Write-Host "Kurulum sihirbazi baslatiliyor (Lutfen adimlari onaylayin)..." -ForegroundColor White
        Write-Host ""
        Start-Process -FilePath $HedefDosya -Wait
        Write-Log "$ProgramAdi kurulumu tamamlandi."
    } catch {
        Write-Host "$ProgramAdi indirilirken veya calistirilirken hata olustu: $_" -ForegroundColor Red
        Write-Log "$ProgramAdi hata: $_" "HATA"
    }

    Write-Host ""
    Read-Host "Devam etmek icin ENTER'a basin"
}

# ============================================================
# PROGRAM KURULUM FONKSIYONLARI
# ============================================================

function LibreWolfKur {
    $Yollar = @("$env:ProgramFiles\LibreWolf\librewolf.exe", "$env:LOCALAPPDATA\LibreWolf\librewolf.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "LibreWolf zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    Write-Host "LibreWolf indirme sayfasi tarayicida aciliyor..." -ForegroundColor Yellow
    Write-Log "LibreWolf icin indirme sayfasi acildi."
    Start-Process $LibreWolfUrl
    Read-Host "Devam etmek icin ENTER'a basin"
}

function SteamKur {
    $Yollar = @("${env:ProgramFiles(x86)}\Steam\steam.exe", "$env:ProgramFiles\Steam\steam.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Steam zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Steam" -Url $SteamUrl -DosyaAdi "SteamSetup.exe"
}

function OBSKur {
    $Yollar = @("$env:ProgramFiles\obs-studio\bin\64bit\obs64.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "OBS Studio zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "OBS Studio" -Url $OBSUrl -DosyaAdi "OBSSetup.exe"
}

function FACEITKur {
    $FaceitProcess = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like "*FACEIT*" }
    if ($FaceitProcess -or (Test-Path "$env:LOCALAPPDATA\FACEIT")) {
        Write-Host "FACEIT kurulu." -ForegroundColor Green
        Read-Host "ENTER"
        return
    }
    ProgramiIndirVeKur -ProgramAdi "FACEIT AC" -Url $FACEITUrl -DosyaAdi "FACEITInstaller_64.exe"
}

function WinRARKur {
    $Yollar = @("$env:ProgramFiles\WinRAR\WinRAR.exe", "${env:ProgramFiles(x86)}\WinRAR\WinRAR.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "WinRAR zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "WinRAR" -Url $WinRARUrl -DosyaAdi "WinRARSetup.exe"
}

function DiscordKur {
    $Yollar = @("$env:LOCALAPPDATA\Discord\Update.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Discord zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Discord" -Url $DiscordUrl -DosyaAdi "DiscordSetup.exe"
}

function EpicGamesKur {
    $Yollar = @("$env:ProgramFiles\Epic Games\Launcher\Portal\Binaries\Win32\EpicGamesLauncher.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Epic Games zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Epic Games Launcher" -Url $EpicGamesUrl -DosyaAdi "EpicGamesInstaller.msi"
}

function SpotifyKur {
    $Yollar = @("$env:APPDATA\Spotify\Spotify.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Spotify zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Spotify" -Url $SpotifyUrl -DosyaAdi "SpotifySetup.exe"
}

function NotepadPlusKur {
    $Yollar = @("$env:ProgramFiles\Notepad++\notepad++.exe", "${env:ProgramFiles(x86)}\Notepad++\notepad++.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Notepad++ zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Notepad++" -Url $NotepadPlusUrl -DosyaAdi "NotepadPlusSetup.exe"
}

function VSCodeKur {
    $Yollar = @("$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Visual Studio Code zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Visual Studio Code" -Url $VSCodeUrl -DosyaAdi "VSCodeSetup.exe"
}

function GitKur {
    $Yollar = @("$env:ProgramFiles\Git\cmd\git.exe", "${env:ProgramFiles(x86)}\Git\cmd\git.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Git zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Git" -Url $GitUrl -DosyaAdi "GitSetup.exe"
}

function BraveKur {
    $Yollar = @("$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe", "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Brave zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Brave Browser" -Url $BraveUrl -DosyaAdi "BraveSetup.exe"
}

function EverythingKur {
    $Yollar = @("$env:ProgramFiles\Everything\Everything.exe", "${env:ProgramFiles(x86)}\Everything\Everything.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "Everything zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Everything" -Url $EverythingUrl -DosyaAdi "EverythingSetup.exe"
}

function PowerToysKur {
    $Yollar = @("$env:ProgramFiles\PowerToys\PowerToys.exe", "$env:LOCALAPPDATA\Microsoft\PowerToys\PowerToys.exe")
    foreach ($Yol in $Yollar) { if (Test-Path $Yol) { Write-Host "PowerToys zaten kurulu." -ForegroundColor Green; Read-Host "ENTER"; return } }
    ProgramiIndirVeKur -ProgramAdi "Microsoft PowerToys" -Url $PowerToysUrl -DosyaAdi "PowerToysSetup.exe"
}

function DavinciAc {
    Write-Host ""
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host "DaVinci Resolve" -ForegroundColor Cyan
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "DaVinci Resolve resmi indirme sayfasi tarayicida aciliyor..." -ForegroundColor Yellow
    Write-Log "DaVinci Resolve sayfasi acildi."
    Start-Process $DavinciUrl
    Write-Host ""
    Read-Host "Devam etmek icin ENTER'a basin"
}

# ============================================================
# TEMIZLE
# ============================================================

function Temizle {
    try { if (Test-Path $TempFolder) { Remove-Item -Path $TempFolder -Recurse -Force -ErrorAction SilentlyContinue } } catch {}
}

# ============================================================
# INTERNET KONTROLU
# ============================================================

if (!(InternetKontrol)) {
    Clear-Host
    Write-Host "INTERNET BAGLANTISI YOK!" -ForegroundColor Red
    Write-Log "Internet baglantisi yok." "HATA"
    Pause
    exit
}

# ============================================================
# ANA MENU
# ============================================================

while ($true) {
    Baslik

    Write-Host "  [1] LibreWolf Kur" -ForegroundColor White
    Write-Host "  [2] Steam Kur" -ForegroundColor White
    Write-Host "  [3] OBS Studio Kur" -ForegroundColor White
    Write-Host "  [4] FACEIT AC Kur" -ForegroundColor White
    Write-Host "  [5] WinRAR Kur" -ForegroundColor White
    Write-Host "  [6] Discord Kur" -ForegroundColor White
    Write-Host "  [7] Epic Games Kur" -ForegroundColor White
    Write-Host "  [8] Spotify Kur" -ForegroundColor White
    Write-Host "  [9] Notepad++ Kur" -ForegroundColor White
    Write-Host "  [10] VS Code Kur" -ForegroundColor White
    Write-Host "  [11] Git Kur" -ForegroundColor White
    Write-Host "  [12] Brave Kur" -ForegroundColor White
    Write-Host "  [13] Everything Kur" -ForegroundColor White
    Write-Host "  [14] PowerToys Kur" -ForegroundColor White
    Write-Host "  [15] DaVinci Resolve (Siteye Git)" -ForegroundColor White
    Write-Host ""
    Write-Host "  [16] Cikis" -ForegroundColor Red
    Write-Host ""
    Write-Host "------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""

    $Secim = Read-Host "Seciminiz"

    switch ($Secim) {
        "1"  { LibreWolfKur }
        "2"  { SteamKur }
        "3"  { OBSKur }
        "4"  { FACEITKur }
        "5"  { WinRARKur }
        "6"  { DiscordKur }
        "7"  { EpicGamesKur }
        "8"  { SpotifyKur }
        "9"  { NotepadPlusKur }
        "10" { VSCodeKur }
        "11" { GitKur }
        "12" { BraveKur }
        "13" { EverythingKur }
        "14" { PowerToysKur }
        "15" { DavinciAc }
        "16" {
            Temizle
            Clear-Host
            Write-Host "Yukleyici kapatiliyor..." -ForegroundColor Yellow
            Write-Log "Yukleyici kapatildi."
            exit
        }
        default {
            Write-Host "Gecersiz secim!" -ForegroundColor Red
            Start-Sleep -Seconds 2
        }
    }
}
