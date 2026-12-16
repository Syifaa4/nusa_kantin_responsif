class MenuItem {
  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
    this.penjual = 'Kantin Pusat',
  });

  final String id;
  final String nama;
  final String kategori;
  final int harga;
  final String deskripsi;
  final String penjual;
}

String rupiah(int nilai) =>
    'Rp ${nilai.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}';
