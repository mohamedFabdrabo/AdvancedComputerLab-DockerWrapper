@echo off
REM Setup the Advanced Computer Lab backend and frontend repositories.
REM Run this script from the AdvancedComputerLab-Docker directory.

if not defined GIT_HOME (
  where git >nul 2>&1
  if errorlevel 1 (
    echo Error: git is not installed. Please install git first.
    exit /b 1
  )
)

set "SCRIPT_DIR=%~dp0"
set "PARENT_DIR=%~dp0.."
set "PARENT_DIR=%PARENT_DIR:~0,-1%"

cd /d "%PARENT_DIR%"

if exist "AdvancedComputerLab-backend" (
  echo AdvancedComputerLab-backend already exists, skipping clone.
) else (
  echo Cloning https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend ...
  git clone https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend AdvancedComputerLab-backend
)

if exist "AdvancedComputerLab-Frontend" (
  echo AdvancedComputerLab-Frontend already exists, skipping clone.
) else (
  echo Cloning https://github.com/alieldab3/AdvancedComputerLab-Frontend ...
  git clone https://github.com/alieldab3/AdvancedComputerLab-Frontend AdvancedComputerLab-Frontend
)

echo.
echo Repositories are available as sibling folders to AdvancedComputerLab-Docker.
echo Next steps:

echo   cd %~dp0
echo   cp .env.example .env
echo   start.bat
