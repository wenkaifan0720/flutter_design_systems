/// Sketch's icons, drawn by hand: Lucide's outlines (ISC, see
/// THIRD_PARTY_NOTICES) taken from their strokes and drawn with the pencil,
/// each line a little off its course, each circle not quite closed, each end
/// run on a hair. Text stays crisp; the icons carry the hand.
library;

import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'pencil.dart';
import 'theme.dart';

/// The icons [SketchIcon] draws by hand: Lucide's, one name each, as
/// `LucideIcons` names them (the same `IconData`, so a part that takes an
/// `IconData` takes these, and `Icon` draws them as Lucide's glyph). An app
/// needs no icon package of its own for them.
///
/// ```dart
/// SketchIcon(SketchIcons.calendar)
/// ```
///
/// {@category Theme}
abstract final class SketchIcons {
  /// Lucide's `archive`.
  static const IconData archive = LucideIcons.archive;

  /// Lucide's `arrow-down`.
  static const IconData arrowDown = LucideIcons.arrowDown;

  /// Lucide's `arrow-left`.
  static const IconData arrowLeft = LucideIcons.arrowLeft;

  /// Lucide's `arrow-left-right`.
  static const IconData arrowLeftRight = LucideIcons.arrowLeftRight;

  /// Lucide's `arrow-right`.
  static const IconData arrowRight = LucideIcons.arrowRight;

  /// Lucide's `arrow-up`.
  static const IconData arrowUp = LucideIcons.arrowUp;

  /// Lucide's `arrow-up-down`.
  static const IconData arrowUpDown = LucideIcons.arrowUpDown;

  /// Lucide's `bell`.
  static const IconData bell = LucideIcons.bell;

  /// Lucide's `book-marked`.
  static const IconData bookMarked = LucideIcons.bookMarked;

  /// Lucide's `book-open`.
  static const IconData bookOpen = LucideIcons.bookOpen;

  /// Lucide's `bookmark`.
  static const IconData bookmark = LucideIcons.bookmark;

  /// Lucide's `calendar`.
  static const IconData calendar = LucideIcons.calendar;

  /// Lucide's `calendar-days`.
  static const IconData calendarDays = LucideIcons.calendarDays;

  /// Lucide's `calendar-range`.
  static const IconData calendarRange = LucideIcons.calendarRange;

  /// Lucide's `camera`.
  static const IconData camera = LucideIcons.camera;

  /// Lucide's `chart-no-axes-column`.
  static const IconData chartNoAxesColumn = LucideIcons.chartNoAxesColumn;

  /// Lucide's `check`.
  static const IconData check = LucideIcons.check;

  /// Lucide's `chevron-down`.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// Lucide's `chevron-left`.
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// Lucide's `chevron-right`.
  static const IconData chevronRight = LucideIcons.chevronRight;

  /// Lucide's `chevron-up`.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// Lucide's `chevrons-up-down`.
  static const IconData chevronsUpDown = LucideIcons.chevronsUpDown;

  /// Lucide's `circle`.
  static const IconData circle = LucideIcons.circle;

  /// Lucide's `circle-alert`.
  static const IconData circleAlert = LucideIcons.circleAlert;

  /// Lucide's `circle-check`.
  static const IconData circleCheck = LucideIcons.circleCheck;

  /// Lucide's `circle-help`.
  static const IconData circleHelp = LucideIcons.circleHelp;

  /// Lucide's `circle-x`.
  static const IconData circleX = LucideIcons.circleX;

  /// Lucide's `clipboard-list`.
  static const IconData clipboardList = LucideIcons.clipboardList;

  /// Lucide's `clock`.
  static const IconData clock = LucideIcons.clock;

  /// Lucide's `clock-3`.
  static const IconData clock3 = LucideIcons.clock3;

  /// Lucide's `command`.
  static const IconData command = LucideIcons.command;

  /// Lucide's `copy`.
  static const IconData copy = LucideIcons.copy;

  /// Lucide's `download`.
  static const IconData download = LucideIcons.download;

  /// Lucide's `ellipsis`.
  static const IconData ellipsis = LucideIcons.ellipsis;

  /// Lucide's `ellipsis-vertical`.
  static const IconData ellipsisVertical = LucideIcons.ellipsisVertical;

  /// Lucide's `external-link`.
  static const IconData externalLink = LucideIcons.externalLink;

  /// Lucide's `eye`.
  static const IconData eye = LucideIcons.eye;

  /// Lucide's `eye-off`.
  static const IconData eyeOff = LucideIcons.eyeOff;

  /// Lucide's `file`.
  static const IconData file = LucideIcons.file;

  /// Lucide's `flag`.
  static const IconData flag = LucideIcons.flag;

  /// Lucide's `folder`.
  static const IconData folder = LucideIcons.folder;

  /// Lucide's `folder-input`.
  static const IconData folderInput = LucideIcons.folderInput;

  /// Lucide's `funnel`.
  static const IconData funnel = LucideIcons.funnel;

  /// Lucide's `globe`.
  static const IconData globe = LucideIcons.globe;

  /// Lucide's `grip-vertical`.
  static const IconData gripVertical = LucideIcons.gripVertical;

  /// Lucide's `headphones`.
  static const IconData headphones = LucideIcons.headphones;

  /// Lucide's `heart`.
  static const IconData heart = LucideIcons.heart;

  /// Lucide's `house`.
  static const IconData house = LucideIcons.house;

  /// Lucide's `image`.
  static const IconData image = LucideIcons.image;

  /// Lucide's `image-off`.
  static const IconData imageOff = LucideIcons.imageOff;

  /// Lucide's `inbox`.
  static const IconData inbox = LucideIcons.inbox;

  /// Lucide's `info`.
  static const IconData info = LucideIcons.info;

  /// Lucide's `library`.
  static const IconData library = LucideIcons.library;

  /// Lucide's `library-big`.
  static const IconData libraryBig = LucideIcons.libraryBig;

  /// Lucide's `link`.
  static const IconData link = LucideIcons.link;

  /// Lucide's `list-checks`.
  static const IconData listChecks = LucideIcons.listChecks;

  /// Lucide's `list-filter`.
  static const IconData listFilter = LucideIcons.listFilter;

  /// Lucide's `loader`.
  static const IconData loader = LucideIcons.loader;

  /// Lucide's `lock`.
  static const IconData lock = LucideIcons.lock;

  /// Lucide's `lock-open`.
  static const IconData lockOpen = LucideIcons.lockOpen;

  /// Lucide's `log-in`.
  static const IconData logIn = LucideIcons.logIn;

  /// Lucide's `log-out`.
  static const IconData logOut = LucideIcons.logOut;

  /// Lucide's `mail`.
  static const IconData mail = LucideIcons.mail;

  /// Lucide's `map-pin`.
  static const IconData mapPin = LucideIcons.mapPin;

  /// Lucide's `menu`.
  static const IconData menu = LucideIcons.menu;

  /// Lucide's `message-circle`.
  static const IconData messageCircle = LucideIcons.messageCircle;

  /// Lucide's `message-square`.
  static const IconData messageSquare = LucideIcons.messageSquare;

  /// Lucide's `mic`.
  static const IconData mic = LucideIcons.mic;

  /// Lucide's `minus`.
  static const IconData minus = LucideIcons.minus;

  /// Lucide's `moon`.
  static const IconData moon = LucideIcons.moon;

  /// Lucide's `move-up`.
  static const IconData moveUp = LucideIcons.moveUp;

  /// Lucide's `notebook-pen`.
  static const IconData notebookPen = LucideIcons.notebookPen;

  /// Lucide's `paperclip`.
  static const IconData paperclip = LucideIcons.paperclip;

  /// Lucide's `party-popper`.
  static const IconData partyPopper = LucideIcons.partyPopper;

  /// Lucide's `pause`.
  static const IconData pause = LucideIcons.pause;

  /// Lucide's `pen-line`.
  static const IconData penLine = LucideIcons.penLine;

  /// Lucide's `pencil`.
  static const IconData pencil = LucideIcons.pencil;

  /// Lucide's `phone`.
  static const IconData phone = LucideIcons.phone;

  /// Lucide's `play`.
  static const IconData play = LucideIcons.play;

  /// Lucide's `plus`.
  static const IconData plus = LucideIcons.plus;

  /// Lucide's `redo-2`.
  static const IconData redo2 = LucideIcons.redo2;

  /// Lucide's `refresh-cw`.
  static const IconData refreshCw = LucideIcons.refreshCw;

  /// Lucide's `rotate-ccw`.
  static const IconData rotateCcw = LucideIcons.rotateCcw;

  /// Lucide's `save`.
  static const IconData save = LucideIcons.save;

  /// Lucide's `search`.
  static const IconData search = LucideIcons.search;

  /// Lucide's `search-x`.
  static const IconData searchX = LucideIcons.searchX;

  /// Lucide's `send`.
  static const IconData send = LucideIcons.send;

  /// Lucide's `settings`.
  static const IconData settings = LucideIcons.settings;

  /// Lucide's `settings-2`.
  static const IconData settings2 = LucideIcons.settings2;

  /// Lucide's `share-2`.
  static const IconData share2 = LucideIcons.share2;

  /// Lucide's `square`.
  static const IconData square = LucideIcons.square;

  /// Lucide's `square-check`.
  static const IconData squareCheck = LucideIcons.squareCheck;

  /// Lucide's `star`.
  static const IconData star = LucideIcons.star;

  /// Lucide's `sun`.
  static const IconData sun = LucideIcons.sun;

  /// Lucide's `tablet`.
  static const IconData tablet = LucideIcons.tablet;

  /// Lucide's `tag`.
  static const IconData tag = LucideIcons.tag;

  /// Lucide's `timer`.
  static const IconData timer = LucideIcons.timer;

  /// Lucide's `trash-2`.
  static const IconData trash2 = LucideIcons.trash2;

  /// Lucide's `triangle-alert`.
  static const IconData triangleAlert = LucideIcons.triangleAlert;

  /// Lucide's `undo-2`.
  static const IconData undo2 = LucideIcons.undo2;

  /// Lucide's `upload`.
  static const IconData upload = LucideIcons.upload;

  /// Lucide's `user`.
  static const IconData user = LucideIcons.user;

  /// Lucide's `users`.
  static const IconData users = LucideIcons.users;

  /// Lucide's `wifi-off`.
  static const IconData wifiOff = LucideIcons.wifiOff;

  /// Lucide's `x`.
  static const IconData x = LucideIcons.x;

  /// Every icon here, by its Lucide name.
  static const Map<String, IconData> all = {
    'archive': archive,
    'arrow-down': arrowDown,
    'arrow-left': arrowLeft,
    'arrow-left-right': arrowLeftRight,
    'arrow-right': arrowRight,
    'arrow-up': arrowUp,
    'arrow-up-down': arrowUpDown,
    'bell': bell,
    'book-marked': bookMarked,
    'book-open': bookOpen,
    'bookmark': bookmark,
    'calendar': calendar,
    'calendar-days': calendarDays,
    'calendar-range': calendarRange,
    'camera': camera,
    'chart-no-axes-column': chartNoAxesColumn,
    'check': check,
    'chevron-down': chevronDown,
    'chevron-left': chevronLeft,
    'chevron-right': chevronRight,
    'chevron-up': chevronUp,
    'chevrons-up-down': chevronsUpDown,
    'circle': circle,
    'circle-alert': circleAlert,
    'circle-check': circleCheck,
    'circle-help': circleHelp,
    'circle-x': circleX,
    'clipboard-list': clipboardList,
    'clock': clock,
    'clock-3': clock3,
    'command': command,
    'copy': copy,
    'download': download,
    'ellipsis': ellipsis,
    'ellipsis-vertical': ellipsisVertical,
    'external-link': externalLink,
    'eye': eye,
    'eye-off': eyeOff,
    'file': file,
    'flag': flag,
    'folder': folder,
    'folder-input': folderInput,
    'funnel': funnel,
    'globe': globe,
    'grip-vertical': gripVertical,
    'headphones': headphones,
    'heart': heart,
    'house': house,
    'image': image,
    'image-off': imageOff,
    'inbox': inbox,
    'info': info,
    'library': library,
    'library-big': libraryBig,
    'link': link,
    'list-checks': listChecks,
    'list-filter': listFilter,
    'loader': loader,
    'lock': lock,
    'lock-open': lockOpen,
    'log-in': logIn,
    'log-out': logOut,
    'mail': mail,
    'map-pin': mapPin,
    'menu': menu,
    'message-circle': messageCircle,
    'message-square': messageSquare,
    'mic': mic,
    'minus': minus,
    'moon': moon,
    'move-up': moveUp,
    'notebook-pen': notebookPen,
    'paperclip': paperclip,
    'party-popper': partyPopper,
    'pause': pause,
    'pen-line': penLine,
    'pencil': pencil,
    'phone': phone,
    'play': play,
    'plus': plus,
    'redo-2': redo2,
    'refresh-cw': refreshCw,
    'rotate-ccw': rotateCcw,
    'save': save,
    'search': search,
    'search-x': searchX,
    'send': send,
    'settings': settings,
    'settings-2': settings2,
    'share-2': share2,
    'square': square,
    'square-check': squareCheck,
    'star': star,
    'sun': sun,
    'tablet': tablet,
    'tag': tag,
    'timer': timer,
    'trash-2': trash2,
    'triangle-alert': triangleAlert,
    'undo-2': undo2,
    'upload': upload,
    'user': user,
    'users': users,
    'wifi-off': wifiOff,
    'x': x,
  };
}

// Each icon's strokes on Lucide's 24 grid, from its SVG source: M/L/C/Z as
// in a path (absolute), O cx cy rx ry an oval, R x y w h r a rounded box.
const Map<int, String> _strokes = {
  57409: 'R2 3 20 5 1 M4 8 L4 19 C4 20.105 4.895 21 6 21 L18 21 C19.105 21 20 20.105 20 19 L20 8 M10 12 L14 12', // archive
  57410: 'M12 5 L12 19 M19 12 L12 19 L5 12', // arrow-down
  57416: 'M12 19 L5 12 L12 5 M19 12 L5 12', // arrow-left
  57930: 'M8 3 L4 7 L8 11 M4 7 L20 7 M16 21 L20 17 L16 13 M20 17 L4 17', // arrow-left-right
  57417: 'M5 12 L19 12 M12 5 L19 12 L12 19', // arrow-right
  57418: 'M5 12 L12 5 L19 12 M12 19 L12 5', // arrow-up
  58237: 'M21 16 L17 20 L13 16 M17 20 L17 4 M3 8 L7 4 L11 8 M7 4 L7 20', // arrow-up-down
  57433: 'M10.268 21 C10.625 21.619 11.286 22 12 22 C12.714 22 13.375 21.619 13.732 21 M3.262 15.326 C2.995 15.619 2.926 16.041 3.086 16.403 C3.245 16.766 3.604 17 4 17 L20 17 C20.396 17 20.755 16.767 20.915 16.405 C21.075 16.042 21.006 15.62 20.74 15.327 C19.41 13.956 18 12.499 18 8 C18 4.686 15.314 2 12 2 C8.686 2 6 4.686 6 8 C6 12.499 4.589 13.956 3.262 15.326', // bell
  58353: 'M10 2 L10 10 L13 7 L16 10 L16 2 M4 19.5 L4 4.5 C4 3.119 5.119 2 6.5 2 L19 2 C19.552 2 20 2.448 20 3 L20 21 C20 21.552 19.552 22 19 22 L6.5 22 C5.119 22 4 20.881 4 19.5 C4 18.119 5.119 17 6.5 17 L20 17', // book-marked
  57439: 'M12 5 L12 21 M20.001 19 C21.105 18.999 22 18.104 22 17 L22 5 C22 3.896 21.105 3.001 20.001 3 L16 3.002 C14.427 3.002 12.945 3.742 12 5 C11.056 3.741 9.574 3 8 3 L4 3 C2.895 3 2 3.895 2 5 L2 17 C2 18.104 2.895 18.999 3.999 19 L8 19 C9.574 19 11.056 19.741 12 21 C12.944 19.741 14.426 19 16 19 Z', // book-open
  57440: 'M17 3 C18.105 3 19 3.895 19 5 L19 20 C19 20.356 18.81 20.686 18.502 20.865 C18.194 21.043 17.813 21.045 17.504 20.868 L12.992 18.29 C12.377 17.939 11.623 17.939 11.008 18.29 L6.496 20.868 C6.187 21.045 5.806 21.043 5.498 20.865 C5.19 20.686 5 20.356 5 20 L5 5 C5 3.895 5.895 3 7 3 Z', // bookmark
  57443: 'M8 2 L8 5 M16 2 L16 5 R3 3 18 18 2 M3 9 L21 9', // calendar
  58041: 'M8 2 L8 5 M16 2 L16 5 R3 3 18 18 2 M3 9 L21 9 M8 13 L8.01 13 M12 13 L12.01 13 M16 13 L16.01 13 M8 17 L8.01 17 M12 17 L12.01 17 M16 17 L16.01 17', // calendar-days
  58045: 'R3 3 18 18 2 M16 2 L16 5 M3 9 L21 9 M8 2 L8 5 M17 13 L11 13 M13 17 L7 17 M7 13 L7.01 13 M17 17 L17.01 17', // calendar-range
  57444: 'M13.997 4 C14.732 4 15.408 4.403 15.757 5.05 L16.243 5.95 C16.592 6.597 17.268 7 18.003 7 L20 7 C21.105 7 22 7.895 22 9 L22 18 C22 19.105 21.105 20 20 20 L4 20 C2.895 20 2 19.105 2 18 L2 9 C2 7.895 2.895 7 4 7 L5.997 7 C6.731 7 7.406 6.598 7.756 5.952 L8.245 5.048 C8.595 4.402 9.27 4 10.004 4 Z O12 13 3 3', // camera
  57448: 'M5 21 L5 15 M12 21 L12 3 M19 21 L19 9', // chart-no-axes-column
  57452: 'M20 6 L9 17 L4 12', // check
  57453: 'M6 9 L12 15 L18 9', // chevron-down
  57454: 'M15 18 L9 12 L15 6', // chevron-left
  57455: 'M9 18 L15 12 L9 6', // chevron-right
  57456: 'M18 15 L12 9 L6 15', // chevron-up
  57873: 'M7 15 L12 20 L17 15 M7 9 L12 4 L17 9', // chevrons-up-down
  57462: 'O12 12 10 10', // circle
  57463: 'O12 12 10 10 M12 8 L12 12 M12 16 L12.01 16', // circle-alert
  57894: 'O12 12 10 10 M16 9 L10.5 14.5 L8 12', // circle-check
  57474: 'O12 12 10 10 M9.09 9 C9.575 7.62 10.985 6.791 12.427 7.039 C13.869 7.286 14.922 8.537 14.92 10 C14.92 12 11.92 13 11.92 13 M12 17 L12.01 17', // circle-help
  57476: 'O12 12 10 10 M15 9 L9 15 M9 9 L15 15', // circle-x
  57478: 'R8 2 8 4 1 M16 4 L18 4 C19.105 4 20 4.895 20 6 L20 20 C20 21.105 19.105 22 18 22 L6 22 C4.895 22 4 21.105 4 20 L4 6 C4 4.895 4.895 4 6 4 L8 4 M12 11 L16 11 M12 16 L16 16 M8 11 L8.01 11 M8 16 L8.01 16', // clipboard-list
  57479: 'O12 12 10 10 M12 6 L12 12 L16 14', // clock
  57936: 'O12 12 10 10 M12 6 L12 12 L16 12', // clock-3
  57498: 'M15 6 L15 18 C15 19.657 16.343 21 18 21 C19.657 21 21 19.657 21 18 C21 16.343 19.657 15 18 15 L6 15 C4.343 15 3 16.343 3 18 C3 19.657 4.343 21 6 21 C7.657 21 9 19.657 9 18 L9 6 C9 4.343 7.657 3 6 3 C4.343 3 3 4.343 3 6 C3 7.657 4.343 9 6 9 L18 9 C19.657 9 21 7.657 21 6 C21 4.343 19.657 3 18 3 C16.343 3 15 4.343 15 6', // command
  57502: 'R8 8 14 14 2 M4 16 C2.9 16 2 15.1 2 14 L2 4 C2 2.9 2.9 2 4 2 L14 2 C15.1 2 16 2.9 16 4', // copy
  57522: 'M12 15 L12 3 M21 15 L21 19 C21 20.105 20.105 21 19 21 L5 21 C3.895 21 3 20.105 3 19 L3 15 M7 10 L12 15 L17 10', // download
  57526: 'O12 12 1 1 O19 12 1 1 O5 12 1 1', // ellipsis
  57527: 'O12 12 1 1 O12 5 1 1 O12 19 1 1', // ellipsis-vertical
  57529: 'M15 3 L21 3 L21 9 M10 14 L21 3 M18 13 L18 19 C18 20.105 17.105 21 16 21 L5 21 C3.895 21 3 20.105 3 19 L3 8 C3 6.895 3.895 6 5 6 L11 6', // external-link
  57530: 'M2.062 12.348 C1.979 12.123 1.979 11.877 2.062 11.652 C3.722 7.627 7.646 5.001 12 5.001 C16.354 5.001 20.278 7.627 21.938 11.652 C22.021 11.877 22.021 12.123 21.938 12.348 C20.278 16.373 16.354 18.999 12 18.999 C7.646 18.999 3.722 16.373 2.062 12.348 O12 12 3 3', // eye
  57531: 'M10.733 5.076 C15.52 4.506 20.101 7.194 21.938 11.651 C22.021 11.876 22.021 12.122 21.938 12.347 C21.57 13.238 21.085 14.076 20.494 14.837 M14.084 14.158 C12.907 15.295 11.036 15.279 9.879 14.121 C8.721 12.964 8.705 11.093 9.842 9.916 M17.479 17.499 C14.795 19.089 11.553 19.434 8.594 18.446 C5.635 17.457 3.251 15.232 2.062 12.348 C1.979 12.123 1.979 11.877 2.062 11.652 C2.949 9.502 4.509 7.697 6.508 6.509 M2 2 L22 22', // eye-off
  57536: 'M6 22 C4.895 22 4 21.105 4 20 L4 4 C4 2.895 4.895 2 6 2 L14 2 C14.639 1.999 15.253 2.253 15.704 2.706 L19.292 6.294 C19.746 6.745 20.001 7.36 20 8 L20 20 C20 21.105 19.105 22 18 22 Z M14 2 L14 7 C14 7.552 14.448 8 15 8 L20 8', // file
  57553: 'M4 22 L4 4 C4 3.685 4.148 3.389 4.4 3.2 C5.439 2.421 6.702 2 8 2 C11 2 13 4 15.333 4 C16.666 4 17.689 3.733 18.4 3.2 C18.703 2.973 19.108 2.936 19.447 3.106 C19.786 3.275 20 3.621 20 4 L20 14 C20 14.315 19.852 14.611 19.6 14.8 C18.561 15.579 17.298 16 16 16 C13 16 11 14 8 14 C6.524 14 5.1 14.544 4 15.528', // flag
  57559: 'M20 20 C21.105 20 22 19.105 22 18 L22 8 C22 6.895 21.105 6 20 6 L12.1 6 C11.42 6.007 10.784 5.668 10.41 5.1 L9.6 3.9 C9.23 3.338 8.603 3 7.93 3 L4 3 C2.895 3 2 3.895 2 5 L2 18 C2 19.105 2.895 20 4 20 Z', // folder
  58164: 'M2 9 L2 5 C2 3.895 2.895 3 4 3 L7.9 3 C8.58 2.993 9.216 3.332 9.59 3.9 L10.4 5.1 C10.77 5.662 11.397 6 12.07 6 L20 6 C21.105 6 22 6.895 22 8 L22 18 C22 19.105 21.105 20 20 20 L4 20 C2.895 20 2 19.105 2 18 L2 17 M2 13 L12 13 M9 16 L12 13 L9 10', // folder-input
  57564: 'M10 20 C10 20.379 10.214 20.726 10.553 20.895 L12.553 21.895 C12.863 22.05 13.231 22.033 13.526 21.851 C13.821 21.669 14 21.347 14 21 L14 14 C14 13.504 14.184 13.027 14.517 12.659 L21.74 4.67 C22.004 4.377 22.072 3.956 21.912 3.595 C21.752 3.234 21.395 3.001 21 3 L3 3 C2.605 3 2.247 3.233 2.087 3.594 C1.926 3.955 1.993 4.377 2.258 4.67 L9.483 12.659 C9.816 13.027 10 13.504 10 14 Z', // funnel
  57576: 'O12 12 10 10 M12 2 C6.667 7.6 6.667 16.4 12 22 C17.333 16.4 17.333 7.6 12 2 M2 12 L22 12', // globe
  57579: 'O9 12 1 1 O9 5 1 1 O9 19 1 1 O15 12 1 1 O15 5 1 1 O15 19 1 1', // grip-vertical
  57585: 'M3 14 L6 14 C7.105 14 8 14.895 8 16 L8 19 C8 20.105 7.105 21 6 21 L5 21 C3.895 21 3 20.105 3 19 L3 12 C3 7.029 7.029 3 12 3 C16.971 3 21 7.029 21 12 L21 19 C21 20.105 20.105 21 19 21 L18 21 C16.895 21 16 20.105 16 19 L16 16 C16 14.895 16.895 14 18 14 L21 14', // headphones
  57586: 'M2 9.5 C2 7.222 3.404 5.18 5.532 4.364 C7.659 3.549 10.068 4.13 11.591 5.824 C11.697 5.937 11.845 6.001 12 6.001 C12.155 6.001 12.303 5.937 12.409 5.824 C13.927 4.118 16.343 3.53 18.475 4.347 C20.607 5.165 22.011 7.217 22 9.5 C22 11.79 20.5 13.5 19 15 L13.508 20.313 C13.131 20.746 12.586 20.996 12.012 21 C11.438 21.003 10.89 20.76 10.508 20.332 L5 15 C3.5 13.5 2 11.8 2 9.5', // heart
  57589: 'M15 21 L15 13 C15 12.448 14.552 12 14 12 L10 12 C9.448 12 9 12.448 9 13 L9 21 M3 10 C3 9.411 3.259 8.852 3.709 8.472 L10.709 2.472 C11.454 1.842 12.546 1.842 13.291 2.472 L20.291 8.472 C20.741 8.852 21 9.411 21 10 L21 19 C21 20.105 20.105 21 19 21 L5 21 C3.895 21 3 20.105 3 19 Z', // house
  57590: 'R3 3 18 18 2 O9 9 2 2 M21 15 L17.914 11.914 C17.133 11.133 15.867 11.133 15.086 11.914 L6 21', // image
  57792: 'M2 2 L22 22 M10.41 10.41 C9.629 11.191 8.361 11.191 7.58 10.41 C6.799 9.629 6.799 8.361 7.58 7.58 M13.5 13.5 L6 21 M18 12 L21 15 M3.59 3.59 C3.213 3.963 3.001 4.47 3 5 L3 19 C3 20.105 3.895 21 5 21 L19 21 C19.55 21 20.052 20.78 20.41 20.41 M21 15 L21 5 C21 3.895 20.105 3 19 3 L9 3', // image-off
  57591: 'M22 12 L16 12 L14 15 L10 15 L8 12 L2 12 M5.45 5.11 L2 12 L2 18 C2 19.105 2.895 20 4 20 L20 20 C21.105 20 22 19.105 22 18 L22 12 L18.55 5.11 C18.212 4.43 17.519 4 16.76 4 L7.24 4 C6.481 4 5.788 4.43 5.45 5.11 Z', // inbox
  57593: 'O12 12 10 10 M12 16 L12 12 M12 8 L12.01 8', // info
  57600: 'M16 6 L20 20 M12 6 L12 20 M8 8 L8 20 M4 4 L4 20', // library
  58702: 'R3 3 8 18 1 M7 3 L7 21 M20.4 18.9 C20.6 19.4 20.3 20 19.8 20.2 L17.9 20.9 C17.4 21.1 16.8 20.8 16.6 20.3 L11.1 5.1 C10.9 4.6 11.2 4 11.7 3.8 L13.6 3.1 C14.1 2.9 14.7 3.2 14.9 3.7 Z', // library-big
  57602: 'M10 13 C10.869 14.162 12.2 14.889 13.647 14.992 C15.094 15.096 16.514 14.566 17.54 13.54 L20.54 10.54 C22.435 8.578 22.408 5.46 20.479 3.531 C18.55 1.602 15.432 1.575 13.47 3.47 L11.75 5.18 M14 11 C13.131 9.838 11.8 9.111 10.353 9.008 C8.906 8.904 7.486 9.434 6.46 10.46 L3.46 13.46 C1.565 15.422 1.592 18.54 3.521 20.469 C5.45 22.398 8.568 22.425 10.53 20.53 L12.24 18.82', // link
  57808: 'M13 5 L21 5 M13 12 L21 12 M13 19 L21 19 M3 17 L5 19 L9 15 M3 7 L5 9 L9 5', // list-checks
  58464: 'M2 5 L22 5 M6 12 L18 12 M9 19 L15 19', // list-filter
  57609: 'M12 2 L12 6 M16.2 7.8 L19.1 4.9 M18 12 L22 12 M16.2 16.2 L19.1 19.1 M12 18 L12 22 M4.9 19.1 L7.8 16.2 M2 12 L6 12 M4.9 4.9 L7.8 7.8', // loader
  57611: 'R3 11 18 11 2 M7 11 L7 7 C7 4.239 9.239 2 12 2 C14.761 2 17 4.239 17 7 L17 11', // lock
  57612: 'R3 11 18 11 2 M7 11 L7 7 C6.997 4.431 8.942 2.278 11.498 2.02 C14.053 1.762 16.389 3.483 16.9 6', // lock-open
  57613: 'M10 17 L15 12 L10 7 M15 12 L3 12 M15 3 L19 3 C20.105 3 21 3.895 21 5 L21 19 C21 20.105 20.105 21 19 21 L15 21', // log-in
  57614: 'M16 17 L21 12 L16 7 M21 12 L9 12 M9 21 L5 21 C3.895 21 3 20.105 3 19 L3 5 C3 3.895 3.895 3 5 3 L9 3', // log-out
  57615: 'M22 7 L13.009 12.727 C12.388 13.088 11.621 13.088 11 12.727 L2 7 R2 4 20 16 2', // mail
  57617: 'M20 10 C20 14.993 14.461 20.193 12.601 21.799 C12.245 22.067 11.755 22.067 11.399 21.799 C9.539 20.193 4 14.993 4 10 C4 5.582 7.582 2 12 2 C16.418 2 20 5.582 20 10 O12 10 3 3', // map-pin
  57621: 'M4 5 L20 5 M4 12 L20 12 M4 19 L20 19', // menu
  57622: 'M2.992 16.342 C3.139 16.713 3.172 17.119 3.086 17.509 L2.021 20.799 C1.951 21.138 2.062 21.489 2.314 21.727 C2.565 21.965 2.922 22.056 3.257 21.967 L6.67 20.969 C7.038 20.896 7.419 20.928 7.769 21.061 C12.178 23.12 17.428 21.707 20.208 17.713 C22.987 13.72 22.489 8.306 19.028 4.886 C15.567 1.467 10.147 1.035 6.187 3.863 C2.228 6.692 0.88 11.959 2.992 16.342', // message-circle
  57623: 'M22 17 C22 18.105 21.105 19 20 19 L6.828 19 C6.298 19 5.789 19.211 5.414 19.586 L3.212 21.788 C3.009 21.991 2.704 22.052 2.438 21.942 C2.173 21.832 2 21.573 2 21.286 L2 5 C2 3.895 2.895 3 4 3 L20 3 C21.105 3 22 3.895 22 5 Z', // message-square
  57624: 'M12 19 L12 22 M19 10 L19 12 C19 15.866 15.866 19 12 19 C8.134 19 5 15.866 5 12 L5 10 R9 2 6 13 3', // mic
  57628: 'M5 12 L19 12', // minus
  57630: 'M20.985 12.486 C20.724 17.323 16.68 21.086 11.837 20.999 C6.993 20.913 3.087 17.007 3 12.163 C2.912 7.32 6.675 3.276 11.512 3.014 C11.917 2.992 12.129 3.474 11.914 3.817 C10.433 6.186 10.784 9.264 12.759 11.24 C14.735 13.215 17.813 13.566 20.182 12.085 C20.526 11.87 21.007 12.081 20.985 12.486', // moon
  58513: 'M8 6 L12 2 L16 6 M12 2 L12 22', // move-up
  58774: 'M13.4 2 L6 2 C4.895 2 4 2.895 4 4 L4 20 C4 21.105 4.895 22 6 22 L18 22 C19.105 22 20 21.105 20 20 L20 12.6 M2 6 L6 6 M2 10 L6 10 M2 14 L6 14 M2 18 L6 18 M21.378 5.626 C22.208 4.796 22.208 3.452 21.378 2.622 C20.548 1.792 19.204 1.792 18.374 2.622 L13.364 7.634 C13.126 7.872 12.952 8.165 12.858 8.488 L12.021 11.358 C11.97 11.533 12.018 11.722 12.147 11.852 C12.277 11.981 12.466 12.029 12.641 11.978 L15.511 11.141 C15.834 11.047 16.127 10.873 16.365 10.635 Z', // notebook-pen
  57645: 'M16 6 L7.586 14.586 C6.805 15.367 6.805 16.634 7.586 17.415 C8.367 18.196 9.634 18.196 10.415 17.415 L18.829 8.829 C20.391 7.267 20.391 4.734 18.829 3.172 C17.267 1.61 14.734 1.61 13.172 3.172 L4.793 11.723 C3.257 13.235 2.649 15.454 3.201 17.537 C3.753 19.621 5.38 21.248 7.464 21.8 C9.547 22.352 11.766 21.744 13.278 20.208 L21.657 11.657', // paperclip
  58179: 'M5.8 11.3 L2 22 L12.7 18.21 M4 3 L4.01 3 M22 8 L22.01 8 M15 2 L15.01 2 M22 20 L22.01 20 M22 2 L19.76 2.75 C18.445 3.188 17.624 4.495 17.8 5.87 C17.9 6.73 17.23 7.5 16.35 7.5 L15.97 7.5 C15.11 7.5 14.37 8.1 14.21 8.94 L14 10 M22 13 L21.18 12.67 C20.32 12.33 19.36 12.87 19.2 13.78 C19.09 14.48 18.48 15 17.77 15 L17 15 M11 2 L11.33 2.82 C11.67 3.68 11.13 4.64 10.22 4.8 C9.52 4.9 9 5.52 9 6.23 L9 7 M11 13 C12.93 14.93 13.83 17.17 13 18 C12.17 18.83 9.93 17.93 8 16 C6.07 14.07 5.17 11.83 6 11 C6.83 10.17 9.07 11.07 11 13 Z', // party-popper
  57646: 'R14 3 5 18 1 R5 3 5 18 1', // pause
  57648: 'M13 21 L21 21 M21.174 6.812 C22.275 5.711 22.275 3.926 21.174 2.826 C20.074 1.725 18.289 1.724 17.188 2.825 L3.842 16.174 C3.61 16.406 3.438 16.691 3.342 17.004 L2.021 21.356 C1.968 21.532 2.017 21.723 2.147 21.853 C2.277 21.983 2.468 22.031 2.644 21.978 L6.997 20.658 C7.31 20.563 7.595 20.392 7.827 20.161 Z', // pen-line
  57849: 'M21.174 6.812 C22.275 5.711 22.275 3.926 21.174 2.826 C20.074 1.725 18.289 1.724 17.188 2.825 L3.842 16.174 C3.61 16.406 3.438 16.691 3.342 17.004 L2.021 21.356 C1.968 21.532 2.017 21.723 2.147 21.853 C2.277 21.983 2.468 22.031 2.644 21.978 L6.997 20.658 C7.31 20.563 7.595 20.392 7.827 20.161 Z M15 5 L19 9', // pencil
  57651: 'M13.832 16.568 C14.257 16.763 14.761 16.637 15.045 16.265 L15.4 15.8 C15.778 15.296 16.37 15 17 15 L20 15 C21.105 15 22 15.895 22 17 L22 20 C22 21.105 21.105 22 20 22 C10.059 22 2 13.941 2 4 C2 2.895 2.895 2 4 2 L7 2 C8.105 2 9 2.895 9 4 L9 7 C9 7.63 8.704 8.222 8.2 8.6 L7.732 8.951 C7.353 9.24 7.231 9.756 7.44 10.184 C8.807 12.96 11.054 15.205 13.832 16.568', // phone
  57660: 'M5 5 C5 4.284 5.383 3.622 6.004 3.265 C6.625 2.908 7.389 2.911 8.008 3.272 L20.005 10.27 C20.621 10.628 21.001 11.286 21.001 11.998 C21.002 12.71 20.624 13.369 20.008 13.728 L8.008 20.728 C7.389 21.089 6.625 21.092 6.004 20.735 C5.383 20.378 5 19.716 5 19 Z', // play
  57661: 'M5 12 L19 12 M12 5 L12 19', // plus
  58016: 'M15 14 L20 9 L15 4 M20 9 L9.5 9 C6.462 9 4 11.462 4 14.5 C4 17.538 6.462 20 9.5 20 L13 20', // redo-2
  57669: 'M3 12 C3 7.029 7.029 3 12 3 C14.516 3.009 16.931 3.991 18.74 5.74 L21 8 M21 3 L21 8 L16 8 M21 12 C21 16.971 16.971 21 12 21 C9.484 20.991 7.069 20.009 5.26 18.26 L3 16 M8 16 L3 16 L3 21', // refresh-cw
  57672: 'M3 12 C3 16.971 7.029 21 12 21 C16.971 21 21 16.971 21 12 C21 7.029 16.971 3 12 3 C9.484 3.009 7.069 3.991 5.26 5.74 L3 8 M3 3 L3 8 L8 8', // rotate-ccw
  57677: 'M15.2 3 C15.728 3.008 16.231 3.223 16.6 3.6 L20.4 7.4 C20.777 7.769 20.992 8.272 21 8.8 L21 19 C21 20.105 20.105 21 19 21 L5 21 C3.895 21 3 20.105 3 19 L3 5 C3 3.895 3.895 3 5 3 Z M17 21 L17 14 C17 13.448 16.552 13 16 13 L8 13 C7.448 13 7 13.448 7 14 L7 21 M7 3 L7 7 C7 7.552 7.448 8 8 8 L15 8', // save
  57681: 'M21 21 L16.66 16.66 O11 11 8 8', // search
  58541: 'M13.5 8.5 L8.5 13.5 M8.5 8.5 L13.5 13.5 O11 11 8 8 M21 21 L16.7 16.7', // search-x
  57682: 'M14.536 21.686 C14.614 21.88 14.804 22.005 15.013 22 C15.222 21.994 15.405 21.86 15.473 21.662 L21.973 2.662 C22.038 2.481 21.993 2.279 21.857 2.143 C21.721 2.007 21.519 1.962 21.338 2.027 L2.338 8.527 C2.14 8.595 2.006 8.778 2 8.987 C1.995 9.196 2.12 9.386 2.314 9.464 L10.244 12.644 C10.751 12.847 11.152 13.248 11.356 13.754 Z M21.854 2.147 L10.914 13.086', // send
  57684: 'M9.671 4.136 C9.785 2.935 10.794 2.017 12 2.017 C13.207 2.017 14.216 2.935 14.33 4.136 C14.397 4.896 14.831 5.575 15.491 5.957 C16.152 6.338 16.957 6.373 17.649 6.051 C18.745 5.553 20.04 5.969 20.643 7.011 C21.245 8.054 20.958 9.383 19.979 10.084 C19.355 10.522 18.983 11.237 18.983 11.999 C18.983 12.762 19.355 13.477 19.979 13.915 C20.958 14.616 21.245 15.945 20.643 16.988 C20.04 18.03 18.745 18.446 17.649 17.948 C16.957 17.626 16.152 17.661 15.491 18.042 C14.831 18.424 14.397 19.103 14.33 19.863 C14.216 21.064 13.207 21.982 12.001 21.982 C10.794 21.982 9.785 21.064 9.671 19.863 C9.604 19.103 9.17 18.423 8.509 18.042 C7.848 17.66 7.043 17.625 6.351 17.948 C5.255 18.446 3.96 18.03 3.357 16.988 C2.755 15.945 3.042 14.616 4.021 13.915 C4.645 13.477 5.017 12.762 5.017 11.999 C5.017 11.237 4.645 10.522 4.021 10.084 C3.044 9.383 2.757 8.054 3.359 7.013 C3.961 5.971 5.254 5.555 6.35 6.051 C7.042 6.373 7.847 6.338 8.508 5.957 C9.168 5.575 9.602 4.896 9.669 4.136 O12 12 3 3', // settings
  57925: 'M14 17 L5 17 M19 7 L10 7 O17 17 3 3 O7 7 3 3', // settings-2
  57686: 'O18 5 3 3 O6 12 3 3 O18 19 3 3 M8.59 13.51 L15.42 17.49 M15.41 6.51 L8.59 10.49', // share-2
  57703: 'R3 3 18 18 2', // square
  58713: 'R3 3 18 18 2 M16 9 L10.5 14.5 L8 12', // square-check
  57718: 'M11.525 2.295 C11.614 2.114 11.798 2 12 2 C12.202 2 12.386 2.114 12.475 2.295 L14.785 6.974 C15.094 7.599 15.69 8.033 16.38 8.134 L21.546 8.89 C21.746 8.919 21.912 9.059 21.974 9.251 C22.036 9.442 21.984 9.653 21.84 9.794 L18.104 13.432 C17.604 13.919 17.375 14.622 17.493 15.31 L18.375 20.45 C18.41 20.65 18.329 20.852 18.165 20.971 C18.001 21.09 17.783 21.105 17.604 21.01 L12.986 18.582 C12.368 18.258 11.631 18.258 11.013 18.582 L6.396 21.01 C6.217 21.105 6 21.089 5.836 20.97 C5.673 20.851 5.591 20.649 5.626 20.45 L6.507 15.311 C6.625 14.622 6.397 13.92 5.896 13.432 L2.16 9.795 C2.014 9.654 1.962 9.443 2.024 9.25 C2.087 9.058 2.253 8.917 2.454 8.889 L7.619 8.134 C8.31 8.034 8.907 7.6 9.216 6.974 Z', // star
  57720: 'O12 12 4 4 M12 2 L12 4 M12 20 L12 22 M4.93 4.93 L6.34 6.34 M17.66 17.66 L19.07 19.07 M2 12 L4 12 M20 12 L22 12 M6.34 17.66 L4.93 19.07 M19.07 4.93 L17.66 6.34', // sun
  57726: 'R4 2 16 20 2 M12 18 L12.01 18', // tablet
  57727: 'M12.586 2.586 C12.211 2.211 11.702 2 11.172 2 L4 2 C2.895 2 2 2.895 2 4 L2 11.172 C2 11.702 2.211 12.211 2.586 12.586 L11.29 21.29 C12.236 22.23 13.764 22.23 14.71 21.29 L21.29 14.71 C22.23 13.764 22.23 12.236 21.29 11.29 Z O7.5 7.5 0.5 0.5', // tag
  57824: 'M10 2 L14 2 M12 14 L15 11 O12 14 8 8', // timer
  57742: 'M10 11 L10 17 M14 11 L14 17 M19 6 L19 20 C19 21.105 18.105 22 17 22 L7 22 C5.895 22 5 21.105 5 20 L5 6 M3 6 L21 6 M8 6 L8 4 C8 2.895 8.895 2 10 2 L14 2 C15.105 2 16 2.895 16 4 L16 6', // trash-2
  57747: 'M21.73 18 L13.73 4 C13.375 3.373 12.71 2.986 11.99 2.986 C11.27 2.986 10.605 3.373 10.25 4 L2.25 18 C1.891 18.622 1.893 19.388 2.254 20.008 C2.616 20.628 3.282 21.006 4 21 L20 21 C20.714 20.999 21.374 20.618 21.731 19.999 C22.087 19.38 22.087 18.618 21.73 18 M12 9 L12 13 M12 17 L12.01 17', // triangle-alert
  58017: 'M9 14 L4 9 L9 4 M4 9 L14.5 9 C17.538 9 20 11.462 20 14.5 C20 17.538 17.538 20 14.5 20 L11 20', // undo-2
  57758: 'M12 3 L12 15 M17 8 L12 3 L7 8 M21 15 L21 19 C21 20.105 20.105 21 19 21 L5 21 C3.895 21 3 20.105 3 19 L3 15', // upload
  57759: 'M19 21 L19 19 C19 16.791 17.209 15 15 15 L9 15 C6.791 15 5 16.791 5 19 L5 21 O12 7 4 4', // user
  57764: 'M16 21 L16 19 C16 16.791 14.209 15 12 15 L6 15 C3.791 15 2 16.791 2 19 L2 21 M16 3.128 C17.764 3.585 18.996 5.177 18.996 7 C18.996 8.823 17.764 10.415 16 10.872 M22 21 L22 19 C21.999 17.177 20.765 15.586 19 15.13 O9 7 4 4', // users
  57775: 'M12 20 L12.01 20 M8.5 16.429 C10.444 14.523 13.556 14.523 15.5 16.429 M5 12.859 C6.418 11.469 8.218 10.532 10.17 10.169 M19 12.859 C18.398 12.269 17.724 11.757 16.993 11.336 M2 8.82 C3.237 7.714 4.648 6.821 6.177 6.177 M22 8.82 C18.917 6.063 14.833 4.701 10.712 5.056 M2 2 L22 22', // wifi-off
  57778: 'M18 6 L6 18 M6 6 L18 18', // x
};

/// An icon drawn in pencil: one of [SketchIcons] (or the same Lucide icon by
/// `LucideIcons`) is drawn by hand from its strokes, steadied by the
/// theme's [SketchEffects.wobble] (plain draws Lucide's exact outline); any
/// other icon is drawn as given, as `Icon` draws it. Its size and colour
/// come from the [IconTheme] unless given, as `Icon`'s do, and the same
/// icon at the same size draws the same lines every frame. It is an [Icon],
/// so it goes wherever one does and a test's `find.byIcon` finds it.
/// Lucide's `...Dir` names (the same glyph, mirrored right to left) are drawn
/// by hand too.
///
/// ```dart
/// const SketchIcon(SketchIcons.search, semanticLabel: 'Search')
/// ```
///
/// {@category Theme}
class SketchIcon extends Icon {
  /// [icon], drawn by hand when Sketch has its strokes.
  const SketchIcon(
    super.icon, {
    super.key,
    super.size,
    super.color,
    super.semanticLabel,
    super.textDirection,
    super.applyTextScaling,
  });

  /// Whether Sketch draws [icon] by hand.
  static bool drawsByHand(IconData icon) =>
      icon.fontFamily == 'Lucide' &&
      icon.fontPackage == 'lucide_icons_flutter' &&
      _strokes.containsKey(icon.codePoint);

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null || !drawsByHand(icon)) return super.build(context);
    final theme = IconTheme.of(context);
    final scaling = applyTextScaling ?? theme.applyTextScaling ?? false;
    final given = size ?? theme.size ?? 24;
    final side = scaling
        ? MediaQuery.textScalerOf(context).scale(given)
        : given;
    var ink = color ?? theme.color ?? const Color(0xFF000000);
    final opacity = theme.opacity;
    if (opacity != null && opacity != 1) {
      ink = ink.withValues(alpha: ink.a * opacity);
    }
    final direction = textDirection ?? Directionality.maybeOf(context);
    final mirrored = icon.matchTextDirection && direction == TextDirection.rtl;
    final glyph = SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _HandIconPainter(
          strokes: _strokes[icon.codePoint]!,
          seed: icon.codePoint,
          color: ink,
          roughness: SketchTheme.of(context).effects.line,
          mirrored: mirrored,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: glyph)
        : Semantics(
            label: label,
            child: ExcludeSemantics(child: glyph),
          );
  }
}

class _HandIconPainter extends CustomPainter {
  const _HandIconPainter({
    required this.strokes,
    required this.seed,
    required this.color,
    required this.roughness,
    required this.mirrored,
  });

  final String strokes;
  final int seed;
  final Color color;
  final double roughness;
  final bool mirrored;

  // Drawn icons by their strokes, side and roughness.
  static final LinkedHashMap<(String, double, double), Path> _drawn =
      LinkedHashMap();

  static Path _path(String strokes, int seed, double side, double roughness) {
    final key = (strokes, side, roughness);
    final hit = _drawn.remove(key);
    if (hit != null) return _drawn[key] = hit;
    final made = _HandGlyph.parse(strokes).draw(seed, side, roughness);
    _drawn[key] = made;
    if (_drawn.length > 400) _drawn.remove(_drawn.keys.first);
    return made;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final side = size.shortestSide;
    canvas.save();
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.drawPath(
      _path(strokes, seed, side, roughness),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = side / 12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HandIconPainter old) =>
      old.strokes != strokes ||
      old.color != color ||
      old.roughness != roughness ||
      old.mirrored != mirrored;
}

// One piece of an icon on its 24 grid.
sealed class _Piece {
  const _Piece();
}

// A run of lines and curves from a start, closed or open.
final class _Run extends _Piece {
  _Run(this.start);

  final Offset start;

  // Each segment's control points and end: one point for a line, three for
  // a curve.
  final List<List<Offset>> segments = [];

  bool closed = false;
}

final class _Oval extends _Piece {
  const _Oval(this.rect);

  final Rect rect;
}

final class _Box extends _Piece {
  const _Box(this.box);

  final RRect box;
}

final class _HandGlyph {
  _HandGlyph(this.pieces);

  final List<_Piece> pieces;

  static final Map<String, _HandGlyph> _parsed = {};

  static _HandGlyph parse(String strokes) =>
      _parsed[strokes] ??= _HandGlyph(_read(strokes));

  static List<_Piece> _read(String strokes) {
    final pieces = <_Piece>[];
    final words = strokes.split(' ');
    var i = 0;
    String? op;
    double next() {
      final w = words[i++];
      final first = w.codeUnitAt(0);
      if (first >= 65 && first <= 90) {
        op = w[0];
        return double.parse(w.substring(1));
      }
      return double.parse(w);
    }

    _Run? run;
    while (i < words.length) {
      final w = words[i];
      if (w == 'Z') {
        run?.closed = true;
        run = null;
        i++;
        continue;
      }
      final first = w.codeUnitAt(0);
      if (first >= 65 && first <= 90) op = w[0];
      switch (op) {
        case 'M':
          run = _Run(Offset(next(), next()));
          pieces.add(run);
        case 'L':
          run!.segments.add([Offset(next(), next())]);
        case 'C':
          run!.segments.add([
            Offset(next(), next()),
            Offset(next(), next()),
            Offset(next(), next()),
          ]);
        case 'O':
          final c = Offset(next(), next());
          final rx = next();
          final ry = next();
          pieces.add(
            _Oval(Rect.fromCenter(center: c, width: rx * 2, height: ry * 2)),
          );
          run = null;
        case 'R':
          final x = next();
          final y = next();
          final w = next();
          final h = next();
          final r = next();
          pieces.add(
            _Box(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, w, h),
                Radius.circular(r),
              ),
            ),
          );
          run = null;
        default:
          throw FormatException('Unknown stroke in $strokes');
      }
    }
    return pieces;
  }

  // The icon at [side], drawn by a hand as rough as [roughness] (0 draws
  // Lucide's outline exactly).
  Path draw(int seed, double side, double roughness) {
    final k = side / 24;
    final path = Path();
    if (roughness <= 0) {
      for (final piece in pieces) {
        switch (piece) {
          case _Run():
            path.moveTo(piece.start.dx * k, piece.start.dy * k);
            for (final s in piece.segments) {
              s.length == 1
                  ? path.lineTo(s[0].dx * k, s[0].dy * k)
                  : path.cubicTo(
                      s[0].dx * k,
                      s[0].dy * k,
                      s[1].dx * k,
                      s[1].dy * k,
                      s[2].dx * k,
                      s[2].dy * k,
                    );
            }
            if (piece.closed) path.close();
          case _Oval():
            path.addOval(_scale(piece.rect, k));
          case _Box():
            path.addRRect(
              RRect.fromRectAndRadius(
                _scale(piece.box.outerRect, k),
                Radius.circular(piece.box.tlRadiusX * k),
              ),
            );
        }
      }
      return path;
    }
    final r = SketchRandom(seed);
    for (final (index, piece) in pieces.indexed) {
      switch (piece) {
        case _Run():
          _hand(path, r, _points(piece), piece.closed, k, roughness);
        case _Oval():
          path.addPath(
            SketchPencil.circle(
              seed * 31 + index,
              _scale(piece.rect, k),
              wobble: 0.9 * k * roughness,
              overlap: 0.12,
            ),
            Offset.zero,
          );
        case _Box():
          _hand(path, r, _boxPoints(piece.box), true, k, roughness);
      }
    }
    return path;
  }

  static Rect _scale(Rect r, double k) =>
      Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);

  // A run's points on the grid, each with how far it may move: each line's
  // ends, and its middle (which bows further) on a line longer than 4; each
  // curve at six steps.
  static List<(Offset, double)> _points(_Run run) {
    final out = <(Offset, double)>[(run.start, 1)];
    var at = run.start;
    void line(Offset to) {
      if ((to - at).distance > 4) out.add((Offset.lerp(at, to, 0.5)!, 2.2));
      out.add((to, 1));
      at = to;
    }

    for (final s in run.segments) {
      if (s.length == 1) {
        line(s[0]);
      } else {
        final p0 = at;
        for (var j = 1; j <= 6; j++) {
          final t = j / 6;
          final u = 1 - t;
          out.add((
            p0 * (u * u * u) +
                s[0] * (3 * u * u * t) +
                s[1] * (3 * u * t * t) +
                s[2] * (t * t * t),
            1,
          ));
        }
        at = s[2];
      }
    }
    if (run.closed && (at - run.start).distance > 0.01) line(run.start);
    return out;
  }

  // A rounded box's points round from its top edge's start.
  static List<(Offset, double)> _boxPoints(RRect b) {
    final rad = math.min(b.tlRadiusX, math.min(b.width, b.height) / 2);
    final out = <(Offset, double)>[];
    void corner(Offset c, double from) {
      for (var j = 0; j <= 3; j++) {
        final a = from + j / 3 * math.pi / 2;
        out.add((c + Offset(math.cos(a), math.sin(a)) * rad, 1));
      }
    }

    out.add((Offset(b.left + rad, b.top), 1));
    out.add((Offset(b.center.dx, b.top), 2.2));
    corner(Offset(b.right - rad, b.top + rad), -math.pi / 2);
    out.add((Offset(b.right, b.center.dy), 2.2));
    corner(Offset(b.right - rad, b.bottom - rad), 0);
    out.add((Offset(b.center.dx, b.bottom), 2.2));
    corner(Offset(b.left + rad, b.bottom - rad), math.pi / 2);
    out.add((Offset(b.left, b.center.dy), 2.2));
    corner(Offset(b.left + rad, b.top + rad), math.pi);
    return out;
  }

  // A run drawn by hand onto [path]: each point a hair off its place, a
  // line's middle bowed, an open run's ends run on, a closed one carried on
  // past its start, not quite meeting it.
  static void _hand(
    Path path,
    SketchRandom r,
    List<(Offset, double)> grid,
    bool closed,
    double k,
    double roughness,
  ) {
    if (grid.length < 2) return;
    // A dot (Lucide's 0.01 line): moved whole, a dot still.
    if (!closed &&
        grid.length == 2 &&
        (grid[1].$1 - grid[0].$1).distance < 0.5) {
      final shift = Offset(
        (r.next() - 0.5) * 0.5 * roughness,
        (r.next() - 0.5) * 0.5 * roughness,
      );
      final a = (grid[0].$1 + shift) * k;
      final b = (grid[1].$1 + shift) * k;
      path
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
      return;
    }
    // Enough to see at the icon's size: a middle moves up to about a grid
    // unit (half the stroke), an end less, so joins stay joined.
    final jitter = 0.9 * roughness;
    final points = [
      for (final (p, reach) in grid)
        p +
            Offset(
              (r.next() - 0.5) * jitter * reach,
              (r.next() - 0.5) * jitter * reach,
            ),
    ];
    if (closed) {
      // On past the start by a share of the first stretch.
      final carry = 0.5 + 0.4 * r.next();
      final drift = Offset(
        (r.next() - 0.5) * 0.9 * roughness,
        (r.next() - 0.5) * 0.9 * roughness,
      );
      points.add(Offset.lerp(points[0], points[1], carry)! + drift);
    } else {
      Offset run(Offset end, Offset from) {
        final d = end - from;
        final length = d.distance;
        if (length == 0) return end;
        return end + d / length * ((0.15 + 0.45 * r.next()) * roughness);
      }

      points[0] = run(points[0], points[1]);
      points[points.length - 1] = run(
        points[points.length - 1],
        points[points.length - 2],
      );
    }
    path.moveTo(points[0].dx * k, points[0].dy * k);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx * k, p.dy * k);
    }
  }
}

/// Sketch's own glyph roles, beside ui_core's shared ones ([RawGlyph]):
/// each drawn by [SketchThemeData.glyphs] like the rest.
///
/// ```dart
/// SketchThemeData.light().copyWith(glyphs: SketchGlyph.pencil.merge(RawGlyphs({SketchGlyph.empty: (context) => const SketchIcon(SketchIcons.bookMarked)})))
/// ```
///
/// {@category Theme}
abstract final class SketchGlyph {
  /// A picture's mark while it has none: Lucide's image.
  static const RawGlyph image = RawGlyph('sketch.image');

  /// A picture's mark when it fails to load: Lucide's image off.
  static const RawGlyph brokenImage = RawGlyph('sketch.brokenImage');

  /// An empty status view's mark: Lucide's open book.
  static const RawGlyph empty = RawGlyph('sketch.empty');

  /// An offline status view's mark: Lucide's wifi off.
  static const RawGlyph offline = RawGlyph('sketch.offline');

  /// A neutral banner's mark: Lucide's message square.
  static const RawGlyph note = RawGlyph('sketch.note');

  /// A date range field's mark: Lucide's calendar range.
  static const RawGlyph dateRange = RawGlyph('sketch.dateRange');

  /// A file upload's choose key: Lucide's paperclip.
  static const RawGlyph attach = RawGlyph('sketch.attach');

  /// A chosen file's mark in a file upload: Lucide's file.
  static const RawGlyph file = RawGlyph('sketch.file');

  /// A danger key's mark when it is given none: Lucide's trash.
  static const RawGlyph delete = RawGlyph('sketch.delete');

  /// A combobox's mark: Lucide's chevrons up and down.
  static const RawGlyph combobox = RawGlyph('sketch.combobox');

  /// Sketch's glyphs: Lucide's, each redrawn in pencil ([SketchIcon]). A
  /// directional role (back, forward, the start and end chevrons) is drawn
  /// as it reads left to right, and the chevrons as they read right to left
  /// in a right-to-left page.
  static const RawGlyphs pencil = RawGlyphs({
    RawGlyph.back: _back,
    RawGlyph.forward: _forward,
    RawGlyph.chevronStart: _chevronStart,
    RawGlyph.chevronEnd: _chevronEnd,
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
    SketchGlyph.image: _ownImage,
    SketchGlyph.brokenImage: _ownBrokenImage,
    SketchGlyph.empty: _ownEmpty,
    SketchGlyph.offline: _ownOffline,
    SketchGlyph.note: _ownNote,
    SketchGlyph.dateRange: _ownDateRange,
    SketchGlyph.attach: _ownAttach,
    SketchGlyph.file: _ownFile,
    SketchGlyph.delete: _ownDelete,
    SketchGlyph.combobox: _ownCombobox,
  });
}

/// [glyph] as the theme's [SketchThemeData.glyphs] draw it, at [size] in
/// [color] when given, else in the `IconTheme` around it.
///
/// ```dart
/// sketchGlyph(context, RawGlyph.close, size: 18)
/// ```
///
/// {@category Theme}
Widget sketchGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) => SketchTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

Widget _back(BuildContext context) => const SketchIcon(LucideIcons.arrowLeft);

Widget _forward(BuildContext context) =>
    const SketchIcon(LucideIcons.arrowRight);

Widget _chevronStart(BuildContext context) =>
    _turned(context, LucideIcons.chevronLeft, LucideIcons.chevronRight);

Widget _chevronEnd(BuildContext context) =>
    _turned(context, LucideIcons.chevronRight, LucideIcons.chevronLeft);

// A chevron right to left is the pencil's own [rtl] chevron: the set mirrors
// a directional glyph, so it is mirrored here once more and reads as drawn.
Widget _turned(BuildContext context, IconData ltr, IconData rtl) =>
    Directionality.of(context) == TextDirection.rtl
    ? Transform.flip(flipX: true, child: SketchIcon(rtl))
    : SketchIcon(ltr);

Widget _close(BuildContext context) => const SketchIcon(LucideIcons.x);

Widget _menu(BuildContext context) => const SketchIcon(LucideIcons.menu);

Widget _more(BuildContext context) => const SketchIcon(LucideIcons.ellipsis);

Widget _expand(BuildContext context) =>
    const SketchIcon(LucideIcons.chevronDown);

Widget _collapse(BuildContext context) =>
    const SketchIcon(LucideIcons.chevronUp);

Widget _dropdown(BuildContext context) =>
    const SketchIcon(LucideIcons.chevronDown);

Widget _check(BuildContext context) => const SketchIcon(LucideIcons.check);

Widget _indeterminate(BuildContext context) =>
    const SketchIcon(LucideIcons.minus);

Widget _search(BuildContext context) => const SketchIcon(LucideIcons.search);

Widget _clear(BuildContext context) => const SketchIcon(LucideIcons.x);

Widget _calendar(BuildContext context) =>
    const SketchIcon(LucideIcons.calendar);

Widget _clock(BuildContext context) => const SketchIcon(LucideIcons.clock);

Widget _reveal(BuildContext context) => const SketchIcon(LucideIcons.eye);

Widget _conceal(BuildContext context) => const SketchIcon(LucideIcons.eyeOff);

Widget _sortAscending(BuildContext context) =>
    const SketchIcon(LucideIcons.arrowUp);

Widget _sortDescending(BuildContext context) =>
    const SketchIcon(LucideIcons.arrowDown);

Widget _sortable(BuildContext context) =>
    const SketchIcon(LucideIcons.arrowUpDown);

Widget _dragHandle(BuildContext context) =>
    const SketchIcon(LucideIcons.gripVertical);

Widget _add(BuildContext context) => const SketchIcon(LucideIcons.plus);

Widget _remove(BuildContext context) => const SketchIcon(LucideIcons.minus);

Widget _upload(BuildContext context) => const SketchIcon(LucideIcons.upload);

Widget _busy(BuildContext context) => const SketchIcon(LucideIcons.loader);

Widget _info(BuildContext context) => const SketchIcon(LucideIcons.info);

Widget _success(BuildContext context) =>
    const SketchIcon(LucideIcons.circleCheck);

Widget _warning(BuildContext context) =>
    const SketchIcon(LucideIcons.triangleAlert);

Widget _error(BuildContext context) =>
    const SketchIcon(LucideIcons.circleAlert);

Widget _ownImage(BuildContext context) => const SketchIcon(LucideIcons.image);

Widget _ownBrokenImage(BuildContext context) =>
    const SketchIcon(LucideIcons.imageOff);

Widget _ownEmpty(BuildContext context) =>
    const SketchIcon(LucideIcons.bookOpen);

Widget _ownOffline(BuildContext context) =>
    const SketchIcon(LucideIcons.wifiOff);

Widget _ownNote(BuildContext context) =>
    const SketchIcon(LucideIcons.messageSquare);

Widget _ownDateRange(BuildContext context) =>
    const SketchIcon(LucideIcons.calendarRange);

Widget _ownAttach(BuildContext context) =>
    const SketchIcon(LucideIcons.paperclip);

Widget _ownFile(BuildContext context) => const SketchIcon(LucideIcons.file);

Widget _ownDelete(BuildContext context) => const SketchIcon(LucideIcons.trash2);

Widget _ownCombobox(BuildContext context) =>
    const SketchIcon(LucideIcons.chevronsUpDown);
