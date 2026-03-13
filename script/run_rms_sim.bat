@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0.."
set VSIM_BIN=D:\modeltech64_10.6d\win64\vsim.exe

if not exist "%VSIM_BIN%" (
    echo [ERROR] vsim.exe not found: %VSIM_BIN%
    pause
    exit /b 1
)

if not exist "sim\run\run_rms.tcl" (
    echo [ERROR] sim\run\run_rms.tcl not found
    pause
    exit /b 1
)

if not exist "sim\out" mkdir "sim\out"

"%VSIM_BIN%" -gui -do "do sim/run/run_rms.tcl" -l sim/out/rms_sim.log -wlf sim/out/rms_sim.wlf

del /q /f "sim\out\rms_sim.wlf" 2>nul
del /q /f "*.wlf" 2>nul

endlocal
