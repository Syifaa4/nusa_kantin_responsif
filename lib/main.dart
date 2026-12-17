import 'dart:ui';
import 'package:flutter/material.dart';
import 'data/repositories/menu_repository.dart';
import 'ui/core/app_top_bar.dart';
import 'ui/core/window_size.dart';
import 'ui/menu/menu_screen.dart';
import 'ui/menu/menu_view_model.dart';
import 'ui/pesanan/pesanan_screen.dart';

void main() => runApp(const NusaKantinApp());

class NusaKantinApp extends StatelessWidget {
  /// [viewModel] opsional, dipakai untuk pengujian agar state awal bisa diatur.
  const NusaKantinApp({super.key, this.viewModel});

  final MenuViewModel? viewModel;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Nusa Canteen',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, surface: cream),
          scaffoldBackgroundColor: cream,
        ),
        home: AppShell(viewModel: viewModel),
      );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.viewModel});

  final MenuViewModel? viewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final MenuViewModel _vm = widget.viewModel ?? MenuViewModel(MenuRepository());
  int _tab = 0;

  @override
  void dispose() {
    if (widget.viewModel == null) _vm.dispose();
    super.dispose();
  }

  void _pindah(int i) => setState(() => _tab = i);

  Widget _ikonPesanan(IconData icon) =>
      Badge(isLabelVisible: _vm.jumlahItem > 0, label: Text('${_vm.jumlahItem}'), child: Icon(icon));

  @override
  Widget build(BuildContext context) {
    final compact = windowSizeOf(context) == WindowSize.compact;
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final page = _tab == 0
            ? MenuScreen(viewModel: _vm)
            : PesananScreen(viewModel: _vm, onKeMenu: () => _pindah(0));
        return Scaffold(
          extendBody: true, // konten lewat di belakang nav kaca
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              AppTopBar(lang: _vm.lang, onLang: _vm.ubahBahasa),
              Expanded(child: compact ? page : Row(children: [_rail(), Expanded(child: page)])),
            ]),
          ),
          bottomNavigationBar: compact ? _bar() : null,
        );
      },
    );
  }

  Widget _bar() {
    final t = _vm.t;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Glass(
        child: NavigationBar(
          height: 72,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedIndex: _tab,
          onDestinationSelected: _pindah,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.restaurant_menu), label: t.menu),
            NavigationDestination(icon: _ikonPesanan(Icons.receipt_long_outlined), label: t.pesanan),
          ],
        ),
      ),
    );
  }

  Widget _rail() {
    final t = _vm.t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Glass(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: IntrinsicHeight(
                child: NavigationRail(
                  backgroundColor: Colors.transparent,
                  labelType: NavigationRailLabelType.all,
                  groupAlignment: 0,
                  selectedIndex: _tab,
                  onDestinationSelected: _pindah,
                  destinations: [
                    NavigationRailDestination(icon: const Icon(Icons.restaurant_menu), label: Text(t.menu)),
                    NavigationRailDestination(icon: _ikonPesanan(Icons.receipt_long_outlined), label: Text(t.pesanan)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Efek kaca: blur latar + lapisan putih transparan + garis tepi.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
            ),
            child: Material(color: Colors.white.withValues(alpha: 0.45), child: child),
          ),
        ),
      );
}
