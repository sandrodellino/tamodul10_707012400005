import 'package:flutter/material.dart';

import '../utils.dart';

class CategoryChip extends StatelessWidget {
  final String kategori;
  const CategoryChip({super.key, required this.kategori});

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(kategori);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        kategori,
        style: TextStyle(
            color: warna, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
