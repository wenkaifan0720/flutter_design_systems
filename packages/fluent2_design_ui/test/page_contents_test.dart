// The list "On this page", as every design system has it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => Fluent2App(home: home),
  contents: (page) => Fluent2Contents(child: page),
  heading: (title) => Fluent2SectionHeader(Text(title)),
  pagePadding: 16,
);
