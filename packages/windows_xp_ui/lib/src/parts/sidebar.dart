import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'unroll.dart';
import 'window_looks.dart';

/// The blue column at the start of a window, with boxes for what the user can do
/// and where they can go. It fills the height it gets and scrolls when that is
/// too little.
///
/// ```dart
/// WinXpSidebar(
///   children: [
///     WinXpSidebarBox(
///       title: const Text('Tasks'),
///       child: Column(
///         crossAxisAlignment: CrossAxisAlignment.stretch,
///         children: [
///           WinXpSidebarLink(onPressed: add, child: const Text('Add a task')),
///           WinXpSidebarLink(onPressed: find, child: const Text('Find')),
///         ],
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class WinXpSidebar extends StatelessWidget {
  /// A column with [children].
  const WinXpSidebar({
    super.key,
    required this.children,
    this.width = 209,
    this.semanticLabel,
  });

  /// The boxes, usually [WinXpSidebarBox]es, 15 pixels apart.
  final List<Widget> children;

  /// The width, in pixels as large as those of the letters (see
  /// [WinXpGrid]).
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final grid = WinXpGrid.of(context);
    final ground = winXpSidebarLook(WinXpTheme.of(context).colors);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: WinXpPaint(
        painter: (canvas) => canvas.surface(ground),
        child: SizedBox(
          width: grid.size(width),
          height: double.infinity,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(grid.size(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: grid.size(15),
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: 209))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A box in a [WinXpSidebar], which a press on its head folds up.
///
/// It keeps itself whether it is open, unless you give [isExpanded].
///
/// ```dart
/// const WinXpSidebarBox(
///   title: Text('Details'),
///   child: WinXpText('12 tasks, 4 of them done'),
/// )
/// ```
///
/// {@category Containers}
class WinXpSidebarBox extends StatelessWidget {
  /// A box with [title] round [child].
  const WinXpSidebarBox({
    super.key,
    required this.title,
    this.isExpanded,
    this.initiallyExpanded = true,
    this.onExpansionChanged,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// Whether it is open; null lets it keep this itself, from
  /// [initiallyExpanded] on.
  final bool? isExpanded;

  /// Whether it is open at the start, when [isExpanded] is null.
  final bool initiallyExpanded;

  /// Called with the new state when the user opens or folds it.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its style, over [WinXpThemeData.sidebarStyle].
  ///
  /// Uses only `backgroundColor` for the body, `foregroundColor` and, for the
  /// title, `textStyle`.
  final WinXpStyle? style;

  /// The content, often [WinXpSidebarLink]s in a [Column].
  final Widget child;

  static const Duration _folding = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.sidebarStyle], const {});
    final body = winXpSideBodyLook(c, surface: look.backgroundColor);
    return RawDisclosure(
      expanded: isExpanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      heading: true,
      motion: winXpSlides(context)
          ? const RawMotion.timed(
              duration: _folding,
              curve: Curves.easeOut,
              exact: true,
            )
          : RawMotion.none,
      headerBuilder: _buildHead,
      bodyBuilder: (context, details) => ClipRect(
        child: SizeTransition(
          sizeFactor: details.animation,
          alignment: Alignment.bottomCenter,
          child: WinXpPaint(
            painter: (canvas) => canvas.surface(body),
            child: winXpPadding(
              context,
              SizedBox(
                width: double.infinity,
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.body.copyWith(color: c.text),
                  child: child,
                ),
              ),
              start: 13,
              top: 8,
              end: 13,
              bottom: 9,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHead(BuildContext context, RawDisclosureDetails details) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.sidebarStyle];
    return RawButton(
      onPressed: details.toggle,
      mouseCursor: SystemMouseCursors.click,
      child: title,
      builder: (context, states, title) {
        final look = WinXpStyleOf(layers, states);
        final hovered = states.contains(WidgetState.hovered);
        final words = look.text(theme.textTheme.title);
        final times = winXpTimesOf(context, words);
        final line = winXpLineOf(context, words);
        final height = winXpRowHeight(context, 25 * times);
        final arrow = winXpSideArrowLook(
          c,
          isOpen: details.isExpanded,
          hovered: hovered,
          pressed: states.contains(WidgetState.pressed),
        );
        final color =
            look.foregroundColor ??
            (hovered ? winXpLinkOver(c) : c.onSidebarBox);
        return WinXpFocusDots(
          focused: states.contains(WidgetState.focused),
          builder: (context, dots) => WinXpPaint(
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas
                ..surface(winXpSideHeadLook(c, w))
                ..surface(
                  arrow,
                  area: (
                    x: w - 26 * times,
                    y: (h - 25 * times) ~/ 2,
                    w: 26,
                    h: 25,
                  ),
                  times: times,
                );
              if (!dots) return;
              canvas.dots(
                9,
                (h - line) ~/ 2 - 1,
                w - 9 - 30 * times,
                line + 2,
                (_, _) => color,
              );
            },
            child: winXpPadding(
              context,
              winXpLabel(
                context,
                title!,
                style: words,
                color: color,
                alignment: AlignmentDirectional.topStart,
              ),
              start: 12,
              top: (height - line + 1) ~/ 2,
              end: 30 * times,
              bottom: height - line - (height - line + 1) ~/ 2,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isExpanded',
          value: isExpanded,
          ifTrue: 'open',
          ifFalse: 'folded up',
        ),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

/// A command or a place in a [WinXpSidebarBox]. It is underlined under the
/// pointer.
///
/// ```dart
/// WinXpSidebarLink(
///   icon: const NewSign(),
///   onPressed: add,
///   child: const Text('Add a task'),
/// )
/// ```
///
/// {@category Actions}
class WinXpSidebarLink extends StatelessWidget {
  /// A link with [child], and [icon] before it.
  const WinXpSidebarLink({
    super.key,
    this.icon,
    required this.onPressed,
    this.focusNode,
    this.style,
    required this.child,
  });

  /// A picture, 16 pixels large.
  final Widget? icon;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [WinXpThemeData.sidebarStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  /// What it does, usually a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) =>
            WinXpStyleOf([style], states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      ),
      child: child,
      builder: (context, states, child) {
        final look = WinXpStyleOf([style], states);
        final disabled = states.contains(WidgetState.disabled);
        final hovered = states.contains(WidgetState.hovered);
        final color = disabled
            ? c.disabledText
            : look.foregroundColor ??
                  (hovered ? winXpLinkOver(c) : c.onSidebarBox);
        final words = look.text(theme.textTheme.body);
        final times = winXpTimesOf(context, words);
        final line = winXpLineOf(context, words);
        final (top, bottom) = winXpRoomAbout(context, line, 3, 4);
        final label = winXpLabel(
          context,
          child!,
          style: hovered && !disabled
              ? words.copyWith(decoration: TextDecoration.underline)
              : words,
          color: color,
          maxLines: null,
        );
        return WinXpFocusDots(
          focused: states.contains(WidgetState.focused),
          builder: (context, dots) => WinXpPaint(
            painter: (canvas) {
              if (!dots) return;
              canvas.dots(0, 0, canvas.width, canvas.height, (_, _) => color);
            },
            child: winXpPadding(
              context,
              icon == null
                  ? label
                  : winXpBeside(
                      context,
                      winXpIcon(
                        context,
                        icon!,
                        times: times,
                        disabled: disabled,
                        color: color,
                      ),
                      label,
                      words,
                      gap: 7,
                    ),
              top: top,
              bottom: bottom,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
