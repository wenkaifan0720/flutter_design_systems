import 'dart:ui' show Offset;

import 'models.dart';

/// Away from the web the app has no file chooser and takes no drops.
const takesDroppedFiles = false;

Future<List<PickedFile>> chooseFiles() async => const [];

/// Where files let go are delivered: the target under them.
abstract interface class DropTarget {
  bool contains(Offset point);
  set over(bool value);
  void drop(List<PickedFile> files);
}

/// The drop targets on show; away from the web nothing is dropped on them.
final drops = Drops();

class Drops {
  void add(DropTarget target) {}
  void remove(DropTarget target) {}
}
