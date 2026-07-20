class Sampah {
  final String transaksiId;
  final String jenis;
  final double berat;
  final int poin;
  final DateTime tanggal;

  Sampah({
    required this.transaksiId,
    required this.jenis,
    required this.berat,
    required this.poin,
    required this.tanggal,
  });

  factory Sampah.fromJson(Map<String, dynamic> json) {
    return Sampah(
      transaksiId: json['transaksi_id'].toString(),
      jenis: json['nama_jenis'],
      berat: double.parse(json['berat'].toString()),
      poin: json['poin'],
      tanggal: DateTime.parse(json['tanggal']),
    );
  }
}


class TukarPoinModel {
  final int id;
  final int poinDitukar;
  final double uangDidapat;
  final String kodeVerifikasi;
  final String status;
  final DateTime tanggal;

  TukarPoinModel({
    required this.id,
    required this.poinDitukar,
    required this.uangDidapat,
    required this.kodeVerifikasi,
    required this.status,
    required this.tanggal,
  });

  factory TukarPoinModel.fromJson(Map<String, dynamic> json) {
    return TukarPoinModel(
      id: json['id'],
      poinDitukar: json['poin_ditukar'],
      uangDidapat: double.parse(json['uang_didapat'].toString()),
      kodeVerifikasi: json['kode_verifikasi'],
      status: json['status'],
      tanggal: DateTime.parse(json['tanggal']),
    );
  }
}