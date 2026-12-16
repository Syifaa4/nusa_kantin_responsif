import 'dart:ui';
import 'package:flutter/material.dart';
import 'data/repositories/menu_repository.dart';
import 'ui/core/window_size.dart';
import 'ui/menu/menu_screen.dart';
import 'ui/menu/menu_view_model.dart';
import 'ui/pesanan/pesanan_screen.dart';

void main() => runApp(const NusaKantinApp());

class NusaKantinApp extends StatelessWidget {
  const NusaKantinApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'NusaKantin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, surface: cream),
          scaffoldBackgroundColor: cream,
        ),
        home: const AppShell(),
      );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _vm = MenuViewModel(MenuRepository());
  int _tab = 0;

  @override
  void dispose() {
    _vm.dispose();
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
        final page = _tab == 0 ? MenuScreen(viewModel: _vm) : PesananScreen(viewModel: _vm);
        return Scaffold(
          extendBody: true, // konten lewat di belakang nav kaca
          body: SafeArea(
            bottom: false,
            child: compact ? page : Row(children: [_rail(), Expanded(child: page)]),
          ),
          bottomNavigationBar: compact ? _bar() : null,
        );
      },
    );
  }

  Widget _bar() => SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Glass(
          child: NavigationBar(
            height: 72,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: _tab,
            onDestinationSelected: _pindah,
            destinations: [
              const NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
              NavigationDestination(icon: _ikonPesanan(Icons.receipt_long_outlined), label: 'Pesanan'),
            ],
          ),
        ),
      );

  Widget _rail() => Padding(
        padding: const EdgeInsets.all(12),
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
                      const NavigationRailDestination(icon: Icon(Icons.restaurant_menu), label: Text('Menu')),
                      NavigationRailDestination(icon: _ikonPesanan(Icons.receipt_long_outlined), label: const Text('Pesanan')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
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
