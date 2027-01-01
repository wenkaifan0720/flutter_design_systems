// testFieldMenu on a text field drawn here.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/field_menu.dart';

void main() {
  testFieldMenu(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    field: (controller) => RawTextField(controller: controller),
  );

  // Else a test that comes after it in the same program finds a clipboard there.
  testWidgets('gives the clipboard back', (tester) async {
    expect(
      tester.binding.defaultBinaryMessenger.checkMockMessageHandler(
        SystemChannels.platform.name,
        null,
      ),
      isTrue,
    );
  });
}
