import 'package:flutter/widgets.dart' show BuildContext;
import 'package:ui_core/ui_core.dart' show RawPressReach;

import 'scaled.dart' show MacScaled;
import 'sizes.dart' show GlassSizes;

// How far a press may slide off a part before it is let go (ui_core's RawPressReach), counted from the edge of the box that takes the
// part's taps, which is the shape drawn for most of them and a larger box round a small control on a Mac.

/// A button's, which [GlassScope] gives everything under it: a finger keeps the press until it is 70 points past the edge, as Apple's
/// buttons keep theirs (SwiftUI's and UIKit's, of glass and plain, on iOS 27.2, from the edge of the shape they draw). A mouse or a
/// trackpad keeps it until it leaves the box, as a Mac's controls track it, and with an iPad's sizes until it is 25 points past the edge
/// (in a page that scrolls, SwiftUI's glass button on iPadOS 27.2 lets go 25 to 34 points past). All press again when the pointer comes
/// back within.
RawPressReach buttonReach(BuildContext context) =>
    GlassSizes.isDesktopOf(context) || MacScaled.isOver(context)
    ? const RawPressReach.beyondEdge(70)
    : const RawPressReach.beyondEdge(70, pointer: 25);

/// A bar's button's, which a bar gives what is in its row, a sidebar's head too: a finger keeps the press until it is 25 points past the
/// edge, as Apple's bar buttons keep theirs (on iOS 27.2 SwiftUI's toolbar button lets go 20 to 25 points past the circle it draws, UIKit's
/// bar button item 25 to 30); a mouse or a trackpad as a button's.
const barReach = RawPressReach.beyondEdge(25);

/// A row's or a cell's: let go at its own edge, as Apple's list rows are (SwiftUI's List and UITableView), so that a press slid on to
/// the next row chooses neither. An alert's answers let go there too, and the answer the finger has slid on to is chosen instead.
const rowReach = RawPressReach.beyondEdge(0);

/// A part that follows the finger itself and chooses by where it is let go (the switch, the edit menu, the colour grid): its own
/// tracking decides, and the button under it keeps Flutter's tap.
const ownReach = RawPressReach.fallback;
