// ui_core 2.0.0 step 4: RawThemeExtension(s), RawTapTargets.lerp,
// RawSpacing.lerp.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Glow extends RawThemeExtension<_Glow> {
  const _Glow(this.glow);

  final Color glow;

  @override
  _Glow copyWith({Color? glow}) => _Glow(glow ?? this.glow);

  @override
  _Glow lerp(_Glow? other, double t) =>
      other == null ? this : _Glow(Color.lerp(glow, other.glow, t)!);

  @override
  bool operator ==(Object other) => other is _Glow && other.glow == glow;

  @override
  int get hashCode => glow.hashCode;
}

class _Grain extends RawThemeExtension<_Grain> {
  const _Grain(this.amount);

  final double amount;

  @override
  _Grain copyWith({double? amount}) => _Grain(amount ?? this.amount);

  @override
  _Grain lerp(_Grain? other, double t) =>
      other == null ? this : _Grain(amount + (other.amount - amount) * t);

  @override
  bool operator ==(Object other) => other is _Grain && other.amount == amount;

  @override
  int get hashCode => amount.hashCode;
}

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

void main() {
  group('RawThemeExtensions', () {
    test('finds one by its type; the later of one type wins', () {
      final extensions = RawThemeExtensions(const [
        _Glow(_black),
        _Grain(0.2),
        _Glow(_white),
      ]);
      expect(extensions.get<_Glow>(), const _Glow(_white));
      expect(extensions.get<_Grain>(), const _Grain(0.2));
      expect(RawThemeExtensions.empty.get<_Glow>(), isNull);
      expect(extensions.values, hasLength(2));
      expect(const _Glow(_black).type, _Glow);
      expect(RawThemeExtensions.empty.isEmpty, isTrue);
    });

    test("merge puts the other's over these, type by type", () {
      final look = RawThemeExtensions(const [_Glow(_black), _Grain(0.2)]);
      final app = RawThemeExtensions(const [_Glow(_white)]);
      final merged = look.merge(app);
      expect(merged.get<_Glow>(), const _Glow(_white));
      expect(merged.get<_Grain>(), const _Grain(0.2));
      expect(look.merge(null), same(look));
      expect(look.merge(RawThemeExtensions.empty), same(look));
      expect(RawThemeExtensions.empty.merge(app), same(app));
    });

    test('lerp lerps each with its type, keeps the rest, as ThemeData', () {
      final a = RawThemeExtensions(const [_Glow(_black), _Grain(0)]);
      final b = RawThemeExtensions(const [_Glow(_white)]);
      final half = RawThemeExtensions.lerp(a, b, 0.5);
      expect(half.get<_Glow>(), _Glow(Color.lerp(_black, _white, 0.5)!));
      // a's alone lerps toward none: kept.
      expect(half.get<_Grain>(), const _Grain(0));
      // b's alone is kept.
      final back = RawThemeExtensions.lerp(b, a, 0.5);
      expect(back.get<_Grain>(), const _Grain(0));
      expect(RawThemeExtensions.lerp(a, a, 0.3), same(a));
    });

    test('equality by value, diagnostics list them', () {
      expect(
        RawThemeExtensions(const [_Glow(_black)]),
        RawThemeExtensions(const [_Glow(_black)]),
      );
      expect(
        RawThemeExtensions(const [_Glow(_black)]).hashCode,
        RawThemeExtensions(const [_Glow(_black)]).hashCode,
      );
      expect(
        RawThemeExtensions(const [_Glow(_black)]),
        isNot(RawThemeExtensions(const [_Glow(_white)])),
      );
      expect(
        RawThemeExtensions(const [_Grain(1)])
            .toDiagnosticsNode()
            .toStringDeep(),
        contains('extensions'),
      );
      expect(
        () => RawThemeExtensions(const [_Grain(1)]).values.toList()..clear(),
        returnsNormally,
      );
    });
  });

  group('RawTapTargets.lerp', () {
    test('moves the floors, steps the input at half way', () {
      const a = RawTapTargets(input: RawInput.touch);
      const b = RawTapTargets(
        touch: Size.square(48),
        pointer: Size.square(32),
        input: RawInput.pointer,
      );
      final quarter = RawTapTargets.lerp(a, b, 0.25);
      expect(quarter.touch, const Size.square(42));
      expect(quarter.pointer, const Size.square(26));
      expect(quarter.input, RawInput.touch);
      expect(RawTapTargets.lerp(a, b, 0.5).input, RawInput.pointer);
      expect(RawTapTargets.lerp(a, b, 1), b);
      expect(RawTapTargets.lerp(a, a, 0.4), same(a));
    });

    test('a curve past the end takes no floor under nothing', () {
      const a = RawTapTargets(touch: Size.square(4), pointer: Size.square(4));
      const b = RawTapTargets(touch: Size.square(48), pointer: Size.square(48));
      final under = RawTapTargets.lerp(a, b, -0.5);
      expect(under.touch, Size.zero);
      expect(under.pointer, Size.zero);
    });
  });

  group('RawSpacing.lerp', () {
    test('moves the grid', () {
      expect(
        RawSpacing.lerp(const RawSpacing(grid: 2), RawSpacing.fallback, 0.5),
        const RawSpacing(grid: 3),
      );
      expect(
        RawSpacing.lerp(RawSpacing.fallback, RawSpacing.fallback, 0.3),
        same(RawSpacing.fallback),
      );
    });

    test('a curve past the end keeps the finer grid', () {
      expect(
        RawSpacing.lerp(
          const RawSpacing(grid: 2),
          const RawSpacing(grid: 8),
          -0.5,
        ),
        const RawSpacing(grid: 2),
      );
    });
  });
}
