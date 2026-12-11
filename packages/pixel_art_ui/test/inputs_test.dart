// The inputs: search, password, prefix and suffix, one-time code, number.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) => PixelApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: 320, child: child),
        ),
      ),
    ),
  ),
);

double _wellHeight(WidgetTester tester) =>
    tester.getSize(find.byType(EditableText).first).height;

void main() {
  group('search', () {
    testWidgets('the clear key shows with words and clears them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = <String>[];
      await tester.pumpWidget(_host(PixelSearchField(onChanged: changes.add)));
      expect(find.bySemanticsLabel(RegExp('Search')), findsOneWidget);
      expect(find.byType(PixelFieldButton), findsNothing);
      await tester.enterText(find.byType(EditableText), 'dune');
      await tester.pump();
      expect(find.byType(PixelFieldButton), findsOneWidget);
      await tester.tap(find.byType(PixelFieldButton));
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '',
      );
      expect(changes.last, '');
      expect(find.byType(PixelFieldButton), findsNothing);
      semantics.dispose();
    });

    testWidgets('off, it offers no clear key', (tester) async {
      final words = TextEditingController(text: 'dune');
      addTearDown(words.dispose);
      await tester.pumpWidget(
        _host(PixelSearchField(controller: words, enabled: false)),
      );
      expect(find.byType(PixelFieldButton), findsNothing);
    });
  });

  testWidgets('a password hides its words until the eye shows them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const PixelPasswordField(labelText: 'Key')));
    bool hidden() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(find.byType(PixelFieldButton));
    await tester.pump();
    expect(hidden(), isFalse);
    await tester.tap(find.byType(PixelFieldButton));
    await tester.pump();
    expect(hidden(), isTrue);
    semantics.dispose();
  });

  testWidgets('a prefix and a suffix sit inside the well', (tester) async {
    await tester.pumpWidget(
      _host(const PixelTextField(prefixText: 'https://', suffixText: '.com')),
    );
    final well = tester.getRect(find.byType(PixelTextField));
    final prefix = tester.getRect(find.text('https://'));
    final suffix = tester.getRect(find.text('.com'));
    final text = tester.getRect(find.byType(EditableText));
    expect(prefix.right, lessThanOrEqualTo(text.left));
    expect(suffix.left, greaterThanOrEqualTo(text.right));
    expect(
      well.contains(prefix.center) && well.contains(suffix.center),
      isTrue,
    );
  });

  testWidgets('search, password and number wells are as tall as a text '
      "field's", (tester) async {
    final words = TextEditingController(text: 'a');
    addTearDown(words.dispose);
    await tester.pumpWidget(_host(const PixelTextField()));
    final plain = tester.getSize(find.byType(PixelTextField)).height;
    for (final field in <Widget>[
      const PixelSearchField(),
      PixelSearchField(controller: words),
      const PixelPasswordField(),
      PixelNumberField(value: 3, onChanged: (_) {}),
    ]) {
      await tester.pumpWidget(_host(field));
      expect(
        tester.getSize(find.byType(PixelTextField)).height,
        plain,
        reason: '${field.runtimeType}',
      );
    }
    expect(_wellHeight(tester), greaterThan(0));
  });

  group('one-time code', () {
    testWidgets('typing fills the wells and completes the code', (
      tester,
    ) async {
      String? done;
      await tester.pumpWidget(
        _host(PixelOtpField(length: 4, onCompleted: (v) => done = v)),
      );
      await tester.enterText(find.byType(EditableText), '2718');
      await tester.pump();
      for (final d in ['2', '7', '1', '8']) {
        expect(find.text(d), findsOneWidget);
      }
      expect(done, '2718');
    });

    testWidgets('a hidden code shows no figures', (tester) async {
      await tester.pumpWidget(
        _host(const PixelOtpField(length: 4, obscureText: true)),
      );
      await tester.enterText(find.byType(EditableText), '2718');
      await tester.pump();
      expect(find.text('2'), findsNothing);
    });

    testWidgets('the wells sit at the start, right to left too', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(const PixelOtpField(length: 4), direction: direction),
        );
        final field = tester.getRect(find.byType(PixelOtpField));
        final wells = tester.getRect(find.byType(RawOtpField));
        if (direction == TextDirection.ltr) {
          expect(wells.left, field.left);
        } else {
          expect(wells.right, field.right);
        }
      }
    });

    testWidgets('large text widens the wells', (tester) async {
      await tester.pumpWidget(_host(const PixelOtpField(length: 4)));
      final small = tester.getSize(find.byType(RawOtpField)).width;
      await tester.pumpWidget(
        _host(const PixelOtpField(length: 4), textScale: 2),
      );
      expect(
        tester.getSize(find.byType(RawOtpField)).width,
        greaterThan(small),
      );
    });
  });

  group('number', () {
    testWidgets('the keys step it and stop at the ends', (tester) async {
      double? value = 8;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelNumberField(
              value: value,
              min: 1,
              max: 9,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      final plus = find.byWidgetPredicate(
        (w) => w is PixelIcon && w.icon == PixelIcons.add,
      );
      await tester.tap(plus);
      await tester.pump();
      expect(value, 9);
      await tester.tap(plus);
      await tester.pump();
      expect(value, 9);
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 8);
    });

    testWidgets('its keys sit inside the well at its end, mirrored right to '
        'left', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            PixelNumberField(value: 3, onChanged: (_) {}),
            direction: direction,
          ),
        );
        final well = tester.getRect(find.byType(PixelTextField));
        Rect key(PixelIconData icon) => tester.getRect(
          find.byWidgetPredicate((w) => w is PixelIcon && w.icon == icon),
        );
        final minus = key(PixelIcons.remove);
        final plus = key(PixelIcons.add);
        expect(
          well.contains(minus.center) && well.contains(plus.center),
          isTrue,
        );
        final text = tester.getRect(find.byType(EditableText));
        if (direction == TextDirection.ltr) {
          expect(minus.left, greaterThan(text.left));
          expect(plus.left, greaterThan(minus.left));
        } else {
          expect(minus.right, lessThan(text.right));
          expect(plus.right, lessThan(minus.right));
        }
      }
    });
  });
}
