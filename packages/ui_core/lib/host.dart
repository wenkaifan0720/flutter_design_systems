/// For a tool that builds whole apps in a look, not for a design system's own API: the data a look's app shell is
/// drawn from (`NavTab`, `ShellAction`, `ChromeGround`, `ShellInsets`), a frame that shows a screen at a phone's
/// size and platform (`PreviewFrame`, `PreviewStage`, `PreviewDevice`, `PreviewPlatform`), and `MediaSlotImage`,
/// which shows a picture named by a slot id. A look's package re-exports it from its host library (`<look>_host.dart`),
/// not its main library. A design system, or an app that builds its own shell on `RawAdaptiveShell`, needs none of it.
library;

export 'src/chrome_data.dart';
export 'src/media_slot.dart';
export 'src/preview.dart';
