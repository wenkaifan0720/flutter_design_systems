import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// On a Mac a click with Control is a right click.
void main() {
  Future<void> controlClick(WidgetTester t, Offset at) async {
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.tapAt(at, kind: PointerDeviceKind.mouse);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
  }

  Widget app(Widget home) => WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
    home: Center(child: home),
  );

  for (final (platform, right) in [
    (TargetPlatform.macOS, true),
    (TargetPlatform.windows, false),
    (TargetPlatform.linux, false),
  ]) {
    final only = TargetPlatformVariant.only(platform);

    testWidgets('it ${right ? 'opens a context menu' : 'is a click'}', (
      t,
    ) async {
      var clicks = 0;
      await t.pumpWidget(
        app(
          RawContextMenu(
            menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
            itemBuilder: (context, entry, level, states) => Text(entry.label),
            surfaceBuilder: (context, info, items) =>
                Column(mainAxisSize: MainAxisSize.min, children: items),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => clicks++,
              child: const SizedBox(width: 200, height: 100),
            ),
          ),
        ),
      );
      await controlClick(t, t.getCenter(find.byType(RawContextMenu)));
      expect(find.text('Copy'), right ? findsOne : findsNothing);
      expect(clicks, right ? 0 : 1);
      if (!right) return;
      // Again, at another place: it goes there.
      final was = t.getTopLeft(find.text('Copy'));
      final area = t.getRect(find.byType(RawContextMenu));
      await controlClick(t, area.topLeft + const Offset(4, 4));
      expect(find.text('Copy'), findsOne);
      expect(t.getTopLeft(find.text('Copy')).dy, lessThan(was.dy));
    }, variant: only);

    testWidgets(
      'in a field it ${right ? 'opens its menu, with the word '
                'chosen' : 'is a click'}',
      (t) async {
        final text = TextEditingController(text: 'Lisbon');
        addTearDown(text.dispose);
        await t.pumpWidget(
          app(
            SizedBox(
              width: 200,
              child: RawTextField(
                controller: text,
                contextMenuBuilder: (context, field) => const Text('Menu'),
              ),
            ),
          ),
        );
        final field = t.getRect(find.byType(EditableText));
        await controlClick(t, field.centerLeft + const Offset(20, 0));
        expect(find.text('Menu'), right ? findsOne : findsNothing);
        expect(text.selection.isCollapsed, !right);
      },
      variant: only,
    );

    testWidgets(
      'in a field for a code it ${right ? 'opens its menu' : 'is a '
                'click'}',
      (t) async {
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => call.method == 'Clipboard.hasStrings'
              ? <String, Object?>{'value': true}
              : null,
        );
        await t.pumpWidget(
          app(
            RawOtpField(
              length: 4,
              slotBuilder: (context, box) =>
                  const SizedBox(width: 40, height: 40),
              contextMenuBuilder: (context, anchors, items) =>
                  const Text('Menu'),
            ),
          ),
        );
        await controlClick(t, t.getCenter(find.byType(RawOtpField)));
        expect(find.text('Menu'), right ? findsOne : findsNothing);
      },
      variant: only,
    );
  }
}
