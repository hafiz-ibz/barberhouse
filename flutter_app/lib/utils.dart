import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String rupiah(num n) => NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(n);

void snack(BuildContext c, String msg, {bool error = false}) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
    ));
}

Future<bool> confirm(BuildContext c, String title, String message) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ya, Hapus')),
      ],
    ),
  );
  return r ?? false;
}

Color statusColor(String s) => switch (s) {
      'confirmed' => Colors.blue,
      'done' => Colors.green,
      'cancelled' => Colors.red,
      _ => Colors.orange,
    };

String statusLabel(String s) => switch (s) {
      'confirmed' => 'Dikonfirmasi',
      'done' => 'Selesai',
      'cancelled' => 'Dibatalkan',
      _ => 'Menunggu',
    };
