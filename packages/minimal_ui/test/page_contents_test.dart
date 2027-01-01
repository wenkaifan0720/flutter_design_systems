// The list "On this page", as every design system has it.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => MinimalApp(
    home: MinimalScaffold(scroll: false, fullBleed: true, body: home),
  ),
  contents: (page) => MinimalContents(child: page),
  heading: (title) => MinimalSectionHeader(title),
  pagePadding: 18,
);
