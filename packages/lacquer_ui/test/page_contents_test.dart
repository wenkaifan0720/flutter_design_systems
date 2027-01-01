// The list "On this page", as every design system has it.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => LacquerApp(home: home),
  contents: (page) => LacquerContents(child: page),
  heading: (title) => LacquerSectionHeader(Text(title)),
  pagePadding: 16,
);
