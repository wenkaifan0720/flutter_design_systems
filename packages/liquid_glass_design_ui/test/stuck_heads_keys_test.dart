import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A plain list's headings that stand, under a bar and with a Mac's sizes without one, in a short list and in one that builds only what shows:
// no row that the keys go to lies under one, and nothing of the rows shows through one.
void main() {
  SceneBinding.instance;
  final scroll = ScrollController();
  const parts = ['A', 'B', 'C'];

  Widget app(GlassDevice device, {required bool bar, required bool long}) {
    Widget list(double top) => long
        ? CustomScrollView(
            controller: scroll,
            slivers: [
              SliverPadding(padding: EdgeInsets.only(top: top)),
              for (final part in parts)
                GlassSliverListSection<String>(
                  style: GlassListStyle.plain,
                  header: Text('Part $part'),
                  items: [for (var i = 0; i < 12; i++) '$part$i'],
                  itemBuilder: (context, name) =>
                      GlassListRow(title: Text(name), onTap: () {}),
                ),
            ],
          )
        : GlassList(
            style: GlassListStyle.plain,
            controller: scroll,
            padding: EdgeInsets.only(top: top),
            children: [
              for (final part in parts)
                GlassListSection(
                  header: Text('Part $part'),
                  children: [
                    for (var i = 0; i < 12; i++)
                      GlassListRow(title: Text('$part$i'), onTap: () {}),
                  ],
                ),
            ],
          );
    return GlassApp(
      key: UniqueKey(),
      device: device,
      home: bar
          ? GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Parts'),
                controller: scroll,
              ),
              builder: (context, top) => list(top),
            )
          : ColoredBox(color: const Color(0xFFFFFFFF), child: list(0)),
    );
  }

  Future<void> walk(WidgetTester t, GlassDevice device, List<bool> bars) async {
    await ready(t, size: const Size(700, 500));
    for (final bar in bars) {
      for (final long in [false, true]) {
        final which =
            '${bar ? 'under a bar' : 'without a bar'}, ${long ? 'long' : 'short'}';
        await t.pumpWidget(app(device, bar: bar, long: long));
        await t.pumpAndSettle();
        final head = t.getRect(find.text('Part A'));
        scroll.jumpTo(700);
        await t.pump();
        expect(
          [
            for (final part in parts)
              if (find.text('Part $part').evaluate().isNotEmpty)
                t.getRect(find.text('Part $part')).top - head.top,
          ],
          contains(0),
          reason: '$which: one stands',
        );
        var rows = 0;
        for (var i = 0; i < 60; i++) {
          await t.sendKeyEvent(
            i < 30 ? LogicalKeyboardKey.tab : LogicalKeyboardKey.arrowUp,
          );
          await t.pump();
          await t.pump();
          final now = FocusManager.instance.primaryFocus!;
          final row = now.context!
              .findAncestorWidgetOfExactType<GlassListRow>();
          if (row == null) continue;
          rows++;
          for (final part in parts) {
            final over = find.text('Part $part');
            if (over.evaluate().isEmpty) continue;
            expect(
              t.getRect(over).overlaps(now.rect),
              false,
              reason: '$which: ${(row.title as Text).data} under Part $part',
            );
          }
        }
        expect(rows, greaterThan(50));
      }
    }
  }

  testWidgets(
    "the keys go to no row under a heading, with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) => walk(t, GlassDevice.desktop, [true, false]),
  );

  testWidgets(
    "the keys go to no row under a heading, with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) => walk(t, GlassDevice.mobile, [true]),
  );

  testWidgets(
    "a Mac's heading without a bar hides what goes under it",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async {
      await ready(t, size: const Size(700, 500));
      for (final long in [false, true]) {
        await t.pumpWidget(app(GlassDevice.desktop, bar: false, long: long));
        await t.pumpAndSettle();
        final foot = t.getRect(find.text('A0')).top.floor() - 8;
        Future<List<double>> strip() async {
          final seen = await see(t);
          return [
            for (var y = 0; y < foot; y += 2)
              for (var x = 0; x < 300; x += 3)
                seen.at(Offset(x.toDouble(), y.toDouble())),
          ];
        }

        final rest = await strip();
        final next =
            t.getRect(find.text('Part B')).top -
            t.getRect(find.text('Part A')).top;
        for (final y in [9.0, 20.0, 37.0, next - 12]) {
          scroll.jumpTo(y);
          await t.pumpAndSettle();
          expect(await strip(), rest, reason: 'long: $long, at $y');
        }
      }
    },
  );
}
