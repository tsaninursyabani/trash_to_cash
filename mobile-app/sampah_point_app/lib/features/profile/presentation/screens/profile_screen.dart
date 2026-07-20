import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/core/utils/snackbar_helper.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:sampah_point_app/shared/widgets/loading_indicator.dart';
import 'package:flutter/services.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  final Color iosGreen = const Color(0xFF34C759);

  Future<void> _handleLogout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await authProvider.logout();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
                SnackbarHelper.showSuccess(context, 'Logout berhasil');
              } catch (e) {
                SnackbarHelper.showError(context, 'Gagal logout: $e');
              }
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (authProvider.isLoading && user == null) {
      return const Center(child: LoadingIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(

        children: [

          // BACKGROUND
          Container(
            height: 260,

            decoration: const BoxDecoration(

              gradient: LinearGradient(
                colors: [
                  Color(0xFF34C759),
                  Color(0xFF5EDB7A),
                ],

                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(

            child: Column(

              children: [

                // HEADER
                Padding(

                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),

                  child: Row(

                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        'Profil Saya',

                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),

                      Container(

                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),

                        child: IconButton(

                          icon: const Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                          ),

                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const EditProfileScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: SingleChildScrollView(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),

                    child: Column(

                      children: [

                        const SizedBox(height: 10),

                        // PROFILE CARD
                        Container(

                          width: double.infinity,

                          padding: const EdgeInsets.all(24),

                          decoration: BoxDecoration(

                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(30),

                            boxShadow: [

                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.06),

                                blurRadius: 24,

                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),

                          child: Column(

                            children: [

                              // AVATAR
                              Container(

                                width: 110,
                                height: 110,

                                decoration: BoxDecoration(

                                  shape: BoxShape.circle,

                                  gradient: LinearGradient(
                                    colors: [
                                      iosGreen.withOpacity(0.9),
                                      const Color(0xFF5EDB7A),
                                    ],
                                  ),

                                  boxShadow: [

                                    BoxShadow(
                                      color: iosGreen
                                          .withOpacity(0.25),

                                      blurRadius: 18,

                                      offset:
                                          const Offset(0, 8),
                                    ),
                                  ],
                                ),

                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 58,
                                ),
                              ),

                              const SizedBox(height: 22),

                              // NAME
                              Text(

                                user?.name ?? 'Pengguna',

                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                user?.email ?? '-',

                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Container(

                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),

                                decoration: BoxDecoration(
                                  color:
                                      iosGreen.withOpacity(0.08),

                                  borderRadius:
                                      BorderRadius.circular(30),
                                ),

                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [

                                    Text(

                                      user?.uid ?? '-',

                                      style: TextStyle(
                                        color: iosGreen,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),

                                    const SizedBox(width: 6),

                                    InkWell(

                                      borderRadius: BorderRadius.circular(20),

                                      onTap: () async {

                                        await Clipboard.setData(
                                          ClipboardData(
                                            text: user?.uid ?? '',
                                          ),
                                        );

                                        ScaffoldMessenger.of(context).showSnackBar(

                                          const SnackBar(
                                            content: Text(
                                              'UID berhasil disalin',
                                            ),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      },

                                      child: Container(

                                        padding: const EdgeInsets.all(4),

                                        decoration: BoxDecoration(
                                          color: iosGreen.withOpacity(0.12),
                                          shape: BoxShape.circle,
                                        ),

                                        child: Icon(
                                          Icons.copy_rounded,
                                          size: 14,
                                          color: iosGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 30),

                              // INFO CARD
                              _buildProfileCard(
                                icon: Icons.location_on_rounded,
                                label: 'Alamat',
                                value: user?.address ?? '-',
                              ),

                              _buildProfileCard(
                                icon:
                                    Icons.workspace_premium_rounded,
                                label: 'Poin Saat Ini',
                                value:
                                    '${user?.points ?? 0} XP',
                              ),

                              const SizedBox(height: 30),

                              // LOGOUT BUTTON
                              SizedBox(

                                width: double.infinity,

                                child: ElevatedButton.icon(

                                  onPressed: () =>
                                      _handleLogout(context),

                                  icon: const Icon(
                                    Icons.logout_rounded,
                                  ),

                                  label: const Text(
                                    'Keluar Akun',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),

                                  style:
                                      ElevatedButton.styleFrom(

                                    elevation: 0,

                                    backgroundColor:
                                        Colors.redAccent,

                                    foregroundColor:
                                        Colors.white,

                                    padding:
                                        const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),

                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                        18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Widget card info profil
  Widget _buildProfileCard({
    required IconData icon,
    required String label,
    required String value,
  }) {

    return Container(

      margin: const EdgeInsets.only(bottom: 16),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: const Color(0xFFF8F9FB),

        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Row(

        children: [

          Container(

            width: 52,
            height: 52,

            decoration: BoxDecoration(

              color: iosGreen.withOpacity(0.1),

              borderRadius:
                  BorderRadius.circular(16),
            ),

            child: Icon(
              icon,
              color: iosGreen,
              size: 26,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  label,

                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),

                Text(

                  value,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
