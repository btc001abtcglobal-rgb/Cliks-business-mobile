import 'package:flutter/material.dart';

/// App-wide persistent screen cache to prevent widget recreation when navigating from the drawer.
class ScreenManager {
  static final Map<String, Widget> _screens = {};

  /// Returns the cached screen instance for [key] or constructs it using [builder].
  static Widget getScreen(String key, Widget Function() builder) {
    return _screens.putIfAbsent(key, builder);
  }

  /// Clears the persistent screen cache.
  static void clear() {
    _screens.clear();
  }
}
