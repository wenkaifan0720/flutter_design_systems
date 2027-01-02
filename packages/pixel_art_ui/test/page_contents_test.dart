// The list "On this page", as every design system has it.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => PixelApp(home: home),
  contents: (page) => PixelContents(child: page),
  heading: (title) => PixelSectionHeader(Text(title)),
  pagePadding: 16,
);
