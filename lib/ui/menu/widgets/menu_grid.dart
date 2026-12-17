import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/app_strings.dart';
import '../../core/window_size.dart';
import 'menu_list.dart';

class MenuGrid extends StatelessWidget {
  const MenuGrid({
    super.key,
    required this.t,
    required this.header,
    required this.items,
    required this.selected,
    required this.onTap,
  });

  final AppStrings t;
  final Widget header;
  final List<MenuItem> items;
  final MenuItem? selected;
  final ValueChanged<MenuItem> onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom + 16;
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverToBoxAdapter(child: header),
      ),
      if (items.isEmpty)
        SliverToBoxAdapter(child: TidakAda(t: t))
      else
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottom),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              // Tinggi ikut membesar saat teks diperbesar.
              mainAxisExtent: 140 + MediaQuery.textScalerOf(context).scale(100),
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final m = items[i];
              return Card(
                margin: EdgeInsets.zero,
                color: m == selected ? navy : slate,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onTap(m),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: Colors.white),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: FotoMenu(m, width: double.infinity)),
                        const SizedBox(height: 8),
                        Text(m.namaLokal(t.en), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(m.penjual, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(rupiah(m.harga), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
    ]);
  }
}
