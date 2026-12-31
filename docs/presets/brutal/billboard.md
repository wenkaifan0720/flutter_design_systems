# Billboard, a preset of Brutalism

Louder than the default: wide capital letters, thicker lines and a large striped shadow.

- Design system: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md)
- Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`

## What it changes

- Outline: 2 px → 4 px
- Shadow: 4 px → 10 px
- Shadow fill: Solid → Striped

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `BrutalApp` the settings that `main` gives it.

```dart
// Billboard, a preset of Brutalism.
// Add the package first: flutter pub add brutal_ui
import 'package:brutal_ui/brutal_ui.dart';

BrutalThemeData themeFor(Brightness brightness) =>
    billboardStyle(billboardColors(brightness));

void main() => runApp(
  BrutalApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Billboard: capitals tracked wide, a 4 px rule, a 10 px striped shadow.
/// Give it a poster face of your own through `typeface:`.
BrutalThemeData billboardStyle(BrutalColors colors) {
  final words = BrutalTextTheme.from(colors);
  return BrutalThemeData(
    colors: colors,
    textTheme: words.copyWith(
      headline: words.headline.copyWith(fontSize: 34, letterSpacing: -1),
      title: words.title.copyWith(fontSize: 22),
      label: words.label.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
    borderWidth: 4,
    shadow: const BrutalShadow(
      offset: Offset(10, 10),
      fill: BrutalShadowFill.striped,
    ),
  );
}

/// Billboard's colours: a hot pink signal over yellow, cyan and pink blocks.
BrutalColors billboardColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFFF2E88),
          onSignal: const Color(0xFF000000),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFF3DE0FF),
          pink: const Color(0xFFFF8AD8),
          violet: const Color(0xFFFFB238),
        );
```
