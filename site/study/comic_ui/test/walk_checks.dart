import 'package:comic_ui/comic_ui.dart';
import 'package:stint_comic/design/theme.dart' show siteStyles;
import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintComic(launch: launch, repository: repository),
  loadFonts: comicLoadFonts,
  design: 'comic_ui',
  styles: siteStyles.keys.toList(),
);
