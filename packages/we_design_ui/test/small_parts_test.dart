// The small parts for chats and agents: what changes in place, what arrives,
// what is at work.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/small_parts.dart';

import 'support.dart';

const _levels = [0.2, 0.7, 0.4, 0.9, 0.5, 0.3, 0.8, 0.6];
const _length = Duration(seconds: 20);

const _change = [
  WeCodeLine('final hours = entries', number: 11),
  WeCodeLine(
    '    .reduce((a, b) => a + b);',
    number: 12,
    change: WeLineChange.removed,
  ),
  WeCodeLine(
    '    .fold(0.0, (a, b) => a + b);',
    number: 12,
    change: WeLineChange.added,
  ),
];

/// A part whose value a test changes.
class _Turns<T> extends StatefulWidget {
  const _Turns({super.key, required this.first, required this.builder});

  final T first;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_Turns<T>> createState() => _TurnsState<T>();
}

class _TurnsState<T> extends State<_Turns<T>> {
  late T value = widget.first;

  void turn(T to) => setState(() => value = to);

  @override
  Widget build(BuildContext context) => widget.builder(context, value);
}

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => WeApp(
        theme: brightness == Brightness.dark
            ? WeThemeData.dark()
            : WeThemeData.light(),
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => WeSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          WeAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => WeCounter(value: value),
      arrivingText: (text, done) => WeArrivingText(text, done: done),
      followEnd: (controller, newCount, child) =>
          WeFollowEnd(controller: controller, newCount: newCount, child: child),
      followEndAt: (controller, alignment, child) => WeFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => WeFollowEnd(
        controller: controller,
        alignment: alignment,
        style: WeStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => WeTaskMark(state: state, size: size),
      codeBlock: (lines, label) =>
          WeCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => WeSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: WeSoundBars.recording,
      timeline: (entries) => WeTimeline(
        entries: [
          for (final (title, mark) in entries)
            WeTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => WeCard(child: child),
        'disclosure': (child) => WeDisclosure(
          initiallyExpanded: true,
          title: const Text('Names'),
          child: child,
        ),
        'list row': (child) => WeListTile(title: child),
        'list group': (child) => WeListGroup(children: [child]),
      },
      textField: () => WeTextField(labelText: 'Name', onChanged: (_) {}),
    ),
    loadFonts: weLoadFonts,
  );

  buildsEverywhere({
    'a swap': () => WeSwap<bool>(
      value: true,
      builder: (context, on) => const Text('Following'),
    ),
    'rows': () => WeAnimatedRows<String>(
      items: const ['Proof the studio map', 'Edit the walking route'],
      spacing: 8,
      itemBuilder: (context, item) => Text(item),
    ),
    'a counter': () => const WeCounter(value: 1204),
    'arriving text': () => WeArrivingText(
      'Six prints are ready for the hallway ',
      done: false,
      isNew: true,
    ),
    'marks': () => Wrap(
      children: [
        for (final state in WeTaskState.values) WeTaskMark(state: state),
      ],
    ),
    'code': () => const WeCodeBlock.lines(
      _change,
      label: 'hours.dart',
      lineNumbers: true,
    ),
    'code that wraps': () => WeCodeBlock(
      'flutter pub add we_design_ui && flutter run --release',
      wrap: true,
    ),
    'sound': () => WeSoundBars(
      levels: _levels,
      position: const Duration(seconds: 8),
      duration: _length,
      onSeek: (_) {},
    ),
    'a recording': () => const WeSoundBars.recording(0.6),
  });

  testWidgets('A swap goes from one piece to the other in place', (
    tester,
  ) async {
    final key = GlobalKey<_TurnsState<bool>>();
    await show(
      tester,
      _Turns<bool>(
        key: key,
        first: false,
        builder: (context, on) => WeSwap<bool>(
          value: on,
          builder: (context, on) => Text(on ? 'Following' : 'Follow'),
        ),
      ),
    );
    final before = tester.getSize(find.byType(WeSwap<bool>)).width;
    key.currentState!.turn(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsNothing);
    expect(
      tester.getSize(find.byType(WeSwap<bool>)).width,
      greaterThan(before),
    );
  });

  testWidgets('Rows come, go and move to their places', (tester) async {
    final key = GlobalKey<_TurnsState<List<String>>>();
    await show(
      tester,
      _Turns<List<String>>(
        key: key,
        first: const ['One', 'Two'],
        builder: (context, items) => WeAnimatedRows<String>(
          items: items,
          spacing: 8,
          itemBuilder: (context, item) => Text(item),
        ),
      ),
    );
    key.currentState!.turn(const ['Three', 'Two', 'One']);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Three'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('One')).dy,
      greaterThan(tester.getTopLeft(find.text('Two')).dy),
    );
    key.currentState!.turn(const ['Two']);
    await tester.pumpAndSettle();
    expect(find.text('Three'), findsNothing);
  });

  testWidgets('A counter is heard as its whole number', (tester) async {
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 1204,
        builder: (context, value) =>
            WeCounter(value: value, format: (value) => '$value h'),
      ),
    );
    key.currentState!.turn(1211);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.bySemanticsLabel('1211 h'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('A list stays at its end until its reader scrolls', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 30,
        builder: (context, count) => SizedBox(
          height: 200,
          child: WeFollowEnd(
            controller: scroll,
            newCount: count - 30,
            child: ListView(
              controller: scroll,
              children: [for (var i = 0; i < count; i++) Text('Row $i')],
            ),
          ),
        ),
      ),
    );
    expect(scroll.position.extentAfter, 0);
    expect(find.byType(RawButton), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    final kept = scroll.offset;
    key.currentState!.turn(33);
    await tester.pumpAndSettle();
    expect(scroll.offset, kept);
    expect(find.text('3 new'), findsOneWidget);
    await tester.tap(find.text('3 new'));
    await tester.pumpAndSettle();
    expect(scroll.position.extentAfter, 0);
    expect(find.byType(RawButton), findsNothing);
  });

  testWidgets('Work has a colour once it goes on, and none before', (
    tester,
  ) async {
    for (final state in WeTaskState.values) {
      await show(
        tester,
        WeTaskMark(state: state, size: 40),
        width: 60,
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 600));
      final most = (await colour(tester)).most;
      switch (state) {
        case WeTaskState.waiting || WeTaskState.paused:
          expect(most, lessThan(8), reason: '$state');
        case _:
          expect(most, greaterThan(40), reason: '$state');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('A mark says its state, its own words, or nothing', (
    tester,
  ) async {
    await show(tester, const WeTaskMark(state: WeTaskState.done));
    expect(find.bySemanticsLabel('Done'), findsOneWidget);
    await show(
      tester,
      const WeTaskMark(state: WeTaskState.done, semanticLabel: 'Sent'),
    );
    expect(find.bySemanticsLabel('Sent'), findsOneWidget);
    await show(
      tester,
      const WeTaskMark(state: WeTaskState.done, semanticLabel: ''),
    );
    expect(find.bySemanticsLabel('Done'), findsNothing);
  });

  testWidgets('A style moves the way back in from the edges', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      tester,
      SizedBox(
        height: 300,
        child: WeFollowEnd(
          controller: scroll,
          alignment: AlignmentDirectional.bottomEnd,
          style: const WeStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.only(end: 40, bottom: 20),
            ),
          ),
          child: ListView(
            controller: scroll,
            children: [for (var i = 0; i < 40; i++) Text('Row $i')],
          ),
        ),
      ),
      width: 360,
    );
    await tester.drag(find.byType(ListView), const Offset(0, 160));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(WeFollowEnd));
    final button = tester.getRect(
      find.ancestor(of: find.byType(WeIcon), matching: find.byType(WeSurface)),
    );
    expect(list.right - button.right, 40);
    expect(list.bottom - button.bottom, 20);
    // With a mouse: a finger gets more room round the button.
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('A long line of code fades where it goes on', (tester) async {
    Iterable<ShaderMaskLayer> fades() =>
        tester.layers.whereType<ShaderMaskLayer>();
    await show(tester, WeCodeBlock('flutter pub get'));
    expect(fades(), isEmpty);
    for (final direction in TextDirection.values) {
      await show(
        tester,
        WeCodeBlock(
          'flutter pub add we_design_ui && flutter run --release -d all',
        ),
        width: 280,
        direction: direction,
      );
      expect(fades(), hasLength(1));
    }
    await show(
      tester,
      WeCodeBlock(
        'flutter pub add we_design_ui && flutter run --release -d all',
        wrap: true,
      ),
      width: 280,
    );
    expect(fades(), isEmpty);
  });

  testWidgets('Code is copied without the lines taken away', (tester) async {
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
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    var told = 0;
    await show(
      tester,
      WeCodeBlock.lines(
        _change,
        label: 'hours.dart',
        lineNumbers: true,
        onCopy: () => told++,
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Added')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Removed')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(copied, 'final hours = entries\n    .fold(0.0, (a, b) => a + b);');
    expect(told, 1);
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    testWidgets('Sound is moved through, $direction', (tester) async {
      final ltr = direction == TextDirection.ltr;
      final key = GlobalKey<_TurnsState<Duration>>();
      await show(
        tester,
        direction: direction,
        _Turns<Duration>(
          key: key,
          first: Duration.zero,
          builder: (context, at) => WeSoundBars(
            levels: _levels,
            position: at,
            duration: _length,
            onSeek: (to) => key.currentState!.turn(to),
          ),
        ),
      );
      final box = tester.getRect(find.byType(WeSoundBars));
      await tester.tapAt(
        Offset(box.left + box.width * (ltr ? 0.75 : 0.25), box.center.dy),
      );
      await tester.pumpAndSettle();
      expect(key.currentState!.value.inSeconds, closeTo(15, 1));
      final before = key.currentState!.value;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(
        ltr ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
      );
      await tester.pumpAndSettle();
      expect(key.currentState!.value, before - const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('What has been heard is green', (tester) async {
    final key = GlobalKey<_TurnsState<int>>();
    await show(
      tester,
      _Turns<int>(
        key: key,
        first: 0,
        builder: (context, ms) => WeSoundBars(
          levels: _levels,
          position: Duration(milliseconds: ms),
          duration: _length,
        ),
      ),
    );
    expect((await colour(tester)).most, lessThan(8));
    key.currentState!.turn(_length.inMilliseconds ~/ 2);
    await tester.pumpAndSettle();
    final heard = await colour(tester);
    expect(heard.most, greaterThan(60));
    expect(heard.at, closeTo(0.25, 0.08));
  });
}
