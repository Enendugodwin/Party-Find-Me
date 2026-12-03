> **Out of date.** This describes the static concept cards, which are still viewable from "View design concepts" on the welcome screen. See [README.md](README.md) for the working screens.

# Party, Find Me - Mockup Reference

This document describes the five core interface concepts shown in the mockup and how they're implemented in the Flutter code.

## Overview

The mockup displays five floating mobile interface cards arranged on a desktop canvas. Each card represents a complete screen in the final application with specific functionality for finding friends in crowds.

```
┌─────────────────────────────────────────┐
│                                         │
│              Route Finder               │  (top center)
│          (Route to a friend)            │
│                                         │
│  Radar              Venue Navigator     │  (middle row)
│ (Compass            (Venue layout       │
│  view)              & navigation)       │
│                                         │
│  Direction Finder   Proximity Finder    │  (bottom row)
│ (Simple arrow)      (Larger arrow)      │
│                                         │
└─────────────────────────────────────────┘
```

## 1. Route Finder Card

### Purpose
Show a live route between the user and a selected friend, with progress tracking and distance/ETA information.

### Visual Elements
- **Top icons**: Bookmark (sage dark), Premium badge (outline)
- **Main visualization**: Animated Bézier curve path with start/end points
- **Progress bar**: 8 segments showing ~50% completion
- **Bottom indicator**: Current location circle

### Implementation
```dart
class RouteCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Column(
          children: [
            // Top icons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.bookmark, color: AppColors.sageDark),
                Icon(Icons.workspace_premium_outlined),
              ],
            ),
            
            // Route visualization
            Expanded(
              child: CustomPaint(
                painter: RoutePainter(),
              ),
            ),
            
            // Progress bar (8 segments, 4 filled)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(8, (index) => 
                Container(
                  decoration: BoxDecoration(
                    color: index < 4 ? AppColors.navy : AppColors.background,
                    border: Border.all(color: AppColors.grey),
                  ),
                ),
              ),
            ),
            
            // Location indicator
            Icon(Icons.circle_outlined, size: 17),
          ],
        ),
      ),
    );
  }
}
```

### Key Data
- **Distance**: Will come from API
- **ETA**: Calculated from route distance and average walking speed
- **Progress**: Real-time tracking from user location
- **Waypoints**: Route waypoints for complex paths

### Next Implementation
Full-screen Route Finder Screen should show:
- Large route visualization
- Detailed route information (distance, ETA, alternative routes)
- Friend profile information
- Real-time location updates
- Turn-by-turn directions (if detailed route available)

---

## 2. Radar Card

### Purpose
Display nearby friends and their relative directions using a compass-like interface, similar to a radar scope.

### Visual Elements
- **Compass ring**: Large sage-colored circle (radar ring)
- **Inner circle**: Subtle outline marking radar area
- **North arrow**: Navy arrow pointing upward (compass north)
- **Direction pointer**: Sage dark arrow indicating primary friend
- **Status dots**: Colored circles showing friend locations
  - Sage dot (left)
  - Beige dots (right and bottom)

### Implementation
```dart
class RadarCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Menu icon
            Align(
              alignment: Alignment.topLeft,
              child: Icon(Icons.menu, color: AppColors.grey),
            ),
            
            // Compass direction label
            Text('N', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            
            // Radar visualization
            Expanded(
              child: CustomPaint(
                painter: RadarPainter(),
              ),
            ),
            
            // Status dots (2 friends shown)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statusDot(AppColors.sage),
                _statusDot(AppColors.navy),
              ],
            ),
            
            // Navigation icon
            Align(
              alignment: Alignment.bottomLeft,
              child: Icon(Icons.navigation_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Radar Painter Details
```dart
class RadarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.43;
    
    // Draw radar ring (thick sage circle)
    canvas.drawCircle(center, radius,
      Paint()..color = AppColors.sage..strokeWidth = 5);
    
    // Draw inner outline
    canvas.drawCircle(center, radius - 5,
      Paint()..color = AppColors.outline..strokeWidth = 1);
    
    // Draw north arrow (navy)
    // Draw direction pointer (sage dark)
    // Draw friend dots (sage, beige)
  }
}
```

### Key Data
- **Friend locations**: Relative to user (bearing and distance)
- **Friend count**: Number of nearby friends
- **Friend status**: Online, offline, or unreachable
- **Compass bearing**: Current device heading

### Next Implementation
Full-screen Radar Screen should show:
- List of nearby friends with names and distances
- Friend status indicators (online, in venue, etc.)
- Touch to select/navigate to friend
- Filter options (friends only, all contacts, etc.)
- Real-time position updates
- Compass calibration option

---

## 3. Venue Navigator Card

### Purpose
Display indoor venue layout and navigation, showing multiple floors/sections in an isometric 3D perspective.

### Visual Elements
- **Large sage area**: Main venue floor
- **Beige top surface**: Elevated section or stage
- **Navy middle block**: Bar or secondary area
- **Outline borders**: Clear definition between sections
- **Icons**: Filter (top-left), Location search (bottom-left)

### Implementation
```dart
class VenueCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Stack(
        children: [
          // Filter button
          Positioned(
            top: 13,
            left: 12,
            child: Icon(Icons.tune, color: AppColors.navy),
          ),
          
          // Venue visualization
          Positioned.fill(
            top: 40,
            bottom: 55,
            child: CustomPaint(
              painter: VenuePainter(),
            ),
          ),
          
          // Location search button
          Positioned(
            bottom: 12,
            left: 12,
            child: Icon(Icons.location_searching, color: AppColors.navy),
          ),
        ],
      ),
    );
  }
}
```

### Venue Painter Details
Creates isometric 3D effect with multiple overlapping paths:
- Large venue structure (sage fill)
- Platform/floor (sage fill)
- Top surfaces (beige highlight)
- Secondary block (navy for contrast)
- Outline edges for definition

```dart
class VenuePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw main structure (trapezoid for perspective)
    // Draw platform section
    // Draw elevated section (beige)
    // Draw secondary area (navy)
    // Draw all outlines (1.2 width, outline color)
  }
}
```

### Key Data
- **Venue layout**: Multiple floors/sections
- **Areas**: Dance floor, bar, seating, etc.
- **Friend locations**: Plotted on venue map
- **Exit points**: Emergency routes
- **POI (Points of Interest)**: Bathrooms, bar, DJ booth, etc.

### Next Implementation
Full-screen Venue Navigator should show:
- Detailed floor plan with labels
- User location on map
- Friend locations on map
- Tap to select destinations
- Floor switcher (if multi-level)
- POI information (tap for details)
- Turn-by-turn navigation within venue
- Crowd density indicators

---

## 4. Direction Finder Card

### Purpose
Minimalist compass showing the direction to a nearby friend with a simple arrow indicator.

### Visual Elements
- **Circular outline**: Border defining the compass
- **Directional arrow**: Sage dark colored arrow pointing to friend
- **Arrow outline**: Black stroke for definition
- **Compact display**: Minimal, focused interface

### Implementation
```dart
class DirectionCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Center(
        child: CustomPaint(
          size: const Size(65, 65),
          painter: DirectionPainter(AppColors.sageDark),
        ),
      ),
    );
  }
}
```

### Direction Painter Details
```dart
class DirectionPainter extends CustomPainter {
  final Color color; // Arrow fill color
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.48;
    
    // Draw circle outline
    canvas.drawCircle(center, radius,
      Paint()..color = AppColors.outline..strokeWidth = 1.5);
    
    // Draw directional arrow
    final arrow = Path()
      ..moveTo(center.dx, center.dy - radius * 0.58)  // Top point
      ..lineTo(center.dx + radius * 0.37, center.dy + radius * 0.48)  // Right
      ..lineTo(center.dx, center.dy + radius * 0.25)  // Center
      ..lineTo(center.dx - radius * 0.37, center.dy + radius * 0.48)  // Left
      ..close();
    
    canvas.drawPath(arrow, Paint()..color = color);
    canvas.drawPath(arrow, Paint()..color = AppColors.outline..strokeWidth = 1.2);
  }
}
```

### Key Data
- **Friend direction**: Bearing in degrees (0-360)
- **Distance**: How far away the friend is
- **Update frequency**: Real-time as device rotates
- **Accuracy**: GPS/compass accuracy indicator

### Next Implementation
Full-screen Direction Finder should show:
- Larger compass with degree markings
- Multiple friends (arrows in different colors)
- Distance to each friend
- Rotation animation as device rotates
- Tap to select friend and navigate
- Lock compass to north option
- Heading calibration

---

## 5. Proximity Finder Card

### Purpose
Precise nearby-device discovery for pinpointing a specific friend's exact location, displayed with a larger interface than Direction Finder.

### Visual Elements
- **Menu icon**: Top-left hamburger menu
- **Larger arrow**: Beige colored directional arrow (larger than Direction Finder)
- **Circular frame**: Compass circle for reference
- **Crop controls**: Bottom-left crop icon for precision adjustment
- **Scale**: Bigger overall layout for detail work

### Implementation
```dart
class ProximityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Stack(
        children: [
          // Menu icon
          Positioned(
            top: 12,
            left: 12,
            child: Icon(Icons.menu, size: 19, color: AppColors.grey),
          ),
          
          // Direction arrow (larger)
          Center(
            child: CustomPaint(
              size: const Size(100, 100),
              painter: DirectionPainter(AppColors.beige),
            ),
          ),
          
          // Crop/precision icon
          Positioned(
            bottom: 12,
            left: 12,
            child: Icon(Icons.crop_free, size: 20, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
```

### Key Data
- **Friend proximity**: Very close proximity detection
- **Exact bearing**: High precision direction
- **Exact distance**: Meter-level accuracy
- **Signal strength**: BLE or proximity sensor data
- **Device type**: What device is being detected

### Next Implementation
Full-screen Proximity Finder should show:
- Signal strength meter
- Precise distance (down to meters)
- BLE scanning status
- Friend identification (when within range)
- Arrival notifications
- Precision mode settings
- Scan history
- Pairing/connection status

---

## Layout Positioning

The mockup uses proportional positioning based on screen width. Here's the positioning system:

```dart
// Positioning formula: position = width * multiplier
// Size formula: size = width * multiplier

RouteCard:
  left: width * 0.413   (41.3% from left)
  top: width * 0.083    (8.3% from top)
  width: width * 0.175  (17.5% of screen)
  height: width * 0.342 (34.2% of screen)

RadarCard:
  left: width * 0.203
  top: width * 0.476
  width: width * 0.179
  height: width * 0.342

VenueCard:
  left: width * 0.619
  top: width * 0.476
  width: width * 0.179
  height: width * 0.342

DirectionCard:
  left: width * 0.291
  top: width * 0.870
  width: width * 0.180
  height: width * 0.325

ProximityCard:
  left: width * 0.529
  top: width * 0.870
  width: width * 0.180
  height: width * 0.325
```

## Running the Mockup

### View in Flutter
```bash
cd party_find_me_flutter
flutter run -d chrome
```

This displays all five cards in their current static positions.

### Interact with Cards
- Currently: Static display (no interaction)
- Future: Tap card to navigate to full screen
- Future: Mock data updates for testing
- Future: Animations for route changes

---

## Design Principles Applied

### 1. Minimalism
- Clean lines and simple shapes
- Generous whitespace
- Minimal text and labels
- Focus on essential information

### 2. Color Harmony
- Limited palette (sage, navy, beige)
- Consistent color meanings
- High contrast for readability
- Accessible color combinations

### 3. Responsive Layout
- Proportional sizing based on screen width
- Maintains aspect ratios on different devices
- Card shadows provide depth
- Border radius for friendliness

### 4. Visual Hierarchy
- Card-based organization
- Clear primary/secondary elements
- Icons for quick recognition
- Typography weight for emphasis

### 5. Functional Design
- Each card solves a specific problem
- Related information grouped together
- Clear call-to-action elements
- Status indicators for state

---

## Mockup to Full App Journey

### Phase 1 ✅ (Current)
Mockup design with five card concepts displayed statically.

### Phase 2
Convert cards to full-screen implementations with navigation.

### Phase 3
Add state management and mock data providers.

### Phase 4
Integrate with backend API on port 3001.

### Phase 5
Add real-time features (WebSocket, location updates).

### Phase 6
Polish, optimize, and prepare for production.

---

## Developer Notes

### Custom Painting
Each card uses `CustomPaint` with custom `CustomPainter` classes for precise control:
- More performant than complex widget trees
- Allows for smooth animations
- Exact control over positioning and sizing
- Good for data visualization

### Color Constants
All colors defined in `AppColors` class:
- Centralized color management
- Easy to adjust theme
- Consistent across app
- Facilitates dark mode support

### Responsive Design
Uses `LayoutBuilder` to adapt to screen dimensions:
- Desktop: Shows all five cards in grid
- Mobile: Could show cards vertically or as tabs
- Tablet: Adaptive layout

### Future Refactoring
Current code structure (all in one file) should be refactored into:
- Separate painter files
- Separate widget files
- Constants file
- Services file
- Screens folder

See `IMPLEMENTATION_GUIDE.md` for detailed refactoring steps.
