// The list "On this page", as every design system has it.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => StreamlineApp(home: home),
  contents: (page) => StreamlineContents(child: page),
  heading: (title) => StreamlineSectionHeader(title: title),
  pagePadding: 20,
);
