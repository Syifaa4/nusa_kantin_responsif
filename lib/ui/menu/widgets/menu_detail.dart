import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/app_strings.dart';
import '../../core/window_size.dart';
import 'menu_list.dart';

class MenuDetail extends StatefulWidget {
  const MenuDetail({super.key, required this.t, required this.item, required this.onAdd});

  final AppStrings t;
  final MenuItem item;
  final void Function(int jumlah, String catatan) onAdd;

  @override
  State<MenuDetail> createState() => _MenuDetailState();
}

class _MenuDetailState extends State<MenuDetail> {
  final _catatan = TextEditingController();
  int _jumlah = 1;

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final t = widget.t;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, constraints) {
      final ukuran = (constraints.maxWidth * 0.6).clamp(120.0, 240.0);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FotoMenu(item, width: double.infinity, height: ukuran),
          const SizedBox(height: 12),
          Text(t.kategori(item.kategori), style: text.labelLarge?.copyWith(color: slate)),
          Text(item.namaLokal(t.en), style: text.headlineSmall?.copyWith(color: navy, fontWeight: FontWeight.bold)),
          Text('🏪 ${item.penjual}'),
          const SizedBox(height: 8),
          Text(item.deskripsiLokal(t.en)),
          const SizedBox(height: 16),
          Text(rupiah(item.harga), style: text.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _catatan,
            decoration: InputDecoration(labelText: t.catatan, hintText: t.catatanHint, border: const OutlineInputBorder()),
          ),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            IconButton(tooltip: t.kurangi, onPressed: _jumlah > 1 ? () => setState(() => _jumlah--) : null, icon: const Icon(Icons.remove_circle)),
            Text('$_jumlah', style: text.titleLarge),
            IconButton(tooltip: t.tambahPorsi, onPressed: () => setState(() => _jumlah++), icon: const Icon(Icons.add_circle)),
          ]),
          FilledButton(
            onPressed: () => widget.onAdd(_jumlah, _catatan.text),
            child: Text(t.tambah(rupiah(item.harga * _jumlah)), textAlign: TextAlign.center),
          ),
        ]),
      );
    });
  }
}
