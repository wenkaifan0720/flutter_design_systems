/// The row of an option in the lists of [ApplianceSelect], [ApplianceCombobox] and [ApplianceTagInput].
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material.dart';
import '../menus.dart';
import '../theme.dart';
import 'corners.dart';
import 'slot.dart';

/// The height of a row for a field that is [field] high.
double applianceOptionHeight(double field) => field - ApplianceSpacing.tight;

/// An option with [label], with its light on when it is [chosen]. The highlighted one ([lit]) looks pressed.
class ApplianceOptionRow extends StatelessWidget {
  /// A row in [states], [height] high.
  const ApplianceOptionRow({
    super.key,
    required this.label,
    required this.height,
    required this.chosen,
    required this.lit,
    required this.states,
    this.enabled = true,
    this.leading,
  });

  /// The label.
  final Widget label;

  /// The height.
  final double height;

  /// Whether it is chosen.
  final bool chosen;

  /// Whether it is highlighted, by the pointer or the keyboard.
  final bool lit;

  /// Its states, for a style.
  final Set<WidgetState> states;

  /// Whether it can be chosen.
  final bool enabled;

  /// An icon before the label.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final row = RawStyleOf([theme.menuStyle], states);
    final words = row.foregroundColor ?? (enabled ? c.text : c.textDisabled);
    final face = ApplianceSurfaceDecoration(
      top: lit ? c.keyDownTop : c.keyDownTop.withValues(alpha: 0),
      bottom: lit ? c.keyDownBottom : c.keyDownBottom.withValues(alpha: 0),
      lift: lit ? -0.6 : 0,
      travel: lit ? 0.6 : 0,
      radius: BorderRadius.circular(
        theme.radiusTrough - ApplianceSpacing.tight,
      ),
      foreground: words,
    );
    return SizedBox(
      height: height,
      child: AnimatedApplianceSurface(
        // In the list's plate, concentric with the plate's corners.
        decoration: applianceNestedDecoration(
          context,
          ApplianceNested.menuRow,
          row.backgroundColor == null ? RawStyleOf(const [], states) : row,
          face,
          states: states,
          kind: ApplianceMenuRow,
        ),
        child: Padding(
          padding:
              row.padding(Directionality.of(context)) ??
              // The list's plate has the rest of a field's inset, so the label
              // begins where the field's text does.
              const EdgeInsets.symmetric(
                horizontal: ApplianceSpacing.medium - ApplianceSpacing.tight,
              ),
          child: Row(
            children: [
              if (leading case final glyph?) ...[
                IconTheme.merge(
                  data: IconThemeData(size: 18, color: words),
                  child: glyph,
                ),
                const SizedBox(width: ApplianceSpacing.small),
              ],
              Expanded(
                child: applianceSlot(
                  label,
                  row.text(
                    theme.textTheme.body.copyWith(
                      color: words,
                      fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  (words, style) => RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: Text(
                      words,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: ApplianceSpacing.medium),
              ApplianceLamp(lit: chosen),
            ],
          ),
        ),
      ),
    );
  }
}
