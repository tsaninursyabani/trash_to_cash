import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/core/utils/snackbar_helper.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/features/transaksi/presentation/widgets/pop_up_screen.dart';

class TukarPointScreen extends StatefulWidget {
  const TukarPointScreen({Key? key}) : super(key: key);

  @override
  _TukarPointScreenState createState() => _TukarPointScreenState();
}

class _TukarPointScreenState extends State<TukarPointScreen> with TickerProviderStateMixin {
  final _poinController = TextEditingController();
  final _kodeController = TextEditingController();

  // animations
  late final AnimationController _btnController;
  late final Animation<double> _btnScale;
  bool _processing = false;

  // theme color (iOS green premium)
  static const Color _iosGreen = Color(0xFF32D74B);

  @override
  void initState() {
    super.initState();
    _btnController = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
    _btnScale = Tween<double>(begin: 1.0, end: 0.98).animate(CurvedAnimation(parent: _btnController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _poinController.dispose();
    _kodeController.dispose();
    _btnController.dispose();
    super.dispose();
  }

  Future<void> _onGenerateKode(AuthProvider authProvider) async {
    // simple validation
    if (_poinController.text.isEmpty) {
      SnackbarHelper.showError(context, 'Jumlah poin tidak boleh kosong.');
      return;
    }

    int poin;
    try {
      poin = int.parse(_poinController.text);
      if (poin <= 0) throw Exception();
    } catch (e) {
      SnackbarHelper.showError(context, 'Masukkan jumlah poin valid (angka > 0).');
      return;
    }

    // animate press
    await _btnController.forward();
    await _btnController.reverse();

    setState(() => _processing = true);
    try {
      final kodeVerifikasi = await authProvider.tukarPoint(poin);
      _kodeController.text = kodeVerifikasi ?? '';

      // show popup (existing widget)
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

  Widget _buildFrostedBackground() {
    return Stack(
      children: [
        // subtle vertical gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF0FBF2), Color(0xFFE8F5E9)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // frosted overlay (slight)
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(color: Colors.white.withOpacity(0.03)),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _iosGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.swap_horiz, color: _iosGreen, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Tukar Poin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Tukar poin jadi kode verifikasi di lokasi mitra', style: TextStyle(fontSize: 13, color: Colors.black54)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black12.withOpacity(0.03)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Langkah-langkah Penukaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _StepItemPremium(number: 1, text: 'Datang ke lokasi mitra penukaran.'),
                _StepItemPremium(number: 2, text: 'Masukkan jumlah poin yang akan ditukar.'),
                _StepItemPremium(number: 3, text: 'Tunjukkan kode ke admin untuk konfirmasi.'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              children: [
                // poin input
                TextFormField(
                  controller: _poinController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Poin yang Ingin Ditukar',
                    prefixIcon: Icon(Icons.point_of_sale, color: _iosGreen),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),

                // // generated kode (readonly)
                // TextFormField(
                //   controller: _kodeController,
                //   readOnly: true,
                //   decoration: InputDecoration(
                //     labelText: 'Kode Verifikasi (otomatis)',
                //     prefixIcon: const Icon(Icons.qr_code),
                //     filled: true,
                //     fillColor: Colors.grey.shade50,
                //     contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                //     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                //     suffixIcon: _kodeController.text.isNotEmpty
                //         ? IconButton(
                //             icon: const Icon(Icons.copy_outlined),
                //             onPressed: () {
                //               // copy to clipboard
                //               Clipboard.setData(ClipboardData(text: _kodeController.text));
                //               SnackbarHelper.showSuccess(context, 'Kode disalin ke clipboard');
                //             },
                //           )
                //         : null,
                //   ),
                // ),
                // const SizedBox(height: 18),

                // button generate
                SizedBox(
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _btnController,
                    builder: (context, child) {
                      final scale = _btnScale.value;
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.calculate, size: 20),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: _processing
                            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Generate Kode Tukar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: _iosGreen,
                        elevation: 8,
                        shadowColor: _iosGreen.withOpacity(0.25),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _processing ? null : () => _onGenerateKode(authProvider),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // overall layout
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Stack(
        children: [
          _buildFrostedBackground(),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildHeader(),
                  const SizedBox(height: 6),
                  _buildStepsCard(),
                  _buildInputCard(authProvider),
                  const SizedBox(height: 20),
                  // info note
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: _iosGreen.withOpacity(0.85)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Kode akan berlaku sementara. Pastikan tunjukkan kode pada petugas mitra untuk menyelesaikan proses penukaran.',
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItemPremium extends StatelessWidget {
  final int number;
  final String text;
  const _StepItemPremium({required this.number, required this.text, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const Color iosGreen = Color(0xFF32D74B);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // circular badge number
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iosGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: iosGreen.withOpacity(0.12)),
            ),
            child: Text(
              '$number',
              style: const TextStyle(color: iosGreen, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 15, height: 1.35)),
          ),
        ],
      ),
    );
  }
}
