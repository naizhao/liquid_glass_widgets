import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, visibleForTesting;

import 'glass_platform_os_stub.dart'
    if (dart.library.io) 'glass_platform_os_io.dart';

/// Controls whether glass surfaces are permitted to allocate compositor
/// `BackdropFilter` / `BackdropFilterLayer` passes.
enum GlassBackdropPolicy {
  /// Automatically disables expensive `BackdropFilter` passes on platforms
  /// whose compositor suffers severe framebuffer readback stalls (notably
  /// HarmonyOS / OpenHarmony `render_service` + DGLES), while preserving
  /// grouped backdrop blur on iOS/macOS/Android where explicitly requested.
  auto,

  /// Globally disables all `BackdropFilter` / `BackdropFilterLayer` passes
  /// across every platform, routing all glass surfaces through the
  /// zero-readback specular vector & lightweight shader pipeline.
  disabled,

  /// Always allows `BackdropFilter` passes according to each widget's settings.
  enabled,
}

/// Platform-aware hardware acceleration & zero-BackdropFilter optimization
/// controls for `liquid_glass_widgets` (HarmonyOS / high-DPI optimization fork).
class GlassPlatformOptimization {
  GlassPlatformOptimization._();

  /// Active backdrop filter policy. Defaults to [GlassBackdropPolicy.auto],
  /// which automatically switches HarmonyOS (`ohos`) to the zero-BackdropFilter
  /// hardware-accelerated specular glass pipeline.
  static GlassBackdropPolicy backdropPolicy = GlassBackdropPolicy.auto;

  /// Test hook to simulate HarmonyOS without running on an OHOS device.
  @visibleForTesting
  static bool? debugOverrideIsHarmonyOS;

  static final bool _detectedHarmonyOS = _probeHarmonyOS();

  static bool _probeHarmonyOS() {
    if (kIsWeb) return false;
    final os = currentOperatingSystemName().toLowerCase();
    if (os == 'ohos') return true;
    // Flutter OHOS engine also exposes TargetPlatform.ohos via enum name.
    if (defaultTargetPlatform.name.toLowerCase() == 'ohos') return true;
    return false;
  }

  /// Returns `true` when running on HarmonyOS / OpenHarmony (`ohos`).
  static bool get isHarmonyOS =>
      debugOverrideIsHarmonyOS ?? _detectedHarmonyOS;

  /// Returns `true` when `BackdropFilter` / `BackdropFilterLayer` passes
  /// should be bypassed in favor of zero-readback specular glass rendering.
  static bool get shouldSkipBackdropFilter {
    switch (backdropPolicy) {
      case GlassBackdropPolicy.disabled:
        return true;
      case GlassBackdropPolicy.enabled:
        return false;
      case GlassBackdropPolicy.auto:
        return isHarmonyOS;
    }
  }

  /// Returns `true` when multi-pass Impeller SDF shaders should be bypassed
  /// during warm-up and rendering (e.g., on HarmonyOS DGLES).
  static bool get shouldBypassMultiPassShaders =>
      isHarmonyOS || backdropPolicy == GlassBackdropPolicy.disabled;
}
