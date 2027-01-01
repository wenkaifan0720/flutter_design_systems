// The list "On this page", as every design system has it.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => ExpressiveApp(home: home),
  contents: (page) => ExpressiveContents(child: page),
  heading: (title) => ExpressiveSectionHeader(Text(title)),
  pagePadding: 16,
);
