import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  final today = DateTime(2026, 11, 20);

  void useWindow(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  group('a calendar', () {
    Widget calendar({
      DateTime? first,
      DateTime? firstDate,
      DateTime? lastDate,
      bool Function(DateTime day)? selectable,
      TextDirection direction = TextDirection.ltr,
      double textScale = 1,
      bool autofocus = false,
    }) => app(
      textScale: textScale,
      Directionality(
        textDirection: direction,
        child: Kept<DateTime?>(
          first,
          width: 366,
          (value, change) => Align(
            alignment: Alignment.topLeft,
            heightFactor: 1,
            child: MacOs9Calendar(
              selectedDate: value,
              onDateChanged: change,
              currentDate: today,
              firstDate: firstDate,
              lastDate: lastDate,
              selectableDayPredicate: selectable,
              autofocus: autofocus,
            ),
          ),
        ),
      ),
    );
    DateTime? value(WidgetTester tester) => valueOf<DateTime?>(tester);

    testWidgets('chooses a day', (tester) async {
      await tester.pumpWidget(calendar());
      expect(find.text('November 2026'), findsOneWidget);
      await tester.tap(find.text('12'));
      await tester.pump();
      expect(value(tester), DateTime(2026, 11, 12));
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(value(tester), DateTime(2026, 11, 12));
    }, variant: both);

    testWidgets('chooses a range with two presses', (tester) async {
      await tester.pumpWidget(
        app(
          Kept<MacOs9DateRange?>(
            null,
            width: 366,
            (value, change) => MacOs9Calendar.range(
              selectedRange: value,
              onRangeChanged: change,
              currentDate: today,
            ),
          ),
        ),
      );
      await tester.tap(find.text('20'));
      await tester.pump();
      expect(valueOf<MacOs9DateRange?>(tester), isNull);
      // An earlier day is the first one instead.
      await tester.tap(find.text('16'));
      await tester.pump();
      expect(valueOf<MacOs9DateRange?>(tester), isNull);
      await tester.tap(find.text('22'));
      await tester.pump();
      final range = MacOs9DateRange(
        start: DateTime(2026, 11, 16),
        end: DateTime(2026, 11, 22),
      );
      expect(valueOf<MacOs9DateRange?>(tester), range);
      expect(range.hashCode, valueOf<MacOs9DateRange?>(tester).hashCode);
    }, variant: both);

    testWidgets('a range from the app replaces a first day', (tester) async {
      Widget of(MacOs9DateRange range) => app(
        SizedBox(
          width: 366,
          child: MacOs9Calendar.range(
            selectedRange: range,
            onRangeChanged: (_) {},
            currentDate: today,
          ),
        ),
      );
      await tester.pumpWidget(
        of(
          MacOs9DateRange(
            start: DateTime(2026, 11, 16),
            end: DateTime(2026, 11, 22),
          ),
        ),
      );
      await tester.pumpWidget(
        of(
          MacOs9DateRange(
            start: DateTime(2026, 10, 5),
            end: DateTime(2026, 10, 11),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
    }, variant: both);

    testWidgets('follows the keys', (tester) async {
      await tester.pumpWidget(
        calendar(first: DateTime(2026, 11, 20), autofocus: true),
      );
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.arrowRight);
      await key(tester, LogicalKeyboardKey.enter);
      expect(value(tester), DateTime(2026, 11, 28));
    }, variant: desktop);

    testWidgets('keeps its height from month to month', (tester) async {
      await tester.pumpWidget(calendar());
      final size = tester.getSize(find.byType(MacOs9Calendar));
      final next = tester.getCenter(find.bySemanticsLabel('Next month'));
      for (var i = 0; i < 12; i++) {
        await tester.tapAt(next);
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(MacOs9Calendar)), size);
      }
      expect(find.text('November 2027'), findsOneWidget);
      // Every day is inside its frame.
      final frame = tester.getRect(find.byType(MacOs9Calendar));
      expect(
        tester.getRect(find.text('30')).bottom,
        lessThan(frame.bottom - 2),
      );
    }, variant: both);

    testWidgets('its month opens the months of the year', (tester) async {
      await tester.pumpWidget(calendar());
      await tester.tap(find.text('November 2026'));
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(MacOs9Calendar));
      expect(find.text('30'), findsNothing);
      await tester.tap(find.textContaining('Apr'));
      await tester.pumpAndSettle();
      expect(find.text('April 2026'), findsOneWidget);
      expect(tester.getSize(find.byType(MacOs9Calendar)), size);
    }, variant: both);

    testWidgets('stays within its limits', (tester) async {
      await tester.pumpWidget(
        calendar(
          firstDate: DateTime(2026, 11, 5),
          lastDate: DateTime(2026, 11, 25),
          selectable: (day) => day.weekday != DateTime.sunday,
        ),
      );
      for (final name in ['4', '26', '15']) {
        await tester.tap(find.text(name), warnIfMissed: false);
        await tester.pump();
        expect(value(tester), isNull, reason: name);
      }
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(value(tester), DateTime(2026, 11, 5));
    }, variant: both);

    testWidgets('a disabled one chooses nothing', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 366,
            child: MacOs9Calendar(
              selectedDate: null,
              onDateChanged: null,
              currentDate: today,
            ),
          ),
        ),
      );
      await tester.tap(find.text('12'), warnIfMissed: false);
      expect(tester.takeException(), isNull);
    }, variant: both);

    testWidgets('is turned round from right to left', (tester) async {
      await tester.pumpWidget(calendar(direction: TextDirection.rtl));
      expect(
        tester.getCenter(find.text('12')).dx,
        greaterThan(tester.getCenter(find.text('13')).dx),
      );
      expect(
        tester.getCenter(find.bySemanticsLabel('Next month')).dx,
        lessThan(tester.getCenter(find.bySemanticsLabel('Previous month')).dx),
      );
    }, variant: both);

    testWidgets('has room for large letters', (tester) async {
      useWindow(tester, const Size(900, 1400));
      for (final scale in const [1.5, 2.0, 3.0]) {
        await tester.pumpWidget(calendar(textScale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$scale');
        expect(
          tester.getRect(find.text('25')).right,
          lessThanOrEqualTo(tester.getRect(find.text('26')).left),
          reason: '$scale',
        );
      }
    }, variant: both);

    testWidgets('a finger has room for every day', (tester) async {
      await tester.pumpWidget(calendar());
      final name = RegExp('November 12, 2026');
      final size = tester.getSize(find.bySemanticsLabel(name));
      expect(size.width, greaterThanOrEqualTo(40));
      expect(size.height, greaterThanOrEqualTo(40));
    }, variant: phone);
  });

  group('a sheet', () {
    late Object? result;
    setUp(() => result = 'open');

    Widget page({
      bool dismissible = true,
      double textScale = 1,
      List<double>? snapSizes,
      int rows = 1,
    }) => MacOs9App(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: MacOs9Scaffold(
        appBar: MacOs9AppBar(
          title: const Text('Time'),
          actions: [
            MacOs9IconButton(
              icon: const MacOs9Icon(MacOs9Icons.add),
              semanticLabel: 'Add',
              onPressed: () {},
            ),
          ],
        ),
        body: Builder(
          builder: (context) => Align(
            alignment: Alignment.topCenter,
            child: MacOs9Button(
              autofocus: true,
              onPressed: () async => result = await showMacOs9BottomSheet<int>(
                context: context,
                title: const Text('Choose Days'),
                snapSizes: snapSizes,
                barrierDismissible: dismissible,
                leadingActions: const [Text('7 days')],
                actions: [
                  MacOs9Button(
                    isDefault: true,
                    onPressed: () => Navigator.pop(context, 7),
                    child: const Text('OK'),
                  ),
                ],
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < rows; i++)
                      SizedBox(height: 60, child: Text('Row $i')),
                  ],
                ),
              ),
              child: const Text('Choose'),
            ),
          ),
        ),
      ),
    );

    Future<void> open(WidgetTester tester, [Widget? widget]) async {
      useWindow(tester, const Size(402, 800));
      await tester.pumpWidget(widget ?? page());
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(find.text('Choose Days'), findsOneWidget);
    }

    testWidgets('stands at the foot and returns a value', (tester) async {
      await open(tester);
      final sheet = tester.getRect(find.byType(MacOs9Sheet));
      expect(sheet.bottom, 800);
      expect(sheet.width, 402);
      expect(sheet.top, greaterThan(400));
      // What is beside the buttons is level with them.
      expect(
        tester.getCenter(find.text('7 days')).dy,
        moreOrLessEquals(tester.getCenter(find.text('OK')).dy, epsilon: 2),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, 7);
      expect(find.byType(MacOs9Sheet), findsNothing);
    }, variant: phone);

    testWidgets('closes with its tab, beside it, with a drag and with Escape', (
      tester,
    ) async {
      final ways = <String, Future<void> Function()>{
        'tab': () => tester.tap(find.text('Choose Days')),
        'beside': () => tester.tapAt(const Offset(200, 200)),
        'drag': () =>
            tester.fling(find.text('Choose Days'), const Offset(0, 300), 1500),
        'Escape': () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      };
      for (final MapEntry(key: name, value: close) in ways.entries) {
        result = 'open';
        await open(tester);
        await close();
        await tester.pumpAndSettle();
        expect(result, isNull, reason: name);
        expect(find.byType(MacOs9Sheet), findsNothing, reason: name);
      }
    }, variant: phone);

    testWidgets('a tap beside it can do nothing', (tester) async {
      await open(tester, page(dismissible: false));
      await tester.tapAt(const Offset(200, 200));
      await tester.pumpAndSettle();
      expect(result, 'open');
      expect(find.byType(MacOs9Sheet), findsOneWidget);
    }, variant: phone);

    testWidgets('the title of the page behind it is at rest', (tester) async {
      double buttons() => tester
          .widget<Opacity>(
            find.ancestor(
              of: find.byType(MacOs9IconButton),
              matching: find.byType(Opacity),
            ),
          )
          .opacity;
      await open(tester);
      expect(buttons(), 0);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(buttons(), 1);
    }, variant: phone);

    testWidgets('scrolls a long content between its tab and its buttons', (
      tester,
    ) async {
      await open(tester, page(rows: 30));
      expect(tester.takeException(), isNull);
      expect(find.text('OK').hitTestable(), findsOneWidget);
      await tester.drag(find.text('Row 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Row 3')).top,
        lessThan(tester.getRect(find.text('Choose Days')).bottom + 100),
      );
      expect(find.byType(MacOs9Sheet), findsOneWidget);
    }, variant: phone);

    testWidgets('rests at the heights it is given', (tester) async {
      await open(tester, page(snapSizes: const [.5, .9]));
      final top = tester.getRect(find.byType(MacOs9Sheet)).top;
      expect(top, moreOrLessEquals(400, epsilon: 2));
      await tester.fling(find.text('Choose Days'), const Offset(0, -200), 1000);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(MacOs9Sheet)).top, lessThan(top - 200));
    }, variant: phone);

    testWidgets('is a dialog in a wide window', (tester) async {
      useWindow(tester, const Size(1000, 800));
      await tester.pumpWidget(page());
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(find.byType(MacOs9Sheet));
      expect(sheet.bottom, lessThan(700));
      expect(sheet.center.dx, moreOrLessEquals(500, epsilon: 1));
      await key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(result, isNull);
    }, variant: both);

    testWidgets('a screen reader hears its title first', (tester) async {
      await open(tester);
      expect(
        tester.getSemantics(find.text('Choose Days')),
        isSemantics(label: 'Choose Days', isHeader: true, namesRoute: true),
      );
    }, variant: phone);

    testWidgets('has room for large letters', (tester) async {
      for (final scale in const [1.5, 2.0, 3.0]) {
        await open(tester, page(textScale: scale));
        expect(tester.takeException(), isNull, reason: '$scale');
        await key(tester, LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    }, variant: phone);
  });

  group('a chart', () {
    Widget chart({
      ValueChanged<int?>? onActive,
      TextDirection direction = TextDirection.ltr,
      double textScale = 1,
    }) => app(
      textScale: textScale,
      Directionality(
        textDirection: direction,
        child: SizedBox(
          width: 360,
          child: MacOs9BarChart(
            semanticLabel: 'Hours this week',
            categories: const ['Mon', 'Tue', 'Wed'],
            values: const [2, 4, null],
            highlighted: 1,
            valueFormat: const MacOs9ChartValueFormat(suffix: ' h'),
            onActiveChanged: onActive,
            autofocus: true,
          ),
        ),
      ),
    );

    testWidgets('says what it shows', (tester) async {
      await tester.pumpWidget(chart());
      expect(find.bySemanticsLabel(RegExp('Hours this week')), findsOneWidget);
      expect(
        tester.getRect(find.text('4 h')).top,
        lessThan(tester.getRect(find.text('2 h')).top),
      );
    }, variant: both);

    testWidgets('is read with the arrow keys, from the start', (tester) async {
      for (final direction in TextDirection.values) {
        final seen = <int?>[];
        await tester.pumpWidget(
          chart(onActive: seen.add, direction: direction),
        );
        await tester.pump();
        final next = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        await key(tester, next);
        await key(tester, next);
        expect(seen, [0, 1], reason: '$direction');
        expect(
          tester.getCenter(find.text('Mon')).dx <
              tester.getCenter(find.text('Tue')).dx,
          direction == TextDirection.ltr,
        );
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: desktop);

    testWidgets('tells which column a finger is on', (tester) async {
      final seen = <int?>[];
      await tester.pumpWidget(chart(onActive: seen.add));
      await tester.tapAt(
        tester.getRect(find.text('Tue')).topCenter - const Offset(0, 40),
      );
      await tester.pump();
      expect(seen.first, 1);
    }, variant: phone);

    testWidgets('fits with large letters', (tester) async {
      await tester.pumpWidget(chart(textScale: 2));
      expect(tester.takeException(), isNull);
    }, variant: both);
  });

  testWidgets('a grey line is as high as the text that comes', (tester) async {
    for (final scale in const [1.0, 2.0]) {
      await tester.pumpWidget(
        app(
          textScale: scale,
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MacOs9Skeleton.text(width: 120, semanticLabel: 'Loading'),
              MacOs9Text('Sam'),
              MacOs9Skeleton(width: 32, height: 32),
            ],
          ),
        ),
      );
      final line = tester.getSize(find.byType(MacOs9Skeleton).first);
      expect(line.width, 120);
      expect(line.height, tester.getSize(find.byType(MacOs9Text)).height);
      expect(
        tester.getSize(find.byType(MacOs9Skeleton).last),
        const Size(32, 32),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    }
  }, variant: both);

  group('an empty page', () {
    Widget view({double textScale = 1, VoidCallback? add}) => app(
      textScale: textScale,
      MacOs9StatusView(
        picture: const SizedBox(width: 88, height: 74),
        title: const Text('No tasks yet'),
        message: const Text('What has to happen before the market opens?'),
        actions: [
          MacOs9Button(
            isDefault: true,
            onPressed: add ?? () {},
            child: const Text('New Task'),
          ),
          MacOs9Button(
            onPressed: () {},
            child: const Text('Let Quill Plan It'),
          ),
        ],
      ),
    );

    testWidgets('has a heading and its buttons below each other', (
      tester,
    ) async {
      var added = 0;
      await tester.pumpWidget(view(add: () => added++));
      expect(
        tester.getSemantics(find.text('No tasks yet')),
        isSemantics(isHeader: true),
      );
      final buttons = find.byType(MacOs9Button);
      final first = tester.getRect(buttons.first);
      final second = tester.getRect(buttons.last);
      expect(first.center.dx, second.center.dx);
      expect(first.width, second.width);
      await tester.tap(find.text('New Task'));
      expect(added, 1);
    }, variant: both);

    testWidgets('scrolls when it has no room', (tester) async {
      useWindow(tester, const Size(320, 240));
      await tester.pumpWidget(view(textScale: 3));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('New Task'));
      await tester.pumpAndSettle();
      expect(find.text('New Task').hitTestable(), findsOneWidget);
    }, variant: both);
  });

  testWidgets('the steps say which one it is', (tester) async {
    for (final (step, name, number) in const [
      (0, 'Name', '1 of 3'),
      (1, 'People', '2 of 3'),
      (3, 'Dates', '3 of 3'),
    ]) {
      await tester.pumpWidget(
        app(
          MacOs9StepProgress(
            steps: const ['Name', 'People', 'Dates'],
            currentStep: step,
          ),
        ),
      );
      final read = tester.getSemantics(find.byType(MacOs9StepProgress));
      expect('${read.label} ${read.value}', contains(name));
      expect('${read.label} ${read.value}', contains(number));
    }
  }, variant: both);

  testWidgets('the sign of a command grows with its letters', (tester) async {
    for (final scale in const [1.0, 2.0]) {
      await tester.pumpWidget(
        app(
          textScale: scale,
          MacOs9Menu(
            entries: [
              MacOs9MenuEntry(
                label: 'Agents',
                icon: MacOs9Paint(size: const (16, 16), painter: (_) {}),
                onPressed: () {},
              ),
            ],
            builder: (context, anchor) => MacOs9BevelButton(
              onPressed: anchor.toggle,
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      final sign = find.byWidgetPredicate(
        (widget) => widget is MacOs9Paint && widget.size == (16, 16),
      );
      expect(tester.getSize(sign), Size.square(16 * scale));
      expect(
        tester.getCenter(sign).dy,
        moreOrLessEquals(tester.getCenter(find.text('Agents')).dy, epsilon: 2),
      );
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: both);

  testWidgets('a note at the end of a row is seen and heard', (tester) async {
    await tester.pumpWidget(
      app(
        MacOs9Menu(
          entries: [
            MacOs9MenuEntry(
              label: 'Agents',
              detail: '2 at work',
              onPressed: () {},
            ),
          ],
          builder: (context, anchor) => MacOs9BevelButton(
            onPressed: anchor.toggle,
            child: const Text('Menu'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('2 at work')).left,
      greaterThan(tester.getRect(find.text('Agents')).right),
    );
    expect(
      find.bySemanticsLabel(RegExp('Agents[^]*2 at work')),
      findsOneWidget,
    );
  }, variant: both);

  testWidgets('a text size that the app sets reaches every part', (
    tester,
  ) async {
    final scale = ValueNotifier(1.0);
    addTearDown(scale.dispose);
    await tester.pumpWidget(
      MacOs9App(
        builder: (context, child) => ValueListenableBuilder(
          valueListenable: scale,
          builder: (context, scale, _) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MacOs9Button(onPressed: () {}, child: const Text('Save')),
              const Text('Draft'),
              const SizedBox(width: 200, child: MacOs9TextField()),
            ],
          ),
        ),
      ),
    );
    final field = find.byType(EditableText);
    await tester.enterText(field, 'Notes');
    final button = tester.getSize(find.text('Save'));
    final words = tester.getSize(find.text('Draft'));
    scale.value = 2;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('Save')).height, 2 * button.height);
    expect(tester.getSize(find.text('Draft')).height, 2 * words.height);
    // What was written is still there.
    expect(tester.widget<EditableText>(field).controller.text, 'Notes');
  });

  testWidgets('the rail is wide enough for its longest word', (tester) async {
    await tester.pumpWidget(
      app(
        textScale: 2,
        MacOs9NavigationRail(
          destinations: const [
            MacOs9Destination(
              icon: MacOs9Icon(MacOs9Icons.home),
              label: 'Today',
            ),
            MacOs9Destination(
              icon: MacOs9Icon(MacOs9Icons.folder),
              label: 'Notifications',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    final word = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Notifications'),
        matching: find.byType(RichText),
      ),
    );
    expect(
      word.computeMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(word.size.width),
    );
  });
}
