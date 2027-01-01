/// Mentions after `@` and commands after `/` in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/searching.dart';
import '../helpers/styled.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show
        RawMention,
        RawMentionOption,
        RawMentionTrigger,
        RawMentionsController,
        RawMentionsEditor;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing the sign of one of the [triggers] opens a list at that line. What is chosen becomes one piece of the text,
/// which one Backspace removes. Give the field a [RawMentionsController]; its `mentions` are the pieces, with their
/// places in the text. Any other text editor is an [editor].
///
/// ```dart
/// MinimalMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: MinimalTextArea(labelText: 'Comment', controller: comment))
/// ```
class MinimalMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const MinimalMentions({
    super.key,
    required this.triggers,
    this.editor,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The text editor in [child], such as one for formatted text; null for a field of this package.
  final RawMentionsEditor? editor;

  /// The colour of a mention, made lighter or darker until it can be read; null uses the accent colour. An [editor] draws its own.
  final Color Function(RawMention mention)? colorOf;

  /// The text field, or a widget around it.
  final Widget child;

  /// The style of its list, over [MinimalComponentThemes.mentions] and [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  // The panel's width at the reader's normal text size.
  static const double _width = 280;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final own = t.components.mentions;
    final panel = style == null
        ? own
        : own == null
        ? style
        : own.merge(style);
    Color tint(RawMention mention) => switch (colorOf?.call(mention)) {
      null => Color.alphaBlend(t.primarySubtle, t.card),
      final given => Color.lerp(
        t.card,
        given,
        t.isLightAppearance ? .12 : .24,
      )!,
    };
    return RawMentions(
      triggers: triggers,
      editor: editor,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          colorOf?.call(mention) ?? t.primaryText,
          on: [tint(mention)],
          ratio: 4.5,
        ),
        fontWeight: FontWeight.w500,
      ),
      pieceDecoration: (mention) =>
          minimalFrame(t.shapes.mark, fill: tint(mention)),
      // As the list of a MinimalSelect.
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return minimalKitArrival(
          context,
          place.animation,
          place.side,
          MinimalKitPanel(
            style: panel,
            padding: const EdgeInsets.all(MinimalSpacing.s4),
            width: math.min(
              MediaQuery.textScalerOf(context).scale(_width),
              MediaQuery.sizeOf(context).width - 2 * MinimalSpacing.s12,
            ),
            child: list,
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          MinimalSpacing.s8,
          MinimalSpacing.s4,
          MinimalSpacing.s8,
          MinimalSpacing.s4,
        ),
        child: Text(label, style: t.caption.c(t.mutedForeground)),
      ),
      loadingBuilder: minimalSearching,
      errorBuilder: (context, failed) =>
          minimalSearchFailed(context, failed, style: panel),
      optionBuilder: (context, option, states) => _Line(option, states, panel),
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
      ..add(ObjectFlagProperty<RawMentionsEditor>.has('editor', editor))
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// A row of the panel: what leads it, its name and what is said under it, and a
// chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states, this.style);

  final RawMentionOption option;
  final Set<WidgetState> states;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final subtitle = option.subtitle;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minimalTapTargetHeight(context)),
      child: MinimalKitRow(
        states: states,
        style: style,
        leading: option.leading,
        trailing: option.isList
            ? MinimalGlyph(
                RawGlyph.chevronEnd,
                size: MinimalIconSize.i16,
                color: t.textTertiary,
              )
            : null,
        label: subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(subtitle, style: t.caption.c(t.mutedForeground)),
                ],
              ),
      ),
    );
  }
}
