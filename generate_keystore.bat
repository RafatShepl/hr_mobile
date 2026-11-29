@echo off
REM =====================================================================
REM Anvil HR — Generate Android release keystore (Windows)
REM Run once, then fill android/key.properties with the values you used.
REM =====================================================================

setlocal

set KEYSTORE_PATH=%USERPROFILE%\anvil-release.keystore
set ALIAS=anvil
set VALIDITY=10000

if exist "%KEYSTORE_PATH%" (
    echo.
    echo [!] Keystore already exists at: %KEYSTORE_PATH%
    echo     Refusing to overwrite. Delete it first if you really want a new one.
    echo.
    exit /b 1
)

echo Generating keystore at: %KEYSTORE_PATH%
echo You'll be prompted for:
echo   - Store password (min 6 chars)
echo   - Key password (can be same as store password)
echo   - Name / org / locale info
echo.

keytool -genkey -v ^
    -keystore "%KEYSTORE_PATH%" ^
    -keyalg RSA -keysize 2048 ^
    -validity %VALIDITY% ^
    -alias %ALIAS%

if errorlevel 1 (
    echo.
    echo [X] Failed to generate keystore.
    exit /b 1
)

echo.
echo =====================================================================
echo Success. Now create android\key.properties with:
echo.
echo   storePassword=^<the password you typed^>
echo   keyPassword=^<same or different^>
echo   keyAlias=%ALIAS%
echo   storeFile=%KEYSTORE_PATH%
echo.
echo Then run: flutter build appbundle --release
echo =====================================================================

endlocal
