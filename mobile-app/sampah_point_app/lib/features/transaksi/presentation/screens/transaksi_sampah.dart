import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sampah_point_app/features/auth/providers/auth_provider.dart';
import 'package:sampah_point_app/core/utils/api_services.dart';

class TransaksiSampahPage extends StatefulWidget {
  const TransaksiSampahPage({super.key});

  @override
  State<TransaksiSampahPage> createState() =>
      _TransaksiSampahPageState();
}

class _TransaksiSampahPageState
    extends State<TransaksiSampahPage> {

  @override
  void initState() {

    super.initState();

    Future.microtask(() {

      context
          .read<AuthProvider>()
          .getJenisSampah();

    });
  }

  void _submitSampah(
    AuthProvider authProvider,
  ) async {

    final selected = authProvider.jenisSampah
        .where(
          (item) => item['dipilih'] == true,
        )
        .toList();

    if (selected.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih minimal satu jenis sampah',
          ),
        ),
      );

      return;
    }

    try {

      // loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // body request
      final items = selected.map((item) {

        return {
          'jenis_sampah_id': item['id'],
        };

      }).toList();

      // request API
      final response = await ApiService.post(
        'transaksi/request',
        {
          'items': items,
        },
        token: authProvider.token,
      );

      // tutup loading
      Navigator.pop(context);

      if (response['success'] == true) {

        final data = response['data'];

        showDialog(
          context: context,
          builder: (_) => AlertDialog(

            title: const Text(
              'Pengajuan Berhasil',
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                const Text(
                  'Permintaan transaksi berhasil dibuat.',
                ),

                const SizedBox(height: 12),

                Text(
                  'UID Transaksi:',
                  style: TextStyle(
                    color: Colors.grey[700],
                  ),
                ),

                const SizedBox(height: 4),

                SelectableText(
                  data['transaksi_uid'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Silakan datang ke admin untuk proses penimbangan sampah.',
                ),
              ],
            ),

            actions: [

              TextButton(
                onPressed: () {

                  Navigator.pop(context);
                  Navigator.pop(context);

                },
                child: const Text('OK'),
              ),

            ],
          ),
        );

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ??
                  'Gagal mengajukan transaksi',
            ),
          ),
        );
      }

    } catch (e) {

      // tutup loading jika error
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final authProvider =
        Provider.of<AuthProvider>(context);

    final daftarSampah =
        authProvider.jenisSampah;

    final isLoading =
        authProvider.isLoading;

    return Scaffold(

      backgroundColor: const Color.fromARGB(255, 255, 255, 255),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,

        title: const Text(
          'Input Sampah',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // HEADER CARD
            Container(

              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(

                borderRadius:
                    BorderRadius.circular(24),

                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF43A047),
                    Color(0xFF66BB6A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),

                boxShadow: [
                  BoxShadow(
                    color:
                        Colors.green.withOpacity(0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Row(

                children: [

                  Container(
                    padding:
                        const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color:
                          Colors.white.withOpacity(0.18),
                      borderRadius:
                          BorderRadius.circular(18),
                    ),

                    child: const Icon(
                      Icons.recycling_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: const [

                        Text(
                          'Pilih Jenis Sampah',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        SizedBox(height: 6),

                        Text(
                          'Berat sampah akan diinput admin saat proses transaksi.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),

                      ],
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Daftar Sampah',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 16),

            Expanded(

              child: isLoading

                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )

                  : ListView.builder(

                      itemCount:
                          daftarSampah.length,

                      itemBuilder:
                          (context, index) {

                        final item =
                            daftarSampah[index];

                        final dipilih =
                            item['dipilih'] ?? false;

                        return AnimatedContainer(

                          duration:
                              const Duration(
                            milliseconds: 250,
                          ),

                          margin:
                              const EdgeInsets.only(
                            bottom: 14,
                          ),

                          decoration: BoxDecoration(

                            color: Colors.white,

                            borderRadius:
                                BorderRadius.circular(
                              22,
                            ),

                            border: Border.all(

                              color: dipilih
                                  ? Colors.green
                                  : Colors.grey.shade200,

                              width: 1.6,
                            ),

                            boxShadow: [

                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.04),

                                blurRadius: 12,

                                offset:
                                    const Offset(0, 4),
                              ),
                            ],
                          ),

                          child: InkWell(

                            borderRadius:
                                BorderRadius.circular(
                              22,
                            ),

                            onTap: () {

                              setState(() {

                                item['dipilih'] =
                                    !(item['dipilih'] ??
                                        false);

                              });
                            },

                            child: Padding(

                              padding:
                                  const EdgeInsets.all(
                                16,
                              ),

                              child: Row(

                                children: [

                                  // ICON
                                  Container(

                                    width: 58,
                                    height: 58,

                                    decoration:
                                        BoxDecoration(

                                      color: dipilih
                                          ? Colors.green
                                              .withOpacity(
                                                  0.12)
                                          : Colors.grey
                                              .withOpacity(
                                                  0.08),

                                      borderRadius:
                                          BorderRadius
                                              .circular(
                                        18,
                                      ),
                                    ),

                                    child: Icon(
                                      Icons.recycling,
                                      color: dipilih
                                          ? Colors.green
                                          : Colors.grey,
                                      size: 30,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 16,
                                  ),

                                  // TEXT
                                  Expanded(
                                    child: Column(

                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [

                                        Text(

                                          item['jenis'] ??
                                              '-',

                                          style:
                                              const TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight
                                                    .w700,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 6,
                                        ),

                                        Text(
                                          '${item['poin_per_kg'] ?? 0} poin / kg',

                                          style: TextStyle(
                                            color: Colors
                                                .grey[700],

                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // CHECK
                                  AnimatedContainer(

                                    duration:
                                        const Duration(
                                      milliseconds: 200,
                                    ),

                                    width: 28,
                                    height: 28,

                                    decoration:
                                        BoxDecoration(

                                      shape: BoxShape.circle,

                                      color: dipilih
                                          ? Colors.green
                                          : Colors.transparent,

                                      border: Border.all(
                                        color: dipilih
                                            ? Colors.green
                                            : Colors.grey
                                                .shade400,
                                        width: 2,
                                      ),
                                    ),

                                    child: dipilih
                                        ? const Icon(
                                            Icons.check,
                                            color:
                                                Colors.white,
                                            size: 18,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 8),

            // BUTTON
            SizedBox(

              width: double.infinity,

              child: ElevatedButton(

                onPressed: () =>
                    _submitSampah(
                  authProvider,
                ),

                style: ElevatedButton.styleFrom(

                  elevation: 0,

                  backgroundColor:
                      const Color(0xFF43A047),

                  foregroundColor: Colors.white,

                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 18,
                  ),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                ),

                child: const Row(

                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [

                    Icon(
                      Icons.send_rounded,
                      size: 20,
                    ),

                    SizedBox(width: 10),

                    Text(
                      'Ajukan Sampah',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}