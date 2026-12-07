// Carbon's notification colours and status icons, shared by the inline
// notification (CarbonBanner) and the toast.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../layer.dart';

import '../feedback.dart' show CarbonTone;
import '../icons.dart';
import '../theme.dart';

/// A notification's colours: its plane, words, start rule, icon, close
/// glyph and focus ring.
typedef CarbonNotificationColors = ({
  Color fill,
  Color text,
  Color rule,
  Color icon,
  Color close,
  Color focus,
});

/// The same as [CarbonNotificationColors].
@Deprecated(
  'Use CarbonNotificationColors. This was deprecated in carbon_ui 0.2.1.',
)
typedef CarbonNotificationInk = CarbonNotificationColors;

/// Carbon's colours for a [tone] notification: high contrast
/// (`background-inverse`, `text-inverse`, the `support-*-inverse` rule and
/// icon) or, with [lowContrast], `notification-background-*` with
/// `text-primary` and the `support-*` rule and icon.
CarbonNotificationColors carbonNotificationColors(
  CarbonColors c,
  CarbonTone tone, {
  required bool lowContrast,
}) {
  final hue = lowContrast
      ? switch (tone) {
          CarbonTone.danger => c.supportError,
          CarbonTone.success => c.supportSuccess,
          CarbonTone.warning => c.supportWarning,
          CarbonTone.info || CarbonTone.neutral => c.supportInfo,
        }
      : switch (tone) {
          CarbonTone.danger => c.supportErrorInverse,
          CarbonTone.success => c.supportSuccessInverse,
          CarbonTone.warning => c.supportWarningInverse,
          CarbonTone.info || CarbonTone.neutral => c.supportInfoInverse,
        };
  return (
    fill: lowContrast
        ? switch (tone) {
            CarbonTone.danger => c.notificationBackgroundError,
            CarbonTone.success => c.notificationBackgroundSuccess,
            CarbonTone.warning => c.notificationBackgroundWarning,
            CarbonTone.info ||
            CarbonTone.neutral => c.notificationBackgroundInfo,
          }
        : c.backgroundInverse,
    text: lowContrast ? c.textPrimary : c.textInverse,
    rule: hue,
    icon: hue,
    close: lowContrast ? c.iconPrimary : c.iconInverse,
    focus: lowContrast ? c.focus : c.focusInverse,
  );
}

/// The same as [carbonNotificationColors].
@Deprecated(
  'Use carbonNotificationColors. This was deprecated in carbon_ui 0.2.1.',
)
CarbonNotificationColors carbonNotificationInk(
  CarbonColors c,
  CarbonTone tone, {
  required bool lowContrast,
}) => carbonNotificationColors(c, tone, lowContrast: lowContrast);

/// Carbon's status icon for a notification's [tone] (`kind`): error,
/// checkmark, warning, information; neutral is Carbon's `info-square`.
IconData carbonNotificationIcon(CarbonTone tone) => switch (tone) {
  CarbonTone.danger => CarbonIcons.errorFilled,
  CarbonTone.success => CarbonIcons.checkmarkFilled,
  CarbonTone.warning => CarbonIcons.warningFilled,
  CarbonTone.info => CarbonIcons.informationFilled,
  CarbonTone.neutral => CarbonIcons.informationSquareFilled,
};

/// The 20 status icon, its mark clear except a warning's, which Carbon
/// fills in black.
Widget carbonNotificationGlyph(
  CarbonTone tone,
  Color color, {
  double size = 20,
}) => CarbonIcon(
  carbonNotificationIcon(tone),
  size: size,
  color: color,
  innerColor: tone == CarbonTone.warning ? const Color(0xFF000000) : null,
);

/// Carbon's low-contrast frame: 1 px at 40 % along the top, end and
/// bottom (`::before`, `filter: opacity(0.4)`).
class CarbonNotificationFramePainter extends CustomPainter {
  /// A frame in [color].
  const CarbonNotificationFramePainter(this.color, this.textDirection);

  /// The rule's colour, drawn at 40 %.
  final Color color;

  /// Which side the start is.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color.withValues(alpha: color.a * 0.4);
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, size.width, 1), p)
      ..drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 1), p);
    final x = textDirection == TextDirection.rtl ? 0.0 : size.width - 1;
    canvas.drawRect(Rect.fromLTWH(x, 1, 1, size.height - 2), p);
  }

  @override
  bool shouldRepaint(CarbonNotificationFramePainter old) =>
      old.color != color || old.textDirection != textDirection;
}

/// Carbon's notification close key: 48 square, the 16 close glyph in
/// [color], Carbon's 2 px inset [focus] outline on the keyboard.
class CarbonNotificationClose extends StatelessWidget {
  /// A close key.
  const CarbonNotificationClose({
    super.key,
    required this.color,
    required this.focus,
    required this.onPressed,
  });

  /// The glyph's colour.
  final Color color;

  /// The focus outline's colour.
  final Color focus;

  /// What it does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
    excludeSemantics: true,
    builder: (context, states, _) => RawTapTargetPadding(
      child: CarbonFocusBorder(
        shown: states.contains(WidgetState.focused),
        color: focus,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: CarbonIcon(CarbonIcons.close, size: 16, color: color),
          ),
        ),
      ),
    ),
  );
}
