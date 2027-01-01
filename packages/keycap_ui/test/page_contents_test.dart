// The list "On this page", as every design system has it.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => KeycapApp(home: home),
  contents: (page) => KeycapContents(child: page),
  heading: (title) => KeycapSectionHeader(Text(title)),
  pagePadding: 16,
);
