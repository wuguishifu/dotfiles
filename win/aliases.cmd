@echo off

REM MARK: dispatch
REM (used by the macros that run this file again)
if /i "%~1"==":gps" goto :gps
if /i "%~1"==":gpsnv" goto :gpsnv

REM MARK: git
doskey gb=git branch $*
doskey gc=git switch $*
doskey gp=git pull $*
doskey gcp=git cherry-pick $*
doskey gf=git fetch $*
doskey gpnv=git push --no-verify $*
doskey gpom=git pull origin main
doskey gps="%~f0" :gps $*
doskey gpsnv="%~f0" :gpsnv $*

REM MARK: nav
doskey g=cd /g "%USERPROFILE%\Developer"
doskey d=cd /g "%USERPROFILE%\Developer\wuguishifu\universe"
doskey ls=dir /b $*
doskey la=dir $*

REM MARK: tooling
doskey nx=pnpm nx $*
doskey vim="%USERPROFILE%\AppData\Local\Programs\Vim\vim.exe" $*

REM MARK: env
set NX_TUI=false

REM MARK: common
doskey se=pnpm nx setup environment

goto :eof

REM MARK: functions
:gps
:gpsnv
setlocal
set "FLAGS="
if /i "%~1"==":gpsnv" set "FLAGS=--no-verify"
set "BRANCH=%~2"
if not defined BRANCH for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"
git push %FLAGS% --set-upstream origin "%BRANCH%"
exit /b
