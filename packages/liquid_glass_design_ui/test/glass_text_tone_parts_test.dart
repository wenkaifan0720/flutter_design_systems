import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/on_glass.dart' show OnGlass;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// The parts that show secondary and tertiary words on glass draw them as a step from it (see glass_text_tone_test.dart for the steps' sizes);
// off glass, the same words keep their grey.
void main() {
  SceneBinding.instance;

  Paint? toneOf(WidgetTester t, String words) => t
      .widget<RichText>(
        find
            .descendant(of: find.text(words), matching: find.byType(RichText))
            .first,
      )
      .text
      .style
      ?.foreground;
  Color? colourOf(WidgetTester t, String words) => t
      .widget<RichText>(
        find
            .descendant(of: find.text(words), matching: find.byType(RichText))
            .first,
      )
      .text
      .style
      ?.color;

  // Light glass, the usual contrast: 102 darker than the glass, 76 for the tertiary.
  void secondary(Paint? tone, [int step = 0xFF666666]) {
    expect(tone?.blendMode, BlendMode.difference);
    expect(tone?.color.toARGB32(), step);
  }

  testWidgets("a tour's message", (t) async {
    await ready(t);
    final target = GlobalKey();
    Widget page(int? step) => Overlay.wrap(
      child: GlassTour(
        index: step,
        onChanged: (_) {},
        steps: [
          GlassTourStep(
            target: target,
            title: 'Your walks',
            message: 'Every walk you saved.',
          ),
        ],
        child: Center(
          child: GlassButton(
            key: target,
            onPressed: () {},
            child: const Text('Map'),
          ),
        ),
      ),
    );
    await t.pumpWidget(stage(page(null)));
    await t.pumpWidget(stage(page(0)));
    await t.pumpAndSettle();
    secondary(toneOf(t, 'Every walk you saved.'));
    expect(toneOf(t, 'Your walks'), isNull);
  });

  testWidgets("an alert's message", (t) async {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassScope(child: child!),
        home: Builder(
          builder: (context) => Center(
            child: GestureDetector(
              key: const Key('source'),
              behavior: HitTestBehavior.opaque,
              onTap: () => showGlassAlert(
                context,
                title: 'Delete this photograph?',
                message: 'It is removed from every album.',
                actions: [GlassAlertAction(label: 'Delete', onPressed: () {})],
              ),
              child: const SizedBox.square(dimension: 44),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('source')));
    await t.pumpAndSettle();
    // As with more contrast, so that it can be read: 137 darker than the glass.
    secondary(toneOf(t, 'It is removed from every album.'), 0xFF898989);
  });

  testWidgets("a search field's placeholder", (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        const Center(child: SizedBox(width: 400, child: GlassSearchField())),
      ),
    );
    await t.pumpAndSettle();
    secondary(toneOf(t, 'Search'));
  });

  testWidgets('a list on a column of glass, and on the page', (t) async {
    await ready(t);
    Widget list() => const GlassListSection(
      header: Text('Trips'),
      children: [
        GlassListRow(
          title: Text('Lisbon'),
          subtitle: Text('In May'),
          additionalInfo: Text('4 days'),
        ),
      ],
    );
    await t.pumpWidget(stage(OnGlass(child: list())));
    await t.pumpAndSettle();
    for (final words in ['Trips', 'In May', '4 days']) {
      secondary(toneOf(t, words));
    }
    expect(toneOf(t, 'Lisbon'), isNull);
    await t.pumpWidget(stage(list()));
    await t.pumpAndSettle();
    for (final words in ['Trips', 'In May', '4 days']) {
      expect(toneOf(t, words), isNull, reason: words);
      expect(colourOf(t, words), isNotNull, reason: words);
    }
  });

  testWidgets("a sidebar's headings on a Mac, not in an iPad's split view", (
    t,
  ) async {
    await ready(t, size: const Size(834, 600));
    for (final mac in [true, false]) {
      await t.pumpWidget(
        stage(
          RawPlatformScope(
            key: ValueKey(mac),
            platform: mac ? TargetPlatform.macOS : TargetPlatform.iOS,
            child: GlassSidebar<int>(
              value: 0,
              onChanged: (_) {},
              sections: const [
                GlassSidebarSection(
                  title: Text('Library'),
                  items: [
                    GlassSidebarItem(
                      value: 0,
                      icon: SizedBox.square(dimension: 20),
                      label: Text('Walks'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (mac) {
        secondary(toneOf(t, 'Library'));
      } else {
        expect(toneOf(t, 'Library'), isNull);
        expect(colourOf(t, 'Library'), const Color(0x993C3C43));
      }
    }
  });

  testWidgets("a calendar's weekdays in its popover, not on the page", (
    t,
  ) async {
    await ready(t, size: const Size(834, 900));
    final march = DateTime(2027, 3, 14);
    await t.pumpWidget(
      stage(
        Overlay.wrap(
          child: Center(
            child: GlassDatePicker(
              value: march,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100, 12, 31),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Mar 14, 2027'));
    await t.pumpAndSettle();
    secondary(toneOf(t, 'SUN'));
    await t.pumpWidget(
      stage(
        Center(
          child: GlassCalendar(
            value: march,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(toneOf(t, 'SUN'), isNull);
  });
}
