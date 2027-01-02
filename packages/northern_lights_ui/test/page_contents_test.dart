// The list "On this page", as every design system has it.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => AuroraApp(home: home),
  contents: (page) => AuroraContents(child: page),
  heading: (title) => AuroraSectionHeader(title: Text(title)),
  pagePadding: 20,
);
