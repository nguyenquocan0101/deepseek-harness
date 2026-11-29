@echo off
rem Mo DeepSeek Harness tren trinh duyet. Dong cua so nay la tat dsh.
setlocal EnableExtensions
title DeepSeek Harness - dang chay (dong cua so nay de tat)
set "DSH_DIR=%~dp0"
if "%DSH_DIR:~-1%"=="\" set "DSH_DIR=%DSH_DIR:~0,-1%"
if not exist "%DSH_DIR%\repo\package.json" (
  echo  Khong thay %DSH_DIR%\repo. Hay chay CAI-DAT-DSH.cmd truoc.
  pause
  exit /b 1
)
set "PATH=%DSH_DIR%\tools\node;%DSH_DIR%\tools\git\cmd;%PATH%"
cd /d "%DSH_DIR%\repo"
call pnpm -s dsh web %*
pause
