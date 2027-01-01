/// Where Flutter leaves out the value of what is no control. Not exported.
library;

import 'package:flutter/foundation.dart';

import 'web_semantics.dart';

/// Whether the app runs where a screen reader gets the value of a button, a
/// slider and a text field alone: on a Mac.
///
/// The bridge of 3.47.0 and 3.50.3 makes a text of anything else, with its name
/// for its value: a bar was "Copying" and never "40%". A check box and a switch
/// have 1 or 0 there, also where the box is mixed. Nothing can be given to the
/// element from outside, so all this goes into the name. Once the engine has both,
/// it can go; nothing is said twice until then.
bool get losesValues =>
    defaultTargetPlatform == TargetPlatform.macOS && !RawWebSemantics.inBrowser;
