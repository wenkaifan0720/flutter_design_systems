import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A look names the shared style as its own, as the looks do.
typedef _LookStyle = RawStyle;
typedef _LookStyleOf = RawStyleOf;

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
const _green = Color(0xFF00FF00);
const _pressed = {WidgetState.pressed};
const _rest = <WidgetState>{};

// Red under a press, nothing otherwise: falls through at rest.
final _pressRed = WidgetStateProperty.resolveWith<Color?>(
  (states) => states.contains(WidgetState.pressed) ? _red : null,
);

void main() {
  test('a look alias is the shared type: const, factory, statics and '
      'tear-offs all work through it', () {
    const style = _LookStyle(backgroundColor: WidgetStatePropertyAll(_red));
    expect(style, isA<RawStyle>());
    expect(style.runtimeType, RawStyle);
    expect(_LookStyle.layered([style]).backgroundColor?.resolve(_rest), _red);
    expect(_LookStyle.first([style], (s) => s.backgroundColor, _rest), _red);
    expect(_LookStyle.lerp(style, style, .5), same(style));
    const make = _LookStyle.new;
    expect(make(fill: style.backgroundColor), style);
    expect(const _LookStyleOf([style], _rest).backgroundColor, _red);
  });

  test('layered falls through inside a slot, state by state; merge keeps '
      'a slot whole', () {
    const theme = RawStyle(backgroundColor: WidgetStatePropertyAll(_blue));
    final own = RawStyle(backgroundColor: _pressRed);
    final layered = RawStyle.layered([own, null, theme]);
    expect(layered.backgroundColor!.resolve(_pressed), _red);
    expect(
      layered.backgroundColor!.resolve(_rest),
      _blue,
      reason: 'falls to the theme',
    );
    final merged = own.merge(theme);
    expect(merged.backgroundColor!.resolve(_pressed), _red);
    expect(
      merged.backgroundColor!.resolve(_rest),
      isNull,
      reason: 'the slot is kept',
    );
    expect(RawStyle.layered([null]).isEmpty, isTrue);
    expect(
      RawStyle.layered([theme]).backgroundColor,
      same(theme.backgroundColor),
    );
  });

  test('first reads the layers in order; resolve falls back', () {
    final own = RawStyle(backgroundColor: _pressRed);
    const theme = RawStyle(backgroundColor: WidgetStatePropertyAll(_blue));
    expect(
      RawStyle.first([own, theme], (s) => s.backgroundColor, _pressed),
      _red,
    );
    expect(
      RawStyle.first([own, theme], (s) => s.backgroundColor, _rest),
      _blue,
    );
    expect(RawStyle.first([own], (s) => s.backgroundColor, _rest), isNull);
    expect(RawStyle.resolve(own.backgroundColor, _rest, _green), _green);
    expect(RawStyle.resolve(own.backgroundColor, _pressed, _green), _red);
  });

  test('copyWith changes the named slots and keeps the rest', () {
    const style = RawStyle(
      backgroundColor: WidgetStatePropertyAll(_red),
      iconSize: WidgetStatePropertyAll(20),
    );
    final changed = style.copyWith(
      backgroundColor: const WidgetStatePropertyAll(_blue),
    );
    expect(changed.backgroundColor!.resolve(_rest), _blue);
    expect(changed.iconSize, same(style.iconSize));
    expect(style.merge(null), same(style));
  });

  test('lerp blends what both sides have and snaps what one side lacks', () {
    const a = RawStyle(
      backgroundColor: WidgetStatePropertyAll(Color(0xFF000000)),
      padding: WidgetStatePropertyAll(EdgeInsets.all(8)),
      iconSize: WidgetStatePropertyAll(16),
      foregroundColor: WidgetStatePropertyAll(_red),
    );
    const b = RawStyle(
      backgroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
      padding: WidgetStatePropertyAll(EdgeInsets.all(16)),
      iconSize: WidgetStatePropertyAll(24),
    );
    final mid = RawStyle.lerp(a, b, .5)!;
    expect(
      mid.backgroundColor!.resolve(_rest),
      Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), .5),
    );
    expect(mid.padding!.resolve(_rest), const EdgeInsets.all(12));
    expect(mid.iconSize!.resolve(_rest), 20);
    expect(RawStyle.lerp(a, b, .4)!.foregroundColor!.resolve(_rest), _red);
    expect(RawStyle.lerp(a, b, .6)!.foregroundColor!.resolve(_rest), isNull);
    expect(RawStyle.lerp(a, b, 0), same(a));
    expect(RawStyle.lerp(a, b, 1), same(b));
    // Round corners morph into each other.
    final shapes = RawStyle.lerp(
      const RawStyle(shape: WidgetStatePropertyAll(RoundedRectangleBorder())),
      const RawStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      ),
      .5,
    )!;
    expect(
      shapes.shape!.resolve(_rest),
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );
  });

  test('equal styles share a hash; isEmpty; diagnostics name set slots '
      'only', () {
    const fill = WidgetStatePropertyAll(_red);
    expect(
      const RawStyle(backgroundColor: fill),
      const RawStyle(backgroundColor: fill),
    );
    expect(
      const RawStyle(backgroundColor: fill).hashCode,
      const RawStyle(backgroundColor: fill).hashCode,
    );
    expect(const RawStyle(backgroundColor: fill), isNot(const RawStyle()));
    expect(const RawStyle().isEmpty, isTrue);
    expect(const RawStyle(backgroundColor: fill).isEmpty, isFalse);
    final builder = DiagnosticPropertiesBuilder();
    const RawStyle(backgroundColor: fill).debugFillProperties(builder);
    final shown = builder.properties
        .where((p) => !p.isFiltered(DiagnosticLevel.info))
        .map((p) => p.name);
    expect(shown, ['backgroundColor']);
  });

  group('RawStyleOf', () {
    final own = RawStyle(
      backgroundColor: _pressRed,
      padding: const WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(start: 4, end: 12),
      ),
    );
    const theme = RawStyle(
      backgroundColor: WidgetStatePropertyAll(_blue),
      shape: WidgetStatePropertyAll(StadiumBorder()),
      iconSize: WidgetStatePropertyAll(18),
    );

    test('reads each slot from the first layer that has it at its states', () {
      final look = RawStyleOf([own, theme], _pressed);
      expect(look.backgroundColor, _red);
      expect(look.at(_rest).backgroundColor, _blue);
      expect(look.iconSize, 18);
      expect(look.shape, const StadiumBorder());
      expect(look.foregroundColor, isNull);
      expect(
        look.padding(TextDirection.rtl),
        const EdgeInsets.only(left: 12, right: 4),
      );
    });

    test('shapes and overlay read any states; overlay is null with none', () {
      final look = RawStyleOf([own, theme], _rest);
      const square = RoundedRectangleBorder();
      expect(look.shapes(square).resolve(_pressed), const StadiumBorder());
      expect(
        const RawStyleOf([RawStyle()], _rest).shapes(square).resolve({}),
        square,
      );
      expect(look.overlayColor, isNull);
      final washed = RawStyleOf([
        RawStyle(overlayColor: _pressRed),
        const RawStyle(overlayColor: WidgetStatePropertyAll(_green)),
      ], _rest);
      expect(washed.overlayColor!.resolve(_pressed), _red);
      expect(washed.overlayColor!.resolve(_rest), _green);
    });

    test('freeze holds the values at its states, whatever states read it', () {
      final frozen = RawStyleOf([own, theme], _pressed).freeze();
      expect(frozen.backgroundColor!.resolve(_rest), _red);
      expect(frozen.iconSize!.resolve(_rest), 18);
      expect(frozen.foregroundColor, isNull);
      expect(
        frozen.padding!.resolve(_rest),
        const EdgeInsetsDirectional.only(start: 4, end: 12),
      );
    });
  });
  test('corners: a slot like the rest; layered by state, merge whole, a '
      'lerp switches it halfway, RawStyleOf reads and freezes it', () {
    const diagonal = RawCorners(
      topEnd: RawCorner.none,
      bottomStart: RawCorner.none,
    );
    const large = RawCorners.all(RawCorner.large);
    final pressed = RawStyle(
      corners: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed) ? large : null,
      ),
    );
    const themed = RawStyle(corners: WidgetStatePropertyAll(diagonal));
    final layered = RawStyle.layered([pressed, themed]);
    expect(layered.corners!.resolve(_pressed), large);
    expect(layered.corners!.resolve(_rest), diagonal);
    expect(pressed.merge(themed).corners!.resolve(_rest), isNull);
    expect(
      const RawStyle().copyWith(corners: themed.corners).corners,
      same(themed.corners),
    );
    expect(
      themed
          .copyWith(backgroundColor: const WidgetStatePropertyAll(_red))
          .corners,
      same(themed.corners),
    );
    expect(RawStyle.lerp(themed, pressed, .4)!.corners, same(themed.corners));
    expect(RawStyle.lerp(themed, pressed, .6)!.corners, same(pressed.corners));
    expect(RawStyle.lerp(themed, null, .6)!.corners, isNull);
    final look = RawStyleOf([pressed, themed], _pressed);
    expect(look.corners, large);
    expect(look.at(_rest).corners, diagonal);
    expect(look.freeze().corners!.resolve(_rest), large);
    expect(themed.isEmpty, isFalse);
    expect(themed, const RawStyle(corners: WidgetStatePropertyAll(diagonal)));
    expect(themed, isNot(const RawStyle()));
    final builder = DiagnosticPropertiesBuilder();
    themed.debugFillProperties(builder);
    expect(
      builder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.name),
      ['corners'],
    );
  });
}
