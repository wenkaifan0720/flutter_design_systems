import '../grid/canvas.dart';
import '../theme/colors.dart';

/// Draws a piece of the head of a table with its last line. What begins at [from]
/// goes on beyond the end.
void macOs9HeadPiece(
  MacOs9Canvas canvas,
  MacOs9Colors c, {
  bool dark = false,
  bool isActive = true,
  int? from,
}) {
  final s = c.shades;
  final x = from ?? 0;
  final w = from == null ? canvas.width : canvas.width - from + 1;
  final h = canvas.height - 1;
  if (!isActive) {
    canvas
      ..rect(x, 0, w, h + 1, s[dark ? 7 : 10])
      ..rect(x + 1, 1, w - 1, h - 1, s[dark ? 11 : 13])
      ..rect(x, h, 1, 1, s[dark ? 8 : 10])
      ..rect(x + 1, h, w - 1, 1, s[9]);
    if (dark) {
      canvas
        ..rect(w - 1, 0, 1, 1, s[8])
        ..rect(w - 1, 1, 1, h - 1, s[9]);
    }
    return;
  }
  if (dark) {
    canvas
      ..rect(0, 0, w, h, s[8])
      ..rect(0, 0, w - 1, 1, s[1])
      ..rect(w - 1, 0, 1, 1, s[2])
      ..rect(0, 1, 1, h - 1, s[1])
      ..rect(1, 1, w - 3, 1, s[5])
      ..rect(w - 2, 1, 1, 1, s[7])
      ..rect(1, 2, 1, h - 3, s[5])
      ..rect(1, h - 1, 1, 1, s[7])
      ..rect(2, h - 1, w - 3, 1, s[10])
      ..rect(w - 2, 2, 1, h - 3, s[10])
      ..rect(w - 1, 1, 1, h - 1, s[4])
      ..rect(0, h, 1, 1, s[2])
      ..rect(1, h, w - 1, 1, s[4]);
    return;
  }
  canvas
    ..rect(x, 0, w, h, s[12])
    ..rect(x, 0, w, 1, s[6])
    ..rect(x, 1, 1, h - 1, s[6])
    ..rect(x + 1, 1, w - 2, 1, s[15])
    ..rect(x + 1, 2, 1, h - 3, s[15])
    ..rect(x + 2, h - 1, w - 2, 1, s[8])
    ..rect(x + w - 1, 2, 1, h - 2, s[8])
    ..rect(x, h, w, 1, s[3]);
}

/// The sign of the least first.
final MacOs9Picture macOs9SortedUp = MacOs9Picture(const [
  '...45...',
  '...bb...',
  '..4220..',
  '..bbbb..',
  '.421110.',
  '.bbbbbb.',
  '42111110',
]);

/// The sign of the greatest first.
final MacOs9Picture macOs9SortedDown = MacOs9Picture(const [
  '42111110',
  '.bbbbbb.',
  '.421110.',
  '..bbbb..',
  '..4220..',
  '...bb...',
  '...45...',
]);
