// The list "On this page", as every design system has it.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => StudioApp(home: home),
  contents: (page) => StudioContents(child: page),
  heading: (title) => StudioSectionHeader(Text(title)),
  pagePadding: 12,
);
