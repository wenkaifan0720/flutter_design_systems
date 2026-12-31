import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'behavior.dart';
import 'component_themes.dart';
import 'acts.dart';
import 'parts/face.dart';
import 'frames.dart';

import 'glyphs.dart';
import 'localizations.dart';
import 'parts/layout.dart';
import 'theme.dart';
import 'tone.dart';
import 'parts/caps.dart';
import 'parts/marks.dart';
import 'pixels.dart';
import 'tokens.dart';
import 'shapes.dart' show RetroDesktopBusyMark;
import 'parts/words.dart';

/// A message in a page that something happened, with an icon for its [tone].
///
/// For one that goes away by itself, use [showRetroDesktopSnackBar].
///
/// ```dart
/// RetroDesktopBanner(title: Text('Saved'), message: Text('Your changes are ready.'), tone: RetroDesktopTone.success)
/// ```
class RetroDesktopBanner extends StatelessWidget {
  /// A message that says [title].
  const RetroDesktopBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = RetroDesktopTone.info,
    this.actions = const [],
    this.onDismissed,
    this.dismissLabel,
    this.live = true,
    this.mark,
    this.style,
  });

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  /// Whether a screen reader reads it when it appears.
  final bool live;

  /// A picture in place of the icon.
  final Widget? mark;

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// The name of the close button for a screen reader; null takes one in the app's language.
  final String? dismissLabel;

  /// Which icon it has.
  final RetroDesktopTone tone;

  /// The buttons.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onDismissed;
  @override
  Widget build(BuildContext context) => RetroDesktopAlert(
    // In the window's content: no window's shadow.
    floating: false,
    title: title,
    style: style,
    liveRegion: live,
    mark: mark,
    body: message,
    icon: RetroDesktopGlyph(switch (tone) {
      RetroDesktopTone.info => RawGlyph.info,
      RetroDesktopTone.success => RawGlyph.success,
      RetroDesktopTone.warning => RawGlyph.warning,
      RetroDesktopTone.danger => RawGlyph.error,
    }),
    actions: [
      ...actions,
      if (onDismissed != null)
        RetroDesktopButton(
          Text(
            dismissLabel ??
                RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
          ),
          onPressed: onDismissed,
        ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('live', value: live, ifFalse: 'live: false'))
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      )
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null))
      ..add(
        EnumProperty<RetroDesktopTone>(
          'tone',
          tone,
          defaultValue: RetroDesktopTone.info,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismissed', onDismissed));
  }
}

/// A number on a small mark, alone or beside [child].
///
/// ```dart
/// RetroDesktopBadge(3, semanticLabel: 'Unread messages')
/// ```
class RetroDesktopBadge extends StatelessWidget {
  /// A mark that says [count].
  const RetroDesktopBadge(
    this.count, {
    super.key,
    this.semanticLabel,
    this.child,
    this.style,
  }) : assert(count >= 0);

  /// The number.
  final int count;

  /// The name for a screen reader; null reads the number.
  final String? semanticLabel;

  /// What it is beside; null shows the mark alone.
  final Widget? child;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final countText = RetroDesktopLocalizations.of(context).formatNumber(count);
    final badge = Semantics(
      label: semanticLabel ?? countText,
      child: ExcludeSemantics(
        child: retroDesktopSurface(
          states: const {WidgetState.selected},
          scale: RetroDesktopSurfaceScale.mark,
          component: t.badgeTheme,
          style: style,
          padding: const EdgeInsets.symmetric(
            horizontal: RetroDesktopSpacing.s4 + RetroDesktopSpacing.px,
            vertical: RetroDesktopSpacing.px,
          ),
          child: RetroDesktopCaps(Text(countText)),
        ),
      ),
    );
    if (child == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: badge,
      );
    }
    return Wrap(
      spacing: RetroDesktopSpacing.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [child!, badge],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A wristwatch, or an hourglass in the Chisel appearance, that shows that something is loading.
///
/// ```dart
/// RetroDesktopCircularProgressIndicator(value: .6, semanticLabel: 'Upload')
/// ```
class RetroDesktopCircularProgressIndicator extends StatefulWidget {
  /// A loading mark; without a [value] it moves without an end.
  const RetroDesktopCircularProgressIndicator({
    super.key,
    this.value,
    this.semanticLabel,
    this.size = 32,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `minimumSize`.
  final RetroDesktopStyle? style;

  /// How far it is, from 0 to 1; null if it isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its width and height.
  final double size;
  @override
  State<RetroDesktopCircularProgressIndicator> createState() =>
      _ProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 32));
  }
}

class _ProgressState extends State<RetroDesktopCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(vsync: this);
  void _configure() {
    final duration = RetroDesktopMotion.of(context).travel;
    if (widget.value == null && duration > Duration.zero) {
      if (!_animation.isAnimating || _animation.duration != duration) {
        _animation.duration = duration;
        _animation.repeat();
      }
    } else {
      _animation.stop();
      _animation.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(RetroDesktopCircularProgressIndicator old) {
    super.didUpdateWidget(old);
    _configure();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([widget.style, t.progressTheme], get, const {});
    final dimension = math.max(
      widget.size,
      slot((s) => s.minimumSize)?.longestSide ?? 0,
    );
    return RawProgressSemantics(
      semanticLabel:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).loadingLabel,
      value: widget.value,
      child: RepaintBoundary(
        child: retroDesktopOwnSize(
          width: dimension,
          height: dimension,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              // Without a total the watch's hand ticks round in twelve steps
              // and the hourglass runs its sand through and turns again.
              final turn =
                  widget.value ??
                  (t.busy == RetroDesktopBusyMark.hourglass
                      ? _animation.value
                      : (_animation.value * 12).floor() / 12);
              return RetroDesktopPixelPaint(
                painter: RetroDesktopArtPainter(
                  retroDesktopBusyRows(
                    chisel: t.busy == RetroDesktopBusyMark.hourglass,
                    progress: turn,
                  ),
                  {
                    'k': const Color(0xff000000),
                    'w':
                        slot((s) => s.backgroundColor) ??
                        const Color(0xffffffff),
                    'g': const Color(0xff8a8a8a),
                    'm':
                        slot((s) => s.foregroundColor) ??
                        const Color(0xff000000),
                  },
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Grey bars in place of a text that is loading.
///
/// ```dart
/// RetroDesktopSkeleton(lines: 3, semanticLabel: 'Loading messages')
/// ```
class RetroDesktopSkeleton extends StatelessWidget {
  /// A place for [lines] lines of text.
  const RetroDesktopSkeleton({
    super.key,
    this.style,
    this.lines = 3,
    this.semanticLabel,
    this.width,
  }) : assert(lines > 0);

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `backgroundColor`, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final RetroDesktopStyle? style;

  /// The number of bars.
  final int lines;

  /// The name for a screen reader; null says "Loading" in the app's language.
  final String? semanticLabel;

  /// Its width; null takes the width it is given, or 160 in a [Row].
  final double? width;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.progressTheme], get, const {});
    // In dark mode the checkerboard is of the light bevel: the shadow ink is lost
    // on a dark ground.
    final ink =
        slot((s) => s.backgroundColor) ??
        (t.colors.brightness == Brightness.dark
            ? t.colors.bevelLight
            : t.colors.bevelDark);
    // A style's sizes: each bar's height (12 by default) and the whole width; its padding round the bars.
    final sizes = retroDesktopStyleSizes([style, t.progressTheme], const {});
    final padding = slot((s) => s.padding);
    final wide = width ?? (sizes.hasTightWidth ? sizes.maxWidth : null);
    Widget bars = LimitedBox(
      maxWidth: wide ?? 160,
      child: SizedBox(
        width: wide,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == lines - 1 ? 0 : 8 * t.density.vertical,
                ),
                child: FractionallySizedBox(
                  widthFactor: i == lines - 1 && lines > 1 ? .6 : 1,
                  child: SizedBox(
                    height: sizes.constrainHeight(12 * t.density.vertical),
                    child: RetroDesktopPixelPaint(painter: _Dither(ink)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (padding != null) bars = Padding(padding: padding, child: bars);
    return Semantics(
      label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      child: ExcludeSemantics(child: bars),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('lines', lines, defaultValue: 3))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: null));
  }
}

/// Paints dots in a colour, one pixel on and one off.
class _Dither extends RetroDesktopPixelPainter {
  const _Dither(this.ink);
  final Color ink;
  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final cells = Path();
    final across = size.width.floor(), down = size.height.floor();
    for (var y = 0; y < down; y++) {
      for (var x = y % 2; x < across; x += 2) {
        cells.addRect(px.snap(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1)));
      }
    }
    px.canvas.drawPath(cells, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Dither old) => old.ink != ink;
}

/// What is shown when something is done, such as an order.
///
/// ```dart
/// RetroDesktopSuccessState(title: Text('All done'), message: Text('Your files are saved.'))
/// ```
class RetroDesktopSuccessState extends StatelessWidget {
  /// A view that says [title].
  const RetroDesktopSuccessState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.child,
    this.action,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// A widget in place of the icon.
  final Widget? child;

  /// A button below the text.
  final Widget? action;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(RetroDesktopSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child ??
                RetroDesktopGlyph(
                  RawGlyph.check,
                  size: 40,
                  color: t.colors.text,
                ),
            const SizedBox(height: RetroDesktopSpacing.s12),
            RetroDesktopSlotText(
              title,
              textAlign: TextAlign.center,
              style: t.textTheme.head,
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s8),
                child: RetroDesktopSlotText(
                  message!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.body,
                ),
              ),
            if (action != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s12),
                child: action!,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      );
  }
}

/// What is shown where there is nothing yet, such as in an empty list.
///
/// ```dart
/// RetroDesktopEmptyState(title: Text('No documents'), message: Text('Create a document to get started.'))
/// ```
class RetroDesktopEmptyState extends StatelessWidget {
  /// A view that says [title].
  const RetroDesktopEmptyState({
    super.key,
    this.style,
    required this.title,
    this.message,
    this.art,
    this.action,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// A picture above the title.
  final Widget? art;

  /// A button below the text.
  final Widget? action;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    return Padding(
      padding: const EdgeInsets.all(RetroDesktopSpacing.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art != null)
            ExcludeSemantics(child: art!)
          else
            Icon(
              RetroDesktopGlyphs.fileText,
              size: 40,
              color: t.colors.textSecondary,
            ),
          const SizedBox(height: RetroDesktopSpacing.s12),
          RetroDesktopSlotText(
            title,
            textAlign: TextAlign.center,
            style: t.textTheme.head,
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: RetroDesktopSpacing.s8),
              child: RetroDesktopSlotText(
                message!,
                textAlign: TextAlign.center,
                style: t.textTheme.body,
              ),
            ),
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(top: RetroDesktopSpacing.s16),
              child: action!,
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      );
  }
}
