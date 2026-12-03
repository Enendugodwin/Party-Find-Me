class Group {
  const Group({
    required this.code,
    required this.name,
    required this.isOwner,
  });

  /// Six-character join code, e.g. `PARTY1`.
  final String code;
  final String name;

  /// True when the current user created the group.
  final bool isOwner;

  Map<String, Object?> toJson() =>
      {'code': code, 'name': name, 'isOwner': isOwner};

  static Group? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['code'];
    final name = json['name'];
    if (code is! String || name is! String) return null;
    if (JoinCode.validate(code) != null) return null;
    return Group(code: code, name: name, isOwner: json['isOwner'] == true);
  }
}

/// Join-code rules shared by the UI and the repository.
class JoinCode {
  static const length = 6;

  /// Letters and digits, minus the look-alikes I, O and 0.
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ123456789';

  static String normalize(String raw) => raw.trim().toUpperCase();

  /// Returns an error message, or null when [raw] is well formed.
  static String? validate(String raw) {
    final code = normalize(raw);
    if (code.isEmpty) return 'Enter the 6-character group code';
    if (code.length != length) return 'Codes are exactly 6 characters';
    for (final ch in code.split('')) {
      if (!alphabet.contains(ch)) return 'Codes use letters and digits only';
    }
    return null;
  }
}
