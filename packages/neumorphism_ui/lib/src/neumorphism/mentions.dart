// Mentions and commands in a text field: people after `@`, something to insert after `/`, chosen from a raised panel at
// the caret's line.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/panel.dart';
import 'helpers/searching.dart';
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
/// NeumorphicMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: NeumorphicTextField(labelText: 'Comment', controller: comment))
/// ```
class NeumorphicMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const NeumorphicMentions({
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

  /// The style; it overrides [NeumorphicThemeData.mentionsStyle] and [NeumorphicThemeData.menuStyle]. It is for the
  /// list that opens.
  final NeumorphicStyle? style;

  /// The widget that contains the text field.
  final Widget child;

  // The panel's width at the reader's normal text size.
  static const double _width = 304;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final over = style == null && t.mentionsStyle == null
        ? null
        : NeumorphicStyle.layered([style, t.mentionsStyle]);
    // A row's own share of the style: its outline and its size are the panel's.
    final row = over == null
        ? null
        : NeumorphicStyle(
            foregroundColor: over.foregroundColor,
            textStyle: over.textStyle,
            iconSize: over.iconSize,
          );
    return RawMentions(
      triggers: triggers,
      // The pointer's row and the keys' place are one, as in a field's own list.
      highlightFollowsPointer: true,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.pigmentTextOnTint,
        fontWeight: FontWeight.w600,
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: colorOf?.call(mention).withValues(alpha: .13) ?? c.wash,
        borderRadius: BorderRadius.circular(t.shapes.least),
      ),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      // As a popover's.
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: NeumorphicPanel(
          presence: RawMentions.placeOf(context)!.animation,
          side: RawMentions.placeOf(context)!.side,
          padding: const EdgeInsets.all(neumorphicMenuInset),
          style: over,
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        child: Text(label, style: t.textTheme.micro),
      ),
      loadingBuilder: neumorphicSearching,
      errorBuilder: (context, failure) => neumorphicSearchFailed(
        failure,
        list: const (panel: neumorphicMenuInset, row: 10),
      ),
      optionBuilder: (context, option, states) => NeumorphicPanelRow(
        label: Text(option.title),
        note: option.subtitle == null ? null : Text(option.subtitle!),
        icon: option.leading,
        iconRoom: 36,
        states: states,
        submenu: option.isList,
        reserveIconSpace: false,
        style: row,
      ),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
