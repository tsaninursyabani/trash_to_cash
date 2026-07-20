import 'package:flutter/material.dart';
import 'package:sampah_point_app/core/utils/api_services.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/profile/data/models/profile_model.dart';

class ProfileProvider with ChangeNotifier {
  Profile? _profile;
  bool _isLoading = false;
  String? _errorMessage;
  AuthProvider? _authProvider;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Method untuk menyetel auth provider
  void setAuthProvider(AuthProvider authProvider) {
    _authProvider = authProvider;
    notifyListeners(); // Optional: jika perlu memberi tahu listeners tentang perubahan
  }

  Future<void> loadProfile() async {
    if (_authProvider == null || _authProvider!.token == null) {
      _errorMessage = 'Authentication required';
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get(
        'profile',
        token: _authProvider!.token,
      );
      _profile = Profile.fromJson(response);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(Profile updatedProfile) async {
    if (_authProvider == null || _authProvider!.token == null) {
      _errorMessage = 'Authentication required';
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.put(
        'profile',
        updatedProfile.toJson(),
        token: _authProvider!.token,
      );
      _profile = Profile.fromJson(response);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Future<void> updateProfilePicture(String imagePath) async {
  //   if (_authProvider == null || _authProvider!.token == null) {
  //     _errorMessage = 'Authentication required';
  //     _isLoading = false;
  //     notifyListeners();
  //     return;
  //   }

  //   _isLoading = true;
  //   notifyListeners();

  //   try {
  //     final response = await ApiService.post(
  //       'profile/photo',
  //       {'image_path': imagePath},
  //       token: _authProvider!.token,
  //     );
  //     _profile = _profile?.copyWith(fotoUrl: response['foto_url']);
  //     _errorMessage = null;
  //   } catch (e) {
  //     _errorMessage = e.toString();
  //     rethrow;
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }
}