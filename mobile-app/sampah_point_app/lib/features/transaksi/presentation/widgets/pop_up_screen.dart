// popup_verification.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Panggil dengan:
/// await showVerificationDialog(context, kodeVerifikasi);
Future<T?> showVerificationDialog<T>(BuildContext context, String kodeVerifikasi) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Kode Verifikasi',
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (ctx, anim1, anim2) {
      // pageBuilder must return the widget tree; transition is handled in transitionBuilder
      return const SizedBox.shrink();
    },
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      // animation: 0..1
      final curved = Curves.easeOut.transform(animation.value);
      return Opacity(
        opacity: curved,
        child: Transform.scale(
          scale: 0.96 + 0.04 * curved,
          child: PopUpScreen(kodeVerifikasi: kodeVerifikasi),
        ),
      );
    },
  );
}

class PopUpScreen extends StatelessWidget {
  final String kodeVerifikasi;
  static const Color iosGreen = Color(0xFF32D74B);

  const PopUpScreen({Key? key, required this.kodeVerifikasi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Central area with inset padding to keep dialog width nice across devices
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 40.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Frosted background (blur)
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white.withOpacity(0.82), Colors.white.withOpacity(0.72)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.black.withOpacity(0.06)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // success icon (subtle animated glow)
                        _SuccessIcon(),

                        const SizedBox(height: 14),

                        const Text(
                          'Kode Verifikasi',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black87),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Tunjukkan kode ini kepada admin untuk menyelesaikan penukaran poin.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),

                        const SizedBox(height: 18),

                        // code box
                        _CodeBox(kode: kodeVerifikasi),

                        const SizedBox(height: 18),

                        // actions row
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black87,
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: iosGreen.withOpacity(0.12)),
                                ),
                                child: const Text('Tutup', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: kodeVerifikasi));
                                  // show snackbar confirmation
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).removeCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('Kode disalin ke clipboard'),
                                        backgroundColor: iosGreen,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.copy_outlined, size: 18),
                                label: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Text('Salin Kode', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: iosGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 6,
                                  shadowColor: iosGreen.withOpacity(0.28),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // small decorative crown top-right (matches theme)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFFFB300)]),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6)],
                    ),
                    child: const Icon(Icons.emoji_events, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// success icon with subtle pulse
class _SuccessIcon extends StatefulWidget {
  @override
  State<_SuccessIcon> createState() => _SuccessIconState();
}

class _SuccessIconState extends State<_SuccessIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  static const Color iosGreen = Color(0xFF32D74B);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.98, end: 1.06).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFF32D74B), Color(0xFF1AA847)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 34),
      ),
    );
  }
}

/// Monospaced code box with subtle frosted border
class _CodeBox extends StatelessWidget {
  final String kode;
  const _CodeBox({Key? key, required this.kode}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const Color iosGreen = Color(0xFF32D74B);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: iosGreen.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iosGreen.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SelectableText(
              kode,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.4,
                color: Color(0xFF2E7D32), // darker green for contrast
              ),
            ),
          ),
          // const SizedBox(width: 8),
          // Container(
          //   padding: const EdgeInsets.all(8),
          //   decoration: BoxDecoration(
          //     color: iosGreen.withOpacity(0.14),
          //     borderRadius: BorderRadius.circular(10),
          //   ),
          //   child: const Icon(Icons.code, size: 18, color: Colors.white),
          // ),
        ],
      ),
    );
  }
}
