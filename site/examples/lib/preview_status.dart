import 'package:material_ui/material_ui.dart';

/// What a preview shows in place of its example: while the example's design
/// system loads, when the address names no example, or when the design system
/// could not be loaded (then with Retry).
///
/// These are the documentation page's words, not an example's, so they are set
/// as the page sets its small notes: regular weight in the page's grey, left to
/// right whatever the preview's direction. By night they stand on the page's
/// night surface instead of the white frame. The style is whole, not merged
/// into the one above: the bare app a status stands in has no Material, so a
/// merged style would keep Flutter's fallback (heavy, with a yellow double
/// underline).
class PreviewStatus extends StatelessWidget {
  const PreviewStatus(
    this.message, {
    required this.night,
    this.alignment = Alignment.center,
    this.onRetry,
    super.key,
  });

  final String message;

  /// Whether the page shows its previews by night.
  final bool night;

  /// Where the words stand in the frame: centred, or at the top of a frame
  /// sized for a part that opens.
  final AlignmentGeometry alignment;

  /// Called by Retry, which shows only when this is given.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ink = night ? const Color(0xffa9b1a0) : const Color(0xff5d6156);
    final accent = night ? const Color(0xffa6c7ae) : const Color(0xff3a5944);
    final words = TextStyle(
      color: ink,
      fontFamily: 'Roboto',
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      decoration: TextDecoration.none,
    );
    return ColoredBox(
      color: night ? const Color(0xff242925) : const Color(0x00000000),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: alignment,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: DefaultTextStyle(
              style: words,
              textAlign: TextAlign.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message),
                  if (onRetry case final onRetry?)
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(
                        foregroundColor: accent,
                        textStyle: words.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: const Text('Retry'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
