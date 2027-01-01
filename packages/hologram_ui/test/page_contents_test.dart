// The list "On this page", as every design system has it.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => HologramApp(home: home),
  contents: (page) => HologramContents(child: page),
  heading: (title) => HologramSectionHeader(Text(title)),
  pagePadding: 16,
);
