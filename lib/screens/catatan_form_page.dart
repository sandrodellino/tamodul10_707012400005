import 'package:flutter/material.dart';

import '../config.dart';
import '../models/catatan.dart';
import '../services/api_service.dart';
import '../utils.dart';

/// Dipakai untuk TAMBAH (catatan == null) dan EDIT (catatan != null).
class CatatanFormPage extends StatefulWidget {
  final Catatan? catatan;
  const CatatanFormPage({super.key, this.catatan});

  @override
  State<CatatanFormPage> createState() => _CatatanFormPageState();
}

class _CatatanFormPageState extends State<CatatanFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();
  final _tanggalC = TextEditingController();

  DateTime? _tanggal;
  String? _kategori;
  bool _kategoriError = false;
  bool _saving = false;

  bool get _isEdit => widget.catatan != null;

  @override
  void initState() {
    super.initState();
    final c = widget.catatan;
    if (c != null) {
      _judulC.text = c.judul;
      _isiC.text = c.isi;
      _tanggal = DateTime.tryParse(c.tanggal);
      _tanggalC.text = _tanggal != null ? formatTanggal(c.tanggal) : '';
      _kategori = kategoriList.contains(c.kategori) ? c.kategori : null;
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _isiC.dispose();
    _tanggalC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
        _tanggalC.text = formatTanggal(toIsoDate(hasil));
      });
    }
  }

  Future<void> _simpan() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _kategoriError = _kategori == null);

    if (!valid || _kategori == null || _tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua input wajib diisi'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final judul = _judulC.text.trim();
    final isi = _isiC.text.trim();
    final tgl = toIsoDate(_tanggal!);

    try {
      if (_isEdit) {
        await ApiService.update(widget.catatan!.id,
            judul: judul, isi: isi, tanggal: tgl, kategori: _kategori!);
      } else {
        await ApiService.create(
            judul: judul, isi: isi, tanggal: tgl, kategori: _kategori!);
      }
      messenger.showSnackBar(SnackBar(
        content: Text(_isEdit
            ? 'Catatan berhasil diperbarui'
            : 'Catatan berhasil disimpan'),
        backgroundColor: Colors.green,
      ));
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Gagal menyimpan: ${e.message}'),
        backgroundColor: Colors.red,
      ));
      if (mounted) setState(() => _saving = false);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Gagal menyimpan: $e'),
        backgroundColor: Colors.red,
      ));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEdit ? 'Edit Catatan' : 'Tambah Catatan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // TextField - judul
              TextFormField(
                controller: _judulC,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // TextField multiline - isi
              TextFormField(
                controller: _isiC,
                enabled: !_saving,
                minLines: 5,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'Isi Catatan',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Isi catatan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              // DatePicker - tanggal
              TextFormField(
                controller: _tanggalC,
                readOnly: true,
                enabled: !_saving,
                onTap: _pilihTanggal,
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_month),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Tanggal wajib dipilih'
                    : null,
              ),
              const SizedBox(height: 16),

              // DropdownButton - kategori
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: const OutlineInputBorder(),
                  errorText:
                      _kategoriError ? 'Kategori wajib dipilih' : null,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    isDense: true,
                    value: _kategori,
                    hint: const Text('Pilih kategori'),
                    items: kategoriList
                        .map((k) =>
                            DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: _saving
                        ? null
                        : (v) => setState(() {
                              _kategori = v;
                              _kategoriError = false;
                            }),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ElevatedButton - simpan
              ElevatedButton(
                onPressed: _saving ? null : _simpan,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Catatan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
