# Sky Survey Platform - Mobile App

A Flutter mobile application for the Sky Survey Platform. This mobile app provides the same functionality as the web UI for survey management and response collection.

## Features

- **Survey Management**
  - Create, edit, and delete surveys
  - Soft delete with restore capability
  - View survey details with questions and responses

- **Question Management**
  - Add various question types (short text, long text, email, single choice, multiple choice, file upload)
  - Configure file upload constraints (format, max size, multiple files)
  - Mark questions as required

- **Survey Response Collection**
  - Browse active surveys
  - Fill out survey responses
  - Support for all question types
  - File upload for certificate/document questions
  - Email validation

- **Response Viewing**
  - View all responses for a survey
  - Paginated response list
  - Download uploaded files

## Tech Stack

- **Framework**: Flutter 3.0+
- **Language**: Dart
- **HTTP Client**: http 1.1.0
- **File Handling**: file_picker 6.1.1, path_provider 2.1.1
- **UI Components**: Material Design 3

## Getting Started

### Prerequisites

- Flutter 3.0.0 or higher
- Dart SDK (comes with Flutter)
- Android SDK or iOS SDK (for building)
- The backend API running on `http://localhost:8000`

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Ensure the backend API is running:
```bash
cd ../simple-survey-api
python -m venv venv
source venv/Scripts/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Running the App

**For Android:**
```bash
flutter run
```

**For iOS:**
```bash
flutter run -i
```

**For Web (Chrome):**
```bash
flutter run -d chrome
```

**For Windows:**
```bash
flutter run -d windows
```

### Building

**Android APK:**
```bash
flutter build apk --release
```

**iOS IPA:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   └── survey.dart               # Data models (Survey, Question, Response, etc.)
├── services/
│   └── api_service.dart          # API communication layer
└── screens/
    ├── home_screen.dart          # Main navigation screen
    ├── survey_list_screen.dart    # List of surveys
    ├── survey_detail_screen.dart  # Survey details with questions/responses
    ├── create_survey_screen.dart  # Create new survey
    ├── add_question_screen.dart   # Add question to survey
    ├── respond_screen.dart        # Select survey to respond
    └── respond_survey_screen.dart # Fill out survey response
```

## API Integration

The app communicates with the FastAPI backend at `http://localhost:8000/api`. All endpoints use XML responses which are parsed using the `xml` package.

### Key Endpoints

- `GET /surveys` - List all surveys
- `GET /surveys/{id}` - Get survey details
- `POST /surveys` - Create survey
- `PUT /surveys/{id}` - Update survey
- `DELETE /surveys/{id}` - Delete survey
- `GET /surveys/{id}/questions` - Get survey questions
- `POST /surveys/{id}/questions` - Add question
- `GET /surveys/{id}/responses` - Get survey responses
- `POST /surveys/{id}/responses` - Submit response

## Testing

To test the application:

1. Start the backend API
2. Run the app on your device/emulator
3. Create a survey from the "Surveys" tab
4. Add questions to the survey
5. Go to the "Respond" tab to submit responses
6. View responses in the survey details

## Troubleshooting

### API Connection Issues
- Ensure the backend API is running on port 8000
- Check that your device/emulator can reach `http://localhost:8000`
- For Android emulator, use `http://10.0.2.2:8000` instead

### Build Issues
- Run `flutter clean` to clear build artifacts
- Run `flutter pub get` to refresh dependencies
- Check that you have the latest Flutter version: `flutter upgrade`

### File Upload Issues
- Ensure proper permissions are set (Android/iOS)
- Check file size constraints configured in the question

## Known Limitations

- The app requires active internet connection
- File uploads are handled directly through the API
- XML parsing might fail if the API response format changes

## Future Enhancements

- Offline support with local caching
- Push notifications for survey updates
- Advanced analytics and reporting
- Survey templates
- Question branching/conditional logic
- Dark theme support

## Contributing

Feel free to submit issues and enhancement requests.

## License

This project is part of the Sky Survey Platform.
