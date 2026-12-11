// The inputs: search, password, prefix and suffix, one-time code, number.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) => Builder(
  // The scale above the app, as a platform's text size setting gives it.
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: PixelApp(
      home: Directionality(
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
    // Each is isolated from the field's direction, so 'https://' keeps
    // its order in a right-to-left field.
    final prefix = tester.getRect(find.textContaining('https://'));
    final suffix = tester.getRect(find.textContaining('.com'));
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
  group('large text', () {
    testWidgets('one-line glyphs sit level with the words', (tester) async {
      final words0 = TextEditingController(text: 'dune');
      addTearDown(words0.dispose);
      await tester.pumpWidget(
        _host(PixelSearchField(controller: words0), textScale: 2),
      );
      final words = tester.getCenter(find.byType(EditableText)).dy;
      final glass = tester
          .getCenter(
            find.byWidgetPredicate(
              (w) => w is PixelIcon && w.icon == PixelIcons.search,
            ),
          )
          .dy;
      expect((glass - words).abs(), lessThanOrEqualTo(2));
    });

    testWidgets('empty and filled code wells match', (tester) async {
      final code = RawOtpController(length: 4, initialValue: '31');
      addTearDown(code.dispose);
      await tester.pumpWidget(
        _host(PixelOtpField(length: 4, controller: code), textScale: 2),
      );
      final wells = find.descendant(
        of: find.byType(RawOtpField),
        matching: find.byType(PixelFocusMark),
      );
      final sizes = {
        for (final e in wells.evaluate())
          tester.getSize(find.byWidget(e.widget)),
      };
      expect(sizes, hasLength(1));
    });
  });

  group('combobox', () {
    testWidgets('typing narrows the list and a tap chooses', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        _host(
          PixelCombobox<String>(
            labelText: 'Author',
            options: const ['Le Guin', 'Herbert', 'Butler'],
            onSelected: (a) => chosen = a,
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'her');
      await tester.pumpAndSettle();
      expect(find.text('Herbert'), findsOneWidget);
      expect(find.text('Butler'), findsNothing);
      await tester.tap(find.text('Herbert'));
      await tester.pumpAndSettle();
      expect(chosen, 'Herbert');
    });

    testWidgets('no match says so', (tester) async {
      await tester.pumpWidget(
        _host(
          const PixelCombobox<String>(
            labelText: 'Author',
            options: ['Le Guin'],
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'zz');
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
    });
  });

  group('tags', () {
    testWidgets('Enter adds a tag; its cross takes it off', (tester) async {
      var tags = <String>['Sci-fi'];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelTagInput<String>(
              labelText: 'Genres',
              values: tags,
              onCreate: (w) => w.trim().isEmpty ? null : w.trim(),
              onChanged: (v) => setState(() => tags = v),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'Poetry');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tags, ['Sci-fi', 'Poetry']);
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is PixelIcon && w.icon == PixelIcons.close,
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(tags, ['Poetry']);
    });

    testWidgets('Backspace in an empty field steps onto the last tag', (
      tester,
    ) async {
      var tags = <String>['Sci-fi', 'Classic'];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelTagInput<String>(
              labelText: 'Genres',
              values: tags,
              onChanged: (v) => setState(() => tags = v),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(tags, ['Sci-fi']);
    });
  });

  group('file upload', () {
    testWidgets('the box chooses; each file has a named remove key', (
      tester,
    ) async {
      var pressed = 0;
      int? removed;
      await tester.pumpWidget(
        _host(
          PixelFileUpload(
            labelText: 'Attachments',
            buttonLabel: const Text('Choose files'),
            files: const ['cover.png', 'notes.txt'],
            onPressed: () => pressed++,
            onRemoved: (i) => removed = i,
          ),
        ),
      );
      await tester.tap(find.text('Choose files'));
      expect(pressed, 1);
      final handle = tester.ensureSemantics();
      final remove = find.bySemanticsLabel(RegExp('notes.txt'));
      expect(remove, findsWidgets);
      handle.dispose();
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) => w is PixelIcon && w.icon == PixelIcons.close,
            )
            .last,
      );
      expect(removed, 1);
    });
  });

  group('checkbox group', () {
    testWidgets('a label is the target and the legend shows', (tester) async {
      var mail = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _host(
            PixelCheckboxGroup(
              legendText: 'Remind me',
              helperText: 'Change it any time',
              children: [
                PixelCheckbox(
                  value: mail,
                  onChanged: (v) => setState(() => mail = v!),
                  label: const Text('By mail'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Remind me'), findsOneWidget);
      await tester.tap(find.text('By mail'));
      await tester.pump();
      expect(mail, isTrue);
    });

    testWidgets('a wrapped label keeps its box on the first line', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: PixelCheckbox(
              value: true,
              onChanged: (_) {},
              label: const Text('Remind me on this device every week'),
            ),
          ),
          textScale: 2,
        ),
      );
      final box = tester.getRect(
        find.byWidgetPredicate((w) => w is PixelPaint && w.size == (10, 10)),
      );
      final words = tester.getRect(
        find.text('Remind me on this device every week'),
      );
      expect(words.height, greaterThan(box.height * 2));
      expect(box.top - words.top, lessThan(words.height / 3));
    });
  });
}
