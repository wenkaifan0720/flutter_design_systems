// The list "On this page", as every design system has it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => CarbonApp(home: home),
  contents: (page) => CarbonTableOfContents(child: page),
  heading: (title) => CarbonSectionHeader(Text(title)),
  pagePadding: 16,
);
