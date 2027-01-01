import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

// Whatever a part of the gallery shows, a line with a height of its own shares it evenly above and below its letters.
void main() {
  for (final (name, size) in [
    ('phone', const Size(402, 874)),
    ('desktop', const Size(1280, 900)),
  ]) {
    testWidgets('every line on a $name', (t) async {
      t.view
        ..physicalSize = size * 2
        ..devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.runAsync(loadGlass);
      const page = Catalogue();
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          builder: (context, _) => name == 'phone'
              ? const GlassDeviceScope(device: GlassDevice.mobile, child: page)
              : const GlassDeviceScope(
                  device: GlassDevice.desktop,
                  child: page,
                ),
        ),
      );
      final off = <String>{};
      final seen = <String>{};
      void look(RenderObject o) {
        final text = switch (o) {
          RenderParagraph(:final text) => text,
          RenderEditable(:final text) => text,
          _ => null,
        };
        text?.visitChildren((span) {
          final style = span.style ?? text.style;
          // An icon's letter is Flutter's own.
          final own =
              style?.height != null &&
              !(style?.fontFamily?.contains('Icons') ?? false);
          if (own && span is TextSpan && (span.text ?? '').isNotEmpty) {
            seen.add(span.text!);
            if (style!.leadingDistribution != TextLeadingDistribution.even) {
              off.add('${span.text} (${style.fontSize} on ${style.height})');
            }
          }
          return true;
        });
        o.visitChildren(look);
      }

      final list = find.byType(Scrollable).first;
      for (var i = 0; i < 80; i++) {
        await t.pump(const Duration(milliseconds: 100));
        look(t.binding.renderViews.first);
        final at = t.state<ScrollableState>(list).position;
        if (at.pixels >= at.maxScrollExtent) break;
        at.jumpTo(at.pixels + size.height * .8);
      }
      await t.pump(const Duration(seconds: 1));
      expect(seen.length, greaterThan(100));
      expect(off, isEmpty);
    });
  }
}
