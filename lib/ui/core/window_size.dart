import 'package:flutter/widgets.dart';

enum WindowSize { compact, medium, expanded }

WindowSize windowSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) return WindowSize.compact;
  if (width < 840) return WindowSize.medium;
  return WindowSize.expanded;
}

const navy = Color(0xFF263759);
const slate = Color(0xFF545E76);
const cream = Color(0xFFF2F1EE);
