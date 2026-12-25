import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/security/security_crypto.dart';

void main() {
  final crypto = SecurityCrypto();

  KdfParameters fastParameters(List<int> salt) =>
      KdfParameters(salt: salt, memoryKiB: 1024, iterations: 2);

  test('Argon2id derivation is stable and versioned', () async {
    final parameters = fastParameters(List<int>.generate(16, (i) => i));
    final first = await crypto.deriveWrappingKey('correct horse', parameters);
    final second = await crypto.deriveWrappingKey('correct horse', parameters);

    expect(first, second);
    expect(first, hasLength(32));
    expect(parameters.toJson()['algorithm'], 'argon2id');
    expect(parameters.toJson()['version'], 1);
    expect(parameters.toJson()['argonVersion'], 0x13);
  });

  test('salt uniqueness changes derived keys', () async {
    final firstParameters = crypto.newKdfParameters(memoryKiB: 1024);
    final secondParameters = crypto.newKdfParameters(memoryKiB: 1024);
    expect(firstParameters.salt, isNot(secondParameters.salt));

    final first = await crypto.deriveWrappingKey('123456', firstParameters);
    final second = await crypto.deriveWrappingKey('123456', secondParameters);
    expect(first, isNot(second));
  });

  test(
    'PIN wrapper accepts correct PIN and rejects an incorrect PIN',
    () async {
      final ledgerKey = crypto.randomBytes(32);
      final parameters = fastParameters(crypto.randomBytes(16));
      final correct = await crypto.deriveWrappingKey('735190', parameters);
      final wrong = await crypto.deriveWrappingKey('735191', parameters);
      final wrapper = await crypto.wrapLedgerKey(ledgerKey, correct);

      expect(await crypto.unwrapLedgerKey(wrapper, correct), ledgerKey);
      await expectLater(
        crypto.unwrapLedgerKey(wrapper, wrong),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test('long Unicode passphrase is not truncated', () async {
    final prefix = 'निजी धन 🔐 with spaces and punctuation! ';
    final first = await crypto.deriveWrappingKey(
      '${prefix}ending-A',
      fastParameters(Uint8List.fromList(List<int>.filled(16, 7))),
    );
    final second = await crypto.deriveWrappingKey(
      '${prefix}ending-B',
      fastParameters(Uint8List.fromList(List<int>.filled(16, 7))),
    );
    expect(first, isNot(second));
  });

  test('recovery key has 128 random bits in eight readable groups', () {
    final key = crypto.generateRecoveryKey();
    expect(key, matches(RegExp(r'^[0-9A-F]{4}(-[0-9A-F]{4}){7}$')));
    expect(crypto.normalizeRecoveryKey(key), hasLength(32));
  });

  test('default Argon2id policy is documented in serialized parameters', () {
    final parameters = crypto.newKdfParameters();
    expect(parameters.memoryKiB, 65536);
    expect(parameters.iterations, 3);
    expect(parameters.parallelism, 1);
  });

  test(
    'default Argon2id policy stays inside the desktop unlock boundary',
    () async {
      final stopwatch = Stopwatch()..start();
      final key = await crypto.deriveWrappingKey(
        'benchmark-only-passphrase',
        crypto.newKdfParameters(),
      );
      stopwatch.stop();
      expect(key, hasLength(32));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 8)));
    },
    timeout: const Timeout(Duration(seconds: 15)),
  );

  test('unknown KDF parameter versions are rejected for future upgrades', () {
    final json = crypto.newKdfParameters(memoryKiB: 1024).toJson();
    json['version'] = 99;
    expect(
      () => KdfParameters.fromJson(json.cast<String, dynamic>()),
      throwsFormatException,
    );
  });
}
