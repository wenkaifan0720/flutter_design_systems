// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => NeumorphicApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}
