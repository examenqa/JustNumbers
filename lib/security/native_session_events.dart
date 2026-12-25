import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class NativeSessionEvents {
  static const channel = MethodChannel('app.justnumbers/session_events');
  static final available = ValueNotifier<bool?>(null);

  static Future<void> checkAvailability() async {
    if (!Platform.isWindows) return;
    try {
      available.value =
          await channel.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      available.value = false;
    } on MissingPluginException {
      available.value = false;
    }
  }
}
