// The list "On this page", as every design system has it.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => CyberdeckApp(home: home),
  contents: (page) => CyberdeckContents(child: page),
  heading: (title) => CyberdeckSectionHeader(title: Text(title)),
  pagePadding: 16,
);
