import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:flutter/services.dart';

class RiwayatSampahScreen extends StatefulWidget {
  const RiwayatSampahScreen({Key? key}) : super(key: key);

  @override
  State<RiwayatSampahScreen> createState() => _RiwayatSampahScreenState();
}

class _RiwayatSampahScreenState extends State<RiwayatSampahScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const Color _iosGreen = Color(0xFF32D74B);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      authProvider.fetchRiwayatTransaksi();
      authProvider.fetchRiwayatPenukaran();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ---------- Helpers: toast ----------
  Future<void> _showToast(String message, {bool success = true}) async {
    final overlay = Overlay.of(context);
    if (overlay == null) return;
    final entry = OverlayEntry(builder: (ctx) {
      return Positioned(
        bottom: 88,
        left: 24,
        right: 24,
        child: Material(
          color: Colors.transparent,
          child: AnimatedOpacity(
            opacity: 1,
            duration: const Duration(milliseconds: 250),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: success ? _iosGreen : Colors.redAccent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.16), blurRadius: 18, offset: const Offset(0, 8))],
              ),
              child: Row(
                children: [
                  Icon(success ? Icons.check_circle_outline : Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                ],
              ),
            ),
          ),
        ),
      );
    });

    overlay.insert(entry);
    await Future.delayed(const Duration(milliseconds: 1400));
    entry.remove();
  }

  // ---------- Helpers: format date ----------
  String formatTanggal(String tanggalIso) {
    try {
      DateTime dateTime = DateTime.parse(tanggalIso).toLocal();
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return tanggalIso;
    }
  }

  // ---------- Helpers: confirm delete bottom sheet (glass) ----------
  Future<bool> _confirmDeleteSheet({required String title, required String subtitle}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (ctx) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                border: Border(top: BorderSide(color: Colors.black.withOpacity(0.03))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(height: 4, width: 56, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4))),
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: const Text('Batal', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );

    return result == true;
  }

  Widget _buildStatusLabel(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'menunggu verifikasi':
        color = Colors.orange;
        break;
      case 'terverifikasi':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.red;
        break;
      default:
        color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.isNotEmpty ? status[0].toUpperCase() + status.substring(1) : '-',
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  // Animated list item builder
  Widget _buildAnimatedItem({required Widget child, required int index}) {
    // simple staggered delay
    final delay = (index % 6) * 60;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 420),
      curve: Curves.easeOut,
      builder: (context, v, _) {
        return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 8), child: child));
      },
    );
  }

  Widget _buildRiwayatItem(
    Map<String, dynamic> item,
    bool isSampah,
    AuthProvider authProvider,
    int index,
  ) {

    final tanggal =
        formatTanggal(item['tanggal']);

    final status =
        item['status'] ?? '-';

    Widget content = Container(

      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Material(

        color: Colors.transparent,

        child: InkWell(

          borderRadius:
              BorderRadius.circular(16),

          onTap: () {},

          child: Padding(

            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),

            child: Row(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                CircleAvatar(

                  radius: 26,

                  backgroundColor:
                      isSampah
                          ? Colors.green.shade50
                          : Colors.blue.shade50,

                  child: Icon(
                    isSampah
                        ? Icons.recycling
                        : Icons.swap_horiz,
                    color: isSampah
                        ? Colors.green
                        : Colors.blue,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // ======================
                      // RIWAYAT SAMPAH
                      // ======================
                      if (isSampah) ...[

                        Text(
                          item['transaksi_uid']
                                  ?.toString() ??
                              '-',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [

                            const Icon(
                              Icons.stars,
                              size: 18,
                              color: Colors.orange,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              'Poin: ${item['total_poin']}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [

                            const Icon(
                              Icons.flash_on,
                              size: 18,
                              color: Colors.amber,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              'XP: ${item['xp_didapat']}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        if (item['kode_verifikasi'] != null) ...[

                          const SizedBox(height: 10),

                          Container(

                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),

                            decoration: BoxDecoration(

                              color: Colors.green.withOpacity(0.08),

                              borderRadius: BorderRadius.circular(14),

                              border: Border.all(
                                color: Colors.green.withOpacity(0.15),
                              ),
                            ),

                            child: Row(

                              children: [

                                Container(

                                  width: 34,
                                  height: 34,

                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),

                                  child: const Icon(
                                    Icons.verified_rounded,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(

                                  child: Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      Text(
                                        'Kode Verifikasi',

                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),

                                      const SizedBox(height: 2),

                                      Text(

                                        '${item['kode_verifikasi']}',

                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                InkWell(

                                  borderRadius:
                                      BorderRadius.circular(20),

                                  onTap: () async {

                                    await Clipboard.setData(

                                      ClipboardData(
                                        text:
                                            '${item['kode_verifikasi']}',
                                      ),
                                    );

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(

                                      const SnackBar(
                                        content: Text(
                                          'Kode berhasil disalin',
                                        ),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  },

                                  child: Container(

                                    padding: const EdgeInsets.all(8),

                                    decoration: BoxDecoration(
                                      color:
                                          Colors.green.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),

                                    child: const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                      ] else ...[

                        // ======================
                        // RIWAYAT PENUKARAN POIN
                        // ======================

                        const Text(
                          'Penukaran Poin',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [

                            const Icon(
                              Icons.stars,
                              size: 18,
                              color: Colors.orange,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              'Poin Ditukar: ${item['poin_ditukar']}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [

                            const Icon(
                              Icons.payments,
                              size: 18,
                              color: Colors.green,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              'Uang: Rp ${item['uang_didapat']}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        if (item['kode_verifikasi'] !=
                            null) ...[

                          const SizedBox(height: 6),

                          Row(
                            children: [

                              const Icon(
                                Icons.verified,
                                size: 18,
                                color: Colors.blue,
                              ),

                              const SizedBox(width: 6),

                              Text(
                                'Kode: ${item['kode_verifikasi']}',
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],

                      const SizedBox(height: 10),

                      Row(

                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                        children: [

                          Text(
                            tanggal,
                            style:
                                const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),

                          _buildStatusLabel(
                            status,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return _buildAnimatedItem(
      index: index,

      child: Dismissible(

        key: ValueKey(
          isSampah
              ? item['transaksi_uid']
              : '$index-${item['tanggal']}',
        ),

        direction:
            DismissDirection.endToStart,

        background: Container(

          margin:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),

          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius:
                BorderRadius.circular(16),
          ),

          alignment: Alignment.centerRight,

          padding:
              const EdgeInsets.only(right: 20),

          child: const Icon(
            Icons.delete_forever,
            color: Colors.white,
            size: 32,
          ),
        ),

        confirmDismiss: (direction) async {

          final confirm =
              await _confirmDeleteSheet(

            title: 'Hapus Riwayat',

            subtitle:
                'Yakin ingin menghapus riwayat ini?',
          );

          if (!confirm) return false;

          try {

            if (isSampah) {

              await authProvider
                  .deleteRiwayatSampah(
                item['transaksi_uid']
                    .toString(),
              );

            } else {

              await authProvider
                  .deleteRiwayatPenukaran(
                item['tanggal']
                    .toString(),
              );
            }

            if (mounted) {

              _showToast(
                'Riwayat berhasil dihapus',
                success: true,
              );
            }

            return true;

          } catch (_) {

            if (mounted) {

              _showToast(
                'Gagal menghapus riwayat',
                success: false,
              );
            }

            return false;
          }
        },

        child: content,
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String text) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 82, color: Colors.grey.shade400),
        const SizedBox(height: 14),
        Text(text, style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          // Frosted rounded AppBar
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.only(top: 42, bottom: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [const Color.fromARGB(255, 253, 253, 253).withOpacity(0.14), Colors.white.withOpacity(0.06)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: [BoxShadow(color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: Column(children: [
                  const Text('Riwayat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 12),
                  // Tab bar rounded
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.12), borderRadius: BorderRadius.circular(30)),
                      child: TabBar(
                        controller: _tabController,
                        indicatorSize: TabBarIndicatorSize.tab, // 🔹 indikator selebar tab (fix)
                        labelColor: const Color(0xFF1B5E20), // hijau tua solid
                        unselectedLabelColor: _iosGreen,
                        indicator: BoxDecoration(
                          color: Colors.white.withOpacity(0.28),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: _iosGreen.withOpacity(0.4), width: 1.2),
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        tabs: const [
                          Tab(text: 'Sampah'),
                          Tab(text: 'Poin'),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(controller: _tabController, children: [
              // Sampah
              Builder(builder: (ctx) {
                if (authProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = authProvider.riwayatSampah;
                if (list.isEmpty) {
                  return _buildEmptyState(Icons.delete_sweep_outlined, 'Belum ada transaksi sampah.');
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    await authProvider.fetchRiwayatTransaksi();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20, top: 12),
                    itemCount: list.length,
                    itemBuilder: (c, i) => _buildRiwayatItem(list[i], true, authProvider, i),
                  ),
                );
              }),

              // Poin
              Builder(builder: (ctx) {
                if (authProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = authProvider.riwayatPenukaran;
                if (list.isEmpty) {
                  return _buildEmptyState(Icons.history_toggle_off, 'Belum ada penukaran poin.');
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    await authProvider.fetchRiwayatPenukaran();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20, top: 12),
                    itemCount: list.length,
                    itemBuilder: (c, i) => _buildRiwayatItem(list[i], false, authProvider, i),
                  ),
                );
              }),
            ]),
          ),
        ],
      ),
    );
  }
}
