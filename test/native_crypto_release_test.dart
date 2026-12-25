import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/security/database_encryption.dart';
import 'package:sqlite3/sqlite3.dart';

// Release acceptance at the actual native-asset boundary. A pubspec version
// alone does not prove which SQLCipher/provider binary the app will load.
void main() {
  late Database database;
  setUp(() {
    database = sqlite3.openInMemory();
    DatabaseEncryptionService.configureConnection(
      database,
      List.filled(32, 17),
    );
  });
  tearDown(() => database.close());

  String pragma(String name) =>
      database.select('PRAGMA $name').single.values.single.toString();

  test('loaded SQLCipher meets the reviewed security floor', () {
    final version = pragma('cipher_version');
    final parts = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(version)!;
    final major = int.parse(parts[1]!);
    final minor = int.parse(parts[2]!);
    expect(
      major > 4 || major == 4 && minor >= 19,
      isTrue,
      reason:
          'SQLCipher 4.19.0 fixes alias quoting and invalid URI key handling; loaded $version',
    );
  });

  test('loaded OpenSSL meets the reviewed branch-specific security floor', () {
    final provider = pragma('cipher_provider');
    final version = pragma('cipher_provider_version');
    expect(
      provider.toLowerCase(),
      'openssl',
      reason:
          'A different provider needs its own reviewed release policy, not an automatic pass.',
    );
    final parts = RegExp(r'OpenSSL (\d+)\.(\d+)\.(\d+)').firstMatch(version);
    expect(
      parts,
      isNotNull,
      reason: 'Cannot verify provider version: $version',
    );
    final branch = '${parts![1]}.${parts[2]}';
    final patch = int.parse(parts[3]!);
    const reviewedFloors = {'3.5': 8, '3.6': 4, '4.0': 2};
    expect(
      reviewedFloors.containsKey(branch),
      isTrue,
      reason:
          'Review advisories for a new OpenSSL branch before changing release policy: $version',
    );
    expect(
      patch,
      greaterThanOrEqualTo(reviewedFloors[branch]!),
      reason:
          'Loaded $version predates the reviewed August 2026 security fixes.',
    );
  });
}
