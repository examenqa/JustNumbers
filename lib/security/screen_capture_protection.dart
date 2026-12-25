import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

enum CaptureProtectionState { checking, enabled, disabled, unsupported, failed }

final class ScreenCaptureProtection {
  const ScreenCaptureProtection._();

  static const _channel = MethodChannel(
    'app.justnumbers/screen_capture_protection',
  );
  static final status = ValueNotifier(CaptureProtectionState.checking);
  static Future<void> _pending = Future<void>.value();
  static int _request = 0;

  static Future<bool> setEnabled(bool enabled) {
    final request = ++_request;
    status.value = CaptureProtectionState.checking;
    final operation = _pending.then((_) => _apply(enabled, request));
    _pending = operation.then<void>((_) {});
    return operation;
  }

  static Future<bool> _apply(bool enabled, int request) async {
    void update(CaptureProtectionState state) {
      if (request == _request) status.value = state;
    }

    try {
      final accepted =
          await _channel.invokeMethod<bool>('setEnabled', enabled) ?? false;
      update(
        accepted
            ? (enabled
                  ? CaptureProtectionState.enabled
                  : CaptureProtectionState.disabled)
            : CaptureProtectionState.failed,
      );
      return accepted;
    } on MissingPluginException {
      update(CaptureProtectionState.unsupported);
      return false;
    } on PlatformException {
      update(CaptureProtectionState.failed);
      return false;
    }
  }
}
