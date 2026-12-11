@echo off
setlocal
title Chimera Wild - Godot 4.7 Launcher

set "engine="

:: 1. Check PATH first
for /f "delims=" %%G in ('where godot 2^>nul') do set "engine=%%G"
if defined engine if exist "%engine%" goto check_import

:: 2. Auto-search common Windows folders (Downloads, Desktop, Program Files, AppData, or sibling folders)
for /f "delims=" %%F in ('powershell -NoProfile -Command "$roots = @($PSScriptRoot, (Split-Path $PSScriptRoot -Parent), \"$env:USERPROFILE\Downloads\", \"$env:USERPROFILE\Desktop\", 'C:\Program Files', \"$env:LOCALAPPDATA\Programs\"); foreach ($r in $roots) { if (Test-Path $r) { $m = Get-ChildItem -Path $r -Filter 'Godot_v4*win64.exe' -Recurse -Depth 2 -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike '*console*' } | Sort-Object FullName -Descending | Select-Object -First 1; if (-not $m) { $m = Get-ChildItem -Path $r -Filter 'Godot*4*.exe' -Recurse -Depth 2 -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1 }; if ($m) { Write-Output $m.FullName; break } } }"') do set "engine=%%F"
if defined engine if exist "%engine%" goto check_import

echo Could not automatically locate Godot 4.7 on this PC.
echo Download Godot 4.7 (Standard 64-bit) from https://godotengine.org/download
echo into your Downloads or Desktop folder, or open project.godot directly in Godot 4.7 and press F5.
pause
exit /b 1

:check_import
if exist "%~dp0.godot\imported" goto launch
echo Importing Chimera Wild 3D dinosaur and homestead assets (first-time setup on this PC)...
start "" /wait "%engine%" --headless --editor --path "%~dp0." --import
if errorlevel 1 goto failed

:launch
start "" "%engine%" --path "%~dp0."
exit /b 0

:failed
echo Asset import failed. Open project.godot in the Godot 4.7 editor to inspect output.
pause
exit /b 1
