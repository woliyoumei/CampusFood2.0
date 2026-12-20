@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

set "NODE_EXE="
where node >nul 2>nul
if %errorlevel%==0 set "NODE_EXE=node"

if not defined NODE_EXE if exist "D:\Benke_Huawei\DevEco Studio\tools\node\node.exe" set "NODE_EXE=D:\Benke_Huawei\DevEco Studio\tools\node\node.exe"
if not defined NODE_EXE if exist "C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe" set "NODE_EXE=C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe"
if not defined NODE_EXE if exist "%LOCALAPPDATA%\Huawei\DevEco Studio\tools\node\node.exe" set "NODE_EXE=%LOCALAPPDATA%\Huawei\DevEco Studio\tools\node\node.exe"

if not defined NODE_EXE goto nonode

echo Using Node: %NODE_EXE%
echo Starting Mishi V8.0 server...
echo.
"%NODE_EXE%" "%~dp0server\server.js"
echo.
echo Server stopped.
pause
endlocal
exit /b 0

:nonode
echo Node.js was not found.
echo Install Node.js or add DevEco Studio's tools\node\node.exe to PATH.
pause
endlocal
exit /b 1