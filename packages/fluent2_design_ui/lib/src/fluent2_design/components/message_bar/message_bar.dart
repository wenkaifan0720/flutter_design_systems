import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// What a [Fluent2MessageBar] tells, Fluent's `intent`: [info] (the
/// default, the neutral grey), [success], [warning], [error].
enum Fluent2MessageIntent {
  /// The neutral grey, for news.
  info,

  /// Success's green, for something done.
  success,

  /// Warning's amber, for something to watch.
  warning,

  /// Danger's red, for something that failed.
  error;

  /// The tone its tint, border and glyph are drawn in.
  Fluent2Tone get tone => switch (this) {
    info => Fluent2Tone.informative,
    success => Fluent2Tone.success,
    warning => Fluent2Tone.warning,
    error => Fluent2Tone.danger,
  };

  /// Its glyph, Fluent's `getIntentIcon`.
  IconData get glyph => switch (this) {
    info => Fluent2Icons.infoFilled,
    success => Fluent2Icons.checkmarkCircleFilled,
    warning => Fluent2Icons.warningFilled,
    error => Fluent2Icons.diamondDismissFilled,
  };

  /// What a screen reader says for its glyph, in [words]' language.
  String spokenIn(Fluent2Localizations words) => switch (this) {
    info => words.information,
    success => words.success,
    warning => words.warning,
    error => words.error,
  };
}

/// How a message bar lays its parts, Fluent's `layout`: [singleline] the
/// glyph, the text and the acts on one 36 line; [multiline] the text
/// wrapping beside the glyph with the acts under them at the end; [auto]
/// (the default) one line when it all fits, else the two.
enum Fluent2MessageLayout {
  /// One line while it fits, more when not.
  auto,

  /// One line, its actions at its end.
  singleline,

  /// Its body under its title, its actions under that.
  multiline,
}

/// Fluent 2's MessageBar: a standing message in the page's flow, on its
/// [intent]'s tint inside its border (the neutral layer for info), its
/// glyph in the tone's text colour, an optional [title] in body1Strong running
/// into its [body] in body1, then its [actions] (Fluent's
/// `MessageBarActions`, medium buttons) and the dismiss ([onDismiss]).
/// For a state that holds (offline, storage nearly full, a file shared
/// read-only), never a moment's news (that is a toast). Spoken as it
/// appears, a live region.
///
/// ```dart
/// Fluent2MessageBar(intent: Fluent2MessageIntent.warning, title: Text('Storage almost full'), body: Text('9.2 GB of 10 GB used.'), actions: [Fluent2Button(onPressed: manage, child: Text('Manage'))])
/// ```
class Fluent2MessageBar extends StatelessWidget {
  /// A message bar: [title] and [body] in [intent]'s tint.
  const Fluent2MessageBar({
    required this.body,
    this.title,
    this.intent = Fluent2MessageIntent.info,
    this.actions = const [],
    this.onDismiss,
    this.layout = Fluent2MessageLayout.auto,
    this.square = false,
    this.icon,
    this.dismissLabel,
    this.style,
    super.key,
  });

  /// The message's words.
  final Widget body;

  /// The bold words leading the body.
  final Widget? title;

  /// Fluent's `intent`: what the message tells.
  final Fluent2MessageIntent intent;

  /// The acts (buttons) after the text, the primary last.
  final List<Widget> actions;

  /// Dismisses the message; null draws no dismiss.
  final VoidCallback? onDismiss;

  /// Fluent's `layout`: one line, several, or picked by the space.
  final Fluent2MessageLayout layout;

  /// Square corners (Fluent's `shape: square`), for a bar spanning a
  /// pane's top edge.
  final bool square;

  /// The glyph; null wears the intent's.
  final Widget? icon;

  /// What a screen reader says for the dismiss; null is "Dismiss" in the
  /// app's language.
  final String? dismissLabel;

  /// The width the acts are reckoned to take on one line: each act at a
  /// medium button's least width, 12 apart.
  static double actionsReach(int count) =>
      count == 0 ? 0 : count * 96 + (count - 1) * Fluent2Spacing.m;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.messageBar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.messageBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final tone = t.tone(intent.tone);
    // On Windows, WinUI's InfoBar (`InfoBar_themeresources.xaml`): the
    // severity's background (`SystemFillColor*Background`) in
    // `CardStrokeColorDefault`, at least 48 tall, 16 in, its glyph the
    // severity's disc (`SystemFillColor*`, the attention one the accent)
    // with the mark in `TextFillColorInverse`, 14 to the words.
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final ink = win?.textFillColorPrimary ?? t.textPrimary;
    final start = win == null ? t.spacing.m : 14.0;
    final gap = win == null ? t.spacing.s : 12.0;
    final nudge = win == null ? t.spacing.mNudge : 14.0;
    // On Windows the message stands 12 after the title
    // (`InfoBarMessageHorizontalOrientationMargin`), not a space.
    final words = TextSpan(
      children: [
        if (title != null)
          fluent2Span(
            context,
            title!,
            style: t.body1Strong.c(ink),
            after: win == null ? ' ' : '',
          ),
        if (title != null && win != null)
          const WidgetSpan(child: SizedBox(width: 12)),
        fluent2Span(context, body, style: t.body1.c(ink)),
      ],
    );
    // What the bar says, for the measure and the reader: the gap a space.
    final said = TextSpan(
      children: [
        if (title != null)
          TextSpan(
            text: '${fluent2PlainText(title) ?? ''} ',
            style: t.body1Strong,
          ),
        TextSpan(text: fluent2PlainText(body) ?? '', style: t.body1),
      ],
    );
    final own = Fluent2Localizations.of(context);
    final Widget glyph;
    if (win != null) {
      final disc = switch (intent) {
        Fluent2MessageIntent.info => Fluent2WinAccent.of(t).fill,
        Fluent2MessageIntent.success => win.systemFillColorSuccess,
        Fluent2MessageIntent.warning => win.systemFillColorCaution,
        Fluent2MessageIntent.error => win.systemFillColorCritical,
      };
      final own = icon;
      glyph = Semantics(
        label: intent.spokenIn(Fluent2Localizations.of(context)),
        child: own != null
            ? fluent2IconSlot(own, size: 20, color: disc)
            : SizedBox.square(
                dimension: 20,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: win.textFillColorInverse,
                      ),
                    ),
                    Icon(
                      switch (intent) {
                        Fluent2MessageIntent.info => Fluent2Icons.infoFilled,
                        Fluent2MessageIntent.success =>
                          Fluent2Icons.checkmarkCircleFilled,
                        Fluent2MessageIntent.warning =>
                          Fluent2Icons.errorCircleFilled,
                        Fluent2MessageIntent.error =>
                          Fluent2Icons.dismissCircleFilled,
                      },
                      size: 20,
                      color: disc,
                    ),
                  ],
                ),
              ),
      );
    } else {
      glyph = Semantics(
        label: intent.spokenIn(own),
        child: fluent2IconSlot(
          icon ?? Fluent2Icon(intent.glyph),
          size: 20,
          color: tone.foreground,
        ),
      );
    }
    final dismiss = onDismiss == null
        ? null
        : Fluent2IconButton(
            const Fluent2Icon(Fluent2Icons.dismiss),
            semanticLabel: dismissLabel ?? own.dismiss,
            appearance: Fluent2ButtonAppearance.transparent,
            onPressed: onDismiss,
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: LayoutBuilder(
        builder: (context, box) {
          var multi = layout == Fluent2MessageLayout.multiline;
          if (layout == Fluent2MessageLayout.auto) {
            // Measured as the Text below lays it: under the ambient
            // default style, its width rounded up, so a line that only
            // just fits never ends in an ellipsis.
            final ambient = DefaultTextStyle.of(context);
            final painter = TextPainter(
              text: TextSpan(style: ambient.style, children: [said]),
              maxLines: 1,
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textWidthBasis: ambient.textWidthBasis,
              textHeightBehavior: ambient.textHeightBehavior,
            )..layout();
            final reach =
                start +
                20 +
                gap +
                painter.width.ceilToDouble() +
                t.spacing.m +
                actionsReach(actions.length) +
                (actions.isEmpty ? 0 : t.spacing.m) +
                (dismiss == null ? 0 : 32 + t.spacing.m) +
                2;
            painter.dispose();
            multi = reach > box.maxWidth;
          }
          final text = Text.rich(
            words,
            semanticsLabel: win == null ? null : said.toPlainText(),
            maxLines: multi ? null : 1,
            overflow: multi ? null : TextOverflow.ellipsis,
          );
          final Widget content;
          if (multi) {
            // The glyph, the first line of words and the dismiss share one
            // band, each centred in it: the line with its 10 above and
            // below, or the dismiss's face when that is taller (32, the
            // whole target, the floor, under a finger), however many lines
            // follow and
            // however large the words.
            final ambient = DefaultTextStyle.of(context);
            final probe = TextPainter(
              text: TextSpan(text: ' ', style: ambient.style),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textHeightBehavior: ambient.textHeightBehavior,
            )..layout();
            final line = probe.height;
            probe.dispose();
            final face = dismiss == null
                ? 0.0
                : Fluent2Layout.controlExtent(context, 32);
            final band = math.max(line + 2 * nudge, face);
            final wordsTop = (band - line) / 2;
            final glyphTop = (band - 20) / 2;
            final dismissTop = (band - face) / 2;
            content = Padding(
              padding: EdgeInsetsDirectional.only(start: start),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: glyphTop),
                        child: glyph,
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: wordsTop,
                            end: t.spacing.m,
                            bottom: actions.isEmpty ? nudge : 0,
                          ),
                          child: text,
                        ),
                      ),
                      if (dismiss != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: dismissTop,
                            end: t.spacing.m,
                          ),
                          child: dismiss,
                        ),
                    ],
                  ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        top: t.spacing.mNudge,
                        bottom: t.spacing.s,
                        end: t.spacing.m,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: t.spacing.m,
                        runSpacing: t.spacing.s,
                        children: actions,
                      ),
                    ),
                ],
              ),
            );
          } else {
            // The acts stand in Fluent's 36 band (a small button 6 from its
            // top and foot). Where an app raises the touch floor past a small
            // button, an act's face under a finger is the floor, taller than
            // the band: the bar holds it as far from its top and foot as
            // from its end.
            final hold =
                actions.isNotEmpty &&
                    Fluent2Layout.controlExtent(context, 24) > 24
                ? t.spacing.m
                : 0.0;
            content = Padding(
              padding: EdgeInsetsDirectional.only(
                start: start,
                top: hold,
                bottom: hold,
              ),
              child: Row(
                children: [
                  glyph,
                  SizedBox(width: gap),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: t.spacing.m),
                      child: text,
                    ),
                  ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: t.spacing.m),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: t.spacing.m,
                        children: actions,
                      ),
                    ),
                  if (dismiss != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: t.spacing.m),
                      child: dismiss,
                    ),
                ],
              ),
            );
          }
          return Container(
            constraints: BoxConstraints(
              minHeight: win == null ? 36 : Fluent2WinMetrics.infoBarMinHeight,
            ),
            decoration: BoxDecoration(
              color: win == null
                  ? tone.tint
                  : switch (intent) {
                      Fluent2MessageIntent.info =>
                        win.systemFillColorAttentionBackground,
                      Fluent2MessageIntent.success =>
                        win.systemFillColorSuccessBackground,
                      Fluent2MessageIntent.warning =>
                        win.systemFillColorCautionBackground,
                      Fluent2MessageIntent.error =>
                        win.systemFillColorCriticalBackground,
                    },
              borderRadius: BorderRadius.circular(
                square ? Fluent2Radius.none : t.radiusMedium,
              ),
              border: Border.all(
                color: win?.cardStrokeColorDefault ?? tone.border,
              ),
            ),
            child: content,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('body', body))
      ..add(fluent2WidgetProperty('title', title, defaultValue: null))
      ..add(
        EnumProperty<Fluent2MessageIntent>(
          'intent',
          intent,
          defaultValue: Fluent2MessageIntent.info,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDismiss', onDismiss))
      ..add(
        EnumProperty<Fluent2MessageLayout>(
          'layout',
          layout,
          defaultValue: Fluent2MessageLayout.auto,
        ),
      )
      ..add(FlagProperty('square', value: square, ifTrue: 'square'))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null));
  }
}
