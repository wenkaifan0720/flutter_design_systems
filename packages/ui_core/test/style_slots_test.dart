// RawStyle 2.0's slots: an icon's colour, radii in the look's corner style,
// most and fixed sizes, alignment, a cursor, depth and raw shadows, the tap
// area, and builders under and over the content; each one layered, merged,
// copied, lerped, compared, read by RawStyleOf and frozen. And RawStyle.from:
// one colour in, a look's state tones out.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
double _tone(Color c) => RawHct.fromColor(c).tone;

const _shadow = [BoxShadow(color: Color(0x40000000), blurRadius: 4)];

Widget _under(BuildContext context, Set<WidgetState> states, Widget? child) =>
    const SizedBox();

Widget _over(BuildContext context, Set<WidgetState> states, Widget? child) =>
    child ?? const SizedBox();

RawStyle _full() => const RawStyle(
  iconColor: WidgetStatePropertyAll(_red),
  borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(4))),
  maximumSize: WidgetStatePropertyAll(Size(200, 60)),
  fixedSize: WidgetStatePropertyAll(Size(120, 40)),
  alignment: AlignmentDirectional.centerStart,
  mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.click),
  depth: WidgetStatePropertyAll(1),
  shadows: WidgetStatePropertyAll(_shadow),
  tapTargetSize: Size.zero,
  backgroundBuilder: _under,
  foregroundBuilder: _over,
);

void main() {
  const none = <WidgetState>{};
  const hovered = {WidgetState.hovered};
  const pressed = {WidgetState.pressed};
  const disabled = {WidgetState.disabled};

  test('the new slots are read, first wins, by RawStyleOf', () {
    final look = RawStyleOf([null, _full(), const RawStyle()], none);
    expect(look.iconColor, _red);
    expect(look.borderRadius, const BorderRadius.all(Radius.circular(4)));
    expect(look.maximumSize, const Size(200, 60));
    expect(look.fixedSize, const Size(120, 40));
    expect(look.alignment, AlignmentDirectional.centerStart);
    expect(look.mouseCursor, SystemMouseCursors.click);
    expect(look.depth, 1);
    expect(look.shadows, _shadow);
    expect(look.tapTargetSize, Size.zero);
    expect(look.backgroundBuilder, same(_under));
    expect(look.foregroundBuilder, same(_over));
    const empty = RawStyleOf([RawStyle()], none);
    expect([
      empty.iconColor,
      empty.borderRadius,
      empty.alignment,
      empty.mouseCursor,
      empty.depth,
      empty.shadows,
      empty.tapTargetSize,
      empty.backgroundBuilder,
    ], everyElement(isNull));
  });

  test('layered falls through state by state; slots that hold for every '
      'state take the first given', () {
    final instance = RawStyle(
      depth: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed) ? 0 : null,
      ),
      alignment: Alignment.center,
    );
    final layered = RawStyle.layered([instance, _full()]);
    expect(layered.depth!.resolve(pressed), 0);
    expect(layered.depth!.resolve(none), 1, reason: 'from the theme');
    expect(layered.alignment, Alignment.center);
    expect(layered.tapTargetSize, Size.zero);
    expect(layered.foregroundBuilder, same(_over));
  });

  test('merge keeps a slot whole; copyWith changes the named ones', () {
    const own = RawStyle(depth: WidgetStatePropertyAll(2));
    final merged = own.merge(_full());
    expect(merged.depth!.resolve(none), 2);
    expect(merged.shadows!.resolve(none), _shadow);
    expect(merged.tapTargetSize, Size.zero);
    final copied = _full().copyWith(
      tapTargetSize: const Size(48, 48),
      alignment: Alignment.bottomRight,
    );
    expect(copied.tapTargetSize, const Size(48, 48));
    expect(copied.alignment, Alignment.bottomRight);
    expect(copied.iconColor!.resolve(none), _red);
  });

  test('lerp blends radii, sizes, alignment, depth and shadows; snaps '
      'cursors and builders at the middle', () {
    final a = _full();
    const b = RawStyle(
      iconColor: WidgetStatePropertyAll(_blue),
      borderRadius: WidgetStatePropertyAll(
        BorderRadius.all(Radius.circular(12)),
      ),
      fixedSize: WidgetStatePropertyAll(Size(160, 60)),
      alignment: AlignmentDirectional.centerEnd,
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.basic),
      depth: WidgetStatePropertyAll(0),
      shadows: WidgetStatePropertyAll([]),
      tapTargetSize: Size(48, 48),
    );
    final mid = RawStyle.lerp(a, b, .5)!;
    expect(
      mid.borderRadius!.resolve(none),
      const BorderRadius.all(Radius.circular(8)),
    );
    expect(mid.fixedSize!.resolve(none), const Size(140, 50));
    expect(mid.alignment, AlignmentDirectional.center);
    expect(mid.depth!.resolve(none), .5);
    expect(mid.shadows!.resolve(none)!.single.blurRadius, 2);
    expect(mid.tapTargetSize, const Size(24, 24));
    expect(
      RawStyle.lerp(a, b, .4)!.mouseCursor!.resolve(none),
      SystemMouseCursors.click,
    );
    expect(
      RawStyle.lerp(a, b, .6)!.mouseCursor!.resolve(none),
      SystemMouseCursors.basic,
    );
    expect(RawStyle.lerp(a, b, .4)!.foregroundBuilder, same(_over));
    expect(RawStyle.lerp(a, b, .6)!.foregroundBuilder, isNull);
    expect(mid.iconColor!.resolve(none), Color.lerp(_red, _blue, .5));
  });

  test('equality, isEmpty and diagnostics cover the new slots', () {
    const a = RawStyle(tapTargetSize: Size.zero);
    const b = RawStyle(tapTargetSize: Size.zero);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const RawStyle()));
    expect(a.isEmpty, isFalse);
    expect(const RawStyle().isEmpty, isTrue);
    expect(const RawStyle(alignment: Alignment.center).isEmpty, isFalse);
    final builder = DiagnosticPropertiesBuilder();
    _full().debugFillProperties(builder);
    final shown = builder.properties
        .where((p) => !p.isFiltered(DiagnosticLevel.info))
        .map((p) => p.name)
        .toSet();
    expect(
      shown,
      containsAll([
        'iconColor',
        'borderRadius',
        'maximumSize',
        'fixedSize',
        'alignment',
        'mouseCursor',
        'depth',
        'shadows',
        'tapTargetSize',
        'backgroundBuilder',
        'foregroundBuilder',
      ]),
    );
  });

  test('freeze holds every new slot at its states', () {
    final style = RawStyle(
      depth: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed) ? 0 : 1,
      ),
      alignment: Alignment.topLeft,
      tapTargetSize: Size.zero,
      foregroundBuilder: _over,
    );
    final frozen = RawStyleOf([style], pressed).freeze();
    expect(frozen.depth!.resolve(none), 0);
    expect(frozen.alignment, Alignment.topLeft);
    expect(frozen.tapTargetSize, Size.zero);
    expect(frozen.foregroundBuilder, same(_over));
  });

  group('RawStyle.from', () {
    test('each colour as given at rest; the state layer washes the ink over '
        'the face, pressed first', () {
      final style = RawStyle.from(
        backgroundColor: _blue,
        foregroundColor: _red,
        sideColor: _red,
      );
      expect(style.backgroundColor!.resolve(none), _blue);
      expect(style.backgroundColor!.resolve(pressed), _blue);
      expect(style.foregroundColor!.resolve(none), _red);
      expect(style.overlayColor!.resolve(none), isNull);
      expect(style.overlayColor!.resolve(hovered)!.a, closeTo(.08, 1e-6));
      expect(
        style.overlayColor!.resolve({WidgetState.focused})!.a,
        closeTo(.10, 1e-6),
      );
      expect(
        style.overlayColor!.resolve({
          WidgetState.pressed,
          WidgetState.hovered,
        })!.a,
        closeTo(.10, 1e-6),
      );
      expect(style.backgroundColor!.resolve(disabled)!.a, closeTo(.12, 1e-6));
      expect(style.foregroundColor!.resolve(disabled)!.a, closeTo(.38, 1e-6));
      expect(style.sideColor!.resolve(disabled)!.a, closeTo(.38, 1e-6));
      expect(style.overlayColor!.resolve(disabled), isNull);
    });

    test('explicit disabled colours win; a colour left null leaves its slot '
        'null', () {
      const grey = Color(0xFF888888);
      final style = RawStyle.from(
        backgroundColor: _blue,
        disabledBackgroundColor: grey,
        disabledForegroundColor: grey,
      );
      expect(style.backgroundColor!.resolve(disabled), grey);
      expect(style.foregroundColor!.resolve(none), isNull);
      expect(style.foregroundColor!.resolve(disabled), grey);
      expect(style.sideColor, isNull);
      expect(style.overlayColor, isNull);
      expect(RawStyle.from().isEmpty, isTrue);
    });

    test('tone steps move the face itself toward its ink, the largest step '
        'of its states', () {
      const tones = RawStateTones.tone();
      final style = RawStyle.from(backgroundColor: _blue, tones: tones);
      final rest = _tone(style.backgroundColor!.resolve(none)!);
      final hover = _tone(style.backgroundColor!.resolve(hovered)!);
      final press = _tone(
        style.backgroundColor!.resolve({
          WidgetState.pressed,
          WidgetState.hovered,
        })!,
      );
      expect(hover - rest, closeTo(4, .6), reason: 'a dark face lightens');
      expect(press - rest, closeTo(8, .6));
      final light = const RawStateTones.tone(hovered: 5)
          .fill(const Color(0xFFF0F0F0), hovered);
      expect(
        _tone(const Color(0xFFF0F0F0)) - _tone(light),
        closeTo(5, .6),
        reason: 'a light face darkens',
      );
      expect(
        style.overlayColor,
        isNull,
        reason: 'no wash: a foreground is needed',
      );
      expect(tones.overlay(_red, pressed), isNull);
      expect(
        const RawStateTones.tone(),
        const RawStateTones.tone(),
        reason: 'tones compare by value',
      );
    });

    test('a look subclasses the tones for its own rule', () {
      final style = RawStyle.from(backgroundColor: _blue, tones: const _Lift());
      expect(style.backgroundColor!.resolve(hovered), const Color(0xFFFFFFFF));
      expect(style.backgroundColor!.resolve(none), _blue);
    });

    test('cursors by state; every other value for every state', () {
      final style = RawStyle.from(
        enabledMouseCursor: SystemMouseCursors.click,
        disabledMouseCursor: SystemMouseCursors.forbidden,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        fixedSize: const Size(100, 40),
        alignment: Alignment.centerLeft,
        depth: .5,
        shadows: _shadow,
        tapTargetSize: Size.zero,
        padding: const EdgeInsets.all(8),
      );
      expect(style.mouseCursor!.resolve(none), SystemMouseCursors.click);
      expect(
        style.mouseCursor!.resolve(disabled),
        SystemMouseCursors.forbidden,
      );
      expect(
        style.borderRadius!.resolve(pressed),
        const BorderRadius.all(Radius.circular(10)),
      );
      expect(style.fixedSize!.resolve(disabled), const Size(100, 40));
      expect(style.alignment, Alignment.centerLeft);
      expect(style.depth!.resolve(hovered), .5);
      expect(style.shadows!.resolve(none), _shadow);
      expect(style.tapTargetSize, Size.zero);
      expect(style.padding!.resolve(none), const EdgeInsets.all(8));
    });
  });
}

// A look's own tone rule: a light lift on hover.
class _Lift extends RawStateTones {
  const _Lift();

  @override
  Color fill(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ? const Color(0xFFFFFFFF) : base;

  @override
  Color foreground(Color base, Set<WidgetState> states) => base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}
