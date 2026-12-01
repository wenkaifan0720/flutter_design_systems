// What 0.2.0 deprecates with a mechanical fix, before `dart fix --apply` (comic.dart.expect is after).
import 'package:comic_ui/comic_ui.dart';

void main() {
  const face = ComicTypeface(scale: 1.1);
  final smaller = ComicTypeface.look.copyWith(scale: .9);
  print([face, smaller]);
}
