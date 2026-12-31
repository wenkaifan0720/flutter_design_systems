// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => CarbonApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => CarbonScreen(
      topBar: CarbonAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
