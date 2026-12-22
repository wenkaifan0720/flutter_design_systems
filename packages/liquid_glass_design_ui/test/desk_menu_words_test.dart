import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A desktop menu is dense, as a Mac's is: its words stand out at least 4.5 to 1 over any page, the row under the pointer included.
void main() {
  SceneBinding.instance;

  double luminance(List<int> c) {
    double one(int v) {
      final s = v / 255;
      return s <= .04045
          ? s / 12.92
          : math.pow((s + .055) / 1.055, 2.4).toDouble();
    }

    return .2126 * one(c[0]) + .7152 * one(c[1]) + .0722 * one(c[2]);
  }

  double ratio(List<int> a, List<int> b) {
    final x = luminance(a), y = luminance(b);
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  List<GlassMenuItem> photo() => [
    GlassMenuItem(
      label: 'Rotate Left',
      onSelected: () {},
      shortcut: const SingleActivator(LogicalKeyboardKey.keyL, meta: true),
    ),
    GlassMenuItem(
      label: 'Rotate Right',
      onSelected: () {},
      shortcut: const SingleActivator(LogicalKeyboardKey.keyR, meta: true),
    ),
    const GlassMenuItem.divider(),
    GlassMenuItem(label: 'Show Grid', onSelected: () {}, checked: true),
    GlassMenuItem(label: 'Show Labels', onSelected: () {}, checked: false),
    GlassMenuItem.submenu(
      label: 'Adjust',
      items: [GlassMenuItem(label: 'Light', onSelected: () {})],
    ),
    const GlassMenuItem.divider(),
    const GlassMenuItem(label: 'Set as Wallpaper', onSelected: null),
    GlassMenuItem(
      label: 'Duplicate',
      onSelected: () {},
      shortcut: const SingleActivator(LogicalKeyboardKey.keyD, meta: true),
    ),
  ];
  const enabled = [
    'Rotate Left',
    'Rotate Right',
    'Show Grid',
    'Show Labels',
    'Adjust',
    'Duplicate',
  ];

  Future<ui.Image> picture(WidgetTester t, String name) async {
    final bytes = File('example/assets/${name}').readAsBytesSync();
    final frame = await t.runAsync(
      () async =>
          (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image,
    );
    return frame!;
  }

  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    testWidgets(
      "every enabled row's words are 4.5 to 1 over white, black, orange and photographs, ${look}",
      (t) async {
        await ready(t, size: const Size(640, 480));
        final night = await picture(t, 'night.jpg'),
            cliffs = await picture(t, 'cliffs.jpg');
        final grounds = <String, Widget>{
          'white': const ColoredBox(color: Color(0xFFFFFFFF)),
          'black': const ColoredBox(color: Color(0xFF000000)),
          'orange': const ColoredBox(color: Color(0xFFFF9F0A)),
          // An orange tile under part of the menu, on white.
          'tile': const Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: Color(0xFFFFFFFF))),
              Positioned(
                left: 0,
                top: 0,
                width: 150,
                height: 150,
                child: ColoredBox(color: Color(0xFFFF9F0A)),
              ),
            ],
          ),
          'night': RawImage(image: night, fit: BoxFit.cover),
          'cliffs': RawImage(image: cliffs, fit: BoxFit.cover),
        };
        for (final MapEntry(key: name, value: ground) in grounds.entries) {
          await t.pumpWidget(
            RawPlatformScope(
              platform: TargetPlatform.macOS,
              child: MediaQuery(
                data: MediaQueryData(
                  size: const Size(640, 480),
                  platformBrightness: dark ? Brightness.dark : Brightness.light,
                ),
                child: WidgetsApp(
                  color: const Color(0xFF0088FF),
                  pageRouteBuilder: <T>(settings, builder) =>
                      PageRouteBuilder<T>(
                        settings: settings,
                        pageBuilder: (context, _, _) => builder(context),
                      ),
                  builder: (context, child) => GlassScope(child: child!),
                  home: GlassContextMenu(
                    items: photo(),
                    semanticLabel: 'Photo',
                    child: SizedBox.expand(child: ground),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final mouse = await t.createGesture(
            kind: PointerDeviceKind.mouse,
            buttons: kSecondaryButton,
          );
          await mouse.addPointer(location: const Offset(100, 100));
          await mouse.down(const Offset(100, 100));
          await mouse.up();
          await t.pumpAndSettle();
          for (final under in [null, ...enabled]) {
            if (under != null) {
              await mouse.moveTo(t.getCenter(find.text(under)));
              await t.pumpAndSettle();
            }
            final seen = await see(t);
            if (name == 'tile' && under == null) {
              // The menu opens at (100, 100); the tile's edge runs down x = 150 under its top inset. Some of its colour may come through,
              // blurred, but no step from one point to the next.
              var steepest = 0;
              for (var x = 110; x < 190; x++) {
                final a = seen.colour(Offset(x.toDouble(), 102)),
                    b = seen.colour(Offset(x + 1, 102));
                for (var c = 0; c < 3; c++) {
                  steepest = math.max(steepest, (a[c] - b[c]).abs());
                }
              }
              expect(
                steepest,
                lessThanOrEqualTo(2),
                reason: "the tile's edge shows through the menu, " + look,
              );
            }
            for (final label in under == null ? enabled : [under]) {
              final words = t.getRect(find.text(label));
              final ink = seen.colour(
                Offset(words.left + words.height / 2, words.center.dy),
              );
              // Just past the words, which may be narrower than their box.
              final wide = t
                  .renderObject<RenderParagraph>(find.text(label))
                  .getMaxIntrinsicWidth(double.infinity);
              final behind = seen.colour(
                Offset(words.left + wide + 4, words.center.dy),
              );
              final r = ratio(ink, behind);
              final where = label == under ? ' under the pointer' : '';
              expect(
                r,
                greaterThanOrEqualTo(4.5),
                reason:
                    '${label}${where} over ${name}, ${look}: words ${ink} on ${behind}, ${r.toStringAsFixed(2)}',
              );
            }
          }
          await mouse.removePointer();
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
        }
      },
    );
  }
}
