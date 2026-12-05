// The app's one mount above its navigator: Comic's theme by day and by night, its print run, the page's ground, the
// text defaults and the app's toaster. In the main library, so an app needs nothing past it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:ui_core_host/ui_core_host.dart' show PreviewFrame;

import 'knobs.dart' show ComicDensity;
import 'press.dart' show comicStateCurve;
import 'raised.dart' show ComicAppToaster;
import 'theme.dart';

/// The app's host, mounted once around the navigator: Comic's theme by day and by night (the platform's, or
/// [brightness]), [palette]'s print run, the page's ground, the text defaults and the app's one toaster. A new
/// appearance or palette moves: every colour of the page lerps to it. A snack bar or a toast raised anywhere under it
/// (`showComicSnackBar`, `showComicToast`) stands in its toaster, above the navigator: it stays in sight when the app's
/// place changes, and stands above the shell's tab bar, a page's footer and the keyboard.
///
/// Which theme: by day [light], or, when it is null, `ComicThemeData(palette: palette, density: density)`; by night
/// [dark], or the same by night. A given [light] or [dark] is used whole: [palette] and [density] don't change it. The
/// window's width plays no part in the choice; under any of them the type and the window class follow it
/// ([ComicThemeData.width]), as every `ComicTheme.of` sets them.
///
/// ```dart
/// WidgetsApp(color: ComicThemeData.defaultPalette.swatches.first, pageRouteBuilder: <T>(settings, builder) => ComicPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => ComicHost(palette: ComicThemeData.defaultPalette, child: child!), home: const Text('Home'))
/// ```
class ComicHost extends StatelessWidget {
  /// Creates a [ComicHost].
  const ComicHost({
    super.key,
    this.palette,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    required this.child,
  });

  /// The palette both appearances are built from ([ComicThemeData.fromPalette]): [ComicThemeData.defaultPalette] or an
  /// app's own; null, Comic's own (offset).
  final RawNamedPalette? palette;

  /// The theme by day; null builds [palette]'s at [density].
  final ComicThemeData? light;

  /// The theme by night; null builds [palette]'s at [density].
  final ComicThemeData? dark;

  /// The requested light or dark appearance; null follows the platform.
  final Brightness? brightness;

  /// How tight controls stand in the themes the host builds from [palette], one of [ComicDensity.standard] (the
  /// look's own and the roomiest), [ComicDensity.comfortable] and [ComicDensity.compact]; null is standard. A given
  /// [light] or [dark] keeps its own.
  final ComicDensity? density;

  /// Content placed inside this widget.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final wanted =
        brightness ??
        PreviewFrame.maybeOf(context)?.brightness ??
        MediaQuery.platformBrightnessOf(context);
    final theme =
        (wanted == Brightness.dark ? dark : light) ??
        ComicThemeData(palette: palette, brightness: wanted, density: density);
    // Day to night (and one preset to another) moves: every colour of the page lerps to the new palette.
    return AnimatedComicTheme(
      data: theme,
      duration: ComicMotion.of(context).raise,
      curve: comicStateCurve,
      child: Builder(
        builder: (context) {
          final t = ComicTheme.of(context);
          return ColoredBox(
            color: t.colors.background,
            child: DefaultTextStyle(
              style: t.type.body,
              child: IconTheme(
                data: IconThemeData(color: t.colors.text, size: 22),
                child: ComicAppToaster(child: child),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawNamedPalette>(
          'palette',
          palette,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicThemeData>('light', light, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ComicThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ComicDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}
