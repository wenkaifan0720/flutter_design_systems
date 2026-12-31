# Paper cut, a preset of Claymorphism

Like layers of card: thin shapes with sharp dark shadows, light from above, small corners and a thin line around everything.

- Design system: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md)
- Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`

## What it changes

- Corner radius: 9 px → 6 px
- Puffiness: 100% → 40%
- Shadow: 100% → 160%
- Surface: Satin → Matte
- Pressed: Sinks → Stays
- Light from: The corner → The top

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `ClayApp` the settings that `main` gives it.

```dart
// Paper cut, a preset of Claymorphism.
// Add the package first: flutter pub add clay_ui
import 'package:clay_ui/clay_ui.dart';

ClayThemeData themeFor(Brightness brightness) =>
    paperStyle(paperColors(brightness));

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Paper cut: a thin relief with crisp dark shadows and light from the top,
/// small even corners, a hairline round every piece in the ground's shade,
/// and keys that stay put when pressed.
ClayThemeData paperStyle(ClayColors colors) {
  const own = ClayThemeData.defaultShapeScheme;
  final night = colors.brightness == Brightness.dark;
  return ClayThemeData(
    colors: colors,
    shapeScheme: own.copyWith(
      depth: 0.4,
      corners: own.corners.copyWith(
        extraSmall: 4,
        small: 6,
        medium: 6,
        large: 8,
        extraLarge: 10,
        fullMaxRadius: 10,
      ),
    ),
    light: ClayLight.top,
    sheen: ClaySheen.matte,
    shadowTint: ClayShadowTint.color(
      Color.lerp(colors.backgroundShade, const Color(0xFF000000), 0.4)!,
    ),
    relief: const ClayRelief(softness: 0.45, shadow: 1.6),
    press: ClayPress.none,
    edge: BorderSide(
      color: colors.backgroundShade.withValues(alpha: night ? 0.5 : 0.25),
    ),
  );
}

/// Paper cut's colours: a teal key, white card on a cream paper ground.
ClayColors paperColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF4FC3B5) : const Color(0xFF1F8A7E),
    brightness: brightness,
  ).colors.copyWith(
    background: night ? const Color(0xFF1F1C17) : const Color(0xFFF4EEE1),
    backgroundShade: night ? const Color(0xFF060504) : const Color(0xFF4A4234),
    clay: night ? const Color(0xFF2D2922) : const Color(0xFFFFFEFA),
    clayShade: night ? const Color(0xFF0A0907) : const Color(0xFF5E5546),
    well: night ? const Color(0xFF18160F) : const Color(0xFFEAE2D1),
    text: night ? const Color(0xFFF4F0E8) : const Color(0xFF29251E),
    textSecondary: night ? const Color(0xFFBDB6A8) : const Color(0xFF5E574B),
  );
}
```
