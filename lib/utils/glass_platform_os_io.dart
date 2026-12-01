import 'dart:io' show Platform;

/// Native IO implementation for OS detection (returns `'ohos'` on HarmonyOS).
String currentOperatingSystemName() {
  try {
    return Platform.operatingSystem;
  } catch (_) {
    return '';
  }
}
