import 'dart:async';
import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/styled.dart'
    show NeumorphicStatesScope;

import 'palettes.dart';
import 'support.dart';

Widget _app(
  Widget child, {
  bool reduce = false,
  double scale = 1,
  String preset = 'porcelain',
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  bool accessible = false,
}) => WidgetsApp(
  color: const Color(0xffeeeeee),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => NeumorphicTheme(
    data: neumorphicPaletteTheme(preset, brightness),
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduce,
        accessibleNavigation: accessible,
        textScaler: TextScaler.linear(scale),
      ),
      child: Directionality(textDirection: direction, child: child!),
    ),
  ),
  home: child,
);

Future<BuildContext> _mount(
  WidgetTester tester, {
  Widget? child,
  bool reduce = false,
  double scale = 1,
  String preset = 'porcelain',
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  bool accessible = false,
}) async {
  late BuildContext host;
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) {
          host = context;
          return Center(child: child ?? const Text('Page beneath'));
        },
      ),
      reduce: reduce,
      scale: scale,
      preset: preset,
      brightness: brightness,
      direction: direction,
      accessible: accessible,
    ),
  );
  return host;
}

const _items = <NeumorphicMenuItem<String>>[
  NeumorphicMenuItem('apple', label: Text('Apple')),
  NeumorphicMenuItem('banana', label: Text('Banana'), enabled: false),
  NeumorphicMenuItem.divider(),
  NeumorphicMenuItem('cherry', label: Text('Cherry'), selected: true),
  NeumorphicMenuItem('date', label: Text('Date')),
];

class _Words extends NeumorphicLocalizationsEn {
  const _Words();
  @override
  String get close => 'Close from nested words';
}

class _WordsDelegate extends LocalizationsDelegate<NeumorphicLocalizations> {
  const _WordsDelegate();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<NeumorphicLocalizations> load(Locale locale) =>
      SynchronousFuture(const _Words());
  @override
  bool shouldReload(_WordsDelegate old) => false;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  testWidgets('dialog returns a value, traps Tab, and restores opener focus', (
    tester,
  ) async {
    final opener = FocusNode();
    addTearDown(opener.dispose);
    late BuildContext host;
    String? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            host = context;
            return Center(
              child: NeumorphicTap(
                focusNode: opener,
                onPressed: () {
                  showNeumorphicDialog<String>(
                    host,
                    builder: (context) => NeumorphicDialog(
                      title: const Text('Keep changes?'),
                      actions: [
                        NeumorphicButton(
                          onPressed: () => Navigator.of(context).pop('kept'),
                          child: const Text('Keep'),
                        ),
                        NeumorphicButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ).then((value) => result = value);
                },
                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );
    opener.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(opener.hasFocus, isFalse);
      final owner = FocusManager.instance.primaryFocus?.context;
      expect(
        owner?.findAncestorWidgetOfExactType<NeumorphicDialog>(),
        isNotNull,
      );
    }
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(result, 'kept');
    expect(opener.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final keys in [true, false]) {
    testWidgets(
      'a dialog opened ${keys ? 'from the keys' : 'by a press'} takes the focus on its first action, '
      '${keys ? 'shown' : 'not shown'}, and Enter works at once',
      (tester) async {
        final opener = FocusNode();
        addTearDown(opener.dispose);
        late BuildContext host;
        String? result;
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (context) {
                host = context;
                return Center(
                  child: NeumorphicTap(
                    focusNode: opener,
                    onPressed: () {
                      showNeumorphicDialog<String>(
                        host,
                        builder: (context) => NeumorphicDialog(
                          title: const Text('Keep this time?'),
                          actions: [
                            NeumorphicButton(
                              onPressed: () =>
                                  Navigator.of(context).pop('not now'),
                              child: const Text('Not now'),
                            ),
                            NeumorphicButton.filled(
                              onPressed: () =>
                                  Navigator.of(context).pop('kept'),
                              child: const Text('Keep it'),
                            ),
                          ],
                        ),
                      ).then((value) => result = value);
                    },
                    child: const Text('Open'),
                  ),
                );
              },
            ),
          ),
        );
        if (keys) {
          opener.requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          await tester.tap(find.text('Open'));
        }
        await tester.pumpAndSettle();
        final owner = FocusManager.instance.primaryFocus?.context;
        expect(
          owner?.findAncestorWidgetOfExactType<NeumorphicDialog>(),
          isNotNull,
          reason: 'the focus is inside the dialog',
        );
        // The safe action, the first, has it: it paints its focus after the keys, not after a press.
        expect(
          NeumorphicStatesScope.of(tester.element(find.text('Not now')))
              .contains(WidgetState.focused),
          keys,
        );
        expect(
          NeumorphicStatesScope.of(tester.element(find.text('Keep it')))
              .contains(WidgetState.focused),
          isFalse,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(result, 'not now');
        expect(find.byType(NeumorphicDialog), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'a root route carries nested theme, direction, words and text scale',
    (tester) async {
      final nested = neumorphicPaletteTheme('tyrian', Brightness.dark);
      late BuildContext host;
      await tester.pumpWidget(
        _app(
          NeumorphicTheme(
            data: nested,
            child: Builder(
              builder: (context) => Localizations.override(
                context: context,
                delegates: const [_WordsDelegate()],
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Builder(
                      builder: (context) {
                        host = context;
                        return const Text('Nested page');
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      late BuildContext raised;
      unawaited(
        showNeumorphicBottomSheet<void>(
          host,
          builder: (context) {
            raised = context;
            return const NeumorphicBottomSheet(
              title: Text('Nested sheet'),
              child: Text('Contents'),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      // The nested theme as the page reads it: right to left, its light at the top right.
      expect(
        NeumorphicTheme.of(raised).colors,
        NeumorphicTheme.of(host).colors,
      );
      expect(
        NeumorphicTheme.of(raised).colors.background,
        nested.colors.background,
      );
      expect(Directionality.of(raised), TextDirection.rtl);
      expect(MediaQuery.textScalerOf(raised).scale(10), 20);
      expect(
        NeumorphicLocalizations.of(raised).close,
        'Close from nested words',
      );
      final close = tester.widget<NeumorphicRoundButton>(
        find.byType(NeumorphicRoundButton),
      );
      expect(close.semanticLabel, 'Close from nested words');
      await tester.tap(find.byType(NeumorphicRoundButton));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'menu exposes disabled and selected states, notice is a live region',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        final host = await _mount(tester);
        unawaited(
          showNeumorphicMenu<String>(
            host,
            anchor: const Rect.fromLTWH(20, 50, 120, 48),
            items: _items,
          ),
        );
        await tester.pumpAndSettle();
        final disabled = tester
            .getSemantics(
              find.byWidgetPredicate(
                (w) => w is NeumorphicTap && w.semanticLabel == 'Banana',
              ),
            )
            .getSemanticsData();
        expect(disabled.hasAction(SemanticsAction.tap), isFalse);
        final selected = tester
            .getSemantics(
              find.byWidgetPredicate(
                (w) => w is NeumorphicTap && w.semanticLabel == 'Cherry',
              ),
            )
            .getSemanticsData();
        expect(selected.flagsCollection.isSelected, Tristate.isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        final notice = showNeumorphicSnackBar(host, message: 'Saved');
        await tester.pumpAndSettle();
        final data = tester
            .getSemantics(find.byType(NeumorphicSnackBar))
            .getSemanticsData();
        expect(data.flagsCollection.isLiveRegion, isTrue);
        notice.dismiss();
        await tester.pumpAndSettle();
      } finally {
        semantics.dispose();
      }
    },
  );

  // RawTooltip's Semantics(tooltip:) does not merge: without the tooltip's own MergeSemantics the words left the key's
  // node for an ancestor, and a screen reader heard 'Save' where it had heard 'Save to your recipes, Save'.
  testWidgets('a tipped key reads its tip in its own node', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _mount(
        tester,
        child: NeumorphicTooltip(
          message: 'Save to your recipes',
          child: NeumorphicButton(onPressed: () {}, child: const Text('Save')),
        ),
      );
      final data = tester.getSemantics(find.text('Save')).getSemanticsData();
      expect(data.label, 'Save');
      expect(data.tooltip, 'Save to your recipes');
      expect(data.flagsCollection.isButton, isTrue);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Escape closes one layer, then the dialog, then nothing', (
    tester,
  ) async {
    final host = await _mount(tester);
    late BuildContext dialog;
    unawaited(
      showNeumorphicDialog<void>(
        host,
        builder: (context) {
          dialog = context;
          return const NeumorphicDialog(title: Text('Question'));
        },
      ),
    );
    await tester.pumpAndSettle();
    final tip = showNeumorphicTooltip(
      dialog,
      message: 'Help',
      anchor: const Rect.fromLTWH(50, 100, 48, 48),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tip.closed;
    expect(find.text('Help'), findsNothing);
    expect(find.text('Question'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(tester.takeException(), isNull);
  });

  testWidgets('new route takes Escape ahead of an older notice', (
    tester,
  ) async {
    final host = await _mount(tester);
    final notice = showNeumorphicSnackBar(
      host,
      message: 'Saved',
      duration: const Duration(minutes: 1),
    );
    await tester.pumpAndSettle();
    unawaited(
      showNeumorphicDialog<void>(
        host,
        builder: (_) => const NeumorphicDialog(title: Text('Question')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsNothing);
    expect(find.text('Saved'), findsOneWidget);
    notice.dismiss();
    await tester.pumpAndSettle();
  });

  testWidgets('barrier opt-out blocks the scrim but system back still closes', (
    tester,
  ) async {
    final host = await _mount(tester);
    unawaited(
      showNeumorphicDialog<void>(
        host,
        barrierDismissible: false,
        builder: (_) => const NeumorphicDialog(title: Text('Question')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Question'), findsNothing);
  });

  testWidgets('sheet closes by its button and by dragging the grip', (
    tester,
  ) async {
    final host = await _mount(tester);
    void open() => showNeumorphicBottomSheet<void>(
      host,
      builder: (_) => const NeumorphicBottomSheet(
        title: Text('Filters'),
        child: SizedBox(height: 250, child: Text('Contents')),
      ),
    );
    open();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeumorphicRoundButton));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsNothing);
    open();
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.byType(NeumorphicBottomSheet));
    await tester.dragFrom(
      Offset(rect.center.dx, rect.top + 20),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsNothing);
  });

  testWidgets(
    'menu skips disabled items and dividers, wraps, and returns a choice',
    (tester) async {
      final host = await _mount(tester);
      final selected = showNeumorphicMenu<String>(
        host,
        anchor: const Rect.fromLTWH(20, 50, 120, 48),
        items: _items,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await selected, 'cherry');
      expect(tester.takeException(), isNull);
    },
  );

  for (final (key, result) in [
    (LogicalKeyboardKey.home, 'apple'),
    (LogicalKeyboardKey.end, 'date'),
    (LogicalKeyboardKey.keyD, 'date'),
  ]) {
    testWidgets('menu ${key.keyLabel} selects $result', (tester) async {
      final host = await _mount(tester);
      final selected = showNeumorphicMenu<String>(
        host,
        anchor: const Rect.fromLTWH(20, 50, 120, 48),
        items: _items,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(
        key,
        character: key == LogicalKeyboardKey.keyD ? 'd' : null,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await selected, result);
    });
  }

  testWidgets('tooltip hover, focus, hold and owner disposal clean up', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _mount(
      tester,
      child: NeumorphicTooltip(
        message: 'Helpful words',
        child: NeumorphicTap(
          focusNode: focus,
          onPressed: () {},
          child: const Text('Control'),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Control')));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicTooltipSurface), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicTooltipSurface), findsNothing);
    await mouse.removePointer();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicTooltipSurface), findsOneWidget);
    focus.unfocus();
    await tester.pumpAndSettle();
    final hold = await tester.startGesture(
      tester.getCenter(find.text('Control')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicTooltipSurface), findsOneWidget);
    await hold.up();
    await tester.pump();
    // It stays a moment after the finger lifts (ui_core's touch delay), time to read it, then goes.
    expect(find.byType(NeumorphicTooltipSurface), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicTooltipSurface), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'timeout leaves page focus alone; focused action restores its opener',
    (tester) async {
      final first = FocusNode(), second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final host = await _mount(
        tester,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeumorphicTap(
              focusNode: first,
              onPressed: () {},
              child: const Text('First'),
            ),
            NeumorphicTap(
              focusNode: second,
              onPressed: () {},
              child: const Text('Second'),
            ),
          ],
        ),
      );
      first.requestFocus();
      await tester.pump();
      showNeumorphicSnackBar(
        host,
        message: 'Saved',
        duration: const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      second.requestFocus();
      await tester.pump();
      // A plain snack bar stays 4 s at least, whatever shorter duration it is given.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(second.hasFocus, isTrue);
      expect(find.text('Saved'), findsNothing);
      var undone = 0;
      final notice = showNeumorphicSnackBar(
        host,
        message: 'Saved again',
        actionLabel: 'Undo',
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      Focus.of(tester.element(find.text('Undo'))).requestFocus();
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      expect(
        find.text('Saved again'),
        findsOneWidget,
        reason: 'focus pauses timeout',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await notice.closed;
      expect(undone, 1);
      expect(second.hasFocus, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'action notice persists for accessible navigation and replacements close old handles',
    (tester) async {
      final host = await _mount(tester, accessible: true);
      final first = showNeumorphicSnackBar(
        host,
        message: 'Saved',
        actionLabel: 'Undo',
        onAction: () {},
        duration: const Duration(milliseconds: 10),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('Saved'), findsOneWidget);
      final second = showNeumorphicSnackBar(
        host,
        message: 'Replaced',
        duration: const Duration(minutes: 1),
      );
      await tester.pumpAndSettle();
      await first.closed;
      expect(find.text('Saved'), findsNothing);
      expect(find.text('Replaced'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await second.closed;
      second.dismiss();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reduce motion: a dialog dissolves in place, never rising', (
    tester,
  ) async {
    final host = await _mount(tester, reduce: true);
    unawaited(
      showNeumorphicDialog<void>(
        host,
        builder: (_) => const NeumorphicDialog(title: Text('Dialog')),
      ),
    );
    await tester.pump();
    final at = tester.getTopLeft(find.text('Dialog'));
    // ui_core's route: under Reduce Motion a short fade where it stands, no spring and no rise.
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getTopLeft(find.text('Dialog')), at);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Dialog')), at);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsNothing);
  });

  testWidgets(
    'reduce motion cuts opening and closing the other four surfaces',
    (tester) async {
      final host = await _mount(tester, reduce: true);
      for (final open in <VoidCallback>[
        () {
          showNeumorphicBottomSheet<void>(
            host,
            builder: (_) => const NeumorphicBottomSheet(
              title: Text('Sheet'),
              child: Text('Body'),
            ),
          );
        },
        () {
          showNeumorphicMenu<String>(
            host,
            anchor: const Rect.fromLTWH(20, 50, 120, 48),
            items: _items,
          );
        },
        () {
          showNeumorphicTooltip(
            host,
            message: 'Help',
            anchor: const Rect.fromLTWH(20, 50, 120, 48),
          );
        },
        () {
          showNeumorphicSnackBar(host, message: 'Saved');
        },
      ]) {
        open();
        await tester.pump();
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
      }
      expect(tester.takeException(), isNull);
    },
  );

  for (final preset in neumorphicPalettes.map((p) => p.id)) {
    for (final brightness in Brightness.values) {
      for (final width in [390.0, 768.0, 1024.0, 1440.0]) {
        testWidgets(
          'raised surfaces $preset ${brightness.name} @$width RTL 2x',
          (tester) async {
            tester.view.physicalSize = Size(width, 540);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final host = await _mount(
              tester,
              preset: preset,
              brightness: brightness,
              direction: TextDirection.rtl,
              scale: 2,
              reduce: true,
            );
            unawaited(
              showNeumorphicDialog<void>(
                host,
                builder: (context) => NeumorphicDialog(
                  title: const Text(longLine),
                  message: const Text(longLine),
                  actions: [
                    NeumorphicButton.filled(
                      onPressed: () {},
                      child: const Text('Confirm'),
                    ),
                  ],
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
            unawaited(
              showNeumorphicBottomSheet<void>(
                host,
                builder: (_) => NeumorphicBottomSheet(
                  title: const Text(longLine),
                  actions: [
                    NeumorphicButton.filled(
                      onPressed: () {},
                      child: const Text('Confirm'),
                    ),
                  ],
                  child: const Text(longLine),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
            unawaited(
              showNeumorphicMenu<String>(
                host,
                anchor: Rect.fromLTWH(width - 70, 480, 50, 40),
                items: [
                  const NeumorphicMenuItem('long', label: Text(longLine)),
                  ..._items,
                ],
              ),
            );
            await tester.pumpAndSettle();
            final menu = tester.getRect(find.byType(NeumorphicMenu<String>));
            expect(menu.left, greaterThanOrEqualTo(0));
            expect(menu.right, lessThanOrEqualTo(width));
            expect(menu.top, greaterThanOrEqualTo(0));
            expect(menu.bottom, lessThanOrEqualTo(540));
            expect(tester.takeException(), isNull);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
            final tip = showNeumorphicTooltip(
              host,
              message: longLine,
              anchor: const Rect.fromLTWH(4, 4, 48, 48),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            tip.dismiss();
            await tester.pumpAndSettle();
            final notice = showNeumorphicSnackBar(
              host,
              message: longLine,
              title: longLine,
              actionLabel: 'Undo',
              onAction: () {},
              duration: const Duration(minutes: 1),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            notice.dismiss();
            await tester.pumpAndSettle();
          },
        );
      }
    }
  }
}
