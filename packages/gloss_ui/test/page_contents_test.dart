// The list "On this page", as every design system has it.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => GlossApp(home: home),
  contents: (page) => GlossContents(child: page),
  heading: (title) => GlossSectionHeader(child: Text(title)),
  pagePadding: 16,
);
