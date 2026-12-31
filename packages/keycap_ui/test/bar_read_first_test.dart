// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => KeycapApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => KeycapScreen(
      topBar: KeycapAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
