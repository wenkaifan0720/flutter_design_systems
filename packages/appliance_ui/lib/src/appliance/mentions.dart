/// [ApplianceMentions], for names after `@` and commands after `/` in a text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'menus.dart';
import 'select.dart';
import 'shared/glyphs.dart';
import 'shared/search_lines.dart';
import 'shared/slot.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Names after `@` and commands after `/` in the text field in [child].
///
/// One of the signs in [triggers] opens a list that gets shorter while the user types. The arrow keys with Enter or
/// Tab, or a press, choose, and Escape closes the list. A chosen name is one piece of the text: Backspace deletes all
/// of it.
///
/// Give the field a [RawMentionsController] to read the chosen ones from its `mentions`.
///
/// ```dart
/// ApplianceMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const ApplianceTextField(labelText: 'Comment'))
/// ```
class ApplianceMentions extends StatelessWidget {
  /// Mentions for the text field in [child].
  const ApplianceMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a chosen name; null uses the accent colour.
  final Color Function(RawMention mention)? colorOf;

  /// The text field, or a widget with it.
  final Widget child;

  /// The style of the list, over [ApplianceThemeData.mentionsStyle] and [ApplianceThemeData.menuStyle].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.signalText,
        fontWeight: FontWeight.w600,
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: (colorOf?.call(mention) ?? c.signal).withValues(alpha: .16),
        borderRadius: const BorderRadius.all(Radius.circular(3)),
      ),
      highlightFollowsPointer: true,
      motion: theme.motion.lid,
      closeMotion: applianceListCloses(theme.motion),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * ApplianceSpacing.regular,
          ),
          child: ApplianceMenuReveal(
            animation: place.animation,
            below: place.side != RawPopoverSide.above,
            child: ApplianceMenuPlate(scroll: false, style: own, child: list),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ApplianceSpacing.medium,
          ApplianceSpacing.small,
          ApplianceSpacing.medium,
          ApplianceSpacing.tight,
        ),
        child: applianceSlot(
          Text(label),
          theme.textTheme.legend.copyWith(color: c.textMuted),
          (words, style) => Text(words, style: style),
        ),
      ),
      loadingBuilder: applianceSearching,
      errorBuilder: applianceSearchFailed,
      optionBuilder: (context, option, states) => ApplianceMenuRow(
        style: own,
        // One of a list, as a suggestion under a field is.
        selected: false,
        states: states,
        leading: option.leading,
        trailing: option.isList
            ? applianceGlyph(context, RawGlyph.chevronEnd, size: 16)
            : null,
        label: option.subtitle == null
            ? Text(option.title)
            : Padding(
                // Two lines, with room over and under them.
                padding: const EdgeInsets.symmetric(
                  vertical: ApplianceSpacing.tight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title),
                    Text(
                      option.subtitle!,
                      style: theme.textTheme.secondary.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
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
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size.
const double _width = 300;
