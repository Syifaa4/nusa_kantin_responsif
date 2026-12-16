import 'package:flutter/material.dart';
import '../../domain/models/menu_item.dart';
import '../core/window_size.dart';
import 'menu_view_model.dart';
import 'widgets/menu_detail.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_list.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  void _tambah(BuildContext context, MenuItem m, int jumlah, String catatan) {
    viewModel.tambah(m, jumlah, catatan);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${m.nama} ditambahkan'), duration: const Duration(seconds: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final size = windowSizeOf(context);
    final header = Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('NusaKantin', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: navy, fontWeight: FontWeight.w900)),
        const Text('Mau makan apa hari ini?'),
        const SizedBox(height: 12),
        const Card(
          color: Colors.white,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Row(children: [
              CircleAvatar(radius: 24, child: Text('AD', textScaler: TextScaler.noScaling)),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(text: 'Alexander Draco ', style: TextStyle(fontWeight: FontWeight.bold), children: [
                    WidgetSpan(child: Icon(Icons.verified, size: 18, color: Colors.blue)),
                  ])),
                  Text("Teknik Informatika '22", style: TextStyle(color: slate)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [navy, Color(0xFF3F66A8)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Gratis antar 🛵', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
            Text('Untuk belanja mulai Rp 30.000', style: TextStyle(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final k in viewModel.daftarKategori)
            ChoiceChip(label: Text(k), selected: k == viewModel.kategori, onSelected: (_) => viewModel.pilihKategori(k)),
        ]),
      ]),
    );

    void bukaDetail(MenuItem m) => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (sheet) => MenuDetail(
            item: m,
            onAdd: (jumlah, catatan) {
              Navigator.pop(sheet);
              _tambah(context, m, jumlah, catatan);
            },
          ),
        );

    if (size == WindowSize.compact) {
      return MenuList(header: header, items: viewModel.menu, onAdd: bukaDetail, onTap: bukaDetail);
    }
    final dipilih = viewModel.dipilih;
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: MenuGrid(header: header, items: viewModel.menu, selected: dipilih, onTap: viewModel.pilih)),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
        child: SizedBox(
          width: size == WindowSize.expanded ? 360 : 248,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: MenuDetail(
              key: ValueKey(dipilih.id),
              item: dipilih,
              onAdd: (jumlah, catatan) => _tambah(context, dipilih, jumlah, catatan),
            ),
          ),
        ),
      ),
    ]);
  }
}
