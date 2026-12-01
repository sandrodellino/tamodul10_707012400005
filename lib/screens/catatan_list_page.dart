import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../services/api_service.dart';
import '../utils.dart';
import '../widgets/category_chip.dart';
import '../widgets/error_view.dart';
import 'catatan_detail_page.dart';
import 'catatan_form_page.dart';

class CatatanListPage extends StatefulWidget {
  const CatatanListPage({super.key});

  @override
  State<CatatanListPage> createState() => _CatatanListPageState();
}

class _CatatanListPageState extends State<CatatanListPage> {
  late Future<List<Catatan>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getAll();
  }

  void _reload() {
    setState(() {
      _future = ApiService.getAll();
    });
  }

  Future<void> _onRefresh() async {
    final f = ApiService.getAll();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {}
  }

  Future<void> _bukaDetail(Catatan c) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CatatanDetailPage(id: c.id)),
    );
    if (berubah == true && mounted) _reload();
  }

  Future<void> _bukaTambah() async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CatatanFormPage()),
    );
    if (tersimpan == true && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaTambah,
        tooltip: 'Tambah catatan',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Catatan>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final err = snapshot.error;
            final pesan = err is ApiException
                ? err.message
                : 'Terjadi kesalahan: $err';
            return ErrorView(message: pesan, onRetry: _reload);
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                children: const [
                  SizedBox(height: 160),
                  Icon(Icons.note_add_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Belum ada catatan.\nTekan tombol + untuk menambah.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final c = data[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _bukaDetail(c),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c.judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CategoryChip(kategori: c.kategori),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.isi,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.black87),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(formatTanggal(c.tanggal),
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
