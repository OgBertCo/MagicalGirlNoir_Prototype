@echo off
setlocal
rem Run this Godot project from its own folder, including paths with spaces.
set "engine="
for %%G in (Godot_v4.7.2-stable_mono_win64.exe Godot_v4.7.2-stable_win64.exe godot.exe) do (
    if not defined engine if not "%%~$PATH:G"=="" set "engine=%%~$PATH:G"
)
if not defined engine (
    echo Open project.godot in Godot 4.7 and press F5 to play Magical Girl Noir.
    pause
    exit /b 1
)
if not exist "%~dp0.godot\global_script_class_cache.cfg" (
    "%engine%" --headless --path "%~dp0." --import
    if errorlevel 1 exit /b 1
)
"%engine%" --path "%~dp0." %*
