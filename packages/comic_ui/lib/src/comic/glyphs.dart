/// Comic's glyph vocabulary. Directional controls mirror their marks in RTL.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The one icon set used by Comic and its kit adapters.
abstract final class ComicGlyphs {
  /// The glyphs Comic's parts draw by role (ui_core's `RawGlyph`): a close key, the chevrons, a check, the tones' marks.
  /// [ComicThemeData.glyphs] starts from these; an app's roles given there are drawn in their place, and `RawGlyph.values`
  /// lists every role.
  ///
  /// ```dart
  /// final theme = ComicThemeData(glyphs: RawGlyphs({RawGlyph.close: (context) => const Text('×')}));
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.chevronUp,
    RawGlyph.sortDescending: LucideIcons.chevronDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.octagonAlert,
  });

  /// The add mark.
  static const IconData add = LucideIcons.plus;

  /// The arrowLeft mark.
  static const IconData arrowLeft = LucideIcons.arrowLeft;

  /// The arrowRight mark.
  static const IconData arrowRight = LucideIcons.arrowRight;

  /// The back mark; it points the other way right to left.
  static const IconData back = LucideIcons.arrowLeftDir;

  /// The bell mark.
  static const IconData bell = LucideIcons.bell;

  /// The book mark: an open book, for a library or a reading list.
  static const IconData book = LucideIcons.bookOpen;

  /// The bookmark mark: a ribbon, for a saved place or a favourite.
  static const IconData bookmark = LucideIcons.bookmark;

  /// The calendar mark.
  static const IconData calendar = LucideIcons.calendar;

  /// The camera mark.
  static const IconData camera = LucideIcons.camera;

  /// The check mark.
  static const IconData check = LucideIcons.check;

  /// The chevronDown mark.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// The chevronLeft mark.
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// The chevronRight mark.
  static const IconData chevronRight = LucideIcons.chevronRight;

  /// The chevronUp mark.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// The circleCheck mark.
  static const IconData circleCheck = LucideIcons.circleCheck;

  /// The clear mark.
  static const IconData clear = LucideIcons.x;

  /// The close mark.
  static const IconData close = LucideIcons.x;

  /// The contacts mark.
  static const IconData contacts = LucideIcons.contact;

  /// The danger mark.
  static const IconData danger = LucideIcons.octagonAlert;

  /// The delete mark.
  static const IconData delete = LucideIcons.trash2;

  /// The devices mark.
  static const IconData devices = LucideIcons.monitorSmartphone;

  /// The edit mark: a pencil.
  static const IconData edit = LucideIcons.pencil;

  /// The email mark.
  static const IconData email = LucideIcons.mail;

  /// The external mark.
  static const IconData external = LucideIcons.externalLink;

  /// The forward mark; it points the other way right to left.
  static const IconData forward = LucideIcons.chevronRightDir;

  /// The heart mark, for a favourite or a like.
  static const IconData heart = LucideIcons.heart;

  /// The hide mark.
  static const IconData hide = LucideIcons.eyeOff;

  /// The house mark.
  static const IconData house = LucideIcons.house;

  /// The info mark.
  static const IconData info = LucideIcons.info;

  /// The key mark.
  static const IconData key = LucideIcons.keyRound;

  /// The location mark.
  static const IconData location = LucideIcons.mapPin;

  /// The lock mark.
  static const IconData lock = LucideIcons.lock;

  /// The mapPin mark.
  static const IconData mapPin = LucideIcons.mapPin;

  /// The microphone mark.
  static const IconData microphone = LucideIcons.mic;

  /// The minus mark.
  static const IconData minus = LucideIcons.minus;

  /// The more mark.
  static const IconData more = LucideIcons.ellipsis;

  /// The notifications mark.
  static const IconData notifications = LucideIcons.bell;

  /// The octagonAlert mark.
  static const IconData octagonAlert = LucideIcons.octagonAlert;

  /// The open mark; it points the other way right to left.
  static const IconData open = LucideIcons.chevronRightDir;

  /// The pending mark.
  static const IconData pending = LucideIcons.hourglass;

  /// The person mark.
  static const IconData person = LucideIcons.userRound;

  /// The phone mark.
  static const IconData phone = LucideIcons.phone;

  /// The photos mark.
  static const IconData photos = LucideIcons.image;

  /// The plus mark.
  static const IconData plus = LucideIcons.plus;

  /// The refresh mark.
  static const IconData refresh = LucideIcons.refreshCw;

  /// The remove mark.
  static const IconData remove = LucideIcons.minus;

  /// The search mark.
  static const IconData search = LucideIcons.search;

  /// The send mark; it flies the other way right to left.
  static const IconData send = LucideIcons.sendDir;

  /// The sendHorizontal mark; it flies the other way right to left.
  static const IconData sendHorizontal = LucideIcons.sendHorizontalDir;

  /// The settings mark: a cog.
  static const IconData settings = LucideIcons.settings;

  /// The share mark.
  static const IconData share = LucideIcons.share2;

  /// The share2 mark.
  static const IconData share2 = LucideIcons.share2;

  /// The show mark.
  static const IconData show = LucideIcons.eye;

  /// The signOut mark.
  static const IconData signOut = LucideIcons.logOutDir;

  /// The star mark, for a favourite or a rating.
  static const IconData star = LucideIcons.star;

  /// The success mark.
  static const IconData success = LucideIcons.circleCheck;

  /// The time mark.
  static const IconData time = LucideIcons.clock;

  /// The trash2 mark.
  static const IconData trash2 = LucideIcons.trash2;

  /// The triangleAlert mark.
  static const IconData triangleAlert = LucideIcons.triangleAlert;

  /// The upload mark.
  static const IconData upload = LucideIcons.upload;

  /// The verified mark.
  static const IconData verified = LucideIcons.badgeCheck;

  /// The warning mark.
  static const IconData warning = LucideIcons.triangleAlert;

  /// The x mark.
  static const IconData x = LucideIcons.x;
}
