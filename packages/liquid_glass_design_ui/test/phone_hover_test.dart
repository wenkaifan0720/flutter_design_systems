import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/hover.dart' show presentsAsPhone;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// An app that presents as an iPhone or an iPad has no pointer hover: a mouse over a part marks nothing, its press shows as a finger's and
// nothing is left lit after it lifts. Only a desktop marks a part under a pointer.
void main() {
  SceneBinding.instance;
  const phone = Size(390, 844), pad = Size(1024, 768);
  final parts = <String, (Widget, Offset Function(Rect))>{
    'button': (
      GlassButton(onPressed: () {}, child: const Text('Save')),
      (r) => r.center,
    ),
    'tab bar': (
      SizedBox(
        width: 360,
        child: GlassTabBar(
          tabs: [
            for (final word in ['Today', 'Tasks', 'Time', 'Settings'])
              GlassTab(
                label: word,
                icon: const SizedBox.square(
                  dimension: 20,
                  child: ColoredBox(color: Color(0xFF606060)),
                ),
              ),
          ],
          index: 0,
          onChanged: (_) {},
          semanticLabel: 'Sections',
        ),
      ),
      (r) => Offset(r.left + r.width * 5 / 8, r.center.dy),
    ),
    'switch': (GlassSwitch(value: false, onChanged: (_) {}), (r) => r.center),
    'segmented control': (
      SizedBox(
        width: 300,
        child: GlassSegmentedControl<int>(
          value: 0,
          semanticLabel: 'Span',
          onChanged: (_) {},
          children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
        ),
      ),
      (r) => Offset(r.left + r.width * 5 / 6, r.center.dy),
    ),
    'chip': (
      GlassChips(
        children: [
          GlassChip(
            label: const Text('Work'),
            selected: false,
            onSelected: (_) {},
          ),
        ],
      ),
      (r) => r.center,
    ),
    'list row': (
      SizedBox(
        width: 360,
        height: 160,
        child: GlassList(
          children: [GlassListRow(title: const Text('Row'), onTap: () {})],
        ),
      ),
      (r) => Offset(r.center.dx, r.top + 40),
    ),
  };

  for (final (device, size) in [('an iPhone', phone), ('an iPad', pad)]) {
    for (final MapEntry(key: name, value: (part, point)) in parts.entries) {
      testWidgets(
        'as $device a mouse over a $name marks nothing, its press shows and nothing stays lit after it',
        (t) async {
          await ready(t, size: size);
          await t.pumpWidget(
            RawPlatformScope(
              platform: TargetPlatform.iOS,
              child: stage(part, color: const Color(0xFFFFFFFF), size: size),
            ),
          );
          await t.pumpAndSettle();
          final rest = await see(t), at = point(t.getRect(find.byWidget(part)));
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(at);
          await t.pump();
          expect(
            (await see(t)).changed(rest, by: 0),
            Rect.zero,
            reason: 'at once',
          );
          await t.pumpAndSettle();
          expect(
            (await see(t)).changed(rest, by: 0),
            Rect.zero,
            reason: 'resting',
          );
          await mouse.down(at);
          // The first frame starts the press's animation.
          await t.pump();
          await t.pump(const Duration(milliseconds: 300));
          expect(
            (await see(t)).changed(rest).isEmpty,
            isFalse,
            reason: 'the press shows',
          );
          await mouse.up();
          await t.pumpAndSettle();
          expect(
            (await see(t)).changed(rest, by: 0),
            Rect.zero,
            reason: 'after it lifts',
          );
          await mouse.removePointer();
        },
      );
    }
  }

  // More parts that a desktop marks under a pointer: on an iPad nothing.
  final more = <String, Widget>{
    'card': SizedBox(
      width: 300,
      child: GlassCard(onPressed: () {}, child: const Text('Ridge path')),
    ),
    'avatar': GlassAvatar(
      initials: 'MO',
      color: const Color(0xFF0088FF),
      size: 80,
      onPressed: () {},
    ),
    'tag': GlassTag(label: const Text('Hiking'), onDeleted: () {}),
    'link': GlassLink(onPressed: () {}, child: const Text('Trail notes')),
    'carousel': SizedBox(
      width: 340,
      child: GlassCarousel(
        itemCount: 3,
        itemBuilder: (context, i) => const ColoredBox(color: Color(0xFF6080A0)),
        titleBuilder: (context, i) => Text('Place $i'),
      ),
    ),
  };
  for (final MapEntry(key: name, value: part) in more.entries) {
    testWidgets('as an iPad a mouse resting on a $name marks nothing', (
      t,
    ) async {
      await ready(t, size: pad);
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.iOS,
          child: stage(part, color: const Color(0xFFFFFFFF), size: pad),
        ),
      );
      await t.pumpAndSettle();
      final rest = await see(t),
          mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(t.getCenter(find.byWidget(part)));
      await t.pump();
      expect((await see(t)).changed(rest, by: 0), Rect.zero, reason: 'at once');
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest, by: 0), Rect.zero, reason: 'resting');
      await mouse.removePointer();
    });
  }

  testWidgets(
    'an app presents as an iPhone on iOS when its window is a phone\'s, either way up',
    (t) async {
      final seen = <(TargetPlatform, Size), bool>{};
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.android,
      ]) {
        for (final size in [phone, phone.flipped, pad, const Size(599, 1200)]) {
          await ready(t, size: size);
          await t.pumpWidget(
            RawPlatformScope(
              platform: platform,
              child: stage(
                Builder(
                  builder: (context) => Text(
                    '${seen[(platform, size)] = presentsAsPhone(context)}',
                  ),
                ),
                size: size,
              ),
            ),
          );
        }
      }
      expect(seen, {
        for (final platform in [
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.android,
        ])
          for (final size in [phone, phone.flipped, pad, const Size(599, 1200)])
            (platform, size): platform == TargetPlatform.iOS && size != pad,
      });
    },
  );
}
