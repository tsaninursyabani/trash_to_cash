import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/profile/presentation/widgets/profile_form.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  final Color iosGreen = const Color(0xFF34C759);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // 🟢 Header dengan tema sama seperti halaman profil
          Container(
            decoration: BoxDecoration(
              color: iosGreen,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: iosGreen.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.only(top: 48, bottom: 20),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios,
                          color: Colors.white, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Edit Profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🟢 Konten
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: user == null
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Perbarui Informasi Akun Anda',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ProfileForm(
                          profile: user,
                          isLoading: authProvider.isLoading,
                          onSubmit: (updatedUser, password) async {
                            try {
                              await authProvider.updateProfile(
                                name: updatedUser.name,
                                address: updatedUser.address,
                                password:
                                    password.isNotEmpty ? password : null,
                              );
                              Navigator.pop(context);
                            } catch (e, stack) {
                              debugPrint('❌ Error update profile: $e');
                              debugPrint('📍 Stacktrace: $stack');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
