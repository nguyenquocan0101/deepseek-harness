@echo off
rem ======================================================================
rem  Cai dat DeepSeek Harness (dsh) cho lop hoc - chi can bam dup file nay.
rem  Tu tai Node, Git (neu may chua co) va pnpm vao C:\dsh\tools,
rem  tai ma nguon vao C:\dsh\repo, cai thu vien, build, roi chep cau hinh
rem  plugin cua lop vao %USERPROFILE%\.dsh\profiles\web.
rem  Khong can quyen Administrator. Can Internet va khoang 4 GB o dia.
rem ======================================================================
setlocal EnableExtensions
title Cai dat DeepSeek Harness

if not defined REPO_URL set "REPO_URL=https://github.com/nguyenquocan0101/deepseek-harness.git"
if not defined REPO_BRANCH set "REPO_BRANCH=lop-hoc"
set "NODE_VER=24.22.3"
set "PNPM_VER=11.28.5"
set "GIT_ZIP_URL=https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.1/MinGit-2.56.1-64-bit.zip"
if not defined DSH_DIR set "DSH_DIR=C:\dsh"

set "TOOLS=%DSH_DIR%\tools"
set "REPO=%DSH_DIR%\repo"
set "NODE_ARCH=x64"
if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "NODE_ARCH=arm64"
set "NODE_NAME=node-v%NODE_VER%-win-%NODE_ARCH%"

echo.
echo  [1/7] Kiem tra may...
where curl >nul 2>nul || (echo  LOI: may thieu curl. Can Windows 10 ban 1803 tro len. & goto :fail)
where tar  >nul 2>nul || (echo  LOI: may thieu tar. Can Windows 10 ban 1803 tro len. & goto :fail)
if not exist "%TOOLS%" mkdir "%TOOLS%" || (echo  LOI: khong tao duoc thu muc %TOOLS% & goto :fail)

echo  [2/7] Node %NODE_VER%...
if exist "%TOOLS%\node\node.exe" goto :node_ok
curl -fL --retry 3 -o "%TOOLS%\node.zip" "https://nodejs.org/dist/v%NODE_VER%/%NODE_NAME%.zip" || goto :fail
tar -xf "%TOOLS%\node.zip" -C "%TOOLS%" || goto :fail
move "%TOOLS%\%NODE_NAME%" "%TOOLS%\node" >nul || goto :fail
del "%TOOLS%\node.zip"
:node_ok
set "PATH=%TOOLS%\node;%TOOLS%\git\cmd;%PATH%"

echo  [3/7] Git...
where git >nul 2>nul && goto :git_ok
curl -fL --retry 3 -o "%TOOLS%\git.zip" "%GIT_ZIP_URL%" || goto :fail
mkdir "%TOOLS%\git" 2>nul
tar -xf "%TOOLS%\git.zip" -C "%TOOLS%\git" || goto :fail
del "%TOOLS%\git.zip"
:git_ok

echo  [4/7] pnpm %PNPM_VER%...
if exist "%TOOLS%\node\pnpm.cmd" goto :pnpm_ok
set "npm_config_prefix=%TOOLS%\node"
call npm install -g --no-fund --no-audit pnpm@%PNPM_VER% || goto :fail
:pnpm_ok

echo  [5/7] Tai ma nguon dsh vao %REPO% ...
if exist "%REPO%\.git" goto :repo_ok
git -c core.longpaths=true clone --depth 1 -b %REPO_BRANCH% %REPO_URL% "%REPO%" || goto :fail
:repo_ok
cd /d "%REPO%" || goto :fail
git config core.longpaths true

echo  [6/7] Cai thu vien va build (lau nhat, khoang 5-10 phut)...
call pnpm install --frozen-lockfile || goto :fail
call pnpm run build:artifacts || goto :fail

echo  [7/7] Chep cau hinh plugin cua lop...
set "PROFILE=%USERPROFILE%\.dsh\profiles\web"
if not exist "%PROFILE%" mkdir "%PROFILE%"
if exist "%PROFILE%\cordis.patch.yml" copy /y "%PROFILE%\cordis.patch.yml" "%PROFILE%\cordis.patch.yml.bak" >nul
if exist "%PROFILE%\package.json" copy /y "%PROFILE%\package.json" "%PROFILE%\package.json.bak" >nul
copy /y "%REPO%\lop-hoc\profile\cordis.patch.yml" "%PROFILE%\cordis.patch.yml" >nul || goto :fail
copy /y "%REPO%\lop-hoc\profile\package.json" "%PROFILE%\package.json" >nul || goto :fail
copy /y "%REPO%\lop-hoc\CHAY-DSH.cmd" "%DSH_DIR%\CHAY-DSH.cmd" >nul || goto :fail

echo.
echo  ===== XONG =====
echo  Moi lan muon dung, bam dup:  %DSH_DIR%\CHAY-DSH.cmd
echo  Trinh duyet se tu mo trang dsh. Lan dau, nhap DeepSeek API key cua ban trong trang do.
echo.
pause
exit /b 0

:fail
echo.
echo  ===== CAI DAT BI LOI =====
echo  Chup man hinh cua so nay gui giang vien. Sua xong thi bam dup file nay lan nua,
echo  cac buoc da xong se duoc bo qua.
echo.
pause
exit /b 1
