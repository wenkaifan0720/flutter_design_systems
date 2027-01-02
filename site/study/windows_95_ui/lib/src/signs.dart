part of '../stint_windows_95.dart';

/// The signs of Stint that the design system has none of its own for, drawn as its are: in
/// one ink, in whole pixels.
abstract final class _Drawn {
  static const down = Win95IconData([
    '#########',
    '.#######.',
    '..#####..',
    '...###...',
    '....#....',
  ]);

  static const again = Win95IconData([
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

  static const complete = Win95IconData([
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

  static const move = Win95IconData([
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

  static const several = Win95IconData([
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

  static const picked = Win95IconData([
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

  static const notPicked = Win95IconData([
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

  static const filters = Win95IconData([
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

  static const printer = Win95IconData([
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

  static const tour = Win95IconData([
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

  static const chat = Win95IconData([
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

  static const talks = Win95IconData([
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

  static const project = Win95IconData([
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

  static const task = Win95IconData([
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

  static const entry = Win95IconData([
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

  static const write = Win95IconData([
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

  static const map = Win95IconData([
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

  static const picture = Win95IconData([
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

  static const sheet = Win95IconData([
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

  static const tasks = Win95IconData([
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

  static const settings = Win95IconData([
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

  static const open = Win95IconData([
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

  static const light = Win95IconData([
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

  static const dark = Win95IconData([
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

  static const speak = Win95IconData([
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

  static const send = Win95IconData([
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
}

const _signs = {
  StudioSign.add: Win95Icons.add,
  StudioSign.back: Win95Icons.back,
  StudioSign.close: Win95Icons.close,
  StudioSign.check: Win95Icons.check,
  StudioSign.again: _Drawn.again,
  StudioSign.more: Win95Icons.more,
  StudioSign.edit: Win95Icons.edit,
  StudioSign.delete: Win95Icons.trash,
  StudioSign.move: _Drawn.move,
  StudioSign.complete: _Drawn.complete,
  StudioSign.selectSeveral: _Drawn.several,
  StudioSign.picked: _Drawn.picked,
  StudioSign.notPicked: _Drawn.notPicked,
  StudioSign.filters: _Drawn.filters,
  StudioSign.play: Win95Icons.play,
  StudioSign.pause: Win95Icons.pause,
  StudioSign.printer: _Drawn.printer,
  StudioSign.tour: _Drawn.tour,
  StudioSign.chat: _Drawn.chat,
  StudioSign.project: _Drawn.project,
  StudioSign.task: _Drawn.task,
  StudioSign.entry: _Drawn.entry,
  StudioSign.write: _Drawn.write,
  StudioSign.talks: _Drawn.talks,
  StudioSign.folder: Win95Icons.folder,
  StudioSign.text: Win95Icons.file,
  StudioSign.map: _Drawn.map,
  StudioSign.picture: _Drawn.picture,
  StudioSign.sheet: _Drawn.sheet,
  StudioSign.today: Win95Icons.calendar,
  StudioSign.tasks: _Drawn.tasks,
  StudioSign.projects: Win95Icons.folder,
  StudioSign.time: _Drawn.entry,
  StudioSign.chats: _Drawn.talks,
  StudioSign.settings: _Drawn.settings,
  StudioSign.open: _Drawn.open,
  StudioSign.light: _Drawn.light,
  StudioSign.dark: _Drawn.dark,
};

/// The signs that are pictures in colours, where nothing asks for a colour of its
/// own.
const _pictureSigns = {
  StudioSign.chat: _Pictures.people,
  StudioSign.project: _Pictures.folder,
  StudioSign.task: _Pictures.newTask,
  StudioSign.entry: _Pictures.clock,
  StudioSign.talks: _Pictures.people,
  StudioSign.folder: _Pictures.folder,
  StudioSign.complete: _Pictures.done,
  StudioSign.today: _Pictures.calendar,
  StudioSign.tasks: _Pictures.clipboard,
  StudioSign.projects: _Pictures.folder,
  StudioSign.time: _Pictures.clock,
  StudioSign.chats: _Pictures.people,
  StudioSign.settings: _Pictures.sliders,
};

/// The picture of a place.
Win95PictureData _pictureOf(Place place) => switch (place) {
  Place.today => _Pictures.calendar,
  Place.tasks => _Pictures.clipboard,
  Place.projects => _Pictures.folder,
  Place.time => _Pictures.clock,
  Place.settings => _Pictures.sliders,
  _ => _Pictures.people,
};

/// The pictures of places, people and commands, 16 pixels wide and high.
abstract final class _Pictures {
  static const _skin = Color(0xFFFFCC99);

  /// A calendar.
  static const calendar = Win95PictureData([
    '................',
    '..kkkkkkkkkkkkk.',
    '..krrrrrrrrrrrk.',
    '..krrwrrrrrwrrk.',
    '..kkkkkkkkkkkkk.',
    '..kwwwwwwwwwwwk.',
    '..kwgwgwgwgwgwk.',
    '..kwwwwwwwwwwwk.',
    '..kwgwgwgrrgwwk.',
    '..kwwwwwwwrrwwk.',
    '..kwgwgwgwgwwwk.',
    '..kwwwwwwwwwwwk.',
    '..kkkkkkkkkkkkk.',
    '...ssssssssssss.',
  ]);

  /// A list on a board.
  static const clipboard = Win95PictureData([
    '......kkkk......',
    '..kkkkggggkkk...',
    '..kwwkkkkkkwwk..',
    '..kwwwwwwwwwwk..',
    '..kwwwrwssssswk.',
    '..krwrwwwwwwwwk.',
    '..kwrwwwwwwwwwk.',
    '..kwwwwwwwwwwwk.',
    '..kwwwrwssssswk.',
    '..krwrwwwwwwwwk.',
    '..kwrwwwwwwwwwk.',
    '..kwwwwwwwwwwwk.',
    '..kwssssssssswk.',
    '..kwwwwwwwwwwwk.',
    '..kkkkkkkkkkkkk.',
  ]);

  /// A folder.
  static const folder = Win95PictureData([
    '................',
    '..ooooo.........',
    '.owwwwwo........',
    '.owyyyyyoooooo..',
    '.owyyyyyyyyyyyo.',
    '.owwwwwwwwwwwwok',
    '.owyyyyyyyyyyyok',
    '.owyyyyyyyyyyyok',
    '.owyyyyyyyyyyyok',
    '.owyyyyyyyyyyyok',
    '.owyyyyyyyyyyyok',
    '.owyyyyyyyyyyyok',
    '.ooooooooooooook',
    '..kkkkkkkkkkkkkk',
  ]);

  /// A folder that is open.
  static const openFolder = Win95PictureData([
    '................',
    '..ooooo.........',
    '.owwwwwo........',
    '.owyyyyyoooooo..',
    '.owyyyyyyyyyyo..',
    '.owyoooooooooooo',
    '.owyowwwwwwwwwok',
    '.oyowyyyyyyyyyok',
    '.oyowyyyyyyyyok.',
    '.oowyyyyyyyyyok.',
    '.oowyyyyyyyyok..',
    '.owyyyyyyyyyok..',
    '.ooooooooooook..',
    '..kkkkkkkkkkkk..',
  ]);

  /// A clock.
  static const clock = Win95PictureData([
    '................',
    '.....kkkkkk.....',
    '...kkwwwwwwkk...',
    '..kwwwwkwwwwwk..',
    '..kwwwwkwwwwwk..',
    '.kwwwwwkwwwwwwk.',
    '.kwwwwwkwwwwwwk.',
    '.kwwwwwkwwwwwwk.',
    '.kwwwwwkbbbwwwk.',
    '.kwwwwwwwwwwwwk.',
    '.kwwwwwwwwwwwwk.',
    '..kwwwwwwwwwwk..',
    '..kwwwwwwwwwwk..',
    '...kkwwwwwwkk...',
    '.....kkkkkk.....',
  ]);

  /// A person.
  static const person = Win95PictureData(
    [
      '................',
      '.....kkkkk......',
      '....kpppppk.....',
      '....kpppppk.....',
      '....kpppppk.....',
      '....kpppppk.....',
      '.....kpppk......',
      '....kkpppkk.....',
      '..kkbbwwwbbkk...',
      '.kbbbbwwwbbbbk..',
      '.kbbbbbwbbbbbk..',
      '.kbbbbbwbbbbbk..',
      '.kbbbbbwbbbbbk..',
      '.kkkkkkkkkkkkk..',
    ],
    colors: {'p': _skin},
  );

  /// Two people.
  static const people = Win95PictureData(
    [
      '......kkkkk.....',
      '.....kpppppk....',
      '.....kpppppk....',
      '.kkkkkpppppk....',
      'kpppppkpppk.....',
      'kpppppkkppkkk...',
      'kpppppkbbbbbbk..',
      'kpppppkbbbbbbbk.',
      '.kpppkkbbbbbbbk.',
      'kkpppkkkbbbbbbk.',
      'kggwggggkbbbbbk.',
      'kgggwgggkkkkkkk.',
      'kgggwgggk.......',
      'kkkkkkkkk.......',
    ],
    colors: {'p': _skin},
  );

  /// An agent: a small computer.
  static const agent = Win95PictureData([
    '................',
    '..kkkkkkkkkkkk..',
    '..kggggggggggk..',
    '..kgbbbbbbbbgk..',
    '..kgbwbbbbwbgk..',
    '..kgbbbbbbbbgk..',
    '..kgbbwwwwbbgk..',
    '..kgbbbbbbbbgk..',
    '..kggggggggggk..',
    '..kgggggggeegk..',
    '..kkkkkkkkkkkk..',
    '....kssssssk....',
    '..kkkkkkkkkkkk..',
    '..kwwwwwwwwwwk..',
    '..kkkkkkkkkkkk..',
  ]);

  /// A new sheet.
  static const newTask = Win95PictureData([
    '................',
    '...kkkkkkkk.....',
    '...kwwwwwwkk....',
    '...kwwwwwwkwk...',
    '...kwwwwwwkkkk..',
    '...kwwwwwwwwwk..',
    '...kwwwwbwwwwk..',
    '...kwwwwbwwwwk..',
    '...kwwbbbbbwwk..',
    '...kwwwwbwwwwk..',
    '...kwwwwbwwwwk..',
    '...kwwwwwwwwwk..',
    '...kwwwwwwwwwk..',
    '...kkkkkkkkkkk..',
  ]);

  /// What stops the timer.
  static const stop = Win95PictureData([
    '................',
    '................',
    '................',
    '...kkkkkkkkkk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...krrrrrrrrk...',
    '...kkkkkkkkkk...',
  ]);

  /// One task for another.
  static const swap = Win95PictureData([
    '................',
    '................',
    '.........k......',
    '.........kk.....',
    '..kkkkkkkbkk....',
    '..kbbbbbbbbbkk..',
    '..kkkkkkkbkk....',
    '.....k...kk.....',
    '....kk...k......',
    '...kkbkkkkkkk...',
    '.kkbbbbbbbbbk...',
    '...kkbkkkkkkk...',
    '....kk..........',
    '.....k..........',
  ]);

  /// A green tick.
  static const done = Win95PictureData([
    '................',
    '................',
    '............k...',
    '...........kek..',
    '..........keek..',
    '.........keek...',
    '..k.....keek....',
    '.kek...keek.....',
    '.keek.keek......',
    '..keekeek.......',
    '...keeek........',
    '....kek.........',
    '.....k..........',
  ]);

  /// A magnifying glass.
  static const find = Win95PictureData(
    [
      '................',
      '....kkkkk.......',
      '..kkcccccckk....',
      '..kcccwwcccck...',
      '.kcccwccccccck..',
      '.kccwcccccccck..',
      '.kcccccccccck...',
      '..kccccccccck...',
      '..kkcccccckkk...',
      '....kkkkkkk.kk..',
      '............kkk.',
      '.............kkk',
      '..............kk',
    ],
    colors: {'c': Color(0xFFA0E0FF)},
  );

  /// The watch of the timer, 32 pixels wide and high.
  static const watch = Win95PictureData([
    '................................',
    '................................',
    '.............kkkkkk.............',
    '.............ssssss.............',
    '.............ssssss.............',
    '................................',
    '............kkkkkkkk....k.......',
    '..........kkkggggggkkk..kk......',
    '........kkkggggggggggkkkkkk.....',
    '.......kkgggwwwkkwwwgggkkkk.....',
    '......kkggwwwwwwwwwwwwggkk......',
    '......kggwwwwwwkkwwwwwwggk......',
    '.....kggwwwwwwwkkwwwwwwwggk.....',
    '....kkggwwwwwwwkkwwwwwwwggkk....',
    '....kggwwwwwwwwkkwwwwwwwwggk....',
    '....kggwwwwwwwwkkwwwwwwwwggk....',
    '....kgwwwwwwwwwkkwwwwwwwwwgk....',
    '...kkgwwwwwwwwwkkwwwwwwwwwgkk...',
    '...kkgkkwwwwwwwkkrrrrrwwkkgkk...',
    '...kkgwwwwwwwwwwwwwwwwwwwwgkk...',
    '....kgwwwwwwwwwwwwwwwwwwwwgk....',
    '....kggwwwwwwwwwwwwwwwwwwggk....',
    '....kggwwwwwwwwwwwwwwwwwwggk....',
    '....kkggwwwwwwwwwwwwwwwwggkk....',
    '.....kggwwwwwwwwwwwwwwwwggk.....',
    '......kggwwwwwwwwwwwwwwggk......',
    '......kkggwwwwwwwwwwwwggkk......',
    '.......kkgggwwwkkwwwgggkk.......',
    '........kkkggggggggggkkk........',
    '..........kkkggggggkkk..........',
    '............kkkkkkkk............',
    '................................',
  ]);

  /// What starts the timer.
  static const play = Win95PictureData([
    '................',
    '................',
    '....kk..........',
    '....kekk........',
    '....keeekk......',
    '....keeeeekk....',
    '....keeeeeeekk..',
    '....keeeeeeeek..',
    '....keeeeeeekk..',
    '....keeeeekk....',
    '....keeekk......',
    '....kekk........',
    '....kk..........',
    '................',
  ]);

  /// A question mark, 32 pixels wide and high.
  static const question = Win95PictureData([
    '................................',
    '................................',
    '................................',
    '............kkkkkkkk............',
    '.........kkkwwwwwwwwkkk.........',
    '.......kkkwwwwwwwwwwwwkkk.......',
    '......kkwwwwwwwwwwwwwwwwkk......',
    '.....kkwwwwwwbbbbbbwwwwwwkk.....',
    '....kkwwwwwwbbbbbbbbwwwwwwkk....',
    '...kkwwwwwwbbbwwwwbbbwwwwwwkk...',
    '...kwwwwwwwbbbwwwwbbbwwwwwwwk...',
    '..kkwwwwwwwwwwwwwwbbbwwwwwwwkk..',
    '..kwwwwwwwwwwwwwwbbbwwwwwwwwwk..',
    '..kwwwwwwwwwwwwbbbbwwwwwwwwwwk..',
    '.kkwwwwwwwwwwwwbbbwwwwwwwwwwwkk.',
    '.kkwwwwwwwwwwwwbbbwwwwwwwwwwwkk.',
    '.kkwwwwwwwwwwwwwwwwwwwwwwwwwwkk.',
    '.kkwwwwwwwwwwwwbbbwwwwwwwwwwwkk.',
    '..kwwwwwwwwwwwwbbbwwwwwwwwwwwk..',
    '..kwwwwwwwwwwwwwwwwwwwwwwwwwwk..',
    '..kkwwwwwwwwwwwwwwwwwwwwwwwwkk..',
    '...kwwwwwwwwwwwwwwwwwwwwwwwwk...',
    '...kkwwwwwwwwwwwwwwwwwwwwwwkk...',
    '....kkwwwwwwwwwwwwwwwwwwwwkk....',
    '.....kkwwwwwwwwwwwwwwwwwwkk.....',
    '......kkwwwwwwwwwwwwwwwwkk......',
    '.......kkkwwwwwwwwwwwwkkk.......',
    '.........kkkwwwwkkkkkkk.........',
    '............kkkkkkkkk...........',
    '................................',
    '................................',
    '................................',
  ]);

  /// A warning, 32 pixels wide and high.
  static const caution = Win95PictureData(
    [
      '................................',
      '................................',
      '...............kk...............',
      '..............kkkk..............',
      '..............kkkk..............',
      '.............kkYYkk.............',
      '.............kkYYkk.............',
      '............kkYYYYkk............',
      '............kkYYYYkk............',
      '...........kkYYYYYYkk...........',
      '...........kkYYYYYYkk...........',
      '..........kkYYkkkkYYkk..........',
      '..........kkYYkkkkYYkk..........',
      '.........kkYYYkkkkYYYkk.........',
      '.........kkYYYkkkkYYYkk.........',
      '........kkYYYYkkkkYYYYkk........',
      '........kkYYYYkkkkYYYYkk........',
      '.......kkYYYYYYkkYYYYYYkk.......',
      '.......kkYYYYYYkkYYYYYYkk.......',
      '......kkYYYYYYYkkYYYYYYYkk......',
      '......kkYYYYYYYYYYYYYYYYkk......',
      '.....kkYYYYYYYYYYYYYYYYYYkk.....',
      '.....kkYYYYYYYkkkkYYYYYYYkk.....',
      '....kkYYYYYYYYkkkkYYYYYYYYkk....',
      '....kkYYYYYYYYkkkkYYYYYYYYkk....',
      '...kkYYYYYYYYYYYYYYYYYYYYYYkk...',
      '...kkYYYYYYYYYYYYYYYYYYYYYYkk...',
      '..kkYYYYYYYYYYYYYYYYYYYYYYYYkk..',
      '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
      '................................',
      '................................',
      '................................',
    ],
    colors: {'Y': Color(0xFFFFFF00)},
  );

  /// Three sliders.
  static const sliders = Win95PictureData([
    '................',
    '................',
    '...sss..........',
    '.sssrssssssssss.',
    '...srs..........',
    '...sss..........',
    '.........sss....',
    '.sssssssssrssss.',
    '.........srs....',
    '.........sss....',
    '.....sss........',
    '.sssssrssssssss.',
    '.....srs........',
    '.....sss........',
    '................',
    '................',
  ]);
}
