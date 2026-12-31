// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => ApplianceApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => ApplianceScreen(
      topBar: ApplianceAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
