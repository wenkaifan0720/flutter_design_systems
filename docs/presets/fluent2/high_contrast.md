# High contrast, a preset of Fluent

For people with low vision: white lines and words on black, bright blue for what is chosen, yellow links and no shadow.

- Design system: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md)
- After: [Fluent’s high-contrast theme](https://github.com/microsoft/fluentui), MIT
- Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`

## Its code

It runs as it is; in an app of your own, give the same settings to `Fluent2App`.

```dart
// High contrast, a preset of Fluent after Fluent’s high-contrast theme (MIT).
// Add the package first: flutter pub add fluent2_design_ui
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Fluent2ThemeData themeFor(Brightness brightness) =>
    highContrastTheme(brightness);

void main() => runApp(
  Fluent2App(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

const _bright = Color(0xFF1AEBFF);

const _link = Color(0xFFFFFF00);

const _off = Color(0xFF3FF23F);

const _pointed = Color(0xFF00363C), _chosen = Color(0xFF00545E);

/// High contrast, the same in both brightnesses.
Fluent2ThemeData highContrastTheme([Brightness? _]) {
  final base = Fluent2ThemeData.lapis(Brightness.dark);
  return base.copyWith(
    colors: Fluent2Colors.fromMap({
      for (final MapEntry(key: token, value: own)
          in base.colors.toMap().entries)
        token: _tokens[token] ?? _colorOf(token) ?? own,
    }),
    background: _black,
    shadows: Fluent2Shadows.flat,
    brandShadows: Fluent2Shadows.flat,
    solidAcrylic: true,
    acrylic: base.acrylic.copyWith(fallback: _black),
    components: Fluent2ComponentThemes(
      badge: const Fluent2Style(
        backgroundColor: WidgetStatePropertyAll(_white),
        foregroundColor: WidgetStatePropertyAll(_black),
      ),
      // A sheet stands on black like its page, so a line says where it begins.
      bottomSheet: const Fluent2Style(
        sideColor: WidgetStatePropertyAll(_white),
      ),
      listItem: Fluent2Style(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? _bright : null,
        ),
      ),
    ),
  );
}

/// The colour of a token by its name: what it colours, and whether that is
/// under the pointer, pressed or chosen. Null for a shadow.
Color? _colorOf(String token) {
  bool has(String part) => token.contains(part);
  final pointed = has('Hover') || has('Pressed');
  final chosen = has('Selected') || has('Active') || has('compound');
  if (has('Shadow') || has('Overlay')) return null;
  if (has('Link')) return _link;
  if (has('Background')) {
    if (has('compound')) return _bright;
    return pointed
        ? _pointed
        : chosen
        ? _chosen
        : _black;
  }
  if (has('Disabled')) return _off;
  return pointed || chosen ? _bright : _white;
}

/// The tokens that don't go by their names.
const _tokens = {
  // See-through, so a line behind a tab goes on under it.
  'transparentBackground': Color(0x00000000),
  // The main button is white with black words, and bright under the pointer.
  'brandBackground': _white,
  'brandBackgroundHover': _bright,
  'brandBackgroundPressed': _bright,
  'brandBackgroundSelected': _bright,
  'neutralForegroundOnBrand': _black,
  'brandBackgroundInverted': _white,
  'brandForegroundOnLight': _black,
  'neutralForegroundInverted': _black,
  'neutralForeground1Static': _black,
  'neutralBackgroundDisabled2': _off,
  // A state's fill, with black words on it.
  'statusSuccessBackground3': _white,
  'statusWarningBackground3': _white,
  'statusDangerBackground3': _white,
  'neutralStrokeOnBrand': _black,
  'strokeFocus1': _black,
  'strokeFocus2': _bright,
};
```
