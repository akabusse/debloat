# ============================================================
# DIRECTX KURULUMU - WINDOWS 26H2 UYUMLU
# ============================================================

$ErrorActionPreference = "Stop"
$LogFile = Join-Path $PSScriptRoot "log.txt"

function Write-Log {
    param([string]$Mesaj, [string]$Seviye = "BILGI")
    $Zaman = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Satir = "[$Zaman] [$Seviye] $Mesaj"
    try { Add-Content -Path $LogFile -Value $Satir -Encoding UTF8 -ErrorAction SilentlyContinue } catch {}
}

# YONETICI OLARAK CALISTIR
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

Write-Log "DirectX kurulum betigi baslatildi."

# INTERNET BAGLANTISINI KONTROL ET
try {
    $pingResult = Test-Connection -ComputerName "8.8.8.8" -Count 1 -Quiet -ErrorAction Stop
    if (-not $pingResult) { throw "Ping basarisiz" }
} catch {
    try {
        $webResult = Invoke-WebRequest -Uri "https://www.microsoft.com" -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
    } catch {
        Write-Log "Internet baglantisi yok." "HATA"
        Write-Host "Internet baglantisi gerekli.`n" -ForegroundColor Red
        Pause
        exit
    }
}

# SESSIZ MOD
$ProgressPreference = 'SilentlyContinue'

Write-Host "DirectX indiriliyor..." -ForegroundColor Cyan

$DirectXUrl = "https://download.microsoft.com/download/1/7/1/1718CCC4-6315-4D8E-9543-8E28A4E18C4C/dxwebsetup.exe"
$DirectXFile = "$env:SystemRoot\Temp\dxwebsetup.exe"

try {
    Invoke-WebRequest -Uri $DirectXUrl -OutFile $DirectXFile -UseBasicParsing -ErrorAction Stop
    Write-Log "DirectX indirildi."
} catch {
    Write-Log "DirectX indirme hatasi: $_" "HATA"
    Write-Host "DirectX indirilemedi." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Pause
    exit
}

if (!(Test-Path $DirectXFile)) {
    Write-Log "DirectX kurulum dosyasi bulunamadi." "HATA"
    Write-Host "DirectX kurulum dosyasi indirilemedi." -ForegroundColor Red
    Pause
    exit
}

Write-Host "DirectX kuruluyor..." -ForegroundColor Cyan

try {
    $Process = Start-Process -FilePath $DirectXFile -ArgumentList "/Q" -Wait -PassThru
    if ($Process.ExitCode -eq 0) {
        Write-Log "DirectX kurulumu basarili."
        Write-Host "DirectX kurulumu tamamlandi." -ForegroundColor Green
    } else {
        Write-Log "DirectX kurulum cikis kodu: $($Process.ExitCode)" "UYARI"
        Write-Host "DirectX kurulumu su kodla tamamlandi: $($Process.ExitCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Log "DirectX kurulum hatasi: $_" "HATA"
    Write-Host "DirectX kurulumu basarisiz oldu." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Remove-Item $DirectXFile -Force -ErrorAction SilentlyContinue

Write-Host "`nIslem tamamlandi." -ForegroundColor Green
Write-Log "DirectX kurulum betigi tamamlandi."
Pause
