/// Mentions and commands in a text field, such as people after `@`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show CarbonSpinner;
import 'icons.dart';
import 'layer.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Lets people mention somebody with `@`, or insert something with `/`, in the text field in [child]. Typing such a
/// sign opens a list of what it offers.
///
/// A mention is one unit in the text: one Backspace removes it. Give the field a [RawMentionsController] to read the
/// mentions and where they are.
///
/// ```dart
/// CarbonMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: CarbonTextField(labelText: 'Comment', maxLines: 3, controller: comment))
/// ```
///
/// {@category Forms}
class CarbonMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const CarbonMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The characters that open a list, such as @, and what each list offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a mention; null uses blue. It is changed as far as needed to be easy to read.
  final Color Function(RawMention mention)? colorOf;

  /// What holds the text field.
  final Widget child;

  /// The style of the list, over [CarbonThemeData.mentionsStyle] and [CarbonThemeData.menuStyle], as
  /// [CarbonMenu.style].
  final CarbonStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 288;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.mentionsStyle, theme.menuStyle];
    final layered = RawStyleOf(layers, const {});
    // A piece's plane and words: the blue tag's, or the app's own colour made
    // light on the layer it lies on.
    Color plane(RawMention mention) => switch (colorOf?.call(mention)) {
      null => c.tagBackgroundBlue,
      final given => CarbonColors.mix(
        given,
        c.brightness == Brightness.dark ? .32 : .16,
        CarbonLayer.nextOf(context),
      ),
    };
    Widget line(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing05,
        vertical: CarbonSpacing.spacing03,
      ),
      child: child,
    );
    final quiet = theme.textTheme.bodyCompact01.copyWith(
      color: c.textSecondary,
    );
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pieceStyle: (mention) => TextStyle(
        color: switch (colorOf?.call(mention)) {
          null => c.tagColorBlue,
          final given => RawPalette.readableTone(
            given,
            on: [plane(mention)],
            ratio: 4.5,
          ),
        },
      ),
      // Carbon's inline snippet: a plane behind the words, its corners 4.
      pieceDecoration: (mention) => BoxDecoration(
        color: plane(mention),
        borderRadius: BorderRadius.circular(4),
      ),
      motion: RawMotion.spring(
        dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
        stiffness: CarbonMotion.of(context).panelSpring.stiffness,
      ),
      surfaceBuilder: (context, list) {
        final place = RawMentions.placeOf(context)!;
        return SizedBox(
          width: math.min(
            carbonRem(context, _width),
            MediaQuery.sizeOf(context).width - 2 * CarbonSpacing.spacing05,
          ),
          child: CarbonPanelReveal(
            animation: place.animation,
            below: place.side != RawPopoverSide.above,
            child: CarbonPanel(style: layered, child: list),
          ),
        );
      },
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          CarbonSpacing.spacing05,
          CarbonSpacing.spacing03,
          CarbonSpacing.spacing05,
          CarbonSpacing.spacing02,
        ),
        child: Text(
          label,
          style: theme.textTheme.headingCompact01.copyWith(
            color: c.textSecondary,
          ),
        ),
      ),
      loadingBuilder: (context) => line(
        Row(
          spacing: CarbonSpacing.spacing04,
          children: [
            const CarbonSpinner(size: 16),
            Flexible(child: Text(words.loadingLabel, style: quiet)),
          ],
        ),
      ),
      errorBuilder: (context, failure) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list says it as it appears; the row would say it twice.
          ExcludeSemantics(
            child: line(Text(words.searchFailedMessage, style: quiet)),
          ),
          ExcludeFocus(
            child: RawButton(
              onPressed: failure.retry,
              semanticLabel: words.retryButtonLabel,
              builder: (context, states, _) => CarbonMenuRow(
                styles: layers,
                label: words.retryButtonLabel,
                highlighted:
                    failure.focused || states.contains(WidgetState.hovered),
              ),
            ),
          ),
        ],
      ),
      optionBuilder: (context, option, states) => CarbonMenuRow(
        styles: layers,
        label: option.title,
        focused: states.contains(WidgetState.focused),
        isOption: true,
        highlighted: states.contains(WidgetState.hovered),
        leading: option.leading,
        trailing: option.isList
            ? carbonGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 16,
                color: c.iconSecondary,
              )
            : null,
        content: option.subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(
                    option.subtitle!,
                    style: theme.textTheme.helperText01.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
