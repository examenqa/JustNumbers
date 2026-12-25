import 'dart:io';

import 'package:flutter/services.dart';

/// Lets Android deliver local broadcast packets while sync discovery is open.
abstract final class MulticastLock {
  static const channel = MethodChannel('app.justnumbers/multicast_lock');

  static Future<void> acquire() => _invoke('acquire');
  static Future<void> release() => _invoke('release');

  static Future<void> _invoke(String method) async {
    if (!Platform.isAndroid) return;
    try {
      await channel.invokeMethod<void>(method);
    } on PlatformException {
      // Discovery may still work, and file sync does not need it.
    } on MissingPluginException {
      // As above.
    }
  }
}
