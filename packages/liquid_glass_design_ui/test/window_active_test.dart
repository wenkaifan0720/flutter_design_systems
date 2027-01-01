// ignore_for_file: avoid_dynamic_calls
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A Mac's window that isn't in use is calm: its controls lose the accent.
void main() {
  final box = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_BoxPainter',
  );
  const calm = Color(0x24000000);

  Widget app(
    Widget child, {
    bool? active,
    GlassDevice device = GlassDevice.desktop,
  }) => GlassApp(
    windowActive: active,
    device: device,
    brightness: Brightness.light,
    home: Center(child: child),
  );

  final check = GlassCheckbox(
    value: true,
    label: const Text('Remind me'),
    onChanged: (_) {},
  );

  Future<void> leave(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
  }

  testWidgets(
    'on a Mac the app finds out by itself whether its window is in use',
    (t) async {
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check));
      expect(box, isNot(paints..rrect(color: calm)));
      await leave(t);
      expect(box, paints..rrect(color: calm));
      await comeBack(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Windows and Linux keep the colours, whatever they tell of the window',
    (t) async {
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check));
      await leave(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    "an app's own answer comes first, and a phone's design keeps its colours",
    (t) async {
      await t.pumpWidget(app(check, active: false));
      expect(box, paints..rrect(color: calm));
      await t.pumpWidget(app(check, active: false, device: GlassDevice.mobile));
      await t.pumpAndSettle();
      expect(box, isNot(paints..rrect(color: calm)));
      addTearDown(
        () =>
            t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await t.pumpWidget(app(check, active: true));
      await leave(t);
      expect(box, isNot(paints..rrect(color: calm)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  group('behind another window', () {
    // Apple's greys on a window of 255 and of 30, macOS 27.3.
    for (final (name, brightness, ink, grey, words) in [
      ('light', Brightness.light, 0x000000, 0xFFAAAAAA, 0xFFDCDCDC),
      ('dark', Brightness.dark, 0xFFFFFF, 0xFFAAAAAA, 0xFF464646),
    ]) {
      Widget page(Widget child, {bool active = false}) => GlassApp(
        windowActive: active,
        device: GlassDevice.desktop,
        brightness: brightness,
        home: Center(child: SizedBox(width: 300, child: child)),
      );
      Color over(int alpha) => Color(alpha << 24 | ink);

      dynamic painter(WidgetTester t, String name) => t
          .widget<CustomPaint>(
            find.byWidgetPredicate(
              (w) => w is CustomPaint && '${w.painter.runtimeType}' == name,
            ),
          )
          .painter;

      testWidgets('a prominent and a red button are as a plain one, $name', (
        t,
      ) async {
        ({Color face, Color? words}) look() => (
          face: painter(t, '_Face').color as Color,
          words: t
              .widget<RichText>(
                find.descendant(
                  of: find.text('Save'),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color,
        );
        Widget button({Color? tint, Color? color}) => GlassSettings(
          glass: false,
          child: GlassButton(
            tint: tint,
            color: color,
            onPressed: () {},
            child: const Text('Save'),
          ),
        );
        await t.pumpWidget(page(button()));
        await t.pumpAndSettle();
        final plain = look();
        for (final tint in [
          brightness == Brightness.dark
              ? GlassAccent.blue.dark
              : GlassAccent.blue.light,
          const Color(0xFFFF383C),
        ]) {
          await t.pumpWidget(page(button(tint: tint), active: true));
          await t.pumpAndSettle();
          expect(look(), isNot(plain));
          await t.pumpWidget(page(button(tint: tint)));
          await t.pumpAndSettle();
          expect(look(), plain);
          // White words are for the colour that is gone.
          await t.pumpWidget(
            page(button(tint: tint, color: const Color(0xFFFFFFFF))),
          );
          await t.pumpAndSettle();
          expect(look(), plain);
        }
      });

      testWidgets('a switch, a slider and a progress bar are grey, $name', (
        t,
      ) async {
        await t.pumpWidget(
          page(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassSwitch(value: true, onChanged: (_) {}),
                GlassSlider(value: .5, onChanged: (_) {}),
                const GlassProgressBar(value: .5),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(painter(t, '_SwitchTrack').color, over(0x24));
        expect(
          painter(t, '_SliderTrack').color,
          over(brightness == Brightness.dark ? 0x26 : 0x25),
        );
        expect(painter(t, '_BarPainter').fill, Color(grey));
      });

      testWidgets(
        'what is on in a toggle group is grey, its words dark, $name',
        (t) async {
          await t.pumpWidget(
            page(
              GlassToggleGroup<int>(
                values: const {0},
                onChanged: (_) {},
                children: const {0: Text('Bold'), 1: Text('Italic')},
              ),
            ),
          );
          await t.pumpAndSettle();
          final row = t.widget(
            find.byWidgetPredicate((w) => '${w.runtimeType}' == '_MacRow'),
          ) as dynamic;
          expect(row.fill, over(0x22));
          Color? of(String word) =>
              DefaultTextStyle.of(t.element(find.text(word))).style.color;
          expect(of('Bold'), of('Italic'));
        },
      );

      testWidgets('a chosen row is grey, its words the page\'s, $name', (
        t,
      ) async {
        Color? of(String word) =>
            DefaultTextStyle.of(t.element(find.text(word))).style.color;
        Color? under(String word) {
          for (final box in t.widgetList(
            find.ancestor(
              of: find.text(word),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is DecoratedBox ||
                    w is CustomPaint &&
                        '${w.painter.runtimeType}' == '_HeldPainter' ||
                    '${w.runtimeType}' == '_TableRow',
              ),
            ),
          )) {
            final dynamic it = box;
            final color = switch (box) {
              DecoratedBox(decoration: ShapeDecoration(:final color)) => color,
              DecoratedBox() => null,
              CustomPaint() => it.painter.chosen as Color?,
              _ => it.tint as Color?,
            };
            if (color != null && color.a > 0) return color;
          }
          return null;
        }

        final rows = <(String, Widget, String, String)>[
          (
            'a list',
            GlassListSection(
              children: [
                GlassListRow(
                  title: const Text('Map'),
                  selected: true,
                  onTap: () {},
                ),
                GlassListRow(title: const Text('Route'), onTap: () {}),
              ],
            ),
            'Map',
            'Route',
          ),
          (
            'a column',
            SizedBox(
              height: 200,
              child: GlassColumnList<int>(
                items: const [
                  GlassColumnItem(value: 0, title: Text('Map')),
                  GlassColumnItem(value: 1, title: Text('Route')),
                ],
                value: 0,
                onChanged: (_) {},
              ),
            ),
            'Map',
            'Route',
          ),
          (
            'a table',
            const GlassTable(
              columns: [GlassTableColumn(label: Text('Name'))],
              rows: [
                GlassTableRow(cells: [Text('Map')], selected: true),
                GlassTableRow(cells: [Text('Route')]),
              ],
            ),
            'Map',
            'Route',
          ),
        ];
        for (final (what, widget, chosen, other) in rows) {
          await t.pumpWidget(page(widget, active: true));
          await t.pumpAndSettle();
          // In the dark both are white.
          if (brightness == Brightness.light) {
            expect(of(chosen), isNot(of(other)), reason: '$what in use');
          }
          expect(under(chosen), isNot(Color(words)), reason: '$what in use');
          await t.pumpWidget(page(widget));
          await t.pumpAndSettle();
          expect(under(chosen), Color(words), reason: what);
          expect(of(chosen), of(other), reason: what);
        }
      });

      testWidgets("a bar's title and signs are at half strength, $name", (
        t,
      ) async {
        Widget bar({Color? tint}) => Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            title: const Text('Places'),
            trailing: [
              GlassButtonGroup(
                tint: tint,
                items: [
                  GlassBarItem(
                    icon: const Icon(IconData(0x41)),
                    semanticLabel: 'Add',
                    onPressed: () {},
                  ),
                  if (tint == null)
                    GlassBarItem(
                      icon: const Icon(IconData(0x42)),
                      semanticLabel: 'Marked',
                      selected: true,
                      onPressed: () {},
                    ),
                ],
              ),
            ],
          ),
        );
        Color? sign(int code) => IconTheme.of(
          t.element(
            find.byWidgetPredicate(
              (w) => w is Icon && w.icon?.codePoint == code,
            ),
          ),
        ).color;
        int share(Color? c) => (c!.a * 100).round();
        final dark = brightness == Brightness.dark;
        Widget whole(Widget bar, {bool active = false}) => GlassApp(
          windowActive: active,
          device: GlassDevice.desktop,
          brightness: brightness,
          home: bar,
        );
        await t.pumpWidget(whole(bar()));
        await t.pumpAndSettle();
        expect(share(sign(0x41)), dark ? 43 : 45);
        expect(share(sign(0x42)), dark ? 43 : 45);
        expect(
          share(
            DefaultTextStyle.of(t.element(find.text('Places'))).style.color,
          ),
          dark ? 44 : 48,
        );
        // On a dye of the app's the sign stays as it reads on that.
        const dye = Color(0xFF007AFF);
        await t.pumpWidget(whole(bar(tint: dye), active: true));
        await t.pumpAndSettle();
        final on = sign(0x41);
        await t.pumpWidget(whole(bar(tint: dye)));
        await t.pumpAndSettle();
        expect(sign(0x41), on);
      });

      testWidgets(
        "a title an app puts at a bar's start, and a large one, go with the bar's, $name",
        (t) async {
          Widget bar(Widget bar, {bool active = false}) => GlassApp(
            windowActive: active,
            device: GlassDevice.desktop,
            brightness: brightness,
            home: Align(alignment: Alignment.topCenter, child: bar),
          );
          int share(String words) => {
            for (final it in find.text(words).evaluate())
              (DefaultTextStyle.of(it).style.color!.a * 100).round(),
          }.single;
          final calm = brightness == Brightness.dark ? 44 : 48;
          const own = Color(0xFFAA3355);
          const leading = GlassNavigationBar(
            leading: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Tasks', style: TextStyle(fontSize: 22)),
                  DefaultTextStyle(
                    style: TextStyle(color: own),
                    child: Text('6 open'),
                  ),
                ],
              ),
            ],
          );
          await t.pumpWidget(bar(leading, active: true));
          await t.pumpAndSettle();
          expect(share('Tasks'), isNot(calm));
          await t.pumpWidget(bar(leading));
          await t.pumpAndSettle();
          expect(share('Tasks'), calm);
          expect(
            DefaultTextStyle.of(t.element(find.text('6 open'))).style.color,
            own,
          );
          await t.pumpWidget(
            bar(
              const GlassNavigationBar(
                title: Text('Inbox'),
                large: true,
                titleInRow: true,
              ),
            ),
          );
          await t.pumpAndSettle();
          expect(share('Inbox'), calm);
        },
      );

      testWidgets("a bar's menu button and segments go with its signs, $name", (
        t,
      ) async {
        await t.pumpWidget(
          GlassApp(
            windowActive: false,
            device: GlassDevice.desktop,
            brightness: brightness,
            home: Align(
              alignment: Alignment.topCenter,
              child: GlassNavigationBar(
                trailing: [
                  GlassSegmentedControl<int>(
                    value: 0,
                    onChanged: (_) {},
                    children: const {0: Text('Board'), 1: Text('List')},
                  ),
                  GlassMenu(
                    semanticLabel: 'More',
                    items: [GlassMenuItem(label: 'Open', onPressed: () {})],
                    child: const Icon(IconData(0x41)),
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final share = brightness == Brightness.dark ? 43 : 45;
        int of(Color? c) => (c!.a * 100).round();
        for (final word in ['Board', 'List']) {
          for (final it in find.text(word).evaluate()) {
            expect(
              of(DefaultTextStyle.of(it).style.color),
              share,
              reason: word,
            );
          }
        }
        expect(
          of(IconTheme.of(t.element(find.byType(Icon).last)).color),
          share,
        );
      });

      testWidgets('a chosen chip is grey, $name', (t) async {
        await t.pumpWidget(
          page(
            GlassChip(
              label: const Text('Plan'),
              selected: true,
              onSelected: (_) {},
            ),
          ),
        );
        await t.pumpAndSettle();
        final words = DefaultTextStyle.of(t.element(find.text('Plan').last))
            .style
            .color!;
        expect(
          words.computeLuminance(),
          brightness == Brightness.dark ? greaterThan(.5) : lessThan(.1),
        );
        final glass =
            t.widget(find.byWidgetPredicate((w) => w is Glass)) as dynamic;
        expect(glass.shown, isFalse);
      });

      testWidgets('marked words are grey, $name', (t) async {
        await t.pumpWidget(page(const GlassTextField(autofocus: true)));
        await t.pumpAndSettle();
        expect(
          t.widget<EditableText>(find.byType(EditableText)).selectionColor,
          Color(words),
        );
      });
    }

    testWidgets("an app's own colour of a switch and a slider stays", (
      t,
    ) async {
      const own = Color(0xFF8844CC);
      await t.pumpWidget(
        app(
          SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassSwitch(value: true, color: own, onChanged: (_) {}),
                GlassSlider(value: .5, color: own, onChanged: (_) {}),
              ],
            ),
          ),
          active: false,
        ),
      );
      await t.pumpAndSettle();
      for (final name in ['_SwitchTrack', '_SliderTrack']) {
        final dynamic track = t
            .widget<CustomPaint>(
              find.byWidgetPredicate(
                (w) => w is CustomPaint && '${w.painter.runtimeType}' == name,
              ),
            )
            .painter;
        expect(track.color, own);
      }
    });
  });
}
