@echo off
echo Sky Survey Mobile - Flutter Setup
echo ==================================
echo.

echo Checking Flutter installation...
flutter --version
if errorlevel 1 (
    echo Error: Flutter is not installed or not in PATH
    echo Please install Flutter from https://flutter.dev/docs/get-started/install
    exit /b 1
)

echo.
echo Installing dependencies...
call flutter pub get
if errorlevel 1 (
    echo Error: Failed to get dependencies
    exit /b 1
)

echo.
echo Setup complete!
echo.
echo To run the app:
echo   flutter run                 (Android/iOS)
echo   flutter run -d chrome       (Web)
echo   flutter run -d windows      (Windows)
echo.
echo Make sure the backend API is running on http://localhost:8000
echo.
pause
