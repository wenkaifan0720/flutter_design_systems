/// People after `@` and commands after `/` in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'feedback.dart';
import 'label.dart';
import 'overlays.dart' show cyberdeckMenuSide;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Suggests people after `@`, or commands after `/`, while somebody types in
/// the text field in [child]. Backspace deletes a chosen one as a whole.
///
/// Give the field a [RawMentionsController]: its `mentions` are what was
/// chosen, with their places in the text.
///
/// ```dart
/// CyberdeckMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const CyberdeckTextField(labelText: 'Comment'))
/// ```
class CyberdeckMentions extends StatelessWidget {
  /// Suggestions for the text field in [child].
  const CyberdeckMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; null takes [CyberdeckColors.line].
  final Color Function(RawMention mention)? colorOf;

  /// The widget with the text field.
  final Widget child;

  /// The style of the list, over [CyberdeckThemeData.mentionsStyle] and
  /// [CyberdeckThemeData.menuStyle]. Uses only `backgroundColor`,
  /// `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.mentionsStyle, theme.menuStyle];
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.lineText,
        fontWeight: FontWeight.w700,
      ),
      pieceDecoration: (mention) {
        final color = colorOf?.call(mention) ?? c.line;
        return BoxDecoration(
          color: color.withValues(alpha: .16),
          border: Border(bottom: BorderSide(color: color, width: 2)),
        );
      },
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 0,
      surfaceBuilder: (context, list) => _Panel(layers: layers, child: list),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          CyberdeckSpacing.regular,
          CyberdeckSpacing.small,
          CyberdeckSpacing.regular,
          CyberdeckSpacing.tight,
        ),
        child: cyberdeckText(
          context,
          Text(label),
          caps: true,
          inherit: false,
          style: cyberdeckLabelStyle(
            context,
            theme.textTheme.caption.copyWith(color: c.textMuted),
          ),
        ),
      ),
      loadingBuilder: (context) => _Said(
        lead: const CyberdeckSpinner(size: 18),
        words: RawWidgetsLocalizations.of(context).loadingLabel,
      ),
      errorBuilder: _failed,
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states, layers: layers),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size, and how far it stands
// from the line.
const double _width = 300;
const double _lead = 10;

// The list on its panel, with a line from the panel's edge to the sign that was
// typed.
class _Panel extends StatelessWidget {
  const _Panel({required this.layers, required this.child});

  final List<CyberdeckStyle?> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(layers, const {});
    final border = cyberdeckWholeEdge(
      theme,
      cyberdeckBorder(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
    final side = cyberdeckMenuSide(theme, layered);
    final place = RawMentions.placeOf(context);
    final below = place?.side != RawPopoverSide.above;
    final panel = SizedBox(
      width: math.min(
        MediaQuery.textScalerOf(context).scale(_width),
        MediaQuery.sizeOf(context).width - 2 * CyberdeckSpacing.regular,
      ),
      child: cyberdeckRowsPanel(
        context,
        color: layered.backgroundColor ?? c.raised,
        shape: border.copyWith(side: side),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
          child: child,
        ),
      ),
    );
    final padded = Padding(
      padding: EdgeInsets.only(
        top: below ? _lead : 0,
        bottom: below ? 0 : _lead,
      ),
      child: panel,
    );
    if (place == null) return padded;
    return CustomPaint(
      painter: _Lead(place: place, below: below, color: side.color),
      child: padded,
    );
  }
}

// The line between the sign and the panel, a diamond on the panel's edge.
class _Lead extends CustomPainter {
  _Lead({required this.place, required this.below, required this.color})
    : super(repaint: place.surfaceRect);

  final RawPopoverInfo place;
  final bool below;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = place.surfaceRect.value;
    if (box == null) return;
    final x = (place.anchorRect.center.dx - box.left).clamp(
      _lead * 2,
      math.max<double>(_lead * 2, size.width - _lead * 2),
    );
    final paint = Paint()..color = color;
    final edge = below ? _lead : size.height - _lead;
    final tip = below ? 0.0 : size.height;
    canvas.drawRect(
      Rect.fromPoints(Offset(x - 1, tip), Offset(x + 1, edge)),
      paint,
    );
    paintCyberdeckDiamond(canvas, Offset(x, edge), 5, paint);
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Lead old) =>
      old.place != place || old.below != below || old.color != color;
}

// What the list says while a search runs, or when it failed.
class _Said extends StatelessWidget {
  const _Said({required this.lead, required this.words});

  final Widget lead;
  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CyberdeckSpacing.regular,
        vertical: CyberdeckSpacing.medium,
      ),
      child: Row(
        spacing: CyberdeckSpacing.medium,
        children: [
          lead,
          Expanded(
            child: Text(
              words,
              style: theme.textTheme.secondary.copyWith(
                color: theme.colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// What the list says when a search failed, and a line to try again, which the arrow
// keys reach too.
Widget _failed(BuildContext context, RawSearchError failed) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final words = RawWidgetsLocalizations.of(context);
  final ink = failed.focused ? c.onFill : c.text;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Said(
        lead: cyberdeckGlyph(
          context,
          RawGlyph.error,
          size: 18,
          color: c.danger,
        ),
        words: words.searchFailedMessage,
      ),
      MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: failed.retry,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            color: failed.focused ? c.fill : null,
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(
              horizontal: CyberdeckSpacing.regular,
              vertical: CyberdeckSpacing.small,
            ),
            child: Text(
              words.retryButtonLabel,
              style: theme.textTheme.body.copyWith(color: ink),
            ),
          ),
        ),
      ),
    ],
  );
}

// A line of the list as a menu's: what leads it, its name, and what is said under
// it. The chosen one is a block.
class _Line extends StatelessWidget {
  const _Line({
    required this.option,
    required this.states,
    required this.layers,
  });

  final RawMentionOption option;
  final Set<WidgetState> states;
  final List<CyberdeckStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final row = RawStyleOf(layers, states);
    final chosen =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered);
    final ground = row.backgroundColor ?? c.raised;
    final overlaid = row.overlayColor?.resolve(states) != null;
    final ink = chosen && !overlaid ? c.onFill : row.foregroundColor ?? c.text;
    return ConstrainedBox(
      constraints: cyberdeckConstraints(row, minHeight: 40),
      child: ColoredBox(
        color: cyberdeckStateFill(
          row,
          states,
          rest: ground,
          stated: chosen ? c.fill : ground,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.regular,
            vertical: CyberdeckSpacing.small,
          ),
          child: IconTheme.merge(
            data: IconThemeData(size: row.iconSize ?? 18, color: ink),
            child: Row(
              spacing: CyberdeckSpacing.medium,
              children: [
                ?option.leading,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: cyberdeckTextOf(
                          theme.textTheme.body.copyWith(color: ink),
                          row.textStyle,
                        ),
                      ),
                      if (option.subtitle case final said?)
                        Text(
                          said,
                          style: theme.textTheme.secondary.copyWith(
                            color: chosen && !overlaid ? ink : c.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (option.isList)
                  cyberdeckGlyph(
                    context,
                    RawGlyph.chevronEnd,
                    size: 16,
                    color: ink,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
