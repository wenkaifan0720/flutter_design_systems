// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => Fluent2App(brightness: Brightness.light, home: home),
    page: (title, actions, body) => Fluent2Scaffold(
      topBar: Fluent2AppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
