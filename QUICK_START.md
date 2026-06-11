# Sky Survey Mobile - Quick Start Guide

## Prerequisites

Before getting started, ensure you have:

1. **Flutter SDK** - Download from [flutter.dev](https://flutter.dev)
   - Version 3.0.0 or higher
   - Run `flutter doctor` to verify installation

2. **Dart SDK** - Comes with Flutter
   - No separate installation needed

3. **Development Environment** - One of the following:
   - Android Studio + Android SDK (for Android)
   - Xcode + iOS SDK (for iOS)
   - Visual Studio Code (for any platform)

4. **Backend API** - Hosted on Render at `https://survey-api-luh9.onrender.com`
   - See `../simple-survey-api/README.md` for details

## Installation Steps

### 1. Get Flutter
```bash
# macOS/Linux using Homebrew
brew install flutter

# Or download from flutter.dev and add to PATH
```

### 2. Set Up Development Environment
```bash
# Configure Flutter for your platform
flutter config --enable-android
flutter config --enable-ios
flutter config --enable-web
flutter config --enable-windows
flutter config --enable-linux
flutter config --enable-macos
```

### 3. Clone Project
```bash
cd ~/Projects
git clone <repository-url>
cd simple-survey-mobile
```

### 4. Install Dependencies
```bash
# Windows
setup.bat

# macOS/Linux
chmod +x setup.sh
./setup.sh

# Or manually
flutter pub get
```

## Running the App

### For Mobile Development (Android/iOS)

**Android Emulator:**
```bash
flutter emulators --launch Pixel_4_API_30
flutter run
```

**iOS Simulator:**
```bash
open -a Simulator
flutter run
```

**Physical Device:**
```bash
# Connect device, then:
flutter devices  # Verify device is connected
flutter run
```

### For Web (Chrome)
```bash
flutter run -d chrome
```

### For Desktop (Windows/macOS/Linux)
```bash
flutter run -d windows
flutter run -d macos
flutter run -d linux
```

## First Time Setup Checklist

- [ ] Flutter installed and `flutter doctor` shows no issues
- [ ] Backend API running on `http://localhost:8000`
- [ ] Device/emulator is set up
- [ ] Dependencies installed with `flutter pub get`
- [ ] App runs successfully with `flutter run`

## API Configuration

The app is hardcoded to connect to `http://localhost:8000`. To change this:

1. Open `lib/services/api_service.dart`
2. Change the `baseUrl` constant:
   ```dart
   static const String baseUrl = 'http://your-api-url:8000/api';
   ```

**Note:** For Android emulator, use `http://10.0.2.2:8000` instead of `localhost:8000`

## Project Structure

```
simple-survey-mobile/
├── lib/
│   ├── main.dart                  # App entry point
│   ├── models/
│   │   └── survey.dart            # Data models
│   ├── services/
│   │   └── api_service.dart       # API client
│   └── screens/
│       ├── home_screen.dart
│       ├── survey_list_screen.dart
│       ├── survey_detail_screen.dart
│       ├── create_survey_screen.dart
│       ├── add_question_screen.dart
│       ├── respond_screen.dart
│       └── respond_survey_screen.dart
├── pubspec.yaml                   # Dependencies
├── android/                       # Android build config
├── ios/                          # iOS build config
├── web/                          # Web build config
└── windows/                      # Windows build config
```

## Common Commands

```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Run with debug output
flutter run -v

# Build for production
flutter build apk --release        # Android
flutter build ios --release        # iOS
flutter build web --release        # Web
flutter build windows --release    # Windows
flutter build linux --release      # Linux
flutter build macos --release      # macOS

# Clean project
flutter clean

# Run tests
flutter test

# Format code
dart format .

# Analyze code
flutter analyze
```

## Troubleshooting

### Issue: "Unable to connect to API"
**Solution:**
- Ensure backend is running: `http://localhost:8000`
- For Android emulator, use: `http://10.0.2.2:8000`
- Check `lib/services/api_service.dart` for baseUrl setting

### Issue: "Flutter not found"
**Solution:**
- Add Flutter to PATH: `export PATH="$PATH:$(pwd)/flutter/bin"`
- Verify: `flutter --version`

### Issue: "No devices found"
**Solution:**
- Connect Android device via USB and enable USB debugging
- For emulator: `flutter emulators --launch <emulator_name>`
- For web: `flutter run -d chrome`

### Issue: "CocoaPods/Gradle build failed"
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

## Features to Test

1. **Survey Management**
   - ✅ Create a new survey
   - ✅ Edit survey name/description
   - ✅ Delete survey (soft & hard delete)
   - ✅ Restore deleted survey

2. **Question Management**
   - ✅ Add questions (all types)
   - ✅ Add options for choice questions
   - ✅ Configure file upload settings
   - ✅ Delete questions

3. **Response Collection**
   - ✅ Fill out survey with different question types
   - ✅ Upload files
   - ✅ View responses
   - ✅ Validate required fields

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Material Design Guidelines](https://material.io/design)
- [HTTP Package Documentation](https://pub.dev/packages/http)

## Support

For issues or questions:
1. Check the [Flutter troubleshooting guide](https://flutter.dev/docs/testing/troubleshooting)
2. Review `README.md` for detailed information
3. Check backend API logs if API issues occur
4. Use `flutter doctor -v` for detailed diagnostics

---

Happy coding! 🚀
