// The list "On this page", as every design system has it.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() => testContents(
  app: (home) => FrostedApp(home: home),
  contents: (page) => FrostedContents(child: page),
  heading: (title) => FrostedCardHeader(Text(title)),
  pagePadding: 16,
);
