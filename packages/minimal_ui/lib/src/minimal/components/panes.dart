/// An area that scrolls by itself, and two panes with a divider to drag.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/divider_line.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';

/// An area of a page that scrolls by itself, such as a long list in a card. It
/// has a scroll bar, and the arrow keys scroll it.
///
/// ```dart
/// MinimalScrollArea(height: 240, child: Column(children: notes))
/// ```
class MinimalScrollArea extends StatefulWidget {
  /// An area that scrolls [child].
  const MinimalScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.axis = Axis.vertical,
    this.height,
    this.width,
    this.alwaysShown = false,
    this.semanticLabel,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.focusNode,
    this.autofocus = false,
  });

  /// The content.
  final Widget child;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  /// The direction it scrolls in.
  final Axis axis;

  /// Its height, which it needs on a page that scrolls the same way.
  final double? height;

  /// Its width, which it needs in a row when it scrolls sideways.
  final double? width;

  /// Whether the scroll bar always shows. Otherwise it shows during scrolling
  /// and under the mouse.
  final bool alwaysShown;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The shape it is cut to; the theme's small one when null.
  final OutlinedBorder? shape;

  /// The space around [child], which scrolls with it.
  final EdgeInsetsGeometry padding;

  @override
  State<MinimalScrollArea> createState() => _MinimalScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(
        FlagProperty('alwaysShown', value: alwaysShown, ifTrue: 'alwaysShown'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }
}

class _MinimalScrollAreaState extends State<MinimalScrollArea> {
  ScrollController? _own;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final shape = widget.shape ?? t.shapes.small;
    final vertical = widget.axis == Axis.vertical;
    final area = RawScrollArea(
      controller: _controller,
      axis: widget.axis,
      thickness: 12,
      visibility: widget.alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      semanticLabel: widget.semanticLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: MinimalMotion.of(context).base,
          child: Padding(
            padding: const EdgeInsets.all(_thumbInset),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: (held ? t.mutedForeground : t.textTertiary).withValues(
                  alpha: held ? 0.7 : 0.5,
                ),
              ),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) {
        final focused = states.contains(WidgetState.focused);
        return Container(
          foregroundDecoration: minimalStateLayer(t, shape, {
            if (focused) WidgetState.focused,
          }, inside: true),
          child: minimalClip(shape, child: area),
        );
      },
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: widget.axis,
          // The bar's gutter: the content stands clear of the thumb, as far
          // off it as the thumb stands off the edge and more.
          padding: widget.padding.add(
            vertical
                ? const EdgeInsetsDirectional.only(end: _barGutter)
                : const EdgeInsets.only(bottom: _barGutter),
          ),
          child: widget.child,
        ),
      ),
    );
    return SizedBox(width: widget.width, height: widget.height, child: area);
  }
}

/// The room for the scroll bar beside the content.
const double _barGutter = 16;

/// Two panes with a divider that can be dragged, such as a list beside its
/// details. For three panes, put one in another.
///
/// The arrow keys move the divider too, and Enter closes the first pane or
/// opens it again.
///
/// ```dart
/// MinimalResizable(first: list, second: detail, initialFraction: 0.35, minFirst: 220, minSecond: 320)
/// ```
class MinimalResizable extends StatelessWidget {
  /// [first] and [second] with a divider between them.
  const MinimalResizable({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.handle = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The divider's focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The first pane, at the start or at the top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Whether the panes stand side by side or below each other.
  final Axis axis;

  /// The first pane's share of the size, from 0 to 1; null keeps it inside,
  /// starting with [initialFraction].
  final double? fraction;

  /// The first pane's share at first, when [fraction] is null.
  final double initialFraction;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The least size of the first pane.
  final double minFirst;

  /// The least size of the second pane.
  final double minSecond;

  /// Whether the divider has a grip.
  final bool handle;

  /// The divider's name for a screen reader; [MinimalLocalizations.resize] when
  /// null.
  final String? semanticLabel;

  /// The divider's style, over [MinimalComponentThemes.resizable]. `side` is
  /// its line; the rest is for the grip of [handle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle`, `overlayColor` and
  /// `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      dividerThickness: t.hairline,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? MinimalLocalizations.of(context).resize,
      dividerBuilder: (context, states, axis) => MinimalDividerLine(
        states: states,
        axis: axis,
        hasGrip: handle,
        style: style,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: 0.5),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(FlagProperty('handle', value: handle, ifTrue: 'handle'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The gap around the thumb of a scroll bar.
const double _thumbInset = 3;
