// Bitmaps from Pixelarticons (MIT, Gerrit Halfmann,
// https://github.com/halfmage/pixelarticons): its 24-unit SVGs drawn on a
// 2-unit grid, sampled at pixel centres into 12 x 12 bitmaps; the icons marked
// "our own" are drawn for pixel_art_ui. A new icon is sampled the same way.
part of 'icons.dart';

/// Pixel's icons: 12 x 12 art-pixel bitmaps, one bit an art pixel.
///
/// ```dart
/// const PixelIcon(PixelIcons.search)
/// ```
///
/// {@category Icons}
abstract final class PixelIcons {
  /// Pixelarticons' `arrow-left`.
  static const PixelIconData back = PixelIconData('back', [
    '............',
    '............',
    '.....#......',
    '....##......',
    '...###......',
    '..##..####..',
    '...###......',
    '....##......',
    '.....#......',
    '............',
    '............',
    '............',
  ], directional: true);

  /// Pixelarticons' `arrow-right`.
  static const PixelIconData forward = PixelIconData('forward', [
    '............',
    '............',
    '......#.....',
    '......##....',
    '......###...',
    '..####..##..',
    '......###...',
    '......##....',
    '......#.....',
    '............',
    '............',
    '............',
  ], directional: true);

  /// Pixelarticons' `close`.
  static const PixelIconData close = PixelIconData('close', [
    '............',
    '............',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '....#.#.....',
    '...#...#....',
    '..#.....#...',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `menu`.
  static const PixelIconData menu = PixelIconData('menu', [
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '..########..',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `more-horizontal`.
  static const PixelIconData more = PixelIconData('more', [
    '............',
    '............',
    '............',
    '............',
    '.#...#...#..',
    '#.#.#.#.#.#.',
    '.#...#...#..',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `more-vertical`.
  static const PixelIconData moreV = PixelIconData('moreV', [
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
    '.....#......',
    '....#.#.....',
    '.....#......',
    '............',
  ]);

  /// Pixelarticons' `chevron-down`.
  static const PixelIconData expand = PixelIconData('expand', [
    '............',
    '............',
    '............',
    '............',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `chevron-up`.
  static const PixelIconData collapse = PixelIconData('collapse', [
    '............',
    '............',
    '............',
    '............',
    '.....#......',
    '....#.#.....',
    '...#...#....',
    '..#.....#...',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `chevron-left`.
  static const PixelIconData chevronStart = PixelIconData('chevronStart', [
    '............',
    '............',
    '.......#....',
    '......#.....',
    '.....#......',
    '....#.......',
    '.....#......',
    '......#.....',
    '.......#....',
    '............',
    '............',
    '............',
  ], directional: true);

  /// Pixelarticons' `chevron-right`.
  static const PixelIconData chevronEnd = PixelIconData('chevronEnd', [
    '............',
    '............',
    '....#.......',
    '.....#......',
    '......#.....',
    '.......#....',
    '......#.....',
    '.....#......',
    '....#.......',
    '............',
    '............',
    '............',
  ], directional: true);

  /// Pixelarticons' `check`.
  static const PixelIconData check = PixelIconData('check', [
    '............',
    '............',
    '............',
    '.........#..',
    '........#...',
    '.......#....',
    '..#...#.....',
    '...#.#......',
    '....#.......',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `minus`.
  static const PixelIconData indeterminate = PixelIconData('indeterminate', [
    '............',
    '............',
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `search`.
  static const PixelIconData search = PixelIconData('search', [
    '............',
    '...####.....',
    '..#....#....',
    '.#......#...',
    '.#......#...',
    '.#......#...',
    '.#......#...',
    '..#....#....',
    '...####.#...',
    '.........#..',
    '..........#.',
    '............',
  ]);

  /// Pixelarticons' `calendar`.
  static const PixelIconData calendar = PixelIconData('calendar', [
    '............',
    '...#...#....',
    '..#######...',
    '.#.......#..',
    '.#########..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '..#######...',
    '............',
  ]);

  /// Pixelarticons' `clock`.
  static const PixelIconData clock = PixelIconData('clock', [
    '............',
    '...######...',
    '..#......#..',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#....#...#.',
    '.#.....#..#.',
    '.#........#.',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// Pixelarticons' `eye`.
  static const PixelIconData reveal = PixelIconData('reveal', [
    '............',
    '............',
    '....####....',
    '..##....##..',
    '.#...##...#.',
    '#...##.#...#',
    '#...####...#',
    '.#...##...#.',
    '..##....##..',
    '....####....',
    '............',
    '............',
  ]);

  /// Pixelarticons' `eye-off`.
  static const PixelIconData conceal = PixelIconData('conceal', [
    '............',
    '.#..........',
    '..#..###....',
    '..##....##..',
    '.#..#.#...#.',
    '#...##.#...#',
    '#...###....#',
    '.#...###..#.',
    '..##....#...',
    '....####.#..',
    '..........#.',
    '............',
  ]);

  /// Pixelarticons' `arrow-up`.
  static const PixelIconData sortAscending = PixelIconData('sortAscending', [
    '............',
    '............',
    '.....#......',
    '....###.....',
    '...##.##....',
    '..###.###...',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '............',
    '............',
  ]);

  /// Pixelarticons' `arrow-down`.
  static const PixelIconData sortDescending = PixelIconData('sortDescending', [
    '............',
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '..#######...',
    '...#####....',
    '....###.....',
    '.....#......',
    '............',
    '............',
  ]);

  /// Pixelarticons' `sort-vertical`.
  static const PixelIconData sortable = PixelIconData('sortable', [
    '............',
    '............',
    '...#....#...',
    '..###...#...',
    '.#####..#...',
    '...#....#...',
    '...#....#...',
    '...#..#####.',
    '...#...###..',
    '...#....#...',
    '............',
    '............',
  ]);

  /// Our own.
  static const PixelIconData dragHandle = PixelIconData('dragHandle', [
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '....##.##...',
    '....##.##...',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `plus`.
  static const PixelIconData add = PixelIconData('add', [
    '............',
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '..########..',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '............',
    '............',
  ]);

  /// Pixelarticons' `minus`.
  static const PixelIconData remove = PixelIconData('remove', [
    '............',
    '............',
    '............',
    '............',
    '............',
    '..########..',
    '............',
    '............',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `upload`.
  static const PixelIconData upload = PixelIconData('upload', [
    '............',
    '.....#......',
    '....###.....',
    '...#####....',
    '.....#......',
    '.....#......',
    '.....#......',
    '.#...#...#..',
    '.#.......#..',
    '..#######...',
    '............',
    '............',
  ]);

  /// Pixelarticons' `download`.
  static const PixelIconData download = PixelIconData('download', [
    '............',
    '.....#......',
    '.....#......',
    '.....#......',
    '.....#......',
    '...##.##....',
    '....###.....',
    '.#...#...#..',
    '.#.......#..',
    '..#######...',
    '............',
    '............',
  ]);

  /// Pixelarticons' `loader`.
  static const PixelIconData busy = PixelIconData('busy', [
    '............',
    '.....#......',
    '..#..#..#...',
    '...#.#.#....',
    '............',
    '.###....###.',
    '............',
    '...#...#....',
    '..#..#..#...',
    '.....#......',
    '.....#......',
    '............',
  ]);

  /// Pixelarticons' `info-box`.
  static const PixelIconData info = PixelIconData('info', [
    '............',
    '..########..',
    '.#........#.',
    '.#...#....#.',
    '.#........#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// Pixelarticons' `checkbox-on`.
  static const PixelIconData success = PixelIconData('success', [
    '............',
    '..########..',
    '.#........#.',
    '.#........#.',
    '.#.....#..#.',
    '.#....#...#.',
    '.#.#.#....#.',
    '.#..#.....#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// Pixelarticons' `warning-diamond`.
  static const PixelIconData warning = PixelIconData('warning', [
    '............',
    '.....##.....',
    '....#..#....',
    '...#.#..#...',
    '..#..#...#..',
    '.#...#....#.',
    '.#........#.',
    '..#..#...#..',
    '...#....#...',
    '....#..#....',
    '.....##.....',
    '............',
  ]);

  /// Pixelarticons' `square-alert`.
  static const PixelIconData error = PixelIconData('error', [
    '............',
    '..########..',
    '.#........#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#........#.',
    '.#...#....#.',
    '.#........#.',
    '..########..',
    '............',
  ]);

  /// Pixelarticons' `home`.
  static const PixelIconData home = PixelIconData('home', [
    '............',
    '.....##.....',
    '....#..#....',
    '...#....#...',
    '..#......#..',
    '.#........#.',
    '.#...##...#.',
    '.#..#..#..#.',
    '.#..#..#..#.',
    '.#..#..#..#.',
    '..########..',
    '............',
  ]);

  /// Our own.
  static const PixelIconData tasks = PixelIconData('tasks', [
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
    '............',
    '.###........',
    '.#.#.######.',
    '.###........',
  ], directional: true);

  /// Pixelarticons' `bulletlist`.
  static const PixelIconData list = PixelIconData('list', [
    '............',
    '............',
    '..#..######.',
    '.#.#........',
    '..#..####...',
    '............',
    '..#..######.',
    '.#.#........',
    '..#..####...',
    '............',
    '............',
    '............',
  ], directional: true);

  /// Pixelarticons' `clock`.
  static const PixelIconData sliders = PixelIconData('sliders', [
    '............',
    '...######...',
    '..#......#..',
    '.#...#....#.',
    '.#...#....#.',
    '.#...#....#.',
    '.#....#...#.',
    '.#.....#..#.',
    '.#........#.',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// Pixelarticons' `sliders-horizontal`.
  static const PixelIconData settings = PixelIconData('settings', [
    '............',
    '......#.....',
    '.####.#####.',
    '......#.....',
    '...#........',
    '.###.######.',
    '...#........',
    '............',
    '.......#....',
    '.#####.####.',
    '.......#....',
    '............',
  ]);

  /// Pixelarticons' `settings-cog`.
  static const PixelIconData gear = PixelIconData('gear', [
    '....###.....',
    '.##.#.#.###.',
    '.#.##.##..#.',
    '..#......#..',
    '###..##..###',
    '#...#..#...#',
    '###.#..#.###',
    '..#..##..#..',
    '.#........#.',
    '.#.##.##..#.',
    '.##.#.#.###.',
    '....###.....',
  ]);

  /// Pixelarticons' `play`.
  static const PixelIconData play = PixelIconData('play', [
    '............',
    '...#........',
    '...##.......',
    '...#.#......',
    '...#..#.....',
    '...#...#....',
    '...#..#.....',
    '...#.#......',
    '...##.......',
    '...#........',
    '............',
    '............',
  ]);

  /// Pixelarticons' `stop`.
  static const PixelIconData stop = PixelIconData('stop', [
    '............',
    '............',
    '..########..',
    '..#......#..',
    '..#......#..',
    '..#..##..#..',
    '..#..##..#..',
    '..#......#..',
    '..#......#..',
    '..########..',
    '............',
    '............',
  ]);

  /// Pixelarticons' `pause`.
  static const PixelIconData pause = PixelIconData('pause', [
    '............',
    '............',
    '..###.###...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..#.#.#.#...',
    '..###.###...',
    '............',
    '............',
  ]);

  /// Pixelarticons' `arrows-horizontal`.
  static const PixelIconData swap = PixelIconData('swap', [
    '............',
    '............',
    '............',
    '..#.....#...',
    '.##.....##..',
    '#####.#####.',
    '.##.....##..',
    '..#.....#...',
    '............',
    '............',
    '............',
    '............',
  ]);

  /// Pixelarticons' `comment`.
  static const PixelIconData comment = PixelIconData('comment', [
    '............',
    '..########..',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '..#######.#.',
    '.........##.',
    '..........#.',
    '............',
  ]);

  /// Pixelarticons' `user`.
  static const PixelIconData user = PixelIconData('user', [
    '............',
    '....###.....',
    '...#...#....',
    '...#...#....',
    '...#...#....',
    '....###.....',
    '............',
    '....####....',
    '...#....#...',
    '..#......#..',
    '..#......#..',
    '............',
  ]);

  /// Pixelarticons' `users`.
  static const PixelIconData users = PixelIconData('users', [
    '............',
    '..###..##...',
    '.#...#...#..',
    '.#...#...#..',
    '.#...#...#..',
    '..###..##...',
    '............',
    '..####..##..',
    '.#....#...#.',
    '#......#...#',
    '#......#...#',
    '............',
  ]);

  /// Pixelarticons' `bell`.
  static const PixelIconData bell = PixelIconData('bell', [
    '............',
    '....###.....',
    '...#...#....',
    '..#.....#...',
    '..#.....#...',
    '..#.....#...',
    '.#.......#..',
    '.#########..',
    '............',
    '....#..#....',
    '.....##.....',
    '............',
  ]);

  /// Pixelarticons' `trash`.
  static const PixelIconData trash = PixelIconData('trash', [
    '............',
    '....###.....',
    '...#...#....',
    '.##########.',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// Pixelarticons' `pencil`.
  static const PixelIconData edit = PixelIconData('edit', [
    '............',
    '.......#....',
    '......#.#...',
    '.....#.#.#..',
    '....#...#.#.',
    '...#..#..#..',
    '..#..#..#...',
    '.#..#..#....',
    '.##...#.....',
    '.###.#......',
    '.####.......',
    '............',
  ]);

  /// Pixelarticons' `star`.
  static const PixelIconData star = PixelIconData('star', [
    '.....#......',
    '....#.#.....',
    '....#.#.....',
    '####...####.',
    '#.........#.',
    '.#.......#..',
    '..#.....#...',
    '..#.....#...',
    '.#...##..#..',
    '.#..#..#.#..',
    '.###....##..',
    '............',
  ]);

  /// Pixelarticons' `heart`.
  static const PixelIconData heart = PixelIconData('heart', [
    '............',
    '..##...##...',
    '.#..#.#..#..',
    '#....#....#.',
    '#.........#.',
    '#.........#.',
    '.#.......#..',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '.....#......',
    '............',
  ]);

  /// Pixelarticons' `filter`.
  static const PixelIconData filter = PixelIconData('filter', [
    '............',
    '.#########..',
    '.#.......#..',
    '.#.......#..',
    '..#.....#...',
    '...#...#....',
    '....#.#.....',
    '....#.#.....',
    '....#.#.....',
    '....#.#.....',
    '....##......',
    '............',
  ]);

  /// Pixelarticons' `save`.
  static const PixelIconData save = PixelIconData('save', [
    '............',
    '..#######...',
    '.#.......#..',
    '.#.###....#.',
    '.#.###....#.',
    '.#........#.',
    '.#..####..#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '..########..',
    '............',
  ]);

  /// Pixelarticons' `mail`.
  static const PixelIconData mail = PixelIconData('mail', [
    '............',
    '............',
    '..########..',
    '.#........#.',
    '.#.#....#.#.',
    '.#..#..#..#.',
    '.#...##...#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
    '............',
  ]);

  /// Pixelarticons' `lock`.
  static const PixelIconData lock = PixelIconData('lock', [
    '............',
    '....###.....',
    '...#...#....',
    '...#...#....',
    '..#######...',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '.#.......#..',
    '..#######...',
    '............',
  ]);

  /// Pixelarticons' `folder`.
  static const PixelIconData folder = PixelIconData('folder', [
    '............',
    '............',
    '..###.......',
    '.#...#####..',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '..########..',
    '............',
    '............',
  ]);

  /// Pixelarticons' `file`.
  static const PixelIconData file = PixelIconData('file', [
    '............',
    '...#####....',
    '..#...#.#...',
    '..#...#..#..',
    '..#...####..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// Our own: a picture, a frame round a sun over two hills. For a file that
  /// is an image (a photo, a scan) where [file] would say only "a file".
  static const PixelIconData image = PixelIconData('image', [
    '............',
    '.##########.',
    '.#........#.',
    '.#.....##.#.',
    '.#.....##.#.',
    '.#........#.',
    '.#........#.',
    '.#...#....#.',
    '.#..###..##.',
    '.#.########.',
    '.##########.',
    '............',
  ]);

  /// Our own: [file] with lines of text on it, for a document (a PDF, a
  /// letter).
  static const PixelIconData document = PixelIconData('document', [
    '............',
    '...#####....',
    '..#...#.#...',
    '..#...#..#..',
    '..#...####..',
    '..#......#..',
    '..#.####.#..',
    '..#......#..',
    '..#.####.#..',
    '..#......#..',
    '...######...',
    '............',
  ]);

  /// Pixelarticons' `chart-bar-big`.
  static const PixelIconData chart = PixelIconData('chart', [
    '............',
    '.#..#####...',
    '.#.#.....#..',
    '.#..#####...',
    '.#..........',
    '.#..####....',
    '.#.#....#...',
    '.#.#....#...',
    '.#..####....',
    '.#..........',
    '..#########.',
    '............',
  ]);

  /// Pixelarticons' `moon`.
  static const PixelIconData moon = PixelIconData('moon', [
    '............',
    '...####.....',
    '..#..#......',
    '.#..#.......',
    '.#..#.......',
    '.#..#.....#.',
    '.#...#...##.',
    '.#....###.#.',
    '..#.......#.',
    '...#.....#..',
    '....#####...',
    '............',
  ]);

  /// Pixelarticons' `sun`.
  static const PixelIconData sun = PixelIconData('sun', [
    '............',
    '.....#......',
    '..#.....#...',
    '....###.....',
    '...#...#....',
    '.#.#...#.##.',
    '...#...#....',
    '....###.....',
    '..#.....#...',
    '.....#......',
    '.....#......',
    '............',
  ]);

  /// Pixelarticons' `zap`.
  static const PixelIconData zap = PixelIconData('zap', [
    '......#.....',
    '.....##.....',
    '....#.#.....',
    '...#..#.....',
    '..#...#####.',
    '.#........#.',
    '.#####...#..',
    '.....#..#...',
    '.....#.#....',
    '.....##.....',
    '.....#......',
    '............',
  ]);

  /// Pixelarticons' `flag`.
  static const PixelIconData flag = PixelIconData('flag', [
    '............',
    '..#.........',
    '..########..',
    '..#.....#...',
    '..#....#....',
    '..#.....#...',
    '..########..',
    '..#.........',
    '..#.........',
    '..#.........',
    '..#.........',
    '............',
  ]);

  /// Pixelarticons' `link`.
  static const PixelIconData link = PixelIconData('link', [
    '............',
    '............',
    '............',
    '..###.####..',
    '.#........#.',
    '.#.#####..#.',
    '.#........#.',
    '.#........#.',
    '..###.####..',
    '............',
    '............',
    '............',
  ]);

  /// Our own.
  static const PixelIconData command = PixelIconData('command', [
    '............',
    '.##.....##..',
    '#..#...#..#.',
    '#..#...#..#.',
    '.########...',
    '...#...#....',
    '...#...#....',
    '.########...',
    '#..#...#..#.',
    '#..#...#..#.',
    '.##.....##..',
    '............',
  ]);

  /// Pixelarticons' `reload`.
  static const PixelIconData refresh = PixelIconData('refresh', [
    '............',
    '.......#....',
    '.......##...',
    '..########..',
    '.#.....##...',
    '.#.....#..#.',
    '....#.....#.',
    '...##.....#.',
    '..########..',
    '...##.......',
    '....#.......',
    '............',
  ]);

  /// Pixelarticons' `logout`.
  static const PixelIconData logOut = PixelIconData('logOut', [
    '............',
    '...######...',
    '..#......#..',
    '..#....#....',
    '..#....##...',
    '..#.######..',
    '..#....##...',
    '..#....#....',
    '..#......#..',
    '..#......#..',
    '...######...',
    '............',
  ], directional: true);

  /// Pixelarticons' `hash`.
  static const PixelIconData hash = PixelIconData('hash', [
    '............',
    '....#..#....',
    '....#..#....',
    '....#..#....',
    '.#########..',
    '....#..#....',
    '....#..#....',
    '.#########..',
    '...#..#.....',
    '...#..#.....',
    '............',
    '............',
  ]);

  /// Our own: a cloud struck through.
  static const PixelIconData offline = PixelIconData('offline', [
    '#...........',
    '.#..........',
    '..#.###.....',
    '...#...#....',
    '.##.#...##..',
    '#....#....#.',
    '#.....#....#',
    '#......#...#',
    '.#######.##.',
    '.........#..',
    '..........#.',
    '...........#',
  ]);

  /// Every icon, by name.
  static const Map<String, PixelIconData> all = {
    'back': back,
    'forward': forward,
    'close': close,
    'menu': menu,
    'more': more,
    'moreV': moreV,
    'expand': expand,
    'collapse': collapse,
    'chevronStart': chevronStart,
    'chevronEnd': chevronEnd,
    'check': check,
    'indeterminate': indeterminate,
    'search': search,
    'calendar': calendar,
    'clock': clock,
    'reveal': reveal,
    'conceal': conceal,
    'sortAscending': sortAscending,
    'sortDescending': sortDescending,
    'sortable': sortable,
    'dragHandle': dragHandle,
    'add': add,
    'remove': remove,
    'upload': upload,
    'download': download,
    'busy': busy,
    'info': info,
    'success': success,
    'warning': warning,
    'error': error,
    'home': home,
    'tasks': tasks,
    'list': list,
    'sliders': sliders,
    'settings': settings,
    'gear': gear,
    'play': play,
    'stop': stop,
    'pause': pause,
    'swap': swap,
    'comment': comment,
    'user': user,
    'users': users,
    'bell': bell,
    'trash': trash,
    'edit': edit,
    'star': star,
    'heart': heart,
    'filter': filter,
    'save': save,
    'mail': mail,
    'lock': lock,
    'folder': folder,
    'file': file,
    'image': image,
    'document': document,
    'chart': chart,
    'moon': moon,
    'sun': sun,
    'zap': zap,
    'flag': flag,
    'link': link,
    'command': command,
    'refresh': refresh,
    'logOut': logOut,
    'hash': hash,
    'offline': offline,
  };
}
