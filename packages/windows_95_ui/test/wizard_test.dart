// Win95Wizard: its buttons and steps, what it says of an error, and where it
// stands in a sheet and on a page.
import 'dart:async';

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

String? _filled(String? text) => text!.isEmpty ? 'Fill it in' : null;

// A field that the wizard checks.
class _Checked extends StatelessWidget {
  const _Checked(this.labelText, {this.validator});

  final String labelText;
  final String? Function(String? text)? validator;

  @override
  Widget build(BuildContext context) => RawFormField<String>(
    initialValue: '',
    validator: validator,
    builder: (field) => Win95TextField(
      labelText: labelText,
      errorText: field.errorText,
      onChanged: field.didChange,
    ),
  );
}

Win95Wizard _wizard({
  FutureOr<void> Function()? onFinished,
  FutureOr<bool> Function()? confirmLeave,
  double reviewHeight = 40,
}) => Win95Wizard(
  steps: [
    const Win95WizardStep(
      id: 'name',
      title: 'Project',
      child: _Checked('Name', validator: _filled),
    ),
    const Win95WizardStep(
      id: 'client',
      title: 'Client',
      isOptional: true,
      child: Column(
        spacing: 12,
        children: [
          _Checked('Client', validator: _filled),
          _Checked('Phone'),
        ],
      ),
    ),
    Win95WizardStep(
      id: 'review',
      title: 'Review',
      child: SizedBox(height: reviewHeight, child: const Text('All of it')),
    ),
  ],
  finishLabel: const Text('Create project'),
  errorMessage: (error) => 'No connection.',
  confirmLeave: confirmLeave,
  onFinished: onFinished ?? () {},
);

Widget _app(
  Widget home, {
  TextDirection direction = TextDirection.ltr,
  Key? key,
}) => Win95App(
  key: key,
  builder: (context, app) =>
      Directionality(textDirection: direction, child: app!),
  home: home,
);

Widget _opener(Widget Function() wizard) => Win95Scaffold(
  body: Builder(
    builder: (context) => Win95Button(
      onPressed: () => showWin95BottomSheet<void>(
        context: context,
        title: const Text('New project'),
        builder: (_) => wizard(),
      ),
      child: const Text('Open'),
    ),
  ),
);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, int field, String text) async {
  await tester.enterText(find.byType(EditableText).at(field), text);
  await tester.pumpAndSettle();
}

Win95Button _button(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(Win95Button, label));

const _phone = Size(390, 844);
const _desk = Size(1280, 900);

void main() {
  for (final size in [_phone, _desk]) {
    testWidgets('in a sheet ${size.width.round()} wide: from step to step, and '
        'out by its close button', (tester) async {
      final isPhone = defaultTargetPlatform == TargetPlatform.android;
      if (isPhone != (size == _phone)) return;
      _window(tester, size);
      var asked = 0;
      await tester.pumpWidget(
        _app(
          _opener(
            () => _wizard(
              confirmLeave: () {
                asked++;
                return asked > 1;
              },
            ),
          ),
        ),
      );
      await _press(tester, 'Open');
      // As the buttons of a wizard, there and switched off.
      expect(_button(tester, '< Back').onPressed, isNull);
      expect(find.text('Skip'), findsNothing);
      await _press(tester, 'Next >');
      expect(find.text('Fill it in'), findsOne);
      await _type(tester, 0, 'Website');
      await _press(tester, 'Next >');
      expect(find.text('Skip'), findsOne);
      await _press(tester, 'Skip');
      expect(find.text('All of it'), findsOne);
      expect(find.text('Create project'), findsOne);
      await _press(tester, '< Back');
      expect(find.text('Phone'), findsOne);

      final close = find.byWidgetPredicate(
        (w) => w is RawButton && w.semanticLabel == 'Close',
      );
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(asked, 1);
      expect(find.text('Phone'), findsOne, reason: 'refused, and no step back');
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(Win95Wizard), findsNothing);
    }, variant: both);
  }

  testWidgets('a page that is too short scrolls its fields, and each step from '
      'its top', (tester) async {
    _window(tester, const Size(390, 500));
    await tester.pumpWidget(
      _app(Win95Scaffold(body: _wizard(reviewHeight: 900))),
    );
    await _type(tester, 0, 'Website');
    await _press(tester, 'Next >');
    await _press(tester, 'Skip');
    final text = find.text('All of it');
    final top = tester.getTopLeft(text).dy;
    await tester.dragFrom(const Offset(195, 300), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(text).dy, lessThan(top - 200));
    expect(find.text('Create project').hitTestable(), findsOne);
    await _press(tester, '< Back');
    await _press(tester, 'Skip');
    expect(tester.getTopLeft(text).dy, top);
  });

  testWidgets('a failure is said above the buttons, and the button is busy '
      'until it is known', (tester) async {
    _window(tester, _desk);
    final answer = Completer<void>();
    await tester.pumpWidget(
      _app(_opener(() => _wizard(onFinished: () => answer.future))),
    );
    await _press(tester, 'Open');
    await _type(tester, 0, 'Website');
    await _press(tester, 'Next >');
    await _press(tester, 'Skip');
    await tester.tap(find.text('Create project'));
    await tester.pump();
    await tester.pump();
    expect(_button(tester, 'Create project').onPressed, isNull);
    expect(_button(tester, '< Back').onPressed, isNull);
    answer.completeError(const FormatException('offline'));
    await tester.pumpAndSettle();
    expect(_button(tester, 'Create project').onPressed, isNotNull);
    final said = tester.getRect(find.text('No connection.'));
    final next = tester.getRect(
      find.widgetWithText(Win95Button, 'Create project'),
    );
    expect(next.top - said.bottom, inInclusiveRange(8, 16));
  });

  testWidgets(
    'on a page the name of the step is at the top and the buttons are '
    'at the bottom, over the keyboard',
    (tester) async {
      _window(tester, _phone);
      await tester.pumpWidget(_app(Win95Scaffold(body: _wizard())));
      await tester.pumpAndSettle();
      final next = find.widgetWithText(Win95Button, 'Next >');
      expect(tester.getTopLeft(find.byType(Win95Wizard)), Offset.zero);
      expect(tester.getTopLeft(find.text('Project')).dy, lessThan(20));
      expect(tester.getRect(next).bottom, greaterThan(_phone.height - 24));
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(next).bottom,
        inInclusiveRange(_phone.height - 336 - 24, _phone.height - 336),
      );
    },
    variant: both,
  );

  testWidgets('a screen reader hears the step with its number, and the buttons '
      'without their signs', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(Win95Scaffold(body: _wizard())));
    await tester.pumpAndSettle();
    expect(
      find.semantics.byLabel('Project\nStep 1 of 3').evaluate().single,
      isSemantics(isHeader: true),
    );
    expect(find.semantics.byLabel('Back'), findsOne);
    expect(
      find.semantics.byLabel('Next').evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  }, variant: both);

  testWidgets('Enter in a field goes on, as the default button does', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(_app(_opener(_wizard)));
    await _press(tester, 'Open');
    await _type(tester, 0, 'Website');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Client'), findsWidgets);
    expect(find.text('Step 2 of 3'), findsOne);
  }, variant: desktop);

  testWidgets('right to left it is mirrored', (tester) async {
    _window(tester, _desk);
    final places = <List<double>>[];
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _app(
          key: ValueKey(direction),
          Win95Scaffold(body: _wizard()),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final next = tester.getRect(find.widgetWithText(Win95Button, 'Next >'));
      final back = tester.getRect(find.widgetWithText(Win95Button, '< Back'));
      places.add(
        direction == TextDirection.ltr
            ? [next.right, next.left, back.right, back.left]
            : [
                for (final x in [next.left, next.right, back.left, back.right])
                  _desk.width - x,
              ],
      );
    }
    expect(places.first, places.last);
  }, variant: desktop);

  for (final width in [320.0, 1280.0]) {
    testWidgets('twice the text size fits ${width.round()} wide', (
      tester,
    ) async {
      _window(tester, Size(width, 800));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app(_opener(_wizard)));
      await _press(tester, 'Open');
      await _type(tester, 0, 'Website');
      await _press(tester, 'Next >');
      for (final label in ['< Back', 'Skip', 'Next >']) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        expect(words.didExceedMaxLines, isFalse, reason: label);
      }
      await _press(tester, 'Skip');
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(Win95Wizard), findsNothing);
    });
  }
}
