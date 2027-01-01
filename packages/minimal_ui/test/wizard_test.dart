// MinimalWizard: its buttons and steps, what it says of an error, and where it
// stands in a sheet and on a page.
import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'world_checks.dart';

String? _filled(String? text) => text!.isEmpty ? 'Fill it in' : null;

MinimalWizard _wizard({
  FutureOr<void> Function()? onFinished,
  FutureOr<bool> Function()? confirmLeave,
  double reviewHeight = 40,
}) => MinimalWizard(
  steps: [
    const MinimalWizardStep(
      id: 'name',
      title: 'Project',
      child: MinimalTextFormField(labelText: 'Name', validator: _filled),
    ),
    const MinimalWizardStep(
      id: 'client',
      title: 'Client',
      isOptional: true,
      child: Column(
        spacing: MinimalSpacing.s16,
        children: [
          MinimalTextFormField(labelText: 'Client', validator: _filled),
          MinimalTextFormField(labelText: 'Phone'),
        ],
      ),
    ),
    MinimalWizardStep(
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
}) => MinimalApp(
  key: key,
  light: MinimalThemeData.standard(Brightness.light),
  brightness: Brightness.light,
  builder: (context, app) =>
      Directionality(textDirection: direction, child: app!),
  home: home,
);

Widget _opener(Widget Function() wizard) => MinimalScaffold(
  body: Builder(
    builder: (context) => MinimalButton(
      onPressed: () => showMinimalBottomSheet<void>(
        context,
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

const _phone = Size(390, 844);
const _desk = Size(1280, 900);

void main() {
  for (final size in [_phone, _desk]) {
    testWidgets('in a sheet ${size.width.round()} wide: from step to step, and '
        'out by its close button', (tester) async {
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
      expect(find.text('Back'), findsNothing);
      expect(find.text('Skip'), findsNothing);
      await _press(tester, 'Next');
      expect(find.text('Fill it in'), findsOne);
      await _type(tester, 0, 'Website');
      await _press(tester, 'Next');
      expect(find.text('Skip'), findsOne);
      await _press(tester, 'Skip');
      expect(find.text('All of it'), findsOne);
      expect(find.text('Create project'), findsOne);
      await _press(tester, 'Back');
      expect(find.text('Phone'), findsOne);

      final close = find.byWidgetPredicate(
        (w) => w is MinimalIconButton && w.semanticLabel == 'Close',
      );
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(asked, 1);
      expect(find.text('Phone'), findsOne, reason: 'refused, and no step back');
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(MinimalWizard), findsNothing);
    });
  }

  testWidgets(
    'on a phone the buttons stand at the bottom of the page, and over '
    'the keyboard; in a wide window they follow the fields',
    (tester) async {
      Future<(Rect, Rect)> lay(Size size) async {
        _window(tester, size);
        await tester.pumpWidget(
          _app(
            MinimalScaffold(
              topBar: const MinimalAppBar(title: 'New project'),
              scroll: false,
              maxWidth: 640,
              body: Padding(padding: MinimalInsets.screen, child: _wizard()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return (
          tester.getRect(find.byType(EditableText)),
          tester.getRect(find.widgetWithText(MinimalButton, 'Next')),
        );
      }

      final (_, low) = await lay(_phone);
      expect(low.bottom, greaterThan(_phone.height - 60));
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.widgetWithText(MinimalButton, 'Next')).bottom,
        inInclusiveRange(_phone.height - 336 - 60, _phone.height - 336),
      );
      final (field, next) = await lay(_desk);
      expect(next.top - field.bottom, lessThan(80));
      expect(next.right, closeTo((_desk.width + 640) / 2, 24));
    },
  );

  testWidgets('a page that is too short scrolls its fields, and each step from '
      'its top', (tester) async {
    _window(tester, const Size(390, 500));
    await tester.pumpWidget(
      _app(
        MinimalScaffold(
          scroll: false,
          body: Padding(
            padding: MinimalInsets.screen,
            child: _wizard(reviewHeight: 900),
          ),
        ),
      ),
    );
    await _type(tester, 0, 'Website');
    await _press(tester, 'Next');
    await _press(tester, 'Skip');
    final text = find.text('All of it');
    final top = tester.getTopLeft(text).dy;
    await tester.dragFrom(const Offset(195, 300), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(text).dy, lessThan(top - 200));
    expect(find.text('Create project').hitTestable(), findsOne);
    await _press(tester, 'Back');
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
    await _press(tester, 'Next');
    await _press(tester, 'Skip');
    await tester.tap(find.text('Create project'));
    await tester.pump();
    await tester.pump();
    MinimalButton button(String label) =>
        tester.widget(find.widgetWithText(MinimalButton, label));
    expect(button('Create project').busy, isTrue);
    expect(button('Back').onPressed, isNull);
    answer.completeError(const FormatException('offline'));
    await tester.pumpAndSettle();
    expect(button('Create project').busy, isFalse);
    final said = tester.getRect(find.text('No connection.'));
    final next = tester.getRect(
      find.widgetWithText(MinimalButton, 'Create project'),
    );
    expect(next.top - said.bottom, inInclusiveRange(8, 16));
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets('the circles stay where they are as steps are done', (
      tester,
    ) async {
      _window(tester, _phone);
      await tester.pumpWidget(
        _app(MinimalScaffold(scroll: false, body: _wizard())),
      );
      await tester.pumpAndSettle();
      final one = tester.getCenter(find.text('1'));
      final two = tester.getCenter(find.text('2'));
      final three = tester.getCenter(find.text('3'));
      final field = tester.getTopLeft(find.byType(MinimalTextFormField));
      expect(one.dx, tester.getTopLeft(find.text('Name')).dx + 11);
      await _type(tester, 0, 'Website');
      await _press(tester, 'Next');
      expect(tester.getCenter(find.byIcon(LucideIcons.check)), one);
      expect(tester.getCenter(find.text('2')), two);
      expect(tester.getCenter(find.text('3')), three);
      expect(tester.getTopLeft(find.byType(MinimalTextFormField).first), field);
      await tester.tap(find.byIcon(LucideIcons.check));
      await tester.pumpAndSettle();
      expect(find.text('Website'), findsOne);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('a screen reader hears how far each step is', (tester) async {
    _window(tester, _desk);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(_opener(_wizard)));
    await _press(tester, 'Open');
    await _type(tester, 0, 'Website');
    await _press(tester, 'Next');
    expect(find.semantics.byLabel('Step 1 of 3, Project, completed'), findsOne);
    expect(find.semantics.byLabel('Step 2 of 3, Client, current'), findsOne);
    expect(find.semantics.byLabel('Step 3 of 3, Review'), findsOne);
    await _press(tester, 'Skip');
    final skipped = find.semantics.byLabel('Step 2 of 3, Client, Skipped');
    expect(skipped, findsOne);
    expect(
      skipped.evaluate().single,
      isSemantics(isButton: true, hasTapAction: true),
    );
    // Emptied, and left by the list of steps: the last button finds it.
    tester.semantics.tap(find.semantics.byLabel(RegExp('Project')));
    await tester.pumpAndSettle();
    await _type(tester, 0, '');
    tester.semantics.tap(find.semantics.byLabel(RegExp('Review')));
    await tester.pumpAndSettle();
    await _press(tester, 'Create project');
    expect(find.semantics.byLabel('Step 1 of 3, Project, current'), findsOne);
    semantics.dispose();
  });

  testWidgets('the height of a sheet goes from step to step without a jump', (
    tester,
  ) async {
    _window(tester, _desk);
    await tester.pumpWidget(_app(_opener(_wizard)));
    await _press(tester, 'Open');
    await _type(tester, 0, 'Website');
    double height() => tester.getSize(find.byType(MinimalBottomSheet)).height;
    final before = height();
    await tester.tap(find.text('Next'));
    final heights = <double>[];
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      heights.add(height());
    }
    final after = heights.last;
    expect(after, greaterThan(before + 40));
    expect(heights.first, closeTo(before, 1));
    expect(heights.where((h) => h > before + 1 && h < after - 1), isNotEmpty);
    for (var i = 1; i < heights.length; i++) {
      expect(heights[i], greaterThanOrEqualTo(heights[i - 1] - 0.01));
    }
  });

  testWidgets('right to left it is mirrored, and comes from the left', (
    tester,
  ) async {
    _window(tester, _desk);
    await expectMirrorsInRtl(
      tester,
      (direction) => _app(
        key: ValueKey(direction),
        Align(child: SizedBox(width: 480, child: _wizard())),
        direction: direction,
      ),
      parts: [
        find.text('1'),
        find.text('3'),
        find.text('Review'),
        find.byType(MinimalTextFormField),
        find.widgetWithText(MinimalButton, 'Next'),
      ],
    );
    await _type(tester, 0, 'Website');
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    final box = tester.renderObject<RenderBox>(find.text('Phone'));
    final from = box.localToGlobal(Offset.zero).dx;
    await tester.pumpAndSettle();
    expect(box.localToGlobal(Offset.zero).dx, greaterThan(from));
  });

  for (final width in [320.0, 1280.0]) {
    testWidgets('twice the text size fits ${width.round()} wide', (
      tester,
    ) async {
      _window(tester, Size(width, 800));
      await expectNoOverflowAtTextScale(tester, _app(_opener(_wizard)));
      await _press(tester, 'Open');
      await _type(tester, 0, 'Website');
      await _press(tester, 'Next');
      for (final label in ['Back', 'Skip', 'Next']) {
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
      expect(find.byType(MinimalWizard), findsNothing);
    });
  }
}
