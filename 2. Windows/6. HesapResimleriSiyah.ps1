# ============================================================
# HESAP RESIMLERI SIYAH - WINDOWS 26H2 UYUMLU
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

Write-Log "Hesap resimleri siyah betigi baslatildi."

Write-Host "Kullanici Hesap Resimleri:"
Write-Host "1. Siyah"
Write-Host "2. Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    if (!(Test-Path "$env:SystemDrive\ProgramData\User Account Pictures")) {
                        Copy-Item "$env:SystemDrive\ProgramData\Microsoft\User Account Pictures" `
                            -Destination "$env:SystemDrive\ProgramData" `
                            -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
                    }

                    $accountPicturesPath = "$env:SystemDrive\ProgramData\Microsoft\User Account Pictures"
                    $images = Get-ChildItem $accountPicturesPath -Include *.png,*.bmp -Recurse -ErrorAction SilentlyContinue

                    Add-Type -AssemblyName System.Drawing

                    foreach ($image in $images) {
                        try {
                            $bitmap = [System.Drawing.Bitmap]::FromFile($image.FullName)
                            $width = $bitmap.Width
                            $height = $bitmap.Height
                            $bitmap.Dispose()

                            $newBitmap = New-Object System.Drawing.Bitmap($width, $height)
                            $graphics = [System.Drawing.Graphics]::FromImage($newBitmap)
                            $graphics.Clear([System.Drawing.Color]::Black)
                            $graphics.Dispose()
                            $newBitmap.Save($image.FullName)
                            $newBitmap.Dispose()
                        } catch {
                            Write-Log "Resim islenemedi: $($image.FullName) - $_" "UYARI"
                        }
                    }
                    Write-Log "Hesap resimleri siyah yapildi."
                    Write-Host "Kullanici hesap resimleri siyah yapildi." -ForegroundColor Green
                } catch {
                    Write-Log "Hesap resimleri siyah yapma hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }

            2 {
                Clear-Host
                try {
                    Copy-Item "$env:SystemDrive\ProgramData\User Account Pictures" `
                        -Destination "$env:SystemDrive\ProgramData\Microsoft" `
                        -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
                    Write-Log "Hesap resimleri varsayilana donduruldu."
                    Write-Host "Kullanici hesap resimleri varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Hesap resimleri varsayilana dondurme hatasi: $_" "HATA"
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
