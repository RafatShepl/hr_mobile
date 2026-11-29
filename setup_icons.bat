@echo off
REM =====================================================================
REM Anvil HR — Generate app icons + native splash screens
REM Run once after cloning the repo, and whenever the logo changes.
REM =====================================================================

setlocal

echo.
echo [1/3] flutter pub get...
call flutter pub get
if errorlevel 1 ( echo [X] pub get failed & exit /b 1 )

echo.
echo [2/3] Generating launcher icons (Android + iOS + Web + Desktop)...
call dart run flutter_launcher_icons
if errorlevel 1 ( echo [X] launcher icons failed & exit /b 1 )

echo.
echo [3/3] Generating native splash screens (Android + iOS)...
call dart run flutter_native_splash:create
if errorlevel 1 ( echo [X] splash generation failed & exit /b 1 )

echo.
echo ============================================================
echo  [OK] All icons and splash screens generated.
echo  Next: flutter build appbundle --release
echo ============================================================

endlocal
