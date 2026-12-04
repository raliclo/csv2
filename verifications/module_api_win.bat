@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 > nul
:: module_api_win.bat -- initialise MSVC, then return to module_api.zsh
::
:: This file contains bootstrap only. The source selection, module build,
:: client build and assertions remain in module_api.zsh so there is one
:: verification on every platform.
::
:: Comments are English-only because non-ASCII batch comments have corrupted
:: parsing of later lines in this environment.

cd /d "%~dp0.."

where swiftc.exe > nul 2>&1
if errorlevel 1 (
    echo [FAIL] swiftc.exe not on PATH. Install the Swift toolchain for Windows.
    exit /b 1
)

where zsh.exe > nul 2>&1
if errorlevel 1 (
    echo [FAIL] zsh.exe not on PATH.
    exit /b 1
)

:: Match the native Swift target, including arm64 under an emulated MSYS shell.
set "_vcvars=vcvars64.bat"
set "_vccomp=Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
set "_triple="
for /f "usebackq delims=" %%T in (`swiftc -print-target-info ^| findstr /c:"triple"`) do if not defined _triple set "_triple=%%T"
echo !_triple! | findstr /c:"aarch64" > nul
if not errorlevel 1 (
    set "_vcvars=vcvarsarm64.bat"
    set "_vccomp=Microsoft.VisualStudio.Component.VC.Tools.ARM64"
)
set "_vsinstaller=C:\Program Files (x86)\Microsoft Visual Studio\Installer"
set "_vswhere=%_vsinstaller%\vswhere.exe"
where cl.exe > nul 2>&1
if errorlevel 1 (
    if not exist "%_vswhere%" (
        echo [FAIL] Neither cl.exe nor vswhere.exe found. Install Visual Studio
        echo        with the "Desktop development with C++" workload.
        exit /b 1
    )
    set "_vsroot="
    for /f "usebackq delims=" %%I in (`"%_vswhere%" -latest -products * -requires !_vccomp! -property installationPath`) do set "_vsroot=%%I"
    if not defined _vsroot (
        echo [FAIL] MSVC C++ tools not found by vswhere.
        exit /b 1
    )
    if not exist "!_vsroot!\VC\Auxiliary\Build\!_vcvars!" (
        echo [FAIL] !_vcvars! not found under "!_vsroot!"
        exit /b 1
    )
    set "PATH=!PATH!;!_vsinstaller!"
    call "!_vsroot!\VC\Auxiliary\Build\!_vcvars!" > nul
    if errorlevel 1 (
        echo [FAIL] !_vcvars! failed.
        exit /b 1
    )
)

set "CSV2_MSVC_READY=1"
set "MSYS2_ARG_CONV_EXCL="
zsh.exe verifications/module_api.zsh
exit /b %errorlevel%
