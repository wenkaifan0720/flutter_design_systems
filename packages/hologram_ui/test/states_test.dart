// What a pointer, a press and the keyboard draw on the parts the state audit
// found too quiet: each shows its state in its own light.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

Iterable<HologramSurface> _surfaces(
  WidgetTester tester,
  HologramSurfaceKind kind, {
  Finder? within,
}) => tester
    .widgetList<HologramSurface>(
      within == null
          ? find.byType(HologramSurface)
          : find.descendant(of: within, matching: find.byType(HologramSurface)),
    )
    .where((s) => s.kind == kind);

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return mouse;
}

void main() {
  testWidgets('a pointer over a code lights all its cells', (tester) async {
    await tester.pumpWidget(
      host(const HologramOtpField(length: 4, semanticLabel: 'Code')),
    );
    final cells = find.byType(HologramOtpField);
    final first = find.descendant(
      of: cells,
      matching: find.byType(HologramSurface),
    );
    expect(
      _surfaces(
        tester,
        HologramSurfaceKind.control,
        within: cells,
      ).where((s) => s.states.contains(WidgetState.hovered)),
      isEmpty,
    );
    await _mouseAt(tester, tester.getCenter(first.first));
    final lit = _surfaces(tester, HologramSurfaceKind.control, within: cells);
    expect(lit, hasLength(4));
    expect(lit.every((s) => s.states.contains(WidgetState.hovered)), isTrue);
  }, variant: _desktop);

  testWidgets('a page point under a pointer or the keyboard draws longer', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(HologramPageDots(pageCount: 3, page: 0, onPageChanged: (_) {})),
    );
    double width(int i) => tester
        .getSize(
          find
              .byWidgetPredicate(
                (w) =>
                    w is HologramSurface && w.kind == HologramSurfaceKind.knob,
              )
              .at(i),
        )
        .width;
    final rest = width(1);
    final row = tester.getRect(find.byType(HologramPageDots));
    final mouse = await _mouseAt(
      tester,
      tester.getCenter(find.byType(HologramSurface).at(1)),
    );
    expect(width(1), greaterThan(rest));
    // Nothing beside it moves.
    expect(tester.getRect(find.byType(HologramPageDots)), row);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(width(1), rest);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(width(1), greaterThan(rest));
  }, variant: _desktop);

  testWidgets('a carousel pip under a pointer draws longer', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: HologramCarousel(
            itemCount: 3,
            itemBuilder: (context, i) => Center(child: Text('Slide $i')),
          ),
        ),
      ),
    );
    final pip = find.byWidgetPredicate(
      (w) => w is HologramSurface && w.kind == HologramSurfaceKind.indicator,
    );
    final rest = tester.getSize(pip.at(1)).width;
    final current = tester.getSize(pip.at(0)).width;
    final mouse = await _mouseAt(tester, tester.getCenter(pip.at(1)));
    final hot = tester.getSize(pip.at(1)).width;
    expect(hot, greaterThan(rest));
    expect(hot, lessThan(current));
    // Held, it lights as the current one does and draws longer still,
    // short of the current one.
    await mouse.down(tester.getCenter(pip.at(1)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<HologramSurface>(pip.at(1)).states,
      contains(WidgetState.selected),
    );
    final held = tester.getSize(pip.at(1)).width;
    expect(held, greaterThan(hot));
    expect(held, lessThan(current));
    await mouse.up();
  }, variant: _desktop);

  testWidgets('a press drives a link harder than a hover', (tester) async {
    await tester.pumpWidget(
      host(HologramLink(const Text('Reading guide'), onPressed: () {})),
    );
    Color? ink() => tester
        .widget<RichText>(
          find.descendant(
            of: find.byType(HologramLink),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;
    final mouse = await _mouseAt(
      tester,
      tester.getCenter(find.text('Reading guide')),
    );
    final hover = ink();
    await mouse.down(tester.getCenter(find.text('Reading guide')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(ink(), isNot(hover));
    final night = HologramColors.dark();
    expect(ink(), night.core);
    await mouse.up();
  }, variant: _desktop);

  test('by day a primary key held burns paler than under a pointer', () {
    HologramLight at(Set<WidgetState> states) => HologramLight.of(
      HologramSurfaceKind.primary,
      states,
      colors: HologramColors.light(),
      effects: HologramEffects.calm,
    );
    final hover = at({WidgetState.hovered});
    final held = at({WidgetState.hovered, WidgetState.pressed});
    expect(held.ink, lessThan(hover.ink - 0.2));
    expect(held.fill, greaterThan(hover.fill));
  });

  test('focus or a press never takes from a hover\'s edge', () {
    for (final colors in [HologramColors.light(), HologramColors.dark()]) {
      for (final kind in [
        HologramSurfaceKind.control,
        HologramSurfaceKind.box,
        HologramSurfaceKind.primary,
      ]) {
        HologramLight at(Set<WidgetState> states) => HologramLight.of(
          kind,
          states,
          colors: colors,
          effects: HologramEffects.calm,
        );
        final hover = at({WidgetState.hovered}).edge;
        expect(
          at({WidgetState.hovered, WidgetState.focused}).edge,
          greaterThanOrEqualTo(hover),
          reason: kind.name,
        );
        expect(
          at({WidgetState.hovered, WidgetState.pressed}).edge,
          greaterThanOrEqualTo(hover),
          reason: kind.name,
        );
      }
    }
  });

  test('by day a press on dense ink burns it paler', () {
    for (final kind in [
      HologramSurfaceKind.box,
      HologramSurfaceKind.segment,
      HologramSurfaceKind.tab,
    ]) {
      HologramLight at(Set<WidgetState> states) => HologramLight.of(
        kind,
        states,
        colors: HologramColors.light(),
        effects: HologramEffects.calm,
      );
      final on = at({WidgetState.selected});
      final hover = at({WidgetState.selected, WidgetState.hovered});
      final held = at({WidgetState.selected, WidgetState.pressed});
      if (on.ink < 0.6) continue;
      expect(held.ink, lessThan(hover.ink - 0.15), reason: kind.name);
      expect(held.ink, lessThan(on.ink), reason: kind.name);
      expect(held.fill, greaterThan(on.fill), reason: kind.name);
    }
  });

  test('a finger press is lit as a mouse press is', () {
    for (final colors in [HologramColors.light(), HologramColors.dark()]) {
      for (final kind in [
        HologramSurfaceKind.control,
        HologramSurfaceKind.primary,
        HologramSurfaceKind.tab,
      ]) {
        HologramLight at(Set<WidgetState> states) => HologramLight.of(
          kind,
          states,
          colors: colors,
          effects: HologramEffects.calm,
        );
        final finger = at({WidgetState.pressed});
        final mouse = at({WidgetState.hovered, WidgetState.pressed});
        expect(finger.fill, mouse.fill, reason: kind.name);
        expect(finger.ink, mouse.ink, reason: kind.name);
        expect(finger.edge, mouse.edge, reason: kind.name);
      }
    }
  });

  testWidgets('a slider track parts round its knob', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: HologramSlider(value: 0.4, onChanged: (_) {}),
        ),
      ),
    );
    final knob = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is HologramSurface && w.kind == HologramSurfaceKind.knob,
      ),
    );
    final pieces = find.byWidgetPredicate(
      (w) => w is HologramSurface && w.kind == HologramSurfaceKind.track,
    );
    // The unlit line on both sides of the knob, the lit run before it.
    expect(pieces, findsNWidgets(3));
    for (final e in pieces.evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget));
      expect(
        r.right <= knob.left || r.left >= knob.right,
        isTrue,
        reason: 'piece $r, knob $knob',
      );
    }
  });

  testWidgets('a range slider track parts round both knobs', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: HologramRangeSlider(
            values: const HologramRangeValues(0.2, 0.8),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final knobs = find
        .byWidgetPredicate(
          (w) => w is HologramSurface && w.kind == HologramSurfaceKind.knob,
        )
        .evaluate()
        .map((e) => tester.getRect(find.byWidget(e.widget)))
        .toList();
    expect(knobs, hasLength(2));
    final pieces = find.byWidgetPredicate(
      (w) => w is HologramSurface && w.kind == HologramSurfaceKind.track,
    );
    for (final e in pieces.evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget));
      for (final k in knobs) {
        expect(
          r.right <= k.left || r.left >= k.right,
          isTrue,
          reason: 'piece $r, knob $k',
        );
      }
    }
  });

  testWidgets('a drop zone has one outline: its dashes', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: HologramFileUpload(
            onPressed: () {},
            buttonLabel: const Text('Choose file'),
          ),
        ),
      ),
    );
    final zone = tester
        .widgetList<HologramSurface>(
          find.descendant(
            of: find.byType(HologramFileUpload),
            matching: find.byType(HologramSurface),
          ),
        )
        .first;
    expect(zone.light, isNotNull);
    expect(zone.light!.edge, 0);
  });

  testWidgets('a list group keeps its rows off its edge', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: HologramListGroup(
            children: [
              HologramListRow(
                title: const Text('Email'),
                selected: true,
                onTap: () {},
              ),
              HologramListRow(title: const Text('Post'), onTap: () {}),
            ],
          ),
        ),
      ),
    );
    final group = tester.getRect(
      find
          .descendant(
            of: find.byType(HologramListGroup),
            matching: find.byType(HologramSurface),
          )
          .first,
    );
    final row = tester.getRect(find.byType(HologramListRow).first);
    expect(row.top - group.top, greaterThanOrEqualTo(4));
    expect(row.left - group.left, greaterThanOrEqualTo(4));
    expect(group.right - row.right, greaterThanOrEqualTo(4));
  });

  testWidgets('a radio lights under a pointer whatever the highlight mode', (
    tester,
  ) async {
    // A click through the web's semantics leaves Flutter's radio without its
    // hover highlight; the part reads the pointer itself.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(
      host(
        HologramRadioGroup<String>(
          groupValue: 'day',
          onChanged: (_) {},
          options: const [
            HologramRadioOption(value: 'day', label: 'By day'),
            HologramRadioOption(value: 'week', label: 'By week'),
          ],
        ),
      ),
    );
    final week = find.byWidgetPredicate(
      (w) =>
          w is HologramRadioIndicator &&
          !w.states.contains(WidgetState.selected),
    );
    expect(
      tester.widget<HologramRadioIndicator>(week).states,
      isNot(contains(WidgetState.hovered)),
    );
    await _mouseAt(tester, tester.getCenter(find.text('By week')));
    await tester.pump();
    expect(
      tester.widget<HologramRadioIndicator>(week).states,
      contains(WidgetState.hovered),
    );
  }, variant: _desktop);

  testWidgets('a desktop scroll view gets a bar in the look\'s light', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ScrollConfiguration(
          behavior: const HologramScrollBehavior(),
          child: ListView(
            children: [for (var i = 0; i < 40; i++) Text('Row $i')],
          ),
        ),
      ),
    );
    final bar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
    final light = HologramTheme.of(tester.element(find.text('Row 0')))
        .colors
        .light;
    expect(bar.thumbColor?.r, light.r);
    expect(bar.thumbColor?.g, light.g);
    expect(bar.thumbColor?.b, light.b);
  }, variant: _desktop);

  testWidgets('a code stays on one line at 200 % text', (tester) async {
    await tester.pumpWidget(
      host(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: HologramOtpField(semanticLabel: 'Code'),
          ),
        ),
        textScale: 2,
      ),
    );
    final cells = find.descendant(
      of: find.byType(HologramOtpField),
      matching: find.byWidgetPredicate(
        (w) => w is HologramSurface && w.kind == HologramSurfaceKind.control,
      ),
    );
    expect(cells, findsNWidgets(6));
    final tops = {
      for (final e in cells.evaluate())
        tester.getTopLeft(find.byWidget(e.widget)).dy.roundToDouble(),
    };
    expect(tops, hasLength(1));
    expect(tester.getTopRight(cells.last).dx, lessThanOrEqualTo(300.01));
  });

  testWidgets('a long hint wraps in a field of several lines', (tester) async {
    const hint = 'What did you work on today, and what is left for tomorrow?';
    await tester.pumpWidget(
      host(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: HologramTextField(hintText: hint, minLines: 3, maxLines: 6),
          ),
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(find.text(hint));
    expect(text.didExceedMaxLines, isFalse);
    expect(tester.getSize(find.text(hint)).height, greaterThan(30));
  });

  testWidgets('a split view grip held burns harder than hovered', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 400,
          height: 200,
          child: HologramSplitView(
            first: Text('One'),
            second: Text('Two'),
            semanticLabel: 'Panes',
          ),
        ),
      ),
    );
    final grip = find.byWidgetPredicate(
      (w) => w is HologramSurface && w.kind == HologramSurfaceKind.track,
    );
    final mouse = await _mouseAt(tester, tester.getCenter(grip));
    expect(
      tester.widget<HologramSurface>(grip).states,
      isNot(contains(WidgetState.pressed)),
    );
    final hovered = tester.getSize(grip);
    await mouse.down(tester.getCenter(grip));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<HologramSurface>(grip).states,
      contains(WidgetState.pressed),
    );
    expect(tester.getSize(grip).height, greaterThan(hovered.height));
    await mouse.up();
  }, variant: _desktop);

  testWidgets('by night a sent bubble is denser light than a received one', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 320,
          child: Column(
            children: [
              HologramChatBubble(
                side: HologramChatSide.incoming,
                text: 'Are you in?',
              ),
              HologramChatBubble(
                side: HologramChatSide.outgoing,
                text: 'On my way',
              ),
            ],
          ),
        ),
      ),
    );
    HologramLight lightOf(String words) {
      final s = tester.widget<HologramSurface>(
        find
            .ancestor(
              of: find.text(words),
              matching: find.byType(HologramSurface),
            )
            .first,
      );
      return s.light ??
          HologramLight.of(
            s.kind,
            s.states,
            colors: HologramColors.dark(),
            effects: HologramEffects.calm,
          );
    }

    expect(
      lightOf('On my way').fill,
      greaterThan(lightOf('Are you in?').fill * 3),
    );
  });
}
