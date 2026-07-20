import 'package:flutter/foundation.dart';
import 'package:sampah_point_app/core/utils/api_services.dart';
import 'package:sampah_point_app/core/utils/auth_helper.dart';
import 'package:sampah_point_app/features/auth/models/user_model.dart';
import 'dart:developer';


class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _token;

  // Getter
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _user != null;

  // Riwayat
  List<Map<String, dynamic>> _riwayatSampah = [];
  List<Map<String, dynamic>> _riwayatPenukaran = [];

  List<Map<String, dynamic>> get riwayatSampah => _riwayatSampah;
  List<Map<String, dynamic>> get riwayatPenukaran => _riwayatPenukaran;

  List<dynamic> seasonChampions = [];
  List<dynamic> mySeasonHistory = [];

  // --- Leaderboard Data ---
  List<Map<String, dynamic>> _leaderboard = [];
  Map<String, dynamic>? _currentUser;

  DateTime? _lastFetchTime;
  Duration _cacheDuration = const Duration(seconds: 60);


  Map<String, dynamic>? _seasonInfo;
  Map<String, dynamic>? get seasonInfo => _seasonInfo;

  Map<String, dynamic>? seasonStats;
  Map<String, dynamic>? myLeaderboard;

  // Getter
  List<Map<String, dynamic>> get leaderboard => _leaderboard;
  Map<String, dynamic>? get currentUserRank => _currentUser;


  List<Map<String, dynamic>> _jenisSampah = [];

  List<Map<String, dynamic>> get jenisSampah => _jenisSampah;

  bool _loadingJenisSampah = false;

  bool get loadingJenisSampah => _loadingJenisSampah;

  // --- Auth Lifecycle ---
  Future<void> initialize() async {
    _setLoading(true);
    try {
      _token = await AuthHelper.getToken();
      if (_token != null) {
        await fetchUserProfile();
      }
    } catch (e) {
      await AuthHelper.clearAuthData();
      _token = null;
      _user = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login(
    String email,
    String password,
    String captchaToken,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      final response =
          await ApiService.post(
        'auth/login',
        {
          'email': email,
          'password': password,
          'captchaToken': captchaToken,
        },
      );

      _user =
          User.fromJson(response['user']);
      _token = response['token'];

      await AuthHelper.saveAuthData(
        _token!,
        _user!.id,
      );

      notifyListeners();

    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(
    String name,
    String email,
    String password,
    String address,
    String captchaToken,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      final response =
          await ApiService.post(
        'auth/register',
        {
          'nama': name,
          'email': email,
          'password': password,
          'alamat': address,
          'captchaToken': captchaToken,
        },
      );

      if (response['message'] != null) {
        return;
      }

      throw Exception(
        'Registrasi gagal',
      );

    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      _setLoading(true);
      await AuthHelper.clearAuthData();
      _user = null;
      _token = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchSeasonStats() async {
  try {
    final res = await ApiService.get('users/season-stats', token: _token);
    if (res['success']) {
      seasonStats = res['data'];
      notifyListeners();
    }
  } catch (e) {
    debugPrint('Error fetchSeasonStats: $e');
  }
}

  Future<void> fetchMyLeaderboard() async {
    try {
      final res = await ApiService.get('leaderboard/me', token: _token);
      if (res['success']) {
        myLeaderboard = res['data'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetchMyLeaderboard: $e');
    }
  }

  // --- Profile ---
  Future<void> fetchUserProfile() async {
    try {
      _setLoading(true);
      final response =
          await ApiService.get('users/profile', token: _token);
      _user = User.fromJson(response);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchSeasonInfo() async {
    try {
      final response = await ApiService.get('users/current', token: _token);
      _seasonInfo = response;
      notifyListeners();
    } catch (e) {
      print('Gagal mengambil info season: $e');
    }
  }

  String get lastFetchTimeString {
    if (_lastFetchTime == null) return '-';
    return "${_lastFetchTime!.hour.toString().padLeft(2, '0')}:${_lastFetchTime!.minute.toString().padLeft(2, '0')}";
  }

  Future<void> fetchLeaderboard({bool forceRefresh = false}) async {
    try {
      // Cek cache
      if (!forceRefresh &&
          _lastFetchTime != null &&
          DateTime.now().difference(_lastFetchTime!) < _cacheDuration &&
          _leaderboard.isNotEmpty) {
        // Gunakan data cache, tidak fetch ulang
        return;
      }

      _setLoading(true);
      _setError(null);

      final response = await ApiService.get('users/leaderboard', token: _token);

      _leaderboard = List<Map<String, dynamic>>.from(response['leaderboard']);
      _currentUser = Map<String, dynamic>.from(response['current_user']);
      _lastFetchTime = DateTime.now(); // Simpan waktu fetch terakhir

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }


  Future<void> fetchSeasonChampions() async {
    try {
      final res = await ApiService.get('season/champions', token: _token);
      if (res['success']) {
        seasonChampions = res['data'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error champions: $e');
    }
  }

  Future<void> fetchMySeasonHistory() async {
    try {
      final res = await ApiService.get('users/season-history', token: _token);
      if (res['success']) {
        mySeasonHistory = res['data'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error history: $e');
    }
  }


  Future<void> updateProfile({
    String? name,
    String? address,
    String? password,
  }) async {
    try {
      _setLoading(true);
      final body = <String, dynamic>{};
      if (name != null && name.isNotEmpty) body['nama'] = name;
      if (address != null && address.isNotEmpty) body['alamat'] = address;
      if (password != null && password.isNotEmpty) body['password'] = password;

      if (body.isEmpty) throw Exception();
      print('📤 Data dikirim ke server: $body');

      final response = await ApiService.put(
        'users/profile',
        body,
        token: _token,
      );

      _user = _user?.copyWith(
        name: name ?? _user?.name,
        address: address ?? _user?.address,
      );

      notifyListeners();
      return response;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- Transaksi Sampah ---
  Future<void> fetchRiwayatTransaksi() async {

    try {

      _setLoading(true);

      final response = await ApiService.get(
        'transaksi/my',
        token: _token,
      );

      if (response['success'] == true) {

        _riwayatSampah =
            List<Map<String, dynamic>>.from(
          response['data'],
        );

      } else {

        _riwayatSampah = [];
      }

      notifyListeners();

    } catch (e) {

      _setError(e.toString());

    } finally {

      _setLoading(false);
    }
  }

  // --- Riwayat Penukaran Poin ---
  Future<void> fetchRiwayatPenukaran() async {

    try {

      _setLoading(true);

      final response = await ApiService.get(
        'transaksi/mypoin',
        token: _token,
      );

      if (response['success'] == true) {

        _riwayatPenukaran =
            List<Map<String, dynamic>>.from(
          response['data'],
        );

      } else {

        _riwayatPenukaran = [];
      }

      notifyListeners();

    } catch (e) {

      _setError(e.toString());

    } finally {

      _setLoading(false);
    }
  }

  Future<String> requestTukarPoin(int jumlahPoin) async {
    try {
      _setLoading(true);
      _setError(null);

      final response = await ApiService.post(
        'transaksi/tukar-poin',
        {'poin_ditukar': jumlahPoin},
        token: _token,
      );

      if (response.containsKey('kode')) {
        return response['kode'];
      } else {
        throw Exception('Gagal mendapatkan kode verifikasi');
      }
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<String> tukarPoint(int jumlahPoin) async {
    try {
      _setLoading(true);
      _setError(null);

      final response = await ApiService.post(
        'transaksi/tukar-poin',
        {'poin_ditukar': jumlahPoin},
        token: _token,
      );

      final kodeVerifikasi = response['kode_verifikasi'];
      if (kodeVerifikasi == null || kodeVerifikasi.isEmpty) {
        throw Exception('Gagal mendapatkan kode verifikasi');
      }

      return kodeVerifikasi;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifikasiPenukaran(String kode) async {
    try {
      _setLoading(true);
      _setError(null);

      await ApiService.post(
        'transaksi/verifikasi',
        {'kode': kode},
        token: _token,
      );

      await fetchUserProfile(); // update poin
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      rethrow;
    } finally {
      _setLoading(false);
    }
  }


  Future<void> getJenisSampah({
    bool forceRefresh = false,
  }) async {

    try {

      // cek cache
      if (
        !forceRefresh &&
        _jenisSampah.isNotEmpty
      ) {
        return;
      }

      _setLoading(true);

      _setError(null);

      final response = await ApiService.get(
        'sampah/jenis',
        token: _token,
      );

      _jenisSampah = List<Map<String, dynamic>>.from(

        response.map((item) {

          return {
            'id': item['id'],
            'jenis': item['jenis'],
            'poin_per_kg': item['poin_per_kg'],
            'dipilih': false,
          };

        }).toList(),

      );

      notifyListeners();

    } catch (e) {

      _setError(e.toString());

      rethrow;

    } finally {

      _setLoading(false);

    }
  }
  
  // --- Reset Password ---
  Future<void> resetPassword(String email) async {
    try {
      _setLoading(true);
      await ApiService.post('auth/reset-password', {'email': email});
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteRiwayatSampah(String id) async {
    try {
      await ApiService.delete('transaksi/histori-sampah/$id', token: _token);
      _riwayatSampah.removeWhere((item) => item['id'].toString() == id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      throw e;
    }
  }

  Future<void> deleteRiwayatPenukaran(String id) async {
    try {
      await ApiService.delete('transaksi/histori-poin/$id', token: _token);
      _riwayatPenukaran.removeWhere((item) => item['id'].toString() == id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      throw e;
    }
  }

Future<void> fetchUserProgress() async {
  try {
    _setLoading(true);

    final response = await ApiService.get('users/progress', token: _token);

    if (_user != null) {
      _user = _user!.copyWith(
        xp: response['xp'] ?? 0,
        level: response['level'] ?? '',
        progress: response['progress'] ?? 0,
        nextLevel: response['next_level'] ?? '',
        xpNeeded: response['xp_needed'] ?? 0,
        earnedBadges: response['earned_badges'] != null
            ? List<Map<String, dynamic>>.from(response['earned_badges'])
            : _user!.earnedBadges, // tetap gunakan data lama kalau null
      );
    }
    

    notifyListeners();
  } catch (e) {
    log('❌ fetchUserProgress error: $e');
  } finally {
    _setLoading(false);
  }
}



  // --- Internal Helpers ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
    notifyListeners();
  }
}
