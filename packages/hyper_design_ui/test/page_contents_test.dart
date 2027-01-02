// The list "On this page", as every design system has it.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => HyperApp(home: home),
  contents: (page) => HyperContents(child: page),
  heading: (title) => HyperSectionHeader(title: Text(title)),
  pagePadding: 16,
);
