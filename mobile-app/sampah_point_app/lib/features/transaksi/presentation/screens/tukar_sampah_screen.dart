import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';

class TukarSampahScreen extends StatefulWidget {
  const TukarSampahScreen({Key? key}) : super(key: key);

  @override
  State<TukarSampahScreen> createState() => _TukarSampahScreenState();
}

class _TukarSampahScreenState extends State<TukarSampahScreen>
    with TickerProviderStateMixin {
  static const Color _iosGreen = Color(0xFF32D74B);
  final TextEditingController _kodeController = TextEditingController();
  bool _processing = false;

  late final AnimationController _btnController;
  late final Animation<double> _btnScale;

  @override
  void initState() {
    super.initState();
    _btnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _btnScale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _btnController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _btnController.dispose();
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
            child: AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 250),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: success ? _iosGreen : Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      success
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    await Future.delayed(const Duration(milliseconds: 1400));
    entry.remove();
  }

  Future<void> _onVerify(AuthProvider authProvider) async {
    final kode = _kodeController.text.trim();
    if (kode.isEmpty || kode.length < 8) {
      await _showToast('Masukkan kode verifikasi lengkap', success: false);
      return;
    }

    try {
      await _btnController.forward();
      await _btnController.reverse();
    } catch (_) {}

    if (!mounted) return;
    setState(() => _processing = true);

    try {
      await authProvider.verifikasiPenukaran(kode);
      await _showToast('Poin berhasil ditambahkan!', success: true);
      _kodeController.clear();
    } catch (e) {
      final message = (e is Exception)
          ? e.toString().replaceFirst('Exception: ', '')
          : 'Terjadi kesalahan';
      await _showToast(message, success: false);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _iosGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.recycling, color: _iosGreen, size: 26),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Verifikasi Penukaran Sampah',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text(
                    'Masukkan kode yang diberikan admin untuk konfirmasi',
                    style: TextStyle(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.78),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black.withOpacity(0.04)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Langkah-langkah',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                SizedBox(height: 10),
                _StepItemPremium(number: 1, text: 'Bawa sampah ke lokasi penukaran.'),
                _StepItemPremium(number: 2, text: 'Admin akan menginput data sampah.'),
                _StepItemPremium(number: 3, text: 'Dapatkan kode verifikasi dari admin.'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: TextField(
        controller: _kodeController,
        maxLength: 8,
        keyboardType: TextInputType.text,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
        ],
        decoration: InputDecoration(
          labelText: 'Kode Verifikasi',
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildVerifyButton(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: ScaleTransition(
        scale: _btnScale,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _processing ? null : () => _onVerify(authProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: _iosGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 10,
              shadowColor: _iosGreen.withOpacity(0.22),
            ),
            child: _processing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Verifikasi Kode',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [Color(0xFFF4FCF7), Color(0xFFF1F8E9)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 120, top: 6),
                children: [
                  _buildHeader(),
                  _buildStepsCard(),
                  const SizedBox(height: 10),
                  _buildInputField(),
                  _buildVerifyButton(authProvider),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Jika ada masalah, hubungi admin mitra.',
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepItemPremium extends StatelessWidget {
  final int number;
  final String text;
  const _StepItemPremium({required this.number, required this.text, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    const Color iosGreen = Color(0xFF32D74B);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iosGreen.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: iosGreen.withOpacity(0.06)),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                  color: iosGreen, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Text(text, style: const TextStyle(fontSize: 15, height: 1.35)),
          ),
        ],
      ),
    );
  }
}
