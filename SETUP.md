# Flutter Setup Guide - Party, Find Me

## Prerequisites

### System Requirements
- **Windows**: Windows 10 or newer
- **macOS**: macOS 10.14 or newer
- **Linux**: Ubuntu 18.04 or newer

### Required Software
- Git
- A code editor (VS Code, Android Studio, or IntelliJ)

## Installation Steps

### 1. Install Flutter

#### Windows

**Option A: Direct Download**
1. Download Flutter SDK from [flutter.dev/docs/get-started/install/windows](https://flutter.dev/docs/get-started/install/windows)
2. Extract to `C:\flutter` (or your preferred location)
3. Add `C:\flutter\bin` to PATH:
   - Open System Properties → Environment Variables
   - Click "New" under System Variables
   - Variable name: `PATH`
   - Add: `C:\flutter\bin`
4. Restart PowerShell/terminal

**Option B: Using Chocolatey**
```powershell
choco install flutter
```

#### macOS

**Option A: Using Homebrew**
```bash
brew install flutter
```

**Option B: Direct Download**
1. Download Flutter SDK from [flutter.dev/docs/get-started/install/macos](https://flutter.dev/docs/get-started/install/macos)
2. Extract to `~/development/flutter`
3. Add to `~/.zshrc` or `~/.bash_profile`:
   ```bash
   export PATH="$PATH:$HOME/development/flutter/bin"
   ```
4. Restart terminal

#### Linux (Ubuntu/Debian)

```bash
# Download
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.0.0-stable.tar.xz

# Extract
tar xf flutter_linux_3.0.0-stable.tar.xz

# Add to PATH
export PATH="$PATH:$PWD/flutter/bin"

# Add permanently to ~/.bashrc
echo 'export PATH="$PATH:$PWD/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

### 2. Verify Installation

```bash
flutter --version
dart --version
```

Should output version numbers without errors.

### 3. Install Dependencies

```bash
flutter doctor
```

This will check for missing dependencies. Follow instructions to install any missing components.

### 4. Set Up IDE

#### VS Code

1. Install Flutter extension: `Flutter` by Dart Code
2. Install Dart extension: `Dart` by Dart Code
3. Restart VS Code
4. Open command palette (`Ctrl+Shift+P` or `Cmd+Shift+P`)
5. Run `Flutter: Change Device Target`

#### Android Studio / IntelliJ

1. Go to Settings → Plugins
2. Search and install "Flutter" and "Dart" plugins
3. Restart IDE
4. Create new Flutter project or open existing

### 5. Set Up Emulator / Device

#### Android (Windows/macOS/Linux)

**Using Android Emulator:**
```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_name>

# Or create new one in Android Studio
# Tools → AVD Manager → Create Virtual Device
```

**Using Physical Device:**
1. Enable Developer Mode: Settings → About → tap Build Number 7 times
2. Enable USB Debugging: Settings → Developer Options → USB Debugging
3. Connect via USB
4. Run `flutter devices` to verify connection

#### iOS (macOS only)

**Using iOS Simulator:**
```bash
open -a Simulator
```

**Using Physical Device:**
1. Connect iPhone via USB
2. Trust the computer
3. Run `flutter devices` to verify

#### Web (All Platforms)

```bash
flutter config --enable-web
flutter devices  # Should show "Chrome" or "Web"
```

#### Windows (Windows only)

Windows support is enabled by default.

## Project Setup

### 1. Clone or Extract Project

```bash
cd C:\Users\user\kiroapp
ls party_find_me_flutter
```

### 2. Get Dependencies

```bash
cd party_find_me_flutter
flutter pub get
```

This downloads all packages listed in `pubspec.yaml`.

### 3. Run Application

#### On Web
```bash
flutter run -d chrome
```

#### On Android
```bash
flutter run -d android
```

#### On iOS (macOS only)
```bash
flutter run -d ios
```

#### On Windows
```bash
flutter run -d windows
```

#### On Linux
```bash
flutter run -d linux
```

#### Let Flutter Choose Device
```bash
flutter run
# Or
flutter run -d all  # Run on all connected devices
```

### 4. Hot Reload

While running (`flutter run`):
- **Hot Reload**: `r` - Rebuild app without losing state
- **Hot Restart**: `R` - Restart app, clear state
- **Quit**: `q` - Stop the app

## Building for Release

### Web
```bash
flutter build web --release
# Output in: build/web/
```

### Android
```bash
flutter build apk --release
# Output: build/app/outputs/apk/release/app-release.apk

# Or for app bundle (Play Store)
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS (macOS only)
```bash
flutter build ios --release
# Output: build/ios/iphoneos/
```

### Windows
```bash
flutter build windows --release
# Output: build/windows/runner/Release/
```

### Linux
```bash
flutter build linux --release
# Output: build/linux/release/bundle/
```

## Troubleshooting

### Issue: "Flutter not found"

**Solution:**
```bash
# Check PATH
echo $PATH  # macOS/Linux
echo %PATH%  # Windows

# Verify Flutter location
which flutter  # macOS/Linux
where flutter  # Windows

# Add to PATH if needed (see Installation section)
```

### Issue: "No devices found"

**Solution:**
```bash
# List devices
flutter devices

# For Web:
flutter config --enable-web

# For Android:
flutter emulators --launch <name>

# For iOS (macOS):
open -a Simulator
```

### Issue: "Package not found" error

**Solution:**
```bash
flutter pub get
flutter pub upgrade
flutter clean && flutter pub get
```

### Issue: Build fails

**Solution:**
```bash
# Clean build
flutter clean

# Get packages
flutter pub get

# Run again
flutter run
```

### Issue: Gradle/Pod errors (Android/iOS)

**Solution:**
```bash
# For Android
cd android
gradlew clean  # or ./gradlew clean on macOS/Linux
cd ..
flutter clean && flutter pub get && flutter run

# For iOS (macOS)
cd ios
rm -rf Pods Podfile.lock
cd ..
flutter clean && flutter pub get && flutter run
```

### Issue: Can't connect to localhost:3001 (Backend)

**Solution:**
1. Ensure backend is running: `node path/to/backend.js`
2. Check if port 3001 is in use: `netstat -ano | findstr :3001`
3. For Web: Check CORS settings on backend
4. For Device: Use device IP instead of localhost
   ```dart
   // In lib/services/api_service.dart
   static const String baseUrl = 'http://192.168.1.100:3001/api';  // Replace with device IP
   ```

## Running Tests

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

### Widget Tests (Specific)
```bash
flutter test test/widgets/phone_card_test.dart
```

## Development Tips

### Useful Commands

| Command | Purpose |
|---------|---------|
| `flutter run` | Run app on default device |
| `flutter run -d <device>` | Run on specific device |
| `flutter devices` | List connected devices |
| `flutter pub get` | Get dependencies |
| `flutter pub upgrade` | Upgrade dependencies |
| `flutter clean` | Clean build cache |
| `flutter analyze` | Check for issues |
| `flutter format lib/` | Format code |
| `flutter doctor` | Check system setup |
| `flutter logs` | View app logs |

### Keyboard Shortcuts in `flutter run`

| Key | Action |
|-----|--------|
| `r` | Hot reload |
| `R` | Hot restart |
| `h` | Help |
| `d` | Detach |
| `q` | Quit |
| `w` | Toggle widget inspector |
| `p` | Toggle performance overlay |
| `i` | Toggle Android keyboard |
| `o` | Toggle platform |

### Code Formatting
```bash
flutter format lib/
flutter format test/
```

### Linting
```bash
flutter analyze
```

### Performance Profiling
```bash
flutter run --profile
# Then use DevTools (opens automatically)
```

## IDE Setup

### VS Code Extensions
- Flutter
- Dart
- Dart Data Class Generator
- Better Comments
- Code Runner

### Android Studio Plugins
- Flutter
- Dart
- Material Theme UI

## Setting Up Backend Connection

### 1. Update API URL

Edit `lib/services/api_service.dart`:

```dart
class ApiService {
  static const String baseUrl = 'http://localhost:3001/api';
  // For running on device, use local IP:
  // static const String baseUrl = 'http://192.168.1.100:3001/api';
}
```

### 2. Test Connection

Add to your screen:
```dart
ElevatedButton(
  onPressed: () async {
    try {
      final friends = await ApiService.getNearbyFriends();
      print('Got ${friends.length} friends');
    } catch (e) {
      print('Error: $e');
    }
  },
  child: const Text('Test API'),
)
```

### 3. Ensure Backend is Running

```bash
cd C:\Users\user\kiroapp
node backend.js  # or wherever backend is
```

Backend should be running on `http://localhost:3001`.

## Next Steps

1. **Run the app**: `flutter run -d chrome`
2. **Explore the mockup**: Click through the interface
3. **Check the code**: Review `lib/main.dart`
4. **Read documentation**: Check `README.md`, `IMPLEMENTATION_GUIDE.md`
5. **Start implementing**: Follow `NEXT_STEPS.md`

## Common Workflows

### Local Development
```bash
# Terminal 1: Backend
cd path/to/backend
node server.js

# Terminal 2: Flutter
cd party_find_me_flutter
flutter run -d chrome
```

### Building for Production
```bash
flutter clean
flutter pub get
flutter build web --release
# Deploy build/web/ to web server
```

### Adding New Dependencies
```bash
flutter pub add package_name
flutter pub get
```

### Updating Dependencies
```bash
flutter pub upgrade
flutter pub outdated  # Check for updates
```

## Resources

- [Flutter Official Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Material Design 3](https://m3.material.io/)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)
- [StackOverflow tagged 'flutter'](https://stackoverflow.com/questions/tagged/flutter)

## Getting Help

### Debug Logs
```bash
flutter logs
```

### Verbose Output
```bash
flutter run -v
```

### Specific Error Investigation
```bash
flutter run -d chrome --verbose 2>&1 | grep -i error
```

### Report Issue
1. Run `flutter doctor -v`
2. Run `flutter run -v` and capture output
3. Describe what you did and what went wrong
4. Share on [Flutter GitHub Issues](https://github.com/flutter/flutter/issues)
