import '../grid/canvas.dart';

/// The triangle before something that is closed.
final MacOs9Picture macOs9ClosedTriangle = MacOs9Picture(const [
  '0......',
  '00.....',
  '0L0....',
  '0LB0...',
  '0LBB0..',
  '0LBBD0.',
  '0LBD08b',
  '0LD08b.',
  '0B08b..',
  '008b...',
  '08b....',
  '.b.....',
]);

/// The one before something that is open.
final MacOs9Picture macOs9OpenTriangle = MacOs9Picture(const [
  '00000000000',
  '.0LBBBBD0b.',
  '..0LBBD08b.',
  '...0LD08b..',
  '....008b...',
  '.....8b....',
]);
