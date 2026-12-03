> **Partly out of date.** The general Flutter commands are fine, but the file layout, API endpoints and code snippets don't match the current app. `flutter` isn't on PATH here, so use `C:\src\flutter\bin\flutter.bat`. See [README.md](README.md).

# Quick Reference - Party, Find Me Flutter

Fast lookup for common commands, patterns, and configurations.

## 📱 Flutter Commands

### Running
```bash
flutter run                    # Run on default device
flutter run -d chrome          # Run on web/Chrome
flutter run -d android         # Run on Android emulator
flutter run -d ios            # Run on iOS simulator (macOS)
flutter run -d windows        # Run on Windows
flutter run -v                # Run with verbose output
flutter run --profile         # Run in profile mode (perf testing)
flutter run --release         # Run in release mode (optimized)
flutter devices               # List available devices
```

### Development
```bash
flutter create app_name       # Create new Flutter project
flutter pub get               # Get dependencies
flutter pub upgrade           # Upgrade all dependencies
flutter pub outdated          # Check for outdated packages
flutter pub add package_name  # Add new package
flutter pub remove package    # Remove package
flutter clean                 # Clean build cache
flutter analyze               # Check code quality
flutter format lib/           # Format code
```

### Testing
```bash
flutter test                  # Run all tests
flutter test test/file.dart   # Run specific test
flutter test -v               # Run tests with verbose output
flutter drive                 # Run integration tests
```

### Building
```bash
flutter build web --release          # Build for web
flutter build apk --release          # Build Android APK
flutter build appbundle --release    # Build Android App Bundle
flutter build ios --release          # Build for iOS (macOS)
flutter build windows --release      # Build for Windows
flutter build linux --release        # Build for Linux
```

### Debugging
```bash
flutter logs                  # View app logs
flutter screenshot            # Take screenshot
flutter doctor                # Check system setup
flutter doctor -v             # Verbose system info
flutter upgrade               # Update Flutter SDK
flutter config --enable-web   # Enable web support
```

## ⌨️ Keyboard Shortcuts During `flutter run`

| Key | Action |
|-----|--------|
| `r` | Hot reload |
| `R` | Hot restart |
| `h` | Show help menu |
| `d` | Detach |
| `q` | Quit |
| `w` | Toggle widget inspector |
| `t` | Toggle tracking analytics |
| `p` | Toggle performance overlay |
| `i` | Toggle Android keyboard |
| `o` | Cycle through device orientations |
| `b` | Toggle app brightness |
| `L` | Dump layer tree to console |
| `S` | Dump accessibility tree in traversal order |
| `U` | Dump accessibility tree in inverse hit test order |
| `P` | Toggle pause on exceptions |
| `M` | Toggle platform channel logs |

## 🎨 Color Reference

### Main Palette
```dart
AppColors.background   // #F8F7F0 - Page background
AppColors.card         // #FAF9F3 - Card background
AppColors.outline      // #41433F - Borders, text
AppColors.sage         // #A4B9A6 - Primary accent
AppColors.sageDark     // #788F7E - Secondary accent
AppColors.navy         // #515D79 - Tertiary accent
AppColors.beige        // #E6D5A9 - Highlight
AppColors.grey         // #C7C5BA - Disabled state
```

### Usage Quick Map
| Element | Color | Example |
|---------|-------|---------|
| Page BG | background | Scaffold background |
| Cards | card | Container background |
| Text | outline | TextStyle color |
| Buttons | sage/navy | Button color |
| Icons | outline/navy | Icon color |
| Borders | outline | Border color |
| Disabled | grey | Inactive button |
| Accent | beige/sage | Highlights |

## 📐 Spacing Reference

```dart
AppSpacing.xs   // 4.0 dp  - Minimal spacing
AppSpacing.sm   // 8.0 dp  - Component padding
AppSpacing.md   // 12.0 dp - Card padding
AppSpacing.lg   // 16.0 dp - Section spacing
AppSpacing.xl   // 20.0 dp - Page margins
AppSpacing.xxl  // 24.0 dp - Major sections
```

## 🧩 Common Code Snippets

### Safe Consumer Pattern
```dart
Consumer<YourProvider>(
  builder: (context, provider, _) {
    if (provider.isLoading) {
      return const CircularProgressIndicator();
    }
    if (provider.error != null) {
      return Text('Error: ${provider.error}');
    }
    return YourContent(data: provider.data);
  },
)
```

### Card Component
```dart
PhoneCard(
  child: Column(
    children: [
      // Your content here
    ],
  ),
)
```

### Custom Paint
```dart
CustomPaint(
  painter: YourCustomPainter(),
  size: const Size(100, 100),
)
```

### Navigation Trigger
```dart
ElevatedButton(
  onPressed: () => context.read<YourProvider>().fetchData(),
  child: const Text('Load Data'),
)
```

### TextField
```dart
TextField(
  decoration: InputDecoration(
    filled: true,
    fillColor: AppColors.card,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    hintText: 'Enter text...',
  ),
)
```

### List View
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text(items[index].name),
      onTap: () => onItemTapped(index),
    );
  },
)
```

### State Management Setup
```dart
// In main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => FriendProvider()),
    ChangeNotifierProvider(create: (_) => RouteProvider()),
  ],
  child: MaterialApp(...),
)

// In widget
Consumer<FriendProvider>(
  builder: (context, provider, _) => /* widget */,
)
```

## 🔧 Configuration Files

### pubspec.yaml
```yaml
name: party_find_me
description: Party, Find Me Flutter app
version: 1.0.0+1
environment:
  sdk: ^3.0.0
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.0
  http: ^1.1.0
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
flutter:
  uses-material-design: true
```

### analysis_options.yaml (Recommended)
```yaml
linter:
  rules:
    - always_declare_return_types
    - avoid_empty_else
    - avoid_null_checks_in_equality_operators
    - avoid_relative_lib_imports
    - camel_case_extensions
    - camel_case_types
    - comment_references
    - constant_identifier_names
    - control_flow_in_finally
    - empty_constructor_bodies
    - implementation_imports
    - library_names
    - library_prefixes
    - non_constant_identifier_names
    - null_closures
    - prefer_adjacent_string_concatenation
    - prefer_collection_literals
    - prefer_conditional_assignment
    - prefer_const_constructors
    - prefer_empty_constructors
    - prefer_equal_for_default_values
    - prefer_final_fields
    - prefer_for_elements_to_map_fromIterable
    - prefer_foreach
    - prefer_generic_function_type_aliases
    - prefer_if_elements_to_conditional_expressions
    - prefer_if_null_to_conditional_expressions
    - prefer_if_not_null
    - prefer_int_literals
    - prefer_interpolation_to_compose_strings
    - prefer_is_empty
    - prefer_is_not_empty
    - prefer_is_not_operator
    - prefer_iterable_whereType
    - prefer_null_aware_operators
    - prefer_relative_import
    - prefer_single_quotes
    - provide_deprecation_message
    - recursive_getters
    - slash_for_doc_comments
    - sort_child_properties_last
    - sort_constructors_first
    - sort_pub_dependencies
    - sort_unnamed_constructors_first
    - type_init_formals
    - unawaited_futures
    - unnecessary_await_in_return
    - unnecessary_brace_in_string_interps
    - unnecessary_const
    - unnecessary_constructor_name
    - unnecessary_getters_setters
    - unnecessary_lambdas
    - unnecessary_new
    - unnecessary_null_aware_operators
    - unnecessary_null_in_if_null_operators
    - unnecessary_nullable_for_final_variable_declarations
    - unnecessary_overrides
    - unnecessary_parenthesis
    - unnecessary_statements
    - unnecessary_string_escapes
    - unnecessary_string_interpolations
    - unnecessary_this
    - unnecessary_to_list_in_spreads
    - unrelated_type_equality_checks
    - unsafe_html
    - use_build_context_synchronously
    - use_full_hex_values_for_flutter_colors
    - use_function_type_syntax_for_parameters
    - use_if_null_to_convert_nullability
    - use_is_even_rather_than_modulo
    - use_key_in_widget_constructors
    - use_late_for_private_fields_and_variables
    - use_rethrow_when_possible
    - use_setters_to_change_properties
    - use_string_buffers
    - use_test_throws_matchers
    - use_to_close_resource
    - void_checks
```

## 📍 File Organization (Target Structure)

```
lib/
├── constants/
│   ├── app_colors.dart
│   ├── app_spacing.dart
│   └── app_shadows.dart
├── models/
│   ├── friend.dart
│   ├── route.dart
│   └── venue.dart
├── services/
│   ├── api_service.dart
│   ├── location_service.dart
│   └── websocket_service.dart
├── providers/
│   ├── friend_provider.dart
│   └── route_provider.dart
├── widgets/
│   ├── phone_card.dart
│   └── cards/
│       ├── route_card.dart
│       ├── radar_card.dart
│       ├── venue_card.dart
│       ├── direction_card.dart
│       └── proximity_card.dart
├── painters/
│   ├── route_painter.dart
│   ├── radar_painter.dart
│   ├── venue_painter.dart
│   └── direction_painter.dart
├── screens/
│   ├── route_finder_screen.dart
│   ├── radar_screen.dart
│   ├── venue_navigator_screen.dart
│   ├── direction_finder_screen.dart
│   └── proximity_finder_screen.dart
└── main.dart
```

## 🔍 Common Patterns

### Pattern: Loading State
```dart
if (isLoading) {
  return const Center(child: CircularProgressIndicator());
} else if (error != null) {
  return Center(child: Text('Error: $error'));
} else if (data == null) {
  return const Center(child: Text('No data'));
} else {
  return ContentWidget(data: data);
}
```

### Pattern: Optional Parameter
```dart
class MyWidget extends StatelessWidget {
  final String title;
  final Color? color;

  const MyWidget({
    required this.title,
    this.color,
  });
}
```

### Pattern: Listen & Update
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    context.read<YourProvider>().fetchData();
  });
}
```

### Pattern: Form Validation
```dart
final _formKey = GlobalKey<FormState>();

Form(
  key: _formKey,
  child: Column(
    children: [
      TextFormField(
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter text';
          }
          return null;
        },
      ),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            // Process
          }
        },
        child: const Text('Submit'),
      ),
    ],
  ),
)
```

## 🎯 Design Rules Checklist

- [ ] Using `AppColors` constants (no hardcoded colors)
- [ ] Using spacing scale (xs, sm, md, lg, xl, xxl)
- [ ] Cards have 17dp border radius
- [ ] Buttons have 8dp border radius
- [ ] Text uses Material 3 theme
- [ ] Shadows use standard style
- [ ] Icons are 20dp for primary, 24dp for large
- [ ] Touch targets are 48×48dp minimum
- [ ] Padding is md (12dp) in cards
- [ ] All interactive elements labeled

## 📊 Performance Tips

### Quick Optimizations
```dart
// Use const where possible
const Icon(Icons.check)

// Use const constructors
const Padding(padding: EdgeInsets.all(16), ...)

// Minimize rebuilds
const ChildWidget()  // Won't rebuild if parent rebuilds

// Use shouldRepaint efficiently
@override
bool shouldRepaint(OldPainter old) => false;  // If nothing changes

// Use RepaintBoundary for expensive widgets
RepaintBoundary(
  child: ExpensiveWidget(),
)
```

## 🧪 Testing Template

```dart
void main() {
  group('RouteCard Tests', () {
    testWidgets('RouteCard renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RouteCard()),
        ),
      );
      
      expect(find.byType(RouteCard), findsOneWidget);
    });

    testWidgets('Route card displays route', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RouteCard()),
        ),
      );
      
      expect(find.byType(CustomPaint), findsOneWidget);
    });
  });
}
```

## 🐛 Common Issues & Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| Hot reload not working | File has syntax error | Check error message, fix code |
| Colors look different | Not using AppColors | Use AppColors constants |
| Layout breaks on rotation | No responsive sizing | Use LayoutBuilder, MediaQuery |
| Performance issue | Too many rebuilds | Add const, use RepaintBoundary |
| API connection fails | Backend not running | Start backend on port 3001 |
| Keyboard covers input | No ScrollView | Wrap in SingleChildScrollView |
| Text overflows | No constraints | Use Expanded or SizedBox |
| Icons look wrong | Wrong color/size | Check icon color and size dp |

## 📋 Pre-Commit Checklist

Before committing code:
- [ ] Code formatted: `flutter format lib/`
- [ ] No analysis errors: `flutter analyze`
- [ ] Tests pass: `flutter test`
- [ ] Colors using AppColors
- [ ] No hardcoded values
- [ ] Comments on complex logic
- [ ] Commit message clear and concise

## 🔗 Backend API Quick Reference

```dart
// Get nearby friends
GET /api/friends/nearby
// Response: List<Friend>

// Get route to friend
GET /api/routes/{friendId}
// Response: Route

// Get venue details
GET /api/venues/{venueId}
// Response: Venue

// Update user location
POST /api/location
// Body: { latitude, longitude }

// WebSocket for real-time updates
WS /ws/friends
```

## 📱 Device Testing Matrix

| Device Type | Orientation | Size |
|-------------|-------------|------|
| Phone | Portrait | 375×667 |
| Phone | Landscape | 667×375 |
| Tablet | Portrait | 600×960 |
| Tablet | Landscape | 960×600 |
| Web | Various | 320-2560 |
| Desktop | Various | 1024-3840 |

---

**Use this page for quick lookups during development.**  
**For detailed info, see the main documentation files.**
