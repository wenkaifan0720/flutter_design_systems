import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'joined.dart';
import 'menu.dart';
import 'opening.dart';

/// An action in the menu of a [SpectrumSplitButton].
///
/// {@category Actions}
typedef SpectrumSplitAction = RawSplitAction;

/// A button with an arrow beside it that opens a menu of similar actions, such
/// as "Save as" beside "Save".
///
/// The down arrow key opens the menu too.
///
/// ```dart
/// SpectrumSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     SpectrumSplitAction(label: 'As a picture', onPressed: exportPicture),
///     SpectrumSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class SpectrumSplitButton extends StatelessWidget {
  /// A button with [label] and a menu of [actions].
  const SpectrumSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.variant = SpectrumButtonVariant.primary,
    this.fillStyle,
    this.size = SpectrumSize.m,
    this.menuLabel,
    this.style,
    this.menuStyle,
  });

  /// The label.
  final String label;

  /// Called when the label is pressed; null disables the label, but not the
  /// menu.
  final VoidCallback? onPressed;

  /// The actions in the menu, in order.
  final List<SpectrumSplitAction> actions;

  /// An icon before the label.
  final Widget? icon;

  /// The kind of button, which sets its colour.
  final SpectrumButtonVariant variant;

  /// Whether it is filled or has only a border; when null,
  /// [SpectrumThemeData.outlinedButtons] decides.
  final SpectrumFillStyle? fillStyle;

  /// The size.
  final SpectrumSize size;

  /// The name of the arrow for a screen reader; in the app's language when
  /// null.
  final String? menuLabel;

  /// The style of the label and the arrow, over
  /// [SpectrumThemeData.buttonStyle]. `borderRadius` is for the outer corners.
  final SpectrumStyle? style;

  /// The style of the menu, over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).buttonStyle];
    final cursor = RawStyleOf(layers, const {}).mouseCursor;
    final outlined = _buttonOf(SpectrumPart(context, layers, const {}))
        .isOutlined;
    return RawSplitButton(
      label: label,
      onPressed: onPressed,
      actions: actions,
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      mouseCursor: cursor == null
          ? null
          : WidgetStateMouseCursor.resolveWith(
              (states) => RawStyleOf(layers, states).mouseCursor ?? cursor,
            ),
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: 8,
        margin: 12,
        matchAnchorWidth: false,
        maxWidth: spectrumMenuWidth,
      ),
      layoutBuilder: (context, main, arrow) => IntrinsicHeight(
        child: SpectrumJoined(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // The page shows between the two halves.
          spacing: outlined ? 0 : 1,
          children: [
            Flexible(child: _target(context, main)),
            _target(context, arrow),
          ],
        ),
      ),
      buttonBuilder: (context, details) => _half(
        context,
        SpectrumPart(context, layers, {
          ...details.states,
          if (details.isOpen) WidgetState.hovered,
        }, size: size),
        details,
      ),
      itemBuilder: (context, action, states) => SpectrumMenuRow(
        label: Text(action.label),
        leading: action.leading,
        states: states,
        columns: SpectrumMenuColumns(
          icons: actions.any((action) => action.leading != null),
        ),
        size: size,
        style: menuStyle,
      ),
      surfaceBuilder: (context, info, items) => SpectrumFloating(
        info: info,
        layers: [menuStyle, SpectrumTheme.of(context).menuStyle],
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ),
    );
  }

  // Each half is as high as a finger needs.
  Widget _target(BuildContext context, Widget half) => SpectrumPressable(
    minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
    child: half,
  );

  ({SpectrumFace face, Color ink, bool isOutlined}) _buttonOf(
    SpectrumPart part,
  ) => spectrumButtonFace(part, variant: variant, fillStyle: fillStyle);

  Widget _half(
    BuildContext context,
    SpectrumPart part,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final (:face, :ink, :isOutlined) = _buttonOf(part);
    final round = Radius.circular(
      math.min(part.corners.button, part.heightOf(context) / 2),
    );
    final all =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.all(round);
    final corners = main == (part.direction == TextDirection.ltr)
        ? BorderRadius.only(topLeft: all.topLeft, bottomLeft: all.bottomLeft)
        : BorderRadius.only(
            topRight: all.topRight,
            bottomRight: all.bottomRight,
          );
    final words = part.text(spectrumWeight(part.words, 700), part.ink(ink));
    final half = SpectrumSurface(
      face: part.face(face).copyWith(corners: corners),
      child: main
          ? spectrumLabel(
              part,
              icon: icon,
              words: Text(label),
              style: words,
              iconColor: part.iconInk(ink),
              inset: part.height / 2,
            )
          : SizedBox(
              width: part.height + (isOutlined ? 4 : 2),
              height: part.heightOf(context),
              child: Center(
                child: RotatedBox(
                  quarterTurns: 1,
                  child: SpectrumMark(
                    SpectrumMarks.chevron100,
                    width: part.px(10),
                    color: part.iconInk(ink),
                  ),
                ),
              ),
            ),
    );
    if (main || !isOutlined) return half;
    // Its edge lies on the other half's: one line between the two.
    return SizedBox(
      width: part.height + 2,
      child: OverflowBox(
        alignment: AlignmentDirectional.centerEnd,
        maxWidth: part.height + 4,
        child: half,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
