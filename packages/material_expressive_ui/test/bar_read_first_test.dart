// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => ExpressiveApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
