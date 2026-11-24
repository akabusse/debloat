# ============================================================
# GPU MSI MODU - WINDOWS 26H2 UYUMLU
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

Write-Log "MSI Modu betigi baslatildi."

Write-Host "1. GPU MSI Modu: Acik (Onerilen)"
Write-Host "2. GPU MSI Modu: Kapali`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                Write-Host "GPU MSI modu etkinlestiriliyor...`n"
                $msiValue = 1

                try {
                    $gpuDevices = Get-PnpDevice -Class Display -ErrorAction Stop
                } catch {
                    Write-Log "GPU bulunamadi: $_" "HATA"
                    Write-Host "GPU bulunamadi." -ForegroundColor Red
                    Read-Host "`nDevam etmek icin Enter'a basin"
                    exit
                }

                if (!$gpuDevices) {
                    Write-Log "GPU cihazi bulunamadi." "HATA"
                    Write-Host "GPU bulunamadi." -ForegroundColor Red
                    Read-Host "`nDevam etmek icin Enter'a basin"
                    exit
                }

                foreach ($gpu in $gpuDevices) {
                    $instanceID = $gpu.InstanceId
                    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$instanceID\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"

                    try {
                        if (!(Test-Path $regPath)) {
                            New-Item -Path $regPath -Force | Out-Null
                        }
                        New-ItemProperty -Path $regPath -Name "MSISupported" -PropertyType DWord -Value $msiValue -Force -ErrorAction Stop | Out-Null
                        $result = Get-ItemProperty -Path $regPath -Name "MSISupported" -ErrorAction Stop
                        Write-Host "GPU: $($gpu.FriendlyName)"
                        Write-Host "MSISupported: $($result.MSISupported)"
                        Write-Host ""
                        Write-Log "GPU $($gpu.FriendlyName) MSI=1 uygulandi."
                    } catch {
                        Write-Log "GPU $($gpu.FriendlyName) MSI ayari hatasi: $_" "HATA"
                        Write-Host "GPU: $($gpu.FriendlyName)" -ForegroundColor Yellow
                        Write-Host "MSI ayari uygulanamadi veya okunamadi." -ForegroundColor Red
                        Write-Host ""
                    }
                }

                Write-Host "MSI modu etkinlestirme islemi tamamlandi." -ForegroundColor Green
                Write-Host "`nDegisikligin surucu tarafindan uygulanmasi icin sistemi yeniden baslatmaniz onerilir."
                Write-Log "MSI modu etkinlestirme tamamlandi."
                Read-Host "`nDevam etmek icin Enter'a basin"
                exit
            }

            2 {
                Clear-Host
                Write-Host "GPU MSI modu devre disi birakiliyor...`n"
                $msiValue = 0

                try {
                    $gpuDevices = Get-PnpDevice -Class Display -ErrorAction Stop
                } catch {
                    Write-Log "GPU bulunamadi: $_" "HATA"
                    Write-Host "GPU bulunamadi." -ForegroundColor Red
                    Read-Host "`nDevam etmek icin Enter'a basin"
                    exit
                }

                if (!$gpuDevices) {
                    Write-Log "GPU cihazi bulunamadi." "HATA"
                    Write-Host "GPU bulunamadi." -ForegroundColor Red
                    Read-Host "`nDevam etmek icin Enter'a basin"
                    exit
                }

                foreach ($gpu in $gpuDevices) {
                    $instanceID = $gpu.InstanceId
                    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$instanceID\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"

                    try {
                        if (!(Test-Path $regPath)) {
                            New-Item -Path $regPath -Force | Out-Null
                        }
                        New-ItemProperty -Path $regPath -Name "MSISupported" -PropertyType DWord -Value $msiValue -Force -ErrorAction Stop | Out-Null
                        $result = Get-ItemProperty -Path $regPath -Name "MSISupported" -ErrorAction Stop
                        Write-Host "GPU: $($gpu.FriendlyName)"
                        Write-Host "MSISupported: $($result.MSISupported)"
                        Write-Host ""
                        Write-Log "GPU $($gpu.FriendlyName) MSI=0 uygulandi."
                    } catch {
                        Write-Log "GPU $($gpu.FriendlyName) MSI ayari hatasi: $_" "HATA"
                        Write-Host "GPU: $($gpu.FriendlyName)" -ForegroundColor Yellow
                        Write-Host "MSI ayari uygulanamadi veya okunamadi." -ForegroundColor Red
                        Write-Host ""
                    }
                }

                Write-Host "MSI modu devre disi birakma islemi tamamlandi." -ForegroundColor Green
                Write-Host "`nDegisikligin surucu tarafindan uygulanmasi icin sistemi yeniden baslatmaniz onerilir."
                Write-Log "MSI modu devre disi birakma tamamlandi."
                Read-Host "`nDevam etmek icin Enter'a basin"
                exit
            }
        }
    } else {
        Write-Host "Gecersiz giris. Lutfen 1 veya 2 girin." -ForegroundColor Yellow
    }
}
