// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/target.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Friends keep their list color. The meeting point is always navy.
Color colorForTarget(AppState state, Target t) => t.isMeetingPoint
    ? AppColors.navy
    : FriendPalette.at(state.indexOfFriend(t.id));

/// Heading for screens that guide you to [t].
String findingTitle(Target t) =>
    t.isMeetingPoint ? 'Going to the meeting point' : 'Finding ${t.name}';

/// "22:15" style clock time for "hidden until" labels.
String clockTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
