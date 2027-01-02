import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../auth/auth_provider.dart';
import 'wallet_service.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletService _service = WalletService();
  final TextEditingController _amountCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _topUp() async {
    final amount = double.tryParse(
        _amountCtrl.text.trim().replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'amount_invalid'))),
      );
      return;
    }
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await _service.topUp(user.uid, amount);
      if (!mounted) return;
      Navigator.pop(context);
      _amountCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'top_up_success'))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'save_error'))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showTopUpDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'top_up')),
        content: TextField(
          controller: _amountCtrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr(ctx, 'top_up_amount'),
            suffixText: 'MAD',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr(ctx, 'cancel')),
          ),
          FilledButton(
            onPressed: _saving ? null : _topUp,
            child: Text(tr(ctx, 'top_up')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final auth = context.watch<AuthProvider>();
    final uid = auth.user?.uid;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.text),
          onPressed: () => context.pop(),
        ),
        title: Text(tr(context, 'wallet')),
      ),
      body: uid == null
          ? Center(child: Text(tr(context, 'login')))
          : StreamBuilder<WalletData>(
              stream: _service.walletStream(uid),
              builder: (context, snap) {
                final wallet = snap.data ??
                    const WalletData(balance: 0, transactions: []);
                return ListView(
                  padding: const EdgeInsets.all(defaultPadding),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(defaultPadding * 1.5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF7B61FF), Color(0xFF4F46E5)],
                        ),
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadius * 1.4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_wallet_rounded,
                                  color: Colors.white70),
                              const Spacer(),
                              const Icon(Icons.contactless_rounded,
                                  color: Colors.white54),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            tr(context, 'wallet_balance'),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${wallet.balance.toStringAsFixed(2)} MAD',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _showTopUpDialog,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: primaryColor,
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(tr(context, 'top_up')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding * 1.5),
                    if (wallet.transactions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            tr(context, 'no_transactions'),
                            style: TextStyle(color: palette.muted),
                          ),
                        ),
                      )
                    else
                      for (final tx in wallet.transactions)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius:
                                BorderRadius.circular(defaultBorderRadius),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: (tx.amount >= 0
                                          ? successColor
                                          : errorColor)
                                      .withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_rounded,
                                    color: successColor, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.label == 'topup'
                                          ? tr(context,
                                              'wallet_transaction_topup')
                                          : tx.label == 'order'
                                              ? tr(context,
                                                  'wallet_debit_order')
                                              : tx.label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13),
                                    ),
                                    if (tx.createdAt != null)
                                      Text(
                                        '${tx.createdAt!.day.toString().padLeft(2, '0')}/${tx.createdAt!.month.toString().padLeft(2, '0')}/${tx.createdAt!.year}',
                                        style: TextStyle(
                                            color: palette.muted,
                                            fontSize: 11),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                '${tx.amount >= 0 ? '+' : ''}${tx.amount.toStringAsFixed(2)} MAD',
                                style: TextStyle(
                                    color: tx.amount >= 0
                                        ? successColor
                                        : errorColor,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                  ],
                );
              },
            ),
    );
  }
}
