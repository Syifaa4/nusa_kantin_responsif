import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/window_size.dart';
import 'menu_list.dart';

class MenuDetail extends StatefulWidget {
  const MenuDetail({super.key, required this.item, required this.onAdd});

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
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, constraints) {
      final ukuran = (constraints.maxWidth * 0.6).clamp(120.0, 240.0);
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(color: cream, child: FotoMenu(item, height: ukuran)),
          const SizedBox(height: 12),
          Text(item.kategori, style: text.labelLarge?.copyWith(color: slate)),
          Text(item.nama, style: text.headlineSmall?.copyWith(color: navy, fontWeight: FontWeight.bold)),
          Text('🏪 ${item.penjual}'),
          const SizedBox(height: 8),
          Text(item.deskripsi),
          const SizedBox(height: 16),
          Text(rupiah(item.harga), style: text.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _catatan,
            decoration: const InputDecoration(labelText: 'Catatan', hintText: 'Contoh: pedasnya sedang', border: OutlineInputBorder()),
          ),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            IconButton(tooltip: 'Kurangi', onPressed: _jumlah > 1 ? () => setState(() => _jumlah--) : null, icon: const Icon(Icons.remove_circle)),
            Text('$_jumlah', style: text.titleLarge),
            IconButton(tooltip: 'Tambah porsi', onPressed: () => setState(() => _jumlah++), icon: const Icon(Icons.add_circle)),
          ]),
          FilledButton(
            onPressed: () => widget.onAdd(_jumlah, _catatan.text),
            child: Text('Tambah ${rupiah(item.harga * _jumlah)}', textAlign: TextAlign.center),
          ),
        ]),
      );
    });
  }
}
