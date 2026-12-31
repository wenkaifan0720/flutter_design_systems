// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => MinimalApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => MinimalScaffold(
      topBar: MinimalAppBar(title: title, actions: actions),
      body: body,
    ),
  );
}
