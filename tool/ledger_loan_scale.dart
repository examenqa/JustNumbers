part of 'ledger_read_benchmark_test.dart';

// Separate explicit plan-focus fixture. Every linked record is a valid normal
// addEntry mutation; no cloned rows, fake hashes, or missing journals. The mixed
// read-family fixtures independently seed repayments through recordLoanPayment.
Future<void> _loanScale(_Config c) async {
  if (c.mode == 'prepare') {
    _refuseExisting(c.source);
    _refuseExisting(c.manifest);
    await Directory(c.directory).create(recursive: true);
    final db = _open(c.source, RecordingQueries());
    late Map<String, Object?> state;
    try {
      await db.setSetting('device_id', 'synthetic-loan-scale');
      await db.seedDefaults();
      await db.addAccount(
        name: 'Synthetic bank',
        type: 'bank',
        openingBalanceMinor: 2000000,
      );
      final account = (await db.getActiveAccounts()).single.id;
      await db.addLoan(
        name: '100k linked payments',
        lender: 'Synthetic',
        principalMinor: 2000000,
        startDate: DateTime(2026, 1, 1),
        annualRatePercent: 0,
        months: 120,
        emiMinor: 20000,
        dueDay: 1,
        interestMethod: 'reducing',
      );
      final loan = (await db.getLoans(asOf: _asOf)).single.id;
      await db.recordLoanPayment(
        loanId: loan,
        paidAt: DateTime(2026, 9, 1),
        amountMinor: 11,
        interestMinor: 1,
        accountId: account,
        description: 'Synthetic payment 0',
        asOf: _asOf,
      );
      for (var start = 1; start < c.size; start += 100) {
        await db.transaction(() async {
          for (var i = start; i < c.size && i < start + 100; i++) {
            await db.addEntry(
              kind: 'expense',
              occurredAt: DateTime(2026, 9, 1),
              amountMinor: 11,
              accountId: account,
              description: 'Synthetic payment $i',
              loanPaymentId: loan,
              loanPrincipalMinor: 10,
              loanInterestMinor: 1,
            );
          }
        });
      }
      await db.backfillSyncBaseline();
      await db.validateLoanPaymentLinks();
      state = await _state(db);
      expect((state['counts'] as Map)['transaction'], 100000);
      expect(_sum(state['missingHashes']), 0);
      expect(state['amountSum'], 1100000);
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    } finally {
      await db.close();
    }
    await _json(c.manifest, {
      'shape': '100k-linked-loan',
      'state': state,
      'fileSha256': await _digest(c.source),
      'correctnessPassed': true,
    });
    return;
  }
  final manifest = jsonDecode(await c.manifest.readAsString()) as Map;
  expect(manifest['shape'], '100k-linked-loan');
  expect(manifest['correctnessPassed'], true);
  final sourceHash = await _digest(c.source);
  expect(sourceHash, manifest['fileSha256']);
  final directory = await Directory(c.directory)
      .createTemp('loan-measurement-');
  final copy = await c.source.copy(p.join(directory.path, 'loan.sqlite'));
  final recorder = RecordingQueries();
  final db = _open(copy, recorder);
  final results = <String, Object?>{
    'shape': '100k-linked-loan',
    'sourceSha256': sourceHash,
    'workingCopy': copy.path,
    'measurements': <String, Object?>{},
  };
  final measurements = results['measurements'] as Map<String, Object?>;
  try {
    final before = await _state(db);
    expect(before, manifest['state']);
    final reader = SqlLedgerReader(db);
    final account = (await db.getActiveAccounts()).single.id;
    final loan = (await reader.reconciledLoans(_asOf)).single;
    expect(loan.outstandingMinor, 1000000);
    final dimensions = before['counts'] as Map;
    final contract = LedgerReadContract(
      accounts: 1,
      categories: dimensions['category'] as int,
      loans: 1,
    );
    recorder.onSelect = contract.check;
    recorder.enabled = true;
    recorder.scope = 'loan100kAggregatesAndInstallmentHistory';
    measurements[recorder.scope] = await _window(() async {
      final totals = (await reader.loanPaymentTotals(_asOf))[loan.id]!;
      expect(totals, (principalMinor: 1000000, cashMinor: 1100000));
      final schedule = LoanSchedule.fromTotals(
        loan,
        principalPaidMinor: totals.principalMinor,
        cashPaidMinor: totals.cashMinor,
        asOf: _asOf,
      );
      expect(schedule.installments.length, 120);
      expect(
        schedule.installments.fold<int>(0, (n, row) => n + row.paidMinor),
        1100000,
      );
    });
    recorder.scope = 'loan100kPaymentValidation';
    measurements[recorder.scope] = await _window(db.validateLoanPaymentLinks);
    recorder.scope = 'loan100kNewPaymentMutation';
    measurements[recorder.scope] = await _window(
      () => db.recordLoanPayment(
        loanId: loan.id,
        paidAt: DateTime(2026, 9, 1),
        amountMinor: 11,
        interestMinor: 1,
        accountId: account,
        description: 'Synthetic additional payment',
        asOf: _asOf,
      ),
    );
    expect((await reader.loanPaymentTotals(_asOf))[loan.id], (
      principalMinor: 1000010,
      cashMinor: 1100011,
    ));
    expect(
      (await reader.reconciledLoans(_asOf)).single.outstandingMinor,
      999990,
    );
    recorder.scope = 'loan100kCorrectionAndDeletion';
    measurements[recorder.scope] = await _window(() async {
      final entry = (await reader.entriesPage(
        query: 'Synthetic additional payment',
      )).rows.single;
      await db.updateEntry(
        id: entry.id,
        kind: entry.kind,
        occurredAt: entry.occurredAt,
        amountMinor: entry.amountMinor,
        accountId: entry.accountId,
        categoryId: entry.categoryId,
        description: 'Corrected synthetic additional payment',
      );
      await db.softDeleteEntry(entry.id);
      expect((await reader.loanPaymentTotals(_asOf))[loan.id], (
        principalMinor: 1000000,
        cashMinor: 1100000,
      ));
      expect(
        (await reader.reconciledLoans(_asOf)).single.outstandingMinor,
        1000000,
      );
    });
    recorder.enabled = false;
    await db.backfillSyncBaseline();
    final after = await _state(db);
    expect(_sum(after['missingHashes']), 0);
    expect((after['counts'] as Map)['transaction'], 100001);
    expect((after['tombstones'] as Map)['transaction'], 1);
    expect(
      contract.maxRawRows,
      100,
    ); // Linked validation batches, never full history.
    results.addAll({
      'preconditions': before,
      'postconditions': after,
      'maxRawRows': contract.maxRawRows,
      'maxRowsByScope': contract.maxByScope,
      'correctnessPassed': true,
      'fixtureGenerationExcluded': true,
      'canonicalIntegrityPassed': true,
    });
  } finally {
    await db.close();
  }
  expect(await _digest(c.source), sourceHash);
  await _json(c.output!, results);
}
