/// Whether a browser of this [vendor] has programs made ahead: WebKit and Chromium, but for Android, where it hasn't been tried on enough
/// graphics drivers.
///
/// A browser on Android calls itself one on Linux where a page is asked for as on a computer. So a Linux with a touch screen counts as Android.
bool aheadIn({
  required String vendor,
  required String userAgent,
  required int touches,
}) {
  if (vendor.startsWith('Apple')) return true;
  return vendor.startsWith('Google') &&
      !userAgent.contains('Android') &&
      !(userAgent.contains('Linux') && touches > 0);
}
