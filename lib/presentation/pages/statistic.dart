import 'package:bytebudget/core/constants/transaction_type.dart';
import 'package:bytebudget/presentation/controllers/expense_controller.dart';
import 'package:bytebudget/presentation/widgets/app_page_header.dart';
import 'package:bytebudget/presentation/widgets/background.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bytebudget/presentation/widgets/chart.dart';


class StatisticPage extends StatefulWidget {
  const StatisticPage({super.key});

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> {
  ExpenseTimeframe _selectedTimeframe = ExpenseTimeframe.oneWeek;

  @override
  Widget build(BuildContext context) {
    final expenseController = context.watch<ExpenseController>();
    final items = expenseController.expenses;
    final totalSpending = items.fold<double>(0, (sum, item) {
      return sum + item.amount.abs();
    });
    final Widget transactionsContent;
    if (expenseController.isLoading) {
      transactionsContent = const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF8B6BFF)),
        ),
      );
    } else if (items.isEmpty) {
      transactionsContent = const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'Belum ada data expense',
          style: TextStyle(color: Color(0xFF8A93B8)),
        ),
      );
    } else {
      transactionsContent = ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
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
      );
    }

    return Stack(
      children: [
        HomeBackground(showSubtractImage: false),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: AppPageHeader(title: 'Statistic'),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 50,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white.withAlpha(51)),
                          borderRadius: BorderRadius.circular(12)
                        ),
                        child: Timeframe(
                          selected: _selectedTimeframe,
                          onChanged: (value) {
                            setState(() {
                              _selectedTimeframe = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Chart(
                        expenses: items,
                        timeframe: _selectedTimeframe,
                      ),
                      const SizedBox(height: 20),
                      _SummaryCard(totalSpending: totalSpending),
                      const SizedBox(height: 20),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Recent Transactions',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withAlpha(30)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: transactionsContent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double totalSpending;

  const _SummaryCard({required this.totalSpending});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(50),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(90, 0, 0, 0),
            offset: Offset(0, 4),
            blurRadius: 20,
            spreadRadius: 0,
          )
        ]
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Spendings',
                  style: TextStyle(
                    color: Color(0xFFD4E2FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    wordSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Rp ${totalSpending.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Due Date 10th Oct',
                  style: TextStyle(
                    color: Color(0xFFD4E2FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  width: 100,
                  height: 25,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFAF52DE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'PAY EARLY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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

class Timeframe extends StatelessWidget {
  const Timeframe({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ExpenseTimeframe selected;
  final ValueChanged<ExpenseTimeframe> onChanged;

  static const List<ExpenseTimeframe> _items = [
    ExpenseTimeframe.oneWeek,
    ExpenseTimeframe.oneMonth,
    ExpenseTimeframe.threeMonths,
    ExpenseTimeframe.sixMonths,
    ExpenseTimeframe.oneYear,
    ExpenseTimeframe.all,
  ];

  static const double _itemWidth = 40;
  static const double _itemGap = 6;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            (_items.length * _itemWidth) + ((_items.length - 1) * _itemGap);
        final canFitAll = contentWidth <= constraints.maxWidth;

        final row = Row(
          mainAxisAlignment: canFitAll
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
          children: List.generate(_items.length, (index) {
            final timeframe = _items[index];
            final isSelected = timeframe == selected;
            return Padding(
              padding: EdgeInsets.only(right: canFitAll ? 0 : _itemGap),
              child: GestureDetector(
                onTap: () => onChanged(timeframe),
                child: Container(
                  width: _itemWidth,
                  height: 25,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFAF52DE)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      timeframe.label,
                      style: TextStyle(
                        color: Colors.white.withValues(
                          alpha: isSelected ? 1 : 0.75,
                        ),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );

        if (canFitAll) return row;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: row,
        );
      },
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis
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
              fontSize: 14,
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

String _formatAmount(double amount, TransactionType type) {
  final absValue = amount.abs().toStringAsFixed(0);
  final sign = type == TransactionType.income ? '+' : '-';
  return '$sign Rp$absValue';
}
