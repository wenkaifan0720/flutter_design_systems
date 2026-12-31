// testKeySigns on plain text: a design system that sets its text through
// RawTypeface passes.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  Widget app(Widget home, {String? family}) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
    builder: (context, child) => DefaultTextStyle(
      style: RawTypeface(family: family).apply(const TextStyle(fontSize: 14)),
      child: child!,
    ),
    home: home,
  );
  testKeySigns(
    app: app,
    ownTypeface: (home) => app(home, family: 'Mine'),
  );
}
