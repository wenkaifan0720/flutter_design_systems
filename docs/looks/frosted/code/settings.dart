import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt;
import 'package:ui_core/ui_core.dart'
    show RawLinearGradient, RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Frosted Glass.
final siteSettings = LookSettings<FrostedThemeData>([
  LookChoice(
    id: 'behind',
    name: 'Background',
    options: const {
      'dawn': 'Dawn',
      'wash': 'Wash',
      'photo': 'Photo',
      'plain': 'Plain',
    },
    read: _behind,
    set: (theme, value) => value == _behind(theme)
        ? theme
        : theme.copyWith(backdrop: _backdrop(theme, value)),
  ),
  LookChoice(
    id: 'glass',
    name: 'Glass',
    inOrder: true,
    options: const {
      'ultraThin': 'Clear',
      'thin': 'Thin',
      'regular': 'Regular',
      'thick': 'Thick',
      'ultraThick': 'Milky',
    },
    read: (theme) => theme.thickness.name,
    set: (theme, value) =>
        theme.copyWith(thickness: FrostedGlassThickness.values.byName(value)),
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 16,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
  ),
]);

/// The photograph a reader sees the glass over.
const _photo = AssetImage(
  'assets/photographs/meadow.webp',
  package: 'stint_frosted',
);

String _behind(FrostedThemeData theme) => switch (theme.backdrop) {
  FrostedBackdrop(kind: FrostedBackdropKind.plain) => 'plain',
  FrostedBackdrop(
    kind: FrostedBackdropKind.decoration,
    decoration: BoxDecoration(image: null),
  ) =>
    'wash',
  FrostedBackdrop(
    kind: FrostedBackdropKind.decoration || FrostedBackdropKind.image,
  ) =>
    'photo',
  _ => 'dawn',
};

FrostedBackdrop _backdrop(FrostedThemeData theme, String value) =>
    switch (value) {
      'plain' => const FrostedBackdrop.plain(),
      'photo' => const FrostedBackdrop.decoration(
        // Held at its top: a page scrolls over its sky.
        BoxDecoration(
          image: DecorationImage(
            image: _photo,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        brightness: Brightness.light,
      ),
      'wash' => FrostedBackdrop.decoration(
        BoxDecoration(
          gradient: RawLinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                theme.lights.lilac.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
              Color.alphaBlend(
                theme.lights.rose.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
              Color.alphaBlend(
                theme.lights.peach.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
            ],
          ),
        ),
      ),
      _ => const FrostedBackdrop.dawn(),
    };

RawCornerScale _corners(FrostedThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 16),
    medium: RawBand(0, 19),
    large: RawBand(0, 28),
    extraLarge: RawBand(0, 34),
  ),
);
