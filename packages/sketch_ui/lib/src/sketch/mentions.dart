/// Sketch's mentions and commands in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/menu.dart';
import 'parts/searching.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions in the text field in [child]: people after `@`, or something to insert after `/`.
///
/// Typing one of the signs of [triggers] opens a list, which gets shorter as the user types on. The arrow keys move
/// through it, Enter, Tab or a press chooses, and Escape closes it. One Backspace removes a whole mention.
///
/// Give the field a [RawMentionsController]; its `mentions` are the chosen ones, with their places in the text.
///
/// ```dart
/// SketchMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: SketchTextField(labelText: 'Comment', controller: comment))
/// ```
///
/// {@category Forms}
class SketchMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const SketchMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; null uses the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// The style; it overrides [SketchThemeData.mentionsStyle]. It is for the list that opens.
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// The widget that contains the text field.
  final Widget child;

  // The sheet's width at the reader's normal text size.
  static const double _width = 296;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.mentionsStyle];
    final layered = RawStyleOf(layers, const {});
    Color colour(RawMention mention) => colorOf?.call(mention) ?? c.accent;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: colour(mention),
        fontWeight: theme.textTheme.strong.fontWeight,
        fontVariations: theme.textTheme.strong.fontVariations,
      ),
      pieceDecoration: (mention) => _PieceDecoration(
        color: colour(mention),
        seed: sketchSeed(mention.text),
        roughness: theme.effects.line,
      ),
      motion: RawMotion.spring(
        dampingRatio: SketchMotion.of(context).panelSpring.dampingRatio,
        stiffness: SketchMotion.of(context).panelSpring.stiffness,
      ),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * SketchSpacing.regular,
          ),
          child: SketchPanelReveal(
            animation: place.animation,
            below: place.side != RawPopoverSide.above,
            child: SketchPanel(
              seed: 0x6d656e74,
              style: layered,
              padding: sketchPadding(
                layered,
                context,
                const EdgeInsets.all(SketchSpacing.tight),
              ),
              child: list,
            ),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          SketchSpacing.medium,
          SketchSpacing.small,
          SketchSpacing.medium,
          SketchSpacing.tight,
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
        ),
      ),
      loadingBuilder: sketchSearching,
      errorBuilder: sketchSearchFailed,
      optionBuilder: (context, option, states) {
        final subtitle = option.subtitle;
        final here = states.contains(WidgetState.focused);
        return SketchMenuRow(
          label: option.title,
          leading: switch (option.leading) {
            null => null,
            final sign => sketchIconSlot(sign),
          },
          // What Enter takes always shows, whatever opened the list.
          highlighted: here,
          hovered: states.contains(WidgetState.hovered),
          styles: layers,
          trailing: option.isList
              ? sketchGlyph(context, RawGlyph.chevronEnd, color: c.textMuted)
              : null,
          content: subtitle == null
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
        );
      },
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
      ..add(ObjectFlagProperty.has('colorOf', colorOf))
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// A piece of the text: a light rub of its pencil under the words, and a line
// drawn along their foot.
class _PieceDecoration extends Decoration {
  const _PieceDecoration({
    required this.color,
    required this.seed,
    required this.roughness,
  });

  final Color color;
  final int seed;
  final double roughness;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PiecePainter(this);

  @override
  bool operator ==(Object other) =>
      other is _PieceDecoration &&
      other.color == color &&
      other.seed == seed &&
      other.roughness == roughness;

  @override
  int get hashCode => Object.hash(color, seed, roughness);
}

class _PiecePainter extends BoxPainter {
  _PiecePainter(this.decoration);

  final _PieceDecoration decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = Offset.zero & size;
    final rub = Path();
    SketchPencil.box(
      decoration.seed,
      rect,
      wobble: 1.2 * decoration.roughness,
      overshoot: 0,
      fill: rub,
    );
    final foot = Path();
    SketchPencil.stroke(
      foot,
      SketchRandom(decoration.seed),
      rect.bottomLeft + const Offset(1, -1),
      rect.bottomRight + const Offset(-1, -1),
      1 * decoration.roughness,
      0,
    );
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..drawPath(rub, Paint()..color = decoration.color.withValues(alpha: 0.12))
      ..drawPath(
        foot,
        Paint()
          ..color = decoration.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }
}
