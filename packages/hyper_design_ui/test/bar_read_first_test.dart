// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => HyperApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => Column(
      children: [
        HyperAppBar(title: Text(title), actions: actions),
        Expanded(child: SingleChildScrollView(child: body)),
      ],
    ),
  );
}
