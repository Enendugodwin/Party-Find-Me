import '../models/chat_message.dart';
import '../models/friend.dart';
import '../models/geo_point.dart';
import '../models/group.dart';
import '../models/meeting_point.dart';
import '../models/venue.dart';

/// Thrown when a join code is well formed but no group uses it.
class GroupNotFoundException implements Exception {
  const GroupNotFoundException(this.code);

  final String code;

  @override
  String toString() => 'No group found with code $code';
}

/// The app's only data dependency.
///
/// [SimulatedFriendRepository] implements this today. To use the Node backend
/// (port 3001), write an `HttpFriendRepository` that calls the REST API and
/// pass it to `PartyFindMeApp(repository: ...)` in `main.dart`. No screen code
/// needs to change.
abstract class FriendRepository {
  /// Creates a new group owned by [userName].
  Future<Group> createGroup({required String userName});

  /// Joins an existing group. Throws [GroupNotFoundException] for unknown codes.
  Future<Group> joinGroup({required String code, required String userName});

  /// Re-enters a group saved before a page reload. Throws
  /// [GroupNotFoundException] if the group no longer exists.
  Future<Group> restoreGroup(Group saved, {required String userName});

  /// The venue the group is at.
  Future<Venue> loadVenue(String groupCode);

  /// Live friend positions for a group. Emits the current list on listen and
  /// again on every update.
  Stream<List<Friend>> watchFriends(String groupCode);

  /// The group's shared meeting point. Emits the current value on listen.
  Stream<MeetingPoint?> watchMeetingPoint(String groupCode);

  /// Sets or (with null) clears the meeting point for everyone.
  Future<void> setMeetingPoint(String groupCode, MeetingPoint? point);

  /// The group's messages, oldest first. Emits the full list on every change.
  Stream<List<ChatMessage>> watchMessages(String groupCode);

  /// Sends [text] to one friend ([toId]) or, when null, the whole group.
  Future<void> sendMessage(
    String groupCode, {
    required String fromName,
    required String text,
    String? toId,
  });

  /// Removes a member. Only the group owner may call this.
  Future<void> removeMember(String groupCode, String memberId);

  /// Tells the group whether the user's location is visible.
  Future<void> setSharing(String groupCode, {required bool sharing});

  /// Reports the user's position. Not called while sharing is paused.
  Future<void> updateMyLocation(String groupCode, GeoPoint position);

  /// Releases timers and connections.
  void dispose();
}
