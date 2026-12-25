import 'dart:io';
import 'package:flutter/services.dart';

/// Applied before opening security metadata or ledger storage on iOS.
/// Explicitly exported files outside the app sandbox remain the user's choice.
abstract final class PrivateStoragePolicy {
  static const channel = MethodChannel('app.justnumbers/private_storage');

  static Future<void> apply({bool? isIOS}) async {
    if (!(isIOS ?? Platform.isIOS)) return;
    try {
      if (await channel.invokeMethod<bool>('excludeFromBackup') != true) {
        throw const PrivateStorageException();
      }
    } on PlatformException {
      throw const PrivateStorageException();
    } on MissingPluginException {
      throw const PrivateStorageException();
    }
  }
}

final class PrivateStorageException implements Exception {
  const PrivateStorageException();
  @override
  String toString() =>
      'The device could not apply private storage protection. '
      'Close and reopen JustNumbers. Your ledger has not been reset.';
}
