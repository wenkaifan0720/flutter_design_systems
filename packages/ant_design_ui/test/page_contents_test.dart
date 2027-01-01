// The list "On this page", as every design system has it.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => AntApp(home: home),
  contents: (page) => AntAnchor(child: page),
  heading: (title) => RawContentsHeading(label: title, child: Text(title)),
  pagePadding: 12,
);
