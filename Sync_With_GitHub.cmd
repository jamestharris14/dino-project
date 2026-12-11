@echo off
setlocal
cd /d "%~dp0"
title Chimera Wild - Sync With GitHub

echo ========================================================
echo   CHIMERA WILD  -  GITHUB SYNC (jamestharris14/dino-project)
echo ========================================================
echo.

:: Stage and commit any local changes if present
git add -A
git diff --cached --quiet
if errorlevel 1 (
    echo Committing latest local changes...
    git commit -m "Update Chimera Wild (%DATE% %TIME%)"
)

echo Pushing to https://github.com/jamestharris14/dino-project.git ...
echo (If prompted on first run, click "Sign in with your browser" to authorize GitHub.)
echo.
git push -u origin main
if errorlevel 1 (
    echo.
    echo Push failed or was cancelled. Make sure you are signed into GitHub as jamestharris14.
    pause
    exit /b 1
)

echo.
echo ========================================================
echo   SUCCESS! Project is synced to GitHub:
echo   https://github.com/jamestharris14/dino-project
echo ========================================================
echo.
pause
exit /b 0
