import 'package:bytebudget/core/constants/routes.dart';
import 'package:bytebudget/core/utils/currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/transaction_type.dart';

import '../controllers/expense_controller.dart';
import '../widgets/app_page_header.dart';

class Expenses extends StatefulWidget {
  const Expenses({super.key});

  @override
  State<Expenses> createState() => _ExpensesState();
}

class _ExpensesState extends State<Expenses> {
  
  @override
  Widget build(BuildContext context) {
    final expenseController = context.watch<ExpenseController>();
    final items = expenseController.expenses;

    return Scaffold(
      backgroundColor: const Color(0xFF0E0A22),
      body: Stack(
        children: [
          const _HomeBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                children: [
                  const AppPageHeader(title: 'Expenses'),
                  const SizedBox(height: 14),
                  const _BalanceCard(),
                  const SizedBox(height: 14),
                  Expanded(
                    child: expenseController.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF8B6BFF),
                            ),
                          )
                        : items.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada data expense',
                              style: TextStyle(color: Color(0xFF8A93B8)),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 110),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _ExpenseTile(
                                icon: _logoToIcon(item.logo ?? 'wallet'),
                                title: item.title,
                                subtitle: _formatDate(item.date),
                                amount: _formatAmount(item.amount, item.type),
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.addExpenses,
                                    arguments: item,
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBackground extends StatelessWidget {
  const _HomeBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E2D67), Color(0xFF101944)],
            ),
          ),
        ),
        Positioned(
          top: 90,
          left: 80,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x558B6BFF), Color(0x008B6BFF)],
                stops: [0.15, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          top: 400,
          left: 80,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x338B6BFF), Color(0x008B6BFF)],
                stops: [0.25, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    final expenseController = context.watch<ExpenseController>();
    final items = expenseController.expenses;
    final totalSpending = items.fold<double>(0, (sum, item) {
      return sum + item.amount.abs();
    });
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB04BEA), Color(0xFF9442D6)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Balance',
                  style: TextStyle(
                    color: Color(0xFFDCCBFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  totalSpending.toStringAsFixed(0),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white, size: 22),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final VoidCallback onTap;

  const _ExpenseTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: const Color(0x33231849),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.black87, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF8A93B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: const Color(0x222D8BFF),
                border: Border.all(color: const Color(0x332D8BFF)),
              ),
              child: Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _logoToIcon(String logo) {
  switch (logo.toLowerCase()) {
    case 'apple':
      return Icons.apple;
    case 'nike':
      return Icons.checkroom_outlined;
    case 'uber':
      return Icons.directions_car_filled_outlined;
    case 'mcd':
    case 'mcdonalds':
      return Icons.fastfood;
    default:
      return Icons.account_balance_wallet_outlined;
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _formatAmount(double amount, TransactionType type) {
  final sign = type == TransactionType.income ? '+' : '-';
  return '$sign ${formatRupiah(amount.abs())}';
}
