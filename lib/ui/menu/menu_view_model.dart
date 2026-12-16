import 'package:flutter/foundation.dart';
import '../../data/repositories/menu_repository.dart';
import '../../domain/models/menu_item.dart';

class Struk {
  Struk({required this.items, required this.layanan, required this.bayar, required this.subtotal, required this.ongkir})
      : waktu = DateTime.now();

  final List<(MenuItem, int, String)> items;
  final String layanan;
  final String bayar;
  final int subtotal;
  final int ongkir;
  final DateTime waktu;
  String get nomor => 'NK-${waktu.millisecondsSinceEpoch % 1000000}';
}

class MenuViewModel extends ChangeNotifier {
  MenuViewModel(MenuRepository repository) : _semua = repository.getMenu();

  final List<MenuItem> _semua;
  final Map<MenuItem, int> _pesanan = {};
  final Map<MenuItem, String> catatan = {};
  String kategori = 'Semua';
  bool bawaPulang = false;
  bool diantar = false;
  String lokasi = '';
  String bayar = 'Tunai';
  Struk? struk;
  MenuItem? _dipilih;

  List<String> get daftarKategori => ['Semua', ...{for (final m in _semua) m.kategori}];
  List<MenuItem> get menu => kategori == 'Semua'
      ? _semua
      : _semua.where((m) => m.kategori == kategori).toList();
  MenuItem get dipilih => _dipilih ?? menu.first;
  Map<MenuItem, int> get pesanan => Map.unmodifiable(_pesanan);
  int get jumlahItem => _pesanan.values.fold(0, (a, b) => a + b);
  int get total => _pesanan.entries.fold(0, (a, e) => a + e.key.harga * e.value);

  void pilihKategori(String value) {
    kategori = value;
    _dipilih = null;
    notifyListeners();
  }

  void pilih(MenuItem item) {
    _dipilih = item;
    notifyListeners();
  }

  int get ongkir => !diantar || total >= 30000 ? 0 : 3000;

  void tambah(MenuItem item, [int jumlah = 1, String note = '']) {
    _pesanan.update(item, (n) => n + jumlah, ifAbsent: () => jumlah);
    if (note.trim().isNotEmpty) catatan[item] = note.trim();
    struk = null;
    notifyListeners();
  }

  void atur({bool? bawaPulang, bool? diantar, String? bayar}) {
    this.bawaPulang = bawaPulang ?? this.bawaPulang;
    this.diantar = diantar ?? this.diantar;
    this.bayar = bayar ?? this.bayar;
    notifyListeners();
  }

  void buatPesanan() {
    final jenis = bawaPulang ? 'Takeaway' : 'Dine in';
    final cara = diantar ? 'Diantar ke $lokasi' : 'Ambil sendiri';
    struk = Struk(
      items: [for (final e in _pesanan.entries) (e.key, e.value, catatan[e.key] ?? '')],
      layanan: '$jenis, $cara',
      bayar: bayar,
      subtotal: total,
      ongkir: ongkir,
    );
    _pesanan.clear();
    catatan.clear();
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
}
