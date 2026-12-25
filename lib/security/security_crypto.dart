import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:pointycastle/export.dart' hide Mac;

const wrapperAad = 'justnumbers-ledger-key-wrapper-v1';

final class KdfParameters {
  const KdfParameters({
    this.version = 1,
    this.memoryKiB = 65536,
    this.iterations = 3,
    this.parallelism = 1,
    required this.salt,
  });

  final int version;
  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final List<int> salt;

  void validate() {
    if (version != 1 ||
        salt.length != 16 ||
        memoryKiB < 512 ||
        memoryKiB > 65536 ||
        iterations < 1 ||
        iterations > 6 ||
        parallelism < 1 ||
        parallelism > 4) {
      throw const FormatException(
        'Unsupported credential derivation parameters.',
      );
    }
  }

  Map<String, Object> toJson() => {
    'algorithm': 'argon2id',
    'version': version,
    'argonVersion': 0x13,
    'memoryKiB': memoryKiB,
    'iterations': iterations,
    'parallelism': parallelism,
    'salt': base64Encode(salt),
  };

  factory KdfParameters.fromJson(Map<String, dynamic> json) {
    if (json['algorithm'] != 'argon2id' || json['version'] != 1) {
      throw const FormatException('Unsupported credential derivation format.');
    }
    if (json['argonVersion'] != 0x13) {
      throw const FormatException('Unsupported Argon2 version.');
    }
    final parameters = KdfParameters(
      version: json['version'] as int,
      memoryKiB: json['memoryKiB'] as int,
      iterations: json['iterations'] as int,
      parallelism: json['parallelism'] as int,
      salt: base64Decode(json['salt'] as String),
    );
    parameters.validate();
    return parameters;
  }
}

final class EncryptedKeyWrapper {
  const EncryptedKeyWrapper({
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });

  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  Map<String, Object> toJson() => {
    'algorithm': 'aes-256-gcm',
    'nonce': base64Encode(nonce),
    'cipherText': base64Encode(cipherText),
    'mac': base64Encode(mac),
  };

  factory EncryptedKeyWrapper.fromJson(Map<String, dynamic> json) {
    if (json['algorithm'] != 'aes-256-gcm') {
      throw const FormatException('Unsupported key wrapper format.');
    }
    final wrapper = EncryptedKeyWrapper(
      nonce: base64Decode(json['nonce'] as String),
      cipherText: base64Decode(json['cipherText'] as String),
      mac: base64Decode(json['mac'] as String),
    );
    if (wrapper.nonce.length != 12 ||
        wrapper.cipherText.length != 32 ||
        wrapper.mac.length != 16) {
      throw const FormatException('Invalid encrypted key wrapper.');
    }
    return wrapper;
  }
}

final class SecurityCrypto {
  SecurityCrypto({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  static final _cipher = AesGcm.with256bits();

  List<int> randomBytes(int length) =>
      List<int>.generate(length, (_) => _random.nextInt(256), growable: false);

  KdfParameters newKdfParameters({int memoryKiB = 65536}) =>
      KdfParameters(memoryKiB: memoryKiB, salt: randomBytes(16));

  Future<List<int>> deriveWrappingKey(
    String credential,
    KdfParameters parameters,
  ) async {
    parameters.validate();
    return Isolate.run(() => _deriveArgon2id(credential, parameters));
  }

  static List<int> _deriveArgon2id(
    String credential,
    KdfParameters parameters,
  ) {
    final passwordBytes = Uint8List.fromList(utf8.encode(credential));
    try {
      final generator = Argon2BytesGenerator()
        ..init(
          Argon2Parameters(
            Argon2Parameters.ARGON2_id,
            Uint8List.fromList(parameters.salt),
            desiredKeyLength: 32,
            iterations: parameters.iterations,
            memory: parameters.memoryKiB,
            lanes: parameters.parallelism,
            version: Argon2Parameters.ARGON2_VERSION_13,
          ),
        );
      return generator.process(passwordBytes);
    } finally {
      passwordBytes.fillRange(0, passwordBytes.length, 0);
    }
  }

  Future<EncryptedKeyWrapper> wrapLedgerKey(
    List<int> ledgerKey,
    List<int> wrappingKey,
  ) async {
    final nonce = randomBytes(12);
    final box = await _cipher.encrypt(
      ledgerKey,
      secretKey: SecretKey(wrappingKey),
      nonce: nonce,
      aad: utf8.encode(wrapperAad),
    );
    return EncryptedKeyWrapper(
      nonce: nonce,
      cipherText: box.cipherText,
      mac: box.mac.bytes,
    );
  }

  Future<List<int>> unwrapLedgerKey(
    EncryptedKeyWrapper wrapper,
    List<int> wrappingKey,
  ) => _cipher.decrypt(
    SecretBox(wrapper.cipherText, nonce: wrapper.nonce, mac: Mac(wrapper.mac)),
    secretKey: SecretKey(wrappingKey),
    aad: utf8.encode(wrapperAad),
  );

  String generateRecoveryKey() {
    final hex = randomBytes(16)
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
    return List.generate(
      8,
      (index) => hex.substring(index * 4, index * 4 + 4),
    ).join('-');
  }

  String normalizeRecoveryKey(String value) =>
      value.replaceAll(RegExp('[^0-9A-Fa-f]'), '').toUpperCase();

  void clear(List<int>? bytes) {
    if (bytes == null) return;
    for (var index = 0; index < bytes.length; index++) {
      bytes[index] = 0;
    }
  }
}
