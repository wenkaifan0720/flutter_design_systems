// The list "On this page", as every design system has it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => ApplianceApp(home: home),
  contents: (page) => ApplianceContents(child: page),
  heading: (title) => ApplianceSectionHeader(Text(title)),
  pagePadding: 16,
);
