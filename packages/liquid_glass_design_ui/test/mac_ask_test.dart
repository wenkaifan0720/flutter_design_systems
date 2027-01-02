import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A choice of actions with a Mac's sizes is an alert in the middle of the window, as SwiftUI's confirmationDialog is on macOS 27.3: a single action
// beside Cancel, more of them one under another with Cancel last.
void main() {
  late bool open;
  late List<String> log;
  late StateSetter change;
  late List<GlassAlertAction> actions;
  String? title, message;

  GlassAlertAction act(
    String label, {
    bool cancel = false,
    bool destroys = false,
  }) => GlassAlertAction(
    label: label,
    cancel: cancel,
    isDestructiveAction: destroys,
    onPressed: () => log.add(label),
  );

  setUp(() {
    open = false;
    log = [];
    title = 'Delete this list?';
    message = 'Its tasks go with it.';
    actions = [act('Delete', destroys: true), act('Archive')];
  });

  Future<void> show(
    WidgetTester t, {
    bool desk = true,
    Locale locale = const Locale('en'),
  }) async {
    await ready(t, size: const Size(800, 600));
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, page) =>
            GlassScope(child: desk ? GlassSizes.desktop(child: page!) : page!),
        home: Align(
          alignment: Alignment.topLeft,
          child: StatefulBuilder(
            builder: (context, set) {
              change = set;
              return GlassConfirmationDialog(
                open: open,
                onOpenChanged: (on) {
                  log.add('open $on');
                  set(() => open = on);
                },
                title: title,
                message: message,
                actions: actions,
                child: const SizedBox.square(key: Key('asks'), dimension: 44),
              );
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> ask(WidgetTester t) async {
    change(() => open = true);
    await t.pumpAndSettle();
  }

  final alert = find.byType(GlassAlert);
  Rect glass(WidgetTester t) =>
      t.getRect(find.descendant(of: alert, matching: find.byType(Glass)).first);
  double y(WidgetTester t, String label) => t.getCenter(find.text(label)).dy;

  testWidgets(
    'it stands in the middle of the window, its actions one under another and Cancel last',
    (t) async {
      await show(t);
      expect(alert, findsNothing);
      await ask(t);
      expect(glass(t).center, const Offset(400, 300));
      expect(glass(t).width, 260);
      expect(y(t, 'Archive') - y(t, 'Delete'), 34);
      expect(y(t, 'Cancel') - y(t, 'Archive'), 34);
      await t.tap(find.text('Archive'));
      await t.pumpAndSettle();
      expect(log, ['open false', 'Archive']);
      expect(alert, findsNothing);
      await ask(t);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(log.skip(2), ['open false']);
      expect(alert, findsNothing);
    },
  );

  testWidgets(
    "a single action has Cancel before it, in the app's language or the app's own word, and Escape chooses that",
    (t) async {
      actions = [act('Delete', destroys: true)];
      await show(t, locale: const Locale('sv'));
      await ask(t);
      expect(y(t, 'Avbryt'), y(t, 'Delete'));
      expect(
        t.getCenter(find.text('Avbryt')).dx,
        lessThan(t.getCenter(find.text('Delete')).dx),
      );
      change(() => actions = [act('Delete'), act('Keep It', cancel: true)]);
      await t.pumpAndSettle();
      expect(find.text('Avbryt'), findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(log, ['open false', 'Keep It']);
      expect(alert, findsNothing);
    },
  );

  testWidgets(
    'an alert is as large as the page that asks, whose sizes are its own',
    (t) async {
      await ready(t, size: const Size(800, 600));
      late BuildContext at;
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, page) => GlassScope(child: page!),
          home: GlassSizes.desktop(
            child: Builder(
              builder: (context) {
                at = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      final gone = showGlassAlert(at, title: 'Done', actions: [act('OK')]);
      await t.pumpAndSettle();
      expect(glass(t).width, 260);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      await gone;
      expect(log, ['OK']);
    },
  );

  testWidgets('all of many actions are there, and Cancel under them', (
    t,
  ) async {
    actions = [for (var i = 1; i < 8; i++) act('No. $i')];
    await show(t);
    await ask(t);
    for (var i = 1; i < 8; i++) {
      expect(find.text('No. $i'), findsOneWidget);
    }
    expect(y(t, 'Cancel'), greaterThan(y(t, 'No. 7')));
    expect(glass(t).height, lessThan(600));
  });

  testWidgets('with no title and no message the actions stand alone', (
    t,
  ) async {
    title = message = null;
    await show(t);
    await ask(t);
    expect(t.takeException(), isNull);
    expect(glass(t).height, 16 + 3 * 28 + 2 * 6 + 16);
    change(() => message = 'Its tasks go with it.');
    await t.pumpAndSettle();
    expect(
      t.getRect(find.text('Its tasks go with it.')).top - glass(t).top,
      closeTo(20, 1),
    );
  });

  testWidgets('the app puts it away by itself and nothing is chosen', (
    t,
  ) async {
    await show(t);
    await ask(t);
    change(() => open = false);
    await t.pumpAndSettle();
    expect(alert, findsNothing);
    expect(log, isEmpty);
    await ask(t);
    expect(alert, findsOneWidget);
    // What asked is gone.
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'what asked goes from the page while the alert is there, and takes it along',
    (t) async {
      await ready(t, size: const Size(800, 600));
      late StateSetter set;
      var there = true;
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, page) =>
              GlassScope(child: GlassSizes.desktop(child: page!)),
          home: StatefulBuilder(
            builder: (context, change) {
              set = change;
              return there
                  ? GlassConfirmationDialog(
                      open: true,
                      title: title,
                      actions: actions,
                      child: const SizedBox(),
                    )
                  : const SizedBox();
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(alert, findsOneWidget, reason: 'open from its first frame');
      set(() => there = false);
      await t.pumpAndSettle();
      expect(alert, findsNothing);
      expect(log, isEmpty);
    },
  );

  testWidgets(
    "with a phone's sizes it comes out of what asked, without Cancel",
    (t) async {
      await show(t, desk: false);
      await ask(t);
      expect(alert, findsNothing);
      expect(find.text('Archive'), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);
    },
  );

  // SwiftUI's on a Mac: two arrows and Return did the first action, drawn in the accent.
  testWidgets(
    'Return does the first that is neither red nor Cancel, wherever the arrows and Tab have been',
    (t) async {
      actions = [act('Delete', destroys: true), act('Archive'), act('Copy')];
      await show(t);
      Future<void> press(LogicalKeyboardKey key, [int times = 1]) async {
        for (var i = 0; i < times; i++) {
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
        }
      }

      const white = Color(0xFFFFFFFF);
      Color? words(String label) =>
          t.widget<Text>(find.text(label)).style?.color;
      await ask(t);
      expect(words('Archive'), white);
      expect(words('Copy'), isNot(white));
      await press(LogicalKeyboardKey.arrowDown, 3);
      await press(LogicalKeyboardKey.enter);
      expect(log, ['open false', 'Archive']);
      for (final (tabs, answer) in [(1, 'Delete'), (3, 'Copy')]) {
        log.clear();
        await ask(t);
        await press(LogicalKeyboardKey.tab, tabs);
        await press(LogicalKeyboardKey.arrowUp);
        await press(LogicalKeyboardKey.space);
        expect(log, ['open false', answer], reason: 'Space after $tabs');
        log.clear();
        await ask(t);
        await press(LogicalKeyboardKey.tab, tabs);
        await press(LogicalKeyboardKey.enter);
        expect(log, ['open false', 'Archive'], reason: 'Return after $tabs');
      }
    },
  );

  testWidgets('Return does nothing where all but Cancel is red', (t) async {
    actions = [act('Delete', destroys: true)];
    await show(t);
    await ask(t);
    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.enter,
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }
    expect(log, isEmpty);
    expect(alert, findsOneWidget);
  });
}
