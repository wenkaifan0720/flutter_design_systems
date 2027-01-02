import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dropdown.dart';
import 'opening.dart';
import 'spin.dart';

// What a list of choices under a field shows while they are looked for, and
// where they did not come or there are none. Not exported.

/// A text in a list instead of its options.
Widget antOptionsWords(BuildContext context, String words, {Widget? before}) {
  final part = AntPart(context, const [], const {});
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: part.metrics.sm, vertical: 5),
    child: Row(
      spacing: part.metrics.xs,
      children: [
        ?before,
        Expanded(
          child: Text(
            words,
            style: part.type.base.copyWith(color: part.colors.textTertiary),
          ),
        ),
      ],
    ),
  );
}

/// Shown in the list while the options are loading.
Widget antOptionsLoading(BuildContext context) => antOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).loadingLabel,
  before: const ExcludeSemantics(child: AntSpin(size: AntSize.small)),
);

/// Shown in the list when there are no options.
Widget antOptionsNone(BuildContext context) => antOptionsWords(
  context,
  RawWidgetsLocalizations.of(context).noResultsLabel,
);

/// Shown in the list when loading has failed, with a button to try again.
Widget antOptionsFailed(
  BuildContext context,
  RawSearchError error, {
  AntStyle? style,
}) {
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      antOptionsWords(context, words.searchFailedMessage),
      // The focus stays in the field: the arrow keys come here from there.
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: error.retry,
          child: AntRow(
            label: Text(words.retryButtonLabel),
            states: {if (error.focused) WidgetState.hovered},
            style: style,
          ),
        ),
      ),
    ],
  );
}

/// A row of Ant Design Mobile's list of checks, with a check at its end when it
/// [isChosen]. [line] is above or below it, from where the text begins.
///
/// With [keepsCheck] the check has its space in every row, so that what is
/// [trailing] ends on one line.
Widget antCheckRow(
  AntPart part, {
  required String label,
  Widget? leading,
  Widget? trailing,
  required bool isChosen,
  bool keepsCheck = false,
  BoxBorder? line,
}) {
  final c = part.colors;
  return AntPressable(
    child: antPale(
      part,
      part.surface(
        AntFace(
          fill: c.border.withValues(alpha: part.isPressed ? null : 0),
          focusGap: -3,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: Container(
            padding: const EdgeInsetsDirectional.only(
              top: 12,
              bottom: 12,
              end: 12,
            ),
            decoration: BoxDecoration(border: line),
            child: Row(
              spacing: 12,
              children: [
                ?leading,
                Expanded(child: Text(label, style: part.type.large)),
                ?trailing,
                if (isChosen)
                  AntIcon(AntMarks.check, size: 20, color: c.primary.base)
                else if (keepsCheck)
                  const SizedBox(width: 20),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The background of the list below a field.
class AntOptionsPiece extends StatelessWidget {
  /// A background for [child].
  const AntOptionsPiece({super.key, this.style, required this.child});

  /// Its style, over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Of a list of mentions, else of a combobox or a tag input.
    final place = RawMentions.placeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: AntUnrolling.from(
        animation: place?.animation ?? RawCombobox.animationOf(context),
        side:
            place?.side ?? RawCombobox.sideOf(context) ?? RawPopoverSide.below,
        child: AntFloating(
          layers: [style, AntTheme.of(context).dropdownStyle],
          padding: const EdgeInsets.all(4),
          child: child,
        ),
      ),
    );
  }
}
