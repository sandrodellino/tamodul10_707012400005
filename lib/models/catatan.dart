class Catatan {
  final int id;
  final String judul;
  final String isi;
  final String tanggal; // format yyyy-MM-dd
  final String kategori;

  const Catatan({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
    required this.kategori,
  });

  factory Catatan.fromJson(Map<String, dynamic> json) {
    final tgl = (json['tanggal'] ?? '').toString();
    return Catatan(
      id: (json['id'] as num).toInt(),
      judul: (json['judul'] ?? '').toString(),
      isi: (json['isi'] ?? '').toString(),
      tanggal: tgl.length >= 10 ? tgl.substring(0, 10) : tgl,
      kategori: (json['kategori'] ?? '').toString(),
    );
  }
}
