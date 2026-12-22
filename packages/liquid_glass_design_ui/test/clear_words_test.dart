import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Clear glass turns dark for people who ask for less transparency or more contrast; what an app puts on it has to follow.
void main() {
  SceneBinding.instance;

  const black = Color(0xFF000000),
      white = Color(0xFFFFFFFF),
      own = Color(0xFF8E44AD);

  Widget page({
    GlassKind kind = GlassKind.clear,
    Brightness brightness = Brightness.light,
    Color? tint,
    bool dense = false,
    bool contrast = false,
  }) => stage(
    DefaultTextStyle(
      style: const TextStyle(color: black, fontSize: 17),
      child: IconTheme(
        data: const IconThemeData(color: black),
        child: Glass(
          kind: kind,
          tint: tint,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Plain'),
              Text('Own', style: TextStyle(color: own)),
              Icon(IconData(0x41)),
              _Kept(),
            ],
          ),
        ),
      ),
    ),
    brightness: brightness,
    dense: dense,
    contrast: contrast,
  );

  Color? of(WidgetTester t, String words) =>
      t.renderObject<RenderParagraph>(find.text(words)).text.style?.color;
  Color? icon(WidgetTester t) => t
      .renderObject<RenderParagraph>(
        find.descendant(of: find.byType(Icon), matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;

  testWidgets('words and icons without a colour turn white with it', (t) async {
    await ready(t);
    await t.pumpWidget(page());
    expect((of(t, 'Plain'), icon(t)), (black, black));
    final kept = t.state(find.byType(_Kept));
    for (final (dense, contrast) in [
      (true, false),
      (false, true),
      (true, true),
    ]) {
      await t.pumpWidget(page(dense: dense, contrast: contrast));
      await t.pumpAndSettle();
      expect(
        (of(t, 'Plain'), icon(t)),
        (white, white),
        reason: 'dense $dense, contrast $contrast',
      );
      expect(of(t, 'Own'), own);
    }
    expect(
      t.state(find.byType(_Kept)),
      same(kept),
      reason: 'what is on the glass is not built anew',
    );
    await t.pumpWidget(page());
    expect((of(t, 'Plain'), icon(t)), (black, black));
  });

  testWidgets('not on regular glass, nor on a tint', (t) async {
    await ready(t);
    await t.pumpWidget(page(kind: GlassKind.regular, dense: true));
    expect((of(t, 'Plain'), icon(t)), (black, black));
    await t.pumpWidget(page(tint: const Color(0xFFFFDC00), contrast: true));
    expect((of(t, 'Plain'), icon(t)), (black, black));
  });
}

class _Kept extends StatefulWidget {
  const _Kept();

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
