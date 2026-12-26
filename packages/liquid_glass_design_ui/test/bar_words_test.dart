import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The words on a bar's buttons at every width: whole, or gone into the menu.
void main() {
  SceneBinding.instance;

  GlassBarItem icon(String name) => GlassBarItem(
    icon: const SizedBox.square(dimension: 24),
    semanticLabel: name,
    onPressed: () {},
  );
  // What the buttons say. The page's title and a search field's hint may end in "…".
  final said = {'Bold', 'Italic', 'Underline'};
  GlassBarItem words(
    String name, [
    GlassBarItemPriority priority = GlassBarItemPriority.standard,
  ]) {
    said.add(name);
    return GlassBarItem(
      label: Text(name),
      onPressed: () {},
      priority: priority,
    );
  }

  Widget one(GlassBarItem item) => GlassButtonGroup(items: [item]);

  final feet = <String, List<Widget>>{
    'one group': [
      GlassButtonGroup(items: [for (final name in _names) words(name)]),
    ],
    'a group and two ends': [
      one(words('Done')),
      GlassButtonGroup(items: [words('Edit'), words('Select')]),
      const GlassBarSpacer(),
      one(words('New')),
    ],
    'two groups': [
      GlassButtonGroup(items: [words('Mark'), words('Move')]),
      const GlassBarSpacer(),
      GlassButtonGroup(items: [words('Reply all'), words('Forward')]),
    ],
    'the later stays longest': [
      GlassButtonGroup(
        items: [
          words('Edit', GlassBarItemPriority.low),
          words('Select everything'),
          icon('Share'),
        ],
      ),
      const GlassBarSpacer(),
      one(words('Done')),
    ],
    'rows of its own': [
      GlassButtonGroup(
        items: [words('Edit'), words('Select')],
        overflow: [GlassMenuItem(label: 'Print', onSelected: () {})],
      ),
      const GlassBarSpacer(),
      one(words('Compose')),
    ],
    'a status': [
      GlassButtonGroup(items: [words('Edit'), words('Move')]),
      const GlassBarSpacer(),
      const GlassBarStatus(child: Text('3 unread')),
      const GlassBarSpacer(),
      one(icon('Write')),
    ],
    'toggles': [
      GlassToggleGroup<int>(
        values: const {1},
        onChanged: (_) {},
        children: const {
          0: Text('Bold'),
          1: Text('Italic'),
          2: Text('Underline'),
        },
      ),
      const GlassBarSpacer(),
      one(words('Done')),
    ],
    'a search': [
      GlassButtonGroup(items: [words('Edit'), words('Select')]),
      GlassToolbarSearch(onChanged: (_) {}),
      one(icon('Write')),
    ],
  };
  final heads = <String, GlassNavigationBar>{
    'top: one group': GlassNavigationBar(
      title: const Text('Harbour'),
      trailing: [
        GlassButtonGroup(items: [for (final name in _names) words(name)]),
      ],
    ),
    'top: both ends': GlassNavigationBar(
      title: const Text('Harbour'),
      // Letters are as wide as they are high here, twice a real font's.
      leading: [one(words('No'))],
      trailing: [
        GlassButtonGroup(items: [words('Edit'), words('Select')]),
        one(words('Done')),
      ],
    ),
  };

  for (final (device, text) in [
    ('a phone', 1.0),
    ('a phone', 2.0),
    ('an iPad', 1.0),
    ('an iPad', 2.0),
  ]) {
    testWidgets('no word on a button is cut at any width: $device, words '
        'x $text', (t) async {
      final screen = Size(1024, device == 'an iPad' ? 1210 : 402);
      final wide = ValueNotifier(1024.0);
      addTearDown(wide.dispose);
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1024, 1210);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: screen,
            textScaler: TextScaler.linear(text),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Overlay.wrap(
                // Laid out and never painted: there are many widths.
                child: Offstage(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ValueListenableBuilder(
                      valueListenable: wide,
                      builder: (_, width, bars) =>
                          SizedBox(width: width, child: bars),
                      child: Column(
                        children: [
                          for (final MapEntry(:key, :value) in heads.entries)
                            SizedBox(
                              key: ValueKey(key),
                              height: 80,
                              child: value,
                            ),
                          for (final MapEntry(:key, :value) in feet.entries)
                            SizedBox(
                              key: ValueKey(key),
                              height: 80,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: GlassToolbar(children: value),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final bars = {
        for (final name in [...heads.keys, ...feet.keys])
          name: find
              .byKey(ValueKey(name), skipOffstage: false)
              .evaluate()
              .single,
      };
      final cut = <String, List<int>>{};
      for (var width = 1024; width >= 320; width--) {
        wide.value = width.toDouble();
        await t.pump();
        // What folded is told a frame later.
        if (t.binding.hasScheduledFrame) await t.pump();
        for (final MapEntry(:key, :value) in bars.entries) {
          for (final word in _shown(value.renderObject! as RenderBox)) {
            final what = word.text.toPlainText();
            if (!said.contains(what)) continue;
            final left = word.localToGlobal(Offset.zero).dx;
            if (word.size.width + .01 <
                    word.getMaxIntrinsicWidth(double.infinity) ||
                left < 0 ||
                left + word.size.width > width) {
              (cut['$key: $what'] ??= []).add(width);
            }
          }
        }
      }
      expect({
        for (final MapEntry(:key, :value) in cut.entries)
          key: '${value.last} to ${value.first}, ${value.length} widths',
      }, isEmpty);
      await t.pumpWidget(const SizedBox());
    }, semanticsEnabled: false);
  }
}

const _names = ['Mark done', 'Edit', 'Select', 'Duplicate', 'Move', 'Share'];

// The words that show in [bar]: those that aren't laid out only.
List<RenderParagraph> _shown(RenderBox bar) {
  final words = <RenderParagraph>[];
  void look(RenderObject it) {
    if (it is RenderParagraph) words.add(it);
    if (it is RenderOpacity && it.opacity == 0) return;
    it.visitChildren((child) {
      if (it is! RenderBox || child is! RenderBox || it.paintsChild(child)) {
        look(child);
      }
    });
  }

  look(bar);
  return words;
}
