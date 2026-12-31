# Ocean Drive, a preset of Art Deco

Like the hotels at Miami Beach: pastel colours in light mode and neon lines in dark mode.

- Design system: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md)
- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`

## What it changes

- Corner size: 12 px → 18 px
- Heading typeface: Marcellus → Poiret One
- Frame: Ribbed → Three strips
- Line width: 1 px → 2 px
- Polish: 100% → 0%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `LacquerApp` the settings that `main` gives it.

```dart
// Ocean Drive, a preset of Art Deco.
// Add the package first: flutter pub add lacquer_ui
// It sets its titles and figures in Poiret One: https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PoiretOne.ttf
import 'package:lacquer_ui/lacquer_ui.dart';

LacquerThemeData themeFor(Brightness brightness) => oceanDrive(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// The hotels along the beach, each with its own paint in light mode and its own
/// neon in dark mode.
enum OceanDrive {
  /// Aqua walls and flamingo awnings; orange neon with aqua signs.
  flamingo(
    label: 'Flamingo',
    wall: Color(0xFFCBE7E3),
    awning: Color(0xFFF9CDC3),
    strips: Color(0xFF2B7F90),
    signs: Color(0xFF17606E),
    paint: Color(0xFFF28F78),
    onPaint: Color(0xFF35150D),
    street: Color(0xFF0D0710),
    tube: Color(0xFFFF6A3D),
    secondTube: Color(0xFF7FE3DD),
    plate: Color(0xFFB8321A),
  ),

  /// Sky blue walls and lemon awnings; pink neon with yellow signs.
  lemon(
    label: 'Lemon',
    wall: Color(0xFFCFE1F1),
    awning: Color(0xFFFBE9A6),
    strips: Color(0xFF3D6CA6),
    signs: Color(0xFF2A5189),
    paint: Color(0xFFF6C64B),
    onPaint: Color(0xFF33270A),
    street: Color(0xFF0E060E),
    tube: Color(0xFFFF5CA2),
    secondTube: Color(0xFFFFD96B),
    plate: Color(0xFFA5215F),
  ),

  /// Mint walls and lilac awnings; blue neon with pink signs.
  lilac(
    label: 'Lilac',
    wall: Color(0xFFD2ECD9),
    awning: Color(0xFFDFD0F2),
    strips: Color(0xFF6B59A6),
    signs: Color(0xFF503F8C),
    paint: Color(0xFFBA9DE3),
    onPaint: Color(0xFF24143F),
    street: Color(0xFF060810),
    tube: Color(0xFF4AC6FF),
    secondTube: Color(0xFFFF9BCB),
    plate: Color(0xFF17598A),
  );

  const OceanDrive({
    required this.label,
    required this.wall,
    required this.awning,
    required this.strips,
    required this.signs,
    required this.paint,
    required this.onPaint,
    required this.street,
    required this.tube,
    required this.secondTube,
    required this.plate,
  });

  /// Its name as a person reads it.
  final String label;

  /// In light mode: the page, the bars, the lines round every panel, small
  /// headings, and the main button with its words.
  final Color wall, awning, strips, signs, paint, onPaint;

  /// In dark mode: the page, the lines round every panel, small headings, and
  /// what is chosen.
  final Color street, tube, secondTube, plate;
}

/// Ocean Drive: the hotels at the beach of Miami. In light mode three pastels,
/// painted walls, cream panels and awnings, with three strips round every panel;
/// in dark mode the stepped outline is a neon tube that lights the wall round
/// it, and the small signs have another gas. Titles and figures in Poiret One,
/// deep steps at the corners, buttons with round ends.
LacquerThemeData oceanDrive(
  Brightness brightness, [
  OceanDrive hotel = OceanDrive.flamingo,
]) {
  final night = brightness == Brightness.dark;
  final own = LacquerThemeData.of(brightness).colors;
  // The street with some light from the tube on it.
  Color lit(double share) => Color.lerp(hotel.street, hotel.tube, share)!;
  final colors = night
      ? own.copyWith(
          background: hotel.street,
          surface: lit(0.04),
          raised: lit(0.08),
          sunk: Color.lerp(hotel.street, const Color(0xFF000000), 0.4),
          line: lit(0.17),
          lineStrong: Color.lerp(lit(0.4), const Color(0xFFFFFFFF), 0.25),
          text: const Color(0xFFFFF1EA),
          textMuted: const Color(0xFFCBB6B8),
          textDisabled: const Color(0xFF7E707A),
          textOutsideMonth: const Color(0xFF8D7F89),
          disabled: lit(0.13),
          accent: hotel.secondTube,
          metal: hotel.tube,
          onMetal: hotel.street,
          lacquer: hotel.plate,
          shagreen: hotel.tube,
          onLacquer: const Color(0xFFFFF6F2),
          lineOnLacquer: Color.lerp(hotel.tube, const Color(0xFFFFFFFF), 0.5),
          ebony: lit(0.08),
        )
      : own.copyWith(
          background: hotel.wall,
          surface: const Color(0xFFFFF6E6),
          raised: const Color(0xFFFFFBF2),
          sunk: Color.lerp(hotel.wall, const Color(0xFFFFFFFF), 0.72),
          line: const Color(0xFFE0D3BC),
          lineStrong: Color.lerp(hotel.strips, const Color(0xFF7D8B92), 0.5),
          text: const Color(0xFF1F2B36),
          textMuted: const Color(0xFF4A5B68),
          textDisabled: const Color(0xFF8A979C),
          textOutsideMonth: const Color(0xFF7D8B92),
          disabled: const Color(0xFFE6E2D6),
          accent: hotel.signs,
          metal: hotel.strips,
          onMetal: const Color(0xFFFFFDF8),
          lacquer: hotel.paint,
          shagreen: hotel.strips,
          focusOverlay: hotel.strips,
          onLacquer: hotel.onPaint,
          lineOnLacquer: Color.lerp(hotel.paint, hotel.onPaint, 0.65),
          eggshell: const Color(0xFFFFF6E6),
          ebony: Color.lerp(hotel.signs, const Color(0xFF000000), 0.35),
        );
  final bar = LacquerStyle(
    backgroundColor: WidgetStatePropertyAll(
      night ? colors.surface : hotel.awning,
    ),
  );
  const round = LacquerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
  );
  // Poiret One has one thin weight, which reads from a size of 24 on. What is
  // smaller, a panel's heading, is set in Jost like the words.
  final signs = LacquerTextTheme.from(
    colors,
    display: const RawTypeface(family: 'Poiret One', capHeight: 0.75),
  );
  return LacquerThemeData(
    colors: colors,
    textTheme: signs.copyWith(
      title: signs.title.copyWith(fontSize: 24),
      heading: signs.body.copyWith(
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w500,
      ),
    ),
    shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 1,
        small: 2,
        medium: 18,
        large: 24,
        extraLarge: 28,
      ),
      stroke: night ? 1.5 : 2,
    ),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.custom(_Strips()),
      trim: LacquerTrim.none,
      grain: LacquerGrain.none,
      polish: 0,
    ),
  ).copyWith(
    // The tube lights the wall round a card; in light mode the sun lays a soft
    // shade.
    cardStyle: LacquerStyle(
      shadows: WidgetStatePropertyAll([
        night
            ? BoxShadow(
                color: hotel.tube.withValues(alpha: 0.38),
                blurRadius: 18,
              )
            : BoxShadow(
                color: hotel.strips.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
      ]),
    ),
    appBarStyle: bar,
    navigationStyle: bar,
    buttonStyle: round,
    primaryButtonStyle: round,
    iconButtonStyle: round,
    chipStyle: round,
    avatarStyle: LacquerStyle(
      backgroundColor: WidgetStatePropertyAll(
        night ? colors.raised : colors.metal,
      ),
      foregroundColor: WidgetStatePropertyAll(
        night ? colors.accent : colors.onMetal,
      ),
    ),
  );
}

class _Strips extends LacquerFramePainter {
  const _Strips();

  @override
  Path keystone(double x, double top, double bottom) => Path()
    ..addOval(
      Rect.fromCircle(
        center: Offset(x, (top + bottom) / 2),
        radius: (bottom - top) / 2,
      ),
    );

  @override
  Path run(double from, double to, double top, double bottom) => Path()
    ..moveTo(from, (top + bottom) / 2)
    ..lineTo(to, (top + bottom) / 2);
}
```
