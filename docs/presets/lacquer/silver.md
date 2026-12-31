# Silver, a preset of Art Deco

Silver in place of brass. In light mode the paper is cool and the main button black, and red is only for what stops or deletes.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LacquerApp` the settings that `main` gives it.

```dart
// Silver, a preset of Art Deco.
// Add the package first: flutter pub add lacquer_ui
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) => silver(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Silver: the look's black lacquer with silver laid in for brass, on a
/// neutral black in dark mode. In light mode the page is a cool, pale paper,
/// and the main button and the chosen row are black lacquer, so red is left to
/// what stops or deletes.
LacquerThemeData silver(Brightness brightness) {
  final own = LacquerThemeData.of(brightness).colors;
  return LacquerThemeData(
    colors: brightness == Brightness.dark
        ? own.copyWith(
            background: const Color(0xFF0B0B0C),
            surface: const Color(0xFF131416),
            raised: const Color(0xFF1B1D1F),
            sunk: const Color(0xFF070708),
            line: const Color(0xFF282B2E),
            lineStrong: const Color(0xFF7C838B),
            text: const Color(0xFFECEEF0),
            textMuted: const Color(0xFFA8AEB5),
            textDisabled: const Color(0xFF5A5F65),
            textOutsideMonth: const Color(0xFF696F76),
            disabled: const Color(0xFF212427),
            accent: const Color(0xFFDADEE2),
            metal: const Color(0xFFC3C8CE),
            onMetal: const Color(0xFF101214),
            ebony: const Color(0xFF17191B),
          )
        : own.copyWith(
            background: const Color(0xFFDFE3E7),
            surface: const Color(0xFFEEF1F3),
            raised: const Color(0xFFF8F9FA),
            sunk: const Color(0xFFF6F8F9),
            line: const Color(0xFFC5CBD1),
            lineStrong: const Color(0xFF666D75),
            text: const Color(0xFF121518),
            textMuted: const Color(0xFF464D54),
            textDisabled: const Color(0xFF878E96),
            textOutsideMonth: const Color(0xFF7A828A),
            disabled: const Color(0xFFD2D7DC),
            accent: const Color(0xFF121518),
            metal: const Color(0xFF6E747C),
            onMetal: const Color(0xFFF8F9FA),
            ebony: const Color(0xFF17191B),
            lacquer: const Color(0xFF101214),
            onLacquer: const Color(0xFFF1F4F6),
            lineOnLacquer: const Color(0xFFC3C8CE),
          ),
  );
}
```
