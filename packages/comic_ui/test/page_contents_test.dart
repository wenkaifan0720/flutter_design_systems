// The list "On this page", as every design system has it.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => ComicApp(home: home),
  contents: (page) => ComicContents(child: page),
  heading: (title) => ComicSectionHeader(Text(title)),
  pagePadding: 16,
);
