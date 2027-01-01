// The list "On this page", as every design system has it.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => NothingApp(home: home),
  contents: (page) => NothingContents(child: page),
  heading: (title) => NothingSectionHeader(title: Text(title)),
  pagePadding: 12,
);
