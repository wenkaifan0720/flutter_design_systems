// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => OneApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => OneScreen(
      appBar: OneSliverAppBar(title: Text(title), actions: actions),
      slivers: [SliverToBoxAdapter(child: body)],
    ),
  );
}
