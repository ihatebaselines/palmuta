@echo off
setlocal
set "engine=%~dp0..\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" (
    echo Deschide project.godot in Godot 4.7.2 si apasa F5.
    pause
    exit /b 1
)
if "%PALMUTA_TEST%"=="1" (
    "%engine%" --headless --path "%~dp0." --quit-after 4
) else (
    "%engine%" --path "%~dp0."
)
