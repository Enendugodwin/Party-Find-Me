> **Out of date.** The code was restructured differently from this plan (no Provider package; see `lib/state`). See [README.md](README.md) for the current layout.

# Flutter Implementation Guide - Party, Find Me

## Overview

This guide walks through the implementation of the Party, Find Me Flutter app, from the current mockup design to a fully functional application.

## Current Architecture

### File Organization

```
lib/
├── main.dart                 # Current: All components in one file
└── (to be organized)
```

### Component Breakdown

| Component | Type | Location |
|-----------|------|----------|
| AppColors | Class | main.dart |
| PartyFindMeApp | Widget | main.dart |
| DesignBoard | Widget | main.dart |
| PhoneCard | Widget | main.dart |
| RouteCard | Widget | main.dart |
| RoutePainter | CustomPainter | main.dart |
| RadarCard | Widget | main.dart |
| RadarPainter | CustomPainter | main.dart |
| VenueCard | Widget | main.dart |
| VenuePainter | CustomPainter | main.dart |
| DirectionCard | Widget | main.dart |
| ProximityCard | Widget | main.dart |
| DirectionPainter | CustomPainter | main.dart |

## Reorganization Plan

### Step 1: Extract Colors & Constants

**Create** `lib/constants/app_colors.dart`:
```dart
import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF8F7F0);
  static const card = Color(0xFFFAF9F3);
  static const outline = Color(0xFF41433F);
  static const sage = Color(0xFFA4B9A6);
  static const sageDark = Color(0xFF788F7E);
  static const navy = Color(0xFF515D79);
  static const beige = Color(0xFFE6D5A9);
  static const grey = Color(0xFFC7C5BA);
}
```

**Create** `lib/constants/app_spacing.dart`:
```dart
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
}
```

### Step 2: Extract Shared Widgets

**Create** `lib/widgets/phone_card.dart`:
```dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class PhoneCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const PhoneCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(11),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.outline, width: 1.5),
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(7, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
```

### Step 3: Extract Cards & Painters

**Create** `lib/widgets/cards/route_card.dart`:
**Create** `lib/widgets/cards/radar_card.dart`:
**Create** `lib/widgets/cards/venue_card.dart`:
**Create** `lib/widgets/cards/direction_card.dart`:
**Create** `lib/widgets/cards/proximity_card.dart`:

**Create** `lib/painters/route_painter.dart`:
**Create** `lib/painters/radar_painter.dart`:
**Create** `lib/painters/venue_painter.dart`:
**Create** `lib/painters/direction_painter.dart`:

### Step 4: Create Models

**Create** `lib/models/friend.dart`:
```dart
class Friend {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distance;
  final double bearing;
  final DateTime lastUpdated;

  Friend({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.bearing,
    required this.lastUpdated,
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
    );
  }
}
```

**Create** `lib/models/route.dart`:
```dart
class Route {
  final String id;
  final String friendId;
  final String friendName;
  final double distance;
  final int estimatedMinutes;
  final double progress; // 0.0 to 1.0
  final List<Location> waypoints;

  Route({
    required this.id,
    required this.friendId,
    required this.friendName,
    required this.distance,
    required this.estimatedMinutes,
    required this.progress,
    required this.waypoints,
  });
}

class Location {
  final double latitude;
  final double longitude;

  Location({required this.latitude, required this.longitude});
}
```

**Create** `lib/models/venue.dart`:
```dart
class Venue {
  final String id;
  final String name;
  final List<Floor> floors;
  final String currentFloor;

  Venue({
    required this.id,
    required this.name,
    required this.floors,
    required this.currentFloor,
  });
}

class Floor {
  final String id;
  final String name;
  final List<Area> areas;

  Floor({
    required this.id,
    required this.name,
    required this.areas,
  });
}

class Area {
  final String id;
  final String name;
  final AreaType type;

  Area({
    required this.id,
    required this.name,
    required this.type,
  });
}

enum AreaType {
  danceFloor,
  bar,
  seating,
  stage,
  restroom,
  entrance,
  other,
}
```

### Step 5: Create Services

**Create** `lib/services/api_service.dart`:
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/friend.dart';
import '../models/route.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3001/api';

  static Future<List<Friend>> getNearbyFriends() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/friends/nearby'));
      
      if (response.statusCode == 200) {
        final List<dynamic> json = jsonDecode(response.body);
        return json.map((f) => Friend.fromJson(f)).toList();
      } else {
        throw Exception('Failed to load friends');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Route> getRouteTo(String friendId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/routes/$friendId'));
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        // Parse route from JSON
        return Route(
          id: json['id'],
          friendId: friendId,
          friendName: json['friend_name'],
          distance: json['distance'].toDouble(),
          estimatedMinutes: json['estimated_minutes'],
          progress: json['progress'].toDouble(),
          waypoints: [],
        );
      } else {
        throw Exception('Failed to load route');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
```

**Create** `lib/services/location_service.dart`:
```dart
import 'dart:math' as math;

class LocationService {
  /// Calculate bearing between two points in degrees (0-360)
  /// 0° = North, 90° = East, 180° = South, 270° = West
  static double calculateBearing(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    final dLng = (endLng - startLng);
    final y = math.sin(dLng) * math.cos(endLat);
    final x = math.cos(startLat) * math.sin(endLat) -
        math.sin(startLat) * math.cos(endLat) * math.cos(dLng);
    final bearing = math.atan2(y, x);
    
    return (bearing * 180 / math.pi + 360) % 360;
  }

  /// Calculate distance between two points in meters
  static double calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        math.cos((lat2 - lat1) * p) / 2 +
        math.cos(lat1 * p) *
            math.cos(lat2 * p) *
            (1 - math.cos((lng2 - lng1) * p)) /
            2;
    
    return 12742 * math.asin(math.sqrt(a)) * 1000; // 2 * R * ... in meters
  }
}
```

### Step 6: Create Providers (State Management)

**Add to pubspec.yaml**:
```yaml
dependencies:
  provider: ^6.0.0
  http: ^1.1.0
```

**Create** `lib/providers/friend_provider.dart`:
```dart
import 'package:flutter/foundation.dart';
import '../models/friend.dart';
import '../services/api_service.dart';

class FriendProvider extends ChangeNotifier {
  List<Friend> _friends = [];
  bool _isLoading = false;
  String? _error;

  List<Friend> get friends => _friends;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchNearbyFriends() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _friends = await ApiService.getNearbyFriends();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Friend? getFriendById(String id) {
    try {
      return _friends.firstWhere((f) => f.id == id);
    } catch (e) {
      return null;
    }
  }
}
```

**Create** `lib/providers/route_provider.dart`:
```dart
import 'package:flutter/foundation.dart';
import '../models/route.dart';
import '../services/api_service.dart';

class RouteProvider extends ChangeNotifier {
  Route? _currentRoute;
  bool _isLoading = false;
  String? _error;

  Route? get currentRoute => _currentRoute;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchRouteTo(String friendId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentRoute = await ApiService.getRouteTo(friendId);
    } catch (e) {
      _error = e.toString();
      _currentRoute = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearRoute() {
    _currentRoute = null;
    notifyListeners();
  }
}
```

### Step 7: Create Screens

**Create** `lib/screens/route_finder_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/route_provider.dart';
import '../widgets/phone_card.dart';
import '../painters/route_painter.dart';
import '../constants/app_colors.dart';

class RouteFinderScreen extends StatelessWidget {
  const RouteFinderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Route to Friend'),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.outline,
            elevation: 0,
          ),
          body: routeProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : routeProvider.error != null
                  ? Center(child: Text('Error: ${routeProvider.error}'))
                  : routeProvider.currentRoute == null
                      ? const Center(child: Text('No route found'))
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              PhoneCard(
                                child: SizedBox(
                                  height: 250,
                                  child: CustomPaint(
                                    painter: RoutePainter(),
                                    size: Size.infinite,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildRouteDetails(context, routeProvider),
                            ],
                          ),
                        ),
        );
      },
    );
  }

  Widget _buildRouteDetails(BuildContext context, RouteProvider provider) {
    final route = provider.currentRoute!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Route to ${route.friendName}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _routeDetail('Distance', '${route.distance.toStringAsFixed(2)} km'),
            _routeDetail('ETA', '${route.estimatedMinutes} minutes'),
            _routeDetail(
              'Progress',
              '${(route.progress * 100).toStringAsFixed(0)}%',
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: route.progress,
              minHeight: 8,
              backgroundColor: AppColors.grey,
              valueColor: const AlwaysStoppedAnimation(AppColors.sage),
            ),
          ],
        ),
      ),
    );
  }

  Widget _routeDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
```

**Create similar screens for**:
- `lib/screens/radar_screen.dart`
- `lib/screens/venue_navigator_screen.dart`
- `lib/screens/direction_finder_screen.dart`
- `lib/screens/proximity_finder_screen.dart`

### Step 8: Create Navigation

**Create** `lib/main.dart` (refactored):
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants/app_colors.dart';
import 'providers/friend_provider.dart';
import 'providers/route_provider.dart';
import 'screens/route_finder_screen.dart';
import 'screens/radar_screen.dart';
import 'screens/venue_navigator_screen.dart';
import 'screens/direction_finder_screen.dart';
import 'screens/proximity_finder_screen.dart';

void main() {
  runApp(const PartyFindMeApp());
}

class PartyFindMeApp extends StatelessWidget {
  const PartyFindMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FriendProvider()),
        ChangeNotifierProvider(create: (_) => RouteProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Party, Find Me',
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.background,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.outline,
            elevation: 0,
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    RouteFinderScreen(),
    RadarScreen(),
    VenueNavigatorScreen(),
    DirectionFinderScreen(),
    ProximityFinderScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.navy,
        unselectedItemColor: AppColors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.route),
            label: 'Route',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.radar),
            label: 'Radar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Venue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.compass_calibration),
            label: 'Direction',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Proximity',
          ),
        ],
      ),
    );
  }
}
```

## Implementation Roadmap

### Week 1
- [ ] Extract and reorganize code into separate files
- [ ] Create all model classes
- [ ] Set up constants and spacing

### Week 2
- [ ] Implement services (API, Location)
- [ ] Set up state management with Provider
- [ ] Create basic screens without full functionality

### Week 3
- [ ] Implement full screens with real data
- [ ] Add backend integration
- [ ] Test API connections

### Week 4
- [ ] Polish UI/UX
- [ ] Add animations
- [ ] Performance optimization
- [ ] Testing and bug fixes

## Common Patterns

### Loading State Pattern
```dart
if (provider.isLoading) {
  return const Center(child: CircularProgressIndicator());
} else if (provider.error != null) {
  return Center(child: Text('Error: ${provider.error}'));
} else if (provider.data == null) {
  return const Center(child: Text('No data'));
} else {
  return YourContentWidget();
}
```

### Listen & Update Pattern
```dart
WidgetsBinding.instance.addPostFrameCallback((_) {
  context.read<YourProvider>().fetchData();
});
```

### Responsive Layout Pattern
```dart
LayoutBuilder(
  builder: (context, constraints) {
    final isMobile = constraints.maxWidth < 600;
    return isMobile ? MobileLayout() : DesktopLayout();
  },
)
```

## Testing Checklist

- [ ] All screens navigate correctly
- [ ] API calls return expected data
- [ ] Error states display properly
- [ ] Loading states work
- [ ] No crashes on device rotation
- [ ] Responsive on different screen sizes
- [ ] Performance acceptable (60 fps)
