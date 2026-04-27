import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/NavBar.dart';
import 'package:moyasar/moyasar.dart';
import '../../services/user_service.dart';
import '../../models/app_models.dart';
import '../../l10n/app_localizations.dart';
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Wallet',
      home: MyWalletPage(),
    );
  }
}

class MyWalletPage extends StatefulWidget {
  @override
  _MyWalletPageState createState() => _MyWalletPageState();
}

class _MyWalletPageState extends State<MyWalletPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  WalletBalance? _walletBalance;
  List<Transaction> _transactions = [];
  List<Map<String, dynamic>> _pendingOrders = [];
  List<Map<String, dynamic>> _withdrawalHistory = [];

  // Deposit (Add Funds) state
  bool _creatingDepositSession = false;
  Map<String, dynamic>? _depositSession;
  PaymentConfig? _depositPaymentConfig;
  final TextEditingController _depositAmountController = TextEditingController();
  BuildContext? _depositSheetContext;

  // Withdrawal state (bank details only at withdrawal — matches web/backend)
  final TextEditingController _withdrawAmountController = TextEditingController();
  final TextEditingController _withdrawBankNameController = TextEditingController();
  final TextEditingController _withdrawAccountHolderController = TextEditingController();
  final TextEditingController _withdrawAccountNumberController = TextEditingController();
  final TextEditingController _withdrawIbanController = TextEditingController();
  final TextEditingController _withdrawSwiftController = TextEditingController();
  final TextEditingController _withdrawNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  @override
  void dispose() {
    _depositAmountController.dispose();
    _withdrawAmountController.dispose();
    _withdrawBankNameController.dispose();
    _withdrawAccountHolderController.dispose();
    _withdrawAccountNumberController.dispose();
    _withdrawIbanController.dispose();
    _withdrawSwiftController.dispose();
    _withdrawNotesController.dispose();
    super.dispose();
  }

  Future<void> _loadWalletData() async {
    try {
      setState(() => _isLoading = true);
      
      final userService = Provider.of<UserService>(context, listen: false);
      
      // Load wallet balance and transactions
      final walletData = await userService.getWallet();
      
      if (walletData['balance'] is WalletBalance) {
        _walletBalance = walletData['balance'];
      } else {
        _walletBalance = null;
      }
      
      if (walletData['transactions'] is List) {
        _transactions = List<Transaction>.from(walletData['transactions']);
      } else {
        _transactions = [];
      }

      _pendingOrders = (walletData['pending_orders'] as List?)
              ?.whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList() ??
          [];
      _withdrawalHistory = (walletData['withdrawal_history'] as List?)
              ?.whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList() ??
          [];
      
    } catch (e) {
      print('Error loading wallet data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.failedToLoadWalletData}: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      
      // Set default values on error
      _walletBalance = null;
      _transactions = [];
      _pendingOrders = [];
      _withdrawalHistory = [];
      
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _requestWithdrawal(
    double amount,
    Map<String, dynamic> accountInfo, {
    String? description,
  }) async {
    try {
      final userService = Provider.of<UserService>(context, listen: false);
      await userService.requestWithdrawal(
        amount: amount,
        accountInfo: accountInfo,
        description: description,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.withdrawalRequestSubmitted)),
      );
      
      await _loadWalletData(); // Reload wallet data
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToRequestWithdrawal}: $e')),
      );
    }
  }

  Future<void> _startDeposit() async {
    final userService = Provider.of<UserService>(context, listen: false);

    final amount = double.tryParse(_depositAmountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseEnterValidAmount)),
      );
      return;
    }

    setState(() {
      _creatingDepositSession = true;
      _depositSession = null;
      _depositPaymentConfig = null;
    });

    try {
      final session = await userService.createWalletDepositSession(
        amount: amount,
        description: AppLocalizations.of(context)!.walletDeposit,
      );

      final publishableKey =
          (session['publishable_key']?.toString().trim().isNotEmpty ?? false)
              ? session['publishable_key'].toString().trim()
              : 'pk_test_PtXX7r1XnRAQnV5uFNQMqReydsEQ2Xj4VahYnAyB';
      final amountHalala = (session['amount_halala'] is num)
          ? (session['amount_halala'] as num).toInt()
          : int.tryParse(session['amount_halala']?.toString() ?? '') ?? 0;
      final sessionId = session['session_id']?.toString();

      if (sessionId == null || sessionId.isEmpty || amountHalala <= 0) {
        throw Exception('Invalid deposit session from backend');
      }

      setState(() {
        _depositSession = session;
        _depositPaymentConfig = PaymentConfig(
          publishableApiKey: publishableKey,
          amount: amountHalala,
          description: session['description']?.toString() ?? AppLocalizations.of(context)!.walletDeposit,
          metadata: {
            'session_id': sessionId,
            'source': 'mobile_app',
          },
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.failedToStartDeposit}: $e')),
      );
    } finally {
      setState(() {
        _creatingDepositSession = false;
      });
    }
  }

  Future<void> _onDepositPaymentResult(dynamic result) async {
    if (result is! PaymentResponse) return;
    if (_depositSession == null) return;

    final userService = Provider.of<UserService>(context, listen: false);
    final sessionId = _depositSession?['session_id']?.toString();
    if (sessionId == null || sessionId.isEmpty) return;

    if (result.status == PaymentStatus.paid) {
      try {
        await userService.processWalletDepositCallback(
          sessionId: sessionId,
          paymentId: result.id,
          status: 'paid',
        );

        if (!mounted) return;

        // Close the payment modal (bottom sheet) before showing success message.
        _closeDepositSheetIfOpen();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.depositSuccessful),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );

        setState(() {
          _depositSession = null;
          _depositPaymentConfig = null;
          _depositAmountController.clear();
        });

        await _loadWalletData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.depositVerificationFailed}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } else if (result.status == PaymentStatus.failed) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.depositPaymentFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _closeDepositSheetIfOpen() {
    final sheetContext = _depositSheetContext;
    if (sheetContext == null) return;
    if (Navigator.of(sheetContext).canPop()) {
      Navigator.of(sheetContext).pop();
    }
    _depositSheetContext = null;
  }

  Future<bool?> showConfirmationDialog({
    required BuildContext context,
    String? title,
    String? message,
    String? cancelText,
    String? confirmText,
    IconData icon = Icons.check,
    Color? iconColor,
    Color? confirmButtonColor,
  }) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final dialogTitle = title ?? loc.confirmation;
    final dialogMessage = message ?? loc.submitProfitRequestMessage;
    final cancel = cancelText ?? loc.cancel;
    final confirm = confirmText ?? loc.submitRequest;
    final iconC = iconColor ?? theme.colorScheme.primary;
    final confirmColor = confirmButtonColor ?? theme.colorScheme.primary;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            color: theme.scaffoldBackgroundColor,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: iconC,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: theme.colorScheme.onPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  dialogTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  dialogMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.iconTheme.color,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          backgroundColor: theme.dividerColor.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          cancel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: confirmColor,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          confirm,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer:  NavBar(currentRoute: 'wallet'),
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          loc.myWallet,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.iconTheme.color,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading 
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                ),
                SizedBox(height: 16),
                Text(
                  loc.loadingWalletData,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.iconTheme.color,
                  ),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadWalletData,
            color: theme.colorScheme.primary,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
          children: [

            Container(
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: theme.dividerColor.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  SizedBox(height: 20),

                  _buildWalletIllustration(),

                  SizedBox(height: 20),

                  _buildProfitSection(),
                  Container(
                    width: 300,
                    height: 1,
                    color: theme.dividerColor,
                  ),
                  SizedBox(height: 10),

                  _buildStatisticsSection(),
                  Container(
                    width: 300,
                    height: 1,
                    color: theme.dividerColor,
                  ),
                  SizedBox(height: 20),

                  _buildWalletActionButtons(),

                  const SizedBox(height: 20),
                  _buildTransactionsSection(),

                  SizedBox(height: 40),
                ],
              ),
            ),

          ],
            ),
          ),
      ),
    );
  }

  Widget _buildWalletIllustration() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final grey = isDark ? Colors.grey.shade600 : Colors.grey.shade600;
    final greyLight = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final surface = theme.cardColor;
    return Container(
      width: 280,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 200,
            height: 140,
            decoration: BoxDecoration(
              color: grey,
              borderRadius: BorderRadius.circular(70),
            ),
          ),
          Positioned(
            left: 60,
            child: Container(
              width: 80,
              height: 140,
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark ? Colors.grey.shade800 : Colors.black87,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: greyLight, width: 2),
              ),
              child: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Positioned(
            right: 50,
            bottom: 60,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: 70,
                height: 45,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        width: 20,
                        height: 15,
                        decoration: BoxDecoration(
                          color: greyLight,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      right: 8,
                      child: Column(
                        children: [
                          Container(
                            height: 2,
                            color: greyLight,
                          ),
                          SizedBox(height: 2),
                          Container(
                            height: 2,
                            color: greyLight,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildFloatingCoin(-40, -30, 25),
          _buildFloatingCoin(80, -40, 30),
          _buildFloatingCoin(100, 20, 20),
          Positioned(
            right: 40,
            bottom: 10,
            child: Column(
              children: [
                _buildCoin(16, Colors.orange[300]!),
                Transform.translate(
                  offset: Offset(0, -4),
                  child: _buildCoin(16, Colors.orange[400]!),
                ),
                Transform.translate(
                  offset: Offset(0, -8),
                  child: _buildCoin(16, Colors.orange[500]!),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            bottom: 20,
            child: Transform.rotate(
              angle: -0.3,
              child: Container(
                width: 30,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.green[300],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                    bottomLeft: Radius.circular(15),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 35,
            bottom: 30,
            child: Transform.rotate(
              angle: 0.2,
              child: Container(
                width: 25,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green[400],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCoin(double x, double y, double size) {
    return Positioned(
      left: 140 + x,
      top: 100 + y,
      child: _buildCoin(size, Colors.orange[400]!),
    );
  }

  Widget _buildCoin(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.orange[600]!, width: 1),
      ),
      child: Center(
        child: Text(
          '\$',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildProfitSection() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24),
      padding: EdgeInsets.all(18),
      child: Column(
        children: [
          Text(
            loc.yourProfit,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _walletBalance?.available.toStringAsFixed(0) ?? '0',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(width: 8),
              Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  _walletBalance?.currency ?? 'SAR',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24),
      padding: EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  loc.numberOfOrders,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  (_pendingOrders.length).toString().padLeft(2, '0'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 80,
            color: theme.dividerColor,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  loc.numberReceived,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  (_withdrawalHistory.length).toString().padLeft(2, '0'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, {EdgeInsets margin = const EdgeInsets.symmetric(horizontal: 24)}) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: margin,
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () async {
          _openWithdrawDialog();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            loc.requestWithdraw,
            maxLines: 1,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletActionButtons() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 360;

        final addFundsButton = SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: _openDepositDialog,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: theme.colorScheme.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                loc.addFunds,
                maxLines: 1,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );

        final withdrawButton = _buildSubmitButton(context, margin: EdgeInsets.zero);

        if (isNarrow) {
          return Column(
            children: [
              addFundsButton,
              const SizedBox(height: 12),
              withdrawButton,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: addFundsButton),
            const SizedBox(width: 12),
            Expanded(child: withdrawButton),
          ],
        );
      },
    );
  }

  Widget _buildTransactionsSection() {
    if (_transactions.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.dividerColor.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.transactions,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ..._transactions.take(10).map((t) {
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                t.description.isNotEmpty ? t.description : t.type,
                style: theme.textTheme.bodyMedium,
              ),
              subtitle: Text(
                t.createdAt.toLocal().toString(),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.iconTheme.color),
              ),
              trailing: Text(
                '${t.amount.toStringAsFixed(2)} SAR',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openDepositDialog() {
    setState(() {
      _depositSession = null;
      _depositPaymentConfig = null;
    });
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      builder: (context) {
        _depositSheetContext = context;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.addFunds,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _depositAmountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: loc.amountSar,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _creatingDepositSession ? null : () async {
                        await _startDeposit();
                        setLocalState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                      child: _creatingDepositSession
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(loc.continueToPayment),
                    ),
                  ),
                  if (_depositPaymentConfig != null) ...[
                    const SizedBox(height: 12),
                    CreditCard(
                      config: _depositPaymentConfig!,
                      onPaymentResult: _onDepositPaymentResult,
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              );
            },
          ),
        );
      },
    ).whenComplete(() {
      _depositSheetContext = null;
    });
  }

  void _openWithdrawDialog() {
    _withdrawAmountController.clear();
    _withdrawBankNameController.clear();
    _withdrawAccountHolderController.clear();
    _withdrawAccountNumberController.clear();
    _withdrawIbanController.clear();
    _withdrawSwiftController.clear();
    _withdrawNotesController.clear();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.requestWithdrawal,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  loc.bankAccountDetails,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawAmountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: loc.amountSar,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawBankNameController,
                  decoration: InputDecoration(
                    labelText: loc.bankName,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawAccountHolderController,
                  decoration: InputDecoration(
                    labelText: loc.accountHolderName,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawAccountNumberController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: loc.accountNumber,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawIbanController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: loc.ibanNumber,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawSwiftController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: loc.swiftCodeLabel,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _withdrawNotesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: loc.descriptionOptional,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final amount = double.tryParse(_withdrawAmountController.text.trim());
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.pleaseEnterValidAmount)),
                        );
                        return;
                      }
                      final bankName = _withdrawBankNameController.text.trim();
                      if (bankName.isEmpty) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.bankName)),
                        );
                        return;
                      }
                      final holder = _withdrawAccountHolderController.text.trim();
                      if (holder.isEmpty) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.accountHolderName)),
                        );
                        return;
                      }
                      final acctNum = _withdrawAccountNumberController.text.trim();
                      if (acctNum.isEmpty) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.accountNumber)),
                        );
                        return;
                      }
                      final ibanRaw = _withdrawIbanController.text.replaceAll(RegExp(r'\s+'), '').toUpperCase();
                      if (ibanRaw.length < 15) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.ibanNumber)),
                        );
                        return;
                      }
                      final swift = _withdrawSwiftController.text.trim().toUpperCase();
                      if (swift.length < 8 || swift.length > 11) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(loc.swiftCodeLabel)),
                        );
                        return;
                      }

                      final accountInfo = <String, dynamic>{
                        'bank_name': bankName,
                        'account_holder_name': holder,
                        'account_number': acctNum,
                        'iban': ibanRaw,
                        'swift_code': swift,
                      };
                      final notes = _withdrawNotesController.text.trim();
                      if (notes.isNotEmpty) {
                        accountInfo['notes'] = notes;
                      }

                      Navigator.pop(sheetContext);
                      await _requestWithdrawal(
                        amount,
                        accountInfo,
                        description: 'Bank withdrawal — $bankName',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: Text(loc.submitRequestLabel),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}