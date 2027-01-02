part of '../stint_mac_os_9.dart';

/// The signs of Stint that Mac OS 9 has none of its own for, drawn as Mac OS 9's are:
/// in one ink, in whole pixels.
abstract final class _Drawn {
  static const down = MacOs9IconData([
    '#########',
    '.#######.',
    '..#####..',
    '...###...',
    '....#....',
  ]);

  static const again = MacOs9IconData([
    '.....####..#',
    '...##....###',
    '..#......###',
    '.#......####',
    '#...........',
    '#...........',
    '#...........',
    '#..........#',
    '.#........#.',
    '..##....##..',
    '....####....',
  ], matchTextDirection: true);

  static const complete = MacOs9IconData([
    '....#####....',
    '..##.....##..',
    '.#.........#.',
    '.#........##.',
    '#........##.#',
    '#.......##..#',
    '#.##...##...#',
    '#..##.##....#',
    '#...###.....#',
    '.#...#.....#.',
    '.#.........#.',
    '..##.....##..',
    '....#####....',
  ]);

  static const move = MacOs9IconData([
    '.####.........',
    '#....#........',
    '#.....#######.',
    '#............#',
    '#......#.....#',
    '#......##....#',
    '#..#######...#',
    '#..########..#',
    '#..#######...#',
    '#......##....#',
    '#......#.....#',
    '.############.',
  ], matchTextDirection: true);

  static const several = MacOs9IconData([
    '.....#.#######',
    '#...##........',
    '##.##..#######',
    '.###..........',
    '..#....#######',
    '..............',
    '.....#.#######',
    '#...##........',
    '##.##..#######',
    '.###..........',
    '..#....#######',
  ]);

  static const picked = MacOs9IconData([
    '#############',
    '#...........#',
    '#.........#.#',
    '#........##.#',
    '#.......##..#',
    '#.#....##...#',
    '#.##..##....#',
    '#..####.....#',
    '#...##......#',
    '#...........#',
    '#############',
  ]);

  static const notPicked = MacOs9IconData([
    '#############',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#...........#',
    '#############',
  ]);

  static const filters = MacOs9IconData([
    '#############',
    '#...........#',
    '.#.........#.',
    '..#.......#..',
    '...#.....#...',
    '....#...#....',
    '....#...#....',
    '....#...#....',
    '....#...#....',
    '....#..#.....',
    '....#.#......',
    '....##.......',
  ]);

  static const printer = MacOs9IconData([
    '...########...',
    '...#......#...',
    '...#.####.#...',
    '...#......#...',
    '##############',
    '#............#',
    '#..........#.#',
    '#............#',
    '##############',
    '..#........#..',
    '..#.######.#..',
    '..#........#..',
    '..##########..',
  ]);

  static const tour = MacOs9IconData([
    '......##......',
    '.###########..',
    '.#..........#.',
    '.#...........#',
    '.#..........#.',
    '.###########..',
    '......##......',
    '..###########.',
    '.#..........#.',
    '#...........#.',
    '.#..........#.',
    '..###########.',
    '......##......',
    '......##......',
  ], matchTextDirection: true);

  static const chat = MacOs9IconData([
    '..##########..',
    '.#..........#.',
    '#............#',
    '#..######.#..#',
    '#............#',
    '#..####.##...#',
    '#............#',
    '.#..........#.',
    '..##..######..',
    '...#.#........',
    '...##.........',
    '...#..........',
  ]);

  static const talks = MacOs9IconData([
    '.########.....',
    '#........#....',
    '#.#####..#....',
    '#........#....',
    '#.###..#####..',
    '#.....#.....#.',
    '.#.###.......#',
    '.##..#.####..#',
    '.#...#.......#',
    '......#.....#.',
    '.......####.#.',
    '...........##.',
    '............#.',
  ]);

  static const project = MacOs9IconData([
    '.####.........',
    '#....#........',
    '#.....#######.',
    '#............#',
    '#......#.....#',
    '#......#.....#',
    '#...#######..#',
    '#......#.....#',
    '#......#.....#',
    '#............#',
    '#............#',
    '.############.',
  ]);

  static const task = MacOs9IconData([
    '#########...',
    '#.......##..',
    '#.......###.',
    '#.........#.',
    '#..#####..#.',
    '#.........#.',
    '#..###..#.#.',
    '#.......#...',
    '#..##.#####.',
    '#.......#...',
    '#.......#...',
    '######......',
  ]);

  static const entry = MacOs9IconData([
    '....#####....',
    '..##.....##..',
    '.#....#....#.',
    '.#....#....#.',
    '#.....#.....#',
    '#.....#.....#',
    '#.....####..#',
    '#...........#',
    '#...........#',
    '.#.........#.',
    '.#.........#.',
    '..##.....##..',
    '....#####....',
  ]);

  static const write = MacOs9IconData([
    '#########.##..',
    '#.......##..#.',
    '#......##..##.',
    '#......#..##..',
    '#.###.#..##...',
    '#.....#.##....',
    '#.##..###.#...',
    '#.....#...#...',
    '#.######..#...',
    '#.........#...',
    '#.........#...',
    '###########...',
  ]);

  static const map = MacOs9IconData([
    '.###....###..',
    '#...####...##',
    '#...#..#....#',
    '#...#..#....#',
    '#...#..#.##.#',
    '#.#.#..#.##.#',
    '#..##..#....#',
    '#...#.##....#',
    '#...#..##...#',
    '#...#..#.#..#',
    '##...####...#',
    '..###....###.',
  ]);

  static const picture = MacOs9IconData([
    '##############',
    '#............#',
    '#..##........#',
    '#.#..#.......#',
    '#..##....#...#',
    '#.......#.#..#',
    '#...#..#...#.#',
    '#..#.##.....##',
    '#.#..........#',
    '##...........#',
    '##############',
  ]);

  static const sheet = MacOs9IconData([
    '##############',
    '#...#....#...#',
    '#...#....#...#',
    '##############',
    '#...#....#...#',
    '##############',
    '#...#....#...#',
    '##############',
    '#...#....#...#',
    '#...#....#...#',
    '##############',
  ]);

  static const tasks = MacOs9IconData([
    '....####....',
    '.####..####.',
    '.#.######.#.',
    '.#........#.',
    '.#.#.####.#.',
    '.#........#.',
    '.#.#.####.#.',
    '.#........#.',
    '.#.#.####.#.',
    '.#........#.',
    '.#........#.',
    '.##########.',
  ]);

  static const settings = MacOs9IconData([
    '...##.........',
    '####.#########',
    '...##.........',
    '..............',
    '.........##...',
    '##########.###',
    '.........##...',
    '..............',
    '.....##.......',
    '######.#######',
    '.....##.......',
  ]);

  static const open = MacOs9IconData([
    '....##.##....',
    '..#.......#..',
    '.............',
    '.#.........#.',
    '#...........#',
    '#...........#',
    '.............',
    '#...........#',
    '#...........#',
    '.#.........#.',
    '.............',
    '..#.......#..',
    '....##.##....',
  ]);

  static const light = MacOs9IconData([
    '......#......',
    '..#...#...#..',
    '...#.....#...',
    '.....###.....',
    '....#...#....',
    '...#.....#...',
    '##.#.....#.##',
    '...#.....#...',
    '....#...#....',
    '.....###.....',
    '...#.....#...',
    '..#...#...#..',
    '......#......',
  ]);

  static const dark = MacOs9IconData([
    '....####...',
    '..##..#....',
    '.#...#.....',
    '.#..#......',
    '#...#......',
    '#...#......',
    '#...#.....#',
    '#....#...##',
    '.#....###.#',
    '.#.......#.',
    '..##...##..',
    '....###....',
  ]);

  static const speak = MacOs9IconData([
    '....###....',
    '...#...#...',
    '...#...#...',
    '...#...#...',
    '...#...#...',
    '.#.#...#.#.',
    '.#.#...#.#.',
    '.#..###..#.',
    '..#.....#..',
    '...#####...',
    '.....#.....',
    '.....#.....',
    '...#####...',
  ]);

  static const send = MacOs9IconData([
    '.....##.....',
    '....####....',
    '...######...',
    '..##.##.##..',
    '.##..##..##.',
    '##...##...##',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
  ]);

  static const stop = MacOs9IconData([
    '#########',
    '#########',
    '#########',
    '#########',
    '#########',
    '#########',
    '#########',
    '#########',
    '#########',
  ]);
}

const _signs = {
  StudioSign.add: MacOs9Icons.add,
  StudioSign.back: MacOs9Icons.back,
  StudioSign.close: MacOs9Icons.close,
  StudioSign.check: MacOs9Icons.check,
  StudioSign.again: _Drawn.again,
  StudioSign.more: MacOs9Icons.more,
  StudioSign.edit: MacOs9Icons.edit,
  StudioSign.delete: MacOs9Icons.trash,
  StudioSign.move: _Drawn.move,
  StudioSign.complete: _Drawn.complete,
  StudioSign.selectSeveral: _Drawn.several,
  StudioSign.picked: _Drawn.picked,
  StudioSign.notPicked: _Drawn.notPicked,
  StudioSign.filters: _Drawn.filters,
  StudioSign.play: MacOs9Icons.play,
  StudioSign.pause: MacOs9Icons.pause,
  StudioSign.printer: _Drawn.printer,
  StudioSign.tour: _Drawn.tour,
  StudioSign.chat: _Drawn.chat,
  StudioSign.project: _Drawn.project,
  StudioSign.task: _Drawn.task,
  StudioSign.entry: _Drawn.entry,
  StudioSign.write: _Drawn.write,
  StudioSign.talks: _Drawn.talks,
  StudioSign.folder: MacOs9Icons.folder,
  StudioSign.text: MacOs9Icons.file,
  StudioSign.map: _Drawn.map,
  StudioSign.picture: _Drawn.picture,
  StudioSign.sheet: _Drawn.sheet,
  StudioSign.today: MacOs9Icons.calendar,
  StudioSign.tasks: _Drawn.tasks,
  StudioSign.projects: MacOs9Icons.folder,
  StudioSign.time: _Drawn.entry,
  StudioSign.chats: _Drawn.talks,
  StudioSign.settings: _Drawn.settings,
  StudioSign.open: _Drawn.open,
  StudioSign.light: _Drawn.light,
  StudioSign.dark: _Drawn.dark,
};

/// A small picture in the colours of the theme, in 16 pixels or in 32: a place, a
/// folder, the watch of the timer.
///
/// In the rows `k` is black, `w` white, `s` and `g` two greys, `p` skin, and `c`,
/// `b`, `a` and `o` the accent from light to deep.
class _Picture extends StatelessWidget {
  const _Picture(this.rows, {this.accent, this.times = 1});

  final List<String> rows;

  /// Whose colours it has; those of the theme when null.
  final MacOs9Accent? accent;

  /// How many pixels each of its own takes.
  final int times;

  @override
  Widget build(BuildContext context) => MacOs9Paint(
    size: (rows.first.length * times, rows.first.length * times),
    painter: (canvas) {
      final colors = context.look.colors, own = accent ?? colors.accent;
      final dark = colors.isDark;
      final inks = {
        'k': const Color(0xFF000000),
        // Lines that stand on the ground itself.
        't': colors.text,
        'w': const Color(0xFFFFFFFF),
        's': dark ? const Color(0xFF8A8A90) : const Color(0xFF999999),
        'g': dark ? const Color(0xFFB8B8BC) : const Color(0xFFCCCCCC),
        'p': const Color(0xFFFFCC99),
        'c': own.light,
        'b': own.base,
        'a': own.dark,
        'o': own.deep,
      };
      final top = (canvas.height - rows.length * times) ~/ 2;
      for (final (y, row) in rows.indexed) {
        for (var x = 0; x < row.length;) {
          var end = x + 1;
          while (end < row.length && row[end] == row[x]) {
            end++;
          }
          if (inks[row[x]] case final ink?) {
            canvas.rect(
              x * times,
              top + y * times,
              (end - x) * times,
              times,
              ink,
            );
          }
          x = end;
        }
      }
    },
  );
}

const _calendar = [
  '................',
  '..kkkkkkkkkkkkk.',
  '..kaaaaaaaaaaak.',
  '..kaawaaaaawaak.',
  '..kkkkkkkkkkkkk.',
  '..kwwwwwwwwwwwk.',
  '..kwgwgwgwgwgwk.',
  '..kwwwwwwwwwwwk.',
  '..kwgwgwgaagwwk.',
  '..kwwwwwwwaawwk.',
  '..kwgwgwgwgwwwk.',
  '..kwwwwwwwwwwwk.',
  '..kkkkkkkkkkkkk.',
  '...ssssssssssss.',
];

const _clipboard = [
  '......kkkk......',
  '..kkkkggggkkk...',
  '..kwwkkkkkkwwk..',
  '..kwwwwwwwwwwk..',
  '..kwwwawssssswk.',
  '..kawawwwwwwwwk.',
  '..kwawwwwwwwwwk.',
  '..kwwwwwwwwwwwk.',
  '..kwwwawssssswk.',
  '..kawawwwwwwwwk.',
  '..kwawwwwwwwwwk.',
  '..kwwwwwwwwwwwk.',
  '..kwssssssssswk.',
  '..kwwwwwwwwwwwk.',
  '..kkkkkkkkkkkkk.',
];

const _folder = [
  '................',
  '..ooooo.........',
  '.occccco........',
  '.ocbbbbboooooo..',
  '.ocbbbbbbbbbbbo.',
  '.occccccccccccok',
  '.ocbbbbbbbbbbbok',
  '.ocbbbbbbbbbbbok',
  '.ocbbbbbbbbbbbok',
  '.ocbbbbbbbbbbbok',
  '.ocbbbbbbbbbbbok',
  '.ocbbbbbbbbbbbok',
  '.ooooooooooooook',
  '..kkkkkkkkkkkkkk',
];

const _clock = [
  '................',
  '.....kkkkkk.....',
  '...kkwwwwwwkk...',
  '..kwwwwkwwwwwk..',
  '..kwwwwkwwwwwk..',
  '.kwwwwwkwwwwwwk.',
  '.kwwwwwkwwwwwwk.',
  '.kwwwwwkwwwwwwk.',
  '.kwwwwwkooowwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '..kwwwwwwwwwwk..',
  '..kwwwwwwwwwwk..',
  '...kkwwwwwwkk...',
  '.....kkkkkk.....',
];

const _people = [
  '......kkkkk.....',
  '.....kpppppk....',
  '.....kpppppk....',
  '.kkkkkpppppk....',
  'kpppppkpppk.....',
  'kpppppkkppkkk...',
  'kpppppkaaaaaak..',
  'kpppppkaaaaaaak.',
  '.kpppkkaaaaaaak.',
  'kkpppkkkaaaaaak.',
  'kggwggggkaaaaak.',
  'kgggwgggkkkkkkk.',
  'kgggwgggk.......',
  'kkkkkkkkk.......',
];

const _watch = [
  '................................',
  '................................',
  '.............kkkkkk.............',
  '.............ssssss.............',
  '.............ssssss.............',
  '................................',
  '............kkkkkkkk....k.......',
  '..........kkkcccccckkk..kk......',
  '........kkkcccccccccckkkkkk.....',
  '.......kkcccwwwkkwwwccckkkk.....',
  '......kkccwwwwwwwwwwwwcckk......',
  '......kccwwwwwwkkwwwwwwcck......',
  '.....kccwwwwwwwkkwwwwwwwcck.....',
  '....kkccwwwwwwwkkwwwwwwwcckk....',
  '....kccwwwwwwwwkkwwwwwwwwcck....',
  '....kccwwwwwwwwkkwwwwwwwwcck....',
  '....kcwwwwwwwwwkkwwwwwwwwwck....',
  '...kkcwwwwwwwwwkkwwwwwwwwwckk...',
  '...kkckkwwwwwwwkkooooowwkkckk...',
  '...kkcwwwwwwwwwwwwwwwwwwwwckk...',
  '....kcwwwwwwwwwwwwwwwwwwwwck....',
  '....kccwwwwwwwwwwwwwwwwwwcck....',
  '....kccwwwwwwwwwwwwwwwwwwcck....',
  '....kkccwwwwwwwwwwwwwwwwcckk....',
  '.....kccwwwwwwwwwwwwwwwwcck.....',
  '......kccwwwwwwwwwwwwwwcck......',
  '......kkccwwwwwwwwwwwwcckk......',
  '.......kkcccwwwkkwwwccckk.......',
  '........kkkcccccccccckkk........',
  '..........kkkcccccckkk..........',
  '............kkkkkkkk............',
  '................................',
];

const _largeFolder = [
  '................................',
  '................................',
  '................................',
  '................................',
  '................................',
  '...ooooooooooo..................',
  '..occccccccccco.................',
  '..occccccccccco.................',
  '..ooooooooooooooooooooooooooo...',
  '..occcccccccccccccccccccccccok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..oooooooooooooooooooooooooook..',
  '..occcccccccccccccccccccccccok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..ocbbbbbbbbbbbbbbbbbbbbbbbbok..',
  '..oooooooooooooooooooooooooook..',
  '...kkkkkkkkkkkkkkkkkkkkkkkkkkk..',
  '................................',
  '................................',
  '................................',
  '................................',
  '................................',
];

/// The pictures of the places.
List<String> _pictureOf(Place place) => switch (place) {
  Place.today => _calendar,
  Place.tasks => _clipboard,
  Place.projects => _folder,
  Place.time => _clock,
  Place.settings => _sliders,
  _ => _people,
};

const _sliders = [
  '................',
  '................',
  '...ttt..........',
  '.tttbtttttttttt.',
  '...tbt..........',
  '...ttt..........',
  '.........ttt....',
  '.tttttttttbtttt.',
  '.........tbt....',
  '.........ttt....',
  '.....ttt........',
  '.tttttbtttttttt.',
  '.....tbt........',
  '.....ttt........',
  '................',
  '................',
];
