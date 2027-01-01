import 'dart:io';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

// A control is as high with Arabic and with Thai words as with English ones, also in an app with a font of its own, whose Arabic and Thai letters
// come from another font with a far higher line.
void main() {
  const arabicFont = 'Arabic for tests', thaiFont = 'Thai for tests';
  // The Mac's own; the other fonts for tests have no Thai.
  final thai = File('/System/Library/Fonts/ThonburiUI.ttc');
  final words = [
    'المواد', // Arabic
    if (thai.existsSync()) 'ที่อยู่',
  ];

  setUpAll(() async {
    await loadRoboto();
    for (final (name, file) in [
      (arabicFont, File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf')),
      if (thai.existsSync()) (thaiFont, thai),
    ]) {
      final loader = FontLoader(name)
        ..addFont(file.readAsBytes().then(ByteData.sublistView));
      await loader.load();
    }
  });

  TextEditingController typed(String word) {
    final controller = TextEditingController(text: word);
    addTearDown(controller.dispose);
    return controller;
  }

  const sign = SizedBox.square(dimension: 20);
  final parts = <String, Widget Function(String word)>{
    for (final (name, size) in [
      ('small', GlassButtonSize.small),
      ('medium', GlassButtonSize.medium),
      ('large', GlassButtonSize.large),
    ]) ...{
      'a $name button': (w) =>
          GlassButton(size: size, onPressed: () {}, child: Text(w)),
      'a $name button without glass': (w) =>
          GlassButton.plain(size: size, onPressed: () {}, child: Text(w)),
      'a $name button on glass': (w) =>
          GlassButton.onGlass(size: size, onPressed: () {}, child: Text(w)),
    },
    'a split button': (w) => GlassSplitButton(
      label: Text(w),
      onPressed: () {},
      items: [GlassMenuItem(label: w, onPressed: () {})],
    ),
    'a button to hold': (w) =>
        GlassHoldToConfirm(label: w, onConfirm: () async {}),
    'a slide to confirm': (w) =>
        GlassSlideToConfirm(label: w, onConfirm: () async {}),
    "a bar's buttons": (w) => GlassButtonGroup(
      items: [
        GlassBarItem(label: Text(w), onPressed: () {}),
        GlassBarItem(label: Text('$w '), onPressed: () {}),
      ],
    ),
    'a tab bar': (w) => GlassTabBar(
      tabs: [
        GlassTab(label: w, icon: sign),
        GlassTab(label: '$w ', icon: sign),
      ],
      index: 0,
      onChanged: (_) {},
    ),
    "an iPad's tabs": (w) => GlassTabBar.strip(
      tabs: [
        GlassTab(label: w),
        GlassTab(label: '$w '),
      ],
      index: 0,
      onChanged: (_) {},
    ),
    for (final tabs in [false, true])
      'a segmented control${tabs ? ' of tabs' : ''}': (w) =>
          GlassSegmentedControl<int>(
            value: 0,
            tabs: tabs,
            onChanged: (_) {},
            children: {0: Text(w), 1: Text('$w ')},
          ),
    'a toggle group': (w) => GlassToggleGroup<int>(
      values: const {0},
      onChanged: (_) {},
      children: {0: Text(w), 1: Text('$w ')},
    ),
    for (final glass in [false, true])
      'a picker${glass ? ' of glass' : ''}': (w) => GlassMenuPicker<String>(
        value: w,
        options: [w],
        glass: glass,
        onChanged: (_) {},
      ),
    'a breadcrumb': (w) =>
        GlassBreadcrumb(items: [w, '$w '], onSelected: (_) {}),
    'a chip': (w) =>
        GlassChip(label: Text(w), selected: true, onSelected: (_) {}),
    'a tag': (w) => GlassTag(label: Text(w), onDeleted: () {}),
    'a checkbox': (w) =>
        GlassCheckbox(value: true, onChanged: (_) {}, label: Text(w)),
    'a text field': (w) => GlassTextField(controller: typed(w)),
    'a search field': (w) => GlassSearchField(controller: typed(w)),
    'a number field': (w) =>
        GlassNumberField(value: 4, label: Text(w), onChanged: (_) {}),
    'a combo box': (w) =>
        GlassComboBox<String>(options: [w], value: w, onSelected: (_) {}),
    'a row of a list': (w) => GlassListRow(title: Text(w)),
    "an alert's buttons": (w) => GlassAlert(
      title: 'Delete it?',
      actions: [
        GlassAlertAction(label: w, onPressed: () {}),
        GlassAlertAction(label: '$w ', onPressed: () {}),
      ],
    ),
  };

  for (final (where, platform, window, desk) in const [
    ('an iPhone', TargetPlatform.iOS, Size(402, 874), false),
    ('an iPad', TargetPlatform.iOS, Size(1024, 800), false),
    ('a Mac', TargetPlatform.macOS, Size(1200, 800), true),
  ]) {
    Future<void> show(WidgetTester t, Widget child) async {
      t.view
        ..physicalSize = window
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final app = GlassApp(
        builder: (context, child) => DefaultTextStyle.merge(
          style: const TextStyle(
            fontFamily: roboto,
            fontFamilyFallback: [arabicFont, thaiFont],
          ),
          child: child!,
        ),
        home: Align(alignment: Alignment.topCenter, child: child),
      );
      await t.pumpWidget(
        desk
            ? GlassSizes.desktop(key: UniqueKey(), child: app)
            : GlassSizes.touch(key: UniqueKey(), child: app),
      );
      await t.pump(const Duration(seconds: 1));
    }

    testWidgets('a control keeps its height in Arabic and Thai, $where', (
      t,
    ) async {
      final grown = <String>[];
      for (final MapEntry(key: name, value: part) in parts.entries) {
        Future<double> high(String word) async {
          await show(
            t,
            KeyedSubtree(key: const ValueKey('it'), child: part(word)),
          );
          return t.getSize(find.byKey(const ValueKey('it'))).height;
        }

        final english = await high('Paper');
        for (final word in words) {
          final now = await high(word);
          if ((now - english).abs() > .01) {
            grown.add('$name: $now with $word, $english else');
          }
        }
      }
      expect(grown, isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    }, variant: TargetPlatformVariant.only(platform));

    testWidgets("a menu's rows keep their height in Arabic, $where", (t) async {
      Future<double> apart(String word) async {
        await show(
          t,
          GlassMenu(
            items: [
              for (var i = 0; i < 2; i++)
                GlassMenuItem(label: '$word${' ' * i}', onPressed: () {}),
            ],
            child: const SizedBox.square(key: ValueKey('it'), dimension: 40),
          ),
        );
        await t.tap(
          find.byKey(const ValueKey('it')),
          warnIfMissed: false,
          kind: desk ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        for (var i = 0; i < 4; i++) {
          await t.pump(const Duration(milliseconds: 500));
        }
        final centers = [
          for (final label in [word, '$word '])
            t.getCenter(find.text(label)).dy,
        ];
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
        return centers.last - centers.first;
      }

      final english = await apart('Paper');
      expect(english, greaterThan(20));
      expect(await apart(words.first), moreOrLessEquals(english, epsilon: .5));
    }, variant: TargetPlatformVariant.only(platform));
  }
}
