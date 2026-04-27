import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/trader_service.dart';
import '../../models/user_model.dart';
import '../../l10n/app_localizations.dart';

class TraderWallet extends StatefulWidget {
  const TraderWallet({Key? key}) : super(key: key);

  @override
  State<TraderWallet> createState() => _TraderWalletState();
}

class _TraderWalletState extends State<TraderWallet> {
  String _selectedPeriod = 'month';
  bool _isLoading = false;
  String? _error;
  Wallet? _wallet;
  final _withdrawAmountController = TextEditingController();
  bool _showWithdrawModal = false;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  @override
  void dispose() {
    _withdrawAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadWallet() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      final wallet = await traderService.getWallet(period: _selectedPeriod);
      setState(() {
        _wallet = wallet;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleWithdraw() async {
    final loc = AppLocalizations.of(context)!;
    final amount = double.tryParse(_withdrawAmountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.pleaseEnterValidAmount)),
      );
      return;
    }

    // TODO: Implement withdrawal API call
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.withdrawalRequestSubmitted)),
    );
    setState(() => _showWithdrawModal = false);
    _withdrawAmountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            SizedBox(height: 16),
            Text('${loc.error}: $_error', style: theme.textTheme.bodyLarge),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadWallet,
              child: Text(loc.retry),
            ),
          ],
        ),
      );
    }

    final available = _wallet?.availableBalance ?? _wallet?.balance ?? 0.0;
    final pending = _wallet?.pendingBalance ?? 0.0;
    final currency = _wallet?.currency ?? 'SAR';

    final periodLabels = {
      'week': loc.periodWeek,
      'month': loc.periodMonth,
      'quarter': loc.periodQuarter,
      'year': loc.periodYear,
    };

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.traderWallet,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        loc.manageEarningsWithdrawals,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.iconTheme.color?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    value: _selectedPeriod,
                    items: ['week', 'month', 'quarter', 'year']
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(periodLabels[p] ?? p),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedPeriod = value);
                        _loadWallet();
                      }
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Balance Cards
            Row(
              children: [
                Expanded(
                  child: _buildBalanceCard(
                    context,
                    loc.availableBalance,
                    available,
                    currency,
                    theme.colorScheme.primary,
                    Icons.account_balance_wallet,
                    onTap: () {
                      if (available >= 50) {
                        setState(() => _showWithdrawModal = true);
                      }
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildBalanceCard(
                    context,
                    loc.pendingBalance,
                    pending,
                    currency,
                    theme.colorScheme.tertiary,
                    Icons.pending,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Transactions
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.recentTransactions,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 16),
                  if (_wallet?.recentTransactions.isEmpty ?? true)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          loc.noTransactionsFound,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.iconTheme.color?.withOpacity(0.6),
                          ),
                        ),
                      ),
                    )
                  else
                    ...(_wallet!.recentTransactions.map((transaction) =>
                        _buildTransactionItem(context, transaction))),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: available >= 50
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _showWithdrawModal = true),
              backgroundColor: theme.colorScheme.primary,
              label: Text(loc.withdrawFunds),
              icon: Icon(Icons.account_balance_wallet),
            )
          : null,
    );
  }

  Widget _buildBalanceCard(
    BuildContext context,
    String title,
    double amount,
    String currency,
    Color color,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              '${amount.toStringAsFixed(2)} $currency',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction transaction) {
    final theme = Theme.of(context);
    final isCredit = transaction.type == 'sale' || transaction.type == 'credit';
    final amountColor = isCredit ? theme.colorScheme.primary : theme.colorScheme.tertiary;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: amountColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              color: amountColor,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _formatDate(transaction.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'}${transaction.amount.toStringAsFixed(2)} ${transaction.currency}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: amountColor,
                ),
              ),
              SizedBox(height: 4),
              Text(
                transaction.status.toUpperCase(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.iconTheme.color?.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
