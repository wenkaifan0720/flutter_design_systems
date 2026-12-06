// The dialog's and the toast's part themes reach what they paint: a glaze
// and a rim set on GlossThemeData.dialogStyle or toastStyle change the
// panel's face, and a GlossDialog's own style lies over the theme's.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:gloss_ui/gloss_parts.dart' show GlossGlazePointerSurface;

const _red = Color(0xFFD02020);
const _blue = Color(0xFF2040D0);

GlossStyle _glaze(Color colour) => GlossStyle(
  backgroundColor: WidgetStatePropertyAll(colour),
  sideColor: WidgetStatePropertyAll(colour),
);

GlossSurfaceDecoration _decorationOf(Widget widget) => switch (widget) {
  GlossSurface(:final decoration) => decoration,
  AnimatedGlossSurface(:final decoration) => decoration,
  GlossGlazePointerSurface(:final decoration) => decoration,
  _ => throw StateError('not a surface: ${widget.runtimeType}'),
};

final _surface = find.byWidgetPredicate(
  (w) =>
      w is GlossSurface ||
      w is AnimatedGlossSurface ||
      w is GlossGlazePointerSurface,
);

Future<GlossSurfaceDecoration> _dialogFace(
  WidgetTester tester,
  GlossThemeData theme, {
  GlossStyle? style,
}) async {
  await tester.pumpWidget(
    GlossApp(
      // A new app each time: one app handed a new theme eases to it.
      key: UniqueKey(),
      theme: theme,
      home: Center(
        child: GlossDialog(
          title: const Text('Delete this plan?'),
          style: style,
        ),
      ),
    ),
  );
  return _decorationOf(
    tester.widget(
      find.descendant(of: find.byType(GlossDialog), matching: _surface).first,
    ),
  );
}

void main() {
  testWidgets("the theme's dialogStyle glazes and rims the dialog", (
    tester,
  ) async {
    final plain = await _dialogFace(tester, GlossThemeData.light());
    final styled = await _dialogFace(
      tester,
      GlossThemeData.light().copyWith(dialogStyle: _glaze(_red)),
    );
    expect(styled.edge, _red);
    expect(styled.middle, isNot(plain.middle));
  });

  testWidgets("a dialog's own style lies over the theme's", (tester) async {
    final face = await _dialogFace(
      tester,
      GlossThemeData.light().copyWith(dialogStyle: _glaze(_red)),
      style: _glaze(_blue),
    );
    expect(face.edge, _blue);
  });

  testWidgets("the theme's toastStyle glazes and rims the toast", (
    tester,
  ) async {
    Future<GlossSurfaceDecoration> toastFace(GlossThemeData theme) async {
      await tester.pumpWidget(
        GlossApp(
          key: UniqueKey(),
          theme: theme,
          home: Builder(
            builder: (context) => Center(
              child: GlossButton(
                child: const Text('Save'),
                onPressed: () =>
                    showGlossToast(context, const Text('Saved to Thursday')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 400));
      final face = _decorationOf(
        tester.widget(
          find
              .ancestor(
                of: find.text('Saved to Thursday'),
                matching: find.byType(GlossGlazePointerSurface),
              )
              .first,
        ),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 11));
      return face;
    }

    final plain = await toastFace(GlossThemeData.light());
    final styled = await toastFace(
      GlossThemeData.light().copyWith(toastStyle: _glaze(_red)),
    );
    expect(styled.edge, _red);
    expect(styled.middle, isNot(plain.middle));
  });
}
