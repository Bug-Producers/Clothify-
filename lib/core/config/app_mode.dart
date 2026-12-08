import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Runtime target separating the Admin Web portal from the Customer mobile app.
 */
enum AppMode {
  /** Website deployment restricted to Store Administrators. */
  adminWeb,

  /** Mobile application dedicated to customer shopping flows. */
  customerMobile,
}

/**
 * Resolves the default [AppMode] from the `APP_MODE` compile-time define,
 * falling back to [AppMode.adminWeb] on Web and [AppMode.customerMobile]
 * on mobile platforms.
 *
 * @return Resolved [AppMode] for the current runtime.
 */
AppMode resolveDefaultAppMode() {
  const configured = String.fromEnvironment('APP_MODE');
  return switch (configured) {
    'admin' => AppMode.adminWeb,
    'customer' => AppMode.customerMobile,
    _ => kIsWeb ? AppMode.adminWeb : AppMode.customerMobile,
  };
}

/**
 * Provides the active [AppMode], overridable in automated tests.
 */
final appModeProvider = Provider<AppMode>((ref) => resolveDefaultAppMode());
