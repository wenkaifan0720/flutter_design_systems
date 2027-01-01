import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/end_glyph.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';
import '../../parts/corners.dart';

/// The size of a [LedgerIconButton].
enum LedgerIconButtonSize {
  /// 36, as for a close button.
  small(LedgerChromeMetrics.ringButton, LedgerChromeMetrics.ringGlyph),

  /// 40, as in an app bar.
  medium(LedgerChromeMetrics.iconButton, LedgerChromeMetrics.iconGlyph),

  /// 48, for one beside a large button or a field.
  large(48, LedgerChromeMetrics.iconGlyph);

  const LedgerIconButtonSize(this.size, this.glyph);

  /// The width and height at the standard density.
  final double size;

  /// The size of the icon.
  final double glyph;
}

/// A round button with only an icon.
///
/// [LedgerIconButton.outlined] has a border.
///
/// ```dart
/// LedgerIconButton(Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {})
/// ```
///
/// ```dart
/// LedgerIconButton.outlined(Icon(LucideIcons.chevronLeft), semanticLabel: 'Back to Home', size: LedgerIconButtonSize.small, onPressed: () {})
/// ```
class LedgerIconButton extends StatelessWidget {
  /// A button without a border.
  const LedgerIconButton(
    this.icon, {
    required this.semanticLabel,
    required this.onPressed,
    this.size = LedgerIconButtonSize.medium,
    this.showBadge = false,
    this.focusNode,
    this.autofocus = false,
    this.tapAlignment = AlignmentDirectional.center,
    this.style,
    this.selected,
    super.key,
  }) : outlined = false;

  /// A button with a border.
  const LedgerIconButton.outlined(
    this.icon, {
    required this.semanticLabel,
    required this.onPressed,
    this.size = LedgerIconButtonSize.medium,
    this.showBadge = false,
    this.focusNode,
    this.autofocus = false,
    this.tapAlignment = AlignmentDirectional.center,
    this.style,
    this.selected,
    super.key,
  }) : outlined = true;

  /// Its icon. An arrow or a chevron is mirrored from right to left.
  final Widget icon;

  /// Where the button is in the area that can be pressed, when that is larger.
  final AlignmentDirectional tapAlignment;

  /// What the button does, as its name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its size.
  final LedgerIconButtonSize size;

  /// Whether it has a border.
  final bool outlined;

  /// Its style, over [LedgerComponentThemes.iconButton].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  /// Whether it has a green dot, for something new.
  final bool showBadge;

  /// Whether a button that switches something is on; null when it isn't one.
  final bool? selected;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// The width and height of a button of [size] in [t].
  ///
  /// ```dart
  /// SizedBox(height: LedgerIconButton.sideOf(t, LedgerIconButtonSize.medium), child: row)
  /// ```
  static double sideOf(LedgerThemeData t, LedgerIconButtonSize size) =>
      t.density.height(size.size, least: _floor);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('icon', icon))
      ..add(
        DiagnosticsProperty<AlignmentDirectional>('tapAlignment', tapAlignment),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(EnumProperty<LedgerIconButtonSize>('size', size))
      ..add(FlagProperty('outlined', value: outlined, ifTrue: 'outlined'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      )
      ..add(FlagProperty('showBadge', value: showBadge, ifTrue: 'showBadge'))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final side = sideOf(t, size);
    final rest = LedgerStyleOf([style, t.components.iconButton], const {});
    final face = ConstrainedBox(
      constraints: rest.sized(BoxConstraints.tight(Size.square(side))),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            // Disabled, the glyph is in pencil (the third ink); the change
            // moves in Ledger's one motion.
            child: Builder(
              builder: (context) {
                final on = selected ?? false;
                final so = LedgerStyleOf(
                  [style, t.components.iconButton],
                  {
                    ...LedgerPressStates.of(context),
                    if (onPressed == null) WidgetState.disabled,
                    if (on) WidgetState.selected,
                  },
                );
                return LedgerSurface(
                  style: so.dress(
                    LedgerSurfaceStyle(
                      foregroundColor: on
                          ? t.surface
                          : onPressed == null
                          ? t.textTertiary
                          : t.textPrimary,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? t.textPrimary : null,
                        border: on
                            ? Border.all(color: t.textPrimary)
                            : outlined
                            ? Border.all(color: t.border)
                            : null,
                      ),
                    ),
                  ),
                  builder: (context, s, _) => DecoratedBox(
                    decoration: s.decoration,
                    child: Center(
                      // A letter for a glyph ("B") takes the glyph's ink too.
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: s.foregroundColor),
                        child: ledgerIcon(
                          context,
                          icon,
                          size: so.iconSize ?? size.glyph,
                          color: s.foregroundColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (showBadge)
            PositionedDirectional(
              top: LedgerChromeMetrics.dotTop * side / size.size,
              end: LedgerChromeMetrics.dotEnd * side / size.size,
              child: Container(
                width: LedgerChromeMetrics.dot,
                height: LedgerChromeMetrics.dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.accent,
                  border: Border.all(
                    color: t.dotRing,
                    width: LedgerChromeMetrics.dotRing,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return RawTapTargetPadding(
      alignment: tapAlignment,
      minSize: rest.tapTargetSize,
      child: LedgerPressable(
        onTap: onPressed,
        semanticLabel: semanticLabel,
        selected: selected,
        borderRadius: ledgerOwnRadius(
          t,
          rest,
          RawCorner.full,
          BorderRadius.circular(side / 2),
        ),
        focusNode: focusNode,
        autofocus: autofocus,
        child: face,
      ),
    );
  }

  static const double _floor = 28;
}

/// A button that opens the notifications, with a dot while some are unread.
///
/// A [LedgerTopBar] shows it by itself. [LedgerBell.outlined] has a border.
///
/// ```dart
/// LedgerBell(unread: 1, onPressed: () {})
/// ```
///
/// ```dart
/// LedgerBell.outlined(unread: 1, onPressed: () {})
/// ```
class LedgerBell extends StatelessWidget {
  /// A bell without a border.
  const LedgerBell({
    required this.unread,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.tapAlignment = AlignmentDirectional.center,
    this.style,
    super.key,
  }) : _outlined = false;

  /// A bell with a border.
  const LedgerBell.outlined({
    required this.unread,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.tapAlignment = AlignmentDirectional.center,
    this.style,
    super.key,
  }) : _outlined = true;

  /// How many notifications are unread.
  final int unread;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  final bool _outlined;

  /// Where the button is in the area that can be pressed, when that is larger.
  final AlignmentDirectional tapAlignment;

  /// Its style, over [LedgerComponentThemes.iconButton].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('unread', unread))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<AlignmentDirectional>('tapAlignment', tapAlignment),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => _outlined
      ? LedgerIconButton.outlined(
          const Icon(LucideIcons.bell),
          semanticLabel: LedgerLocalizations.of(context)
              .notificationsLabel(unread),
          onPressed: onPressed,
          showBadge: unread > 0,
          focusNode: focusNode,
          autofocus: autofocus,
          tapAlignment: tapAlignment,
          style: style,
        )
      : LedgerIconButton(
          const Icon(LucideIcons.bell),
          semanticLabel: LedgerLocalizations.of(context)
              .notificationsLabel(unread),
          onPressed: onPressed,
          showBadge: unread > 0,
          focusNode: focusNode,
          autofocus: autofocus,
          tapAlignment: tapAlignment,
          style: style,
        );
}
