// ignore: deprecated_member_use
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
  static const clay = Color(0xFFC98B7B);
  static const lavender = Color(0xFF9C8FBF);

  /// Your own pin on maps: dark, so it never looks like a friend.
  static const you = outline;
}

/// Colors assigned to friends by their position in the friend list. Hues are
/// far apart (green, blue, sand, terracotta, violet) so dots are easy to tell
/// apart.
class FriendPalette {
  static const colors = <Color>[
    AppColors.sage,
    AppColors.navy,
    AppColors.beige,
    AppColors.clay,
    AppColors.lavender,
  ];

  static Color at(int index) => colors[index % colors.length];
}
