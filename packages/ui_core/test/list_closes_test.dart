// The list of a combobox, a tag input and mentions closes with a movement when it has one, and is of no use while it goes.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _motion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  curve: Curves.linear,
  exact: true,
);
const _surface = ValueKey('surface');
const _style = TextStyle(fontSize: 14, color: Color(0xFF101010));

Widget _app(Widget part, {RawMotionMode mode = RawMotionMode.full}) =>
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: _style,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: RawMotionScope(
        mode: mode,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 100),
            child: SizedBox(width: 240, child: part),
          ),
        ),
      ),
    );

EditableText _field(TextEditingController controller, FocusNode focusNode) =>
    EditableText(
      controller: controller,
      focusNode: focusNode,
      style: _style,
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    );

Widget _row(String words) => SizedBox(height: 40, child: Text(words));

Widget _drawn(Animation<double> animation, Widget list) => FadeTransition(
  key: _surface,
  opacity: animation,
  child: ColoredBox(color: const Color(0xFFE0E0F0), child: list),
);

class _Part extends StatefulWidget {
  const _Part(this.kind, this.motion);

  final String kind;
  final RawMotion? motion;

  @override
  State<_Part> createState() => _PartState();
}

class _PartState extends State<_Part> {
  final RawMentionsController controller = RawMentionsController();
  final FocusNode focusNode = FocusNode();
  String? value;
  List<String> values = const [];
  bool isOpen = false;

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (widget.kind) {
    'a combobox' => RawCombobox<String>(
      motion: widget.motion,
      controller: controller,
      focusNode: focusNode,
      value: value,
      options: const ['Lisbon', 'London', 'Lyon'],
      onSelected: (option) => setState(() => value = option),
      fieldBuilder: (context, field) {
        isOpen = field.isOpen;
        return _field(field.controller, field.focusNode);
      },
      optionBuilder: (context, option, states) => _row(option),
      surfaceBuilder: (context, list) =>
          _drawn(RawCombobox.animationOf(context), list),
    ),
    'a tag input' => RawTagInput<String>(
      motion: widget.motion,
      controller: controller,
      focusNode: focusNode,
      values: values,
      options: const ['Lisbon', 'London', 'Lyon'],
      onChanged: (next) => setState(() => values = next),
      tagBuilder: (context, tag, details) => Text('#$tag'),
      fieldBuilder: (context, field) {
        isOpen = field.isOpen;
        return _field(field.controller, field.focusNode);
      },
      optionBuilder: (context, option, states) => _row(option),
      surfaceBuilder: (context, list) =>
          _drawn(RawCombobox.animationOf(context), list),
    ),
    _ => RawMentions(
      motion: widget.motion,
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [
            RawMentionOption('Lisbon', value: 'lisbon'),
            RawMentionOption('London', value: 'london'),
          ],
        ),
      ],
      headerBuilder: (context, label) => _row(label),
      optionBuilder: (context, option, states) => _row(option.title),
      surfaceBuilder: (context, list) => SizedBox(
        width: 200,
        child: _drawn(RawMentions.placeOf(context)!.animation, list),
      ),
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        style: _style,
        cursorColor: const Color(0xFF000000),
      ),
    ),
  };
}

void main() {
  testWidgets('a list of mentions keeps its heading as it goes', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const _Part('mentions', _motion)));
    await tester.enterText(find.byType(EditableText), '@');
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byKey(_surface));
    expect(find.text('People'), findsOneWidget);
    // The word is gone with what is chosen.
    await tester.tap(find.text('London'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('People'), findsOneWidget);
      expect(tester.getSize(find.byKey(_surface)), size);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(_surface), findsNothing);
  });

  _PartState stateOf(WidgetTester tester) => tester.state(find.byType(_Part));

  Future<void> open(WidgetTester tester, String kind) async {
    final state = stateOf(tester);
    if (kind == 'mentions') {
      await tester.enterText(find.byType(EditableText), '@');
    } else {
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.pumpAndSettle();
    expect(find.text('London'), findsOneWidget);
    expect(state.focusNode.hasFocus, isTrue);
  }

  // How much of the list shows in each frame from now, until it is gone.
  Future<List<double>> goes(WidgetTester tester) async {
    final seen = <double>[];
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final shown = find.byKey(_surface).evaluate();
      if (shown.isEmpty) break;
      seen.add(
        shown
            .map((e) => (e.widget as FadeTransition).opacity.value)
            .reduce((a, b) => a > b ? a : b),
      );
    }
    return seen;
  }

  for (final kind in ['a combobox', 'a tag input', 'mentions']) {
    group(kind, () {
      testWidgets('opens and closes in its time', (tester) async {
        await tester.pumpWidget(_app(_Part(kind, _motion)));
        await open(tester, kind);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        final seen = await goes(tester);
        expect(seen.length, inInclusiveRange(10, 16));
        expect(seen.first, greaterThan(0.8));
        for (var i = 1; i < seen.length; i++) {
          expect(seen[i], lessThanOrEqualTo(seen[i - 1]));
        }
        expect(seen.last, lessThan(0.15));
      });

      testWidgets('without a motion it is gone at once', (tester) async {
        await tester.pumpWidget(_app(_Part(kind, null)));
        await open(tester, kind);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        expect(await goes(tester), isEmpty);
      });

      testWidgets('what is chosen is there at once', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(_app(_Part(kind, _motion)));
        await open(tester, kind);
        final at = tester.getCenter(find.text('London'));
        await tester.tapAt(at);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 48));
        final state = stateOf(tester);
        expect(state.focusNode.hasFocus, isTrue);
        expect(state.isOpen, isFalse);
        switch (kind) {
          case 'a combobox':
            expect(state.value, 'London');
            expect(state.controller.text, 'London');
          case 'a tag input':
            expect(state.values, ['London']);
          default:
            expect(state.controller.text, contains('London'));
        }
        // The list of a tag input opens again for the next tag.
        if (kind != 'a tag input') {
          expect(find.byKey(_surface), findsOneWidget);
          if (kind == 'a combobox') {
            // What shows is a picture: a screen reader doesn't find it.
            expect(find.semantics.byLabel('Lisbon'), findsNothing);
          }
          // A press on it and a key are none in it.
          final text = state.controller.text;
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.tapAt(at, kind: PointerDeviceKind.mouse);
          await tester.pump();
          expect(state.controller.text, text);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.byKey(_surface), findsNothing);
        }
        semantics.dispose();
      });

      testWidgets('a screen reader finds the list and chooses in it', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final option = find.semantics.byLabel('London');
        final ways = <RawMotion?, (Rect, Rect)>{};
        for (final motion in [null, _motion]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_app(_Part(kind, motion)));
          await open(tester, kind);
          expect(option, findsOne, reason: 'with $motion');
          ways[motion] = (
            tester.getRect(find.byType(EditableText)),
            tester.getRect(find.text('London')),
          );
          tester.semantics.tap(option);
          await tester.pumpAndSettle();
          final state = stateOf(tester);
          expect(
            kind == 'a tag input' ? '${state.values}' : state.controller.text,
            contains('London'),
          );
        }
        // The movement leaves the field and its list where they are without one.
        expect(ways[_motion], ways[null]);
        semantics.dispose();
      });

      testWidgets('opened again as it goes, it stays', (tester) async {
        await tester.pumpWidget(_app(_Part(kind, _motion)));
        await open(tester, kind);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 64));
        if (kind == 'mentions') {
          await tester.enterText(find.byType(EditableText), '');
          await tester.pump();
          await tester.enterText(find.byType(EditableText), '@');
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        }
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.byKey(_surface), findsOneWidget);
        expect(find.text('London').hitTestable(), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        expect(await goes(tester), isNotEmpty);
      });

      testWidgets('with less motion it goes within 100 ms', (tester) async {
        await tester.pumpWidget(
          _app(_Part(kind, _motion), mode: RawMotionMode.reduced),
        );
        await open(tester, kind);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        expect((await goes(tester)).length, lessThanOrEqualTo(8));
      });
    });
  }
}
