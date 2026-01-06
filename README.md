# Discrete-Time Signal Simulator - Flutter Version

Aplikasi simulasi sinyal diskrit dengan UI yang sama persis dengan versi web.

## Features

- ✅ **Input Signal**: Expression (persamaan) atau Custom (manual)
- ✅ **Signal Functions**: d(n), u(n), r(n), exponential
- ✅ **Operations**:
  - Time Shift (y(n) = x(n-k))
  - Folding (y(n) = x(-n))
  - Scaling (y(n) = x(μn))
  - Composition (y(n) = x(f(n)))
  - Even/Odd Decomposition
  - Arithmetic (Add, Subtract, Multiply, Convolve)
- ✅ **Visualization**: Stem plots sama seperti web
- ✅ **Step-by-Step Explanation**
- ✅ **Value Tables**

## Setup

### 1. Install Flutter

Jika belum install Flutter:
```bash
# Windows (PowerShell as Admin)
winget install Flutter.Flutter

# Atau download manual dari https://flutter.dev/docs/get-started/install
```

### 2. Verify Flutter Installation
```bash
flutter doctor
```

### 3. Get Dependencies
```bash
cd discrete_signal_flutter
flutter pub get
```

### 4. Run App
```bash
# Android
flutter run

# Web
flutter run -d chrome

# Windows Desktop
flutter run -d windows
```

## Project Structure

```
lib/
├── main.dart                 # Entry point
├── theme/
│   └── app_theme.dart        # Dark theme (sama dengan web)
├── models/
│   └── signal_models.dart    # Data models
├── services/
│   ├── signal_parser.dart    # Expression parser
│   └── signal_operations.dart # Signal operations
├── providers/
│   └── signal_provider.dart  # State management
├── data/
│   └── example_problems.dart # Example problems
├── screens/
│   └── home_screen.dart      # Main screen
└── widgets/
    ├── stem_plot.dart              # Stem plot (fl_chart)
    ├── signal_input_card.dart      # Input card
    ├── operation_controls_card.dart # Controls card
    ├── explanation_card.dart       # Explanation
    ├── value_table_card.dart       # Value table
    └── quick_tips_card.dart        # Tips
```

## VS Code Setup

1. Install extensions:
   - **Dart** (dart-code.dart-code)
   - **Flutter** (dart-code.flutter)

2. Open folder `discrete_signal_flutter`

3. Press `F5` to run

## Hot Reload

Flutter memiliki hot reload otomatis:
- Tekan `r` di terminal untuk hot reload
- Tekan `R` untuk hot restart
- Save file = auto hot reload

## Build APK

```bash
flutter build apk --release
```

APK akan ada di `build/app/outputs/flutter-apk/app-release.apk`
