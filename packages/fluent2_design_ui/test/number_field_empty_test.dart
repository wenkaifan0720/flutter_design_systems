// A number field can be empty, with a hint, and Windows has a button to empty it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

class _Seats extends StatefulWidget {
  const _Seats({this.start, this.canClear = true, this.format});

  final num? start;
  final bool canClear;
  final String Function(num value)? format;

  @override
  State<_Seats> createState() => _SeatsState();
}

class _SeatsState extends State<_Seats> {
  late num? seats = widget.start;
  final did = <Object?>[];

  @override
  Widget build(BuildContext context) => Fluent2SpinButton(
    semanticLabel: 'Seats',
    hintText: 'Any number',
    min: 1,
    max: 50,
    value: seats,
    format: widget.format,
    onChanged: (value) => setState(() {
      did.add(value);
      seats = value;
    }),
    onClear: widget.canClear
        ? () => setState(() {
            did.add(null);
            seats = null;
          })
        : null,
  );
}

void main() {
  late FocusNode next;
  setUp(() => next = FocusNode());
  tearDown(() => next.dispose());

  Future<_SeatsState> pump(
    WidgetTester t,
    _Seats field, {
    Fluent2Device device = Fluent2Device.web,
  }) async {
    await t.pumpWidget(
      Fluent2App(
        device: device,
        brightness: Brightness.light,
        home: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            field,
            Fluent2Button(
              focusNode: next,
              onPressed: () {},
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    return t.state<_SeatsState>(find.byType(_Seats));
  }

  String shown(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText)).controller.text;
  bool hints(WidgetTester t) =>
      t
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('Any number'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity ==
      1;
  final clear = find.byWidgetPredicate(
    (w) => w is Fluent2IconButton && w.semanticLabel == 'Clear',
  );

  testWidgets('an empty field shows its hint, and a step or a text fills it', (
    t,
  ) async {
    final app = await pump(t, const _Seats());
    final field = t.widget<Fluent2SpinButton>(find.byType(Fluent2SpinButton));
    expect(field.value, 0);
    expect(field.toDiagnosticsNode().toStringDeep(), contains('value: null'));
    expect(shown(t), '');
    expect(hints(t), isTrue);
    await t.tap(find.byIcon(Fluent2Icons.chevronUp16));
    await t.pumpAndSettle();
    expect(app.did, [1]);
    expect(app.did.single, isA<int>());
    expect(shown(t), '1');
    expect(hints(t), isFalse);

    await t.enterText(find.byType(EditableText), '');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(app.did, [1, null]);
    expect(hints(t), isTrue);

    await t.enterText(find.byType(EditableText), '12');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(app.did, [1, null, 12]);
  });

  for (final device in Fluent2Device.values) {
    testWidgets('on ${device.name} the hint looks as that of a text field', (
      t,
    ) async {
      TextStyle? hint() => t
          .widget<RichText>(
            find.descendant(
              of: find.text('Any number'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style;
      Future<TextStyle?> of(Widget field) async {
        await t.pumpWidget(
          Fluent2App(
            device: device,
            home: Center(child: field),
          ),
        );
        await t.pumpAndSettle();
        return hint();
      }

      for (final change in <ValueChanged<Object?>?>[(_) {}, null]) {
        expect(
          await of(
            Fluent2SpinButton(
              value: null,
              hintText: 'Any number',
              onChanged: change,
            ),
          ),
          await of(Fluent2TextField(hintText: 'Any number', onChanged: change)),
        );
      }
    });
  }

  testWidgets('without onClear an emptied field shows its number again', (
    t,
  ) async {
    final app = await pump(t, const _Seats(start: 6, canClear: false));
    await t.enterText(find.byType(EditableText), '');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(app.did, isEmpty);
    expect(shown(t), '6');
  });

  testWidgets('format says nothing about an empty field', (t) async {
    final semantics = t.ensureSemantics();
    final app = await pump(
      t,
      _Seats(start: 6, format: (value) => '$value seats'),
    );
    expect(find.text('6 seats'), findsOneWidget);
    await t.enterText(find.byType(EditableText), '');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(app.did, [null]);
    expect(find.textContaining('seats'), findsNothing);
    expect(hints(t), isTrue);
    expect(find.semantics.byValue(RegExp('seats')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a screen reader hears the name and the hint of an empty field', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await pump(t, const _Seats());
    expect(find.semantics.byLabel('Seats\nAny number'), findsOne);
    semantics.dispose();
  });

  for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
    testWidgets('on Windows a button empties the field while one types', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      final app = await pump(
        t,
        const _Seats(start: 6),
        device: Fluent2Device.windows,
      );
      expect(clear, findsNothing, reason: 'not before one types');
      final width = t.getSize(find.byType(Fluent2FieldFrame)).width;
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      expect(clear, findsOneWidget);
      expect(find.semantics.byLabel('Clear'), findsNothing);
      expect(t.getSize(find.byType(Fluent2FieldFrame)).width, width);
      final node = t.widget<EditableText>(find.byType(EditableText)).focusNode;
      await t.tap(clear, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(app.did, [null]);
      expect(shown(t), '');
      expect(node.hasPrimaryFocus, isTrue, reason: 'to type the next number');
      expect(clear, findsNothing);

      await t.enterText(find.byType(EditableText), '7');
      await t.pumpAndSettle();
      expect(clear, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(app.did, [null, 7]);
      expect(clear, findsNothing);
      expect(next.hasPrimaryFocus, isTrue, reason: 'Tab passes the button');
      semantics.dispose();
    }, variant: TargetPlatformVariant.only(platform));
  }

  for (final device in [Fluent2Device.web, Fluent2Device.mobile]) {
    testWidgets('on ${device.name} there is no such button', (t) async {
      await pump(t, const _Seats(start: 6), device: device);
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      expect(clear, findsNothing);
    });
  }

  testWidgets('a field that must have a number has no such button', (t) async {
    await pump(
      t,
      const _Seats(start: 6, canClear: false),
      device: Fluent2Device.windows,
    );
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(clear, findsNothing);
  });
}
