import 'package:flutter/material.dart';

/// "2026-11-25" -> "25 Nov 2026"
String formatTanggal(String iso) {
  final p = iso.split('-');
  if (p.length != 3) return iso;
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final m = int.tryParse(p[1]);
  final d = int.tryParse(p[2]);
  if (m == null || d == null || m < 1 || m > 12) return iso;
  return '$d ${bulan[m - 1]} ${p[0]}';
}

/// DateTime -> "yyyy-MM-dd"
String toIsoDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

Color warnaKategori(String kategori) {
  switch (kategori) {
    case 'Kuliah':
      return Colors.indigo;
    case 'Tugas':
      return Colors.deepOrange;
    case 'Pribadi':
      return Colors.teal;
    default:
      return Colors.blueGrey;
  }
}
