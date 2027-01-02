// The list "On this page", as every design system has it.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => WeApp(home: home),
  contents: (page) => WeContents(child: page),
  heading: (title) => WeSectionHeader(title: Text(title)),
  pagePadding: 16,
);
