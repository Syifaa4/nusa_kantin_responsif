import '../../domain/models/menu_item.dart';

class MenuRepository {
  List<MenuItem> getMenu() => const [
        MenuItem(id: '1', nama: 'Nasi Goreng', kategori: 'Makanan', penjual: 'Warung Bu Sari', harga: 15000, deskripsi: 'Nasi goreng kampung dengan telur mata sapi dan kerupuk.'),
        MenuItem(id: '2', nama: 'Mie Ayam', kategori: 'Makanan', penjual: 'Mie Ayam Pak Budi', harga: 13000, deskripsi: 'Mie kenyal, ayam kecap, sawi, dan kuah kaldu hangat.'),
        MenuItem(id: '3', nama: 'Ayam Geprek', kategori: 'Makanan', penjual: 'Warung Bu Sari', harga: 17000, deskripsi: 'Ayam renyah digeprek sambal bawang, disajikan dengan nasi.'),
        MenuItem(id: '4', nama: 'Tahu Crispy', kategori: 'Camilan', penjual: 'Gorengan Mang Asep', harga: 8000, deskripsi: 'Tahu goreng tepung yang renyah dengan saus sambal.'),
        MenuItem(id: '5', nama: 'Pisang Goreng', kategori: 'Camilan', penjual: 'Gorengan Mang Asep', harga: 10000, deskripsi: 'Pisang manis berbalut tepung, ditabur gula halus.'),
        MenuItem(id: '6', nama: 'Es Teh Manis', kategori: 'Minuman', penjual: 'Kedai Teh Rina', harga: 5000, deskripsi: 'Teh melati dingin, teman makan siang.'),
        MenuItem(id: '7', nama: 'Kopi Susu', kategori: 'Minuman', penjual: 'Kedai Teh Rina', harga: 12000, deskripsi: 'Espresso, susu segar, dan gula aren.'),
        MenuItem(id: '8', nama: 'Jus Alpukat', kategori: 'Minuman', penjual: 'Kedai Teh Rina', harga: 14000, deskripsi: 'Alpukat kental dengan susu cokelat.'),
      ];
}
