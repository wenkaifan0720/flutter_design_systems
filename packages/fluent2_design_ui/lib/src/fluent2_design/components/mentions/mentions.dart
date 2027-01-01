/// A list of people after `@` or of commands after `/` in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../icons.dart';
import '../../parts/chosen.dart';
import '../../parts/mobile.dart';
import '../../parts/corners.dart';
import '../../parts/relief.dart';
import '../../parts/search_states.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../icon/icon.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Opens a list while the user types in the text field in [child]: people after `@`, or commands after `/`. The chosen
/// one becomes a coloured piece of the text that is deleted as a whole.
///
/// Give the field a [RawMentionsController]; its `mentions` are the chosen ones and their places in the text.
///
/// ```dart
/// Fluent2Mentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: Fluent2TextArea(semanticLabel: 'Comment', controller: comment))
/// ```
class Fluent2Mentions extends StatelessWidget {
  /// Lists for the text field in [child].
  const Fluent2Mentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; the brand colour when null.
  final Color Function(RawMention mention)? colorOf;

  /// The widget with the text field.
  final Widget child;

  /// The style of the list, over [Fluent2ComponentThemes.mentions] and [Fluent2ThemeData.menuTheme].
  ///
  /// Doesn't use `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  // The list's width at the reader's normal text size.
  static const double _width = 280;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final look = Fluent2StyleOf([
      style,
      t.components.mentions,
      t.menuTheme,
    ], const {});
    Color tint(RawMention mention) => switch (colorOf?.call(mention)) {
      null => c.brandBackground2,
      final given => Color.lerp(
        c.neutralBackground1,
        given,
        t.isDark ? .24 : .12,
      )!,
    };
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pieceStyle: (mention) => TextStyle(
        color: switch (colorOf?.call(mention)) {
          null => c.brandForeground2,
          final given => RawPalette.readableTone(
            given,
            on: [tint(mention)],
            ratio: 4.5,
          ),
        },
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: tint(mention),
        borderRadius: BorderRadius.circular(t.radiusSmall),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * t.spacing.m,
        ),
        child: fluent2MenuPlate(
          t,
          look,
          fill: look.backgroundColor ?? c.neutralBackground1,
          side: fluent2Border(
            t,
            look,
            fluent2FloatingLine(t, fluent2Shadows(look, t.shadows.shadow16)),
          ),
          radius: BorderRadius.circular(t.radiusMedium),
          shape: look.outline(t, RawCorner.small),
          shadows: fluent2Shadows(look, t.shadows.shadow16),
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(
                Fluent2ChromeMetrics.menuPadding +
                    Fluent2ChromeMetrics.hairline,
              ),
          clip: true,
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: t.spacing.s,
          vertical: t.spacing.sNudge,
        ),
        child: Text(label, style: t.caption1Strong.c(c.neutralForeground3)),
      ),
      loadingBuilder: fluent2SearchLoading,
      errorBuilder: fluent2SearchFailed,
      optionBuilder: (context, option, states) => _Line(option, states, look),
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// A row of the list, as a menu's: what leads it, its name and what is said
// under it, and a chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states, this.look);

  final RawMentionOption option;
  final Set<WidgetState> states;
  final Fluent2StyleOf look;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    // The row the arrow keys are on steps as one under the pointer.
    final press = states.contains(WidgetState.pressed)
        ? Fluent2Press.pressed
        : states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.selected)
        ? Fluent2Press.hover
        : Fluent2Press.rest;
    final ink = look.foregroundColor ?? c.neutralForeground1;
    final subtitle = option.subtitle;
    return Container(
      constraints: BoxConstraints(
        minHeight: Fluent2Layout.controlExtent(
          context,
          Fluent2Mobile.menuRow(t),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: t.spacing.s,
        vertical: subtitle == null ? t.spacing.xs : t.spacing.sNudge,
      ),
      decoration: BoxDecoration(
        color:
            fluent2WinRowFill(t, press, chosen: false) ??
            fluent2RowFill(
              c,
              press,
              chosen: false,
              resting: c.neutralBackground1.withValues(alpha: 0),
            ),
        borderRadius: BorderRadius.circular(t.radiusMedium),
      ),
      child: Row(
        spacing: t.spacing.s,
        children: [
          if (option.leading case final leading?)
            fluent2IconSlot(
              leading,
              size: 20,
              color: c.neutralForeground2,
              active: press == Fluent2Press.hover && !fluent2OnWindows(t),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.title, style: t.body1.merge(look.textStyle).c(ink)),
                if (subtitle != null)
                  Text(subtitle, style: t.caption1.c(c.neutralForeground3)),
              ],
            ),
          ),
          if (option.isList)
            Icon(
              Fluent2Icons.chevronRight16,
              size: 16,
              color: c.neutralForeground3,
            ),
        ],
      ),
    );
  }
}
