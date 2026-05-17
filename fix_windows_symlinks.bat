@echo off
echo Fixing Flutter Windows symlinks issue...
echo.

:: Navigate to project root
cd /d "%~dp0"

:: Delete broken symlinks folder
if exist "windows\flutter\ephemeral\.plugin_symlinks" (
    echo Deleting broken plugin_symlinks...
    rd /s /q "windows\flutter\ephemeral\.plugin_symlinks"
    echo Done.
) else (
    echo No broken symlinks found.
)

:: Clean Flutter build cache
echo.
echo Running flutter clean...
flutter clean

:: Re-fetch packages
echo.
echo Running flutter pub get...
flutter pub get

echo.
echo ✅ Fix complete! You can now run the app.
pause
