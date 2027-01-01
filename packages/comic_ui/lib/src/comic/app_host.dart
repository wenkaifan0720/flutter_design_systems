// The app's one mount above its navigator: Comic's theme in light and dark mode, its print run, the page's ground, the
// text defaults and the app's toaster. In the main library, so an app needs nothing past it.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

import 'device.dart';
import 'knobs.dart' show ComicDensity;
import 'press.dart' show comicStateCurve;
import 'raised.dart' show ComicAppToaster;
import 'theme.dart';

/// Sets up Comic inside an app: the theme, the background of the page and the
/// place for toasts. [ComicApp] has one.
///
/// Put it in the `builder:` of a `MaterialApp`, a `CupertinoApp` or a
/// [WidgetsApp].
///
/// ```dart
/// WidgetsApp(color: ComicThemeData.defaultPalette.swatches.first, pageRouteBuilder: <T>(settings, builder) => ComicPageRoute<T>(settings: settings, builder: builder), builder: (context, child) => ComicHost(palette: ComicThemeData.defaultPalette, child: child!), home: const Text('Home'))
/// ```
class ComicHost extends StatelessWidget {
  /// Sets up Comic for [child].
  const ComicHost({
    super.key,
    this.palette,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    this.device,
    required this.child,
  });

  /// The colours for a theme that is null; Comic's own when null.
  final RawNamedPalette? palette;

  /// The theme in light mode; when null, one with [palette] and [density].
  final ComicThemeData? light;

  /// The theme in dark mode; when null, one with [palette] and [density].
  final ComicThemeData? dark;

  /// Light or dark; null follows the device.
  final Brightness? brightness;

  /// How high controls are in a theme that is null; [ComicDensity.standard]
  /// when null.
  final ComicDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `ComicDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [ComicTheme] around it.
  final ComicDevice? device;

  /// The app.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final wanted = brightness ?? MediaQuery.platformBrightnessOf(context);
    final given =
        (wanted == Brightness.dark ? dark : light) ??
        ComicThemeData(palette: palette, brightness: wanted, density: density);
    final theme = device == null ? given : given.copyWith(device: device);
    // Light to dark (and one preset to another) moves: every colour of the page lerps to the new palette.
    return AnimatedComicTheme(
      data: theme,
      duration: ComicMotion.of(context).raise,
      curve: comicStateCurve,
      child: Builder(
        builder: (context) {
          final t = ComicTheme.of(context);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: _statusBarOver(t.colors.background),
            child: ColoredBox(
              color: t.colors.background,
              child: DefaultTextStyle(
                style: t.type.body,
                child: IconTheme(
                  data: IconThemeData(color: t.colors.text, size: 22),
                  child: ComicAppToaster(child: child),
                ),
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
      ..add(EnumProperty<ComicDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      );
  }
}

// The phone's status bar over [ground]: light signs over a dark page, dark
// ones over a light page.
SystemUiOverlayStyle _statusBarOver(Color ground) {
  final light = ground.computeLuminance() > .18;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: light ? Brightness.light : Brightness.dark,
    statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
  );
}
