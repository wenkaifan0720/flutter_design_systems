// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => CyberdeckApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => CyberdeckScreen(
      topBar: CyberdeckAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
