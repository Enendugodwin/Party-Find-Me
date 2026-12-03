// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/screens/design_gallery_screen.dart';

void main() {
  testWidgets('design board renders all five cards', (tester) async {
    tester.view.physicalSize = const Size(1600, 2100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DesignBoard())),
    );

    expect(find.byType(RouteCard), findsOneWidget);
    expect(find.byType(RadarCard), findsOneWidget);
    expect(find.byType(VenueCard), findsOneWidget);
    expect(find.byType(DirectionCard), findsOneWidget);
    expect(find.byType(ProximityCard), findsOneWidget);
  });
}
