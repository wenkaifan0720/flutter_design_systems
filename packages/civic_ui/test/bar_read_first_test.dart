// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => CivicApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => CivicScaffold(
      topBar: CivicTopBar(title: Text(title), actions: actions),
      body: SingleChildScrollView(child: body),
    ),
  );
}
