// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => TermApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) =>
        TermScreen(title: Text(title), actions: actions, body: body),
  );
}
