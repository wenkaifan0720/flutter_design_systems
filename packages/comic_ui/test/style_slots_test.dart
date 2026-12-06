// Every control honours its style's size and outline as Material's parts do: the part's style, then its theme
// slot, then Comic's own. Through 2.0.0 most of Comic's parts drew their own size and outline whatever an app's style
// gave them. Here each family is drawn with Comic's own and with an app's fixedSize and shape set on its theme slot,
// and the drawing must change; a part's own style wins over its slot; a box smaller than the floor keeps a 40 target;
// right to left, an app's size holds.
import 'dart:typed_data';

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void _drop(Object? _) {}
void _none() {}

const _bevel = BeveledRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(10)),
);

ComicStyle _sized(Size size) =>
    ComicStyle(fixedSize: WidgetStatePropertyAll(size));

final _shot = GlobalKey();

Future<Uint8List> _draw(
  WidgetTester tester,
  Widget part, {
  ComicComponentThemes Function(ComicComponentThemes own)? slots,
  TextDirection direction = TextDirection.ltr,
  Future<void> Function()? before,
}) async {
  tester.view.physicalSize = const Size(520, 360);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final own = ComicThemeData.offset();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ComicTheme(
        data: slots == null
            ? own
            : own.copyWith(components: slots(own.components)),
        child: Directionality(
          textDirection: direction,
          child: Center(
            child: RepaintBoundary(
              key: _shot,
              child: ColoredBox(
                color: const Color(0xFFFFFFFF),
                child: SizedBox(
                  width: 480,
                  height: 320,
                  child: Center(child: part),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  // A face's shape eases to an app's (AnimatedComicShape), then its decoration eases to that shape (ComicStateLerp):
  // each ease ends a frame after it starts.
  await before?.call();
  for (var frame = 0; frame < 3; frame++) {
    await tester.pump(const Duration(seconds: 1));
  }
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

// A family: its theme slot set through copyWith, an example, and the size an app asks of it.
typedef _Family = (
  String name,
  ComicComponentThemes Function(ComicComponentThemes own, ComicStyle style)
  slot,
  Widget part,
  Size size,
);

final List<_Family> _families = [
  (
    'a checkbox',
    (c, s) => c.copyWith(checkboxStyle: s),
    const ComicCheckbox(value: true, semanticLabel: 'Agree', onChanged: _drop),
    const Size.square(34),
  ),
  (
    'a switch',
    (c, s) => c.copyWith(switchStyle: s),
    const ComicSwitch(value: true, semanticLabel: 'Alerts', onChanged: _drop),
    const Size(64, 34),
  ),
  (
    'a button',
    (c, s) => c.copyWith(buttonStyle: s),
    const ComicButton(onPressed: _none, child: Text('Details')),
    const Size(240, 64),
  ),
  (
    'an icon button',
    (c, s) => c.copyWith(iconButtonStyle: s),
    const ComicIconButton(
      Icon(LucideIcons.heart),
      semanticLabel: 'Save',
      onPressed: _none,
    ),
    const Size.square(64),
  ),
  (
    'a text field',
    (c, s) => c.copyWith(textFieldStyle: s),
    const SizedBox(width: 300, child: ComicTextField(labelText: 'Name')),
    const Size(double.infinity, 72),
  ),
  (
    'a chip',
    (c, s) => c.copyWith(chipStyle: s),
    const ComicChip(Text('History'), onPressed: _none),
    const Size(200, 56),
  ),
  (
    'a segmented button',
    (c, s) => c.copyWith(segmentedButtonStyle: s),
    const ComicSegmentedButton<String>(
      semanticLabel: 'View',
      segments: [
        ComicButtonSegment('all', 'All'),
        ComicButtonSegment('saved', 'Saved'),
      ],
      onChanged: _drop,
    ),
    const Size(320, 64),
  ),
  (
    // Its size slots set its length.
    'a slider',
    (c, s) => c.copyWith(sliderStyle: s),
    const ComicSlider(label: 'Volume', value: .5, onChanged: _drop),
    const Size(200, double.infinity),
  ),
  (
    'a radio',
    (c, s) => c.copyWith(radioStyle: s),
    const ComicRadioGroup<String>(
      labelText: 'Format',
      groupValue: 'print',
      options: [ComicRadio('print', 'Print'), ComicRadio('digital', 'Digital')],
      onChanged: _drop,
    ),
    const Size.square(34),
  ),
  (
    'a tab bar',
    (c, s) => c.copyWith(tabBarStyle: s),
    const SizedBox(
      width: 360,
      child: ComicTabBar(tabs: ['All', 'Saved'], onTap: _drop),
    ),
    const Size(300, 72),
  ),
  (
    'a banner',
    (c, s) => c.copyWith(bannerStyle: s),
    const SizedBox(width: 400, child: ComicBanner(Text('Saved'))),
    const Size(360, 140),
  ),
  (
    'a list row',
    (c, s) => c.copyWith(listTileStyle: s),
    // Chosen, so its fill shows at rest.
    const SizedBox(
      width: 400,
      child: ComicListTile(title: Text('Issue'), selected: true, onTap: _none),
    ),
    const Size(360, 104),
  ),
  (
    'a number field',
    (c, s) => c.copyWith(stepperStyle: s),
    const ComicNumberField(value: 2, unit: 'people', onChanged: _drop),
    const Size(340, 72),
  ),
];

void main() {
  for (final (name, slot, part, size) in _families) {
    testWidgets("$name draws an app's fixedSize given on its theme", (
      tester,
    ) async {
      final own = await _draw(tester, part);
      final sized = await _draw(
        tester,
        part,
        slots: (c) => slot(c, _sized(size)),
      );
      expect(sized, isNot(equals(own)));
    });

    testWidgets("$name draws an app's shape given on its theme", (
      tester,
    ) async {
      final own = await _draw(tester, part);
      final shaped = await _draw(
        tester,
        part,
        slots: (c) =>
            slot(c, const ComicStyle(shape: WidgetStatePropertyAll(_bevel))),
      );
      expect(shaped, isNot(equals(own)));
    });
  }

  testWidgets("a rating's press marks take an app's shape", (tester) async {
    const part = ComicRating(
      semanticLabel: 'Rate it',
      value: 2,
      onChanged: _drop,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    Future<void> hover() async {
      await mouse.moveTo(tester.getCenter(find.byType(ComicPressable).first));
    }

    final own = await _draw(tester, part, before: hover);
    final shaped = await _draw(
      tester,
      part,
      slots: (c) => c.copyWith(
        ratingStyle: const ComicStyle(shape: WidgetStatePropertyAll(_bevel)),
      ),
      before: hover,
    );
    expect(shaped, isNot(equals(own)));
  });

  testWidgets("a tab bar's tabs stand at an app's height, never under the "
      'floor', (tester) async {
    double tall() => tester.getSize(find.byType(ComicTabBar)).height;
    for (final (asked, drawn) in [(72.0, 72.0), (24.0, 40.0)]) {
      final style = _sized(Size(double.infinity, asked));
      await _draw(
        tester,
        const SizedBox(
          width: 360,
          child: ComicTabBar(tabs: ['All', 'Saved'], onTap: _drop),
        ),
        slots: (c) => c.copyWith(tabBarStyle: style),
      );
      expect(tall(), drawn);
    }
  });

  // A control's size set on its theme slot sizes the control: a row, a group or a field shares the slot, and keeps its
  // words and its label at their own size. Through 2.1's first draft a 24 box on the theme sized whole rows and overflowed.
  // A control's size set on its theme slot sizes the control: a row, a group or a field shares the slot, and keeps its
  // words and its label at their own size. Through 2.1's first draft a 24 box on the theme sized whole rows and overflowed.
  testWidgets("a control's size sizes the control, not the row or the label "
      'round it', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final own = ComicThemeData.offset();
    final small = _sized(const Size(24, 24));
    final parts = <(String, Widget)>[
      (
        'ComicCheckRow',
        const ComicCheckRow(label: Text('Email me'), value: true),
      ),
      (
        'ComicSwitchRow',
        const ComicSwitchRow(label: Text('Reminders'), value: true),
      ),
      (
        'ComicRadioGroup',
        const ComicRadioGroup<String>(
          labelText: 'Format',
          groupValue: 'print',
          options: [
            ComicRadio('print', 'Print'),
            ComicRadio('digital', 'Digital'),
          ],
        ),
      ),
      ('ComicTextField', const ComicTextField(labelText: 'Name')),
      ('ComicInputOtp', const ComicInputOtp(labelText: 'Code', length: 4)),
      ('ComicInputGroup', const ComicInputGroup(labelText: 'Price')),
      (
        'ComicMultiSelect',
        const ComicMultiSelect<String>(
          labelText: 'Tags',
          values: ['Ink'],
          options: ['Ink', 'Colour'],
          onChanged: _drop,
        ),
      ),
      (
        'ComicFormField',
        const ComicFormField(Text('Notes'), child: ComicTextField()),
      ),
      ('ComicSlider', const ComicSlider(label: 'Volume', value: .5)),
      (
        'ComicRangeSlider',
        const ComicRangeSlider(label: 'Price', values: RawRangeValues(.2, .8)),
      ),
      (
        'ComicAvatarGroup',
        const ComicAvatarGroup([
          ComicAvatarGroupMember('AO'),
          ComicAvatarGroupMember('KM'),
        ]),
      ),
    ];
    for (final (name, part) in parts) {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ComicTheme(
            data: own.copyWith(
              components: own.components.copyWith(
                checkboxStyle: small,
                radioStyle: small,
                switchStyle: _sized(const Size(40, 24)),
                textFieldStyle: _sized(const Size(double.infinity, 44)),
                sliderStyle: _sized(const Size(220, 24)),
                avatarStyle: _sized(const Size.square(32)),
              ),
            ),
            child: Align(alignment: Alignment.topCenter, child: part),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: name);
    }
  });

  testWidgets("a part's own style wins over its theme slot", (tester) async {
    Size switchSize() => tester.getSize(find.byType(ComicSwitch));
    await _draw(
      tester,
      const ComicSwitch(value: true, semanticLabel: 'Alerts', onChanged: _drop),
      slots: (c) => c.copyWith(switchStyle: _sized(const Size(80, 40))),
    );
    expect(switchSize().width, 80);
    await _draw(
      tester,
      ComicSwitch(
        value: true,
        semanticLabel: 'Alerts',
        onChanged: _drop,
        style: _sized(const Size(60, 30)),
      ),
      slots: (c) => c.copyWith(switchStyle: _sized(const Size(80, 40))),
    );
    expect(switchSize().width, 60);
  });

  testWidgets('a box of 24 keeps a target of 40', (tester) async {
    for (final part in [
      ComicCheckbox(
        value: true,
        semanticLabel: 'Agree',
        onChanged: _drop,
        style: _sized(const Size.square(24)),
      ),
      ComicSwitch(
        value: true,
        semanticLabel: 'Alerts',
        onChanged: _drop,
        style: _sized(const Size(36, 20)),
      ),
    ]) {
      await _draw(tester, part);
      final box = tester.getSize(find.byWidget(part));
      expect(box.height, greaterThanOrEqualTo(40), reason: '$part');
    }
  });

  testWidgets("right to left, an app's size holds", (tester) async {
    for (final direction in TextDirection.values) {
      await _draw(
        tester,
        const ComicSwitch(
          value: true,
          semanticLabel: 'Alerts',
          onChanged: _drop,
        ),
        slots: (c) => c.copyWith(switchStyle: _sized(const Size(72, 36))),
        direction: direction,
      );
      expect(tester.getSize(find.byType(ComicSwitch)).width, 72);
    }
  });
}
