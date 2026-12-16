import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/window_size.dart';

String emojiMenu(MenuItem m) =>
    const {'1': '🍛', '2': '🍜', '3': '🍗', '4': '🧆', '5': '🍌', '6': '🧋', '7': '☕', '8': '🥑'}[m.id] ?? '🍽️';

/// Foto dari `assets/images/{id}.jpg`;
/// emoji dipakai kalau fotonya belum ada.
/// 
class FotoMenu extends StatelessWidget {
  const FotoMenu(this.item, {super.key, this.width, this.height});

  final MenuItem item;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/${item.id}.jpg',
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            width: width,
            height: height,
            color: const Color(0x22FFFFFF),
            padding: const EdgeInsets.all(8),
            child: FittedBox(child: Text(emojiMenu(item))),
          ),
        ),
      );
}

class MenuList extends StatelessWidget {
  const MenuList({super.key, required this.header, required this.items, required this.onTap, required this.onAdd});

  final Widget header;
  final List<MenuItem> items;
  final ValueChanged<MenuItem> onTap;
  final ValueChanged<MenuItem> onAdd;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 16),
      itemCount: items.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return header;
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
                    Text(m.nama, style: Theme.of(context).textTheme.titleMedium),
                    Text(m.penjual, style: const TextStyle(color: slate)),
                    Text(rupiah(m.harga), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
                IconButton.filled(tooltip: 'Tambah ${m.nama}', onPressed: () => onAdd(m), icon: const Icon(Icons.add)),
              ]),
            ),
          ),
        );
      },
    );
  }
}
