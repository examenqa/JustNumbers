import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justnumbers/application/app_controller.dart';
import 'package:justnumbers/application/reminder_coordinator.dart';
import 'package:justnumbers/application/reminder_gateway.dart';
import 'package:justnumbers/core/money.dart';
import 'package:justnumbers/core/reminders.dart';
import 'package:justnumbers/data/database.dart';
import 'package:justnumbers/data/ledger_read_functions.dart';

class RecordingGateway implements ReminderGateway {
  final plans = <List<PlannedReminder>>[];
  @override
  bool get supported => true;
  @override
  bool get worksWhenClosed => true;
  @override
  int get limit => 200;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      plans.add(reminders);
}

void main() {
  late DateTime now;
  late AppController app;
  late String account;

  setUp(() async {
    now = DateTime(2026, 9, 18, 12);
    app = AppController(
      AppDatabase.forTesting(
        NativeDatabase.memory(setup: registerLedgerReadFunctions),
      ),
      clock: () => now,
    );
    await app.initialize();
    await app.addAccount(
      name: 'Bank',
      type: 'bank',
      openingBalance: const Money(100000),
    );
    account = app.accounts.single.id;
  });
  tearDown(() async {
    await app.closeDatabase();
    app.dispose();
  });

  Future<void> rent({DateTime? start}) => app.addRecurring(
    kind: 'expense',
    name: 'Rent',
    amount: const Money(4200000),
    accountId: account,
    startDate: start ?? DateTime(2026, 9, 25),
    frequency: 'monthly',
  );

  List<PlannedReminder> plan(
    ReminderSettings settings, {
    bool recordedToday = false,
    int limit = 200,
  }) => ReminderPlanner.plan(
    now: now,
    settings: settings,
    recurring: app.recurring,
    loans: app.loans,
    loanPayments: app.snapshot!.loanPayments,
    pendingEntries: app.snapshot!.home.pendingEntries,
    recordedToday: recordedToday,
    limit: limit,
  );

  test('recurring entries remind before and on each due day', () async {
    await rent();
    final result = plan(const ReminderSettings(dueItems: true, leadDays: 3));
    expect(result.map((r) => r.at), [
      DateTime(2026, 9, 22, 9),
      DateTime(2026, 9, 25, 9),
      DateTime(2026, 10, 22, 9),
      DateTime(2026, 10, 25, 9),
    ]);
    expect(result.first.body, 'A recurring expense is due in 3 days.');
    expect(result[1].body, 'A recurring expense is due today.');
  });

  test('names need opting in and amounts never appear', () async {
    await rent();
    final hidden = plan(const ReminderSettings(dueItems: true));
    expect(hidden.any((r) => '${r.title}${r.body}'.contains('Rent')), isFalse);
    final named = plan(const ReminderSettings(dueItems: true, showNames: true));
    expect(named.first.body, 'Rent is due tomorrow.');
    expect(named.any((r) => r.body.contains('42')), isFalse);
  });

  test('paused entries do not remind', () async {
    await rent();
    await app.setRecurringPaused(app.recurring.single, true);
    expect(plan(const ReminderSettings(dueItems: true)), isEmpty);
  });

  test('an entry waiting for confirmation reminds once', () async {
    await rent(start: DateTime(2026, 9, 18));
    final waiting = plan(const ReminderSettings(dueItems: true))
        .where((r) => r.title == 'Waiting for confirmation')
        .toList();
    expect(waiting.single.at, DateTime(2026, 9, 19, 9));
    await app.confirmPendingEntry((await app.database.getEntries()).single.id);
    expect(
      plan(const ReminderSettings(dueItems: true))
          .where((r) => r.title == 'Waiting for confirmation'),
      isEmpty,
    );
  });

  test('a recorded loan payment stops that installment reminding', () async {
    await app.addLoan(
      name: 'Car',
      lender: '',
      principal: const Money(1200000),
      outstanding: const Money(1200000),
      startDate: DateTime(2026, 9, 10),
      annualRatePercent: 0,
      months: 12,
      emi: const Money(100000),
      dueDay: 20,
      interestMethod: 'reducing',
      fees: const Money(0),
    );
    const settings = ReminderSettings(dueItems: true, leadDays: 0);
    expect(plan(settings).map((r) => r.at), [
      DateTime(2026, 9, 20, 9),
      DateTime(2026, 10, 20, 9),
    ]);
    await app.recordLoanPayment(
      loan: app.loans.single,
      payment: const Money(100000),
      accountId: account,
      paidAt: now,
      interest: const Money(0),
    );
    expect(plan(settings).map((r) => r.at), [DateTime(2026, 10, 20, 9)]);
  });

  test('daily reminder skips today once something is recorded', () {
    const settings = ReminderSettings(daily: true, weekdays: {5, 6});
    // 18 September 2026 is a Friday.
    expect(plan(settings).first.at, DateTime(2026, 9, 18, 20));
    expect(
      plan(settings, recordedToday: true).first.at,
      DateTime(2026, 9, 19, 20),
    );
    expect(plan(settings).every((r) => {5, 6}.contains(r.at.weekday)), isTrue);
    expect(plan(settings, limit: 2), hasLength(2));
  });

  test('settings survive storage and damaged settings mean no reminders', () {
    const settings = ReminderSettings(
      dueItems: true,
      leadDays: 7,
      daily: true,
      weekdays: {1, 3},
      dueMinutes: 615,
      dailyMinutes: 1230,
      showNames: true,
    );
    expect(
      ReminderSettings.decode(settings.encode()).encode(),
      settings.encode(),
    );
    for (final damaged in [null, '', '[]', '{"dueItems":1}']) {
      expect(ReminderSettings.decode(damaged).enabled, isFalse);
    }
  });

  test('the schedule follows the ledger and clears when turned off', () async {
    final gateway = RecordingGateway();
    final coordinator = ReminderCoordinator(app, gateway: gateway);
    addTearDown(coordinator.dispose);
    Future<void> store(ReminderSettings value) async {
      await app.saveReminderSettings(value);
      await coordinator.refresh();
    }

    await rent();
    await store(const ReminderSettings(daily: true));
    expect(gateway.plans.last.first.at, DateTime(2026, 9, 18, 20));

    await app.addEntry(
      kind: 'expense',
      amount: const Money(500),
      accountId: account,
      description: 'Tea',
      occurredAt: now,
    );
    await coordinator.refresh();
    expect(gateway.plans.last.first.at, DateTime(2026, 9, 19, 20));

    final count = gateway.plans.length;
    await app.reload();
    await coordinator.refresh();
    expect(gateway.plans, hasLength(count), reason: 'unchanged plan');

    await store(const ReminderSettings());
    expect(gateway.plans.last, isEmpty);
  });
}
