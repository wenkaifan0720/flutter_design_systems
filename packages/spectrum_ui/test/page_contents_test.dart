// The list "On this page", as every design system has it.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => SpectrumApp(home: home),
  contents: (page) => SpectrumContents(child: page),
  heading: (title) => SpectrumSectionHeader(title: Text(title)),
  pagePadding: 16,
);
