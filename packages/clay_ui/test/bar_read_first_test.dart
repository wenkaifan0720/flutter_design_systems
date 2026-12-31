// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => ClayApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => ClayScreen(
      topBar: ClayTopBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
