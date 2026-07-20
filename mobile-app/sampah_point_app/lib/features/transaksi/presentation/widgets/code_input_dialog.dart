import 'package:flutter/material.dart';

class CodeInputDialog extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onConfirm;

  const CodeInputDialog({
    Key? key,
    required this.controller,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Masukkan Kode Verifikasi'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Contoh: 1234',
          border: OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          child: const Text('Konfirmasi'),
        ),
      ],
    );
  }
}