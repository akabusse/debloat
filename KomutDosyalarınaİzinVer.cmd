@echo off
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
goto uacprompt
) else ( goto gotadmin )
:uacprompt
echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
echo UAC.ShellExecute "%~s0", "", "", "runas", 1 >> "%temp%\getadmin.vbs"
"%temp%\getadmin.vbs"
exit /B
:gotadmin
if exist "%temp%\getadmin.vbs" ( del "%temp%\getadmin.vbs" )
pushd "%CD%"
CD /D "%~dp0"

:menu
cls
echo 1. Betikler: Guvenli Mod / RemoteSigned (Onerilen)
echo 2. Betikler: Kisitli (Guvenli)
echo.
set /p choice=:
if "%choice%"=="1" goto A
if "%choice%"=="2" goto B
goto menu

:A
cls
:: Daha guvenli olan RemoteSigned politikasini uyguluyoruz
reg add "HKCU\SOFTWARE\Microsoft\PowerShell\1\ShellIds\Microsoft.PowerShell" /v "ExecutionPolicy" /t REG_SZ /d "RemoteSigned" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\PowerShell\1\ShellIds\Microsoft.PowerShell" /v "ExecutionPolicy" /t REG_SZ /d "RemoteSigned" /f >nul 2>&1

:: Bulundugumuz klasordeki dosyalarin engellerini guvenli sekilde kaldiriyoruz
cd /d "%~dp0"
powershell -Command "Get-ChildItem -Path $PSScriptRoot -Recurse -ErrorAction SilentlyContinue | Unblock-File"

echo PowerShell betik politikasi guvenli seviyeye (RemoteSigned) getirildi.
pause
exit

:B
cls
:: Sistemi Restricted (Kisitli) moda geri donduruyoruz
reg add "HKCU\SOFTWARE\Microsoft\PowerShell\1\ShellIds\Microsoft.PowerShell" /v "ExecutionPolicy" /t REG_SZ /d "Restricted" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\PowerShell\1\ShellIds\Microsoft.PowerShell" /v "ExecutionPolicy" /t REG_SZ /d "Restricted" /f >nul 2>&1

:: 1. secenekte kaldirilan dosya engellerini tekrar uyguluyoruz
cd /d "%~dp0"
powershell -Command "Get-ChildItem -Path $PSScriptRoot -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { try { Set-Content -Path $_.FullName -Stream Zone.Identifier -Value '[ZoneTransfer]','ZoneId=3' -ErrorAction SilentlyContinue } catch {} }"

echo PowerShell betikleri kisitlandi (Restricted).
pause
exit
