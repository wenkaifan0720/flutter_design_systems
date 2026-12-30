# Grand piano, a preset of Gloss

A concert grand: black lacquer and ivory keys, a narrow light on tight corners, brass, and red felt for what deletes.

- Design system: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md)
- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`

## What it changes

- Corners: 16 px → 4 px
- Glaze: glossy → lacquer

## Its code

It runs as it is; in an app of your own, give the same settings to `GlossApp`.

```dart
// Grand piano, a preset of Gloss.
// Add the package first: flutter pub add gloss_ui
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;

void main() => runApp(
  GlossApp(
    theme: grandPiano(Brightness.light),
    darkTheme: grandPiano(Brightness.dark),
    home: const Home(),
  ),
);

/// The bars have a theme of their own, the page the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = GlossTheme.of(context);
    final bars = grandPianoCase(page);
    return GlossTheme(
      data: bars,
      child: GlossAppShell(
        destinations: const [
          GlossDestination(
            icon: Icon(LucideIcons.calendar),
            label: Text('Today'),
          ),
          GlossDestination(
            icon: Icon(LucideIcons.folder),
            label: Text('Projects'),
          ),
        ],
        branches: [
          for (final (title, words) in const [
            ('Today', 'Good morning, Maya'),
            ('Projects', 'Field guide'),
          ])
            (context) => GlossTheme(
              data: page,
              child: GlossScreen(
                topBar: GlossTheme(
                  data: bars,
                  child: GlossTopBar(title: Text(title)),
                ),
                body: Text(words),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grand piano in light or dark mode.
///
/// Its bars are the case the keys lie in, black in light mode too: wrap them in a
/// [GlossTheme] with [grandPianoCase].
GlossThemeData grandPiano(Brightness brightness) => GlossThemeData(
  colors: grandPianoColors(brightness),
  glaze: const GlossGlaze(strength: 1.2, highlight: .22),
  shapeScheme: GlossThemeData.defaultShapeScheme.copyWith(
    corners: GlossThemeData.defaultShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 3,
      medium: 4,
      large: 4,
      extraLarge: 4,
    ),
  ),
  buttonStyle: _key,
  filledButtonStyle: _key,
  iconButtonStyle: _key,
  searchFieldStyle: _key,
  segmentedButtonStyle: GlossSegmentedButton.styleFrom(corners: _square),
  // A count is brass, so that red is left to what is late or deletes.
  badgeStyle: GlossBadge.styleFrom(
    fill: const Color(0xFFD6AE58),
    foreground: const Color(0xFF17140E),
  ),
);

/// The theme of a bar in [page], one of [grandPiano]'s: black lacquer.
GlossThemeData grandPianoCase(GlossThemeData page) =>
    grandPiano(Brightness.dark).copyWith(density: page.density);

const _square = RawCorners.all(RawCorner.medium);

final _key = GlossButton.styleFrom(corners: _square);

/// Its colours. Gloss calls the material of the main key jade and that of the
/// others pearl: here they are lacquer and ivory, in dark mode the other way
/// round.
GlossColors grandPianoColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const GlossColors.dark().copyWith(
        page: const Color(0xFF111113),
        barTop: const Color(0xFF2B2B2F),
        barMiddle: const Color(0xFF1B1B1E),
        barBottom: const Color(0xFF0C0C0E),
        barEdge: const Color(0xFF000000),
        well: const Color(0xFF0A0A0B),
        hairline: const Color(0xFF2E2D2C),
        lip: const Color(0x26FFFFFF),
        pearlTop: const Color(0xFF29292D),
        pearlBottom: const Color(0xFF0E0E10),
        pearlEdge: const Color(0xFF000000),
        jadeTop: const Color(0xFFFFFDF5),
        jade: const Color(0xFFF3ECDB),
        jadeBottom: const Color(0xFFDDD3BC),
        jadeEdge: const Color(0xFF8A7F68),
        jadeGlow: const Color(0x00FFFFFF),
        onJade: const Color(0xFF17140E),
        jadeText: const Color(0xFFDDBB72),
        text: const Color(0xFFF6F1E4),
        textSecondary: const Color(0xFFBFB7A5),
        textDisabled: const Color(0xFF736E63),
        dangerTop: const Color(0xFFB03A43),
        dangerFill: const Color(0xFF8E1B26),
        dangerBottom: const Color(0xFF6B0F19),
        focus: const Color(0xFFF3ECDB),
      )
    : const GlossColors.light().copyWith(
        page: const Color(0xFFF6F1E4),
        barTop: const Color(0xFFFCF9F0),
        barMiddle: const Color(0xFFF6F1E4),
        barBottom: const Color(0xFFEDE5D2),
        barEdge: const Color(0xFFB5A98F),
        well: const Color(0xFFECE5D3),
        wellShade: const Color(0x40302412),
        hairline: const Color(0xFFD8CEB7),
        pearlTop: const Color(0xFFFFFEFA),
        pearlBottom: const Color(0xFFEAE2CF),
        pearlEdge: const Color(0x70493C22),
        jadeTop: const Color(0xFF4E4B47),
        jade: const Color(0xFF1C1B1A),
        jadeBottom: const Color(0xFF070606),
        jadeEdge: const Color(0xFF000000),
        jadeGlow: const Color(0x00FFFFFF),
        onJade: const Color(0xFFFFFBF0),
        jadeText: const Color(0xFF6F5115),
        text: const Color(0xFF1B1814),
        textSecondary: const Color(0xFF5C5344),
        textDisabled: const Color(0xFF9B917D),
        danger: const Color(0xFF8E1B26),
        dangerTop: const Color(0xFFB03A43),
        dangerFill: const Color(0xFF8E1B26),
        dangerBottom: const Color(0xFF6B0F19),
        dangerEdge: const Color(0xFF4A0710),
        focus: const Color(0xFF1C1B1A),
        shadow: const Color(0xFF2B2110),
      );
```
