> **Out of date.** Phases 2 to 5 below are built, using simulated data. See [README.md](README.md) for the current app.

# Party, Find Me - Development Roadmap

## Phase 1: Navigation & Structure (Current)
✅ Mockup design complete with five core interface concepts

## Phase 2: Basic Navigation (Next)
Goal: Convert static mockups into a navigable app with proper screen management.

### 2.1 Add Bottom Navigation
```dart
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getScreen(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Route'),
          BottomNavigationBarItem(icon: Icon(Icons.radar), label: 'Radar'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Venue'),
          BottomNavigationBarItem(icon: Icon(Icons.compass_calibration), label: 'Direction'),
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Proximity'),
        ],
      ),
    );
  }

  Widget _getScreen(int index) {
    return [
      RouteFinderScreen(),
      RadarScreen(),
      VenueNavigatorScreen(),
      DirectionFinderScreen(),
      ProximityFinderScreen(),
    ][index];
  }
}
```

### 2.2 Create Full-Screen Versions of Each Card
Move each card component into its own full-screen page:
- `lib/screens/route_finder_screen.dart`
- `lib/screens/radar_screen.dart`
- `lib/screens/venue_navigator_screen.dart`
- `lib/screens/direction_finder_screen.dart`
- `lib/screens/proximity_finder_screen.dart`

Each screen should:
- Take up full screen (minus navigation bar)
- Include expanded controls and information
- Have a header/title area
- Include action buttons or interactive elements

## Phase 3: State Management
Goal: Manage friend locations and app state properly.

### 3.1 Friend Model
```dart
class Friend {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distance; // meters
  final double bearing; // compass bearing in degrees
  final DateTime lastUpdated;
  final bool isNearby;

  Friend({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.bearing,
    required this.lastUpdated,
    this.isNearby = false,
  });

  factory Friend.fromJson(Map<String, dynamic> json) {
    return Friend(
      id: json['id'],
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      distance: json['distance'],
      bearing: json['bearing'],
      lastUpdated: DateTime.parse(json['last_updated']),
      isNearby: json['is_nearby'] ?? false,
    );
  }
}
```

### 3.2 Add Provider for State Management
```dart
// pubspec.yaml
dependencies:
  provider: ^6.0.0
  http: ^1.1.0

// lib/providers/friend_provider.dart
class FriendProvider extends ChangeNotifier {
  List<Friend> _friends = [];
  bool _isLoading = false;
  String? _error;

  List<Friend> get friends => _friends;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNearbyFriends() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('http://localhost:3001/api/friends/nearby'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as List;
        _friends = json.map((f) => Friend.fromJson(f)).toList();
        _error = null;
      } else {
        _error = 'Failed to fetch friends';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

## Phase 4: Backend Integration
Goal: Connect to the actual Party, Find Me API.

### 4.1 API Service Layer
```dart
// lib/services/api_service.dart
class ApiService {
  static const String baseUrl = 'http://localhost:3001/api';

  static Future<List<Friend>> getNearbyFriends() async {
    final response = await http.get(Uri.parse('$baseUrl/friends/nearby'));
    // Parse and return
  }

  static Future<Route> getRouteTo(String friendId) async {
    final response = await http.get(Uri.parse('$baseUrl/routes/$friendId'));
    // Parse and return
  }

  static Future<Venue> getVenue(String venueId) async {
    final response = await http.get(Uri.parse('$baseUrl/venues/$venueId'));
    // Parse and return
  }
}
```

### 4.2 Real-Time Updates (WebSocket)
```dart
// lib/services/websocket_service.dart
class WebSocketService {
  late WebSocketChannel _channel;

  void connect() {
    _channel = WebSocketChannel.connect(
      Uri.parse('ws://localhost:3001/ws/friends'),
    );
  }

  Stream get stream => _channel.stream;

  void disconnect() {
    _channel.sink.close();
  }
}
```

## Phase 5: Full-Screen Implementations

### Route Finder Screen
```dart
class RouteFinderScreen extends StatefulWidget {
  @override
  State<RouteFinderScreen> createState() => _RouteFinderScreenState();
}

class _RouteFinderScreenState extends State<RouteFinderScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<FriendProvider>(
      builder: (context, friendProvider, _) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Route to Friend',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Route visualization (larger version of RouteCard)
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const CustomPaint(
                    painter: RoutePainter(),
                    size: Size.infinite,
                  ),
                ),
                const SizedBox(height: 20),

                // Route details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Route Details',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Distance:'),
                            Text('${(1.2).toStringAsFixed(2)} km'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ETA:'),
                            Text('${(4).toString()} minutes'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
```

### Radar Screen
Show nearby friends with better list view and interaction options.

### Venue Navigator Screen
Integrate with actual venue data from backend.

### Direction/Proximity Finder Screens
Real-time friend direction updates, multiple friends.

## Phase 6: Advanced Features

### 6.1 Real-Time Animations
- Rotating compass needle
- Radar pulse effect
- Route animation
- Friend proximity alerts

### 6.2 User Preferences
- Toggle nearby friend alerts
- Distance threshold settings
- Update frequency preferences
- Preferred navigation mode

### 6.3 Friend Management
- Add/remove friends from radar
- Set favorite friends
- Group filtering
- Block settings

### 6.4 Settings & Profile
- Account management
- App settings
- Privacy controls
- Help & support

## Development Checklist

- [ ] Phase 2: Navigation structure complete
  - [ ] Bottom navigation bar working
  - [ ] 5 full-screen versions of each card
  - [ ] Screen transitions smooth

- [ ] Phase 3: State management added
  - [ ] Provider setup complete
  - [ ] Friend model created
  - [ ] Mock data working

- [ ] Phase 4: Backend integration
  - [ ] API service layer created
  - [ ] Connected to port 3001
  - [ ] Real friend data displaying

- [ ] Phase 5: Full implementations
  - [ ] Each screen fully functional
  - [ ] All interactive elements working
  - [ ] User can navigate the app

- [ ] Phase 6: Advanced features
  - [ ] Animations smooth and performant
  - [ ] Settings working
  - [ ] Real-time updates working

## Estimated Timeline

- **Phase 2**: 1-2 hours
- **Phase 3**: 1-2 hours
- **Phase 4**: 2-3 hours
- **Phase 5**: 4-6 hours
- **Phase 6**: 3-4 hours

**Total**: ~12-17 hours of development

## Testing Strategy

1. **Unit Tests**: Test Friend model, API service
2. **Widget Tests**: Test individual screens and components
3. **Integration Tests**: Test navigation and data flow
4. **Manual Testing**: Test on multiple devices/screen sizes

## Deployment

### Web
```bash
flutter build web
# Deploy to hosting service
```

### Mobile (iOS)
```bash
flutter build ios
# Upload to App Store
```

### Mobile (Android)
```bash
flutter build apk
# Upload to Play Store
```

### Windows/Desktop
```bash
flutter build windows
# Distribute as executable
```
