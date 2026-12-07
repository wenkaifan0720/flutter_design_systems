import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;
import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// The foundations: the three depths, the lamp, the type and the colours.
Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Type and colour',
  sections: const [_Depths(), _OwnCorners(), _Type(), _Colours(), _OwnColour()],
);

class _Depths extends StatelessWidget {
  const _Depths();

  @override
  Widget build(BuildContext context) {
    final theme = context.applianceTheme;
    final c = theme.colors;
    final t = theme.textTheme;
    Widget sample(String name, ApplianceSurfaceDecoration face) => Column(
      children: [
        SizedBox(
          width: 88,
          height: 56,
          child: ApplianceSurface(decoration: face),
        ),
        const SizedBox(height: ApplianceSpacing.small),
        Text(name, style: t.secondary),
      ],
    );
    return KitSection(
      title: 'Three depths, one light',
      note: 'Sunken wells, level faceplates, raised keys; lit from the top.',
      children: [
        KitRow(
          children: [
            sample(
              'Sunken',
              ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell),
            ),
            sample(
              'Level',
              ApplianceSurfaceDecoration.plate(c, radius: theme.radiusPanel),
            ),
            sample(
              'Raised',
              ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey),
            ),
            sample(
              'Latched',
              ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey),
            ),
          ],
        ),
        const KitRow(
          children: [
            ApplianceLamp(lit: true),
            ApplianceLamp(lit: false),
            ApplianceLamp(lit: true, size: 10),
          ],
        ),
      ],
    );
  }
}

class _Type extends StatelessWidget {
  const _Type();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme.textTheme;
    return KitSection(
      title: 'Type',
      note: 'Barlow. Nothing under 11 px; legends in tracked capitals.',
      gap: ApplianceSpacing.small,
      children: [
        Text('Display 30', style: t.display),
        Text('Title 22', style: t.title),
        Text('Heading 17', style: t.heading),
        Text('Body 16: what people read.', style: t.body),
        Text('Secondary 14: a supporting line.', style: t.secondary),
        Text('LEGEND 12', style: t.legend),
        Text('£24.00  £136.50', style: t.figure),
      ],
    );
  }
}

class _Colours extends StatelessWidget {
  const _Colours();

  @override
  Widget build(BuildContext context) {
    final c = context.applianceTheme.colors;
    final t = context.applianceTheme.textTheme;
    Widget chip(String name, Color colour) => SizedBox(
      width: 104,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ApplianceSurface(
              decoration: ApplianceSurfaceDecoration.well(
                c,
                fill: colour,
                radius: 6,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: t.secondary),
        ],
      ),
    );
    return KitSection(
      title: 'Colour',
      children: [
        KitRow(
          children: [
            chip('Housing', c.housingBottom),
            chip('Face', c.surface),
            chip('Well', c.well),
            chip('Key', c.keyBottom),
            chip('Print', c.text),
            chip('Signal', c.signal),
            chip('Display', c.display),
            chip('Danger', c.danger),
          ],
        ),
      ],
    );
  }
}

// Each of Appliance's finishes at the page's brightness: a piece of its
// housing holding a key, a latched key and the signal key, named under it.

/// An app's own colour: a palette of its own beside Appliance's, each the
/// same three keys on its housing.
class _OwnColour extends StatelessWidget {
  const _OwnColour();

  static const _palettes = [
    ApplianceThemeData.defaultPalette,
    RawNamedPalette(
      id: 'sea',
      label: 'Sea',
      swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)],
      darkSwatches: [Color(0xFF1F6FA8), Color(0xFF32373C)],
    ),
    RawNamedPalette(
      id: 'indigo',
      label: 'Indigo',
      swatches: [Color(0xFF4B4FA8), Color(0xFFE9E8F6)],
      darkSwatches: [Color(0xFF4B4FA8), Color(0xFF35353E)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final page = context.applianceTheme;
    final brightness = page.colors.brightness;
    Widget key(
      ApplianceSurfaceDecoration face,
      String legend,
      TextStyle style,
    ) => Expanded(
      child: SizedBox(
        height: 32,
        child: ApplianceSurface(
          decoration: face,
          child: Center(
            child: Text(
              legend,
              maxLines: 1,
              style: style.copyWith(color: face.foreground),
            ),
          ),
        ),
      ),
    );
    return KitSection(
      title: 'Your own colour',
      note:
          "Appliance's own palette, warm, and two of an app's own: a "
          'RawNamedPalette whose first swatch is the signal and second the '
          'plastic (ApplianceThemeData.fromPalette).',
      children: [
        KitRow(
          children: [
            for (final palette in _palettes)
              SizedBox(
                width: 180,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ApplianceTheme(
                      data: ApplianceThemeData.fromPalette(palette, brightness),
                      child: Builder(
                        builder: (context) {
                          final theme = context.applianceTheme;
                          final c = theme.colors;
                          final s = theme.textTheme.label.copyWith(
                            fontSize: 13,
                          );
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [c.housingTop, c.housingBottom],
                              ),
                              borderRadius: BorderRadius.circular(
                                theme.radiusKey,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                ApplianceSpacing.small,
                              ),
                              child: Row(
                                children: [
                                  key(
                                    ApplianceSurfaceDecoration.key(
                                      c,
                                      radius: 6,
                                    ),
                                    'Off',
                                    s,
                                  ),
                                  const SizedBox(width: 4),
                                  key(
                                    ApplianceSurfaceDecoration.keyDown(
                                      c,
                                      radius: 6,
                                    ),
                                    'Eco',
                                    s,
                                  ),
                                  const SizedBox(width: 4),
                                  key(
                                    ApplianceSurfaceDecoration(
                                      top: c.signalTop,
                                      bottom: c.signalBottom,
                                      lift: 1,
                                      radius: BorderRadius.circular(6),
                                      foreground: c.onSignal,
                                    ),
                                    'Go',
                                    s,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: ApplianceSpacing.small),
                    Row(
                      spacing: ApplianceSpacing.tight,
                      children: [
                        AppliancePaletteSwatch(palette, size: 20),
                        Text(palette.label, style: page.textTheme.secondary),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A style's own corners on a faceplate and a key, held to Appliance's steps.
class _OwnCorners extends StatelessWidget {
  const _OwnCorners();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme.textTheme;
    return KitSection(
      title: "A part's own corners",
      note:
          "A style's corners name a step per corner, start and end as the part "
          'reads: a faceplate whose top corners are a step rounder over a '
          'tighter foot, and a key with its top pair rounder, each the same '
          'side to side. Appliance holds each to its steps: a moulded corner '
          'is never sharp.',
      children: [
        KitRow(
          children: [
            SizedBox(
              width: 220,
              child: AppliancePanel(
                style: const ApplianceStyle(
                  corners: WidgetStatePropertyAll(
                    RawCorners(
                      topStart: RawCorner.extraLarge,
                      topEnd: RawCorner.extraLarge,
                      bottomStart: RawCorner.extraSmall,
                      bottomEnd: RawCorner.extraSmall,
                    ),
                  ),
                ),
                child: Text('Rounder top, tight foot', style: t.secondary),
              ),
            ),
            ApplianceButton.filled(
              style: const ApplianceStyle(
                corners: WidgetStatePropertyAll(
                  RawCorners(
                    topStart: RawCorner.large,
                    topEnd: RawCorner.large,
                  ),
                ),
              ),
              onPressed: () {},
              child: const Text('Start'),
            ),
          ],
        ),
      ],
    );
  }
}
