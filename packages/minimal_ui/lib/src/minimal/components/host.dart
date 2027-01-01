import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart' show RawDrawAhead;

import '../chrome_metrics.dart';
import '../device.dart';
import '../knobs.dart';
import '../theme.dart';
import 'toast.dart';

/// Sets up Minimal in an app: the theme, the background, the toasts and the
/// status bar. Put it in the `builder:` of a `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp`; a [MinimalApp] has it already.
///
/// It follows the platform's light or dark mode unless [brightness] is set. The
/// reader's text size counts up to [MinimalChromeMetrics.maxTextScale].
///
/// ```dart
/// MaterialApp(builder: (context, child) => MinimalHost(density: MinimalDensity.compact, child: child!), home: const HomePage())
/// ```
class MinimalHost extends StatelessWidget {
  /// Sets up Minimal for [child].
  const MinimalHost({
    required this.child,
    this.light,
    this.dark,
    this.brightness,
    this.density,
    this.device,
    this.customize,
    super.key,
  });

  /// The theme in light mode; [MinimalThemeData.standard] when null.
  final MinimalThemeData? light;

  /// The theme in dark mode; [MinimalThemeData.standard] when null.
  final MinimalThemeData? dark;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The density in both modes; null keeps each theme's own.
  ///
  /// ```dart
  /// MaterialApp(builder: (context, child) => MinimalHost(density: MinimalDensity.compact, child: child!), home: const HomePage())
  /// ```
  final MinimalDensity? density;

  /// The device that the components are made for, in both themes: a computer, or a
  /// phone and a tablet. `MinimalDevice.adaptive(context)` is the one that the app
  /// runs on. When null, it is that of the theme.
  ///
  /// For a part of a page, set `device` in the theme of the [MinimalTheme] around it.
  final MinimalDevice? device;

  /// Changes both themes, after [light], [dark] and [density]: your own corners
  /// or typefaces.
  final MinimalThemeData Function(MinimalThemeData theme)? customize;

  /// The app's navigator, as the `builder:` passes it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness =
        this.brightness ?? MediaQuery.platformBrightnessOf(context);
    final changes = this.customize ?? (MinimalThemeData t) => t;
    final density = this.density;
    MinimalThemeData customize(MinimalThemeData t) => changes(
      density == null && device == null
          ? t
          : t.copyWith(density: density, device: device),
    );
    final dark = customize(this.dark ?? _base(Brightness.dark));
    final t = brightness == Brightness.dark
        ? dark
        : customize(light ?? _base(Brightness.light));
    // Light to dark (and a change of theme) blends, in Minimal's slow fade;
    // with reduced motion it switches at once.
    return AnimatedMinimalTheme(
      data: t,
      darkData: dark,
      curve: MinimalMotion.of(context).curve,
      duration: MinimalMotion.of(context).slow,
      // Status-bar discipline rides the host (it spans the full screen, so
      // the annotated region always covers the bar).
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: MinimalChromeMetrics.maxTextScale,
          // The ground reads the blending theme, so it fades with it.
          child: Builder(
            builder: (context) => ColoredBox(
              color: context.minimalTheme.background,
              child: RawDrawAhead(
                windowPieces: const [_tabLine],
                child: MinimalToaster(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Minimal's own theme in [brightness].
  MinimalThemeData _base(Brightness brightness) {
    return MinimalThemeData.standard(brightness);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MinimalThemeData>(
          'light',
          light,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalThemeData>('dark', dark, defaultValue: null),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(EnumProperty<MinimalDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalDensity>(
          'density',
          density,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<MinimalThemeData Function(MinimalThemeData)>.has(
          'customize',
          customize,
        ),
      );
  }
}

// The line under the chosen tab of a [MinimalTabBar], too faint to see. A box
// with only two corners rounded has a program of its own in a browser, which
// would stop for it as the first page with tabs opens.
Widget _tabLine(BuildContext context) => const Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: 48,
    height: 2,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0x01808080),
        borderRadius: BorderRadius.vertical(top: Radius.circular(1)),
      ),
    ),
  ),
);
