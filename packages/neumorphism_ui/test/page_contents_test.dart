// The list "On this page", as every design system has it.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => NeumorphicApp(home: home),
  contents: (page) => NeumorphicContents(child: page),
  heading: (title) => NeumorphicSectionHeader(title: Text(title)),
  pagePadding: 20,
);
