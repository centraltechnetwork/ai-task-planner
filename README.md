# AI Task Planner

A production-ready Flutter mobile app for intelligent task management with voice AI input, AI chat assistant, smart alarms, gamification, and cloud sync.

## Features

### Core Features
- **Voice AI Input** — Speak tasks naturally; AI parses into structured data (title, date, time, priority, category)
- **Task Management** — Full CRUD operations with local Hive storage and Firebase Firestore sync
- **Smart Alarms** — Schedule reminders with repeat, persistent, and snooze capabilities
- **AI Chat Assistant** — OpenAI-powered chat for daily planning, task prioritization, and productivity tips (works offline with dummy responses)
- **Daily Planner** — Timeline view with drag-and-drop rescheduling, auto-sorted by priority/time
- **Calendar Integration** — Monthly and weekly calendar views with task indicators
- **Gamification** — Streaks, points system, productivity scores, levels, and achievements
- **Notifications** — Smart reminders with snooze functionality

### UI/UX
- Material 3 design with clean, modern UI
- Dark and Light mode support
- Smooth animations throughout
- Bottom navigation (Home, Tasks, AI Chat, Profile)
- Onboarding screens for new users

### Architecture
- **Clean Architecture** with feature-based folder structure
- **Riverpod** state management
- **Offline-first** with local Hive storage
- Firebase Auth (Email + Google Sign-In) — runs in offline mode when not configured
- Real-time Firestore sync — disabled when Firebase is not configured

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/      # App constants, colors
│   ├── providers/      # Riverpod providers
│   ├── theme/          # Material 3 theme config
│   ├── utils/          # Date utils, task parser
│   └── widgets/        # Reusable widgets
├── features/
│   ├── auth/           # Firebase Auth screens
│   ├── tasks/          # Task CRUD screens
│   ├── voice/          # Voice input screen
│   ├── ai_chat/        # AI chat assistant
│   ├── planner/        # Daily planner timeline
│   ├── calendar/       # Calendar views
│   ├── gamification/   # Achievements & stats
│   ├── profile/        # User profile & settings
│   ├── home/           # Home dashboard
│   ├── onboarding/     # Onboarding screens
│   └── notifications/  # Notification data layer
├── models/             # Data models (Task, User, Chat, Gamification)
└── services/           # Business logic services
```

## Getting Started

### Prerequisites
- Flutter SDK 3.x+
- Dart 3.x+
- Android Studio / VS Code
- (Optional) Firebase project for cloud features

### Installation

```bash
# Clone the repository
git clone <repo-url>
cd ai_task_planner

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Firebase Setup (Optional)

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android/iOS apps to the project
3. Download config files (`google-services.json` / `GoogleService-Info.plist`)
4. Run `flutterfire configure` to set up Firebase
5. Uncomment Firebase initialization in `lib/main.dart`

### OpenAI API Setup (Optional)

To enable real AI responses, set your API key when creating the `AiService`:

```dart
final aiServiceProvider = Provider<AiService>(
  (ref) => AiService(apiKey: 'your-openai-api-key'),
);
```

Without an API key, the app uses intelligent dummy responses.

## Running Tests

```bash
flutter test
```

## Building

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release
```

## Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `hive_flutter` | Local storage |
| `firebase_core/auth` | Authentication |
| `cloud_firestore` | Cloud sync |
| `flutter_local_notifications` | Alarms & reminders |
| `speech_to_text` | Voice input |
| `table_calendar` | Calendar views |
| `percent_indicator` | Gamification UI |
| `flutter_slidable` | Swipe actions |

## License

This project is proprietary software.
