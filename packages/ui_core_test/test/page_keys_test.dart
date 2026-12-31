// testPageKeys on a page of ui_core alone.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/page_keys.dart';

void main() {
  testPageKeys(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    page: (content) =>
        RawPageKeys(child: SingleChildScrollView(child: content)),
  );
}
