import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../theme.dart';

/// A dense single-line metadata row: small fixed [leading] and [trailing]
/// adornments around a flexible [middle] that ellipsizes. Only [middle]
/// absorbs width; keep the fixed slots to a glyph, a tag, an id or a time
/// so the row always fits its line. At large text (from
/// [MinimalChromeMetrics.rowStackScale]) the slots flow onto lines of their
/// own.
///
/// Minimal sets the line's registers: the middle prints in
/// [MinimalThemeData.bodySmall], the adornments in [MinimalThemeData.mono] in
/// the quiet
/// colour (ids and times are figures) — a Text with its own style keeps it.
/// Each slot's words carry their capitals on the row's middle, so a mono id
/// and a sans name of different sizes read as one line, level with an avatar
/// beside the row. Lines whose [leading] adornments differ (an id, a tag, a
/// glyph, a surface) give each the same [leadingWidth], so their middles start
/// on one keyline.
///
/// ```dart
/// MinimalMetaRow(leading: Text('1047'), middle: Text('Hanna Berg · 3 loaves'), trailing: Text('09:30'))
/// ```
class MinimalMetaRow extends StatelessWidget {
  /// A line of metadata around [middle].
  const MinimalMetaRow({
    required this.middle,
    this.leading,
    this.leadingWidth,
    this.trailing,
    this.spacing = MinimalSpacing.s8,
    this.style,
    super.key,
  });

  /// The line's flexible part; it ellipsizes.
  final Widget middle;

  /// What stands before it.
  final Widget? leading;

  /// The width of [leading]'s slot, grown with the text scale as the text
  /// in it grow: the adornment stands at its start, and a wider one keeps
  /// its own width. Null gives the adornment its own width.
  final double? leadingWidth;

  /// What stands after it.
  final Widget? trailing;

  /// Space between the slots.
  final double spacing;

  /// The row's style, over `components.metaRow`: `foreground` and
  /// `textStyle` the middle's colour and text style (the adornments keep the quiet
  /// mono), `padding` the space round the row, and `minimumSize`,
  /// `maximumSize` and `fixedSize` its size. It draws no surface and no
  /// glyph of its own: `fill`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `shadows`, `depth`, `iconColor` and `iconSize` do not
  /// apply.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.metaRow], const {});
    final room = so.paddingIn(context);
    Widget framed(Widget row) =>
        so.sized(room == null ? row : Padding(padding: room, child: row));
    final middleType = so.textStyle == null && so.foregroundColor == null
        ? t.bodySmall
        : so.text(
            t.bodySmall,
            so.foregroundColor ?? t.bodySmall.color ?? t.foreground,
          );
    final figure = t.mono.c(t.mutedForeground);
    final slot = leadingWidth;
    Widget? lead = leading == null
        ? null
        : DefaultTextStyle.merge(
            style: figure,
            child: minimalCapLabel(leading!),
          );
    if (lead != null && slot != null) {
      lead = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.textScalerOf(context).scale(slot),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: lead,
        ),
      );
    }
    // At large text the slots flow onto lines of their own (the middle
    // still ellipsizes at the row's width) rather than run off the line.
    if (MediaQuery.textScalerOf(context).scale(10) / 10 >=
        MinimalChromeMetrics.rowStackScale) {
      return framed(
        DefaultTextStyle.merge(
          style: middleType,
          child: Wrap(
            spacing: spacing,
            runSpacing: MinimalSpacing.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ?lead,
              DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                child: minimalCapLabel(middle),
              ),
              if (trailing != null)
                DefaultTextStyle.merge(
                  style: figure,
                  child: minimalCapLabel(trailing!),
                ),
            ],
          ),
        ),
      );
    }
    return framed(
      DefaultTextStyle.merge(
        style: middleType,
        child: Row(
          children: <Widget>[
            if (lead != null) ...<Widget>[lead, SizedBox(width: spacing)],
            Expanded(
              child: DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                child: minimalCapLabel(middle),
              ),
            ),
            if (trailing != null) ...<Widget>[
              SizedBox(width: spacing),
              DefaultTextStyle.merge(
                style: figure,
                child: minimalCapLabel(trailing!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('leadingWidth', leadingWidth, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: MinimalSpacing.s8))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
