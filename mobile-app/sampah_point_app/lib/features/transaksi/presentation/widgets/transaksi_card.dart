import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sampah_point_app/features/transaksi/data/models/transaksi_model.dart';

class TransaksiCard extends StatelessWidget {
  final Transaksi transaksi;

  const TransaksiCard({Key? key, required this.transaksi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          transaksi.jenis == 'sampah' 
              ? 'Penukaran Sampah (+${transaksi.poin} Poin)'
              : 'Penukaran Poin (Rp ${transaksi.uang?.toStringAsFixed(0)})',
        ),
        subtitle: Text(
          DateFormat('dd MMM yyyy, HH:mm').format(transaksi.tanggal),
        ),
        trailing: Text(
          transaksi.kodeVerifikasi,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}