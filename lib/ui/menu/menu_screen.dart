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
      ..showSnackBar(SnackBar(content: Text(viewModel.t.ditambahkan(m.namaLokal(viewModel.t.en))), duration: const Duration(seconds: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final size = windowSizeOf(context);
    final t = viewModel.t;

    final header = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t.tagline, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: navy, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const CircleAvatar(radius: 24, child: Text('AD', textScaler: TextScaler.noScaling)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text.rich(TextSpan(text: 'Alexander Draco ', style: TextStyle(fontWeight: FontWeight.bold), children: [
                    WidgetSpan(child: Icon(Icons.verified, size: 18, color: Colors.blue)),
                  ])),
                  Text(t.jurusan, style: const TextStyle(color: slate)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        // Pencarian: ikut memfilter daftar (HP) maupun grid (tablet).
        TextFormField(
          initialValue: viewModel.query,
          onChanged: viewModel.cari,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: t.cari,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        _Promo(viewModel: viewModel),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final k in viewModel.daftarKategori)
            ChoiceChip(label: Text(t.kategori(k)), selected: k == viewModel.kategori, onSelected: (_) => viewModel.pilihKategori(k)),
        ]),
      ]),
    );

    void bukaDetail(MenuItem m) => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (sheet) => MenuDetail(
            t: t,
            item: m,
            onAdd: (jumlah, catatan) {
              Navigator.pop(sheet);
              _tambah(context, m, jumlah, catatan);
            },
          ),
        );

    if (size == WindowSize.compact) {
      return MenuList(t: t, header: header, items: viewModel.menu, onAdd: bukaDetail, onTap: bukaDetail);
    }
    final dipilih = viewModel.dipilih;
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: MenuGrid(t: t, header: header, items: viewModel.menu, selected: dipilih, onTap: viewModel.pilih)),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 4, 12, 12),
        child: SizedBox(
          width: size == WindowSize.expanded ? 360 : 248,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: dipilih == null
                ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(t.pilihMenu, textAlign: TextAlign.center)))
                : MenuDetail(
                    key: ValueKey('${dipilih.id}-${t.lang.name}'),
                    t: t,
                    item: dipilih,
                    onAdd: (jumlah, catatan) => _tambah(context, dipilih, jumlah, catatan),
                  ),
          ),
        ),
      ),
    ]);
  }
}

/// Carousel promo horizontal. Tingginya mengikuti isi (IntrinsicHeight),
/// jadi tidak overflow walau teks diperbesar.
class _Promo extends StatelessWidget {
  const _Promo({required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final t = viewModel.t;
    final promo = <(String, String, Color, String?)>[
      (t.promoAntarJudul, t.promoAntarIsi, navy, null),
      (t.promoMinumJudul, t.promoMinumIsi, const Color(0xFF3F66A8), 'Minuman'),
      (t.promoMakanJudul, t.promoMakanIsi, const Color(0xFFC8862B), 'Makanan'),
      (t.promoMejaJudul, t.promoMejaIsi, slate, null),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (judul, isi, warna, kategori) in promo)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 220,
                child: Material(
                  color: warna,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: kategori == null ? null : () => viewModel.pilihKategori(kategori),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(judul, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text(isi, style: const TextStyle(color: Colors.white)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
