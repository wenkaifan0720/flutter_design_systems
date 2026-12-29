import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider;

/// What the documentation lets a reader change in Retro Desktop.
final siteSettings = LookSettings<RetroDesktopThemeData>([
  LookChoice(
    id: 'title',
    name: 'Title bar',
    options: const {
      'pinstripes': 'Pinstripes',
      'band': 'Solid',
      'gradient': 'Gradient',
      'dither': 'Dither',
      'plain': 'Plain',
    },
    read: (theme) => theme.titleBar.finish.name,
    set: (theme, value) => theme.copyWith(
      titleBar: theme.titleBar.copyWith(
        finish: RetroDesktopTitleFinish.values.byName(value),
      ),
    ),
  ),
  LookChoice(
    id: 'bevel',
    name: 'Bevel',
    options: const {'soft': 'Soft', 'chiselled': 'Chiselled'},
    read: _bevel,
    set: (theme, value) =>
        value == _bevel(theme) ? theme : theme.copyWith(bevel: _bevels[value]),
  ),
  LookSlider(
    id: 'outline',
    name: 'Outline',
    from: 1,
    to: 2,
    step: .5,
    unit: ' px',
    read: (theme) => theme.strokes.regular,
    set: (theme, value) => theme.copyWith(
      strokes: theme.strokes.copyWith(
        regular: value,
        heavy: _heavy(theme, value),
      ),
    ),
  ),
]);

const _bevels = {
  'soft': RetroDesktopBevel.soft,
  'chiselled': RetroDesktopBevel.chiselled,
};

String _bevel(RetroDesktopThemeData theme) =>
    theme.bevel.hard ? 'chiselled' : 'soft';

/// A window's own line stays as much heavier.
double _heavy(RetroDesktopThemeData theme, double value) =>
    theme.strokes.heavy + value - theme.strokes.regular;
