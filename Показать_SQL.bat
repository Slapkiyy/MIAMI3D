@echo off
chcp 65001 >nul
dotnet "%~dp0MiamiDrive3D.dll" --show-db
echo.
pause