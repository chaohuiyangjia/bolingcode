@echo off
chcp 65001 >nul 2>&1
setlocal EnableExtensions
title BolingCode - local model launcher

rem ============================================================
rem  BolingCode Windows launcher (open-source edition)
rem  - auto-detects running local model servers on common ports
rem  - uses `bolingcode` from PATH (install via `go install`)
rem  - no hard-coded ports, no API keys in this folder
rem ============================================================

set "ROOT=%~dp0"
set "HOME_DIR=%ROOT%home"
if not exist "%HOME_DIR%" mkdir "%HOME_DIR%"

where bolingcode >nul 2>&1
if errorlevel 1 (
  echo [ERROR] 'bolingcode' not found on PATH.
  echo         Install first:  go install github.com/chaohuiyangjia/bolingcode/cmd/bolingcode@latest
  echo         Then add %%%%GOPATH%%%%\bin to your PATH.
  pause
  exit /b 1
)

set "PY="
where python >nul 2>&1 && set "PY=python"
if not defined PY (
  echo [ERROR] Python not found. Install Python 3 and add it to PATH
  echo         so local model ports can be auto-detected.
  pause
  exit /b 1
)

"%PY%" "%ROOT%probe_models.py" >nul 2>&1

echo.
echo ====================================================================
echo   BolingCode - select a model
echo ====================================================================
if exist "%HOME_DIR%\.model_menu_display.txt" type "%HOME_DIR%\.model_menu_display.txt"
echo.
echo   Tip: add extra ports (one per line) to home\probe_ports.txt
set /p "C=  Select [0-9,c]: "
set "C=%C: =%"

set "ENDPOINT="
set "MODEL_ID="
set "FOUND="
if /i "%C%"=="c" goto :custom
for /f "usebackq tokens=1,2,3,4 delims=|" %%A in ("%HOME_DIR%\.model_menu.txt") do (
  if /i "%%A"=="%C%" if not defined FOUND (
    set "FOUND=1"
    if /i "%%B"=="local" (
      set "ENDPOINT=%%C"
      set "MODEL_ID=%%D"
    )
  )
)
if defined ENDPOINT goto :run
if /i "%C%"=="0" goto :default
echo   [!] invalid selection: %C%
goto :end

:custom
set /p "ENDPOINT=  Endpoint base URL: "
set /p "MODEL_ID=  Model id (Enter to use server default): "
goto :run

:default
echo   Starting with the default model from config...
bolingcode
goto :end

:run
echo   Endpoint: %ENDPOINT%
if defined MODEL_ID echo   Model   : %MODEL_ID%
echo.
if defined MODEL_ID (
  bolingcode --endpoint "%ENDPOINT%" --model-id "%MODEL_ID%"
) else (
  bolingcode --endpoint "%ENDPOINT%"
)

:end
echo.
pause
