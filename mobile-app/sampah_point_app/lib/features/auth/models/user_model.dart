class User {
  final String id;
  final String uid;
  final String name;
  final String email;
  final String address;
  final int points;

  // 🎮 Sistem Gamifikasi
  final int xp;
  final String level;
  final int progress;
  final String nextLevel;
  final int xpNeeded;

  // 🏅 Daftar Badge
  final List<Map<String, dynamic>> earnedBadges;

  User({
    required this.id,
    required this.uid,
    required this.name,
    required this.email,
    required this.address,
    required this.points,
    required this.xp,
    required this.level,
    required this.progress,
    required this.nextLevel,
    required this.xpNeeded,
    required this.earnedBadges,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Cari badge dengan ID terbesar
    List<Map<String, dynamic>> badges = [];
    if (json['earned_badges'] != null) {
      badges = List<Map<String, dynamic>>.from(json['earned_badges']);
    }

    return User(
      id: json['id']?.toString() ?? '',
      uid: json['uid'] ?? '',
      name: json['nama'] ?? 'Pengguna',
      email: json['email'] ?? '',
      address: json['alamat'] ?? '',
      points: json['poin'] ?? 0,
      xp: json['xp'] ?? 0,
      level: json['level'] ?? 'Belum ada level',
      progress: json['progress'] ?? 0,
      nextLevel: json['next_level'] ?? '-',
      xpNeeded: json['xp_needed'] ?? 0,
      earnedBadges: badges,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'nama': name,
      'email': email,
      'alamat': address,
      'poin': points,
      'xp': xp,
      'level': level,
      'progress': progress,
      'next_level': nextLevel,
      'xp_needed': xpNeeded,
      'earned_badges': earnedBadges,
    };
  }

  User copyWith({
    String? uid,
    String? name,
    String? email,
    String? address,
    int? points,
    int? xp,
    String? level,
    int? progress,
    String? nextLevel,
    int? xpNeeded,
    List<Map<String, dynamic>>? earnedBadges,
  }) {
    return User(
      id: id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      address: address ?? this.address,
      points: points ?? this.points,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      progress: progress ?? this.progress,
      nextLevel: nextLevel ?? this.nextLevel,
      xpNeeded: xpNeeded ?? this.xpNeeded,
      earnedBadges: earnedBadges ?? this.earnedBadges,
    );
  }

  // 🏅 Tambahan helper untuk badge terbaru
  Map<String, dynamic>? get latestBadge {
    if (earnedBadges.isEmpty) return null;
    earnedBadges.sort((a, b) => a['id'].compareTo(b['id']));
    return earnedBadges.last;
  }
}




// Model untuk riwayat penukaran poin
class RiwayatPenukaranPoin {
  final String id;
  final int poinDitukar;
  final String status;
  final String tanggal;

  RiwayatPenukaranPoin({
    required this.id,
    required this.poinDitukar,
    required this.status,
    required this.tanggal,
  });

  factory RiwayatPenukaranPoin.fromJson(Map<String, dynamic> json) {
    return RiwayatPenukaranPoin(
      id: json['id'].toString(),
      poinDitukar: json['poin_ditukar'] ?? 0,
      status: json['status'] ?? 'pending',
      tanggal: json['created_at'] ?? '',
    );
  }
}


