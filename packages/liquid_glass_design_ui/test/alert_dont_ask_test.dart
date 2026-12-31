import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'scene.dart';

// An alert's "Don't ask again" and its help button, placed as AppKit places its own (NSAlert's suppressionButton and showsHelp, macOS 27.3): the
// checkbox 22 from the side, 16 under the words and 16 above the answers, the round button 28 wide, 12 from the top and the side.
void main() {
  Widget app(
    Widget Function(BuildContext) child, {
    bool desk = true,
    TextDirection way = TextDirection.ltr,
    Locale locale = const Locale('en'),
  }) => WidgetsApp(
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
    builder: (context, page) => Directionality(
      textDirection: way,
      child: GlassScope(child: desk ? GlassSizes.desktop(child: page!) : page!),
    ),
    home: Builder(builder: child),
  );

  final box = find.byType(GlassCheckbox),
      glass = find.descendant(
        of: find.byType(GlassAlert),
        matching: find.byType(Glass),
      );
  Finder button(String label) =>
      find.byWidgetPredicate((w) => w is RawButton && w.semanticLabel == label);

  GlassAlert alert({
    String? message = 'Its tasks go with it.',
    Widget? content,
    VoidCallback? onHelp,
    ValueChanged<bool>? onTicked,
    String? label,
  }) => GlassAlert(
    title: 'Delete this list?',
    message: message,
    content: content,
    onHelp: onHelp,
    onDontAskAgainChanged: onTicked,
    dontAskAgainLabel: label,
    actions: [
      GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
      GlassAlertAction(label: 'Delete', onPressed: () {}),
    ],
  );

  for (final way in TextDirection.values) {
    testWidgets(
      "with a Mac's sizes both stand where AppKit has them, ${way.name}",
      (t) async {
        await ready(t, size: const Size(800, 600));
        await t.pumpWidget(
          app(
            (_) => alert(onHelp: () {}, onTicked: (_) {}, label: 'Never'),
            way: way,
          ),
        );
        await t.pumpAndSettle();
        final all = t.getRect(glass.first),
            tick = t.getRect(find.text('Never')),
            mark = t.getRect(box),
            disc = t.getRect(button('Help')),
            words = t.getRect(find.text('Its tasks go with it.')),
            answers = t.getRect(find.text('Cancel')).center.dy - 14;
        final ltr = way == TextDirection.ltr;
        expect(all.width, 260);
        expect(
          ltr ? mark.left - all.left : all.right - mark.right,
          closeTo(22, .5),
        );
        expect(tick.top - words.bottom, closeTo(16, 1));
        expect(tick.height, closeTo(16, .5));
        expect(answers - tick.bottom, closeTo(16, 1));
        expect(disc.size, const Size(28, 28));
        expect(disc.top - all.top, 12);
        expect(ltr ? all.right - disc.right : disc.left - all.left, 12);
        final title = t.getRect(find.text('Delete this list?'));
        expect(title.overlaps(disc), isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets(
    'the alert keeps the tick and tells the app each time, by the mouse, by a key and by a screen reader',
    (t) async {
      final heard = t.ensureSemantics();
      await ready(t, size: const Size(800, 600));
      final told = <bool>[];
      late BuildContext at;
      await t.pumpWidget(
        app((context) {
          at = context;
          return const SizedBox.expand();
        }),
      );
      var deleted = false;
      final answer = showGlassAlert(
        at,
        title: 'Delete this list?',
        onDontAskAgainChanged: told.add,
        actions: [
          GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
          GlassAlertAction(
            label: 'Delete',
            value: true,
            onPressed: () => deleted = true,
          ),
        ],
      );
      await t.pumpAndSettle();
      expect(told, isEmpty, reason: 'clear as it opens');
      await t.tap(find.text('Don’t ask again'));
      await t.pumpAndSettle();
      expect(told, [true]);
      expect(t.widget<GlassCheckbox>(box).value, isTrue);
      expect(
        t.getSemantics(find.bySemanticsLabel('Don’t ask again')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      for (
        var i = 0;
        i < 4 &&
            FocusManager.instance.primaryFocus?.context
                    ?.findAncestorWidgetOfExactType<GlassCheckbox>() ==
                null;
        i++
      ) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
      }
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(told, [true, false]);
      expect(find.byType(GlassAlert), findsOneWidget);
      t
          .renderObject(box)
          .owner!
          .semanticsOwner!
          .performAction(
            t.getSemantics(find.bySemanticsLabel('Don’t ask again')).id,
            SemanticsAction.tap,
          );
      await t.pumpAndSettle();
      expect(told, [true, false, true]);
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(await answer, true);
      expect(deleted, isTrue);
      heard.dispose();
    },
  );

  testWidgets(
    'help opens what the app has and leaves the alert; Tab comes to it last',
    (t) async {
      await ready(t, size: const Size(800, 600));
      late BuildContext at;
      await t.pumpWidget(
        app((context) {
          at = context;
          return const SizedBox.expand();
        }),
      );
      var helped = 0;
      final gone = showGlassAlert(
        at,
        title: 'Delete this list?',
        message: 'Its tasks go with it.',
        onHelp: () => helped++,
        onDontAskAgainChanged: (_) {},
        actions: [
          GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
          GlassAlertAction(label: 'Delete', onPressed: () {}),
        ],
      );
      await t.pumpAndSettle();
      await t.tap(button('Help'));
      await t.pumpAndSettle();
      expect(helped, 1);
      expect(find.byType(GlassAlert), findsOneWidget);
      final stops = <String>[];
      for (var i = 0; i < 4; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final on = FocusManager.instance.primaryFocus!.context!;
        stops.add(
          on.findAncestorWidgetOfExactType<GlassCheckbox>() != null
              ? 'box'
              : on.findAncestorWidgetOfExactType<RawButton>()?.semanticLabel ??
                    '?',
        );
      }
      expect(stops, ['box', 'Cancel', 'Delete', 'Help']);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(await gone, isNull);
    },
  );

  testWidgets(
    'without a message the title starts the line, and under a field the checkbox comes after it',
    (t) async {
      await ready(t, size: const Size(800, 600));
      await t.pumpWidget(app((_) => alert(message: null, onTicked: (_) {})));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.text('Delete this list?')).left -
            t.getRect(glass.first).left,
        22,
      );
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        app(
          (_) => alert(
            onTicked: (_) {},
            content: const SizedBox(key: Key('field'), height: 22),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.getRect(box).top,
        greaterThan(t.getRect(find.byKey(const Key('field'))).bottom),
      );
    },
  );

  testWidgets(
    "other words for it go on to a second line; a phone's alert has the checkbox and no help",
    (t) async {
      await ready(t, size: const Size(800, 600));
      const words = 'Don’t ask again before I delete a list of my own';
      await t.pumpWidget(app((_) => alert(onTicked: (_) {}, label: words)));
      await t.pumpAndSettle();
      final all = t.getRect(glass.first), at = t.getRect(find.text(words));
      expect(at.right, lessThanOrEqualTo(all.right - 21));
      expect(at.height, greaterThan(30));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        app((_) => alert(onHelp: () {}, onTicked: (_) {}), desk: false),
      );
      await t.pumpAndSettle();
      expect(box, findsOneWidget);
      expect(button('Help'), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        app(
          (_) => alert(onHelp: () {}, onTicked: (_) {}),
          locale: const Locale('de'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Nicht mehr fragen'), findsOneWidget);
      expect(button('Hilfe'), findsOneWidget);
    },
  );
}
