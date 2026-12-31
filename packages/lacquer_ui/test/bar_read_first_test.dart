// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => LacquerApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => LacquerScreen(
      topBar: LacquerAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
