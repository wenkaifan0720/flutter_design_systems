import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// An action of an [AntSwipeAction].
///
/// {@category Containers}
@immutable
class AntSwipeButton extends RawSwipeAction {
  /// An action with [label].
  ///
  /// [danger] makes it red, for one that deletes something. [icon] is its icon.
  const AntSwipeButton({
    required super.label,
    required super.onPressed,
    this.primary = false,
    this.hue,
    bool danger = false,
    Widget? icon,
  }) : super(isDestructiveAction: danger, leading: icon);

  /// Whether it has the primary colour; otherwise it is grey.
  final bool primary;

  /// Another colour.
  final AntHue? hue;
}

/// Opens and closes an [AntSwipeAction] from your code.
///
/// {@category Containers}
typedef AntSwipeActionController = RawSwipeActionsController;

/// A row that shows actions when it is swiped to the side.
///
/// A screen reader and the keyboard get the actions as a menu, but not
/// everybody finds them, so put them in another place too.
///
/// ```dart
/// AntSwipeAction(
///   endActions: [
///     AntSwipeButton(label: 'Done', primary: true, onPressed: tick),
///     AntSwipeButton(label: 'Delete', danger: true, onPressed: delete),
///   ],
///   child: AntListItem(title: const Text('Budget review'), onPressed: open),
/// )
/// ```
///
/// {@category Containers}
class AntSwipeAction extends StatelessWidget {
  /// [child] with [startActions] and [endActions].
  const AntSwipeAction({
    super.key,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = false,
    this.controller,
    this.onOpenChanged,
    this.style,
    required this.child,
  });

  /// The actions at the start of the row, in order.
  final List<AntSwipeButton> startActions;

  /// The actions at the end of the row, in order.
  final List<AntSwipeButton> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// The controller that opens and closes it; null creates one.
  final AntSwipeActionController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The style of the actions, over [AntThemeData.swipeActionStyle].
  ///
  /// Doesn't use `padding`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  /// The row.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final layers = [style, theme.swipeActionStyle];
    final part = AntPart(context, layers, const {});
    return ColoredBox(
      color: part.colors.container,
      child: RawSwipeActions(
        startActions: startActions,
        endActions: endActions.reversed.toList(),
        fullSwipe: fullSwipe,
        controller: controller,
        onOpenChanged: onOpenChanged,
        motion: const RawMotion.spring(dampingRatio: 1.06, stiffness: 200),
        actionExtent: _extent(context, _words(part)),
        actionBuilder: (context, action, details) => _action(
          AntPart(context, layers, details.states),
          action as AntSwipeButton,
          details,
        ),
        child: child,
      ),
    );
  }

  static TextStyle _words(AntPart part) => part.text(
    part.isMobile ? part.type.large.copyWith(height: 1.4) : part.type.base,
    part.colors.onSolid,
  );

  Widget _action(
    AntPart part,
    AntSwipeButton action,
    RawSwipeActionDetails details,
  ) {
    final c = part.colors;
    final (fill, ink) = switch (action) {
      AntSwipeButton(isDestructiveAction: true) => (c.error.base, c.onSolid),
      AntSwipeButton(hue: final hue?) => (c.hue(hue)[6], c.onSolid),
      AntSwipeButton(primary: true) => (c.primary.base, c.onSolid),
      _ => (
        part.isMobile ? c.textQuaternary : c.fill,
        part.isMobile && !c.isDark ? const Color(0xFFFFFFFF) : c.text,
      ),
    };
    final seen = part.ink(ink);
    return part.surface(
      AntFace(
        fill: fill,
        radius: 0,
        veil: part.isPressed || details.armed ? antVeil : null,
        focusGap: -3,
      ),
      child: ClipRect(
        child: OverflowBox(
          minWidth: 0,
          maxWidth: double.infinity,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (action.leading case final icon?)
                IconTheme.merge(
                  data: IconThemeData(
                    color: part.iconInk(ink),
                    size: part.look.iconSize,
                  ),
                  child: icon,
                ),
              DefaultTextStyle(
                style: _words(part).copyWith(color: seen),
                child: action.labelWidget ?? Text(action.label),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // As wide as the widest action's words with 20 at either side.
  double _extent(BuildContext context, TextStyle style) {
    var widest = 0.0;
    final scaler = MediaQuery.textScalerOf(context);
    for (final action in [...startActions, ...endActions]) {
      final painter = TextPainter(
        text: TextSpan(text: action.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(
        widest,
        painter.width +
            (action.leading == null ? 0 : scaler.scale(style.fontSize!) + 4),
      );
      painter.dispose();
    }
    return widest.ceilToDouble() + 40;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length, defaultValue: 0))
      ..add(IntProperty('endActions', endActions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
