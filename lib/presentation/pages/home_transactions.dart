import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/app_controller.dart';
import '../../application/latest_ledger_request.dart';
import '../../data/ledger_read_models.dart';
import '../../core/money.dart';
import '../../data/database.dart';
import '../app.dart';
import '../dialogs.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.controller,
    this.onViewTransactions,
    this.onViewAccounts,
  });
  final AppController controller;
  final VoidCallback? onViewTransactions;
  final VoidCallback? onViewAccounts;

  @override
  Widget build(BuildContext context) {
    final facts = controller.facts;
    final now = controller.currentTime;
    final month = DateFormat('MMMM yyyy').format(now);
    final home = controller.snapshot?.home;
    final pendingCount = home?.pendingEntries ?? 0;
    final compactEmptyDashboard =
        controller.accounts.isEmpty && (home?.totalEntries ?? 0) == 0;
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final heading = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DateFormat('EEEE, d MMMM yyyy').format(now),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your ledger at a glance',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              );
              if (constraints.maxWidth < 600 ||
                  MediaQuery.textScalerOf(context).scale(14) > 21) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 12),
                    const _PrivacyBadge(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 16),
                  const _PrivacyBadge(),
                ],
              );
            },
          ),
          if (pendingCount > 0) ...[
            const SizedBox(height: 14),
            Material(
              color: mint,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: forest,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        pendingCount == 1
                            ? '1 recurring entry is waiting for confirmation.'
                            : '$pendingCount recurring entries are waiting for confirmation.',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: onViewTransactions,
                      child: const Text('Review'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final balance = _BalanceAnchor(
                controller: controller,
                balanceMinor: facts.combinedBalanceMinor,
                compact: compactEmptyDashboard,
              );
              final expense = _MetricDrawer(
                label: 'Expenses',
                value: Money(facts.expensesThisMonthMinor).format(),
                note: month,
                icon: Icons.north_east_rounded,
                color: clay,
                compact: compactEmptyDashboard,
              );
              final difference = _MetricDrawer(
                label: 'Difference',
                value: Money(facts.differenceMinor).format(),
                note: 'Income − expenses',
                icon: Icons.compare_arrows_rounded,
                color: facts.differenceMinor < 0 ? clay : forest,
                compact: compactEmptyDashboard,
              );
              final metrics = Column(
                children: [
                  _MetricDrawer(
                    label: 'Income',
                    value: Money(facts.incomeThisMonthMinor).format(),
                    note: month,
                    icon: Icons.south_west_rounded,
                    color: forest,
                    large: true,
                    compact: compactEmptyDashboard,
                  ),
                  SizedBox(height: compactEmptyDashboard ? 10 : 12),
                  if (constraints.maxWidth < 560 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21) ...[
                    expense,
                    const SizedBox(height: 12),
                    difference,
                  ] else
                    Row(
                      children: [
                        Expanded(child: expense),
                        const SizedBox(width: 12),
                        Expanded(child: difference),
                      ],
                    ),
                ],
              );
              if (constraints.maxWidth < 920 ||
                  MediaQuery.textScalerOf(context).scale(14) > 21) {
                return Column(
                  children: [balance, const SizedBox(height: 14), metrics],
                );
              }
              return SizedBox(
                height: compactEmptyDashboard ? 206 : 336,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 4, child: balance),
                    const SizedBox(width: 14),
                    Expanded(flex: 5, child: metrics),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final recent = SectionCard(
                title: 'Recent transactions',
                eyebrow: 'Ledger',
                trailing: TextButton(
                  onPressed: onViewTransactions,
                  child: const Text('View all'),
                ),
                child: (home?.totalEntries ?? 0) == 0
                    ? const EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No transactions yet',
                        message:
                            'Add income, an expense, or a transfer to begin.',
                        compact: true,
                      )
                    : Column(
                        children: [
                          const _TransactionHeader(),
                          const Divider(),
                          for (final entry in home!.recent)
                            EntryTile(
                              entry: entry,
                              controller: controller,
                              compact: true,
                            ),
                        ],
                      ),
              );
              final balances = SectionCard(
                title: 'Account balances',
                eyebrow: 'Accounts',
                trailing: TextButton(
                  onPressed: onViewAccounts,
                  child: const Text('View all'),
                ),
                child: controller.accounts.isEmpty
                    ? const EmptyState(
                        icon: Icons.wallet_outlined,
                        title: 'No accounts',
                        message:
                            'Create an account before recording transactions.',
                        compact: true,
                      )
                    : Column(
                        children: [
                          for (final account in controller.accounts.take(7))
                            _AccountBalanceRow(
                              name: account.name,
                              type: titleCase(account.type),
                              icon: accountIcon(account.type),
                              value: Money(
                                facts.accountBalances[account.id] ?? 0,
                              ).format(currency: account.currency),
                            ),
                        ],
                      ),
              );
              if (constraints.maxWidth < 820) {
                return Column(
                  children: [recent, const SizedBox(height: 18), balances],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: recent),
                  const SizedBox(width: 18),
                  Expanded(flex: 2, child: balances),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PrivacyBadge extends StatelessWidget {
  const _PrivacyBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFE6EBDD),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xFFC7D0BD)),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.shield_outlined, size: 16, color: forest),
        SizedBox(width: 7),
        Text(
          'Private on this device',
          style: TextStyle(
            color: forest,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _BalanceAnchor extends StatelessWidget {
  const _BalanceAnchor({
    required this.controller,
    required this.balanceMinor,
    this.compact = false,
  });
  final AppController controller;
  final int balanceMinor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const markerColors = [
      Color(0xFF73A96F),
      Color(0xFFA8BA8C),
      Color(0xFFD7B557),
      Color(0xFFC17643),
      Color(0xFFB9553F),
    ];
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 206 : 316),
      padding: EdgeInsets.all(compact ? 20 : 24),
      decoration: BoxDecoration(
        color: forestDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF355F50)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D1A211D),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              LedgerEyebrow('Combined balance', color: Color(0xFFD8C28E)),
              Spacer(),
              Icon(Icons.lock_outline, color: Color(0xFFD8C28E), size: 19),
            ],
          ),
          SizedBox(height: compact ? 9 : 14),
          Semantics(
            label: 'Combined balance ${Money(balanceMinor).format()}',
            child: ExcludeSemantics(
              child: Text(
                Money(balanceMinor).format(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: parchment,
                  fontSize: compact ? 31 : 35,
                  letterSpacing: -.8,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 3 : 5),
          Text(
            'Across ${controller.accounts.where((item) => item.included).length} included accounts',
            style: const TextStyle(color: Color(0xFFB9CAC3), fontSize: 12),
          ),
          SizedBox(height: compact ? 10 : 20),
          const Divider(color: Color(0xFF44685B)),
          SizedBox(height: compact ? 8 : 14),
          const Text(
            'Account distribution',
            style: TextStyle(
              color: Color(0xFFE1E9E5),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          if (controller.accounts.isEmpty)
            const Text(
              'Add an account to begin your private ledger.',
              style: TextStyle(color: Color(0xFFB9CAC3), fontSize: 12),
            )
          else
            for (final indexed in controller.accounts.take(5).indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: markerColors[indexed.$1 % markerColors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        indexed.$2.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFDCE5E1),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      Money(
                        controller.facts.accountBalances[indexed.$2.id] ?? 0,
                      ).format(currency: indexed.$2.currency),
                      style: const TextStyle(
                        color: parchment,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _MetricDrawer extends StatelessWidget {
  const _MetricDrawer({
    required this.label,
    required this.value,
    required this.note,
    required this.icon,
    required this.color,
    this.large = false,
    this.compact = false,
  });
  final String label;
  final String value;
  final String note;
  final IconData icon;
  final Color color;
  final bool large;
  final bool compact;

  @override
  Widget build(BuildContext context) => Card(
    child: Container(
      constraints: BoxConstraints(
        minHeight: compact ? 97 : (large ? 150 : 152),
      ),
      padding: EdgeInsets.all(compact ? 11 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerIcon(
            icon,
            foreground: color,
            background: color.withValues(alpha: .1),
          ),
          SizedBox(width: compact ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: compact ? 6 : 10),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: compact ? (large ? 25 : 22) : (large ? 29 : 23),
                    height: 1.12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.45,
                  ),
                ),
                SizedBox(height: compact ? 4 : 8),
                Text(note, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: muted),
        ],
      ),
    ),
  );
}

class _TransactionHeader extends StatelessWidget {
  const _TransactionHeader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Row(
      children: [
        SizedBox(width: 42),
        Expanded(flex: 4, child: Text('Description')),
        Expanded(flex: 3, child: Text('Account')),
        SizedBox(width: 112, child: Text('Amount', textAlign: TextAlign.end)),
      ],
    ),
  );
}

class _AccountBalanceRow extends StatelessWidget {
  const _AccountBalanceRow({
    required this.name,
    required this.type,
    required this.icon,
    required this.value,
  });
  final String name;
  final String type;
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFFE7E0D3))),
    ),
    child: Row(
      children: [
        LedgerIcon(icon, size: 38),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(type, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}

class FactCard extends StatelessWidget {
  const FactCard({
    super.key,
    required this.label,
    required this.value,
    required this.note,
    required this.icon,
    this.emphasized = false,
  });
  final String label;
  final String value;
  final String note;
  final IconData icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 286,
    height: MediaQuery.textScalerOf(context).scale(14) > 21 ? null : 142,
    child: Card(
      color: emphasized ? forestDeep : parchment,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                LedgerIcon(
                  icon,
                  size: 34,
                  foreground: emphasized ? const Color(0xFFD8C28E) : forest,
                  background: emphasized ? const Color(0xFF244C3E) : mint,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: emphasized ? const Color(0xFFDCE5E1) : muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (MediaQuery.textScalerOf(context).scale(14) > 21)
              const SizedBox(height: 12)
            else
              const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: emphasized ? parchment : ink,
                fontSize: 23,
                fontWeight: FontWeight.w700,
                letterSpacing: -.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: TextStyle(
                color: emphasized ? const Color(0xFFB9CAC3) : muted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key, required this.controller});
  final AppController controller;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String query = '';
  String kind = 'all';
  int page = 0;
  static const pageSize = 50;
  final request = LatestLedgerRequest<EntryPage>();
  Timer? _debounce;
  int _generation = -1;
  int _startedGeneration = -1;

  @override
  void initState() {
    super.initState();
    request.addListener(_changed);
    widget.controller.addListener(_controllerChanged);
    _generation = widget.controller.generation;
    unawaited(fetchPage());
  }

  @override
  void didUpdateWidget(covariant TransactionsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller.removeListener(_controllerChanged);
      widget.controller.addListener(_controllerChanged);
      _debounce?.cancel();
      page = 0;
      _generation = widget.controller.generation;
      _startedGeneration = -1;
      request.invalidate(clearValue: true);
      unawaited(fetchPage());
    }
  }

  void _changed() {
    if (!mounted) return;
    final value = request.value;
    if (!request.loading && value != null) page = value.page;
    setState(() {});
  }

  void _controllerChanged() {
    if (!mounted) return;
    final controller = widget.controller;
    if (_generation != controller.generation) {
      _generation = controller.generation;
      request.invalidate(clearValue: true);
    }
    if (!controller.loading &&
        _startedGeneration != _generation &&
        !(_debounce?.isActive ?? false)) {
      unawaited(fetchPage());
    }
  }

  Future<void> fetchPage() async {
    if (!mounted || widget.controller.loading) return;
    final controller = widget.controller;
    final generation = controller.generation;
    final requestedQuery = query, requestedKind = kind;
    final requestedPage = page;
    _startedGeneration = generation;
    await request.load(
      () => controller.readLedger(
        (reader) => reader.entriesPage(
          query: requestedQuery,
          kind: requestedKind,
          page: requestedPage,
          generation: generation,
        ),
      ),
    );
  }

  void _searchChanged(String value) {
    query = value;
    page = 0;
    request.invalidate(clearValue: true);
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 200),
      () => unawaited(fetchPage()),
    );
  }

  void _typeChanged(String? value) {
    kind = value ?? 'all';
    page = 0;
    _debounce?.cancel();
    request.invalidate(clearValue: true);
    unawaited(fetchPage());
  }

  void _goTo(int value) {
    page = value;
    unawaited(fetchPage());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_controllerChanged);
    request.removeListener(_changed);
    request.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = request.value;
    final matched = result?.matchedCount ?? 0;
    final pageCount = (matched + pageSize - 1) ~/ pageSize;
    final currentPage = result?.page ?? 0;
    final busy =
        request.loading ||
        widget.controller.loading ||
        (result == null && request.error == null);
    final visible = result?.rows ?? const <LedgerEntry>[];
    return PageBody(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final search = TextField(
                onChanged: _searchChanged,
                decoration: const InputDecoration(
                  hintText: 'Search descriptions, accounts, categories',
                  prefixIcon: Icon(Icons.search),
                ),
              );
              final add = FilledButton.icon(
                onPressed: () =>
                    showTransactionDialog(context, widget.controller),
                icon: const Icon(Icons.add, size: 19),
                label: const Text('Add entry'),
              );
              final filter = DropdownButton<String>(
                value: kind,
                onChanged: _typeChanged,
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All types')),
                  DropdownMenuItem(value: 'income', child: Text('Income')),
                  DropdownMenuItem(value: 'expense', child: Text('Expenses')),
                  DropdownMenuItem(value: 'transfer', child: Text('Transfers')),
                ],
              );
              if (constraints.maxWidth < 720) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    search,
                    const SizedBox(height: 10),
                    if (constraints.maxWidth < 400 ||
                        MediaQuery.textScalerOf(context).scale(14) > 21) ...[
                      filter,
                      const SizedBox(height: 10),
                      add,
                    ] else
                      Row(
                        children: [
                          Expanded(child: filter),
                          add,
                        ],
                      ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: search),
                  const SizedBox(width: 12),
                  add,
                  const SizedBox(width: 12),
                  filter,
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          SectionCard(
            title: 'Ledger',
            trailing: Text(
              busy
                  ? 'Loading…'
                  : request.error != null
                  ? 'Unavailable'
                  : matched == 1
                  ? '1 entry'
                  : '$matched entries',
              style: const TextStyle(color: muted),
            ),
            child: request.error != null
                ? EmptyState(
                    icon: Icons.error_outline,
                    title: 'Transactions could not be loaded',
                    message: 'Try again to load your ledger.',
                    action: FilledButton(
                      onPressed: fetchPage,
                      child: const Text('Try again'),
                    ),
                  )
                : busy && result == null
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : visible.isEmpty
                ? EmptyState(
                    icon: Icons.manage_search,
                    title: (result?.totalCount ?? 0) == 0
                        ? 'Your ledger is empty'
                        : 'No matching entries',
                    message: (result?.totalCount ?? 0) == 0
                        ? 'Use “Add entry” to record the first transaction.'
                        : 'Change the search or type filter.',
                  )
                : Column(
                    children: [
                      if (pageCount > 1)
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          children: [
                            IconButton(
                              tooltip: 'Previous transaction page',
                              onPressed: busy || currentPage == 0
                                  ? null
                                  : () => _goTo(currentPage - 1),
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text('Page ${currentPage + 1} of $pageCount'),
                            IconButton(
                              tooltip: 'Next transaction page',
                              onPressed: busy || currentPage + 1 >= pageCount
                                  ? null
                                  : () => _goTo(currentPage + 1),
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      if (busy) const LinearProgressIndicator(),
                      for (final entry in visible)
                        EntryTile(
                          entry: entry,
                          controller: widget.controller,
                          showDelete: true,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.controller,
    this.showDelete = false,
    this.compact = false,
  });
  final LedgerEntry entry;
  final AppController controller;
  final bool showDelete;
  final bool compact;

  Color get tone => switch (entry.kind) {
    'income' => forest,
    'expense' => expenseColor,
    _ => transferColor,
  };

  IconData get glyph => switch (entry.kind) {
    'income' => Icons.south_west_rounded,
    'expense' => Icons.north_east_rounded,
    _ => Icons.swap_horiz_rounded,
  };

  Future<void> delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this transaction?'),
        content: const Text(
          'It will leave the ledger and remain as a deletion tombstone for future device sync.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteEntry(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = entry.destinationAccountId;
    final title = entry.description.isEmpty
        ? titleCase(entry.kind)
        : entry.description;
    final category = entry.kind == 'transfer' && destination != null
        ? controller.accountName(destination)
        : controller.categoryName(entry.categoryId);
    final pending = entry.status == 'pending';
    final skipped = entry.status == 'skipped';
    final status = pending
        ? 'Pending confirmation  •  '
        : skipped
        ? 'Skipped  •  '
        : '';
    final subtitle =
        '$status${DateFormat('d MMM yyyy').format(entry.occurredAt)}  •  '
        '${controller.accountName(entry.accountId)}  •  $category';

    if (compact) {
      return Container(
        constraints: const BoxConstraints(minHeight: 53),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE7E0D3))),
        ),
        child: Row(
          children: [
            LedgerIcon(
              glyph,
              foreground: tone,
              background: tone.withValues(alpha: .09),
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: skipped ? muted : null,
                      decoration: skipped ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    '${pending
                        ? 'Pending · '
                        : skipped
                        ? 'Skipped · '
                        : ''}'
                    '${DateFormat('d MMM yyyy').format(entry.occurredAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                controller.accountName(entry.accountId),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: muted),
              ),
            ),
            SizedBox(
              width: 112,
              child: Text(
                Money(entry.amountMinor).format(),
                maxLines: 1,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: skipped ? muted : tone,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListTile(
      leading: LedgerIcon(
        glyph,
        foreground: tone,
        background: tone.withValues(alpha: .09),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: skipped ? muted : null,
          decoration: skipped ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Money(entry.amountMinor).format(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: skipped ? muted : tone,
            ),
          ),
          if (pending) ...[
            const SizedBox(width: 10),
            TextButton(
              onPressed: () => controller.skipPendingEntry(entry.id),
              child: const Text('Skip'),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: () => controller.confirmPendingEntry(entry.id),
              child: Text(entry.kind == 'income' ? 'Received' : 'Paid'),
            ),
          ],
          if (showDelete) ...[
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Edit transaction',
              onPressed: () =>
                  showTransactionDialog(context, controller, entry: entry),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
          if (showDelete && !pending) ...[
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Delete transaction',
              onPressed: () => delete(context),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
    );
  }
}

IconData accountIcon(String type) => switch (type) {
  'cash' => Icons.payments_outlined,
  'credit_card' => Icons.credit_card,
  'wallet' => Icons.account_balance_wallet_outlined,
  'investment' => Icons.trending_up,
  _ => Icons.account_balance_outlined,
};

String titleCase(String value) => value
    .split('_')
    .map(
      (word) => word.isEmpty
          ? word
          : word.substring(0, 1).toUpperCase() + word.substring(1),
    )
    .join(' ');
