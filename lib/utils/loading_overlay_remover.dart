import 'package:flutter/foundation.dart';

import 'package:faithful_journal/utils/loading_overlay_remover_stub.dart'
    if (dart.library.html) 'package:faithful_journal/utils/loading_overlay_remover_web.dart';

/// Removes any deployment-injected HTML loading overlays that might remain in the
/// DOM after Flutter initialization.
///
/// This is primarily a workaround for web deployments where an overlay like
/// `.loading-container` remains above the Flutter canvas and intercepts touches.
void removeDeploymentLoadingOverlay() {
  // Keep the public API available on all platforms.
  try {
    removeDeploymentLoadingOverlayImpl();
  } catch (e) {
    debugPrint('removeDeploymentLoadingOverlay failed: $e');
  }
}
