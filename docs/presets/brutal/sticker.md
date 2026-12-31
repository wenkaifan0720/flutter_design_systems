# Pop sticker, a preset of Brutalism

Round corners, buttons and chips with round ends, a heavy hatched shadow, and buttons that rise when pressed.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## What it changes

- Corner radius: square → 16 px
- Shadow: 4 px → 6 px
- Shadow fill: solid → hatched
- Pressed: sinks → lifts
- Lettering: capitals → as written

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `BrutalApp` the settings that `main` gives it.

```dart
// Pop sticker, a preset of Brutalism.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    stickerStyle(stickerColors(brightness));

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Pop sticker: 16 px corners and pill buttons and chips, a heavy hatched
/// shadow, controls that lift as they are pressed, words as written.
BrutalThemeData stickerStyle(BrutalColors colors) {
  const pill = BrutalStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  );
  return BrutalThemeData(
    colors: colors,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: const BrutalShadow(
      offset: Offset(6, 6),
      fill: BrutalShadowFill.hatched,
      weight: 3,
    ),
    press: BrutalPress.lift,
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    chipStyle: pill,
  );
}

/// Pop sticker's colours: a magenta signal, pink and yellow blocks.
BrutalColors stickerColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFD6246E),
          onSignal: const Color(0xFFFFFFFF),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFFFF9AD5),
          pink: const Color(0xFFFFC94D),
          violet: const Color(0xFFFFB3E0),
        );
```
