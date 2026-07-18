class AppUser {
  final String name;
  final String mobile;
  final String email;
  final String? avatarInitials;

  AppUser({
    required this.name,
    required this.mobile,
    this.email = '',
    this.avatarInitials,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  AppUser copyWith({String? name, String? mobile, String? email}) => AppUser(
        name: name ?? this.name,
        mobile: mobile ?? this.mobile,
        email: email ?? this.email,
      );
}
