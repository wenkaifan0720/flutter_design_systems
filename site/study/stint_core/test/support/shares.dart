import 'deal.dart';

export 'deal.dart' show turnOf;

/// A phone maker's, one whose drawing is all its own, and glass: by the names of
/// their folders and of their pages.
const _whole = {
  'one_design_ui',
  'pixel_art_ui',
  'liquid_glass_design_ui',
  'one_ui',
  'pixel_art',
  'liquid_glass',
};

/// Whether this [design] system tries all of what the others share. One that gives no
/// name does, too.
bool triesAll(String design) => design.isEmpty || _whole.contains(design);

/// Whether the walk [name] is taken on a phone ([phone]) or in a wide window in
/// this [design] system. What it tries is Stint's own and the same in all of them;
/// what the design system adds is the keys that are pressed on the way. So each takes
/// it one of the two ways, half of them the one and half the other, and three take
/// it both.
bool walksAt(String design, String name, {required bool phone}) =>
    triesAll(design) || (turnOf(design) + turnOf(name)).isEven == phone;

/// Whether this [design] system tries the values at [a] and [b] of two things
/// together: every value of each comes, in half of the ways they can meet. The other
/// half is another design system's.
bool half(String design, int a, int b) =>
    triesAll(design) || (turnOf(design) + a + b).isEven;

/// The frames in which a change of the page is looked at, for as long as it takes:
/// what flashes for one frame does so in the first ones or as a movement ends, and
/// is there however long a frame is.
final framesOfAChange = [
  for (var i = 0; i < 6; i++) const Duration(milliseconds: 16),
  for (var i = 0; i < 20; i++) const Duration(milliseconds: 32),
];
