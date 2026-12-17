class MenuItem {
  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
    this.penjual = 'Kantin Pusat',
    this.namaEn,
    this.deskripsiEn,
    this.gambar,
  });

  final String id;
  final String nama;

  /// Kunci kategori (selalu bahasa Indonesia): Makanan, Camilan, Minuman.
  /// Label tampilannya diterjemahkan di `AppStrings.kategori`.
  final String kategori;
  final int harga;
  final String deskripsi;
  final String penjual;

  /// Terjemahan Inggris (opsional; kalau kosong dipakai teks Indonesia).
  final String? namaEn;
  final String? deskripsiEn;

  /// Sumber gambar (opsional). Isi dengan link `https://...` untuk foto dari
  /// internet, atau path asset, mis. `assets/images/nasi_goreng.jpg`.
  /// Kalau kosong dipakai `assets/images/{id}.jpg`, dan kalau file itu juga
  /// tidak ada, ditampilkan emoji.
  final String? gambar;

  String namaLokal(bool inggris) => inggris ? (namaEn ?? nama) : nama;
  String deskripsiLokal(bool inggris) => inggris ? (deskripsiEn ?? deskripsi) : deskripsi;
}

String rupiah(int nilai) =>
    'Rp ${nilai.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}';
