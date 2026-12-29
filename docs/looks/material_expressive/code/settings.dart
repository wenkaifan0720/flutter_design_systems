import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_core/stint_core.dart' show LookChoice, LookSettings;

/// A theme with how its colours are made of their seed, which it doesn't say
/// itself.
typedef SiteExpressive = ({
  ExpressiveThemeData theme,
  ExpressiveSchemeVariant variant,
  double contrast,
});

/// What the documentation lets a reader change in Material 3 Expressive, by the
/// names its makers gave it.
final siteSettings = LookSettings<SiteExpressive>([
  LookChoice(
    id: 'variant',
    name: 'Scheme variant',
    options: const {
      'tonalSpot': 'Tonal spot',
      'vibrant': 'Vibrant',
      'expressive': 'Expressive',
      'fidelity': 'Fidelity',
      'content': 'Content',
      'monochrome': 'Monochrome',
    },
    read: (site) => site.variant.name,
    set: (site, value) => (
      theme: site.theme,
      variant: ExpressiveSchemeVariant.values.byName(value),
      contrast: site.contrast,
    ),
  ),
  LookChoice(
    id: 'contrast',
    name: 'Contrast',
    inOrder: true,
    options: const {'standard': 'Standard', 'medium': 'Medium', 'high': 'High'},
    read: (site) => _contrasts.entries
        .firstWhere((entry) => entry.value == site.contrast)
        .key,
    set: (site, value) => (
      theme: site.theme,
      variant: site.variant,
      contrast: _contrasts[value]!,
    ),
  ),
  LookChoice(
    id: 'motion',
    name: 'Motion scheme',
    where: 'Press something to see it',
    options: const {'expressive': 'Expressive', 'standard': 'Standard'},
    read: (site) => site.theme.motion.scheme.name,
    set: (site, value) => (
      theme: site.theme.copyWith(
        motion: site.theme.motion.copyWith(
          scheme: ExpressiveMotionScheme.values.byName(value),
        ),
      ),
      variant: site.variant,
      contrast: site.contrast,
    ),
  ),
]);

const _contrasts = {'standard': 0.0, 'medium': .5, 'high': 1.0};
