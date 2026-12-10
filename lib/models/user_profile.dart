class UserProfile {
  String name;
  String email;
  String phone;

  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
  });

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  /// Baris kontak di halaman Profil. Kalau nomor HP belum diisi,
  /// tampil placeholder seperti di desain.
  String get contactLine =>
      '$email · ${phone.trim().isEmpty ? '08xxxxxxxxxx' : phone.trim()}';
}

/// Data pengguna contoh. Nanti diganti data asli dari API.
final UserProfile userProfile = UserProfile(
  name: 'Geo Rasendria',
  email: 'Gee@gmail.com',
);