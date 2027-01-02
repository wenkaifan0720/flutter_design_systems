// What the smaller parts do: paths, pages, segments, stars, messages, sheets.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:windows_95_ui/src/parts/common.dart' show Win95IconColor;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core/ui_core.dart' show RawLoopBuilder;

import 'app.dart';

/// Sets the window's size, one device pixel for each pixel.
void window(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Sends [key], with Shift if [shift].
Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool shift = false,
}) async {
  if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

const _segments = [
  Win95Segment(value: 'day', label: 'Day'),
  Win95Segment(value: 'week', label: 'Week'),
  Win95Segment(value: 'month', label: 'Month'),
];

/// The area that [finder] paints in [color].
Rect painted(Finder finder, Color color) {
  Rect? area;
  expect(
    finder,
    paints..everything((method, arguments) {
      if (method == #drawRect &&
          (arguments.last as Paint).color.toARGB32() == color.toARGB32()) {
        final rect = arguments.first as Rect;
        area = area?.expandToInclude(rect) ?? rect;
      }
      return true;
    }),
  );
  return area!;
}

void main() {
  testWidgets('dots are not worked out anew while a page scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(app(const Win95Skeleton(width: 200)));
    expect(
      await tester.runDesignCheck(const DesignBlurCheck(mostOnWeb: 0)),
      hasNoDesignProblems,
    );
  });

  testWidgets('a unit in a field stands off its edge, in line with the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 200,
          child: Win95TextField(trailing: Text('kg'), hintText: 'hg'),
        ),
      ),
    );
    final field = tester.getRect(find.byType(Win95TextField));
    final unit = tester.getRect(find.text('kg'));
    expect(field.right - unit.right, greaterThanOrEqualTo(5));
    expect(unit.top, tester.getRect(find.text('hg')).top);
  }, variant: both);

  group('with large text', () {
    testWidgets('the boxes of a table grow', (tester) async {
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(
          app(
            key: ValueKey(scale),
            textScale: scale,
            SizedBox(
              width: 300,
              height: 200,
              child: Win95Table<int>(
                rows: const [1],
                columns: [Win95TableColumn(label: 'Name', textOf: (_) => 'a')],
                selected: const {},
                onSelected: (_) {},
                isChecked: (_) => false,
                onChecked: (_, _) {},
              ),
            ),
          ),
        );
        final box = find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.checked == false,
        );
        expect(
          painted(box, const Color(0xFFFFFFFF)).width,
          13 * scale,
          reason: '$scale',
        );
      }
    }, variant: desktop);

    testWidgets(
      'the boxes of a group stand under the words of the one for all',
      (tester) async {
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(
            app(
              key: ValueKey(scale),
              textScale: scale,
              Win95CheckboxGroup<String>(
                options: const ['One', 'Two'],
                labelOf: (value) => value,
                value: const {'One'},
                onChanged: (_) {},
                selectAllLabel: 'All',
              ),
            ),
          );
          final boxes = find.byType(Win95Checkbox);
          expect(
            tester.getTopLeft(boxes.at(1)).dx,
            closeTo(tester.getTopLeft(find.text('All')).dx, 2 * scale),
            reason: '$scale',
          );
        }
      },
      variant: both,
    );

    testWidgets('the ring round today grows', (tester) async {
      for (final scale in [1.0, 2.0]) {
        window(tester, const Size(390, 700));
        await tester.pumpWidget(
          app(
            key: ValueKey(scale),
            textScale: scale,
            Win95Calendar(
              firstDate: DateTime(2026),
              lastDate: DateTime(2028),
              currentDate: DateTime(2027, 1, 20),
              selectedDate: null,
              onDateChanged: (_) {},
            ),
          ),
        );
        final day = find.ancestor(
          of: find.text('20'),
          matching: find.byType(Win95Paint),
        );
        expect(
          painted(day.first, const Win95Colors.light().error).height,
          greaterThan(tester.getSize(find.text('20')).height),
          reason: '$scale',
        );
      }
    }, variant: phone);
  });

  group('a path', () {
    Win95Breadcrumbs path(List<String> went) => Win95Breadcrumbs(
      crumbs: [
        for (final name in ['Files', 'Trips', 'Lisbon'])
          Win95Crumb(label: name, onPressed: () => went.add(name)),
        const Win95Crumb(label: 'Photos'),
      ],
    );

    testWidgets('goes back with a press', (tester) async {
      final went = <String>[];
      await tester.pumpWidget(page(Center(child: path(went))));
      await tester.tap(find.text('Trips'));
      await tester.tap(find.text('Photos'), warnIfMissed: false);
      expect(went, ['Trips']);
    });

    testWidgets('keeps its end, and the rest in a menu, where there is little '
        'room', (tester) async {
      final went = <String>[];
      await tester.pumpWidget(
        page(Center(child: SizedBox(width: 110, child: path(went)))),
      );
      expect(find.text('Files'), findsNothing);
      expect(find.text('Photos'), findsOneWidget);
      await tester.tap(find.byType(Win95IconButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(went, ['Files']);
    }, variant: desktop);
  });

  group('pages', () {
    testWidgets('open with a press, and step by step', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<int>(
              0,
              width: 500,
              (value, change) =>
                  Win95Pagination(page: value, pageCount: 9, onChanged: change),
            ),
          ),
        ),
      );
      await tester.tap(find.text('3'));
      await tester.pumpAndSettle();
      expect(valueOf<int>(tester), 2);
      final words = RawWidgetsLocalizations.of(
        tester.element(find.byType(Win95Pagination)),
      );
      await tester.tap(find.bySemanticsLabel(words.nextPageTooltip));
      await tester.pumpAndSettle();
      expect(valueOf<int>(tester), 3);
    }, variant: both);

    testWidgets('take no more room than there is', (tester) async {
      for (final width in [600.0, 300.0, 200.0, 140.0]) {
        await tester.pumpWidget(
          page(
            Center(
              child: SizedBox(
                width: width,
                child: Win95Pagination(
                  page: 30,
                  pageCount: 60,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$width');
        expect(find.text('31'), findsOneWidget, reason: '$width');
      }
    }, variant: both);

    testWidgets('as dots open with the keyboard', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<int>(
              1,
              (value, change) => Win95PageDots(
                pageCount: 4,
                page: value,
                onPageChanged: change,
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      await press(tester, LogicalKeyboardKey.enter);
      expect(valueOf<int>(tester), 2);
    }, variant: desktop);
  });

  group('segments', () {
    testWidgets('are heard by a name of their own', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Win95SegmentedControl<String>(
              segments: const [
                Win95Segment(
                  value: 'a',
                  label: 'Open 3',
                  semanticLabel: 'Open, 3 tasks',
                ),
                Win95Segment(value: 'b', label: 'Done'),
              ],
              value: 'a',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Open, 3 tasks'), findsOneWidget);
      expect(find.bySemanticsLabel('Open 3'), findsNothing);
      expect(find.bySemanticsLabel('Done'), findsOneWidget);
    });

    testWidgets('are one choice, with a press or an arrow key', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<String>(
              'day',
              width: 300,
              (value, change) => Win95SegmentedControl<String>(
                segments: _segments,
                value: value,
                onChanged: change,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(valueOf<String>(tester), 'week');
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(valueOf<String>(tester), 'month');
    }, variant: desktop);

    testWidgets('give a long word the room that short ones leave', (
      tester,
    ) async {
      Widget segments(double? width) => page(
        Center(
          child: SizedBox(
            width: width,
            child: Win95SegmentedControl<int>(
              segments: const [
                Win95Segment(value: 0, label: 'Day'),
                Win95Segment(value: 1, label: 'Appointments'),
                Win95Segment(value: 2, label: 'All'),
              ],
              value: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpWidget(segments(null));
      final whole = tester.getSize(find.text('Appointments')).width;
      final row = tester.getSize(find.byType(Win95SegmentedControl<int>)).width;
      await tester.pumpWidget(segments(row + 2));
      expect(tester.getSize(find.text('Appointments')).width, whole);
    }, variant: both);

    testWidgets('of a toggle group are on and off by themselves', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<Set<String>>(
              const {'day'},
              width: 300,
              (value, change) => Win95ToggleGroup<String>(
                options: _segments,
                selected: value,
                onSelectionChanged: change,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'day', 'month'});
      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'month'});
    }, variant: both);

    testWidgets('are each a button for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        page(
          Center(
            child: Win95SegmentedControl<String>(
              segments: _segments,
              value: 'week',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      for (final segment in _segments) {
        final flags = tester
            .getSemantics(find.bySemanticsLabel(segment.label))
            .getSemanticsData()
            .flagsCollection;
        expect(
          flags.isSelected == Tristate.isTrue ||
              flags.isChecked.toString().endsWith('isTrue'),
          segment.value == 'week',
          reason: segment.label,
        );
      }
      semantics.dispose();
    });
  });

  group('a split button', () {
    testWidgets('does what it says, or what its menu says', (tester) async {
      final done = <String>[];
      await tester.pumpWidget(
        page(
          Center(
            child: Win95SplitButton(
              label: 'Save',
              onPressed: () => done.add('save'),
              actions: [
                Win95SplitAction(
                  label: 'Save as...',
                  onPressed: () => done.add('save as'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.tap(find.text('Save as...'));
      await tester.pumpAndSettle();
      expect(done, ['save', 'save as']);
      expect(find.text('Save as...'), findsNothing);
    }, variant: both);
  });

  group('checkboxes', () {
    testWidgets('under one that stands for all', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<Set<String>>(
              const {'Mail'},
              (value, change) => Win95CheckboxGroup<String>(
                labelText: 'Alerts:',
                options: const ['Mail', 'Calls'],
                labelOf: (option) => option,
                value: value,
                selectAllLabel: 'All',
                onChanged: change,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Mail', 'Calls'});
      await tester.tap(find.text('Mail'));
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Calls'});
    }, variant: both);
  });

  group('a rating', () {
    testWidgets('takes a press and the arrow keys', (tester) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Kept<double>(
              2,
              (value, change) => Align(
                child: Win95Rating(
                  value: value,
                  onChanged: change,
                  semanticLabel: 'Trip',
                ),
              ),
            ),
          ),
        ),
      );
      final stars = tester.getRect(find.byType(Win95Rating));
      await tester.tapAt(stars.centerRight - const Offset(4, 0));
      await tester.pumpAndSettle();
      expect(valueOf<double>(tester), 5);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(valueOf<double>(tester), 4);
    }, variant: desktop);
  });

  group('a password', () {
    testWidgets('shows with its button, and hides as the focus leaves', (
      tester,
    ) async {
      final text = TextEditingController(text: 'garden'),
          after = FocusNode(debugLabel: 'after');
      addTearDown(text.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        page(
          Center(
            child: SizedBox(
              width: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Win95PasswordField(labelText: 'Password:', controller: text),
                  Win95TextField(focusNode: after),
                ],
              ),
            ),
          ),
        ),
      );
      bool isHidden() => tester
          .widget<EditableText>(find.byType(EditableText).first)
          .obscureText;
      expect(isHidden(), isTrue);
      await tester.tap(find.byType(EditableText).first);
      await tester.pumpAndSettle();
      final words = RawWidgetsLocalizations.of(
        tester.element(find.byType(Win95PasswordField)),
      );
      await tester.tap(find.bySemanticsLabel(words.showPasswordLabel));
      await tester.pumpAndSettle();
      expect(isHidden(), isFalse);
      after.requestFocus();
      await tester.pumpAndSettle();
      expect(isHidden(), isTrue);
    }, variant: both);
  });

  group('more', () {
    testWidgets('opens below its name with a press, and closes', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          const Center(
            child: SizedBox(
              width: 200,
              child: Win95Disclosure(
                label: Text('More options'),
                child: Text('By car'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('By car'), findsNothing);
      await tester.tap(find.text('More options'));
      await tester.pumpAndSettle();
      expect(find.text('By car'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('By car'), findsNothing);
    }, variant: both);
  });

  group('a message', () {
    testWidgets('goes with its button, which is beside its line', (
      tester,
    ) async {
      var gone = 0;
      await tester.pumpWidget(
        page(
          Center(
            child: SizedBox(
              width: 300,
              child: Win95Banner(
                message: const Text('The file was saved.'),
                onDismiss: () => gone++,
              ),
            ),
          ),
        ),
      );
      final line = tester.getRect(find.text('The file was saved.'));
      final button = tester.getRect(find.byType(Win95IconButton));
      final sign = tester.getRect(find.byType(Win95ToneSign));
      expect(line.center.dy, moreOrLessEquals(button.center.dy, epsilon: 1));
      expect(sign.center.dy, moreOrLessEquals(button.center.dy, epsilon: 1));
      await tester.tap(find.byType(Win95IconButton));
      expect(gone, 1);
    }, variant: both);
  });

  group('a popover', () {
    testWidgets('stays as it is pressed inside, and goes beside', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Win95Popover(
              builder: (context, anchor) => Win95Button(
                onPressed: anchor.toggle,
                child: const Text('Sharing'),
              ),
              content: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Only invited people.'),
                  Win95Button(onPressed: close, child: const Text('Done')),
                ],
              ),
            ),
          ),
        ),
      );
      final more = find.text('Only invited people.');
      await tester.tap(find.text('Sharing'));
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(more, findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(more, findsNothing);
      await tester.tap(find.text('Sharing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(more, findsNothing);
    }, variant: both);

    testWidgets('of a person shows while the mouse rests there', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Win95HoverCard(
              card: (context) => const Text('Leads the trip'),
              child: Win95Link(onPressed: () {}, child: const Text('Ada')),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Ada')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Leads the trip'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Leads the trip'), findsNothing);
    }, variant: desktop);
  });

  group('a sheet', () {
    Widget opener(void Function(BuildContext context) open) => page(
      Center(
        child: Builder(
          builder: (context) => Win95Button(
            onPressed: () => open(context),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    testWidgets('of actions does one and closes', (tester) async {
      final done = <String>[];
      await tester.pumpWidget(
        opener(
          (context) => unawaited(
            showWin95ActionSheet(
              context: context,
              title: const Text('Lisbon.pdf'),
              actions: [
                for (final name in ['Rename', 'Delete'])
                  Win95SheetAction(
                    name,
                    isDestructive: name == 'Delete',
                    onPressed: () => done.add(name),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(done, ['Rename']);
      expect(find.text('Lisbon.pdf'), findsNothing);
    }, variant: both);

    for (final width in [390.0, 1200.0]) {
      testWidgets('at the side stands at the edge of a window of '
          '${width.round()}', (tester) async {
        window(tester, Size(width, 800));
        int? answer;
        await tester.pumpWidget(
          opener(
            (context) => unawaited(
              showWin95SideSheet<int>(
                context: context,
                title: const Text('Details'),
                actions: [
                  Win95Button(
                    onPressed: () => Navigator.pop(context, 7),
                    child: const Text('Apply'),
                  ),
                ],
                builder: (context) => const Text('Trip to Lisbon'),
              ).then((value) => answer = value),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final text = tester.getRect(find.text('Trip to Lisbon'));
        expect(text.left, greaterThan(width - 360));
        expect(text.right, lessThanOrEqualTo(width));
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(answer, 7);
        expect(find.text('Trip to Lisbon'), findsNothing);
      }, variant: both);
    }
  });

  group('a field', () {
    testWidgets('without a label has its name itself', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        page(
          const Center(
            child: Column(
              children: [
                Win95TextField(semanticLabel: 'City'),
                Win95SearchField(),
              ],
            ),
          ),
        ),
      );
      final search = RawWidgetsLocalizations.of(
        tester.element(find.byType(Win95SearchField)),
      ).searchFieldLabel;
      for (final (at, name) in [(0, 'City'), (1, search)]) {
        final data = tester
            .getSemantics(find.byType(EditableText).at(at))
            .getSemanticsData();
        expect(data.label, name);
        expect(data.flagsCollection.isTextField, isTrue);
      }
      semantics.dispose();
    }, variant: both);

    testWidgets('that opens a list is as wide as its words in a row', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Row(
              children: [
                Win95Select<String>(
                  items: const [Win95SelectItem(value: 'a', label: 'Attic')],
                  value: 'a',
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(Win95Select<String>)).width,
        inExclusiveRange(40, 120),
      );
    }, variant: both);
  });

  testWidgets('the bar of a split view is drawn whole', (tester) async {
    await tester.pumpWidget(
      page(
        const Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: Win95SplitView(first: SizedBox(), second: SizedBox()),
          ),
        ),
      ),
    );
    final bar = find.descendant(
      of: find.byType(Win95SplitView),
      matching: find.byType(Win95Paint),
    );
    expect(tester.getSize(bar), const Size(4, 200));
  }, variant: desktop);

  testWidgets('a tooltip stays beside the edge of a phone', (tester) async {
    window(tester, const Size(390, 800));
    await tester.pumpWidget(
      page(
        Align(
          alignment: Alignment.bottomRight,
          child: Win95Tooltip(
            message: 'Rather long words about this control',
            child: Win95Button(onPressed: () {}, child: const Text('B')),
          ),
        ),
      ),
    );
    await tester.longPress(find.byType(Win95Button));
    await tester.pumpAndSettle();
    final box = tester.getRect(
      find
          .ancestor(
            of: find.text('Rather long words about this control'),
            matching: find.byType(Win95Paint),
          )
          .first,
    );
    expect(box.right, 390 - 8);
    expect(box.bottom, lessThan(tester.getRect(find.byType(Win95Button)).top));
  }, variant: phone);

  group('people', () {
    testWidgets('the number of those left out takes the style of the group', (
      tester,
    ) async {
      const green = Color(0xFF00A000);
      await tester.pumpWidget(
        page(
          Center(
            child: Win95AvatarGroup(
              max: 1,
              style: Win95Style.from(backgroundColor: green),
              children: const [
                Win95Avatar(initials: 'LM', semanticLabel: 'Lena Moss'),
                Win95Avatar(initials: 'AK', semanticLabel: 'Arun Kale'),
              ],
            ),
          ),
        ),
      );
      final more = tester.widget<Win95Avatar>(
        find.widgetWithText(Win95Avatar, '+1'),
      );
      expect(more.style?.backgroundColor?.resolve({}), green);
    });

    testWidgets('an agent is the same drawing in larger text', (tester) async {
      for (final size in [16.0, 24.0, 32.0]) {
        final letters = <int>[];
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(
            app(
              Win95Avatar.agent(initials: 'PN', size: size),
              textScale: scale,
            ),
          );
          expect(
            tester.getSize(find.byType(Win95Avatar)),
            Size.square(size * scale),
          );
          letters.add(find.text('P').evaluate().length);
        }
        expect(letters.last, letters.first, reason: '$size');
      }
    }, variant: desktop);

    testWidgets('side by side have different colors', (tester) async {
      await tester.pumpWidget(
        page(
          const Center(
            child: Win95AvatarGroup(
              max: 6,
              children: [
                Win95Avatar(initials: 'LM', semanticLabel: 'Lena Moss'),
                Win95Avatar(initials: 'AK', semanticLabel: 'Arun Kale'),
                Win95Avatar(initials: 'RB', semanticLabel: 'Rosa Bell'),
                Win95Avatar(initials: 'SO', semanticLabel: 'Sam Oduya'),
                Win95Avatar(initials: 'NE', semanticLabel: 'Nils Ek'),
                Win95Avatar(initials: 'ML', semanticLabel: 'Mia Lund'),
              ],
            ),
          ),
        ),
      );
      // A pixel inside the edge of each.
      final painted = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final bytes = (await tester.runAsync(() async {
        final image = await painted.toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!;
      }))!;
      final colors = [
        for (final person in find.byType(Win95Avatar).evaluate())
          () {
            final box = person.renderObject! as RenderBox;
            final at = box.localToGlobal(const Offset(4, 4), ancestor: painted);
            return bytes.getUint32(
              4 * (at.dy.round() * painted.size.width.round() + at.dx.round()),
            );
          }(),
      ];
      expect(colors, hasLength(6));
      for (var i = 1; i < colors.length; i++) {
        expect(colors[i], isNot(colors[i - 1]), reason: '$i');
      }
    });
  });

  group('commands', () {
    Widget opener(List<String> done) => page(
      Center(
        child: Builder(
          builder: (context) => Win95Button(
            onPressed: () => unawaited(
              showWin95CommandPalette(
                context,
                commands: [
                  for (final name in ['New task', 'Open the calendar', 'Print'])
                    Win95Command(
                      label: name,
                      icon: const Win95Icon(Win95Icons.add),
                      onPressed: () => done.add(name),
                    ),
                ],
              ),
            ),
            child: const Text('Commands'),
          ),
        ),
      ),
    );

    testWidgets('are found by their words and done with Enter', (tester) async {
      final done = <String>[];
      await tester.pumpWidget(opener(done));
      await tester.tap(find.byType(Win95Button));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'cal');
      await tester.pumpAndSettle();
      expect(find.text('Print'), findsNothing);
      await press(tester, LogicalKeyboardKey.enter);
      expect(done, ['Open the calendar']);
      expect(find.byType(Win95CommandPalette), findsNothing);
    }, variant: desktop);

    testWidgets('have an icon in the color of their words', (tester) async {
      await tester.pumpWidget(opener([]));
      await tester.tap(find.byType(Win95Button));
      await tester.pumpAndSettle();
      final colors = Win95Theme.of(
        tester.element(find.byType(Win95CommandPalette)),
      ).colors;
      Color ink(int i) =>
          Win95IconColor.of(tester.element(find.byType(Win95Icon).at(i)));
      expect(ink(0), colors.onSelection);
      expect(ink(1), colors.fieldText);
    }, variant: desktop);
  });

  group('code', () {
    testWidgets('goes to the clipboard without the marks', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await tester.pumpWidget(
        page(
          const Center(
            child: Win95CodeBlock.lines(
              [
                Win95CodeLine('open();', change: Win95LineChange.removed),
                Win95CodeLine('close();', change: Win95LineChange.added),
              ],
              label: 'notes.dart',
              lineNumbers: true,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Win95Button));
      await tester.pumpAndSettle();
      expect(copied, contains('close();'));
      expect(copied, isNot(contains('+')));
    }, variant: both);
  });

  group('a range', () {
    Widget range() => page(
      Center(
        child: Kept<Win95RangeValues>(
          const Win95RangeValues(20, 60),
          width: 300,
          (value, change) => Win95RangeSlider(
            values: value,
            max: 100,
            divisions: 10,
            minGap: 10,
            onChanged: change,
            startLabel: 'Lowest price',
            endLabel: 'Highest price',
          ),
        ),
      ),
    );

    testWidgets('moves each thumb by itself', (tester) async {
      await tester.pumpWidget(range());
      final box = tester.getRect(find.byType(Win95RangeSlider));
      await tester.dragFrom(
        Offset(box.left + box.width * .6, box.center.dy),
        const Offset(70, 0),
      );
      await tester.pumpAndSettle();
      final Win95RangeValues(:start, :end) = valueOf<Win95RangeValues>(tester);
      expect(start, 20);
      expect(end, greaterThan(70));
    }, variant: both);

    testWidgets('moves with the arrow keys', (tester) async {
      await tester.pumpWidget(range());
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      final Win95RangeValues(:start, :end) = valueOf<Win95RangeValues>(tester);
      expect((start, end), (30, 50));
    }, variant: desktop);
  });

  testWidgets(
    'a progress bar without a value runs along, and stands still with '
    'Reduce Motion',
    (tester) async {
      for (final still in [false, true]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(reduceMotion: still, const Win95ProgressBar(value: null)),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final blocks = tester.widget<RawLoopBuilder>(
          find.byType(RawLoopBuilder),
        );
        expect(blocks.running, !still);
      }
    },
  );

  group('the menu of a text field', () {
    late TextEditingController text;
    String? copied;
    setUp(() {
      text = TextEditingController(text: 'Hall garden');
      copied = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String?;
            }
            return call.method == 'Clipboard.hasStrings'
                ? {'value': copied != null}
                : null;
          });
    });
    tearDown(() {
      text.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    for (final (name, key, shift) in [
      ('the Menu key', LogicalKeyboardKey.contextMenu, false),
      ('Shift and F10', LogicalKeyboardKey.f10, true),
    ]) {
      testWidgets('opens with $name, and the keys choose in it', (
        tester,
      ) async {
        await tester.pumpWidget(
          page(
            Center(
              child: SizedBox(
                width: 200,
                child: Win95TextField(controller: text, autofocus: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        text.selection = const TextSelection(baseOffset: 5, extentOffset: 11);
        await tester.pumpAndSettle();
        await press(tester, key, shift: shift);
        expect(find.text('Copy'), findsOneWidget);
        await press(tester, LogicalKeyboardKey.escape);
        expect(find.text('Copy'), findsNothing);
        expect(text.selection.textInside(text.text), 'garden');
        await press(tester, key, shift: shift);
        // From Cut, the first one that does something, to Copy.
        await press(tester, LogicalKeyboardKey.arrowDown);
        await press(tester, LogicalKeyboardKey.enter);
        expect((text.text, copied), ('Hall garden', 'garden'));
      }, variant: desktop);
    }
  });
}
