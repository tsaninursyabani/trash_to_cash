import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/core/utils/snackbar_helper.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/transaksi/presentation/widgets/pop_up_screen.dart';
import 'package:sampah_point_app/features/transaksi/presentation/screens/transaksi_sampah.dart';

class TukarSampahDanPointScreen extends StatefulWidget {
  const TukarSampahDanPointScreen({Key? key}) : super(key: key);

  @override
  State<TukarSampahDanPointScreen> createState() => _TukarSampahDanPointScreenState();
}

class _TukarSampahDanPointScreenState extends State<TukarSampahDanPointScreen>
    with TickerProviderStateMixin {
  static const Color _iosGreen = Color(0xFF32D74B);
  final _kodeController = TextEditingController();
  final _poinController = TextEditingController();
  late final TabController _tabController;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _poinController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showToast(String message, {bool success = true}) async {
    final overlay = Overlay.of(context);
    if (overlay == null) return;
    final entry = OverlayEntry(
      builder: (ctx) {
        return Positioned(
          bottom: 90,
          left: 24,
          right: 24,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: success
                      ? [Color(0xFF81C784), Color(0xFF43A047)]
                      : [Colors.redAccent, Colors.red.shade700],
                ),
                borderRadius: BorderRadius.circular(12),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.16),
                //     blurRadius: 18,
                //     offset: const Offset(0, 8),
                //   )
                // ],
              ),
              child: Row(
                children: [
                  Icon(success ? Icons.check_circle_outline : Icons.error_outline,
                      color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(entry);
    await Future.delayed(const Duration(milliseconds: 1500));
    entry.remove();
  }

  Future<void> _onVerify(AuthProvider authProvider) async {
    final kode = _kodeController.text.trim();
    if (kode.isEmpty || kode.length < 8) {
      await _showToast('Masukkan kode verifikasi lengkap', success: false);
      return;
    }
    setState(() => _processing = true);
    try {
      await authProvider.verifikasiPenukaran(kode);
      await _showToast('Poin berhasil ditambahkan!', success: true);
      _kodeController.clear();
    } catch (e) {
      await _showToast('Gagal verifikasi kode', success: false);
    } finally {
      setState(() => _processing = false);
    }
  }

  Future<void> _onGenerateKode(AuthProvider authProvider) async {
    if (_poinController.text.isEmpty) {
      SnackbarHelper.showError(context, 'Jumlah poin tidak boleh kosong.');
      return;
    }

    int poin;
    try {
      poin = int.parse(_poinController.text);
      if (poin <= 0) throw Exception();
    } catch (_) {
      SnackbarHelper.showError(context, 'Masukkan jumlah poin valid (angka > 0).');
      return;
    }

    setState(() => _processing = true);
    try {
      final kodeVerifikasi = await authProvider.tukarPoint(poin);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => PopUpScreen(kodeVerifikasi: kodeVerifikasi),
      );
    } catch (e) {
      SnackbarHelper.showError(context, authProvider.error ?? 'Terjadi kesalahan saat menukar poin.');
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Widget _buildSegmentedTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab, // 🔹 indikator selebar tab (fix)
              indicator: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB2FF59), Color(0xFF69F0AE)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.green.shade900,
              unselectedLabelColor: Colors.black,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              tabs: const [
                Tab(text: 'Tukar Poin'),
                Tab(text: 'Tukar Sampah'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle({String? hint, IconData? icon}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: _iosGreen),
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    );
  }

  Widget _buttonStyle({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: _processing ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00E676), Color(0xFF00C853)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.greenAccent.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Center(
          child: _processing
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      text,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTukarPoint(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan jumlah poin yang ingin ditukar. Satu poin bernilai Rp 100,00',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _poinController,
            keyboardType: TextInputType.number,
            decoration: _inputStyle(hint: 'Contoh: 100', icon: Icons.point_of_sale),
          ),
          const SizedBox(height: 20),
          _buttonStyle(
            text: 'Generate Kode Tukar',
            icon: Icons.swap_horiz,
            onPressed: () => _onGenerateKode(authProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifikasi(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan kode verifikasi dari admin untuk verifikasi transaksi penukaran sampah Anda.',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _kodeController,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]'))],
            decoration: _inputStyle(hint: 'Misal: AB12CD34', icon: Icons.verified),
          ),
          const SizedBox(height: 20),
          _buttonStyle(
            text: 'Verifikasi Kode',
            icon: Icons.verified_outlined,
            onPressed: () => _onVerify(authProvider),
          ),
          const SizedBox(height: 18),

          InkWell(
            borderRadius: BorderRadius.circular(24),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TransaksiSampahPage(),
                ),
              );
            },

            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),

                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2E7D32),
                    Color(0xFF43A047),
                    Color(0xFF66BB6A),
                  ],
                ),

                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.22),
                    blurRadius: 22,
                    spreadRadius: 1,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Row(
                children: [

                  // ICON BOX
                  Container(
                    width: 64,
                    height: 64,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),

                      color: Colors.white.withOpacity(0.15),

                      border: Border.all(
                        color: Colors.white.withOpacity(0.18),
                      ),
                    ),

                    child: const Icon(
                      Icons.recycling_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),

                  const SizedBox(width: 18),

                  // TEXT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: const Text(
                            'TRANSAKSI SAMPAH',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          '♻️ Ingin menukar sampah?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Tekan di sini untuk membuat transaksi baru',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.82),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // ARROW BUTTON
                  Container(
                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.16),
                    ),

                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),

                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Tukar Poin & Sampah',
          style: TextStyle(
            color: Color(0xFF1B5E20), // hijau tua
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 255, 255, 255), Color(0xFFE8F5E9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSegmentedTabs(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    SingleChildScrollView(child: _buildTukarPoint(authProvider)),
                    SingleChildScrollView(child: _buildVerifikasi(authProvider)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
