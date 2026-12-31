// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => BrutalApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => BrutalScreen(
      topBar: BrutalAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
