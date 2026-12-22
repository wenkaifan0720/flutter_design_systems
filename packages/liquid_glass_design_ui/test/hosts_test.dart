import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

// The parts as an app built on MaterialApp, CupertinoApp or a bare WidgetsApp has them, with a GlassHost in its builder.
void main() {
  final hosts = <String, Widget Function(Widget home)>{
    'MaterialApp': (home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => GlassHost(child: child!),
      home: home,
    ),
    'CupertinoApp': (home) => CupertinoApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => GlassHost(child: child!),
      home: home,
    ),
    'WidgetsApp': (home) => WidgetsApp(
      color: const Color(0xFF0088FF),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => GlassHost(child: child!),
      home: home,
    ),
  };

  for (final MapEntry(key: name, value: host) in hosts.entries) {
    group(name, () {
      late List<String> ran;
      final typed = TextEditingController();
      setUp(() => ran = []);
      tearDown(typed.clear);

      Widget home() => _Page(ran: ran, typed: typed);

      Future<void> start(WidgetTester t) async {
        t.view
          ..physicalSize = const Size(440, 956)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(host(home()));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      testWidgets(
        'words are in the glass ink, not the debug style of a page without its own',
        (t) async {
          await start(t);
          for (final words in ['Send', 'Warm light']) {
            final style = t
                .renderObject<RenderParagraph>(find.text(words))
                .text
                .style!;
            expect(
              style.decoration,
              anyOf(isNull, TextDecoration.none),
              reason: words,
            );
            expect(style.color, const Color(0xFF000000), reason: words);
          }
        },
      );

      testWidgets('a button, a switch and a field answer', (t) async {
        await start(t);
        await t.tap(find.text('Send'));
        await t.pumpAndSettle();
        await t.tap(find.byType(GlassSwitch));
        await t.pumpAndSettle();
        await t.enterText(find.byType(EditableText), 'hello');
        await t.pumpAndSettle();
        expect(ran, ['Send', 'warm on']);
        expect(typed.text, 'hello');
      });

      testWidgets(
        'a menu opens over the page, takes a row and closes with Escape',
        (t) async {
          await start(t);
          await t.tap(find.text('More'));
          await t.pumpAndSettle();
          expect(find.text('Duplicate'), findsOneWidget);
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
          expect(find.text('Duplicate'), findsNothing);
          await t.tap(find.text('More'));
          await t.pumpAndSettle();
          await t.tap(find.text('Duplicate'));
          await t.pumpAndSettle();
          expect(ran, ['Duplicate']);
          expect(find.text('Duplicate'), findsNothing);
        },
      );

      testWidgets(
        "an alert comes over the host's navigator and takes its answer",
        (t) async {
          await start(t);
          await t.tap(find.text('Ask'));
          await t.pumpAndSettle();
          expect(find.text('Delete the note?'), findsOneWidget);
          await t.tap(find.text('Cancel'));
          await t.pumpAndSettle();
          expect(find.text('Delete the note?'), findsNothing);
          expect(ran, ['Cancel']);
        },
      );

      testWidgets('a sheet comes up and goes', (t) async {
        await start(t);
        await t.tap(find.text('Details'));
        await t.pumpAndSettle();
        expect(find.text('On the sheet'), findsOneWidget);
        await t.tap(find.text('Done'));
        await t.pumpAndSettle();
        expect(find.text('On the sheet'), findsNothing);
      });

      testWidgets('Tab goes from part to part', (t) async {
        await start(t);
        final seen = <FocusNode>{};
        for (var i = 0; i < 6; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
          seen.add(FocusManager.instance.primaryFocus!);
        }
        // Send, the switch, the field, More, Ask and Details.
        expect(seen, hasLength(6));
      });

      testWidgets("a list on the page scrolls as glass's do", (t) async {
        await start(t);
        final scrollable = t.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(
          ScrollConfiguration.of(scrollable.context),
          isA<GlassScrollBehavior>(),
        );
        expect(scrollable.position.physics, isA<GlassBouncingScrollPhysics>());
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

      testWidgets(
        "a long press on a field's words brings the glass edit menu",
        (t) async {
          await start(t);
          await t.enterText(find.byType(EditableText), 'hello world');
          await t.pumpAndSettle();
          await t.longPress(find.byType(EditableText));
          await t.pumpAndSettle();
          expect(find.byType(GlassEditMenu), findsOneWidget);
        },
      );

      testWidgets('a screen reader hears each part', (t) async {
        final reader = t.ensureSemantics();
        await start(t);
        expect(find.bySemanticsLabel('Send'), findsOneWidget);
        expect(
          t.getSemantics(find.byType(GlassSwitch)),
          isSemantics(
            hasToggledState: true,
            isToggled: false,
            isEnabled: true,
            hasEnabledState: true,
          ),
        );
        // Its name alone, not its name and its words.
        expect(find.bySemanticsLabel('More'), findsOneWidget);
        reader.dispose();
      });
    });
  }
}

class _Page extends StatefulWidget {
  const _Page({required this.ran, required this.typed});

  final List<String> ran;
  final TextEditingController typed;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  bool _warm = false, _sheet = false;

  @override
  Widget build(BuildContext context) => GlassSheet(
    open: _sheet,
    onOpenChanged: (open) => setState(() => _sheet = open),
    content: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('On the sheet'),
          GlassButton(
            onPressed: () => setState(() => _sheet = false),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            GlassButton(
              onPressed: () => widget.ran.add('Send'),
              child: const Text('Send'),
            ),
            Row(
              children: [
                const Expanded(child: Text('Warm light')),
                GlassSwitch(
                  value: _warm,
                  semanticLabel: 'Warm light',
                  onChanged: (on) => setState(() {
                    _warm = on;
                    widget.ran.add(on ? 'warm on' : 'warm off');
                  }),
                ),
              ],
            ),
            GlassTextField(controller: widget.typed, hintText: 'A note'),
            GlassMenu(
              semanticLabel: 'More',
              items: [
                GlassMenuItem(
                  label: 'Duplicate',
                  onSelected: () => widget.ran.add('Duplicate'),
                ),
              ],
              child: const Text('More'),
            ),
            GlassButton(
              onPressed: () => showGlassAlert(
                context,
                title: 'Delete the note?',
                actions: [
                  GlassAlertAction(
                    label: 'Cancel',
                    cancel: true,
                    onPressed: () => widget.ran.add('Cancel'),
                  ),
                  GlassAlertAction(
                    label: 'Delete',
                    destructive: true,
                    onPressed: () => widget.ran.add('Delete'),
                  ),
                ],
              ),
              child: const Text('Ask'),
            ),
            GlassButton(
              onPressed: () => setState(() => _sheet = true),
              child: const Text('Details'),
            ),
          ],
        ),
      ),
    ),
  );
}
