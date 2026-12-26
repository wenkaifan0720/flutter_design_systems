import 'package:ui_core/ui_core.dart' show RawPressReach;

// How far a press may slide off a part before it is let go (ui_core's RawPressReach), counted from the edge of the box that takes the
// part's taps, which is the shape drawn for most of them and a larger box round a small control on a Mac.

/// A button's, which [GlassScope] gives everything under it: a finger keeps the press until it is 70 points past the edge, as Apple's
/// buttons keep theirs (SwiftUI's and UIKit's, of glass and plain, on iOS 27.2, from the edge of the shape they draw); a mouse or a
/// trackpad until it leaves the box, as a Mac's controls track it. Both press again when the pointer comes back within.
const buttonReach = RawPressReach.beyondEdge(70);

/// A row's or a cell's: let go at its own edge, as Apple's list rows are (SwiftUI's List and UITableView), so that a press slid on to
/// the next row, or the next answer of an alert, chooses neither.
const rowReach = RawPressReach.beyondEdge(0);

/// A part that follows the finger itself and chooses by where it is let go (the switch, the edit menu, the colour grid): its own
/// tracking decides, and the button under it keeps Flutter's tap.
const ownReach = RawPressReach.fallback;
