# WiFi Password Finder BD 🇧🇩

**Your WiFi, Your Network, Your Control.**

A Flutter app for managing WiFi networks you own or have permission to use: scanning, saved password management, QR codes, router info, speed tests, and network diagnostics.

## Features

- WiFi scanner (Android; iOS has platform limits)
- Current network and saved network views
- Local password manager with PIN lock and secure storage
- WiFi QR code generator and scanner
- Router information and admin shortcuts/guides
- Speed test with history
- Network analyzer and troubleshooting
- Password generator and strength checker
- Bangla/English UI and dark/light themes

## Important limitations

- WiFi scanning cannot reveal passwords.
- iOS does not provide public APIs for nearby WiFi scanning or saved WiFi passwords.
- Android saved WiFi passwords are restricted by OS version and permissions.
- Router admin credentials cannot be extracted automatically.
- This app does not collect or upload WiFi credentials.

## Tech stack

- Flutter 3.50.4 / Dart 3.14.4
- Material UI (`material_ui`)
- `wifi_scan`, `network_info_plus`, `permission_handler`
- `mobile_scanner`, `qr_flutter`, `gal`, `share_plus`
- `flutter_secure_storage`, `shared_preferences`
- `url_launcher`, `crypto`, `intl`

## Setup

```bash
flutter pub get
flutter run
```

Build Android debug APK:

```bash
flutter build apk --debug
```

## Permissions

The app requests permissions only when needed:

- Location: WiFi scan/current network details
- Camera: QR code scanning
- Photos: saving generated QR images
- Internet: speed tests and router admin links

## Privacy

Saved passwords are stored locally using `flutter_secure_storage`. Speed history and settings are stored in local preferences. No WiFi credentials are sent to a remote server in this MVP.
