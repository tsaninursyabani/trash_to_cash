class Transaksi {
  final String id;
  final String userId;
  final String jenis; // 'sampah' atau 'point'
  final int poin;
  final double? uang; // Hanya untuk transaksi penukaran point
  final String kodeVerifikasi;
  final DateTime tanggal;

  Transaksi({
    required this.id,
    required this.userId,
    required this.jenis,
    required this.poin,
    this.uang,
    required this.kodeVerifikasi,
    required this.tanggal,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: json['id'],
      userId: json['user_id'],
      jenis: json['jenis'],
      poin: json['poin'],
      uang: json['uang']?.toDouble(),
      kodeVerifikasi: json['kode_verifikasi'],
      tanggal: DateTime.parse(json['tanggal']),
    );
  }
}

class RiwayatTransaksi {
  final int transaksiId;
  final String tanggal;
  final String status;
  final String? namaJenis;
  final double? berat;
  final int? poin;

  RiwayatTransaksi({
    required this.transaksiId,
    required this.tanggal,
    required this.status,
    this.namaJenis,
    this.berat,
    this.poin,
  });

  factory RiwayatTransaksi.fromJson(Map<String, dynamic> json) {
    return RiwayatTransaksi(
      transaksiId: json['transaksi_id'],
      tanggal: json['tanggal'],
      status: json['status'],
      namaJenis: json['nama_jenis'],
      berat: json['berat']?.toDouble(),
      poin: json['poin'],
    );
  }
}