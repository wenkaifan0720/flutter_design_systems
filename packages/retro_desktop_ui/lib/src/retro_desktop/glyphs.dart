import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// The glyph vocabulary drawn by Retro Desktop components.
abstract final class RetroDesktopGlyphs {
  /// The look's glyph for each role the parts share ([RawGlyph.values]), from Lucide.
  static const Map<RawGlyph, IconData> byRole = {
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
    RawGlyph.clear: LucideIcons.circleX,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    // A list's reorder grip: three bars, as the period's lists drew it.
    RawGlyph.dragHandle: LucideIcons.menu,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.hourglass,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  };

  /// [byRole] as the set a theme holds ([RetroDesktopThemeData.glyphs]): the glyphs the parts draw unless an app gives
  /// its own roles.
  ///
  /// ```dart
  /// RetroDesktopThemeData.classic().copyWith(glyphs: RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons(byRole);

  /// folder glyph.
  static const IconData folder = LucideIcons.folder;

  /// add glyph.
  static const IconData add = LucideIcons.plus;

  /// alarm clock glyph.
  static const IconData alarmClock = LucideIcons.alarmClock;

  /// arrow left glyph.
  static const IconData arrowLeft = LucideIcons.arrowLeft;

  /// arrow right glyph.
  static const IconData arrowRight = LucideIcons.arrowRight;

  /// back glyph.
  static const IconData back = LucideIcons.arrowLeft;

  /// bell glyph.
  static const IconData bell = LucideIcons.bell;

  /// book glyph.
  static const IconData book = LucideIcons.bookOpen;

  /// calendar glyph.
  static const IconData calendar = LucideIcons.calendar;

  /// calendar days glyph.
  static const IconData calendarDays = LucideIcons.calendarDays;

  /// camera glyph.
  static const IconData camera = LucideIcons.camera;

  /// check glyph.
  static const IconData check = LucideIcons.check;

  /// chevron down glyph.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// chevron left glyph.
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// chevron right glyph.
  static const IconData chevronRight = LucideIcons.chevronRight;

  /// chevron up glyph.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// circle alert glyph.
  static const IconData circleAlert = LucideIcons.circleAlert;

  /// circle check glyph.
  static const IconData circleCheck = LucideIcons.circleCheck;

  /// clear glyph.
  static const IconData clear = LucideIcons.circleX;

  /// clock glyph.
  static const IconData clock = LucideIcons.clock;

  /// close glyph.
  static const IconData close = LucideIcons.x;

  /// cloud glyph.
  static const IconData cloud = LucideIcons.cloud;

  /// cloud check glyph.
  static const IconData cloudCheck = LucideIcons.cloudCheck;

  /// cloud rain glyph.
  static const IconData cloudRain = LucideIcons.cloudRain;

  /// collapse glyph.
  static const IconData collapse = LucideIcons.chevronUp;

  /// contacts glyph.
  static const IconData contacts = LucideIcons.contact;

  /// danger glyph.
  static const IconData danger = LucideIcons.octagonAlert;

  /// delete glyph.
  static const IconData delete = LucideIcons.trash2;

  /// devices glyph.
  static const IconData devices = LucideIcons.monitorSmartphone;

  /// email glyph.
  static const IconData email = LucideIcons.mail;

  /// expand glyph.
  static const IconData expand = LucideIcons.chevronDown;

  /// external glyph.
  static const IconData external = LucideIcons.externalLink;

  /// eye glyph.
  static const IconData eye = LucideIcons.eye;

  /// eye off glyph.
  static const IconData eyeOff = LucideIcons.eyeOff;

  /// file text glyph.
  static const IconData fileText = LucideIcons.fileText;

  /// forward glyph.
  static const IconData forward = LucideIcons.chevronRight;

  /// hammer glyph.
  static const IconData hammer = LucideIcons.hammer;

  /// hide glyph.
  static const IconData hide = LucideIcons.eyeOff;

  /// hourglass glyph.
  static const IconData hourglass = LucideIcons.hourglass;

  /// inbox glyph.
  static const IconData inbox = LucideIcons.inbox;

  /// info glyph.
  static const IconData info = LucideIcons.info;

  /// key glyph.
  static const IconData key = LucideIcons.keyRound;

  /// list checks glyph.
  static const IconData listChecks = LucideIcons.listChecks;

  /// location glyph.
  static const IconData location = LucideIcons.mapPin;

  /// lock glyph.
  static const IconData lock = LucideIcons.lock;

  /// menu glyph.
  static const IconData menu = LucideIcons.menu;

  /// microphone glyph.
  static const IconData microphone = LucideIcons.mic;

  /// minus glyph.
  static const IconData minus = LucideIcons.minus;

  /// more glyph.
  static const IconData more = LucideIcons.ellipsis;

  /// notebook glyph.
  static const IconData notebook = LucideIcons.notebook;

  /// notifications glyph.
  static const IconData notifications = LucideIcons.bell;

  /// open glyph.
  static const IconData open = LucideIcons.chevronsRight;

  /// pending glyph.
  static const IconData pending = LucideIcons.hourglass;

  /// person glyph.
  static const IconData person = LucideIcons.user;

  /// phone glyph.
  static const IconData phone = LucideIcons.phone;

  /// photos glyph.
  static const IconData photos = LucideIcons.images;

  /// plus glyph.
  static const IconData plus = LucideIcons.plus;

  /// refresh glyph.
  static const IconData refresh = LucideIcons.refreshCw;

  /// remove glyph.
  static const IconData remove = LucideIcons.minus;

  /// search glyph.
  static const IconData search = LucideIcons.search;

  /// send glyph.
  static const IconData send = LucideIcons.send;

  /// settings glyph.
  static const IconData settings = LucideIcons.settings;

  /// share glyph.
  static const IconData share = LucideIcons.share2;

  /// show glyph.
  static const IconData show = LucideIcons.eye;

  /// sign out glyph: its arrow points out of the page's reading direction, and turns with the text right to left.
  static const IconData signOut = LucideIcons.logOutDir;

  /// success glyph.
  static const IconData success = LucideIcons.circleCheck;

  /// sunrise glyph.
  static const IconData sunrise = LucideIcons.sunrise;

  /// tag glyph.
  static const IconData tag = LucideIcons.tag;

  /// time glyph.
  static const IconData time = LucideIcons.clock;

  /// triangle alert glyph.
  static const IconData triangleAlert = LucideIcons.triangleAlert;

  /// upload glyph.
  static const IconData upload = LucideIcons.upload;

  /// user glyph.
  static const IconData user = LucideIcons.user;

  /// verified glyph.
  static const IconData verified = LucideIcons.badgeCheck;

  /// warning glyph.
  static const IconData warning = LucideIcons.triangleAlert;

  /// wind glyph.
  static const IconData wind = LucideIcons.wind;

  /// x glyph.
  static const IconData x = LucideIcons.x;
}

/// A glyph by its role ([RawGlyph]), drawn from the theme's set ([RetroDesktopThemeData.glyphs]) in the icon size and
/// colour in force, or in [size] and [color] when given. A role that points along the line ([RawGlyph.chevronEnd])
/// mirrors right to left.
///
/// ```dart
/// RetroDesktopGlyph(RawGlyph.close)
/// ```
class RetroDesktopGlyph extends StatelessWidget {
  /// The theme's glyph for [role].
  const RetroDesktopGlyph(this.role, {super.key, this.size, this.color});

  /// What the glyph says.
  final RawGlyph role;

  /// Its size; null: the icon size in force.
  final double? size;

  /// Its colour; null: the icon colour in force.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyphs = RetroDesktopTheme.of(context).glyphs;
    // Built below the size and colour, so a role an app draws with a builder reads them too; centred at its own size
    // where a part gives it a fixed cell, as an Icon stands, so a drawn glyph is not stretched to the cell.
    final Widget glyph = Builder(
      builder: (context) => Align(
        widthFactor: 1,
        heightFactor: 1,
        child: glyphs.build(context, role),
      ),
    );
    if (size == null && color == null) return glyph;
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: glyph,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
