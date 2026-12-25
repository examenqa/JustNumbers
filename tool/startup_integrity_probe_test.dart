import 'package:flutter_test/flutter_test.dart';

import 'startup_integrity_probe.dart';
import 'startup_cipher_probe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('opt-in startup integrity diagnosis', () async {
    const prior = String.fromEnvironment('STARTUP_PREVIOUS');
    if (const String.fromEnvironment('STARTUP_MODE') == 'cipher') {
      await profileCipher(
        const String.fromEnvironment('STARTUP_LABEL'),
        const int.fromEnvironment('STARTUP_SIZE'),
        'Windows Flutter test JIT/debug',
      );
      return;
    }
    await profileStartup(
      label: const String.fromEnvironment('STARTUP_LABEL'),
      size: const int.fromEnvironment('STARTUP_SIZE'),
      mode: const String.fromEnvironment('STARTUP_MODE'),
      environment: 'Windows Flutter test JIT/debug',
      direct: const bool.fromEnvironment('STARTUP_DIRECT'),
      previous: prior.isEmpty ? null : prior,
      cacheKiB: const bool.fromEnvironment('STARTUP_CACHE32') ? 32768 : null,
    );
  }, timeout: const Timeout(Duration(minutes: 20)));
}
