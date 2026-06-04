AI Translation Earbuds — Flutter frontend

Run:

1. Ensure backend is running at http://localhost:8000
2. From this folder run:

```bash
flutter pub get
flutter run
```

Notes and next steps:
- Grant microphone and Bluetooth permissions for Android/iOS
Platform permissions (Android/iOS):

Android (add to `android/app/src/main/AndroidManifest.xml`):

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
```

iOS (add to `ios/Runner/Info.plist`):

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Used for real-time translation</string>
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Required to connect to earbuds</string>
```
- The `AudioService` includes placeholders; for low-latency streaming you'll need a native plugin to stream PCM to Dart or use platform channels
- Configure backend WebSocket endpoint in `TranslationProvider`
- Implement secure production build and background audio handling
