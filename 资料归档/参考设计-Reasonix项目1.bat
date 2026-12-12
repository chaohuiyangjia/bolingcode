@echo off
chcp 65001 >nul 2>&1
setlocal EnableExtensions
title BoLingBot001

rem ============================================================
rem  Reasonix 专项批处理 - 项目1
rem  默认工作目录: D:\伯灵开发助手\BoLingBot-CLI工作区\项目1
rem  拖入文件夹到图标上 = 以拖入文件夹为工作目录
rem  菜单列表 = BoLingBot-CLI 已对接的, 每个对应一套 API 密钥/URL
rem  本地配置目录: D:\伯灵开发助手\BoLingBot-CLI工作区\项目1\.reasonix-local\
rem ============================================================

for /f %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

call :banner

set "WORKDIR=D:\伯灵开发助手\BoLingBot-CLI工作区\项目1"
set "CLI=D:\DeepSeek-Reasonix\Reasonix\reasonix-cli.exe"
if not exist "%CLI%" set "CLI=D:\Reasonix\reasonix-cli.exe"
set "RHOME=c:\users\admin\appdata\roaming\reasonix"
set "GEN=D:\Reasonix\gen-reasonix-local.ps1"
set "LDIR=D:\伯灵开发助手\BoLingBot-CLI工作区\项目1\.reasonix-local"

rem ---------- 工作目录: 拖入文件夹到图标上 ----------
if not "%~1"=="" (
  if exist "%~1" (
    set "WORKDIR=%~1"
  ) else (
    echo [提示] 拖入文件夹不存在: %~1, 使用默认目录
  )
)
if not exist "%CLI%" (
  echo [错误] 找不到 CLI: %CLI%
  pause
  exit /b 1
)
if not exist "%WORKDIR%" mkdir "%WORKDIR%"
if not exist "%LDIR%" mkdir "%LDIR%"
cd /d "%WORKDIR%"

rem ---------- 读取全局 .env 获取所有密钥, 作为命令行默认值 ----------
set "DSK="
set "K5090="
set "K5091A="
set "K5091B="
if exist "%RHOME%\.env" for /f "usebackq eol=# delims=" %%L in ("%RHOME%\.env") do (
  for /f "tokens=1,* delims==" %%A in ("%%L") do (
    if "%%A"=="DEEPSEEK_API_KEY" set "DSK=%%B"
    if "%%A"=="REASONIX_CONNECTION_291DCD3061300C85E6ABDB616E80421A_KEY" set "K5090=%%B"
    if "%%A"=="REASONIX_CONNECTION_1DB5A4ABBF4BDFB1D918AD49D71E3955_KEY" set "K5091A=%%B"
    if "%%A"=="REASONIX_CONNECTION_28A6452A2F0DC12B671220BE43284430_KEY" set "K5091B=%%B"
  )
)

echo ====================================================================
echo   BoLinQuant Terminal CLI 启动器 - BoLingBot001       选择模型
echo ====================================================================
echo   工作目录: %WORKDIR%
echo.
echo   菜单列表 ———————— BoLingBot-CLI 可以对接的:
echo   [1] 本机5090 - Qwen3.6-35B-A3B-Uncensored Q4_K_M
echo   [2] 本机5090 - Qwen3.6-35B-A3B-Uncensored Q5_K_M
echo   [3] 本机5090 - Qwen3.6-35B-A3B-Uncensored Q8_K_M

echo   [4] 本机5091 - Qwen3.8-27B-Uncensored Q4_K_M
echo   [5] 本机5091 - Qwen3.8-27B-Uncensored Q5_K_M
echo   [6] 本机8083 - Qwen3.8-27B-Coder390-EfficientThink-Q8_0-MTP
echo   [7] 本机8083 - mmproj-Qwen3.8-Flash-Next-BF16

echo   [8] DeepSeek Flash             deepseek-v4-flash
echo   [9] DeepSeek Flash 镜像版      deepseek-v4-flash-vision-exp
echo   [10] DeepSeek Pro              deepseek-v4-pro
echo   [11] DeepSeek Flash  无审查   DeepSeek-V4.1-Flash-1017-Uncensored

echo   [0] 使用 客户端 默认模型
echo.
set /p C="  请输入 [0-11]: "
set "C=%C: =%"

set "MODEL_ARG="
set "KEYENV="
set "URLDEF="
set "CURKEY="
if "%C%"=="1" ( set "MODEL_PORT=5090" & set "MODEL_QUANT=Q4_K_M" & set "KEYENV=REASONIX_CONNECTION_291DCD3061300C85E6ABDB616E80421A_KEY" & set "URLDEF=http://127.0.0.1:5090" & set "CURKEY=%K5090%" )
if "%C%"=="2" ( set "MODEL_PORT=5090" & set "MODEL_QUANT=Q5_K_M" & set "KEYENV=REASONIX_CONNECTION_291DCD3061300C85E6ABDB616E80421A_KEY" & set "URLDEF=http://127.0.0.1:5090" & set "CURKEY=%K5090%" )
if "%C%"=="3" ( set "MODEL_PORT=5090" & set "MODEL_QUANT=Q8_K_M" & set "KEYENV=REASONIX_CONNECTION_291DCD3061300C85E6ABDB616E80421A_KEY" & set "URLDEF=http://127.0.0.1:5090" & set "CURKEY=%K5090%" )
if "%C%"=="4" ( set "MODEL_PORT=5091" & set "MODEL_QUANT=Q4_K_M" & set "KEYENV=REASONIX_CONNECTION_1DB5A4ABBF4BDFB1D918AD49D71E3955_KEY" & set "URLDEF=http://127.0.0.1:5091" & set "CURKEY=%K5091A%" )
if "%C%"=="5" ( set "MODEL_PORT=5091" & set "MODEL_QUANT=Q5_K_M" & set "KEYENV=REASONIX_CONNECTION_1DB5A4ABBF4BDFB1D918AD49D71E3955_KEY" & set "URLDEF=http://127.0.0.1:5091" & set "CURKEY=%K5091A%" )
if "%C%"=="6" ( set "MODEL_PORT=8083" & set "MODEL_QUANT=" & set "KEYENV=REASONIX_CONNECTION_28A6452A2F0DC12B671220BE43284430_KEY" & set "URLDEF=http://127.0.0.1:8083" & set "CURKEY=%K5091B%" )
if "%C%"=="7" ( set "MODEL_PORT=8083" & set "MODEL_QUANT=" & set "KEYENV=REASONIX_CONNECTION_28A6452A2F0DC12B671220BE43284430_KEY" & set "URLDEF=http://127.0.0.1:8083" & set "CURKEY=%K5091B%" )
if "%C%"=="8" ( set "MODEL_ARG=deepseek-flash/deepseek-v4-flash" & set "KEYENV=DEEPSEEK_API_KEY" & set "URLDEF=https://api.deepseek.com" & set "CURKEY=%DSK%" )
if "%C%"=="9" ( set "MODEL_ARG=deepseek-flash/deepseek-v4-flash-vision-exp" & set "KEYENV=DEEPSEEK_API_KEY" & set "URLDEF=https://api.deepseek.com" & set "CURKEY=%DSK%" )
if "%C%"=="10" ( set "MODEL_ARG=deepseek-pro/deepseek-v4-pro" & set "KEYENV=DEEPSEEK_API_KEY" & set "URLDEF=https://api.deepseek.com" & set "CURKEY=%DSK%" )
if "%C%"=="11" ( set "MODEL_ARG=deepseek-flash/DeepSeek-V4.1-Flash-1017-Uncensored" & set "KEYENV=DEEPSEEK_API_KEY" & set "URLDEF=https://api.deepseek.com" & set "CURKEY=%DSK%" )
if "%C%"=="0" ( set "MODEL_ARG=" )

set "MATCH=D:\Reasonix\match-reasonix-model.ps1"

rem ---------- 动态匹配本地模型 (5090/5091/8083) ----------
if defined MODEL_PORT if "%MODEL_ARG%"=="" (
  echo   [扫描] 正在从 Reasonix 客户端配置匹配模型...
  for /f "delims=" %%M in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%MATCH%" -Port %MODEL_PORT% 2^>nul') do (
    if "%%M" neq "" (
      if /i not "%%M"=="NOT_FOUND" ( set "MODEL_ARG=%%M" )
    )
  )
  if "%MODEL_ARG%"=="" (
    echo   [!] 未匹配到模型, 尝试使用客户端默认模型
    set "MODEL_ARG="
  ) else (
    echo   [✓] 已匹配: %MODEL_ARG%
  )
)

if "%MODEL_ARG%"=="" if not "%C%"=="0" (
  echo.
  echo   [提示] 无效选项或模型未配置, 切换为 Reasonix 默认模型
)

echo.
set "FKEY="
set "FKEYENV="
set "FURL="
if "%C%"=="0" (
  echo   使用默认模型, 将单行写入密钥/URL
) else (
  echo   选择: %C%
  echo   当前 API 密钥: %CURKEY%
  echo   当前 API URL : %URLDEF%
  echo.
  set /p NEWKEY="   输入新写 API 密钥 [回车 = 使用原值]: "
  set /p NEWURL="   输入新写 API URL   [回车 = 使用 %URLDEF%]: "
  if "%NEWKEY%"=="" ( set "FKEY=%CURKEY%" ) else ( set "FKEY=%NEWKEY%" )
  set "FKEYENV=%KEYENV%"
  if "%NEWURL%"=="" ( set "FURL=%URLDEF%" ) else ( set "FURL=%NEWURL%" )
)

rem ---------- 检测模型服务 / DeepSeek 密钥状态提示 ----------
if "%C%"=="1" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="2" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="3" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="4" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="5" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="6" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="7" if "%FKEY%"=="" echo   [!] 缺少 API 密钥, 会话将报 401
if "%C%"=="8" if "%FKEY%"=="" echo   [!] 缺少 DeepSeek API 密钥, 会话将报 401
if "%C%"=="9" if "%FKEY%"=="" echo   [!] 缺少 DeepSeek API 密钥, 会话将报 401
if "%C%"=="10" if "%FKEY%"=="" echo   [!] 缺少 DeepSeek API 密钥, 会话将报 401
if "%C%"=="11" if "%FKEY%"=="" echo   [!] 缺少 DeepSeek API 密钥, 会话将报 401

rem ---------- 同步生成 config.toml + .env ----------
echo.
echo   [生成] 同步模型列表, 输出配置 URL [去 /v1, 删 chat_url/request_url] ...
if exist "%GEN%" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%GEN%"
) else (
  echo   [错误] 找不到生成脚本 %GEN%, 使用上次生成的配置
)
if errorlevel 1 (
  echo   [!] 配置生成失败, 退出运行
) else (
  echo   [OK] 已生成 %LDIR%
)

rem ---------- 启动 CLI (横幅紧贴 CLI 输出上方, 不清屏) ----------
echo.
set "REASONIX_HOME=%LDIR%"
call :banner
echo.
if "%MODEL_ARG%"=="" (
  echo   使用 Reasonix 默认模型
  "%CLI%"
) else (
  echo   ◆ BoLingBot001 · %MODEL_ARG%
  "%CLI%" --model "%MODEL_ARG%"
)
echo.
echo   BoLingBot001 已退出
echo.
call :banner
echo.
pause
goto :eof

:banner
echo %ESC%[92m  ████████████████████████████████████████████████████████████████████████████████████████████%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[93m               █████  █      █      █   █    █    █████    ███    ███                     %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[93m               █   █  █      █      █   █   ██        █   █   █  █   █                    %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[93m               █████  █      █      █████    █       █     ███    ███                     %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[93m               █   █  █      █      █   █    █      █     █   █  █   █                    %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[93m               █████  █████  █████  █   █  █████    █      ███    ███                     %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m    █████        ██   ██                     ███                     ██                   %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m    █   █  ███   ██       ████   ███        █   █  █   █  ███  ████ █████                 %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m    █████ █   █  ██   ██  █  █  █   █       █   █  █   █     █ █  █  ██                   %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m    █   █ █   █  ██   ██  █  █   ████       █  ██  █   █  █¯██ █  █  ██                   %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[95m    █████  ███   ████ ██  █  █ ████          ███ █  ███   ████ █  █  █████                %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[97m                           Boling Quant - BoLingBot001                                    %ESC%[92m█%ESC%[0m
echo %ESC%[92m  █%ESC%[0m                                                                                          %ESC%[92m█%ESC%[0m
echo %ESC%[92m  ████████████████████████████████████████████████████████████████████████████████████████████%ESC%[0m
goto :eof