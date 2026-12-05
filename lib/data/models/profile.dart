class Profile {
  const Profile({required this.id, this.email, this.displayName});

  final String id;
  final String? email;
  final String? displayName;

  String get label {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final mail = email?.trim();
    if (mail != null && mail.isNotEmpty) return mail.split('@').first;
    return 'Pengguna';
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      email: map['email'] as String?,
      displayName: map['display_name'] as String?,
    );
  }

  Profile copyWith({String? displayName}) {
    return Profile(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
    );
  }
}
