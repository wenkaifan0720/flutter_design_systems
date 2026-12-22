import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  late List<String> done;
  setUp(() => done = []);

  Widget field({
    bool verified = false,
    String? error,
    double width = 400,
    RawOtpController? code,
  }) => SizedBox(
    width: width,
    child: Center(
      child: GlassOtpField(
        controller: code,
        verified: verified,
        error: error,
        onCompleted: done.add,
      ),
    ),
  );

  Iterable<bool> rings(WidgetTester t) =>
      t.widgetList<Ring>(find.byType(Ring)).map((r) => r.shown);

  testWidgets(
    'typing fills the boxes in order, the box that takes the next digit is marked, the last fills it once',
    (t) async {
      final code = RawOtpController(length: 6);
      await t.pumpWidget(stage(field(code: code)));
      await t.tap(find.byType(GlassOtpField));
      await t.pump();
      await t.enterText(find.byType(EditableText), '4829');
      await t.pump();
      expect(find.text('4'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(
        rings(t).where((s) => s),
        hasLength(1),
        reason: 'one box takes the next digit',
      );
      await t.enterText(find.byType(EditableText), '482913');
      await t.pump();
      expect(done, ['482913']);
      code.dispose();
    },
  );

  testWidgets('without the focus no box is marked', (t) async {
    await t.pumpWidget(stage(field()));
    expect(rings(t).where((s) => s), isEmpty);
  });

  testWidgets('a paste fills every box', (t) async {
    final code = RawOtpController(length: 6);
    await t.pumpWidget(stage(field(code: code)));
    code.fill('12 34-56 78');
    await t.pump();
    expect(code.value, '123456');
    expect(done, ['123456']);
    code.dispose();
  });

  testWidgets(
    'a wrong code empties the boxes and says so; typing again takes the words away',
    (t) async {
      final code = RawOtpController(length: 6, initialValue: '111111');
      await t.pumpWidget(stage(field(code: code)));
      final tall = t.getSize(find.byType(GlassOtpField)).height;
      await t.pumpWidget(
        stage(field(code: code, error: 'That code is not right')),
      );
      await t.pump();
      expect(code.value, isEmpty);
      expect(
        t.getSize(find.byType(GlassOtpField)).height,
        tall,
        reason: 'nothing moves',
      );
      expect(find.text('That code is not right'), findsOneWidget);
      await t.tap(find.byType(GlassOtpField));
      await t.enterText(find.byType(EditableText), '5');
      await t.pump();
      expect(find.text('That code is not right'), findsNothing);
      code.dispose();
    },
  );

  testWidgets('a right code shows the tick and a screen reader hears it', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(field(verified: true)));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Done'), findsOneWidget);
    heard.dispose();
  });

  testWidgets('narrow and with large text the boxes shrink to fit', (t) async {
    await t.pumpWidget(stage(field(width: 300), text: 2));
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(GlassOtpField)).width, lessThanOrEqualTo(300));
  });

  testWidgets('right to left the code still reads left to right', (t) async {
    final code = RawOtpController(length: 6, initialValue: '12');
    await t.pumpWidget(stage(field(code: code), way: TextDirection.rtl));
    expect(
      t.getCenter(find.text('1')).dx,
      lessThan(t.getCenter(find.text('2')).dx),
    );
    code.dispose();
  });

  for (final keys in [false, true]) {
    testWidgets(
      'on a sheet, a code field that asks for the keyboard gets it (opened ${keys ? 'by Enter' : 'by a finger'})',
      (t) async {
        var open = false;
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: StatefulBuilder(
                builder: (context, set) => GlassSheet(
                  open: open,
                  onOpenChanged: (on) => set(() => open = on),
                  content: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 400,
                        child: Center(child: GlassOtpField(autofocus: true)),
                      ),
                      GlassButton(
                        onPressed: () {},
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                  child: GlassButton(
                    onPressed: () => set(() => open = true),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        if (keys) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          await t.tap(find.text('Open'));
        }
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(FocusManager.instance.primaryFocus?.debugLabel, 'GlassOtpField');
        await t.enterText(find.byType(EditableText), '7');
        await t.pump();
        expect(
          find.descendant(of: find.byType(Glass), matching: find.text('7')),
          findsWidgets,
        );
      },
    );
  }

  testWidgets('off, nothing types into it', (t) async {
    await t.pumpWidget(
      stage(
        const SizedBox(
          width: 400,
          child: Center(child: GlassOtpField(enabled: false)),
        ),
      ),
    );
    await t.tap(find.byType(GlassOtpField), warnIfMissed: false);
    await t.sendKeyEvent(LogicalKeyboardKey.digit1);
    await t.pump();
    expect(find.text('1'), findsNothing);
  });
}
