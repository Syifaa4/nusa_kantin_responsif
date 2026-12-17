import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/app_strings.dart';
import '../../core/window_size.dart';

String emojiMenu(MenuItem m) =>
    const {'1': '🍛', '2': '🍜', '3': '🍗', '4': '🧆', '5': '🍌', '6': '🧋', '7': '☕', '8': '🥑'}[m.id] ?? '🍽️';

/// Foto menu. Urutan sumbernya:
/// 1. `item.gambar` kalau diisi (link `https://...` atau path asset),
/// 2. `assets/images/{id}.jpg`,
/// 3. emoji kalau foto tidak ada atau gagal dimuat.
class FotoMenu extends StatelessWidget {
  const FotoMenu(this.item, {super.key, this.width, this.height});

  final MenuItem item;
  final double? width;
  final double? height;

  Widget _emoji() => Container(
        width: width,
        height: height,
        color: const Color(0xFFEFE8DA),
        padding: const EdgeInsets.all(8),
        child: FittedBox(child: Text(emojiMenu(item))),
      );

  @override
  Widget build(BuildContext context) {
    final sumber = item.gambar ?? 'assets/images/${item.id}.jpg';
    final Widget gambar = sumber.startsWith('http')
        ? Image.network(
            sumber,
            width: width,
            height: height,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null ? child : _emoji(),
            errorBuilder: (_, _, _) => _emoji(),
          )
        : Image.asset(
            sumber,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _emoji(),
          );
    return ClipRRect(borderRadius: BorderRadius.circular(16), child: gambar);
  }
}

class MenuList extends StatelessWidget {
  const MenuList({
    super.key,
    required this.t,
    required this.header,
    required this.items,
    required this.onTap,
    required this.onAdd,
  });

  final AppStrings t;
  final Widget header;
  final List<MenuItem> items;
  final ValueChanged<MenuItem> onTap;
  final ValueChanged<MenuItem> onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 100),
      itemCount: items.isEmpty ? 2 : items.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return header;
        if (items.isEmpty) return TidakAda(t: t);
        final m = items[i - 1];
        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onTap(m),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                Container(
                  decoration: BoxDecoration(color: slate, borderRadius: BorderRadius.circular(16)),
                  child: FotoMenu(m, width: 76, height: 76),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.namaLokal(t.en), style: Theme.of(context).textTheme.titleMedium),
                    Text(m.penjual, style: const TextStyle(color: slate)),
                    Text(rupiah(m.harga), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
                IconButton.filled(
                  tooltip: t.tambahItem(m.namaLokal(t.en)),
                  onPressed: () => onAdd(m),
                  icon: const Icon(Icons.add),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// Tampilan saat hasil pencarian kosong.
class TidakAda extends StatelessWidget {
  const TidakAda({super.key, required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(children: [
          const Text('🔍', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(t.tidakAda, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          Text(t.coba, textAlign: TextAlign.center, style: const TextStyle(color: slate)),
        ]),
      );
}
