// What a button or a field opens goes as it came: with a movement if it came with
// one, and without standing still first.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => ExpressiveApp(home: home),
  parts: {
    'a split button': () => ExpressiveSplitButton(
      const Text('Save'),
      onPressed: () {},
      menu: (context, close) => ExpressiveMenuSurface(
        groups: [
          ExpressiveMenuGroup([
            ExpressiveMenuItem(const Text('Save a copy'), onPressed: close),
          ]),
        ],
      ),
    ),
  },
);
