// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => RetroDesktopApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
