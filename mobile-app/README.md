# Translation Earbuds Mobile App

Flutter-based mobile application for real-time translation earbuds.

## Features
- Real-time speech translation
- Bluetooth earbud connectivity
- Multi-language support
- Translation history
- Voice customization
- Dark mode
- Offline mode

## Tech Stack
- **Framework**: Flutter 3.16+
- **State Management**: Riverpod
- **Bluetooth**: flutter_blue_plus
- **Audio**: flutter_sound, just_audio
- **Storage**: Hive (local), SharedPreferences
- **HTTP**: Dio
- **WebSocket**: socket_io_client
- **UI**: Material Design 3

## Project Structure
```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── network/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── translation/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── bluetooth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── history/
│   └── settings/
└── shared/
    ├── widgets/
    └── models/
```

## Setup

### Prerequisites
- Flutter SDK 3.16+
- Dart 3.2+
- Android Studio / Xcode
- Android SDK 21+ / iOS 13+

### Installation
```bash
cd mobile-app
flutter pub get
flutter run
```

### Environment Configuration
Create `.env` file:
```
API_BASE_URL=https://api.translationearbuds.com
WS_URL=wss://api.translationearbuds.com/ws
GOOGLE_TRANSLATE_API_KEY=your_key_here
```

## Build

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Testing
```bash
flutter test
flutter test --coverage
```

## Key Dependencies
```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  flutter_blue_plus: ^1.31.0
  flutter_sound: ^9.2.13
  dio: ^5.4.0
  socket_io_client: ^2.0.3
  hive: ^2.2.3
  shared_preferences: ^2.2.2
  permission_handler: ^11.1.0
  just_audio: ^0.9.36
```
