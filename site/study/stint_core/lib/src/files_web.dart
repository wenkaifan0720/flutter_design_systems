import 'dart:async';
import 'dart:js_interop';
import 'dart:ui' show Offset;

import 'package:web/web.dart' as web;

import 'files.dart' show showsPicture;
import 'models.dart';

/// The browser hands over files dragged from the desktop.
const takesDroppedFiles = true;

/// The browser's file chooser, for any number of files: none when it is
/// cancelled.
Future<List<PickedFile>> chooseFiles() {
  final chosen = Completer<List<PickedFile>>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true;
  input.addEventListener(
    'change',
    ((web.Event _) {
      final files = input.files;
      if (chosen.isCompleted) return;
      if (files == null) {
        chosen.complete(const []);
      } else {
        chosen.complete(_read(files));
      }
    }).toJS,
  );
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!chosen.isCompleted) chosen.complete(const []);
    }).toJS,
  );
  input.click();
  return chosen.future;
}

/// [files] as picked files: the bytes of those the app can show a picture
/// of, the name and size of the rest.
Future<List<PickedFile>> _read(web.FileList files) async => [
  for (var i = 0; i < files.length; i++)
    if (files.item(i) case final file?)
      (
        name: file.name,
        size: file.size,
        data: showsPicture(file.name)
            ? (await file.arrayBuffer().toDart).toDart.asUint8List()
            : null,
      ),
];

/// Where files let go are delivered: the target under them.
abstract interface class DropTarget {
  bool contains(Offset point);
  set over(bool value);
  void drop(List<PickedFile> files);
}

/// The drop targets on show. The browser's drags are heard once the first
/// target shows.
final drops = Drops();

class Drops {
  final _targets = <DropTarget>[];
  bool _listening = false;

  void add(DropTarget target) {
    _targets.add(target);
    if (!_listening) _listen();
  }

  void remove(DropTarget target) => _targets.remove(target);

  DropTarget? _under(web.DragEvent event) {
    final point = Offset(event.clientX.toDouble(), event.clientY.toDouble());
    for (final target in _targets.reversed) {
      if (target.contains(point)) return target;
    }
    return null;
  }

  static bool _carriesFiles(web.DragEvent event) =>
      event.dataTransfer?.types.toDart.any((type) => type.toDart == 'Files') ??
      false;

  void _light(DropTarget? under) {
    for (final target in [..._targets]) {
      target.over = identical(target, under);
    }
  }

  void _listen() {
    _listening = true;
    web.window.addEventListener(
      'dragover',
      ((web.DragEvent event) {
        if (!_carriesFiles(event)) return;
        // Let go anywhere, a file would take the app's place in the tab.
        event.preventDefault();
        final under = _under(event);
        event.dataTransfer?.dropEffect = under == null ? 'none' : 'copy';
        _light(under);
      }).toJS,
    );
    web.window.addEventListener(
      'dragleave',
      ((web.DragEvent event) {
        // Out of the window altogether.
        if (event.relatedTarget == null) _light(null);
      }).toJS,
    );
    web.window.addEventListener(
      'drop',
      ((web.DragEvent event) {
        if (!_carriesFiles(event)) return;
        event.preventDefault();
        final under = _under(event);
        _light(null);
        final files = event.dataTransfer?.files;
        if (under != null && files != null) _read(files).then(under.drop);
      }).toJS,
    );
  }
}
