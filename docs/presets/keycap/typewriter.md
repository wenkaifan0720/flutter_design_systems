# Typewriter, a preset of Keycap

Round keys and bars of cream enamel in nickel rings on a sand case, a red key.

- Design system: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md)
- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`

## What it changes

- Key tops: hollow → flat
- Light: round the key → off

## Its code

It runs as it is; in an app of your own, give the same settings to `KeycapApp`.

```dart
// Typewriter, a preset of Keycap.
// Add the package first: flutter pub add keycap_ui
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

KeycapThemeData themeFor(Brightness brightness) =>
    typewriterStyle(typewriterPalette(brightness), brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Typewriter: round keys and rimmed bars in a nickel ring, flat printed
/// tops, shallow travel and no backlight. The ring is metal in any palette.
KeycapThemeData typewriterStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  // Every key sits in a nickel ring: metal walls round an enamel top, the
  // back catching the light.
  final ring = night ? const Color(0xFF7E8186) : const Color(0xFFB4B6B9);
  final ringBack = night ? const Color(0xFF9A9DA2) : const Color(0xFFD2D4D7);
  final ringFront = night ? const Color(0xFF5F6267) : const Color(0xFF8F9296);
  KeycapCapColors rimmed(KeycapCapColors cap) =>
      cap.copyWith(wall: ring, back: ringBack, front: ringFront);
  const key = KeycapStyle(shape: WidgetStatePropertyAll(TypewriterKeyBorder()));
  return KeycapThemeData(
    colors: colors.copyWith(
      alpha: rimmed(colors.alpha),
      modifier: rimmed(colors.modifier),
      accent: rimmed(colors.accent),
      danger: rimmed(colors.danger),
    ),
    // The ring as wide all round, shallow, the top flat.
    profile: const KeycapProfile(
      side: 0.08,
      back: 0.08,
      front: 0.1,
      most: (side: 3.5, back: 3.5, front: 4.5),
      dish: KeycapDish.flat,
    ),
    backlight: KeycapBacklight.off,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.round,
        extraSmall: 8,
        small: 10,
        medium: 12,
        large: 16,
        extraLarge: 16,
      ),
    ),
    buttonStyle: key,
    modifierButtonStyle: key,
    accentButtonStyle: key,
    iconButtonStyle: key,
    toggleStyle: key,
    switchStyle: const KeycapStyle(
      shape: WidgetStatePropertyAll(CircleBorder()),
    ),
  );
}

/// Typewriter's cream enamel keys, sepia modifiers and a red key on a sand
/// case.
KeycapColors typewriterPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE5675C) : const Color(0xFFB3261E),
    alpha: const Color(0xFFF3E9D2),
    modifier: const Color(0xFF6B5B4B),
    background: night ? const Color(0xFF2E271D) : const Color(0xFFD5C4A1),
  );
}

/// A typewriter's key: round where the key is about square (an icon, a
/// latch), a bar with rounded ends where it is wider, as for a short word.
class TypewriterKeyBorder extends OutlinedBorder {
  /// A typewriter key whose bars round their ends by [radius].
  const TypewriterKeyBorder({super.side, this.radius = 10});

  /// The bars' corner radius.
  final double radius;

  OutlinedBorder _at(Rect rect) => rect.width <= rect.height * 1.2
      ? CircleBorder(side: side)
      : RoundedRectangleBorder(
          side: side,
          borderRadius: BorderRadius.circular(radius),
        );

  @override
  TypewriterKeyBorder copyWith({BorderSide? side}) =>
      TypewriterKeyBorder(side: side ?? this.side, radius: radius);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _at(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  TypewriterKeyBorder scale(double t) =>
      TypewriterKeyBorder(side: side.scale(t), radius: radius * t);

  @override
  bool operator ==(Object other) =>
      other is TypewriterKeyBorder &&
      other.side == side &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(side, radius);
}
```
