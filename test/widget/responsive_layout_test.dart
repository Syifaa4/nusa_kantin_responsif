import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kantin/data/repositories/menu_repository.dart';
import 'package:nusa_kantin/main.dart';
import 'package:nusa_kantin/ui/core/app_strings.dart';
import 'package:nusa_kantin/ui/menu/menu_view_model.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_detail.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_grid.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_list.dart';
import 'package:nusa_kantin/ui/pesanan/widgets/qris_dialog.dart';

const hp = Size(390, 844);
const tablet = Size(1024, 768);

Future<MenuViewModel> buka(
  WidgetTester tester,
  Size size, {
  double skala = 1,
  void Function(MenuViewModel vm)? siapkan,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final vm = MenuViewModel(MenuRepository());
  addTearDown(vm.dispose);
  siapkan?.call(vm);
  await tester.pumpWidget(NusaKantinApp(viewModel: vm));
  await tester.pumpAndSettle();
  return vm;
}

Future<void> ketuk(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Untuk tombol yang membuka dialog QRIS: dialog punya timer berulang, jadi
/// `pumpAndSettle` tidak boleh dipakai sesudah dialog terbuka.
Future<void> ketukBukaDialog(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tutupDialog(WidgetTester tester, Key tombol) async {
  await tester.tap(find.byKey(tombol));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void isiKeranjang(MenuViewModel vm) {
  final menu = vm.menu;
  vm.tambah(menu[0], 2, 'tanpa kerupuk');
  vm.tambah(menu[2]);
  vm.tambah(menu[5], 3);
}

void main() {
  testWidgets('HP memakai NavigationBar dan daftar', (tester) async {
    await buka(tester, hp);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(MenuList), findsOneWidget);
    expect(find.byType(MenuGrid), findsNothing);
  });

  testWidgets('Tablet memakai NavigationRail, grid, dan detail', (tester) async {
    await buka(tester, tablet);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(MenuGrid), findsOneWidget);
    expect(find.byType(MenuDetail), findsOneWidget);
  });

  testWidgets('Toggle ID/EN mengganti bahasa di HP dan tablet', (tester) async {
    for (final size in [hp, tablet]) {
      await buka(tester, size);
      expect(find.text('Pesanan'), findsWidgets);
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Orders'), findsWidgets);
      expect(find.text('Pesanan'), findsNothing);
      await tester.tap(find.text('ID'));
      await tester.pumpAndSettle();
      expect(find.text('Pesanan'), findsWidgets);
    }
  });

  testWidgets('Pencarian memfilter menu', (tester) async {
    final vm = await buka(tester, hp);
    await tester.enterText(find.byType(TextFormField), 'kopi');
    await tester.pumpAndSettle();
    expect(vm.menu.map((m) => m.nama), ['Kopi Susu']);
    await tester.enterText(find.byType(TextFormField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.byType(TidakAda), findsOneWidget);
  });

  testWidgets('Alur pesan: pilih meja, bayar QRIS dummy, struk menampilkan meja', (tester) async {
    final vm = await buka(tester, hp);

    // Tambah menu pertama lewat tombol + dan bottom sheet detail.
    await ketuk(tester, find.byIcon(Icons.add).first);
    await ketuk(tester, find.descendant(of: find.byType(MenuDetail), matching: find.byType(FilledButton)));
    expect(vm.jumlahItem, 1);

    await ketuk(tester, find.byIcon(Icons.receipt_long_outlined));

    // Dine in tanpa meja ditolak.
    await tester.tap(find.widgetWithText(FilledButton, 'Buat pesanan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pilih nomor meja dulu'), findsOneWidget);
    expect(vm.struk, isNull);

    await ketuk(tester, find.widgetWithText(ChoiceChip, '5'));
    await ketuk(tester, find.widgetWithText(ChoiceChip, 'QRIS'));
    await ketukBukaDialog(tester, find.widgetWithText(FilledButton, 'Bayar dengan QRIS'));

    expect(find.byType(QrisDialog), findsOneWidget);
    await tutupDialog(tester, const Key('qris-bayar'));

    expect(find.byType(QrisDialog), findsNothing);
    expect(vm.struk, isNotNull);
    expect(vm.struk!.lunas, isTrue);
    expect(find.textContaining('Meja 5'), findsWidgets);
  });

  testWidgets('Batal di dialog QRIS tidak membuat pesanan', (tester) async {
    final vm = await buka(tester, hp, siapkan: (vm) {
      isiKeranjang(vm);
      vm.atur(layanan: Layanan.takeaway, bayar: Pembayaran.qris);
    });
    await ketuk(tester, find.byIcon(Icons.receipt_long_outlined));
    await ketukBukaDialog(tester, find.widgetWithText(FilledButton, 'Bayar dengan QRIS'));
    expect(find.byType(QrisDialog), findsOneWidget);
    await tutupDialog(tester, const Key('qris-batal'));
    expect(find.byType(QrisDialog), findsNothing);
    expect(vm.struk, isNull);
    expect(vm.jumlahItem, greaterThan(0));
  });

  // Tanpa overflow: ukuran layar x bahasa x teks 200% x halaman.
  for (final size in const [Size(360, 800), Size(800, 360), Size(600, 960), Size(1280, 800)]) {
    for (final lang in Lang.values) {
      testWidgets('Tanpa overflow di $size (${lang.name}) dengan teks 200%', (tester) async {
        final vm = await buka(tester, size, skala: 2, siapkan: (vm) {
          vm.ubahBahasa(lang);
          isiKeranjang(vm);
        });
        expect(tester.takeException(), isNull);

        // Halaman pesanan: dine in, takeaway, antar.
        await ketuk(tester, find.byIcon(Icons.receipt_long_outlined));
        expect(tester.takeException(), isNull);
        for (final l in Layanan.values) {
          vm.atur(layanan: l);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        // Struk setelah pesanan dibuat.
        vm.atur(layanan: Layanan.dineIn, meja: 12);
        vm.buatPesanan(lunas: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Dialog QRIS tanpa overflow di HP landscape dengan teks 200%', (tester) async {
    await buka(tester, const Size(800, 360), skala: 2, siapkan: (vm) {
      isiKeranjang(vm);
      vm.atur(layanan: Layanan.takeaway, bayar: Pembayaran.qris);
    });
    await ketuk(tester, find.byIcon(Icons.receipt_long_outlined));
    await ketukBukaDialog(tester, find.widgetWithText(FilledButton, 'Bayar dengan QRIS'));
    expect(find.byType(QrisDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tutupDialog(tester, const Key('qris-batal'));
  });
}
