// The list "On this page", as every design system has it.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => BrutalApp(home: home),
  contents: (page) => BrutalContents(child: page),
  heading: (title) => BrutalSectionHeader(Text(title)),
  pagePadding: 16,
);
