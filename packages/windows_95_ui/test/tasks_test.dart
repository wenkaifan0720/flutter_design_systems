// What finds, filters and tells: the search field, chips, links, pictures of
// people and messages.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  Color inkOf(WidgetTester tester, String words) => tester
      .widget<RichText>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;

  group('a search field', () {
    Widget field(List<String> heard) => app(
      SizedBox(
        width: 300,
        child: Win95SearchField(hintText: 'Find a task', onChanged: heard.add),
      ),
    );

    testWidgets('has a hint until something is typed', (tester) async {
      await tester.pumpWidget(field([]));
      expect(
        inkOf(tester, 'Find a task'),
        const Win95Colors.light().secondaryText,
      );
      // The magnifying glass is before it.
      expect(
        tester.getRect(find.text('Find a task')).left,
        defaultTargetPlatform == TargetPlatform.windows ? 25 : 34,
      );
      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(label: 'Search\nFind a task', isTextField: true),
      );
      expect(find.bySemanticsLabel('Clear'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'map');
      await tester.pump();
      expect(
        tester
            .widgetList<Opacity>(
              find.ancestor(
                of: find.text('Find a task'),
                matching: find.byType(Opacity),
              ),
            )
            .any((widget) => widget.opacity == 1),
        isFalse,
      );
    }, variant: both);

    for (final way in const ['its button', 'Escape']) {
      testWidgets('is cleared with $way', (tester) async {
        final heard = <String>[];
        await tester.pumpWidget(field(heard));
        await tester.enterText(find.byType(EditableText), 'map');
        await tester.pump();
        if (way == 'Escape') {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        } else {
          await tester.tap(find.bySemanticsLabel('Clear'));
        }
        await tester.pump();
        expect(heard, ['map', '']);
        expect(find.text('map'), findsNothing);
        expect(find.bySemanticsLabel('Clear'), findsNothing);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
          reason: 'the next search can be typed at once',
        );
      }, variant: both);
    }

    testWidgets('stays one text field for a screen reader as its button comes '
        'and goes', (tester) async {
      await tester.pumpWidget(field([]));
      SemanticsNode node() => find.semantics
          .byPredicate(
            (node) =>
                !node.isMergedIntoParent &&
                node.getSemanticsData().flagsCollection.isTextField,
          )
          .evaluate()
          .single;
      final first = node().id;
      for (final typed in ['m', 'map', '']) {
        await tester.enterText(find.byType(EditableText), typed);
        await tester.pump();
        expect(node().id, first, reason: typed);
        expect(node(), isSemantics(isTextField: true, value: typed));
      }
    }, variant: both);

    testWidgets('keeps its height when its button comes', (tester) async {
      await tester.pumpWidget(field([]));
      final before = tester.getSize(find.byType(Win95SearchField));
      await tester.enterText(find.byType(EditableText), 'map');
      await tester.pump();
      expect(tester.getSize(find.byType(Win95SearchField)), before);
    }, variant: both);
  });

  group('a chip', () {
    Widget chip(bool first, {TextDirection direction = TextDirection.ltr}) =>
        app(
          Directionality(
            textDirection: direction,
            child: Kept<bool>(
              first,
              width: 300,
              (value, change) => Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: Win95Chip(
                  label: const Text('Needs you'),
                  selected: value,
                  onSelected: change,
                ),
              ),
            ),
          ),
        );

    testWidgets('is on or off with a press', (tester) async {
      await tester.pumpWidget(chip(false));
      final semantics = find.bySemanticsLabel('Needs you');
      expect(
        tester.getSemantics(semantics),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      await tester.tap(find.byType(Win95Chip));
      await tester.pump();
      expect(valueOf<bool>(tester), isTrue);
      expect(tester.getSemantics(semantics), isSemantics(isSelected: true));
      await tester.tap(find.byType(Win95Chip));
      await tester.pump();
      expect(valueOf<bool>(tester), isFalse);
    }, variant: both);

    testWidgets('has its tick at the start', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(chip(true, direction: direction));
        final all = tester.getRect(find.byType(Win95Chip));
        final words = tester.getRect(find.text('Needs you'));
        final (start, end) = direction == TextDirection.ltr
            ? (words.left - all.left, all.right - words.right)
            : (all.right - words.right, words.left - all.left);
        expect(start, greaterThan(end), reason: '$direction');
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: both);

    testWidgets('can be pressed in 40 pixels and is drawn in 30', (
      tester,
    ) async {
      await tester.pumpWidget(chip(false));
      expect(tester.getSize(find.byType(Win95Chip)).height, 40);
      final drawn = find.descendant(
        of: find.byType(Win95Chip),
        matching: find.byType(Win95Paint),
      );
      expect(tester.getSize(drawn.first).height, 30);
    }, variant: phone);

    testWidgets('has a cross that removes it, apart from a press on it', (
      tester,
    ) async {
      var removed = 0, pressed = 0;
      await tester.pumpWidget(
        app(
          Win95Chip(
            label: const Text('Signs'),
            onPressed: () => pressed++,
            onDeleted: () => removed++,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Delete Signs'));
      expect((removed, pressed), (1, 0));
      await tester.tap(find.text('Signs'));
      expect((removed, pressed), (1, 1));
    }, variant: both);

    testWidgets('only says something when it has nothing to do', (
      tester,
    ) async {
      await tester.pumpWidget(app(const Win95Chip(label: Text('Draft'))));
      expect(
        tester.getSemantics(find.text('Draft')),
        isSemantics(label: 'Draft', hasTapAction: false, isButton: false),
      );
      expect(inkOf(tester, 'Draft'), const Win95Colors.light().text);
    }, variant: both);
  });

  group('a link', () {
    testWidgets('opens with a press and with Enter', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          Win95Link(
            autofocus: true,
            onPressed: () => opened++,
            child: const Text('Read the guide'),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Read the guide')),
        isSemantics(isLink: true, hasTapAction: true),
      );
      await tester.tap(find.byType(Win95Link));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(opened, 2);
      expect(inkOf(tester, 'Read the guide'), const Win95Colors.light().link);
    }, variant: both);

    testWidgets('has a line below its letters', (tester) async {
      await tester.pumpWidget(
        app(Win95Link(onPressed: () {}, child: const Text('Undo'))),
      );
      final words = tester.getRect(find.text('Undo'));
      expect(
        tester.renderObject(
          find
              .descendant(
                of: find.byType(Win95Link),
                matching: find.byType(Win95Paint),
              )
              .first,
        ),
        paints
          ..paragraph()
          ..rect(color: const Win95Colors.light().link),
      );
      expect(words.height, 13);
    }, variant: desktop);
  });

  group('a picture of somebody', () {
    testWidgets('has the first letters and always the same colour', (
      tester,
    ) async {
      final colours = <Color>[];
      for (final letters in const ['MR', 'SO', 'MR']) {
        await tester.pumpWidget(app(Win95Avatar(initials: letters)));
        expect(tester.getSize(find.byType(Win95Avatar)), const Size(32, 32));
        late Color ground;
        expect(
          tester.renderObject(find.byType(Win95Paint)),
          paints..something((method, arguments) {
            if (method != #drawRect) return false;
            ground = (arguments[1] as Paint).color;
            return true;
          }),
        );
        colours.add(ground);
      }
      expect(colours[0], colours[2]);
      expect(colours[0], isNot(colours[1]));
    }, variant: both);

    testWidgets('grows with the text', (tester) async {
      for (final picture in const [
        Win95Avatar(initials: 'MR'),
        Win95Avatar.agent(initials: 'Quill'),
      ]) {
        await tester.pumpWidget(app(picture, textScale: 2));
        expect(tester.getSize(find.byType(Win95Avatar)), const Size(64, 64));
      }
      expect(find.text('Q'), findsOneWidget);
    }, variant: both);

    testWidgets('is read only with a name of its own', (tester) async {
      await tester.pumpWidget(app(const Win95Avatar(initials: 'MR')));
      expect(find.bySemanticsLabel('MR'), findsNothing);
      await tester.pumpWidget(
        app(const Win95Avatar(initials: 'MR', semanticLabel: 'Maya Reed')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Maya Reed')),
        isSemantics(label: 'Maya Reed', isImage: true),
      );
    }, variant: both);
  });

  group('a message', () {
    late BuildContext page;
    Future<void> open(
      WidgetTester tester, {
      bool reduceMotion = false,
      Size window = const Size(402, 800),
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      if (reduceMotion) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
      }
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        Win95App(
          home: Column(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) {
                    page = context;
                    return const SizedBox.expand();
                  },
                ),
              ),
              Win95NavigationBar(
                destinations: const [
                  Win95Destination(
                    icon: Win95Icon(Win95Icons.check),
                    label: 'Tasks',
                  ),
                  Win95Destination(
                    icon: Win95Icon(Win95Icons.more),
                    label: 'Chats',
                  ),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
            ],
          ),
        ),
      );
    }

    final balloon = find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_Balloon',
    );

    testWidgets('stands above the bar and goes after four seconds', (
      tester,
    ) async {
      await open(tester);
      showWin95Toast(page, const Text('Saved'));
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(Win95NavigationBar));
      expect(tester.getRect(balloon).bottom, bar.top - 7);
      expect(tester.getCenter(balloon).dx, closeTo(201, 1));
      await tester.pump(const Duration(milliseconds: 3500));
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    }, variant: phone);

    testWidgets('is in the corner of a window', (tester) async {
      await open(tester, window: const Size(800, 600));
      showWin95Toast(page, const Text('Saved'), title: const Text('Notes'));
      await tester.pumpAndSettle();
      expect(tester.getRect(balloon).right, 800 - 4);
    }, variant: desktop);

    testWidgets('undoes, and closes then', (tester) async {
      await open(tester);
      var undone = 0;
      showWin95Toast(
        page,
        const Text('Print attendance sheets'),
        title: const Text('Task done'),
        actionLabel: const Text('Undo'),
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      final link = tester.getRect(find.byType(Win95Link));
      expect(
        link.height,
        defaultTargetPlatform == TargetPlatform.android ? 40 : lessThan(20),
      );
      double lettersOf(String words) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(words),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .fontSize!;
      expect(lettersOf('Undo'), lettersOf('Print attendance sheets'));
      await tester.tap(find.byType(Win95Link));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Task done'), findsNothing);
    }, variant: both);

    testWidgets('closes with a press on it', (tester) async {
      await open(tester);
      var undone = 0;
      showWin95Toast(
        page,
        const Text('Print attendance sheets'),
        actionLabel: const Text('Undo'),
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Print attendance sheets'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(undone, 0);
    }, variant: both);

    testWidgets('comes at once with Reduce Motion', (tester) async {
      await open(tester, reduceMotion: true);
      showWin95Toast(page, const Text('Saved'));
      await tester.pump();
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }, variant: both);

    testWidgets('has room for long words and large letters', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await open(tester, window: const Size(320, 800));
      showWin95Toast(
        page,
        const Text('Everybody who works on the task has been told about it.'),
        title: const Text('The task has been marked as done'),
        actionLabel: const Text('Undo'),
        onAction: () {},
        persist: true,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final all = tester.getRect(balloon);
      expect((all.left >= 0, all.right <= 320), (true, true));
      for (final words in const [
        'Everybody who works on the task has been told about it.',
        'The task has been marked as done',
      ]) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(words),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      await tester.tap(
        find.text('Everybody who works on the task has been told about it.'),
      );
      await tester.pumpAndSettle();
    }, variant: both);
  });
}
