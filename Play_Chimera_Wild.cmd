@echo off
setlocal
title Chimera Wild - Godot 4.7+ / 4.8 Launcher

set "engine="
set "PROJ_DIR=%~dp0"

:: 1. Check PATH first
for /f "delims=" %%G in ('where godot 2^>nul') do if not defined engine set "engine=%%G"
if defined engine if exist "%engine%" goto check_import

:: 2. Auto-search common Windows folders (and auto-extract Godot_v4*win64*.zip if still zipped in Downloads/Desktop)
set "PS_FIND=$ErrorActionPreference='SilentlyContinue'; $p=$env:PROJ_DIR.TrimEnd('\'); $dl=(New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path; $roots=@($p,(Split-Path $p -Parent),$dl,(Join-Path $env:USERPROFILE 'Downloads'),[Environment]::GetFolderPath('Desktop'),(Join-Path $env:USERPROFILE 'Desktop'),'C:\Program Files',(Join-Path $env:LOCALAPPDATA 'Programs'),(Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages')) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique; foreach($r in $roots[0..([Math]::Min(5,$roots.Count-1))]){ foreach($z in (Get-ChildItem -LiteralPath $r -Filter 'Godot_v4*win64*.zip' -File)){ $base=$z.Name -replace '\.zip$',''; if($base -notlike '*.exe'){$base+='.exe'}; if(-not (Test-Path -LiteralPath (Join-Path $z.DirectoryName $base))){ Expand-Archive -LiteralPath $z.FullName -DestinationPath $z.DirectoryName -Force } } }; $cands=foreach($r in $roots){ Get-ChildItem -LiteralPath $r -Filter 'Godot*4*.exe' -File; foreach($d in (Get-ChildItem -LiteralPath $r -Directory)){ Get-ChildItem -LiteralPath $d.FullName -Filter 'Godot*4*.exe' -File; foreach($d2 in (Get-ChildItem -LiteralPath $d.FullName -Directory)){ Get-ChildItem -LiteralPath $d2.FullName -Filter 'Godot*4*.exe' -File } } }; $best=$cands | Where-Object { $_.Name -notlike '*console*' } | Sort-Object @{Expression={ $m=[regex]::Match($_.Name,'4\.(\d+)(?:\.(\d+))?'); if($m.Success){ [version]('4.'+$m.Groups[1].Value+'.'+(if($m.Groups[2].Success){$m.Groups[2].Value}else{'0'})) } else { [version]'4.0.0' } };Descending=$true}, @{Expression={$_.LastWriteTime};Descending=$true} | Select-Object -First 1; if($best){ Write-Output $best.FullName }"

for /f "usebackq delims=" %%F in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression $env:PS_FIND"`) do if not defined engine set "engine=%%F"
if defined engine if exist "%engine%" goto check_import

echo Could not automatically locate Godot 4.7 or 4.8+ on this PC.
echo Download Godot 4.8 or 4.7+ (Standard 64-bit) from https://godotengine.org/download
echo into your Downloads or Desktop folder, or open project.godot directly in Godot and press F5.
pause
exit /b 1

:check_import
echo Using Godot engine: "%engine%"
if /i "%~1"=="--detect-only" exit /b 0
if exist "%~dp0.godot\imported" goto launch
echo Importing Chimera Wild 3D dinosaur and homestead assets (first-time setup on this PC)...
start "" /wait "%engine%" --headless --editor --path "%~dp0." --import
if errorlevel 1 goto failed

:launch
start "" "%engine%" --path "%~dp0."
exit /b 0

:failed
echo Asset import failed. Open project.godot in the Godot 4.7+ / 4.8 editor to inspect output.
pause
exit /b 1
