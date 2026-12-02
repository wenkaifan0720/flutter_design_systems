// Every control honours its style's size and outline as Material's parts do: the part's style, then its theme
// style, then Civic's own. Through 2.0.0 a checkbox's 40 box, a radio's circle and most controls' heights were
// constants an app's fixedSize or shape could not reach. Here each family is drawn with Civic's own and with an app's
// size and outline set on its theme slot, and the drawing must change; a box smaller than the floor keeps a 40 target;
// a right-to-left page mirrors an app's box; the control height and the field's edge are open on the theme.
import 'dart:typed_data';

import 'package:civic_ui/civic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void _drop(Object? _) {}
void _none() {}

const _bevel = BeveledRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(10)),
);

final _shot = GlobalKey();

Future<Uint8List> _draw(
  WidgetTester tester,
  Widget part, {
  CivicThemeData Function(CivicThemeData own)? theme,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(480, 320);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final own = CivicThemeData.light();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, navigator) => CivicTheme(
        data: theme == null ? own : theme(own),
        child: Directionality(textDirection: direction, child: navigator!),
      ),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox(
              width: 440,
              height: 280,
              child: Center(child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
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
  CivicThemeData Function(CivicThemeData own, CivicStyle style) slot,
  Widget part,
  Size size,
);

final List<_Family> _families = [
  (
    'a checkbox',
    (t, s) => t.copyWith(checkboxStyle: s),
    const CivicCheckbox(value: true, onChanged: _drop, labelText: 'Email'),
    const Size.square(28),
  ),
  (
    'a radio',
    (t, s) => t.copyWith(radioStyle: s),
    const CivicRadioGroup<String>(
      labelText: 'Vehicle',
      groupValue: 'car',
      onChanged: _drop,
      children: [
        CivicRadio(value: 'car', labelText: 'Car or van'),
        CivicRadio(value: 'motorcycle', labelText: 'Motorcycle'),
      ],
    ),
    const Size.square(28),
  ),
  (
    'a switch',
    (t, s) => t.copyWith(switchStyle: s),
    const CivicSwitch(value: true, onChanged: _drop, labelText: 'Reminders'),
    const Size(72, 36),
  ),
  (
    'a button',
    (t, s) => t.copyWith(primaryButtonStyle: s),
    const CivicButton(onPressed: _none, child: Text('Continue')),
    const Size(220, 64),
  ),
  (
    'an icon button',
    (t, s) => t.copyWith(iconButtonStyle: s),
    // Chosen, so its face shows at rest.
    const CivicIconButton(
      icon: Icon(LucideIcons.x),
      semanticLabel: 'Close',
      isSelected: true,
      onPressed: _none,
    ),
    const Size.square(64),
  ),
  (
    'a text field',
    (t, s) => t.copyWith(textFieldStyle: s),
    const SizedBox(width: 300, child: CivicTextField(labelText: 'Full name')),
    const Size(double.infinity, 64),
  ),
  (
    'a select',
    (t, s) => t.copyWith(selectStyle: s),
    const SizedBox(
      width: 300,
      child: CivicSelect<String>(
        labelText: 'Permit zone',
        value: 'b',
        onChanged: _drop,
        items: [
          CivicSelectItem(value: 'a', label: 'Zone A'),
          CivicSelectItem(value: 'b', label: 'Zone B'),
        ],
      ),
    ),
    const Size(double.infinity, 64),
  ),
  (
    'a chip',
    (t, s) => t.copyWith(chipStyle: s),
    const CivicChip(label: Text('Open now'), selected: true, onSelected: _drop),
    const Size(180, 52),
  ),
  (
    'a tag',
    (t, s) => t.copyWith(tagStyle: s),
    const CivicTag(label: Text('Approved'), tone: CivicTone.success),
    const Size(160, 40),
  ),
  (
    'a boxed tab',
    // Boxed, so a tab's outline shows at rest.
    (t, s) => t.copyWith(tabForm: CivicTabForm.boxed, tabStyle: s),
    const CivicTabBar(
      tabs: [
        CivicTab(label: Text('Details')),
        CivicTab(label: Text('History')),
      ],
      selectedIndex: 0,
      onTap: _drop,
    ),
    const Size(150, 60),
  ),
  (
    'a segment',
    (t, s) => t.copyWith(toggleStyle: s),
    const CivicSegmentedControl<String>(
      labelText: 'Period',
      segments: [
        CivicSegment(value: 'week', label: 'Week'),
        CivicSegment(value: 'year', label: 'Year'),
      ],
      value: 'week',
      onChanged: _drop,
    ),
    const Size(140, 60),
  ),
  (
    'a slider',
    (t, s) => t.copyWith(sliderStyle: s),
    const SizedBox(
      width: 300,
      child: CivicSlider(
        labelText: 'Text size',
        value: 150,
        min: 100,
        max: 200,
        onChanged: _drop,
      ),
    ),
    const Size.square(24),
  ),
  (
    'an avatar',
    (t, s) => t.copyWith(avatarStyle: s),
    const CivicAvatar(name: 'Amara Okafor'),
    const Size.square(72),
  ),
  (
    'a badge',
    (t, s) => t.copyWith(badgeStyle: s),
    const CivicBadge(
      count: 2,
      noun: 'update',
      nouns: 'updates',
      child: Text('Your applications'),
    ),
    const Size.square(32),
  ),
  (
    'a step indicator',
    (t, s) => t.copyWith(stepIndicatorStyle: s),
    const SizedBox(
      width: 400,
      child: CivicStepIndicator(
        steps: ['Vehicle', 'Details', 'Check'],
        currentStep: 1,
      ),
    ),
    const Size.square(40),
  ),
  (
    'a rating',
    (t, s) => t.copyWith(ratingStyle: s),
    const CivicRating(
      labelText: 'How easy was it?',
      value: 4,
      labels: ['1', '2', '3', '4', '5'],
      onChanged: _drop,
    ),
    const Size.square(52),
  ),
  (
    'a notification banner',
    (t, s) => t.copyWith(bannerStyle: s),
    const SizedBox(
      width: 360,
      child: CivicNotificationBanner(
        title: Text('Important'),
        child: Text('Zone C is paused.'),
      ),
    ),
    const Size(360, 160),
  ),
  (
    'an error summary',
    (t, s) => t.copyWith(errorSummaryStyle: s),
    const SizedBox(
      width: 360,
      child: CivicErrorSummary(
        title: Text('There is a problem'),
        autofocus: false,
        errors: [
          CivicErrorSummaryItem(text: 'Enter your name', onPressed: _none),
        ],
      ),
    ),
    const Size(360, 180),
  ),
  (
    'a confirmation panel',
    (t, s) => t.copyWith(panelStyle: s),
    const SizedBox(
      width: 360,
      child: CivicConfirmationPanel(title: Text('Sent')),
    ),
    const Size(360, 200),
  ),
];

void main() {
  for (final (name, slot, part, size) in _families) {
    testWidgets("$name draws an app's fixedSize given on its theme", (
      tester,
    ) async {
      final own = await _draw(
        tester,
        part,
        theme: (t) => slot(t, const CivicStyle()),
      );
      final sized = await _draw(
        tester,
        part,
        theme: (t) => slot(t, CivicStyle.from(fixedSize: size)),
      );
      expect(sized, isNot(equals(own)));
    });

    testWidgets("$name draws an app's shape given on its theme", (
      tester,
    ) async {
      final own = await _draw(
        tester,
        part,
        theme: (t) => slot(t, const CivicStyle()),
      );
      final shaped = await _draw(
        tester,
        part,
        theme: (t) => slot(t, CivicStyle.from(shape: _bevel)),
      );
      expect(shaped, isNot(equals(own)));
    });
  }

  testWidgets("a part's own style wins over its theme's", (tester) async {
    final themed = await _draw(
      tester,
      const CivicCheckbox(value: true, onChanged: _drop, labelText: 'Email'),
      theme: (t) => t.copyWith(
        checkboxStyle: CivicStyle.from(fixedSize: const Size.square(32)),
      ),
    );
    final own = await _draw(
      tester,
      CivicCheckbox(
        value: true,
        onChanged: _drop,
        labelText: 'Email',
        style: CivicStyle.from(fixedSize: const Size.square(24)),
      ),
      theme: (t) => t.copyWith(
        checkboxStyle: CivicStyle.from(fixedSize: const Size.square(32)),
      ),
    );
    expect(own, isNot(equals(themed)));
  });

  testWidgets('a box of 24 keeps a target of 40', (tester) async {
    for (final part in [
      CivicCheckbox(
        value: true,
        onChanged: _drop,
        labelText: 'Email',
        style: CivicStyle.from(fixedSize: const Size.square(24)),
      ),
      CivicRadioGroup<String>(
        labelText: 'Vehicle',
        groupValue: 'car',
        onChanged: _drop,
        children: [
          CivicRadio(
            value: 'car',
            labelText: 'Car',
            style: CivicStyle.from(fixedSize: const Size.square(24)),
          ),
        ],
      ),
    ]) {
      await _draw(tester, part);
      final box = tester.getSize(
        find.byWidgetPredicate(
          (w) => w is CivicCheckbox || w is CivicRadio<String>,
        ),
      );
      expect(box.width, greaterThanOrEqualTo(40));
      expect(box.height, greaterThanOrEqualTo(40));
    }
  });

  testWidgets("an app's box stands at the start of a right-to-left row", (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await _draw(
        tester,
        const SizedBox(
          width: 300,
          child: CivicCheckbox(
            value: true,
            onChanged: _drop,
            labelText: 'Email',
          ),
        ),
        theme: (t) => t.copyWith(
          checkboxStyle: CivicStyle.from(fixedSize: const Size.square(28)),
        ),
        direction: direction,
      );
      final row = tester.getRect(find.byType(CivicCheckbox));
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(CivicCheckbox),
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.size == const Size.square(28),
              ),
            )
            .first,
      );
      expect(box.size, const Size.square(28));
      if (direction == TextDirection.ltr) {
        expect(box.left, row.left);
      } else {
        expect(box.right, row.right);
      }
    }
  });

  testWidgets("the theme's control height reaches a field, a select and a "
      'button', (tester) async {
    for (final part in [
      const SizedBox(width: 300, child: CivicTextField(labelText: 'Name')),
      const CivicButton(onPressed: _none, child: Text('Continue')),
    ]) {
      final own = await _draw(tester, part);
      final tall = await _draw(
        tester,
        part,
        theme: (t) => t.copyWith(controlHeight: 64),
      );
      expect(tall, isNot(equals(own)));
    }
  });

  testWidgets("a field's style side sets its edge", (tester) async {
    const part = SizedBox(width: 300, child: CivicTextField(labelText: 'Name'));
    final own = await _draw(tester, part);
    final wide = await _draw(
      tester,
      part,
      theme: (t) => t.copyWith(
        textFieldStyle: CivicStyle.from(
          side: const BorderSide(color: Color(0xFF0B0C0C), width: 4),
        ),
      ),
    );
    expect(wide, isNot(equals(own)));
  });
}
