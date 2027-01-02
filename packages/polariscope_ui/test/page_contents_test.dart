// The list "On this page", as every design system has it.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => PolariscopeApp(home: home),
  contents: (page) => PolariscopeContents(child: page),
  heading: (title) => PolariscopeSectionHeader(title),
  pagePadding: 20,
);
