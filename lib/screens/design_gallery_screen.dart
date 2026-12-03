// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../painters/direction_painter.dart';
import '../painters/radar_painter.dart';
import '../painters/route_painter.dart';
import '../painters/venue_painter.dart';
import '../theme/app_colors.dart';
import '../widgets/phone_card.dart';

/// The original static five-card concept board, kept as a design reference.
class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design concepts'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.outline,
      ),
      body: const DesignBoard(),
    );
  }
}

class DesignBoard extends StatelessWidget {
  const DesignBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: width,
                height: width * 1.285,
                child: Stack(
                  children: [
                    Positioned(
                      left: width * 0.413,
                      top: width * 0.083,
                      width: width * 0.175,
                      height: width * 0.342,
                      child: const RouteCard(),
                    ),
                    Positioned(
                      left: width * 0.203,
                      top: width * 0.476,
                      width: width * 0.179,
                      height: width * 0.342,
                      child: const RadarCard(),
                    ),
                    Positioned(
                      left: width * 0.619,
                      top: width * 0.476,
                      width: width * 0.179,
                      height: width * 0.342,
                      child: const VenueCard(),
                    ),
                    Positioned(
                      left: width * 0.291,
                      top: width * 0.870,
                      width: width * 0.180,
                      height: width * 0.325,
                      child: const DirectionCard(),
                    ),
                    Positioned(
                      left: width * 0.529,
                      top: width * 0.870,
                      width: width * 0.180,
                      height: width * 0.325,
                      child: const ProximityCard(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class RouteCard extends StatelessWidget {
  const RouteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.bookmark, color: AppColors.sageDark, size: 25),
                Icon(Icons.workspace_premium_outlined,
                    color: AppColors.outline, size: 25),
              ],
            ),
            const Expanded(
              child: CustomPaint(
                painter: RoutePainter(),
                size: Size.infinite,
              ),
            ),
            FittedBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  8,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 10,
                    height: 15,
                    decoration: BoxDecoration(
                      color: index < 4 ? AppColors.navy : AppColors.background,
                      border: Border.all(color: AppColors.grey),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: Icon(Icons.circle_outlined,
                  size: 17, color: AppColors.outline),
            ),
          ],
        ),
      ),
    );
  }
}

class RadarCard extends StatelessWidget {
  const RadarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.topLeft,
              child: Icon(Icons.menu, size: 21, color: AppColors.grey),
            ),
            const Spacer(),
            const Text(
              'N',
              style: TextStyle(
                color: AppColors.outline,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            const Expanded(
              flex: 5,
              child: CustomPaint(
                painter: RadarPainter(),
                size: Size.infinite,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statusDot(AppColors.sage),
                _statusDot(AppColors.navy),
              ],
            ),
            const Spacer(),
            const Align(
              alignment: Alignment.bottomLeft,
              child: Icon(Icons.navigation_outlined,
                  color: AppColors.outline, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusDot(Color color) {
    return Container(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outline, width: 1.5),
      ),
    );
  }
}

class VenueCard extends StatelessWidget {
  const VenueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneCard(
      child: Stack(
        children: [
          Positioned(
            top: 13,
            left: 12,
            child: Icon(Icons.tune, color: AppColors.navy, size: 20),
          ),
          Positioned.fill(
            top: 40,
            bottom: 55,
            child: CustomPaint(painter: VenuePainter()),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            child:
                Icon(Icons.location_searching, color: AppColors.navy, size: 20),
          ),
        ],
      ),
    );
  }
}

class DirectionCard extends StatelessWidget {
  const DirectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneCard(
      child: Center(
        child: CustomPaint(
          size: Size(65, 65),
          painter: DirectionPainter(AppColors.sageDark),
        ),
      ),
    );
  }
}

class ProximityCard extends StatelessWidget {
  const ProximityCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhoneCard(
      child: Stack(
        children: [
          Positioned(
            top: 12,
            left: 12,
            child: Icon(Icons.menu, size: 19, color: AppColors.grey),
          ),
          Center(
            child: CustomPaint(
              size: Size(100, 100),
              painter: DirectionPainter(AppColors.beige),
            ),
          ),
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
