import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Device-bound, non-synchronizing iOS keychain items. This is not a claim that
/// ordinary secure-storage values are universally biometric/hardware-bound.
const deviceSecretStorage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
    synchronizable: false,
  ),
);
