@echo off
chcp 65001 >nul
setlocal

echo [BAT] ==== start ====
echo [BAT] %%0           = %0
echo [BAT] %%~dp0        = %~dp0
echo [BAT] CD before     = %cd%

rem =========================================================
rem ModelSim/Questa executable path
rem Modify this path to your local installation if needed.
rem =========================================================
set VSIM_BIN=D:\modeltech64_10.6d\win64\vsim.exe

rem =========================================================
rem Go to project root (script/ -> project root)
rem =========================================================
cd /d %~dp0\..
echo [BAT] CD after      = %cd%
echo [BAT] VSIM_BIN      = %VSIM_BIN%
echo [BAT] LOG_FILE      = %LOG_FILE%
echo [BAT] DO script     = sim/run/run_fir.tcl

if not exist "%VSIM_BIN%" (
    echo [ERROR] Cannot find vsim executable:
    echo         %VSIM_BIN%
    echo.
    echo Please edit script\run_fir_sim.bat and update VSIM_BIN.
    pause
    exit /b 1
)

if not exist "sim\run\run_fir.tcl" (
    echo [ERROR] Cannot find TCL script: sim\run\run_fir.tcl
    pause
    exit /b 1
)

if not exist "sim\out" mkdir sim\out

set LOG_FILE=sim\out\fir_sim.log

echo.
echo ==========================================
echo   Run FIR simulation

echo   Project : %cd%
echo   VSIM    : %VSIM_BIN%
echo   TCL     : sim\run\run_fir.tcl
echo   LOG     : %LOG_FILE%
echo ==========================================
echo.

"%VSIM_BIN%" -gui -do "do sim/run/run_fir.tcl" -l "%LOG_FILE%" -wlf "sim/out/fir_sim.wlf"
del /q /f "sim\out\fir_sim.wlf" 2>nul
del /q /f "*.wlf" 2>nul

echo [INFO] FIR simulation finished.
if errorlevel 1 (
    echo.
    echo [ERROR] Simulation exited with error.
) else (
    echo.
    echo [OK] Simulation finished.
)
echo [BAT] ==== end ====
pause
endlocal
