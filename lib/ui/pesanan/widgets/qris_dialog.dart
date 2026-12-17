import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../domain/models/menu_item.dart';
import '../../core/app_strings.dart';
import '../../core/window_size.dart';

/// Dialog pembayaran QRIS **dummy**: kode QR hanya gambar contoh (tidak bisa
/// di-scan) dan tombol "simulasikan" menggantikan konfirmasi dari bank.
/// Mengembalikan `true` lewat `Navigator.pop` kalau pembayaran "berhasil".
class QrisDialog extends StatefulWidget {
  const QrisDialog({super.key, required this.t, required this.total, required this.referensi});

  final AppStrings t;
  final int total;
  final String referensi;

  @override
  State<QrisDialog> createState() => _QrisDialogState();
}

class _QrisDialogState extends State<QrisDialog> {
  static const _durasi = 300; // detik
  int _sisa = _durasi;
  int _versi = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  void _mulai() {
    _timer?.cancel();
    _sisa = _durasi;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _sisa--;
        if (_sisa <= 0) {
          _sisa = 0;
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _waktu => '${_sisa ~/ 60}:${'${_sisa % 60}'.padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final text = Theme.of(context).textTheme;
    final kedaluwarsa = _sisa == 0;
    return Dialog(
      backgroundColor: cream,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Image.asset(
                'assets/images/logo_icon.png',
                height: 36,
                errorBuilder: (_, _, _) => const Icon(Icons.ramen_dining, color: navy),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(t.qrisJudul, style: text.titleLarge?.copyWith(color: navy, fontWeight: FontWeight.w900))),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFFFFE9B5), borderRadius: BorderRadius.circular(12)),
              child: Text(t.qrisSimulasi, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6B4A00))),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(builder: (context, c) {
              final sisi = math.min(c.maxWidth, 220.0);
              return Center(
                child: Container(
                  width: sisi,
                  height: sisi,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Opacity(
                    opacity: kedaluwarsa ? 0.2 : 1,
                    child: Stack(alignment: Alignment.center, children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: DummyQrPainter(seed: '${widget.referensi}-$_versi'.hashCode, color: navy),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: const Text('QRIS', textScaler: TextScaler.noScaling, style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
                      ),
                    ]),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            Text(t.qrisPetunjuk, textAlign: TextAlign.center, style: const TextStyle(color: slate)),
            const SizedBox(height: 12),
            Text(t.qrisJumlah, textAlign: TextAlign.center, style: const TextStyle(color: slate)),
            Text(rupiah(widget.total), textAlign: TextAlign.center, style: text.headlineSmall?.copyWith(color: navy, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              kedaluwarsa ? t.qrisKedaluwarsa : t.qrisSisa(_waktu),
              textAlign: TextAlign.center,
              style: TextStyle(color: kedaluwarsa ? Colors.red : slate, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (kedaluwarsa)
              FilledButton(
                key: const Key('qris-ulang'),
                onPressed: () => setState(() {
                  _versi++;
                  _mulai();
                }),
                child: Text(t.qrisUlang, textAlign: TextAlign.center),
              )
            else
              FilledButton(
                key: const Key('qris-bayar'),
                onPressed: () => Navigator.pop(context, true),
                child: Text(t.qrisSudahBayar, textAlign: TextAlign.center),
              ),
            TextButton(
              key: const Key('qris-batal'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.batal),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Menggambar pola mirip QR (dummy): tiga penanda sudut + modul acak yang
/// ditentukan oleh [seed], jadi selalu sama untuk pesanan yang sama.
class DummyQrPainter extends CustomPainter {
  DummyQrPainter({required this.seed, required this.color});

  static const _n = 29;
  final int seed;
  final Color color;

  bool _penanda(int r, int c) {
    for (final (or, oc) in const [(0, 0), (0, _n - 7), (_n - 7, 0)]) {
      final lr = r - or;
      final lc = c - oc;
      if (lr >= 0 && lr < 7 && lc >= 0 && lc < 7) {
        final luar = lr == 0 || lr == 6 || lc == 0 || lc == 6;
        final dalam = lr >= 2 && lr <= 4 && lc >= 2 && lc <= 4;
        return luar || dalam;
      }
    }
    return false;
  }

  bool _zonaPenanda(int r, int c) {
    for (final (or, oc) in const [(0, 0), (0, _n - 7), (_n - 7, 0)]) {
      final lr = r - or;
      final lc = c - oc;
      if (lr >= -1 && lr <= 7 && lc >= -1 && lc <= 7) return true;
    }
    return false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.shortestSide / _n;
    final cat = Paint()
      ..color = color
      ..isAntiAlias = false;
    var s = seed & 0x7fffffff;
    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        s = (s * 1103515245 + 12345) & 0x7fffffff;
        final gelap = _zonaPenanda(r, c) ? _penanda(r, c) : ((s >> 16) & 3) != 0 && ((s >> 18) & 1) == 1;
        if (gelap) canvas.drawRect(Rect.fromLTWH(c * m, r * m, m, m), cat);
      }
    }
  }

  @override
  bool shouldRepaint(DummyQrPainter old) => old.seed != seed || old.color != color;
}
