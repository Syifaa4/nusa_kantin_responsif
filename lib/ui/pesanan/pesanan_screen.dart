import 'package:flutter/material.dart';
import '../../domain/models/menu_item.dart';
import '../core/window_size.dart';
import '../menu/menu_view_model.dart';
import '../menu/widgets/menu_list.dart';

class PesananScreen extends StatelessWidget {
  const PesananScreen({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final struk = viewModel.struk;
    final entries = viewModel.pesanan.entries.toList();

    Widget baris(String label, String nilai) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, children: [Text(label), Text(nilai, style: const TextStyle(fontWeight: FontWeight.bold))]),
        );
    Widget kartu(List<Widget> isi) => Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: isi)),
        );
    Widget pilihan(String label, bool aktif, VoidCallback onTap) =>
        ChoiceChip(label: Text(label), selected: aktif, onSelected: (_) => onTap());

    final isi = <Widget>[
      if (struk != null) ...[
        const Icon(Icons.check_circle, size: 72, color: Colors.green),
        Text('Pesanan berhasil dibuat', textAlign: TextAlign.center, style: text.titleLarge),
        const SizedBox(height: 12),
        kartu([
          baris('No. transaksi', struk.nomor),
          baris('Waktu', '${struk.waktu.day}/${struk.waktu.month}/${struk.waktu.year} ${struk.waktu.hour}:${'${struk.waktu.minute}'.padLeft(2, '0')}'),
          baris('Layanan', struk.layanan),
          baris('Pembayaran', struk.bayar),
          const Divider(),
          for (final (m, n, note) in struk.items) ...[
            baris('$n × ${m.nama}', rupiah(m.harga * n)),
            Text(note.isEmpty ? m.penjual : '${m.penjual}\nCatatan: $note', style: const TextStyle(color: slate)),
          ],
          const Divider(),
          baris('Harga', rupiah(struk.subtotal)),
          baris('Ongkos antar', rupiah(struk.ongkir)),
          baris('Total', rupiah(struk.subtotal + struk.ongkir)),
        ]),
      ] else if (entries.isEmpty)
        const Text('Belum ada pesanan. Pilih makanan di tab Menu.')
      else ...[
        for (final MapEntry(key: m, value: n) in entries)
          kartu([
            Row(children: [
              FotoMenu(m, width: 56, height: 56),
              const SizedBox(width: 12),
              Expanded(child: Text('${m.nama}\n${m.penjual}')),
            ]),
            if (viewModel.catatan[m] != null) Text('Catatan: ${viewModel.catatan[m]}', style: const TextStyle(color: slate)),
            Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(rupiah(m.harga * n)),
              IconButton(tooltip: 'Kurangi', onPressed: () => viewModel.kurangi(m), icon: const Icon(Icons.remove_circle)),
              Text('$n'),
              IconButton(tooltip: 'Tambah', onPressed: () => viewModel.tambah(m), icon: const Icon(Icons.add_circle)),
            ]),
          ]),
        kartu([
          Wrap(spacing: 8, runSpacing: 8, children: [
            pilihan('Dine in', !viewModel.bawaPulang, () => viewModel.atur(bawaPulang: false)),
            pilihan('Takeaway', viewModel.bawaPulang, () => viewModel.atur(bawaPulang: true)),
          ]),
          const Divider(),
          Wrap(spacing: 8, runSpacing: 8, children: [
            pilihan('Ambil sendiri', !viewModel.diantar, () => viewModel.atur(diantar: false)),
            pilihan('Diantar', viewModel.diantar, () => viewModel.atur(diantar: true)),
          ]),
          if (viewModel.diantar)
            TextFormField(
              initialValue: viewModel.lokasi,
              onChanged: (v) => viewModel.lokasi = v,
              decoration: const InputDecoration(labelText: 'Meja atau ruangan'),
            ),
          const Divider(),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final b in ['Tunai', 'QRIS']) pilihan(b, viewModel.bayar == b, () => viewModel.atur(bayar: b)),
          ]),
        ]),
        kartu([
          baris('Harga', rupiah(viewModel.total)),
          baris('Ongkos antar', rupiah(viewModel.ongkir)),
          baris('Total', rupiah(viewModel.total + viewModel.ongkir)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              if (viewModel.diantar && viewModel.lokasi.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi meja atau ruangan dulu')));
                return;
              }
              viewModel.buatPesanan();
            },
            child: const Text('Buat pesanan'),
          ),
        ]),
      ],
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 16),
          children: [
            Text('Pesananmu', style: text.headlineMedium?.copyWith(color: navy, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            ...isi,
          ],
        ),
      ),
    );
  }
}
