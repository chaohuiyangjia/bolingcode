@echo off
chcp 65001 >nul 2>&1
setlocal EnableExtensions
title BolingCode1.1@BLLH-CLI

rem ============================================================
rem  BolingCode 1.1  -  personal Agent-CLI (write code + get work done)
rem  Engine : BolingCode CLI (self-built from MIT source, fully rebranded)
rem  Config : BOLINGCODE_HOME points to .\home (portable)
rem  Workdir: defaults to .\workspace; drop a folder on the icon
rem          to use that folder as the workspace.
rem  Local model ports are auto-detected at runtime (any /v1/models endpoint).
rem  NOTE   : keep this file ASCII-only except the :banner block.
rem ============================================================

for /f %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

call :banner

set "ROOT=%~dp0"
set "CLI=%ROOT%bin\bolingcode-cli.exe"
if exist "%ROOT%bin\bolingcode-cli-next.exe" set "CLI=%ROOT%bin\bolingcode-cli-next.exe"
set "HOME_DIR=%ROOT%home"
set "WORKDIR=%ROOT%workspace"

if not "%~1"=="" if exist "%~1" set "WORKDIR=%~1"
if not exist "%WORKDIR%" mkdir "%WORKDIR%"
if not exist "%CLI%" (
  echo [ERROR] CLI not found: %CLI%
  pause
  exit /b 1
)
if not exist "%HOME_DIR%\config.toml" (
  echo [ERROR] config not found: %HOME_DIR%\config.toml
  pause
  exit /b 1
)

set "BOLINGCODE_HOME=%HOME_DIR%"

rem ---- detect local model ports + build dynamic menu ----
call :probeall
echo %ESC%[92m====================================================================%ESC%[0m
echo   BolingCode 1.1  Agent Terminal CLI                Select model
echo %ESC%[92m====================================================================%ESC%[0m
echo   Workdir: %WORKDIR%
echo.
echo   Local models (auto-detected on this machine):
if exist "%HOME_DIR%\.model_menu_display.txt" type "%HOME_DIR%\.model_menu_display.txt"
echo.
echo   Tip: add extra ports (one per line) to home\probe_ports.txt
set /p "C=  Select [0-9,c]: "
set "C=%C: =%"

rem ---- resolve selection from generated map: SELECT|KIND|V1|V2 ----
set "MODEL="
set "ENDPOINT="
set "MODEL_ID="
set "MODEL_LABEL="
set "NEED="
set "FOUND="
if "%C%"=="c" goto :sel_custom
for /f "usebackq tokens=1,2,3,4,5 delims=|" %%A in ("%HOME_DIR%\.model_menu.txt") do (
  if /i "%%A"=="%C%" if not defined FOUND (
    set "FOUND=1"
    if /i "%%B"=="local" (
      set "ENDPOINT=%%C"
      set "MODEL_ID=%%D"
      if /i not "%%E"=="-" set "MODEL_LABEL=%%E"
    ) else if /i "%%B"=="api" (
      set "MODEL=%%C"
      set "NEED=%%D"
      if /i not "%%E"=="-" set "MODEL_LABEL=%%E"
    ) else if /i "%%B"=="default" (
      set "MODEL="
    )
  )
)
if defined ENDPOINT goto :run
if defined MODEL goto :dskey
if defined NEED goto :dskey
if "%FOUND%"=="1" goto :run
echo   [!] invalid selection: %C%
goto :eof

:sel_custom
set /p "MODEL=  Provider name: "
goto :run

:probeall
set "PY="
where python >nul 2>&1 && set "PY=python"
if exist "D:\Python313\python.exe" set "PY=D:\Python313\python.exe"
if not defined PY (
  echo   [!] Python not found; cannot auto-detect local ports.
  echo       Install Python or add it to PATH. Cloud API choices still work.
  echo.> "%HOME_DIR%\.model_menu_display.txt"
  echo 0|default|-|- > "%HOME_DIR%\.model_menu.txt"
  goto :eof
)
"%PY%" "%ROOT%probe_models.py" >nul 2>&1
if errorlevel 1 echo   [!] port probe failed; continuing with generated menu.
goto :eof

rem ---- check API key placeholder before launching a big-model provider ----
:dskey
if not defined NEED goto :run
set "KV="
for /f "usebackq tokens=1,* delims==" %%A in ("%HOME_DIR%\.env") do (
  if /i "%%A"=="BOLINGCODE_%NEED%_KEY" set "KV=%%B"
)
if not defined KV (
  echo   [!] BOLINGCODE_%NEED%_KEY is empty in home\.env
  echo       Edit home\.env, fill the key, then relaunch.
)
goto :run

:run
cd /d "%WORKDIR%"
echo.
call :banner
if defined ENDPOINT echo   Endpoint: %ENDPOINT%
if defined MODEL_LABEL (
  echo   Model   : %MODEL_LABEL%
) else if defined ENDPOINT (
  echo   Model   : %MODEL_ID%
) else if defined MODEL (
  echo   Model   : %MODEL%
)
echo.
if defined ENDPOINT (
  if defined MODEL_LABEL (
    "%CLI%" --endpoint "%ENDPOINT%" --model-id "%MODEL_ID%" --model-label "%MODEL_LABEL%"
  ) else (
    "%CLI%" --endpoint "%ENDPOINT%" --model-id "%MODEL_ID%"
  )
) else if defined MODEL (
  if defined MODEL_LABEL (
    "%CLI%" --model "%MODEL%" --model-label "%MODEL_LABEL%"
  ) else (
    "%CLI%" --model "%MODEL%"
  )
) else (
  "%CLI%"
)
echo.
echo   BolingCode 1.1 exited.
echo.
call :banner
echo.
pause
goto :eof
:banner
echo %ESC%[92m  ████████████████████████████████████████████████████████████████████████████████████████████%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m           ████    ███   █      █████  █   █   ████   ████   ███   ████   █████           %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m           █   █  █   █  █        █    ██  █  █      █      █   █  █   █  █               %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m           ████   █   █  █        █    █ █ █  █ ███  █      █   █  █   █  ████            %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m           █   █  █   █  █        █    █  ██  █   █  █      █   █  █   █  █               %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m           ████    ███   █████  █████  █   █   ███    ████   ███   ████   █████           %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[92m         █████        ██   ██                     ███                     ██              %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[92m         █   █  ███   ██       ████   ███        █   █  █   █  ███  ████ █████            %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[92m         █████ █   █  ██   ██  █  █  █   █       █   █  █   █     █ █  █  ██              %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[92m         █   █ █   █  ██   ██  █  █   ████       █  ██  █   █  █¯██ █  █  ██              %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[92m         █████  ███   ████ ██  █  █ ████          ███ █  ███   ████ █  █  █████           %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[97m                           BolingCode 1.1@Boling Quant                                    %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  ████████████████████████████████████████████████████████████████████████████████████████████%ESC%[0m
goto :eof