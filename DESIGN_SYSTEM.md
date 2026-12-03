# Party, Find Me - Design System

A comprehensive guide to the visual and interaction design system used throughout the Flutter application.

## Color Palette

### Primary Colors

| Name | Hex | RGB | Usage |
|------|-----|-----|-------|
| Background | `#F8F7F0` | 248, 247, 240 | Screen background, general fill |
| Card | `#FAF9F3` | 250, 249, 243 | Card and container backgrounds |
| Sage | `#A4B9A6` | 164, 185, 166 | Primary accent, interactive elements |
| Navy | `#515D79` | 81, 93, 121 | Secondary accent, contrasts |

### Secondary Colors

| Name | Hex | RGB | Usage |
|------|-----|-----|-------|
| Sage Dark | `#788F7E` | 120, 143, 126 | Hover states, emphasis |
| Beige | `#E6D5A9` | 230, 213, 169 | Tertiary accent, highlights |
| Outline | `#41433F` | 65, 67, 63 | Borders, text, icons |
| Grey | `#C7C5BA` | 199, 197, 186 | Disabled states, subtle elements |

### Usage Guidelines

- **Background**: Use for page/screen backgrounds
- **Card**: Use for panels, cards, containers
- **Outline**: Use for borders (1.5px width), primary text (dark theme)
- **Sage**: Use for:
  - Primary buttons
  - Active states
  - Radar rings
  - Location indicators
- **Navy**: Use for:
  - Secondary buttons
  - Headings
  - Active tabs
  - Compass needles
- **Beige**: Use for:
  - Tertiary actions
  - Highlights
  - Location markers
  - Venue areas
- **Sage Dark**: Use for:
  - Hover states
  - Route endpoints
  - Emphasis
- **Grey**: Use for:
  - Disabled buttons
  - Secondary text
  - Inactive states

### Color Combinations

| Element | Background | Text | Border | Hover |
|---------|-----------|------|--------|-------|
| Primary Button | Sage | Outline | Outline | Sage Dark |
| Secondary Button | Navy | White | Outline | Navy (darker) |
| Card | Card | Outline | Outline | - |
| Input | Card | Outline | Outline | Sage |
| Active Tab | Sage | White | - | Sage Dark |
| Disabled | Grey | Grey | Grey | - |

## Typography

### Font Family
- **Default**: Material 3 default (platform-appropriate)
- iOS: San Francisco
- Android: Roboto
- Web: Roboto

### Size & Weight Scale

| Level | Size | Weight | Line Height | Usage |
|-------|------|--------|-------------|-------|
| Display Large | 32 | 400 | 1.25 | Page titles |
| Display Medium | 28 | 500 | 1.3 | Section titles |
| Headline Large | 24 | 700 | 1.4 | Screen titles |
| Headline Medium | 20 | 600 | 1.5 | Card titles |
| Headline Small | 18 | 600 | 1.5 | Subsection titles |
| Title Large | 16 | 600 | 1.5 | Navigation labels |
| Title Medium | 14 | 500 | 1.57 | Menu items |
| Title Small | 12 | 500 | 1.66 | Badges |
| Body Large | 16 | 400 | 1.5 | Body text |
| Body Medium | 14 | 500 | 1.43 | Secondary text |
| Body Small | 12 | 400 | 1.33 | Supporting text |
| Label Large | 14 | 500 | 1.43 | Buttons |
| Label Medium | 12 | 500 | 1.33 | Labels |
| Label Small | 11 | 500 | 1.45 | Small labels |

## Spacing Scale

| Token | Size | Usage |
|-------|------|-------|
| XS | 4 dp | Minimal spacing |
| SM | 8 dp | Component padding |
| MD | 12 dp | Card padding, internal spacing |
| LG | 16 dp | Section spacing |
| XL | 20 dp | Page margins |
| XXL | 24 dp | Major sections |

### Examples
- Card padding: `16dp` (lg)
- Inner element margins: `8-12dp` (sm-md)
- Page margins: `20dp` (xl)
- Section dividers: `24dp` (xxl)

## Components

### Cards
```dart
Container(
  decoration: BoxDecoration(
    color: AppColors.card,
    border: Border.all(
      color: AppColors.outline,
      width: 1.5,
    ),
    borderRadius: BorderRadius.circular(17),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.12),
        blurRadius: 18,
        offset: const Offset(7, 12),
      ),
    ],
  ),
)
```

**Specifications:**
- Border radius: 17 dp
- Border width: 1.5 dp
- Border color: Outline
- Background: Card
- Shadow: Offset (7, 12), blur 18, opacity 12%

### Buttons

#### Primary Button
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.sage,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  onPressed: () {},
  child: const Text('Primary Action'),
)
```

**Specifications:**
- Background: Sage
- Text: White
- Padding: 24dp horizontal, 12dp vertical
- Border radius: 8 dp

#### Secondary Button
```dart
OutlinedButton(
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.navy,
    side: const BorderSide(color: AppColors.navy, width: 1.5),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  onPressed: () {},
  child: const Text('Secondary Action'),
)
```

**Specifications:**
- Border: Navy, 1.5 dp
- Text: Navy
- Padding: 24dp horizontal, 12dp vertical
- Border radius: 8 dp

### Input Fields
```dart
TextField(
  decoration: InputDecoration(
    filled: true,
    fillColor: AppColors.card,
    border: OutlineInputBorder(
      borderSide: const BorderSide(
        color: AppColors.outline,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(
        color: AppColors.outline,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(
        color: AppColors.sage,
        width: 2,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
  ),
)
```

**Specifications:**
- Background: Card
- Border: Outline, 1.5 dp
- Focused border: Sage, 2 dp
- Border radius: 8 dp
- Padding: 12 dp (implicit)

### Icons

| Size | Usage |
|------|-------|
| 16 | Badges, minimal icons |
| 18 | Secondary navigation |
| 20 | Primary controls, navigation items |
| 24 | Large buttons, headers |
| 28 | Prominent controls |
| 32+ | Featured elements |

**Icon Colors:**
- Primary: `AppColors.outline`
- Accent: `AppColors.navy` or `AppColors.sage`
- Disabled: `AppColors.grey`

## Layouts

### Full-Screen Card Layout
```
┌─────────────────────┐
│  [icon] Title [icon]│  ← AppBar (56 dp)
├─────────────────────┤
│                     │
│   Main Content      │  ← Scrollable
│                     │
├─────────────────────┤
│  [nav] [nav] [nav]  │  ← BottomNavigationBar (56 dp)
└─────────────────────┘
```

### Card Grid Layout
- Column or row of cards
- Padding: `xl` (20 dp) between cards and edges
- Cards: Standard dimensions with 1:1 or 16:9 aspect ratios
- Spacing: `lg` (16 dp) between cards

### Sidebar/Drawer Layout
- Width: 280-320 dp
- Navigation items: 48 dp height
- Item padding: `md` (12 dp)
- Icon size: 20 dp

## Shadows

### Card Shadow (Standard)
```dart
BoxShadow(
  color: Colors.black.withOpacity(0.12),
  blurRadius: 18,
  offset: const Offset(7, 12),
)
```

### Elevation Shadow (hover/focus)
```dart
BoxShadow(
  color: Colors.black.withOpacity(0.16),
  blurRadius: 24,
  offset: const Offset(8, 14),
)
```

### Subtle Shadow (secondary)
```dart
BoxShadow(
  color: Colors.black.withOpacity(0.08),
  blurRadius: 12,
  offset: const Offset(4, 6),
)
```

## Border Radius

| Element | Radius |
|---------|--------|
| Cards | 17 dp |
| Buttons | 8 dp |
| Input Fields | 8 dp |
| Chips | 20 dp |
| Dialogs | 12 dp |
| Small Elements | 4-6 dp |

## Animations & Transitions

### Duration Standards
- Quick feedback: 150 ms
- UI transitions: 300 ms
- Screen transitions: 500 ms
- Entrance animations: 600 ms

### Easing Curves
- Standard: `Curves.easeInOut`
- Entrance: `Curves.easeOut`
- Exit: `Curves.easeIn`
- Emphasis: `Curves.easeInOutCubic`

### Examples

```dart
// Quick feedback
AnimatedContainer(
  duration: const Duration(milliseconds: 150),
  curve: Curves.easeOut,
  // properties
)

// Screen transition
PageRouteBuilder(
  transitionDuration: const Duration(milliseconds: 500),
  pageBuilder: (context, animation, secondaryAnimation) => Page(),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    return FadeTransition(opacity: animation, child: child);
  },
)
```

## Responsive Design

### Breakpoints
| Device | Width | Example |
|--------|-------|---------|
| Mobile | < 600 dp | Phone (portrait) |
| Tablet | 600-960 dp | Tablet (portrait) |
| Large | > 960 dp | Tablet (landscape), Desktop |

### Adaptation Rules
- **Padding**: Increase by 4 dp per breakpoint
- **Font size**: Increase by 2 pt on tablet+
- **Grid columns**: Single (mobile) → Multi (tablet) → Full width (desktop)
- **Card width**: Full width (mobile) → 50% (tablet) → Fixed max (desktop)

## State Indicators

### Loading State
```dart
Center(
  child: CircularProgressIndicator(
    valueColor: AlwaysStoppedAnimation(AppColors.sage),
  ),
)
```

### Error State
```dart
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.red.withOpacity(0.1),
    border: Border.all(color: Colors.red),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text('Error: $message'),
)
```

### Empty State
```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Icon(Icons.inbox_outlined, size: 64, color: AppColors.grey),
    SizedBox(height: 16),
    Text('No items found', style: Theme.of(context).textTheme.titleMedium),
  ],
)
```

## Accessibility

### Minimum Touch Targets
- 48 × 48 dp for interactive elements
- 44 × 44 dp minimum for buttons

### Color Contrast
- Text on background: 7:1 ratio (WCAG AAA)
- Text on accent: 4.5:1 ratio minimum
- Icons: Match text color requirements

### Semantic Labels
```dart
Semantics(
  label: 'Route to friend',
  button: true,
  enabled: true,
  onTap: () {},
  child: // widget
)
```

## Best Practices

1. **Consistency**: Always use `AppColors` constants, never hardcode colors
2. **Spacing**: Use spacing scale (xs, sm, md, lg, xl, xxl)
3. **Shadows**: Use predefined shadow styles, not custom offsets
4. **Padding**: Card padding = md (12), Section padding = lg (16)
5. **Typography**: Use Material 3 text theme styles
6. **Icons**: Size 20 dp for primary, 24 for prominent
7. **Responsiveness**: Always test on mobile, tablet, desktop
8. **Animations**: Keep durations consistent (150-500 ms)
9. **Accessibility**: Minimum 48×48 dp touch targets
10. **Dark Mode**: Ensure design works if dark mode is added later

## Customization Guide

### Changing Colors
Update `lib/constants/app_colors.dart`:
```dart
class AppColors {
  static const background = Color(0xFFYOURCOLOR);
  // Update all colors
}
```

### Updating Typography
Modify Material 3 theme in `main.dart`:
```dart
textTheme: GoogleFonts.interTextTheme(
  Theme.of(context).textTheme,
),
```

### Adjusting Spacing
Update `lib/constants/app_spacing.dart` and use throughout.

### Custom Shadows
Add new shadow styles to `AppColors` class or create `AppShadows` class.
