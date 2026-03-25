import 'package:bytebudget/core/constants/routes.dart';
import 'package:bytebudget/presentation/pages/add_transaction.dart';
import 'package:bytebudget/presentation/pages/expenses.dart';
import 'package:bytebudget/presentation/pages/home_page.dart';
import 'package:bytebudget/presentation/pages/profile.dart';
import 'package:bytebudget/presentation/pages/statistic.dart';
import 'package:bytebudget/presentation/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';

class MainNavigationPage extends StatefulWidget {
  final int initialIndex;

  const MainNavigationPage({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late int _currentIndex;
  late final PageController _pageController;
  static const _switchDuration = Duration(milliseconds: 100);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomePage(),
      Expenses(),
      AddExpenses(),
      StatisticPage(),
      Profile(),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                if (_currentIndex == index) return;
                setState(() {
                  _currentIndex = index;
                });
              },
              children: pages,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomBar(
              currentIndex: _currentIndex,
              onTap: _onTabTapped,
              onAddTap: () => Navigator.pushNamed(context, AppRoutes.addExpenses),
            ),
          ),
        ],
      ),
    );
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    _pageController.animateToPage(
      index,
      duration: _switchDuration,
      curve: Curves.easeOutCubic,
    );
  }
}