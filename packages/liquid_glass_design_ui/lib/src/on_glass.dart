import 'dart:async' show scheduleMicrotask;

import 'package:flutter/widgets.dart';

import 'tones.dart';

/// Marks what lies on a column of glass, a sidebar's or an inspector's, so that the parts on it take Apple's fills for glass in place of the
/// page's: a [GlassListSection]-style card is a shade of the glass under it rather than white or black, and its separators and a switch's track
/// when off are darker with it.
class OnGlass extends InheritedWidget {
  /// Marks [child] as lying on glass.
  const OnGlass({super.key, required super.child});

  /// Whether [context] lies on a column of glass.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnGlass>() != null;

  /// The fill of a card on glass.
  //
  // Apple's inspector (its glass 230, 234, 238 over white, about 139, 154, 143 over the photograph, 124, 129, 131 in the dark over
  // white, 33, 47, 34 over the dark photograph) takes a card 15 levels darker than the glass in the light, 36 with more contrast, and 15 lighter
  // in the dark, whatever is under it. A share of black or white can only take a share of the level, so these are the shares that keep the card
  // on a white page within a level of Apple's and on the photograph within ten. With more contrast in the dark: not measured, as in the light.
  static const card = Tones(
    Color(0x12000000),
    Color(0x13FFFFFF),
    Color(0x28000000),
    Color(0x26FFFFFF),
  );

  /// The separators of a card on glass.
  //
  // The card's separators: 21 levels darker than the card in the light (20 with more contrast), 11 to 31 lighter in the dark.
  static const rule = Tones(
    Color(0x19000000),
    Color(0x1CFFFFFF),
    Color(0x1A000000),
    Color(0x24FFFFFF),
  );

  /// A switch's track when off, on glass.
  //
  // A switch's track when off: 77 levels darker than the card in the light (mid-grey on a white page, near-black on the photograph), 107 with
  // more contrast, 51 lighter in the dark.
  static const offTrack = Tones(
    Color(0x66000000),
    Color(0x45FFFFFF),
    Color(0x8A000000),
    Color(0x66FFFFFF),
  );

  @override
  bool updateShouldNotify(OnGlass old) => false;
}

/// How much of a grouped sheet's page colour shows under its content, and whether it is coming or there.
class SheetGround extends ChangeNotifier {
  /// How much shows, 0 to 1.
  double get x => _x;
  double _x = 0;

  /// Whether it is there or on its way there; false as soon as it starts to go.
  bool get shown => _shown;
  bool _shown = false;

  /// Tells what listens when either changes: at once, or, [inLayout], when nothing can be built again in this frame, right after it.
  void set(double x, bool shown, {bool inLayout = false}) {
    if (x == _x && shown == _shown) return;
    _x = x;
    _shown = shown;
    inLayout
        ? scheduleMicrotask(() => _alive ? notifyListeners() : null)
        : notifyListeners();
  }

  bool _alive = true;

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }
}

/// Marks what lies on a sheet, which iOS raises: a [GlassListSection]-style card there is a step lighter in the dark than on the page, so that
/// it stands out from the sheet where that is opaque. On a grouped sheet short of its full height, where the sheet is glass, a card is a tint
/// over the glass instead, the page showing through it, and turns into the opaque card as the grouped page colour comes ([ground]).
//
// On a large sheet: 44, 44, 46 on the sheet's 28, 28, 30; white on the grouped 242, 242, 247 in the light, as on the page. On a
// medium one: 203 on the glass's 226 in the light (black at .10), 72, 72, 74 on 47, 47, 49 in the dark (white at .12); it turns as the ground
// does: at once on the way up, fading with it on the way down.
class OnSheet extends InheritedNotifier<SheetGround> {
  /// Marks [child] as lying on a sheet that turns opaque with [ground], in the grouped page colour where it is [grouped].
  const OnSheet({
    super.key,
    required SheetGround ground,
    required this.grouped,
    required super.child,
  }) : super(notifier: ground);

  /// Whether the sheet is in the grouped page colour where it is opaque.
  final bool grouped;

  /// Whether [context] lies on a sheet.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnSheet>() != null;

  /// The grouped page colour under [context]'s sheet; null off a sheet, or on one without it.
  static SheetGround? groundOf(BuildContext context) {
    final sheet = context.dependOnInheritedWidgetOfExactType<OnSheet>();
    return sheet != null && sheet.grouped ? sheet.notifier : null;
  }

  /// Whether [context] lies on a sheet that is opaque, or turning so: at its full height it is no glass any more.
  static bool opaqueOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnSheet>()?.notifier?.shown ??
      false;

  @override
  bool updateShouldNotify(OnSheet old) =>
      super.updateShouldNotify(old) || old.grouped != grouped;

  /// The fill of a card on a sheet. With more contrast: not measured, as in the light.
  static const card = Tones(
    Color(0xFFFFFFFF),
    Color(0xFF2C2C2E),
    Color(0xFFFFFFFF),
    Color(0xFF2C2C2E),
  );

  /// The fill of a card on a grouped sheet's glass. With more contrast: not measured, as in the light.
  static const tint = Tones(
    Color(0x1A000000),
    Color(0x1FFFFFFF),
    Color(0x1A000000),
    Color(0x1FFFFFFF),
  );

  /// The separators of a card on a grouped sheet's glass. With more contrast: not measured, as without.
  //
  // A step darker than the card by day and lighter by night: 193 on its 214, and 89.5 on its 61.
  static const rule = Tones(
    Color(0x19000000),
    Color(0x25FFFFFF),
    Color(0x19000000),
    Color(0x25FFFFFF),
  );

  /// The fill of a card on [context]'s sheet: the tint over the glass, and the opaque card over it as far as the grouped colour has come;
  /// mixed as one laid over the other, so that it never darkens on the way.
  static Color cardOf(BuildContext context, double dark, double strong) =>
      overGlass(context, tint.at(dark, strong), card.at(dark, strong));

  /// On [context]'s grouped sheet: [glass] where the sheet is glass, and [solid] over it as far as the grouped colour has come, mixed as one
  /// laid over the other, so that it never darkens on the way. Off a sheet, or on one without the grouped colour, [solid].
  static Color overGlass(BuildContext context, Color glass, Color solid) {
    final ground = groundOf(context);
    if (ground == null || ground.x >= 1) return solid;
    final t = ground.x, a = glass.a + (solid.a - glass.a) * t;
    double mix(double from, double to) =>
        (from * glass.a + (to * solid.a - from * glass.a) * t) / a;
    return Color.from(
      alpha: a,
      red: mix(glass.r, solid.r),
      green: mix(glass.g, solid.g),
      blue: mix(glass.b, solid.b),
    );
  }
}
