import 'package:flutter/material.dart';
import '../../domain/models/menu_item.dart';
import '../core/app_strings.dart';
import '../core/window_size.dart';
import '../menu/menu_view_model.dart';
import '../menu/widgets/menu_list.dart';
import 'widgets/qris_dialog.dart';

class PesananScreen extends StatelessWidget {
  const PesananScreen({super.key, required this.viewModel, this.onKeMenu});

  final MenuViewModel viewModel;

  /// Dipanggil oleh tombol "Lihat menu" / "Pesan lagi".
  final VoidCallback? onKeMenu;

  String _layanan(AppStrings t, Layanan l, int? meja, String lokasi) => switch (l) {
        Layanan.dineIn => meja == null ? t.dineIn : '${t.dineIn} · ${t.meja(meja)}',
        Layanan.takeaway => t.takeaway,
        Layanan.antar => '${t.diantar} · $lokasi',
      };

  Future<void> _buat(BuildContext context) async {
    final t = viewModel.t;
    final salah = viewModel.cekPesanan();
    if (salah != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(salah == Validasi.mejaKosong ? t.isiMeja : t.isiLokasi)));
      return;
    }
    if (viewModel.bayar == Pembayaran.qris) {
      final berhasil = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => QrisDialog(
          t: t,
          total: viewModel.total + viewModel.ongkir,
          referensi: 'NK-${DateTime.now().millisecondsSinceEpoch}',
        ),
      );
      if (berhasil != true) return;
      viewModel.buatPesanan(lunas: true);
    } else {
      viewModel.buatPesanan(lunas: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = viewModel.t;
    final text = Theme.of(context).textTheme;
    final struk = viewModel.struk;
    final entries = viewModel.pesanan.entries.toList();

    Widget baris(String label, String nilai, {bool tebal = true}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [Text(label), Text(nilai, style: TextStyle(fontWeight: tebal ? FontWeight.bold : FontWeight.normal))],
          ),
        );
    Widget kartu(List<Widget> isi) => Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: isi)),
        );
    Widget judul(String s) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(s, style: text.titleSmall?.copyWith(color: slate, fontWeight: FontWeight.bold)),
        );
    Widget pilihan(String label, bool aktif, VoidCallback onTap) =>
        ChoiceChip(label: Text(label), selected: aktif, onSelected: (_) => onTap());

    final isi = <Widget>[
      if (struk != null) ...[
        const Icon(Icons.check_circle, size: 72, color: Colors.green),
        Text(t.berhasil, textAlign: TextAlign.center, style: text.titleLarge),
        const SizedBox(height: 12),
        if (struk.layanan == Layanan.dineIn && struk.meja != null)
          Card(
            color: navy,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t.meja(struk.meja!), textAlign: TextAlign.center, style: text.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ),
        kartu([
          baris(t.noTransaksi, struk.nomor),
          baris(t.waktu, '${struk.waktu.day}/${struk.waktu.month}/${struk.waktu.year} ${struk.waktu.hour}:${'${struk.waktu.minute}'.padLeft(2, '0')}'),
          baris(t.layanan, _layanan(t, struk.layanan, struk.meja, struk.lokasi)),
          baris(t.pembayaran, struk.lunas ? t.lunas : t.bayarDiKasir),
          const Divider(),
          for (final (m, n, note) in struk.items) ...[
            baris('$n × ${m.namaLokal(t.en)}', rupiah(m.harga * n)),
            Text(note.isEmpty ? m.penjual : '${m.penjual}\n${t.catatanItem(note)}', style: const TextStyle(color: slate)),
          ],
          const Divider(),
          baris(t.harga, rupiah(struk.subtotal)),
          baris(t.ongkir, rupiah(struk.ongkir)),
          baris(t.total, rupiah(struk.subtotal + struk.ongkir)),
        ]),
        FilledButton(
          onPressed: () {
            viewModel.tutupStruk();
            onKeMenu?.call();
          },
          child: Text(t.pesanLagi),
        ),
      ] else if (entries.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(children: [
            Image.asset(
              'assets/images/logo.png',
              height: 140,
              errorBuilder: (_, _, _) => const Icon(Icons.receipt_long_outlined, size: 72, color: slate),
            ),
            const SizedBox(height: 16),
            Text(t.kosong, textAlign: TextAlign.center, style: text.titleMedium),
            Text(t.kosongIsi, textAlign: TextAlign.center, style: const TextStyle(color: slate)),
            if (onKeMenu != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onKeMenu, child: Text(t.lihatMenu)),
            ],
          ]),
        )
      else ...[
        for (final MapEntry(key: m, value: n) in entries)
          kartu([
            Row(children: [
              FotoMenu(m, width: 56, height: 56),
              const SizedBox(width: 12),
              Expanded(child: Text('${m.namaLokal(t.en)}\n${m.penjual}')),
            ]),
            if (viewModel.catatan[m] != null) Text(t.catatanItem(viewModel.catatan[m]!), style: const TextStyle(color: slate)),
            Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(rupiah(m.harga * n)),
              IconButton(tooltip: t.kurangi, onPressed: () => viewModel.kurangi(m), icon: const Icon(Icons.remove_circle)),
              Text('$n'),
              IconButton(tooltip: t.tambahPorsi, onPressed: () => viewModel.tambah(m), icon: const Icon(Icons.add_circle)),
            ]),
          ]),
        kartu([
          judul(t.jenisLayanan),
          Wrap(spacing: 8, runSpacing: 8, children: [
            pilihan(t.dineIn, viewModel.layanan == Layanan.dineIn, () => viewModel.atur(layanan: Layanan.dineIn)),
            pilihan(t.takeaway, viewModel.layanan == Layanan.takeaway, () => viewModel.atur(layanan: Layanan.takeaway)),
            pilihan(t.diantar, viewModel.layanan == Layanan.antar, () => viewModel.atur(layanan: Layanan.antar)),
          ]),
          const SizedBox(height: 12),
          if (viewModel.layanan == Layanan.dineIn) ...[
            judul(t.pilihMeja),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var n = 1; n <= MenuViewModel.jumlahMeja; n++)
                pilihan('$n', viewModel.meja == n, () => viewModel.atur(meja: n)),
            ]),
            const SizedBox(height: 8),
            Text(viewModel.meja == null ? t.mejaInfo : '${t.meja(viewModel.meja!)} · ${t.mejaInfo}', style: const TextStyle(color: slate)),
          ] else if (viewModel.layanan == Layanan.takeaway)
            Text(t.takeawayInfo, style: const TextStyle(color: slate))
          else
            TextFormField(
              initialValue: viewModel.lokasi,
              onChanged: (v) => viewModel.lokasi = v,
              decoration: InputDecoration(labelText: t.lokasi, border: const OutlineInputBorder()),
            ),
        ]),
        kartu([
          judul(t.pembayaran),
          Wrap(spacing: 8, runSpacing: 8, children: [
            pilihan(t.tunai, viewModel.bayar == Pembayaran.tunai, () => viewModel.atur(bayar: Pembayaran.tunai)),
            pilihan(t.qris, viewModel.bayar == Pembayaran.qris, () => viewModel.atur(bayar: Pembayaran.qris)),
          ]),
          const SizedBox(height: 8),
          Text(viewModel.bayar == Pembayaran.qris ? t.qrisInfo : t.tunaiInfo, style: const TextStyle(color: slate)),
        ]),
        kartu([
          baris(t.harga, rupiah(viewModel.total)),
          baris(t.ongkir, rupiah(viewModel.ongkir)),
          baris(t.total, rupiah(viewModel.total + viewModel.ongkir)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => _buat(context),
            child: Text(viewModel.bayar == Pembayaran.qris ? t.bayarQris : t.buatPesanan, textAlign: TextAlign.center),
          ),
        ]),
      ],
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.paddingOf(context).bottom + 100),
          children: [
            Text(t.pesananmu, style: text.headlineMedium?.copyWith(color: navy, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            ...isi,
          ],
        ),
      ),
    );
  }
}
