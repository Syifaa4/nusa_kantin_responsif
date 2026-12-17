import 'package:flutter/material.dart';
import 'app_strings.dart';
import 'window_size.dart';

/// Bar atas: logo Nusa Canteen di kiri, toggle bahasa ID / EN di kanan.
class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, required this.lang, required this.onLang});

  final Lang lang;
  final ValueChanged<Lang> onLang;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(children: [
        Image.asset(
          'assets/images/logo_icon.png',
          height: 40,
          semanticLabel: 'Nusa Canteen',
          errorBuilder: (_, _, _) => const Icon(Icons.ramen_dining, size: 36, color: navy),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'NUSA CANTEEN',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: navy,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
          ),
        ),
        const SizedBox(width: 8),
        SegmentedButton<Lang>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: const [
            ButtonSegment(value: Lang.id, label: Text('ID')),
            ButtonSegment(value: Lang.en, label: Text('EN')),
          ],
          selected: {lang},
          onSelectionChanged: (s) => onLang(s.first),
        ),
      ]),
    );
  }
}
