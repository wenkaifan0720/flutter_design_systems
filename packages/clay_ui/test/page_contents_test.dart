// The list "On this page", as every design system has it.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => ClayApp(home: home),
  contents: (page) => ClayContents(child: page),
  heading: (title) => ClaySectionHeader(Text(title)),
  pagePadding: 16,
);
