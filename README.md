# Tetris

A simple Tetris game built with Flutter using Riverpod for state management and SharedPreferences for saving high scores.

## Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK (included with Flutter)
- A device or emulator/simulator for testing

## Installation

1. Clone this repository:
```bash
git clone <repository-url>
cd tetris
```

2. Install dependencies:
```bash
flutter pub get
```

## Running the Project

### Run on a connected device or emulator:
```bash
flutter run
```

This will launch the app on your default device. If you have multiple devices connected, you can specify which one to use:

```bash
flutter devices  # List available devices
flutter run -d <device-id>  # Run on specific device
```

### Run on specific platforms:

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**Web:**
```bash
flutter run -d chrome
```

**macOS:**
```bash
flutter run -d macos
```

**Windows:**
```bash
flutter run -d windows
```

**Linux:**
```bash
flutter run -d linux
```
