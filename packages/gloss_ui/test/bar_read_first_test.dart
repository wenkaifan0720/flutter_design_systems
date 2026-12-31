// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => GlossApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => GlossScreen(
      topBar: GlossTopBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
