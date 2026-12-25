import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;

import '../core/money.dart';
import '../core/reminders.dart';
import '../data/database.dart';
import '../data/ledger_read_models.dart';
import '../data/ledger_reader.dart';
import '../data/sql_ledger_reader.dart';
import 'session_operations.dart';
export '../data/ledger_read_models.dart' show DashboardFacts;

final class AppController extends ChangeNotifier {
  AppController(
    this.database, {
    DateTime Function()? clock,
    LedgerReader? reader,
  }) : _clock = clock ?? DateTime.now,
       _reader = reader ?? SqlLedgerReader(database);

  static const automaticSyncKey = 'automatic_sync_enabled';

  final AppDatabase database;
  final DateTime Function() _clock;
  final LedgerReader _reader;
  late final _reads = SessionOperations(() => !_databaseClosed);
  ReloadSnapshot? _snapshot;
  ReloadSnapshot? get snapshot => _snapshot;
  int get generation => _reloadRequested;
  Timer? _calendarTimer;
  bool _calendarEnabled = false;
  DateTime? _snapshotAsOf;

  Future<T> readLedger<T>(Future<T> Function(LedgerReader) action) =>
      _reads.run(() => action(_reader));
  DateTime get currentTime => _clock();

  List<Account> accounts = const [];

  /// Categories offered for new entries.
  List<Category> categories = const [];

  /// Every category, including hidden ones.
  List<Category> allCategories = const [];

  /// Choices and pairing state that belong to this device, not the ledger.
  ReminderSettings reminderSettings = const ReminderSettings();
  bool entryRecordedToday = false;
  bool automaticSync = false;
  bool hasTrustedDevice = false;
  List<RecurringTemplate> recurring = const [];
  List<Loan> loans = const [];
  List<PlanningItem> planning = const [];
  bool loading = true;
  bool hasLoaded = false;
  bool _preparing = false;
  int _preparationCompleted = 0;
  bool get preparing => _preparing;
  int get preparationCompleted => _preparationCompleted;
  Future<void>? _initializing;
  Future<void>? _reloading;
  int _reloadRequested = 0;
  String? error;
  bool _databaseClosed = false;
  Future<void>? _databaseClosing;
  final Set<Future<void> Function()> _sessionClosers = {};
  void addSessionCloser(Future<void> Function() closer) =>
      _sessionClosers.add(closer);
  void removeSessionCloser(Future<void> Function() closer) =>
      _sessionClosers.remove(closer);

  DashboardFacts get facts =>
      _snapshot?.home.facts ??
      const DashboardFacts(
        combinedBalanceMinor: 0,
        incomeThisMonthMinor: 0,
        expensesThisMonthMinor: 0,
        accountBalances: {},
      );

  Future<void> initialize() {
    if (_databaseClosed) return Future<void>.value();
    return _initializing ??= Future<void>.microtask(_initialize)
        .whenComplete(() => _initializing = null);
  }

  Future<void> _initialize() async {
    if (_databaseClosed) return;
    _preparing = true;
    _preparationCompleted = 0;
    loading = true;
    error = null;
    notifyListeners();
    try {
      // Authenticate existing versions before category repairs can replace
      // their hashes/vectors and accidentally conceal missing sync history.
      await database.backfillSyncBaseline(
        isCancelled: () => _databaseClosed,
        onProgress: (count) {
          if (_databaseClosed) return;
          _preparationCompleted = count;
          notifyListeners();
        },
      );
      if (_databaseClosed) return;
      await database.seedDefaults();
      if (_databaseClosed) return;
      await reload();
      if (!_databaseClosed && error == null) {
        _calendarEnabled = true;
        _scheduleCalendarRefresh();
      }
    } catch (exception) {
      if (_databaseClosed) return;
      error = exception.toString();
    } finally {
      _preparing = false;
      if (!_databaseClosed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> reload() {
    if (_databaseClosed) return Future<void>.value();
    _reloadRequested++;
    loading = true;
    // Set the in-flight future before notifying to preserve reentrant coalescing.
    final reload = _reloading ??= Future<void>.microtask(_reloadLoop)
        .whenComplete(() => _reloading = null);
    notifyListeners();
    return reload;
  }

  Future<void> _reloadLoop() async {
    int request;
    do {
      if (_databaseClosed) return;
      request = _reloadRequested;
      await _reloadOnce();
    } while (!_databaseClosed && request != _reloadRequested);
  }

  Future<void> _reloadOnce() async {
    final request = generation;
    final asOf = currentTime;
    loading = true;
    notifyListeners();
    try {
      await database.materializeDueRecurring(through: asOf);
      if (_databaseClosed) return;
      final next = await readLedger((reader) => reader.reloadSnapshot(asOf));
      if (_databaseClosed || request != generation) return;
      final local = await readLedger(
        (_) async => (
          categories: await database.getAllCategories(),
          reminders: ReminderSettings.decode(
            await database.getSetting(ReminderSettings.settingKey),
          ),
          recordedToday: await database.hasEntryRecordedOn(asOf),
          automaticSync: await database.getSetting(automaticSyncKey) == 'true',
          devices: await database.getTrustedDevices(),
        ),
      );
      if (_databaseClosed || request != generation) return;
      _snapshot = next;
      _snapshotAsOf = asOf;
      accounts = next.accounts;
      recurring = next.recurring;
      loans = next.loans;
      planning = next.planning;
      categories = next.categories;
      allCategories = local.categories;
      reminderSettings = local.reminders;
      entryRecordedToday = local.recordedToday;
      automaticSync = local.automaticSync;
      hasTrustedDevice = local.devices.any((d) => d.trustStatus == 'trusted');
      error = null;
    } catch (exception) {
      if (!_databaseClosed && request == generation) {
        error = exception.toString();
      }
    } finally {
      if (!_databaseClosed && request == generation) {
        loading = false;
        hasLoaded = true;
        notifyListeners();
      }
    }
  }

  Future<void> refreshForCalendarChange() async {
    if (_databaseClosed) return;
    final now = currentTime;
    final before = _snapshotAsOf;
    if (before != null &&
        (before.year != now.year ||
            before.month != now.month ||
            before.day != now.day ||
            before.timeZoneOffset != now.timeZoneOffset)) {
      await reload();
    }
    _scheduleCalendarRefresh();
  }

  void _scheduleCalendarRefresh() {
    _calendarTimer?.cancel();
    if (_databaseClosed || !_calendarEnabled) return;
    final now = currentTime;
    final next = DateTime(now.year, now.month, now.day + 1);
    _calendarTimer = Timer(next.difference(now), () {
      unawaited(refreshForCalendarChange());
    });
  }

  Future<void> addAccount({
    required String name,
    required String type,
    required Money openingBalance,
  }) async {
    await database.addAccount(
      name: name,
      type: type,
      openingBalanceMinor: openingBalance.minor,
    );
    await reload();
  }

  Future<void> updateAccount({
    required Account account,
    required String name,
    required String type,
    required Money openingBalance,
    required bool included,
  }) async {
    await database.updateAccount(
      id: account.id,
      name: name,
      type: type,
      openingBalanceMinor: openingBalance.minor,
      included: included,
    );
    await reload();
  }

  Future<void> addEntry({
    required String kind,
    required Money amount,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required String description,
    required DateTime occurredAt,
  }) async {
    await database.addEntry(
      kind: kind,
      occurredAt: occurredAt,
      amountMinor: amount.minor,
      accountId: accountId,
      destinationAccountId: destinationAccountId,
      categoryId: categoryId,
      description: description,
    );
    await reload();
  }

  Future<void> updateEntry({
    required LedgerEntry entry,
    required String kind,
    required Money amount,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required String description,
    required DateTime occurredAt,
  }) async {
    await database.updateEntry(
      id: entry.id,
      kind: kind,
      occurredAt: occurredAt,
      amountMinor: amount.minor,
      accountId: accountId,
      destinationAccountId: destinationAccountId,
      categoryId: categoryId,
      description: description,
    );
    await reload();
  }

  Future<void> addRecurring({
    required String kind,
    required String name,
    required Money amount,
    required String accountId,
    String? categoryId,
    required DateTime startDate,
    required String frequency,
  }) async {
    await database.addRecurringTemplate(
      kind: kind,
      name: name,
      amountMinor: amount.minor,
      accountId: accountId,
      categoryId: categoryId,
      startDate: startDate,
      frequency: frequency,
    );
    await database.materializeDueRecurring(through: currentTime);
    await reload();
  }

  Future<void> updateRecurring({
    required RecurringTemplate template,
    required String kind,
    required String name,
    required Money amount,
    required String accountId,
    String? categoryId,
    required DateTime nextDueDate,
    required String frequency,
  }) async {
    await database.updateRecurringTemplate(
      id: template.id,
      kind: kind,
      name: name,
      amountMinor: amount.minor,
      accountId: accountId,
      categoryId: categoryId,
      nextDueDate: nextDueDate,
      frequency: frequency,
    );
    await database.materializeDueRecurring(through: currentTime);
    await reload();
  }

  Future<void> setRecurringPaused(
    RecurringTemplate template,
    bool paused,
  ) async {
    await database.setRecurringStatus(
      template.id,
      paused ? 'paused' : 'active',
    );
    await reload();
  }

  Future<void> deleteRecurring(RecurringTemplate template) async {
    await database.softDeleteRecurringTemplate(template.id);
    await reload();
  }

  Future<void> confirmPendingEntry(String id) async {
    await database.updateEntryStatus(id, 'cleared');
    await reload();
  }

  Future<void> skipPendingEntry(String id) async {
    await database.updateEntryStatus(id, 'skipped');
    await reload();
  }

  Future<void> addLoan({
    required String name,
    required String lender,
    required Money principal,
    required Money outstanding,
    required DateTime startDate,
    required double annualRatePercent,
    required int months,
    required Money emi,
    required int dueDay,
    required String interestMethod,
    required Money fees,
    String? notes,
  }) async {
    await database.addLoan(
      name: name,
      lender: lender,
      principalMinor: principal.minor,
      outstandingMinor: outstanding.minor,
      startDate: startDate,
      annualRatePercent: annualRatePercent,
      months: months,
      emiMinor: emi.minor,
      dueDay: dueDay,
      interestMethod: interestMethod,
      feesMinor: fees.minor,
      notes: notes,
    );
    await reload();
  }

  Future<void> recordLoanPayment({
    required Loan loan,
    required Money payment,
    required String accountId,
    required DateTime paidAt,
    Money? interest,
  }) async {
    await database.recordLoanPayment(
      loanId: loan.id,
      paidAt: paidAt,
      amountMinor: payment.minor,
      accountId: accountId,
      description: 'EMI — ${loan.name}',
      interestMinor: interest?.minor,
      asOf: currentTime,
    );
    await reload();
  }

  Future<void> deleteEntry(String id) async {
    await database.softDeleteEntry(id);
    await reload();
  }

  String accountName(String id) =>
      accounts.where((account) => account.id == id).firstOrNull?.name ??
      'Archived account';

  String categoryName(String? id) =>
      allCategories.where((category) => category.id == id).firstOrNull?.name ??
      'Uncategorised';

  /// Choices for a form, keeping [selectedId] available even if it is hidden.
  List<Category> categoryChoices(String kind, {String? selectedId}) => [
    for (final category in allCategories)
      if (category.kind == kind &&
          (!category.hidden || category.id == selectedId))
        category,
  ];

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await database.setSetting(ReminderSettings.settingKey, settings.encode());
    await reload();
  }

  Future<void> saveCategory({
    String? id,
    required String kind,
    required String name,
  }) async {
    await database.saveCategory(id: id, kind: kind, name: name);
    await reload();
  }

  Future<void> setCategoryHidden(String id, bool hidden) async {
    await database.setCategoryHidden(id, hidden);
    await reload();
  }

  Future<void> closeDatabase() => _databaseClosing ??= _closeDatabase();

  Future<void> _closeDatabase() async {
    _databaseClosed = true;
    _reloadRequested++;
    _calendarTimer?.cancel();
    _calendarTimer = null;
    _calendarEnabled = false;
    _snapshot = null;
    _snapshotAsOf = null;
    loading = false;
    hasLoaded = false;
    error = null;
    final readsDrained = _reads.close();
    accounts = const [];
    categories = const [];
    allCategories = const [];
    recurring = const [];
    loans = const [];
    planning = const [];
    try {
      await Future.wait(
        _sessionClosers.toList().map((close) => Future<void>.sync(close)),
      );
    } finally {
      _sessionClosers.clear();
      await _initializing;
      await _reloading;
      await readsDrained;
      await database.close();
    }
  }

  @override
  void dispose() {
    if (!_databaseClosed) {
      unawaited(closeDatabase());
    }
    super.dispose();
  }
}
