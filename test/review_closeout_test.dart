import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/encrypted_backup_service.dart';
import 'package:justnumbers/application/file_export_service.dart';
import 'package:justnumbers/application/session_operations.dart';
import 'package:justnumbers/core/atomic_file.dart';
import 'package:justnumbers/core/loan_schedule.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/security/security_crypto.dart';

void main() {
  test(
    'KDF validation rejects resource exhaustion before starting an isolate',
    () async {
      final crypto = SecurityCrypto();
      final good = crypto.newKdfParameters(memoryKiB: 512).toJson();
      for (final entry in <String, Object>{
        'memoryKiB': 1073741824,
        'iterations': 999999,
        'parallelism': 64,
        'salt': 'AA==',
        'argonVersion': 16,
      }.entries) {
        expect(
          () => KdfParameters.fromJson({...good, entry.key: entry.value}),
          throwsFormatException,
        );
      }
      await expectLater(
        crypto.deriveWrappingKey(
          'pin',
          KdfParameters(salt: List.filled(16, 1), memoryKiB: 99999999),
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'session close rejects new work and drains cancelled in-flight work',
    () async {
      final scope = SessionOperations(null);
      final release = Completer<void>();
      final task = scope.run(() async {
        await release.future;
        return 1;
      });
      final rejected = expectLater(task, throwsStateError);
      var closed = false;
      final closing = scope.close().then((_) => closed = true);
      await Future<void>.delayed(Duration.zero);
      expect(closed, isFalse);
      await expectLater(scope.run(() async => 2), throwsStateError);
      release.complete();
      await rejected;
      await closing;
      expect(closed, isTrue);
    },
  );

  group('backup lifecycle and retention', () {
    late AppDatabase db;
    late Directory directory;
    late EncryptedBackupService service;
    late List<int> key;
    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.seedDefaults();
      directory = await Directory.systemTemp.createTemp(
        'justnumbers-closeout-',
      );
      key = List.filled(32, 7);
      service = EncryptedBackupService(
        database: db,
        encryptionKey: key,
        ledgerId: 'test',
        backupDirectory: directory,
        safetyBackupLimit: 2,
      );
    });
    tearDown(() async {
      await service.close();
      await db.close();
      await directory.delete(recursive: true);
    });

    test('only old authenticated safety backups are pruned', () async {
      final manual = '${directory.path}/manual.jnbak';
      final unknown = File('${directory.path}/safety-1.jnbak');
      await service.writeBackup(manual);
      await unknown.writeAsString('unreadable');
      final foreign = EncryptedBackupService(
        database: db,
        encryptionKey: List.filled(32, 8),
        ledgerId: 'foreign',
      );
      await foreign.writeBackup('${directory.path}/safety-2.jnbak');
      await foreign.close();
      final created = <String>[];
      for (var i = 0; i < 4; i++) {
        created.add(await service.createSafetyBackup());
      }
      expect(await File(created[0]).exists(), isFalse);
      expect(await File(created[1]).exists(), isFalse);
      expect(await File(created[2]).exists(), isTrue);
      expect(await File(created[3]).exists(), isTrue);
      expect(await File(manual).exists(), isTrue);
      expect(await unknown.readAsString(), 'unreadable');
      expect(await File('${directory.path}/safety-2.jnbak').exists(), isTrue);
    });

    test(
      'closing clears the owned key and blocks all backup operations',
      () async {
        await service.close();
        expect(key, everyElement(0));
        await expectLater(service.encodeBackup(), throwsStateError);
        await expectLater(service.createSafetyBackup(), throwsStateError);
      },
    );

    test(
      'a late save picker cannot write after the backup service closes',
      () async {
        final shown = Completer<void>();
        final selected = Completer<String?>();
        final export = EncryptedBackupService(
          database: db,
          encryptionKey: List.filled(32, 9),
          ledgerId: 'test',
          exporter: FileExportService(
            nativeWritesBytes: false,
            picker:
                ({
                  required title,
                  required fileName,
                  required extension,
                  bytes,
                }) {
                  shown.complete();
                  return selected.future;
                },
          ),
        );
        final saving = export.createManualBackup();
        final cancelled = expectLater(saving, throwsStateError);
        await shown.future;
        await export.close().timeout(const Duration(seconds: 2));
        expect(export.encryptionKey, everyElement(0));
        final path = '${directory.path}/late.jnbak';
        selected.complete(path);
        await cancelled;
        expect(await File(path).exists(), isFalse);
      },
    );

    test('interrupted commit preserves the previous file', () async {
      final file = File('${directory.path}/ledger.jnbak');
      await AtomicFile.write(file, 'committed');
      var checks = 0;
      await expectLater(
        AtomicFile.write(
          file,
          'cancelled',
          beforeCommit: () {
            if (++checks == 2) throw StateError('Session ended');
          },
        ),
        throwsStateError,
      );
      expect(await file.readAsString(), 'committed');
      expect(await File('${file.path}.part').exists(), isFalse);
      checks = 0;
      await expectLater(
        AtomicFile.write(
          file,
          'late cancellation',
          beforeCommit: () {
            if (++checks == 3) {
              throw StateError('Cancelled after old-file rotation');
            }
          },
        ),
        throwsStateError,
      );
      expect(await file.readAsString(), 'committed');
      expect(await File('${file.path}.part').exists(), isFalse);
      await expectLater(
        AtomicFile.read(file, maxBytes: 3),
        throwsFormatException,
      );
    });

    test(
      'failed safety write does not modify the ledger or remove backups',
      () async {
        final saved = await service.createSafetyBackup();
        final blocker = File('${directory.path}/not-a-directory');
        await blocker.writeAsString('keep');
        final failing = EncryptedBackupService(
          database: db,
          encryptionKey: List.filled(32, 7),
          ledgerId: 'test',
          backupDirectory: Directory(blocker.path),
        );
        await expectLater(
          failing.createSafetyBackup(),
          throwsA(isA<FileSystemException>()),
        );
        expect(await File(saved).exists(), isTrue);
        expect(await blocker.readAsString(), 'keep');
        await failing.close();
      },
    );
  });

  group('loan installments', () {
    late AppDatabase db;
    late Loan loan;
    late String account;
    final now = DateTime(2026, 4, 1);
    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.seedDefaults();
      await db.addAccount(
        name: 'Bank',
        type: 'bank',
        openingBalanceMinor: 100000,
      );
      account = (await db.getActiveAccounts()).single.id;
      await db.addLoan(
        name: 'Loan',
        lender: 'Lender',
        principalMinor: 100000,
        startDate: DateTime(2026, 1, 31),
        annualRatePercent: 0,
        months: 10,
        emiMinor: 10000,
        dueDay: 31,
        interestMethod: 'reducing',
      );
      loan = (await db.getLoans(asOf: now)).single;
    });
    tearDown(() => db.close());
    Future<LoanSchedule> schedule() async => LoanSchedule(
      (await db.getLoans(asOf: now)).single,
      await db.getEntries(),
      asOf: now,
    );

    test(
      'missed installments stay overdue across month-end and leap years',
      () async {
        final value = await schedule();
        expect(value.overdueCount, 3);
        expect(value.overdueMinor, 30000);
        expect(value.nextUnpaid!.dueDate, DateTime(2026, 1, 31));
        expect(value.installments[1].dueDate, DateTime(2026, 2, 28));
        final leap = LoanSchedule(
          loan.copyWith(startDate: DateTime(2028, 1, 31)),
          [],
          asOf: DateTime(2028, 1, 1),
        );
        expect(leap.installments[1].dueDate, DateTime(2028, 2, 29));
      },
    );

    test(
      'partial and advance payments allocate oldest-first and deletion reopens EMI',
      () async {
        await db.recordLoanPayment(
          loanId: loan.id,
          accountId: account,
          amountMinor: 15000,
          description: 'EMI payment',
          paidAt: DateTime(2026, 2, 1),
          interestMinor: 0,
        );
        final paid = await schedule();
        expect(paid.installments.first.status, InstallmentStatus.paid);
        expect(paid.installments[1].paidMinor, 5000);
        expect(paid.overdueMinor, 15000);
        await db.softDeleteEntry((await db.getEntries()).single.id);
        expect((await schedule()).overdueMinor, 30000);
      },
    );

    test('opening balance history is not invented as paid or overdue', () {
      final historical = loan.copyWith(
        outstandingMinor: 60000,
        createdAt: DateTime(2026, 3, 15),
      );
      final value = LoanSchedule(historical, [], asOf: now);
      expect(value.historyIncomplete, isTrue);
      expect(value.installments.first.status, InstallmentStatus.notTracked);
      expect(value.overdueCount, 1);
      expect(value.nextUnpaid!.dueDate, DateTime(2026, 3, 31));
    });
  });
}
