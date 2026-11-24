# ============================================================
# SIYAH KILIT EKRANI - WINDOWS 26H2 UYUMLU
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

Write-Log "Siyah kilit ekrani betigi baslatildi."

Write-Host "1. Oturum Kapatma ve Kilit Ekrani Duvar Kagidi: Siyah (Onerilen)"
Write-Host "2. Oturum Kapatma ve Kilit Ekrani Duvar Kagidi: Varsayilan`n"

while ($true) {
    $choice = Read-Host "Seciminiz"

    if ($choice -match '^[1-2]$') {
        switch ($choice) {
            1 {
                Clear-Host
                try {
                    Add-Type -AssemblyName System.Windows.Forms
                    $screenWidth = [System.Windows.Forms.SystemInformation]::PrimaryMonitorSize.Width
                    $screenHeight = [System.Windows.Forms.SystemInformation]::PrimaryMonitorSize.Height
                    Add-Type -AssemblyName System.Drawing

                    $file = "C:\Windows\Black.jpg"
                    $edit = New-Object System.Drawing.Bitmap $screenWidth, $screenHeight
                    $color = [System.Drawing.Brushes]::Black
                    $graphics = [System.Drawing.Graphics]::FromImage($edit)
                    $graphics.FillRectangle($color, 0, 0, $edit.Width, $edit.Height)
                    $graphics.Dispose()
                    $edit.Save($file)
                    $edit.Dispose()

                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP`" /v `"LockScreenImagePath`" /t REG_SZ /d `"C:\Windows\Black.jpg`" /f >nul 2>&1"
                    cmd /c "reg add `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP`" /v `"LockScreenImageStatus`" /t REG_DWORD /d `"1`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Control Panel\Desktop`" /v `"Wallpaper`" /t REG_SZ /d `"C:\Windows\Black.jpg`" /f >nul 2>&1"
                    rundll32.exe user32.dll, UpdatePerUserSystemParameters

                    Write-Log "Siyah kilit ekrani ve duvar kagidi uygulandi."
                    Write-Host "Siyah kilit ekrani ve duvar kagidi uygulandi." -ForegroundColor Green
                } catch {
                    Write-Log "Siyah kilit ekrani hatasi: $_" "HATA"
                    Write-Host "Hata olustu: $_" -ForegroundColor Red
                }
                Pause
                exit
            }

            2 {
                Clear-Host
                try {
                    cmd /c "reg delete `"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP`" /f >nul 2>&1"
                    cmd /c "reg add `"HKCU\Control Panel\Desktop`" /v `"Wallpaper`" /t REG_SZ /d `"C:\Windows\Web\Wallpaper\Windows\img0.jpg`" /f >nul 2>&1"
                    rundll32.exe user32.dll, UpdatePerUserSystemParameters
                    Remove-Item -Recurse -Force "C:\Windows\Black.jpg" -ErrorAction SilentlyContinue | Out-Null

                    Write-Log "Kilit ekrani ve duvar kagidi varsayilana donduruldu."
                    Write-Host "Kilit ekrani ve duvar kagidi varsayilana donduruldu." -ForegroundColor Green
                } catch {
                    Write-Log "Kilit ekrani varsayilana dondurme hatasi: $_" "HATA"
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
