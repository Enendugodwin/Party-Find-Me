enum NoticeKind {
  nearby,
  leftVenue,
  backInVenue,
  meetingArrival,
  message,
  sharing
}

/// A short in-app alert, shown as a snack bar.
class AppNotice {
  const AppNotice(this.kind, this.text);

  final NoticeKind kind;
  final String text;

  @override
  String toString() => 'AppNotice($kind, $text)';
}
