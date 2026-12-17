import '../../domain/models/menu_item.dart';

class MenuRepository {
  /// Cara memasang foto asli ada di README (bagian "Mengganti foto menu").
  /// Singkatnya: taruh `1.jpg`...`8.jpg` di `assets/images/`, atau isi
  /// parameter `gambar:` dengan link `https://...` pada menu yang diinginkan.
  List<MenuItem> getMenu() => const [
        MenuItem(
          id: '1',
          nama: 'Nasi Goreng',
          namaEn: 'Fried Rice',
          kategori: 'Makanan',
          penjual: 'Warung Bu Sari',
          harga: 15000,
          deskripsi: 'Nasi goreng kampung dengan telur mata sapi dan kerupuk.',
          deskripsiEn: 'Village-style fried rice with a sunny-side-up egg and crackers.',
        ),
        MenuItem(
          id: '2',
          nama: 'Mie Ayam',
          namaEn: 'Chicken Noodles',
          kategori: 'Makanan',
          penjual: 'Mie Ayam Pak Budi',
          harga: 13000,
          deskripsi: 'Mie kenyal, ayam kecap, sawi, dan kuah kaldu hangat.',
          deskripsiEn: 'Chewy noodles with sweet soy chicken, greens and warm broth.',
        ),
        MenuItem(
          id: '3',
          nama: 'Ayam Geprek',
          namaEn: 'Smashed Fried Chicken',
          kategori: 'Makanan',
          penjual: 'Warung Bu Sari',
          harga: 17000,
          deskripsi: 'Ayam renyah digeprek sambal bawang, disajikan dengan nasi.',
          deskripsiEn: 'Crispy chicken smashed with garlic chili sambal, served with rice.',
        ),
        MenuItem(
          id: '4',
          nama: 'Tahu Crispy',
          namaEn: 'Crispy Tofu',
          kategori: 'Camilan',
          penjual: 'Gorengan Mang Asep',
          harga: 8000,
          deskripsi: 'Tahu goreng tepung yang renyah dengan saus sambal.',
          deskripsiEn: 'Crunchy battered fried tofu with chili sauce.',
        ),
        MenuItem(
          id: '5',
          nama: 'Pisang Goreng',
          namaEn: 'Fried Banana',
          kategori: 'Camilan',
          penjual: 'Gorengan Mang Asep',
          harga: 10000,
          deskripsi: 'Pisang manis berbalut tepung, ditabur gula halus.',
          deskripsiEn: 'Sweet banana in a crisp batter, dusted with powdered sugar.',
        ),
        MenuItem(
          id: '6',
          nama: 'Es Teh Manis',
          namaEn: 'Sweet Iced Tea',
          kategori: 'Minuman',
          penjual: 'Kedai Teh Rina',
          harga: 5000,
          deskripsi: 'Teh melati dingin, teman makan siang.',
          deskripsiEn: 'Chilled jasmine tea, the perfect lunch companion.',
        ),
        MenuItem(
          id: '7',
          nama: 'Kopi Susu',
          namaEn: 'Palm Sugar Milk Coffee',
          kategori: 'Minuman',
          penjual: 'Kedai Teh Rina',
          harga: 12000,
          deskripsi: 'Espresso, susu segar, dan gula aren.',
          deskripsiEn: 'Espresso, fresh milk and palm sugar.',
        ),
        MenuItem(
          id: '8',
          nama: 'Jus Alpukat',
          namaEn: 'Avocado Juice',
          kategori: 'Minuman',
          penjual: 'Kedai Teh Rina',
          harga: 14000,
          deskripsi: 'Alpukat kental dengan susu cokelat.',
          deskripsiEn: 'Thick avocado blended with chocolate milk.',
        ),
      ];
}
