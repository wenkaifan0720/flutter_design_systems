// RawGlyph and RawGlyphs: roles, drawing by role, mirroring, merging.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _lamp = RawGlyph('appliance.lamp');

Widget _box(BuildContext context) => const SizedBox(width: 10, height: 10);

Widget _in(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    Directionality(
      textDirection: direction,
      child: IconTheme(
        data: const IconThemeData(size: 20, color: Color(0xFF112233)),
        child: Center(child: child),
      ),
    );

class _Draw extends StatelessWidget {
  const _Draw(this.glyphs, this.glyph);

  final RawGlyphs glyphs;
  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) => glyphs.build(context, glyph);
}

bool _flipped(WidgetTester tester) => tester
    .widgetList<Transform>(find.byType(Transform))
    .any((t) => t.transform.storage[0] == -1);

void main() {
  group('RawGlyph', () {
    test('the shared roles are thirty, each its own', () {
      expect(RawGlyph.values, hasLength(30));
      expect(RawGlyph.values.toSet(), hasLength(30));
      expect(RawGlyph.values.map((g) => g.name).toSet(), hasLength(30));
    });

    test('back, forward and the two chevrons point along the line', () {
      expect(
        RawGlyph.values.where((g) => g.directional),
        unorderedEquals([
          RawGlyph.back,
          RawGlyph.forward,
          RawGlyph.chevronStart,
          RawGlyph.chevronEnd,
        ]),
      );
    });

    test('a role is equal only to itself, so const maps of roles compile', () {
      expect(
        identical(const RawGlyph('ink.notes'), const RawGlyph('ink.notes')),
        isTrue,
      );
      // ignore: prefer_const_constructors, a role made at run time
      expect(RawGlyph('appliance.lamp') == _lamp, isFalse);
      expect('$_lamp', 'RawGlyph(appliance.lamp)');
    });
  });

  group('RawGlyphs', () {
    testWidgets('draws a role from its builder, left out of semantics', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _in(
          _Draw(
            RawGlyphs({
              RawGlyph.close: (context) => Text(
                'x',
                style: TextStyle(color: IconTheme.of(context).color),
              ),
            }),
            RawGlyph.close,
          ),
        ),
      );
      final text = tester.widget<Text>(find.text('x'));
      expect(text.style!.color, const Color(0xFF112233));
      expect(find.bySemanticsLabel('x'), findsNothing);
      semantics.dispose();
    });

    testWidgets('an icon set draws Icons in the IconTheme', (tester) async {
      await tester.pumpWidget(
        _in(
          const _Draw(
            RawGlyphs.icons({RawGlyph.check: IconData(0xe156)}),
            RawGlyph.check,
          ),
        ),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, const IconData(0xe156));
      expect(tester.getSize(find.byType(Icon)), const Size(20, 20));
    });

    testWidgets('a directional role mirrors right to left, once', (
      tester,
    ) async {
      const set = RawGlyphs({RawGlyph.back: _box, RawGlyph.close: _box});
      await tester.pumpWidget(_in(const _Draw(set, RawGlyph.back)));
      expect(_flipped(tester), isFalse);
      await tester.pumpWidget(
        _in(const _Draw(set, RawGlyph.back), direction: TextDirection.rtl),
      );
      expect(_flipped(tester), isTrue);
      await tester.pumpWidget(
        _in(const _Draw(set, RawGlyph.close), direction: TextDirection.rtl),
      );
      expect(_flipped(tester), isFalse);

      // An icon that mirrors on its own is drawn left to right inside, so
      // the set's mirror is the only one.
      await tester.pumpWidget(
        _in(
          const _Draw(
            RawGlyphs.icons({
              RawGlyph.back: IconData(0xe092, matchTextDirection: true),
            }),
            RawGlyph.back,
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(_flipped(tester), isTrue);
      final inner = tester.widget<Directionality>(
        find
            .ancestor(
              of: find.byType(Icon),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(inner.textDirection, TextDirection.ltr);
    });

    testWidgets('a role is built where it is placed: an IconTheme.merge or '
        'a Directionality round the call reaches it', (tester) async {
      const merged = IconThemeData(size: 12, color: Color(0xFFAA0000));
      // The call site's context is above the merge, as a part's is when it
      // wraps the glyph it asks for.
      Widget call(RawGlyphs set, RawGlyph glyph, {TextDirection? direction}) =>
          Builder(
            builder: (context) {
              Widget child = IconTheme.merge(
                data: merged,
                child: set.build(context, glyph),
              );
              if (direction != null) {
                child = Directionality(textDirection: direction, child: child);
              }
              return child;
            },
          );

      IconThemeData? seen;
      final built = RawGlyphs({
        RawGlyph.close: (context) {
          seen = IconTheme.of(context);
          return const SizedBox.square(dimension: 4);
        },
        RawGlyph.back: _box,
      });
      await tester.pumpWidget(_in(call(built, RawGlyph.close)));
      expect(seen?.color, merged.color);
      expect(seen?.size, merged.size);

      await tester.pumpWidget(
        _in(call(RawGlyphs.text(const {RawGlyph.close: 'x'}), RawGlyph.close)),
      );
      final text = tester.widget<Text>(find.text('x'));
      expect(text.style!.color, merged.color);
      expect(text.style!.fontSize, merged.size);
      expect(tester.getSize(find.byType(SizedBox).last), const Size(12, 12));

      await tester.pumpWidget(
        // Left to right round the call, right to left round the glyph.
        _in(call(built, RawGlyph.back, direction: TextDirection.rtl)),
      );
      expect(_flipped(tester), isTrue);
    });

    testWidgets('a missing role asserts and names itself', (tester) async {
      await tester.pumpWidget(_in(const _Draw(RawGlyphs.empty, _lamp)));
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      expect('$error', contains('appliance.lamp'));
    });

    test("merge: the other's roles win; lerp snaps half way", () {
      const look = RawGlyphs({RawGlyph.close: _box, RawGlyph.check: _box});
      const app = RawGlyphs.icons({RawGlyph.close: IconData(0xe16a)});
      final merged = look.merge(app);
      expect(merged.roles, unorderedEquals([RawGlyph.close, RawGlyph.check]));
      expect(merged.has(RawGlyph.close), isTrue);
      expect(merged, isNot(look));
      expect(look.merge(null), same(look));
      expect(look.merge(RawGlyphs.empty), same(look));
      expect(RawGlyphs.empty.merge(app), same(app));
      expect(RawGlyphs.lerp(look, app, .49), same(look));
      expect(RawGlyphs.lerp(look, app, .5), same(app));
    });

    test('compares by value', () {
      expect(
        // ignore: prefer_const_constructors, two sets made at run time
        RawGlyphs.icons({RawGlyph.check: const IconData(0xe156)}),
        // ignore: prefer_const_constructors, two sets made at run time
        RawGlyphs.icons({RawGlyph.check: const IconData(0xe156)}),
      );
      expect(
        const RawGlyphs({RawGlyph.check: _box}).hashCode,
        // ignore: prefer_const_constructors, a set made at run time
        RawGlyphs({RawGlyph.check: _box}).hashCode,
      );
      expect(
        const RawGlyphs.icons({RawGlyph.check: IconData(1)}),
        isNot(const RawGlyphs.icons({RawGlyph.check: IconData(2)})),
      );
    });

    test('says its roles', () {
      expect(
        const RawGlyphs({RawGlyph.close: _box})
            .toDiagnosticsNode()
            .toStringDeep(),
        contains('roles: close'),
      );
    });
  });
}
