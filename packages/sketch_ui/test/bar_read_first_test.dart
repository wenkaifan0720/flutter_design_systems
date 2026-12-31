// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => SketchApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => SketchScreen(
      topBar: SketchAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
