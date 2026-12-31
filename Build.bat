@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1

set "MODE=%~1"
call :build
set "RESULT=%ERRORLEVEL%"
popd
if "%~1"=="" pause
exit /b %RESULT%

:build
if defined MODE goto :check_mode
echo Select build mode:
echo   [1] debug    - compile and deploy to a mod folder
echo   [2] release  - compile and package BSA and ZIP
echo   [3] swf      - interface only, no deployment
choice /c 123 /n /m "Enter choice [1/2/3]: "
if errorlevel 4 exit /b 1
if errorlevel 3 (set "MODE=swf") else if errorlevel 2 (set "MODE=release") else (set "MODE=debug")

:check_mode
if /i "%MODE%"=="swf" (
    set "MODE=swf"
    goto :configure
)
if /i "%MODE%"=="debug" (
    set "MODE=debug"
) else if /i "%MODE%"=="release" (
    set "MODE=release"
) else (
    echo Usage: Build.bat [debug^|release^|swf]
    exit /b 1
)

if exist ".env" call :load_paths
if not defined SkyrimSE_PATH call :find_game
if not defined SkyrimSE_PATH set /p "SkyrimSE_PATH=Enter your Skyrim SE installation path: "
if not defined SkyrimSE_PATH exit /b 1
set "SkyrimSE_PATH=%SkyrimSE_PATH:"=%"
if not exist "%SkyrimSE_PATH%\SkyrimSE.exe" (
    echo ERROR: SkyrimSE.exe not found in "%SkyrimSE_PATH%"
    exit /b 1
)
if "%MODE%"=="release" goto :configure
if defined MOD_DEBUG_PATH (
    set "MOD_DEBUG_PATH=%MOD_DEBUG_PATH:"=%"
    goto :configure
)

:ask_mod_folder
set /p "MOD_DEBUG_PATH=Mod folder (Enter for dist): "
if not defined MOD_DEBUG_PATH goto :configure
set "MOD_DEBUG_PATH=%MOD_DEBUG_PATH:"=%"
if not exist "%MOD_DEBUG_PATH%\" (
    echo ERROR: Mod folder "%MOD_DEBUG_PATH%" does not exist.
    set "MOD_DEBUG_PATH="
    goto :ask_mod_folder
)

:configure
cmake --preset %MODE% || exit /b 1
cmake --build --preset %MODE% || exit /b 1
if "%MODE%"=="swf" echo Interface: build\swf\interface\
if "%MODE%"=="debug" (
    if defined MOD_DEBUG_PATH (echo Deployed to "%MOD_DEBUG_PATH%") else (echo Deployed to dist\)
)
if "%MODE%"=="release" (
    echo Archive: build\release\SkyUI_SE.bsa
    echo Package: dist\SkyUI_SE-^<version^>.zip
)
exit /b 0

:load_paths
rem CMake emits UTF-8. Change code page before cmd parses the FOR loop.
for /f "tokens=2 delims=:" %%C in ('chcp') do set "ORIGINAL_CP=%%C"
chcp 65001 >nul
for /f "delims=" %%L in ('cmake -P cmake/BuildPaths.cmake') do set "%%L"
if defined ORIGINAL_CP chcp %ORIGINAL_CP% >nul
exit /b 0

:find_game
for %%R in (
    "HKLM\SOFTWARE\WOW6432Node\Valve\Steam"
    "HKLM\SOFTWARE\Valve\Steam"
) do (
    for /f "tokens=2,*" %%A in ('reg query %%R /v InstallPath 2^>nul') do set "STEAM_PATH=%%B"
)
if not defined STEAM_PATH exit /b 0
set "CANDIDATE=%STEAM_PATH%\steamapps\common\Skyrim Special Edition"
if exist "%CANDIDATE%\SkyrimSE.exe" goto :confirm
set "VDF=%STEAM_PATH%\steamapps\libraryfolders.vdf"
if not exist "%VDF%" exit /b 0

rem Keep the whole quoted library path, including spaces.
for /f "usebackq tokens=1,*" %%A in ("%VDF%") do (
    if "%%~A"=="path" (
        set "CANDIDATE=%%~B\steamapps\common\Skyrim Special Edition"
        if exist "%%~B\steamapps\common\Skyrim Special Edition\SkyrimSE.exe" goto :confirm
    )
)
exit /b 0

:confirm
set "CANDIDATE=%CANDIDATE:\\=\%"
echo Found Skyrim SE at "%CANDIDATE%"
set /p "USE_FOUND=Use this path? [Y/n] "
if /i not "%USE_FOUND%"=="n" set "SkyrimSE_PATH=%CANDIDATE%"
exit /b 0
