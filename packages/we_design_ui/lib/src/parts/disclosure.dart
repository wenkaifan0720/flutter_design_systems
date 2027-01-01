import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_layout.dart';
import 'row_place.dart';

/// A title that shows or hides its content when pressed.
///
/// Put several into a [WeAccordion], and give each a [value].
///
/// ```dart
/// const WeDisclosure(
///   title: Text('Where to pick it up'),
///   child: Text('At the desk by the door, until six.'),
/// )
/// ```
///
/// {@category Containers}
class WeDisclosure extends StatelessWidget {
  /// A row with [title] that opens [child].
  const WeDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.headingLevel,
    this.maintainState = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The content.
  final Widget child;

  /// What is before the title, such as an icon.
  final Widget? leading;

  /// What is after the title, before the arrow.
  final Widget? trailing;

  /// The value of the row in a [WeAccordion].
  final Object? value;

  /// Whether it is open; when null, it keeps this itself.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called with the new value when it is opened or closed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The heading level of the title for a screen reader, from 1 to 6; null for
  /// a heading without one.
  final int? headingLevel;

  /// Whether the content keeps its state while it is closed.
  final bool maintainState;

  /// The style of the row, over [WeThemeData.disclosureStyle].
  ///
  /// Doesn't use `side`, `shadows` and `iconSize`.
  final WeStyle? style;

  static EdgeInsets _room(WePart part) =>
      EdgeInsets.symmetric(horizontal: 16, vertical: part.fieldRoom);

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.disclosureStyle];
    final part = WePart(context, layers, const {});
    final room = part.padding(_room(part));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawDisclosure(
      value: value,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      enabled: enabled,
      heading: true,
      headingLevel: headingLevel,
      maintainState: maintainState,
      motion: rawReduceMotionOf(context)
          ? RawMotion.none
          : const RawMotion.timed(duration: weSlow, curve: weEase, exact: true),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: WePart.cursor(layers, enabled: details.toggle != null),
        builder: (context, states, _) => WePressable(
          child: _row(context, WePart(context, layers, states), details),
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, body) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            // Under the row's words.
            (rtl ? room.right : room.left) +
                (leading == null ? 0 : part.iconSize + 16),
            0,
            rtl ? room.left : room.right,
            16,
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.reading.copyWith(
              color: theme.colors.inkMuted,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, WePart part, RawDisclosureDetails details) {
    // In a group it has the corners of its place, and open none at its foot:
    // its body goes on there.
    final place =
        WeRowPlace.maybeOf(context)?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control);
    final c = part.colors;
    final type = part.type;
    final quiet = part.isDisabled ? c.inkOff : c.inkMuted;
    final least = part.look.minimumSize;
    return part.surface(
      weRowFace(
        part,
        corners: weRowCorners(
          place,
          isFirst: true,
          isLast: !details.isExpanded,
        ),
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.rowHeight,
        ),
        child: Padding(
          padding: part.padding(_room(part)),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.ink), size: 24),
            child: Row(
              children: [
                Expanded(
                  child: WeRowLayout(
                    lead: leading,
                    words: DefaultTextStyle(
                      style: part.text(type.body, part.ink(c.ink)),
                      child: title,
                    ),
                    end: trailing == null
                        ? null
                        : DefaultTextStyle(
                            style: type.body.copyWith(color: quiet),
                            child: trailing!,
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedBuilder(
                  animation: details.animation,
                  builder: (context, arrow) => Transform.rotate(
                    // Down while it is open.
                    angle:
                        math.pi /
                        2 *
                        details.animation.value *
                        (part.direction == TextDirection.rtl ? -1 : 1),
                    child: arrow,
                  ),
                  child: WeRowArrow(color: c.inkFaint),
                ),
              ],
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
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
