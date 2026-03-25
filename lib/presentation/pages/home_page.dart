import 'package:bytebudget/core/constants/quotes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/routes.dart';
import '../../core/constants/transaction_type.dart';
import '../controllers/expense_controller.dart';
import '../controllers/wallet_controller.dart';
import '../widgets/app_page_header.dart';
import '../widgets/rotating_ring.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseController = context.watch<ExpenseController>();
    final walletController = context.watch<WalletController>();
    final items = expenseController.recentItems;
    final totalAvailableBalance = walletController.totalBalance;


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
                  const AppPageHeader(title: 'Home'),
                  const SizedBox(height: 14),
                  _BalanceRingSection(
                    totalAvailableBalance: totalAvailableBalance,
                  ),
                  const SizedBox(height: 14),
                  StreamBuilder<String>(
                    stream: quoteStream(),
                    initialData: quotes.first,
                    builder: (context, snapshot) {
                      final quote = snapshot.data ?? 'Stay focused';
                      return _TipCard(quote: quote);
                    },
                  ),
                  const SizedBox(height: 14),
                  _ExpensesHeader(
                    onSeeAll: () =>
                        Navigator.pushNamed(context, AppRoutes.expenses),
                  ),
                  const SizedBox(height: 6),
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
          left: 0,
          right: 0,
          bottom: -125,
          child: Image.asset(
            'assets/images/Subtract.png',
            width: MediaQuery.sizeOf(context).width,
            fit: BoxFit.fitWidth,
            alignment: Alignment.bottomCenter,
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

class _BalanceRingSection extends StatelessWidget {
  final double totalAvailableBalance;
  const _BalanceRingSection({
    required this.totalAvailableBalance,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color(0xAA0C445B),
                  Color(0x550C445B),
                  Color(0x000C445B),
                ],
                stops: [0.12, 0.55, 1.0],
              ),
            ),
          ),
          const RotatingRings(size: 236),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatRupiah(totalAvailableBalance),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Available balance',
                style: TextStyle(color: Color(0xFFA0AFD2), fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String quote;
  const _TipCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B1D61), Color(0xFF2D184E)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tip of the Day',
            style: const TextStyle(
              color: Color(0xFFCBD5F7),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  quote,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Colors.white24),
        ],
      ),
    );
  }
}

class _ExpensesHeader extends StatelessWidget {
  final VoidCallback onSeeAll;

  const _ExpensesHeader({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Expenses',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onSeeAll,
          child: const Text(
            'See all',
            style: TextStyle(
              color: Color(0xFF2D8BFF),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;

  const _ExpenseTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black12),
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
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.5,
            ),
          ),
        ],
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

String _formatAmount(double amounts, TransactionType type) {
  final absValue = amounts.abs().toStringAsFixed(0);
  final sign = type == TransactionType.income ? '+' : '-';
  return '$sign Rp$absValue';
}

String _formatRupiah(double value) {
  final isNegative = value < 0;
  final digits = value.abs().round().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return '${isNegative ? '- ' : ''}Rp $formatted';
}
