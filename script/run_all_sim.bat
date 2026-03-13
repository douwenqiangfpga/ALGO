@echo off
chcp 65001 >nul
setlocal

rem =========================================================
rem Run all available simulations (current version)
rem =========================================================

cd /d "%~dp0.."

if not exist "sim\out" mkdir "sim\out"

echo.
echo ==========================================
echo   Run All Simulations
 echo ==========================================
echo.

if exist "script\run_fir_sim.bat" (
    echo [INFO] Running FIR simulation...
    call "script\run_fir_sim.bat"
    if errorlevel 1 (
        echo [ERROR] FIR simulation failed.
        exit /b 1
    )
) else (
    echo [WARN] script\run_fir_sim.bat not found, skip FIR.
)

if exist "script\run_cic_sim.bat" (
    echo [INFO] Running CIC simulation...
    call "script\run_cic_sim.bat"
    if errorlevel 1 (
        echo [ERROR] CIC simulation failed.
        exit /b 1
    )
) else (
    echo [INFO] script\run_cic_sim.bat not found, skip CIC.
)

if exist "script\run_rms_sim.bat" (
    echo [INFO] Running RMS simulation...
    call "script\run_rms_sim.bat"
    if errorlevel 1 (
        echo [ERROR] RMS simulation failed.
        exit /b 1
    )
) else (
    echo [INFO] script\run_rms_sim.bat not found, skip RMS.
)

if exist "script\run_top_sim.bat" (
    echo [INFO] Running TOP simulation...
    call "script\run_top_sim.bat"
    if errorlevel 1 (
        echo [ERROR] TOP simulation failed.
        exit /b 1
    )
) else (
    echo [INFO] script\run_top_sim.bat not found, skip TOP.
)
del /q /f "sim\out\*.wlf" 2>nul
del /q /f "*.wlf" 2>nul
echo.
echo ==========================================
echo   All available simulations finished
 echo ==========================================
echo.

exit /b 0
