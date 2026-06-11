#!/bin/bash

echo "Sky Survey Mobile - Flutter Setup"
echo "=================================="
echo

echo "Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo "Error: Flutter is not installed or not in PATH"
    echo "Please install Flutter from https://flutter.dev/docs/get-started/install"
    exit 1
fi

flutter --version

echo
echo "Installing dependencies..."
flutter pub get
if [ $? -ne 0 ]; then
    echo "Error: Failed to get dependencies"
    exit 1
fi

echo
echo "Setup complete!"
echo
echo "To run the app:"
echo "  flutter run                 (Android/iOS)"
echo "  flutter run -d chrome       (Web)"
echo "  flutter run -d linux        (Linux)"
echo "  flutter run -d macos        (macOS)"
echo
echo "Make sure the backend API is running on http://localhost:8000"
echo
