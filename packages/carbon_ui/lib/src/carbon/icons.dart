/// Carbon's icons: IBM's @carbon/icons (Apache-2.0, see
/// THIRD_PARTY_NOTICES), drawn from the CarbonIcons font the look bundles,
/// built from Carbon's own SVG files. Each icon is Carbon's 32 px drawing,
/// scaled; at 16 px and under, [CarbonIcon] draws Carbon's 16 px drawing
/// where Carbon has one.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/fonts.dart';
import 'theme.dart';

/// The family the icon font registers as.
///
/// {@category Theme}
const String carbonIconFamily = 'CarbonIcons';

/// The icons [CarbonIcon] draws, by Carbon's names (`arrow--down` is
/// [arrowDown], `trash-can` is [trashCan]): the ones Carbon's parts and
/// its example app use. Each is an `IconData`, so `Icon` draws it too; an
/// app needs no icon package of its own for them.
///
/// ```dart
/// CarbonIcon(CarbonIcons.calendar)
/// ```
///
/// {@category Theme}
abstract final class CarbonIcons {
  /// Carbon's `add`.
  static const IconData add = IconData(
    0xE000,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `add--alt`.
  static const IconData addAlt = IconData(
    0xE001,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `archive`.
  static const IconData archive = IconData(
    0xE002,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrow--down` (its 16 px drawing at 16 and under).
  static const IconData arrowDown = IconData(
    0xE003,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrow--left` (its 16 px drawing at 16 and under).
  static const IconData arrowLeft = IconData(
    0xE004,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrow--right` (its 16 px drawing at 16 and under).
  static const IconData arrowRight = IconData(
    0xE005,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrow--up` (its 16 px drawing at 16 and under).
  static const IconData arrowUp = IconData(
    0xE006,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrow--up-right`.
  static const IconData arrowUpRight = IconData(
    0xE007,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrows--horizontal`.
  static const IconData arrowsHorizontal = IconData(
    0xE008,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `arrows--vertical`.
  static const IconData arrowsVertical = IconData(
    0xE009,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `asleep` (its 16 px drawing at 16 and under).
  static const IconData asleep = IconData(
    0xE00A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `attachment`.
  static const IconData attachment = IconData(
    0xE00B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `book`.
  static const IconData book = IconData(
    0xE00C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `bookmark`.
  static const IconData bookmark = IconData(
    0xE00D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `bookmark--add`.
  static const IconData bookmarkAdd = IconData(
    0xE00E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `bookmark--filled`.
  static const IconData bookmarkFilled = IconData(
    0xE00F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `calendar`.
  static const IconData calendar = IconData(
    0xE010,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `camera`.
  static const IconData camera = IconData(
    0xE011,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `caret--down`.
  static const IconData caretDown = IconData(
    0xE012,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `catalog`.
  static const IconData catalog = IconData(
    0xE013,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chart--column`.
  static const IconData chartColumn = IconData(
    0xE014,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chat`.
  static const IconData chat = IconData(
    0xE015,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `checkbox`.
  static const IconData checkbox = IconData(
    0xE016,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `checkbox--checked`.
  static const IconData checkboxChecked = IconData(
    0xE017,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `checkmark`.
  static const IconData checkmark = IconData(
    0xE018,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `checkmark--filled` (its 16 px drawing at 16 and under).
  static const IconData checkmarkFilled = IconData(
    0xE019,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `checkmark--outline`.
  static const IconData checkmarkOutline = IconData(
    0xE01A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chevron--down` (its 16 px drawing at 16 and under).
  static const IconData chevronDown = IconData(
    0xE01B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chevron--left` (its 16 px drawing at 16 and under).
  static const IconData chevronLeft = IconData(
    0xE01C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chevron--right` (its 16 px drawing at 16 and under).
  static const IconData chevronRight = IconData(
    0xE01D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chevron--sort` (its 16 px drawing at 16 and under).
  static const IconData chevronSort = IconData(
    0xE01E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `chevron--up` (its 16 px drawing at 16 and under).
  static const IconData chevronUp = IconData(
    0xE01F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `circle-dash`.
  static const IconData circleDash = IconData(
    0xE020,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `close`.
  static const IconData close = IconData(
    0xE021,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `close--filled` (its 16 px drawing at 16 and under).
  static const IconData closeFilled = IconData(
    0xE022,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `close--outline`.
  static const IconData closeOutline = IconData(
    0xE023,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `column`.
  static const IconData column = IconData(
    0xE024,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `copy`.
  static const IconData copy = IconData(
    0xE025,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `dashboard`.
  static const IconData dashboard = IconData(
    0xE026,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `data-table`.
  static const IconData dataTable = IconData(
    0xE027,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `document`.
  static const IconData document = IconData(
    0xE028,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `download` (its 16 px drawing at 16 and under).
  static const IconData download = IconData(
    0xE029,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `draggable`.
  static const IconData draggable = IconData(
    0xE02A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `earth`.
  static const IconData earth = IconData(
    0xE02B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `edit`.
  static const IconData edit = IconData(
    0xE02C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `email`.
  static const IconData email = IconData(
    0xE02D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `error`.
  static const IconData error = IconData(
    0xE02E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `error--filled` (its 16 px drawing at 16 and under).
  static const IconData errorFilled = IconData(
    0xE02F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `favorite`.
  static const IconData favorite = IconData(
    0xE030,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `filter`.
  static const IconData filter = IconData(
    0xE031,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `filter--remove`.
  static const IconData filterRemove = IconData(
    0xE032,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `flag`.
  static const IconData flag = IconData(
    0xE033,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `folder`.
  static const IconData folder = IconData(
    0xE034,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `folder--move-to`.
  static const IconData folderMoveTo = IconData(
    0xE035,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `grid`.
  static const IconData grid = IconData(
    0xE036,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `headphones`.
  static const IconData headphones = IconData(
    0xE037,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `help` (its 16 px drawing at 16 and under).
  static const IconData help = IconData(
    0xE038,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `help--filled`.
  static const IconData helpFilled = IconData(
    0xE039,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `home`.
  static const IconData home = IconData(
    0xE03A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `image`.
  static const IconData image = IconData(
    0xE03B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `in-progress`.
  static const IconData inProgress = IconData(
    0xE03C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `incomplete`.
  static const IconData incomplete = IconData(
    0xE03D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `information` (its 16 px drawing at 16 and under).
  static const IconData information = IconData(
    0xE03E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `information--filled`.
  static const IconData informationFilled = IconData(
    0xE03F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `information--square--filled`.
  static const IconData informationSquareFilled = IconData(
    0xE040,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `keyboard`.
  static const IconData keyboard = IconData(
    0xE041,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `launch` (its 16 px drawing at 16 and under).
  static const IconData launch = IconData(
    0xE042,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `light` (its 16 px drawing at 16 and under).
  static const IconData light = IconData(
    0xE043,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `link`.
  static const IconData link = IconData(
    0xE044,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `list`.
  static const IconData list = IconData(
    0xE045,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `list--checked`.
  static const IconData listChecked = IconData(
    0xE046,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `location`.
  static const IconData location = IconData(
    0xE047,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `locked`.
  static const IconData locked = IconData(
    0xE048,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `login`.
  static const IconData login = IconData(
    0xE049,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `logout`.
  static const IconData logout = IconData(
    0xE04A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `mail--all`.
  static const IconData mailAll = IconData(
    0xE04B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `menu` (its 16 px drawing at 16 and under).
  static const IconData menu = IconData(
    0xE04C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `microphone`.
  static const IconData microphone = IconData(
    0xE04D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `misuse` (its 16 px drawing at 16 and under).
  static const IconData misuse = IconData(
    0xE04E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `no-image`.
  static const IconData noImage = IconData(
    0xE04F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `notebook`.
  static const IconData notebook = IconData(
    0xE050,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `notification` (its 16 px drawing at 16 and under).
  static const IconData notification = IconData(
    0xE051,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `overflow-menu--horizontal`.
  static const IconData overflowMenuHorizontal = IconData(
    0xE052,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `overflow-menu--vertical`.
  static const IconData overflowMenuVertical = IconData(
    0xE053,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `pause` (its 16 px drawing at 16 and under).
  static const IconData pause = IconData(
    0xE054,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `phone`.
  static const IconData phone = IconData(
    0xE055,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `play` (its 16 px drawing at 16 and under).
  static const IconData play = IconData(
    0xE056,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `radio-button`.
  static const IconData radioButton = IconData(
    0xE057,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `redo`.
  static const IconData redo = IconData(
    0xE058,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `renew`.
  static const IconData renew = IconData(
    0xE059,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `reset`.
  static const IconData reset = IconData(
    0xE05A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `save` (its 16 px drawing at 16 and under).
  static const IconData save = IconData(
    0xE05B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `search` (its 16 px drawing at 16 and under).
  static const IconData search = IconData(
    0xE05C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `send`.
  static const IconData send = IconData(
    0xE05D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `settings` (its 16 px drawing at 16 and under).
  static const IconData settings = IconData(
    0xE05E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `settings--adjust`.
  static const IconData settingsAdjust = IconData(
    0xE05F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `share`.
  static const IconData share = IconData(
    0xE060,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `star` (its 16 px drawing at 16 and under).
  static const IconData star = IconData(
    0xE061,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `subtract`.
  static const IconData subtract = IconData(
    0xE062,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `subtract--alt`.
  static const IconData subtractAlt = IconData(
    0xE063,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `switcher`.
  static const IconData switcher = IconData(
    0xE064,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `tablet`.
  static const IconData tablet = IconData(
    0xE065,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `tag`.
  static const IconData tag = IconData(
    0xE066,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `tag--group`.
  static const IconData tagGroup = IconData(
    0xE067,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `task`.
  static const IconData task = IconData(
    0xE068,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `time`.
  static const IconData time = IconData(
    0xE069,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `timer`.
  static const IconData timer = IconData(
    0xE06A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `trash-can`.
  static const IconData trashCan = IconData(
    0xE06B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `trophy`.
  static const IconData trophy = IconData(
    0xE06C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `unlocked` (its 16 px drawing at 16 and under).
  static const IconData unlocked = IconData(
    0xE06D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `up-to-top`.
  static const IconData upToTop = IconData(
    0xE06E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `upload` (its 16 px drawing at 16 and under).
  static const IconData upload = IconData(
    0xE06F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `user` (its 16 px drawing at 16 and under).
  static const IconData user = IconData(
    0xE070,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `user--avatar` (its 16 px drawing at 16 and under).
  static const IconData userAvatar = IconData(
    0xE071,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `user--multiple`.
  static const IconData userMultiple = IconData(
    0xE072,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `view` (its 16 px drawing at 16 and under).
  static const IconData view = IconData(
    0xE073,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `view--off` (its 16 px drawing at 16 and under).
  static const IconData viewOff = IconData(
    0xE074,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `warning` (its 16 px drawing at 16 and under).
  static const IconData warning = IconData(
    0xE075,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `warning--alt` (its 16 px drawing at 16 and under).
  static const IconData warningAlt = IconData(
    0xE076,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `warning--alt--filled`.
  static const IconData warningAltFilled = IconData(
    0xE077,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `warning--filled` (its 16 px drawing at 16 and under).
  static const IconData warningFilled = IconData(
    0xE078,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );

  /// Carbon's `wifi--off`.
  static const IconData wifiOff = IconData(
    0xE079,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  );
}

// Carbon's 16 px drawings, by the 32 px icon's code point.
const Map<int, IconData> _small = {
  0xE003: IconData(
    0xE803,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE004: IconData(
    0xE804,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE005: IconData(
    0xE805,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE006: IconData(
    0xE806,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE00A: IconData(
    0xE80A,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE019: IconData(
    0xE819,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE01B: IconData(
    0xE81B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE01C: IconData(
    0xE81C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE01D: IconData(
    0xE81D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE01E: IconData(
    0xE81E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE01F: IconData(
    0xE81F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE022: IconData(
    0xE822,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE029: IconData(
    0xE829,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE02F: IconData(
    0xE82F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE038: IconData(
    0xE838,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE03E: IconData(
    0xE83E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE042: IconData(
    0xE842,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE043: IconData(
    0xE843,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE04C: IconData(
    0xE84C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE04E: IconData(
    0xE84E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE051: IconData(
    0xE851,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE054: IconData(
    0xE854,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE056: IconData(
    0xE856,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE05B: IconData(
    0xE85B,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE05C: IconData(
    0xE85C,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE05E: IconData(
    0xE85E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE061: IconData(
    0xE861,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE06D: IconData(
    0xE86D,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE06F: IconData(
    0xE86F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE070: IconData(
    0xE870,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE071: IconData(
    0xE871,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE073: IconData(
    0xE873,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE074: IconData(
    0xE874,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE075: IconData(
    0xE875,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE076: IconData(
    0xE876,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE078: IconData(
    0xE878,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
};

// The mark inside a filled icon (the ! of warningFilled), by code point.
const Map<int, IconData> _inner = {
  0xE019: IconData(
    0xF019,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE022: IconData(
    0xF022,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE02F: IconData(
    0xF02F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE039: IconData(
    0xF039,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE03F: IconData(
    0xF03F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE040: IconData(
    0xF040,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE04E: IconData(
    0xF04E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE077: IconData(
    0xF077,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE078: IconData(
    0xF078,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
};

// The 16 px drawings' inner marks.
const Map<int, IconData> _inner16 = {
  0xE019: IconData(
    0xF819,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE02F: IconData(
    0xF82F,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE04E: IconData(
    0xF84E,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
  0xE078: IconData(
    0xF878,
    fontFamily: carbonIconFamily,
    fontPackage: carbonFontPackage,
  ),
};

/// One of Carbon's icons: [icon] at [size] (16 by default, Carbon's), in
/// Carbon's 16 px drawing at 16 and under where Carbon has one. A filled
/// status icon takes [innerColor] for the mark inside it, as Carbon fills
/// a warning's ! in black; left null, the mark shows what lies under.
///
/// ```dart
/// const CarbonIcon(CarbonIcons.search, semanticLabel: 'Search')
/// ```
///
/// {@category Theme}
class CarbonIcon extends Icon {
  /// [icon], drawn in Carbon's drawing for its size.
  const CarbonIcon(
    super.icon, {
    super.key,
    super.size,
    super.color,
    super.semanticLabel,
    super.textDirection,
    super.applyTextScaling,
    this.innerColor,
  });

  /// The colour of the mark inside a filled icon; null leaves it clear.
  final Color? innerColor;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null || icon.fontFamily != carbonIconFamily) {
      return super.build(context);
    }
    final given = size ?? IconTheme.of(context).size ?? 16;
    final small = given <= 16 && _small.containsKey(icon.codePoint);
    final face = small ? _small[icon.codePoint]! : icon;
    // The 20 px drawing is this icon's own; the 16 px one is another glyph,
    // so a finder by this icon finds this widget alone.
    final drawn = !small
        ? super.build(context)
        : Icon(
            face,
            size: size,
            color: color,
            semanticLabel: semanticLabel,
            textDirection: textDirection,
            applyTextScaling: applyTextScaling,
          );
    final ink = innerColor;
    final mark = ink == null
        ? null
        : (small ? _inner16[icon.codePoint] : _inner[icon.codePoint]);
    if (mark == null) return drawn;
    return Stack(
      alignment: Alignment.center,
      children: [
        drawn,
        ExcludeSemantics(
          child: Icon(
            mark,
            size: size,
            color: ink,
            textDirection: textDirection,
            applyTextScaling: applyTextScaling,
          ),
        ),
      ],
    );
  }
}

/// Carbon's own glyph roles, beside ui_core's shared ones ([RawGlyph]):
/// each drawn by [CarbonThemeData.glyphs] like the rest.
///
/// ```dart
/// CarbonThemeData.white().copyWith(glyphs: CarbonGlyph.standard.merge(RawGlyphs({CarbonGlyph.empty: (context) => const CarbonIcon(CarbonIcons.bookmark)})))
/// ```
///
/// {@category Theme}
abstract final class CarbonGlyph {
  /// A picture's mark while it has none: Carbon's `image`.
  static const RawGlyph image = RawGlyph('carbon.image');

  /// A picture's mark when it fails to load: Carbon's `no-image`.
  static const RawGlyph brokenImage = RawGlyph('carbon.brokenImage');

  /// An empty status view's mark: Carbon's `book`.
  static const RawGlyph empty = RawGlyph('carbon.empty');

  /// An offline status view's mark: Carbon's `wifi--off`.
  static const RawGlyph offline = RawGlyph('carbon.offline');

  /// A neutral banner's mark: Carbon's `chat`.
  static const RawGlyph note = RawGlyph('carbon.note');

  /// A date range field's mark: Carbon's `calendar`.
  static const RawGlyph dateRange = RawGlyph('carbon.dateRange');

  /// A file upload's choose key: Carbon's `attachment`.
  static const RawGlyph attach = RawGlyph('carbon.attach');

  /// A chosen file's mark in a file upload: Carbon's `document`.
  static const RawGlyph file = RawGlyph('carbon.file');

  /// A danger key's mark when it is given none: Carbon's `trash-can`.
  static const RawGlyph delete = RawGlyph('carbon.delete');

  /// A combo box's mark: Carbon's `chevron--down`.
  static const RawGlyph combobox = RawGlyph('carbon.combobox');

  /// Carbon's glyphs, from its icon set ([CarbonIcon]): status in Carbon's
  /// filled status icons, chevrons and arrows as Carbon's parts draw them. A
  /// directional role (back, forward, the start and end chevrons) is drawn
  /// as it reads left to right, and the chevrons as they read right to left
  /// in a right-to-left page.
  static const RawGlyphs standard = RawGlyphs({
    RawGlyph.chevronStart: _chevronStart,
    RawGlyph.chevronEnd: _chevronEnd,
    RawGlyph.back: _back,
    RawGlyph.forward: _forward,
    RawGlyph.close: _close,
    RawGlyph.menu: _menu,
    RawGlyph.more: _more,
    RawGlyph.expand: _expand,
    RawGlyph.collapse: _collapse,
    RawGlyph.dropdown: _dropdown,
    RawGlyph.check: _check,
    RawGlyph.indeterminate: _indeterminate,
    RawGlyph.search: _search,
    RawGlyph.clear: _clear,
    RawGlyph.calendar: _calendar,
    RawGlyph.clock: _clock,
    RawGlyph.reveal: _reveal,
    RawGlyph.conceal: _conceal,
    RawGlyph.sortAscending: _sortAscending,
    RawGlyph.sortDescending: _sortDescending,
    RawGlyph.sortable: _sortable,
    RawGlyph.dragHandle: _dragHandle,
    RawGlyph.add: _add,
    RawGlyph.remove: _remove,
    RawGlyph.upload: _upload,
    RawGlyph.busy: _busy,
    RawGlyph.info: _info,
    RawGlyph.success: _success,
    RawGlyph.warning: _warning,
    RawGlyph.error: _error,
    CarbonGlyph.image: _ownImage,
    CarbonGlyph.brokenImage: _ownBrokenImage,
    CarbonGlyph.empty: _ownEmpty,
    CarbonGlyph.offline: _ownOffline,
    CarbonGlyph.note: _ownNote,
    CarbonGlyph.dateRange: _ownDateRange,
    CarbonGlyph.attach: _ownAttach,
    CarbonGlyph.file: _ownFile,
    CarbonGlyph.delete: _ownDelete,
    CarbonGlyph.combobox: _ownCombobox,
  });
}

/// [glyph] as the theme's [CarbonThemeData.glyphs] draw it, at [size] in
/// [color] when given, else in the `IconTheme` around it.
///
/// ```dart
/// carbonGlyph(context, RawGlyph.close, size: 16)
/// ```
///
/// {@category Theme}
Widget carbonGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) => CarbonTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

Widget _chevronStart(BuildContext context) =>
    _turned(context, CarbonIcons.chevronLeft, CarbonIcons.chevronRight);

Widget _chevronEnd(BuildContext context) =>
    _turned(context, CarbonIcons.chevronRight, CarbonIcons.chevronLeft);

// A chevron right to left is the set's own [rtl] chevron: the set mirrors
// a directional glyph, so it is mirrored here once more and reads as drawn.
Widget _turned(BuildContext context, IconData ltr, IconData rtl) =>
    Directionality.of(context) == TextDirection.rtl
    ? Transform.flip(flipX: true, child: CarbonIcon(rtl))
    : CarbonIcon(ltr);

Widget _back(BuildContext context) => const CarbonIcon(CarbonIcons.arrowLeft);

Widget _forward(BuildContext context) =>
    const CarbonIcon(CarbonIcons.arrowRight);

Widget _close(BuildContext context) => const CarbonIcon(CarbonIcons.close);

Widget _menu(BuildContext context) => const CarbonIcon(CarbonIcons.menu);

Widget _more(BuildContext context) =>
    const CarbonIcon(CarbonIcons.overflowMenuHorizontal);

Widget _expand(BuildContext context) =>
    const CarbonIcon(CarbonIcons.chevronDown);

Widget _collapse(BuildContext context) =>
    const CarbonIcon(CarbonIcons.chevronUp);

Widget _dropdown(BuildContext context) =>
    const CarbonIcon(CarbonIcons.chevronDown);

Widget _check(BuildContext context) => const CarbonIcon(CarbonIcons.checkmark);

Widget _indeterminate(BuildContext context) =>
    const CarbonIcon(CarbonIcons.subtract);

Widget _search(BuildContext context) => const CarbonIcon(CarbonIcons.search);

Widget _clear(BuildContext context) => const CarbonIcon(CarbonIcons.close);

Widget _calendar(BuildContext context) =>
    const CarbonIcon(CarbonIcons.calendar);

Widget _clock(BuildContext context) => const CarbonIcon(CarbonIcons.time);

Widget _reveal(BuildContext context) => const CarbonIcon(CarbonIcons.view);

Widget _conceal(BuildContext context) => const CarbonIcon(CarbonIcons.viewOff);

Widget _sortAscending(BuildContext context) =>
    const CarbonIcon(CarbonIcons.arrowUp);

Widget _sortDescending(BuildContext context) =>
    const CarbonIcon(CarbonIcons.arrowDown);

Widget _sortable(BuildContext context) =>
    const CarbonIcon(CarbonIcons.arrowsVertical);

Widget _dragHandle(BuildContext context) =>
    const CarbonIcon(CarbonIcons.draggable);

Widget _add(BuildContext context) => const CarbonIcon(CarbonIcons.add);

Widget _remove(BuildContext context) => const CarbonIcon(CarbonIcons.subtract);

Widget _upload(BuildContext context) => const CarbonIcon(CarbonIcons.upload);

Widget _busy(BuildContext context) => const CarbonIcon(CarbonIcons.inProgress);

Widget _info(BuildContext context) =>
    const CarbonIcon(CarbonIcons.informationFilled);

Widget _success(BuildContext context) =>
    const CarbonIcon(CarbonIcons.checkmarkFilled);

Widget _warning(BuildContext context) =>
    const CarbonIcon(CarbonIcons.warningFilled);

Widget _error(BuildContext context) =>
    const CarbonIcon(CarbonIcons.errorFilled);

Widget _ownImage(BuildContext context) => const CarbonIcon(CarbonIcons.image);

Widget _ownBrokenImage(BuildContext context) =>
    const CarbonIcon(CarbonIcons.noImage);

Widget _ownEmpty(BuildContext context) => const CarbonIcon(CarbonIcons.book);

Widget _ownOffline(BuildContext context) =>
    const CarbonIcon(CarbonIcons.wifiOff);

Widget _ownNote(BuildContext context) => const CarbonIcon(CarbonIcons.chat);

Widget _ownDateRange(BuildContext context) =>
    const CarbonIcon(CarbonIcons.calendar);

Widget _ownAttach(BuildContext context) =>
    const CarbonIcon(CarbonIcons.attachment);

Widget _ownFile(BuildContext context) => const CarbonIcon(CarbonIcons.document);

Widget _ownDelete(BuildContext context) =>
    const CarbonIcon(CarbonIcons.trashCan);

Widget _ownCombobox(BuildContext context) =>
    const CarbonIcon(CarbonIcons.chevronDown);
