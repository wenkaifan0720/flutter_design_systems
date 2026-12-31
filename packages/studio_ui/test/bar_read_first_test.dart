// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => StudioApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => StudioScreen(
      topBar: StudioAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
