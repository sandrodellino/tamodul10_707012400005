import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../services/api_service.dart';
import '../utils.dart';
import '../widgets/category_chip.dart';
import '../widgets/error_view.dart';
import 'catatan_form_page.dart';

class CatatanDetailPage extends StatefulWidget {
  final int id;
  const CatatanDetailPage({super.key, required this.id});

  @override
  State<CatatanDetailPage> createState() => _CatatanDetailPageState();
}

class _CatatanDetailPageState extends State<CatatanDetailPage> {
  late Future<Catatan> _future;
  bool _berubah = false; // true jika data diedit/dihapus -> daftar perlu refresh

  @override
  void initState() {
    super.initState();
    _future = ApiService.getById(widget.id);
  }

  void _reload() {
    setState(() {
      _future = ApiService.getById(widget.id);
    });
  }

  Future<void> _edit(Catatan c) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CatatanFormPage(catatan: c)),
    );
    if (hasil == true && mounted) {
      _berubah = true;
      _reload();
    }
  }

  Future<void> _hapus(Catatan c) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: Text('Yakin ingin menghapus "${c.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await ApiService.delete(c.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, _berubah);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Detail Catatan')),
        body: FutureBuilder<Catatan>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final err = snapshot.error;
              return ErrorView(
                message: err is ApiException
                    ? err.message
                    : 'Terjadi kesalahan: $err',
                onRetry: _reload,
              );
            }

            final c = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.judul,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CategoryChip(kategori: c.kategori),
                      const SizedBox(width: 12),
                      const Icon(Icons.calendar_today,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(formatTanggal(c.tanggal),
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(c.isi,
                      style: const TextStyle(fontSize: 16, height: 1.5)),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          onPressed: () => _edit(c),
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          onPressed: () => _hapus(c),
                          icon: const Icon(Icons.delete),
                          label: const Text('Hapus'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
