import 'package:flutter/material.dart';
import 'package:sampah_point_app/core/utils/api_services.dart';
import 'package:sampah_point_app/features/transaksi/data/models/sampah_model.dart';
import 'package:sampah_point_app/features/transaksi/data/models/transaksi_model.dart';

class TransaksiProvider with ChangeNotifier {
  List<Transaksi> _riwayatTransaksi = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Transaksi> get riwayatTransaksi => _riwayatTransaksi;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Future<void> tukarSampah(Sampah sampah, {String? token}) async {
  //   _isLoading = true;
  //   notifyListeners();

  //   try {
  //     final response = await ApiService.post(
  //       'transaksi/sampah', // Endpoint tanpa slash di awal
  //       {
  //         'jenis': sampah.jenis,
  //         'berat': sampah.berat,
  //         'poin_per_kg': sampah.poinPerKg,
  //       },
  //       token: token,
  //     );

  //     _riwayatTransaksi.add(Transaksi.fromJson(response));
  //     _errorMessage = null;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> verifikasiPenukaran(String kode) async {
  _isLoading = true;
  notifyListeners();

  try {
    final response = await ApiService.post('/transaksi', {'kode': kode});
    // Update poin user dari response API
    _riwayatTransaksi.add(Transaksi.fromJson(response.data));
    _errorMessage = null;
  } catch (e) {
    _errorMessage = e.toString();
    throw e; // Re-throw untuk ditangkap di UI
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

  Future<void> tukarPoint(int poin, {String? token}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(
        'transaksi/point',
        {'poin': poin},
        token: token,
      );

      _riwayatTransaksi.add(Transaksi.fromJson(response));
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRiwayat({String? token}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        'transaksi/riwayat',
        token: token,
      );

      _riwayatTransaksi = (response as List)
          .map((item) => Transaksi.fromJson(item))
          .toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}