/// A notice standing in the page's flow, in Ledger's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';

/// What a [LedgerBanner] says: news, a thing done, a thing to mind, or a
/// thing gone wrong.
enum LedgerBannerTone {
  /// News (a statement is ready): the text colour.
  note,

  /// A thing done (the transfer cleared): the green.
  done,

  /// A thing to mind (a bill due before payday): the amber.
  mind,

  /// A thing gone wrong (the card was declined): the vermilion.
  wrong,
}

/// A notice in the page's flow (a statement ready, a card declined): the raised
/// paper in the rule with a stroke of its [tone] down its reading start, the
/// tone's glyph, [title] in the medium and [text] in the secondary text colour;
/// [actionLabel] a text button under them (pressing it calls [onAction]),
/// [onDismiss] the ringed close at its end. A screen reader hears it as it
/// appears when it is [LedgerBannerTone.wrong] or [LedgerBannerTone.mind].
///
/// ```dart
/// LedgerBanner(title: Text('Your October statement is ready'), tone: LedgerBannerTone.note, actionLabel: Text('Open'), onAction: () {})
/// ```
class LedgerBanner extends StatelessWidget {
  // The glyph's middle set on the first line's cap height: its box dropped a
  // point below the line's top.
  static const double _glyphDrop = 1;

  /// A notice titled [title].
  const LedgerBanner({
    required this.title,
    this.text,
    this.tone = LedgerBannerTone.note,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.style,
    super.key,
  }) : assert((actionLabel == null) == (onAction == null));

  /// What happened.
  final Widget title;

  /// The line under it.
  final Widget? text;

  /// What kind of notice it is.
  final LedgerBannerTone tone;

  /// The text of the action under it.
  final Widget? actionLabel;

  /// What the action does.
  final VoidCallback? onAction;

  /// What its close does; null shows none.
  final VoidCallback? onDismiss;

  /// The banner's look, over `components.banner`. Its `foreground` is its
  /// title's colour and `textStyle` its title's; a [LedgerBannerTone.wrong] banner
  /// is in the `error` state. The tone's stroke and glyph keep their colours: they
  /// carry its meaning.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('title', title))
      ..add(ledgerSlotProperty('text', text, defaultValue: null))
      ..add(EnumProperty<LedgerBannerTone>('tone', tone))
      ..add(ledgerSlotProperty('actionLabel', actionLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final (stroke, role, glyph) = switch (tone) {
      LedgerBannerTone.note => (t.textPrimary, RawGlyph.info, LucideIcons.info),
      LedgerBannerTone.done => (
        t.moneyIn,
        RawGlyph.success,
        LucideIcons.circleCheck,
      ),
      LedgerBannerTone.mind => (
        t.warning,
        RawGlyph.warning,
        LucideIcons.triangleAlert,
      ),
      LedgerBannerTone.wrong => (
        t.danger,
        RawGlyph.error,
        LucideIcons.circleAlert,
      ),
    };
    final urgent =
        tone == LedgerBannerTone.wrong || tone == LedgerBannerTone.mind;
    final close = onDismiss;
    final so = LedgerStyleOf(
      [style, t.components.banner],
      {if (tone == LedgerBannerTone.wrong) WidgetState.error},
    );
    final ground = so.paper(
      BoxDecoration(
        color: t.surface,
        borderRadius: ledgerRadius(t, so, RawCorner.medium),
        border: Border.all(color: t.border),
      ),
    );
    return Semantics(
      container: true,
      liveRegion: urgent,
      child: so.bounded(
        DecoratedBox(
          decoration: ground,
          child: ClipRRect(
            borderRadius:
                ground.borderRadius ?? ledgerStep(t, RawCorner.medium),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _stroke,
                    child: ColoredBox(color: stroke),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          so.padding(Directionality.of(context)) ??
                          const EdgeInsetsDirectional.fromSTEB(
                            LedgerSpacing.s12,
                            LedgerSpacing.s12,
                            LedgerSpacing.s4,
                            LedgerSpacing.s12,
                          ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: LedgerSpacing.s10,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: _glyphDrop),
                            child: LedgerRoleGlyph(
                              role,
                              glyph,
                              size: so.iconSize ?? LedgerIconSize.i18,
                              color: stroke,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: LedgerSpacing.s2,
                              children: [
                                ledgerText(
                                  title,
                                  style: so.textStyleIn(
                                    t.rowTitle,
                                    so.foregroundColor ?? t.textPrimary,
                                  ),
                                ),
                                if (text case final line?)
                                  ledgerText(
                                    line,
                                    style: t.bodySmall.colored(t.textSecondary),
                                  ),
                                if (actionLabel case final act?)
                                  LedgerButton.text(
                                    act,
                                    size: LedgerButtonSize.small,
                                    onPressed: onAction,
                                  ),
                              ],
                            ),
                          ),
                          if (close != null)
                            LedgerIconButton(
                              const LedgerRoleGlyph(
                                RawGlyph.close,
                                LucideIcons.x,
                              ),
                              semanticLabel: RawWidgetsLocalizations.of(context)
                                  .closeButtonLabel,
                              size: LedgerIconButtonSize.small,
                              tapAlignment: AlignmentDirectional.topEnd,
                              onPressed: close,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _stroke = 3;
}
