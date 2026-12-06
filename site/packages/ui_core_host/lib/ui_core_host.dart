/// The data a design system's app shell is drawn from (`NavTab`, `ShellAction`, `ChromeGround`), a frame that
/// shows a screen as a phone of a platform shows it (`PreviewFrame`, `PreviewStage`, `PreviewDevice`,
/// `PreviewPlatform`), and `MediaSlotImage`, which shows a picture named by a slot id. For a tool that builds whole
/// apps in a design system, and a design system's own chrome: a look's package re-exports it from its host library
/// (`<look>_host.dart`). An app built on a design system's widgets needs none of it.
library;

export 'src/chrome_data.dart';
export 'src/media_slot.dart';
export 'src/preview.dart';
