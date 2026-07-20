class Profile {
  final String id;
  final String nama;
  final String email;
  final String alamat;
  final int poin;

  Profile({
    required this.id,
    required this.nama,
    required this.email,
    required this.alamat,
    required this.poin,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'],
      nama: json['nama'],
      email: json['email'],
      alamat: json['alamat'],
      poin: json['poin'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'alamat': alamat,
        'poin': poin,
      };

  Profile copyWith({
    String? nama,
    String? alamat,
    String? fotoUrl,
  }) {
    return Profile(
      id: id,
      nama: nama ?? this.nama,
      email: email,
      alamat: alamat ?? this.alamat,
      poin: poin,
    );
  }
}