enum Lang { id, en }

/// Teks aplikasi dua bahasa (Indonesia / Inggris) tanpa package tambahan.
class AppStrings {
  const AppStrings(this.lang);

  final Lang lang;
  bool get en => lang == Lang.en;

  String _t(String id, String eng) => en ? eng : id;

  // Umum
  String get appName => 'Nusa Canteen';
  String get menu => 'Menu';
  String get pesanan => _t('Pesanan', 'Orders');
  String get tagline => _t('Mau makan apa hari ini?', 'What are you eating today?');
  String get jurusan => _t("Teknik Informatika '22", "Informatics Engineering '22");
  String get cari => _t('Cari makanan atau minuman', 'Search food or drinks');
  String get tidakAda => _t('Menu tidak ditemukan', 'No menu found');
  String get coba => _t('Coba kata kunci lain.', 'Try another keyword.');
  String get bahasa => _t('Bahasa', 'Language');

  String kategori(String k) {
    const peta = {'Semua': 'All', 'Makanan': 'Food', 'Camilan': 'Snacks', 'Minuman': 'Drinks'};
    return en ? (peta[k] ?? k) : k;
  }

  // Promo
  String get promoAntarJudul => _t('Gratis antar 🛵', 'Free delivery 🛵');
  String get promoAntarIsi => _t('Untuk belanja mulai Rp 30.000', 'For orders from Rp 30.000');
  String get promoMinumJudul => _t('Segar siang ini 🧋', 'Fresh this noon 🧋');
  String get promoMinumIsi => _t('Es teh, kopi susu, dan jus alpukat', 'Iced tea, milk coffee and avocado juice');
  String get promoMakanJudul => _t('Menu favorit 🍛', 'Campus favorites 🍛');
  String get promoMakanIsi => _t('Nasi goreng, mie ayam, ayam geprek', 'Fried rice, chicken noodles, geprek');
  String get promoMejaJudul => _t('Pesan dari meja 🪑', 'Order from your table 🪑');
  String get promoMejaIsi => _t('Pilih nomor mejamu, tanpa antre', 'Pick your table number, skip the queue');

  // Detail menu
  String get catatan => _t('Catatan', 'Note');
  String get catatanHint => _t('Contoh: pedasnya sedang', 'Example: medium spicy');
  String get kurangi => _t('Kurangi', 'Decrease');
  String get tambahPorsi => _t('Tambah porsi', 'Increase');
  String tambah(String harga) => _t('Tambah $harga', 'Add $harga');
  String tambahItem(String nama) => _t('Tambah $nama', 'Add $nama');
  String ditambahkan(String nama) => _t('$nama ditambahkan', '$nama added');
  String get pilihMenu => _t('Pilih menu untuk melihat detail', 'Select a menu item to see details');

  // Pesanan
  String get pesananmu => _t('Pesananmu', 'Your order');
  String get kosong => _t('Belum ada pesanan', 'No orders yet');
  String get kosongIsi => _t('Pilih makanan di tab Menu.', 'Pick something from the Menu tab.');
  String get lihatMenu => _t('Lihat menu', 'Browse menu');
  String get jenisLayanan => _t('Jenis layanan', 'Service type');
  String get dineIn => 'Dine in';
  String get takeaway => 'Takeaway';
  String get diantar => _t('Diantar', 'Delivery');
  String get nomorMeja => _t('Nomor meja', 'Table number');
  String get pilihMeja => _t('Pilih nomor meja kamu', 'Choose your table number');
  String get mejaInfo => _t('Pesanan akan diantar ke mejamu.', 'Your order will be brought to your table.');
  String get takeawayInfo => _t('Ambil pesananmu di kasir.', 'Pick up your order at the counter.');
  String get lokasi => _t('Gedung atau ruangan', 'Building or room');
  String meja(int n) => _t('Meja $n', 'Table $n');
  String get pembayaran => _t('Pembayaran', 'Payment');
  String get tunai => _t('Tunai', 'Cash');
  String get qris => 'QRIS';
  String get tunaiInfo => _t('Bayar langsung di kasir.', 'Pay at the counter.');
  String get qrisInfo => _t('Scan kode QR (simulasi).', 'Scan a QR code (simulation).');
  String get harga => _t('Harga', 'Subtotal');
  String get ongkir => _t('Ongkos antar', 'Delivery fee');
  String get total => 'Total';
  String get buatPesanan => _t('Buat pesanan', 'Place order');
  String get bayarQris => _t('Bayar dengan QRIS', 'Pay with QRIS');
  String get isiMeja => _t('Pilih nomor meja dulu', 'Please choose a table number first');
  String get isiLokasi => _t('Isi gedung atau ruangan dulu', 'Please enter a building or room first');

  // Struk
  String get berhasil => _t('Pesanan berhasil dibuat', 'Order placed successfully');
  String get noTransaksi => _t('No. transaksi', 'Transaction no.');
  String get waktu => _t('Waktu', 'Time');
  String get layanan => _t('Layanan', 'Service');
  String get lunas => _t('Lunas (QRIS)', 'Paid (QRIS)');
  String get bayarDiKasir => _t('Tunai, bayar di kasir', 'Cash, pay at the counter');
  String get pesanLagi => _t('Pesan lagi', 'Order again');
  String catatanItem(String c) => _t('Catatan: $c', 'Note: $c');
  String get tutup => _t('Tutup', 'Close');

  // QRIS dummy
  String get qrisJudul => _t('Bayar dengan QRIS', 'Pay with QRIS');
  String get qrisSimulasi => _t('SIMULASI · bukan pembayaran asli', 'SIMULATION · not a real payment');
  String get qrisPetunjuk => _t('Scan dengan aplikasi e-wallet atau m-banking apa pun.', 'Scan with any e-wallet or mobile banking app.');
  String get qrisJumlah => _t('Total bayar', 'Amount due');
  String qrisSisa(String waktu) => _t('Berlaku $waktu', 'Valid for $waktu');
  String get qrisKedaluwarsa => _t('Kode kedaluwarsa', 'Code expired');
  String get qrisUlang => _t('Buat ulang kode', 'Generate new code');
  String get qrisSudahBayar => _t('Simulasikan pembayaran berhasil', 'Simulate successful payment');
  String get batal => _t('Batal', 'Cancel');
}
