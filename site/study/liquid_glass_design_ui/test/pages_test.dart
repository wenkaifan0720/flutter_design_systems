import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;

import '../../stint_core/test/support/pages.dart';
import 'support/stint.dart';

// Every page in each of its states is drawn with its glass once, where it is measured in the picture; what is asked without one is asked on
// plain panes.
void main() => checkPages(
  app: stintPlain,
  measured: stint,
  sleeps: true,
  loadFonts: loadFaces,
  filterStopsUnless: 'the options are rows with a checkmark, each a button',
  fieldInset: const {402: (12, 'Messages\' own stands 28 from an iPhone\'s sides, its cards and its talk 16')},
  roles: (width) => width < 1024 ? _touch : _mac,
  columnsUnless: const {
    'the filters': 'a popover points with its tail at the middle of its key',
    'the dots of a chat': 'a Mac\'s menu opens in line with the start of its key',
  },
  // A project's tasks have the key for a new one in the bar, which its other views have not. Over an inspector the search beside it takes its
  // place a picture late.
  switchesUnless: {
    for (final (sign, what) in [(CupertinoIcons.plus, 'is gone'), (CupertinoIcons.search, 'moves')]) '"${String.fromCharCode(sign.codePoint)}" $what': 'the key for a new task comes and goes',
  },
  sizesUnless: const {
    '("Send") and 41 ("Cancel")': 'Messages\' own: the key beside the field is as high as the field, the send key lies in it',
    '("Make the introduction shorter")': 'what is offered floats over the talk, as high as the field under it; a card has a card\'s buttons',
    '("Add up my week")': 'the same',
    '("Add files")': 'the place to let files go is a box of its own, with dashes round it',
    '48 ("Filters")': 'the key beside the search is as high as the search, whose ground it has; it is no button of glass',
  },
);

/// The sizes of Apple's text styles, by what they are for: on an iPhone and an iPad, and on a Mac.
const _touch = {
  'a page\'s title, a report\'s figure': (34.0, {600, 700}),
  'a heading of its own, a week\'s total': (22.0, {600, 700}),
  'a stage of the board, a page with nothing on it': (20.0, {400, 700}),
  'a heading, a name': (17.0, {500, 600}),
  'a row, what somebody says': (17.0, {400}),
  'a row\'s second line, a button on a card': (15.0, {400, 600}),
  'small: a time, a segment, a note': (13.0, {400, 500, 600}),
  'under a bar\'s title, a count': (12.0, {400, 500}),
  'whether a message was read': (11.0, {400}),
  'a place on the bar': (10.0, {500}),
};
const _mac = {
  'a report\'s figure': (26.0, {600}),
  'a page\'s title': (22.0, {700}),
  'the name of its panel, a heading of its own': (17.0, {600, 700}),
  'a page with nothing on it': (15.0, {700}),
  'a heading, a name': (13.0, {500, 600, 700}),
  'a row, what somebody says': (13.0, {400}),
  'a row\'s second line, a button, small': (11.0, {400, 500, 600}),
  'a count in the sidebar': (10.0, {500}),
};
