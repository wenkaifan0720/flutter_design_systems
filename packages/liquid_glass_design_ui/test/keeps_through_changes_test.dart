import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  final phone = TargetPlatformVariant.only(TargetPlatform.iOS),
      mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets(
    'a slider takes the rest of the drag and the next one when an icon appears',
    (t) async {
      var value = .5;
      final ends = <double>[];
      await t.pumpWidget(
        GlassApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, set) => GlassSlider(
                  value: value,
                  minIcon: value == .5
                      ? null
                      : const Icon(CupertinoIcons.speaker_1),
                  onChanged: (v) => set(() => value = v),
                  onChangeEnd: ends.add,
                ),
              ),
            ),
          ),
        ),
      );
      final line = t.getRect(find.byType(GlassSlider));
      final finger = await t.startGesture(line.center);
      await finger.moveBy(const Offset(40, 0));
      await t.pump();
      expect(find.byIcon(CupertinoIcons.speaker_1), findsOneWidget);
      await finger.moveBy(const Offset(180, 0));
      await finger.up();
      await t.pump(const Duration(seconds: 1));
      await t.dragFrom(
        line.centerRight - const Offset(18, 0),
        const Offset(-320, 0),
      );
      await t.pump();
      expect(ends, [1, 0]);
    },
    variant: phone,
  );

  Widget large(Widget home) => GlassApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(2)),
      child: child!,
    ),
    home: Align(alignment: Alignment.topCenter, child: home),
  );

  testWidgets(
    'a field keeps its words and focus as a badge comes and goes on a Mac',
    (t) async {
      Widget app(int count) => GlassApp(
        home: Center(
          child: SizedBox(
            width: 260,
            child: GlassBadge(
              count: count,
              child: const GlassTextField(semanticLabel: 'Note'),
            ),
          ),
        ),
      );
      final field = find.byType(EditableText);
      await t.pumpWidget(app(0));
      await t.enterText(field, 'Remember');
      await t.pump();
      for (final count in [1, 0]) {
        await t.pumpWidget(app(count));
        await t.pump();
        expect(find.text('1'), count == 1 ? findsOneWidget : findsNothing);
        final edit = t.widget<EditableText>(field);
        expect(edit.controller.text, 'Remember');
        expect(edit.focusNode.hasFocus, isTrue);
      }
    },
    variant: mac,
  );

  testWidgets(
    'a row still lays out a custom title beside its icon when the text grows',
    (t) async {
      Widget app(double scale) => GlassApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Center(
            child: SizedBox(
              width: 360,
              child: GlassListRow(
                leading: const Icon(CupertinoIcons.folder),
                title: LayoutBuilder(
                  builder: (context, room) =>
                      Text(room.maxWidth >= 160 ? 'Files' : '…'),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpWidget(app(1));
      final title = find.text('Files');
      final high = t.getSize(title).height;
      await t.pumpWidget(app(2));
      expect(t.takeException(), isNull);
      expect(t.getSize(title).height, greaterThan(high));
      expect(
        t.getRect(title).left,
        greaterThan(t.getRect(find.byIcon(CupertinoIcons.folder)).right),
      );
    },
    variant: phone,
  );

  testWidgets(
    'the time just typed stays on the wheels when the clock changes to twelve hours',
    (t) async {
      var time = DateTime(2026, 3, 9, 15);
      Widget app(bool h24) => GlassApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassDateWheel(
              mode: GlassDatePickerMode.time,
              value: time,
              alwaysUse24HourFormat: h24,
              onChanged: (next) => set(() => time = next),
            ),
          ),
        ),
      );
      String shown() => [
        for (final text in t.widgetList<Text>(
          find.descendant(
            of: find.byType(GlassDateWheel),
            matching: find.byType(Text),
          ),
        ))
          if (text.textSpan case final span?) span.toPlainText(),
      ].join();

      await t.pumpWidget(app(true));
      await t.tapAt(
        t.getCenter(find.byType(EditableText)) + const Offset(20, 0),
      );
      await t.pump();
      t.testTextInput.enterText('1630');
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(shown(), '16:30');
      expect((time.hour, time.minute), (16, 30));
      await t.pumpWidget(app(false));
      await t.pump(const Duration(milliseconds: 500));
      expect(t.testTextInput.isVisible, isTrue);
      expect((time.hour, time.minute), (16, 30));
      expect(shown(), '4:30');
    },
    variant: phone,
  );

  testWidgets('a finger can move after the toolbar it was holding goes away', (
    t,
  ) async {
    var presses = 0;
    await t.pumpWidget(
      large(
        GlassToolbar(
          children: [
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  label: const Text('Save'),
                  onPressed: () => presses++,
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final finger = await t.startGesture(t.getCenter(find.text('Save')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    expect(find.text('Save'), findsNWidgets(2));
    await t.pumpWidget(large(const SizedBox()));
    await t.pump();
    expect(find.text('Save'), findsNothing);
    await finger.moveBy(const Offset(20, 0));
    await finger.up();
    await t.pump();
    expect(presses, 0);
  }, variant: phone);

  testWidgets(
    'on a Mac the page keys reach the ends and the arrows stop at a named mark',
    (t) async {
      final moves = <double>[];
      Widget app(double value) => GlassApp(
        home: Center(
          child: GlassSlider(
            value: value,
            max: 100,
            ticks: const [
              GlassSliderTick(2, label: 'Low'),
              GlassSliderTick(98, label: 'High'),
            ],
            autofocus: true,
            onChanged: moves.add,
          ),
        ),
      );
      await t.pumpWidget(app(96));
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await t.pumpWidget(app(4));
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
      expect(moves, [98, 100, 2, 0]);
    },
    variant: mac,
  );
}
