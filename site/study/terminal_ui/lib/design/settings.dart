import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider;
import 'package:terminal_ui/terminal_ui.dart';

/// What the documentation lets a reader change in Terminal.
final siteSettings = LookSettings<TermThemeData>([
  LookChoice(
    id: 'box',
    name: 'Box lines',
    options: const {
      'light': 'Light',
      'heavy': 'Heavy',
      'doubled': 'Double',
      'rounded': 'Rounded',
      'dashed': 'Dashed',
      'ascii': 'ASCII',
    },
    read: (theme) =>
        _boxes.entries
            .where((entry) => entry.value == theme.box)
            .firstOrNull
            ?.key ??
        'light',
    set: (theme, value) => theme.copyWith(box: _boxes[value]),
  ),
  LookSlider(
    id: 'text',
    name: 'Text size',
    from: 13,
    to: 17,
    step: 1,
    unit: ' px',
    read: (theme) => theme.grid.fontSize,
    set: (theme, value) => theme.copyWith(
      grid: theme.grid.copyWith(
        fontSize: value,
        lineHeight: _line(theme, value),
      ),
    ),
  ),
  LookChoice(
    id: 'tube',
    name: 'Tube',
    options: const {
      'off': 'Off',
      'subtle': 'Subtle',
      'green': 'Green',
      'amber': 'Amber',
    },
    read: _tube,
    set: (theme, value) => value == _tube(theme)
        ? theme
        : theme.copyWith(
            crt: switch (_tints[value]) {
              (final dark, final light) => TermCrt(
                glow: .1,
                scanlines: .15,
                vignette: .12,
                tint: Color(theme.brightness == Brightness.dark ? dark : light),
              ),
              _ => value == 'off' ? TermCrt.off : _weak,
            },
          ),
  ),
]);

const _boxes = {
  'light': TermBoxSet.light,
  'heavy': TermBoxSet.heavy,
  'doubled': TermBoxSet.doubled,
  'rounded': TermBoxSet.rounded,
  'dashed': TermBoxSet.dashed,
  'ascii': TermBoxSet.ascii,
};

/// With more glow, dark words on a filled button run into it.
const _weak = TermCrt(glow: .1, scanlines: .15, vignette: .12);

/// The colour of a tube's light on a dark screen and on a light one.
const _tints = {
  'green': (0xFF8CFFA8, 0xFFDDF5E0),
  'amber': (0xFFFFC870, 0xFFFFEFCF),
};

String _tube(TermThemeData theme) {
  final crt = theme.crt;
  if (crt == TermCrt.off) return 'off';
  return switch (crt.tint) {
    null => 'subtle',
    Color(:final r, :final g) => g > r ? 'green' : 'amber',
  };
}

/// The line beside letters of [value], as high as [theme] has it.
double _line(TermThemeData theme, double value) =>
    (theme.grid.lineHeight * value / theme.grid.fontSize).roundToDouble();
