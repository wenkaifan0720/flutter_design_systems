// The list "On this page", as every design system has it.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => OneApp(home: home),
  contents: (page) => OneContents(child: page),
  heading: (title) => OneSectionHeader(title: Text(title)),
  pagePadding: 24,
);
