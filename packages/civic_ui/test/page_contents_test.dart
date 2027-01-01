// The list "On this page", as every design system has it.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => CivicApp(home: home),
  contents: (page) => CivicInPageNavigation(child: page),
  heading: (title) => CivicSectionHeader(title: Text(title)),
  pagePadding: 20,
);
