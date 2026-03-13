@echo off
chcp 65001 >nul
setlocal

rem =========================================================
rem ModelSim executable path
rem Modify this path if your local installation is different.
rem =========================================================
set VSIM_BIN=D:\modeltech64_10.6d\win64\vsim.exe

rem =========================================================
rem Switch to project root
rem This bat is located in script\, so project root is ..
rem =========================================================
cd /d %~dp0\..

echo.
echo ==========================================
echo   Run CIC Simulation
echo ==========================================
echo.

if not exist "%VSIM_BIN%" (
    echo [ERROR] vsim.exe not found:
    echo         %VSIM_BIN%
    echo Please modify VSIM_BIN in this bat file.
    goto :end
)

if not exist "sim\run\run_cic.tcl" (
    echo [ERROR] sim\run\run_cic.tcl not found.
    goto :end
)

if not exist "sim\out" mkdir "sim\out"

"%VSIM_BIN%" -gui -do "do sim/run/run_cic.tcl" -l "sim/out/cic_sim.log" -wlf "sim/out/cic_sim.wlf"
del /q /f "sim\out\cic_sim.wlf" 2>nul
del /q /f "*.wlf" 2>nul
:end
echo.
pause
endlocal
