// The list "On this page", as every design system has it.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => SketchApp(home: home),
  contents: (page) => SketchContents(child: page),
  heading: (title) => SketchSectionHeader(Text(title)),
  pagePadding: 16,
);
