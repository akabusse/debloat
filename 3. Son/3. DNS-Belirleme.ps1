# ============================================================
# DNS DEGISTIRME ARACI - WINDOWS 26H2 UYUMLU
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

Write-Log "DNS belirleme betigi baslatildi."

# AKTIF VE BAGLI INTERNET ADAPTORUNU BUL
$Adapter = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1

if (-not $Adapter) {
    Write-Log "Aktif ag adaptoru bulunamadi." "HATA"
    Write-Host "Aktif ve internete bagli bir ag adaptoru bulunamadi!" -ForegroundColor Red
    Pause
    exit
}

Write-Host "Kullanilan Ag Adaptoru: $($Adapter.Name)`n" -ForegroundColor Cyan

Write-Host "DNS Secenekleri:"
Write-Host "1. Cloudflare (Onerilen - Hizli ve Gizli: 1.1.1.1 / 1.0.0.1)"
Write-Host "2. Google (Guvenilir: 8.8.8.8 / 8.8.4.4)"
Write-Host "3. AdGuard (Reklam ve Takip Engelleyici: 94.140.14.14 / 94.140.15.15)"
Write-Host "4. OpenDNS (Guvenli: 208.67.222.222 / 208.67.220.220)"
Write-Host "5. Varsayilan / Otomatik (DHCP)`n"

while ($true) {
    $choice = Read-Host "Seciminiz (1-5)"

    if ($choice -match '^[1-5]$') {
        switch ($choice) {
            1 { $Primary = "1.1.1.1";   $Secondary = "1.0.0.1";         $Name = "Cloudflare"; break }
            2 { $Primary = "8.8.8.8";   $Secondary = "8.8.4.4";         $Name = "Google"; break }
            3 { $Primary = "94.140.14.14"; $Secondary = "94.140.15.15"; $Name = "AdGuard"; break }
            4 { $Primary = "208.67.222.222"; $Secondary = "208.67.220.220"; $Name = "OpenDNS"; break }
            5 { $Name = "Otomatik (DHCP)"; break }
        }
        break
    } else {
        Write-Host "Gecersiz secim. Lutfen 1 ile 5 arasinda bir secim yapin." -ForegroundColor Red
    }
}

Clear-Host
Write-Host "DNS ayarlari guncelleniyor ($Name)...`n"

try {
    Clear-DnsClientCache -ErrorAction SilentlyContinue
    ipconfig /flushdns | Out-Null

    if ($choice -eq '5') {
        Set-DnsClientServerAddress -InterfaceIndex $Adapter.InterfaceIndex -ResetServerAddresses -ErrorAction Stop
        Write-Log "DNS otomatik (DHCP) olarak ayarlandi."
        Write-Host "DNS ayarlari basariyla otomatik (DHCP) olarak ayarlandi." -ForegroundColor Green
    } else {
        Set-DnsClientServerAddress -InterfaceIndex $Adapter.InterfaceIndex -ServerAddresses ($Primary, $Secondary) -ErrorAction Stop
        Write-Host "Ag adaptoru: $($Adapter.Name)" -ForegroundColor Cyan
        Write-Host "Birincil DNS : $Primary" -ForegroundColor Cyan
        Write-Host "Ikincil DNS  : $Secondary" -ForegroundColor Cyan
        Write-Host "`nDNS ayarlari basariyla uygulandi!" -ForegroundColor Green
        Write-Log "DNS $Name ($Primary / $Secondary) uygulandi."
    }

    ipconfig /renew | Out-Null
} catch {
    Write-Log "DNS ayarlama hatasi: $_" "HATA"
    Write-Host "DNS ayarlanirken hata olustu: $_" -ForegroundColor Red
}

Write-Host "`nIslem tamamlandi. Cikmak icin bir tusa basin..."
Write-Log "DNS belirleme betigi tamamlandi."
Pause
