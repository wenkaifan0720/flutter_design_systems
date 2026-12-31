// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => FrostedApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => FrostedScaffold(
      topBar: FrostedAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
