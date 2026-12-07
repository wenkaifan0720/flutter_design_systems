import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCorner;

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/face.dart';
import '../../parts/footer_band.dart';
import '../../parts/measure.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// The page's persistent footer: a [summary] figure with its [detail] under
/// it at the start and the one act ([label], a [FrostedButton] in the text colour) at
/// the end, standing in the footer band a screen carries (the canvas, the
/// page fading into it above; the Review page's "Transfer $500.00").
/// Placed outside a screen's footer it draws that band itself: the canvas,
/// 16 in at the sides, 12 over the act and the safe area under it. Floating
/// it stands off the edges on a tile of the high glass. Once the text is
/// large (1.2) or the space narrow (under 320) the summary stands over the
/// act. While [busy] the act reads "Working…" and takes no press, announced
/// as it changes. Without a summary the act takes the whole width.
///
/// ```dart
/// FrostedActionBar(summary: Text('\$500.00'), detail: Text('To Maren Holt · arrives Thursday'), label: Text('Transfer'), onPressed: transfer)
/// ```
class FrostedActionBar extends StatelessWidget {
  /// Creates a [FrostedActionBar].
  const FrostedActionBar({
    required this.label,
    required this.onPressed,
    this.summary,
    this.detail,
    this.busy = false,
    this.floating = false,
    this.style,
    super.key,
  });

  /// The act's word.
  final Widget label;

  /// What the act does; null draws it disabled.
  final VoidCallback? onPressed;

  /// A total, a count or a time, in the figure type.
  final Widget? summary;

  /// A quiet line under the summary.
  final Widget? detail;

  /// Whether the act is under way.
  final bool busy;

  /// Whether the bar stands off the edges on a tile.
  final bool floating;

  /// This part's style, over the theme's `components.actionBar`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.actionBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final inset = MediaQuery.paddingOf(context).bottom;
    final scaled =
        MediaQuery.textScalerOf(context).scale(1) >=
        FrostedChromeMetrics.actionBarStackScale;
    // Busy, the act keeps its full strength and takes no press or focus: a
    // disabled pill's dim put "Working…" under 4.5:1 (law 8), and the act
    // is at work, not unavailable.
    final act = Semantics(
      liveRegion: busy,
      child: IgnorePointer(
        ignoring: busy,
        child: ExcludeFocus(
          excluding: busy,
          child: FrostedButton(
            expand: summary == null,
            onPressed: busy ? _atWork : onPressed,
            child: busy
                ? Text(FrostedLocalizations.of(context).working)
                : label,
          ),
        ),
      ),
    );
    final words = summary == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              frostedText(
                context,
                summary!,
                t.textTheme.amount.tabular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (detail != null)
                frostedText(context, detail!, t.textTheme.bodyMedium),
            ],
          );
    final content = LayoutBuilder(
      builder: (context, box) {
        // From 600 wide the lone act keeps a button's measure at the bar's
        // end, rather than running across it.
        if (words == null) {
          return MediaQuery.sizeOf(context).width >= frostedMeasureFrom
              ? Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: act,
                )
              : act;
        }
        if (scaled || box.maxWidth < FrostedChromeMetrics.actionBarStackWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.actionBarGap,
            children: [words, act],
          );
        }
        return Row(
          spacing: FrostedChromeMetrics.actionBarGap,
          children: [
            Expanded(child: words),
            act,
          ],
        );
      },
    );
    if (floating) {
      return FrostedBottomStand(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            FrostedChromeMetrics.tabBarSide,
            0,
            FrostedChromeMetrics.tabBarSide,
            math.max(FrostedChromeMetrics.tabBarBottom, inset),
          ),
          child: FrostedGlass(
            material: FrostedMaterial.bar,
            radius: BorderRadius.circular(
              t.corner(RawCorner.extraLarge, FrostedCorners.r22),
            ),
            edge: t.glass.edge,
            sheen: t.glass.rim,
            shadows: t.shadows.tile,
            padding: const EdgeInsets.symmetric(
              horizontal: FrostedChromeMetrics.actionBarSide,
              vertical: FrostedChromeMetrics.actionBarTop,
            ),
            child: content,
          ),
        ),
      );
    }
    // In a screen's footer the screen draws the band; the bar is its content.
    if (FrostedFooterBand.around(context)) return content;
    // Docked, it stands on the footer's glass, the page passing under it.
    return FrostedBottomStand(
      child: FrostedFootGlass(
        padding: EdgeInsets.fromLTRB(
          FrostedChromeMetrics.actionBarSide,
          FrostedChromeMetrics.actionBarTop,
          FrostedChromeMetrics.actionBarSide,
          math.max(FrostedChromeMetrics.actionBarTop, inset),
        ),
        child: FrostedFooterBand(child: content),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('summary', summary, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('floating', value: floating, ifTrue: 'floating'));
  }
}

// What the act does while it is at work: nothing (it takes no press then).
void _atWork() {}
