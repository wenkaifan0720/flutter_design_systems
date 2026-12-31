// A screen reader reads the app bar before the page.
import 'package:flutter/widgets.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/reading_order.dart';

void main() {
  testBarReadFirst(
    app: (home) => PixelApp(brightness: Brightness.light, home: home),
    page: (title, actions, body) => Column(
      children: [
        PixelAppBar(title: Text(title), actions: actions),
        Expanded(child: SingleChildScrollView(child: body)),
      ],
    ),
  );
}
