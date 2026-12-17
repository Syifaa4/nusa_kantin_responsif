import 'package:flutter/foundation.dart';
import '../../data/repositories/menu_repository.dart';
import '../../domain/models/menu_item.dart';
import '../core/app_strings.dart';

enum Layanan { dineIn, takeaway, antar }

enum Pembayaran { tunai, qris }

enum Validasi { mejaKosong, lokasiKosong }

class Struk {
  Struk({
    required this.items,
    required this.layanan,
    required this.meja,
    required this.lokasi,
    required this.bayar,
    required this.lunas,
    required this.subtotal,
    required this.ongkir,
  }) : waktu = DateTime.now();

  final List<(MenuItem, int, String)> items;
  final Layanan layanan;
  final int? meja;
  final String lokasi;
  final Pembayaran bayar;
  final bool lunas;
  final int subtotal;
  final int ongkir;
  final DateTime waktu;
  String get nomor => 'NK-${waktu.millisecondsSinceEpoch % 1000000}';
}

class MenuViewModel extends ChangeNotifier {
  MenuViewModel(MenuRepository repository) : _semua = repository.getMenu();

  static const jumlahMeja = 20;
  static const batasGratisAntar = 30000;
  static const biayaAntar = 3000;

  final List<MenuItem> _semua;
  final Map<MenuItem, int> _pesanan = {};
  final Map<MenuItem, String> catatan = {};

  Lang lang = Lang.id;
  String kategori = 'Semua';
  String query = '';
  Layanan layanan = Layanan.dineIn;
  int? meja;
  String lokasi = '';
  Pembayaran bayar = Pembayaran.tunai;
  Struk? struk;
  MenuItem? _dipilih;

  AppStrings get t => AppStrings(lang);

  List<String> get daftarKategori => ['Semua', ...{for (final m in _semua) m.kategori}];

  List<MenuItem> get menu {
    final q = query.trim().toLowerCase();
    return [
      for (final m in _semua)
        if ((kategori == 'Semua' || m.kategori == kategori) &&
            (q.isEmpty ||
                m.nama.toLowerCase().contains(q) ||
                (m.namaEn ?? '').toLowerCase().contains(q) ||
                m.penjual.toLowerCase().contains(q)))
          m,
    ];
  }

  /// Menu yang sedang dipilih di panel detail (null kalau hasil pencarian kosong).
  MenuItem? get dipilih {
    final daftar = menu;
    if (daftar.isEmpty) return null;
    final d = _dipilih;
    return d != null && daftar.contains(d) ? d : daftar.first;
  }

  Map<MenuItem, int> get pesanan => Map.unmodifiable(_pesanan);
  int get jumlahItem => _pesanan.values.fold(0, (a, b) => a + b);
  int get total => _pesanan.entries.fold(0, (a, e) => a + e.key.harga * e.value);
  int get ongkir => layanan != Layanan.antar || total >= batasGratisAntar ? 0 : biayaAntar;

  void ubahBahasa(Lang value) {
    if (value == lang) return;
    lang = value;
    notifyListeners();
  }

  void pilihKategori(String value) {
    kategori = value;
    _dipilih = null;
    notifyListeners();
  }

  void cari(String value) {
    query = value;
    _dipilih = null;
    notifyListeners();
  }

  void pilih(MenuItem item) {
    _dipilih = item;
    notifyListeners();
  }

  void tambah(MenuItem item, [int jumlah = 1, String note = '']) {
    _pesanan.update(item, (n) => n + jumlah, ifAbsent: () => jumlah);
    if (note.trim().isNotEmpty) catatan[item] = note.trim();
    struk = null;
    notifyListeners();
  }

  void kurangi(MenuItem item) {
    final n = _pesanan[item] ?? 0;
    if (n <= 1) {
      _pesanan.remove(item);
      catatan.remove(item);
    } else {
      _pesanan[item] = n - 1;
    }
    notifyListeners();
  }

  void atur({Layanan? layanan, Pembayaran? bayar, int? meja}) {
    this.layanan = layanan ?? this.layanan;
    this.bayar = bayar ?? this.bayar;
    this.meja = meja ?? this.meja;
    notifyListeners();
  }

  /// Dicek sebelum pesanan dibuat; null berarti pesanan lengkap.
  Validasi? cekPesanan() {
    if (layanan == Layanan.dineIn && meja == null) return Validasi.mejaKosong;
    if (layanan == Layanan.antar && lokasi.trim().isEmpty) return Validasi.lokasiKosong;
    return null;
  }

  void buatPesanan({required bool lunas}) {
    struk = Struk(
      items: [for (final e in _pesanan.entries) (e.key, e.value, catatan[e.key] ?? '')],
      layanan: layanan,
      meja: layanan == Layanan.dineIn ? meja : null,
      lokasi: lokasi.trim(),
      bayar: bayar,
      lunas: lunas,
      subtotal: total,
      ongkir: ongkir,
    );
    _pesanan.clear();
    catatan.clear();
    notifyListeners();
  }

  void tutupStruk() {
    struk = null;
    notifyListeners();
  }
}
