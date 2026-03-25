import 'dart:ui';

import 'package:flutter/material.dart';

class CategoryPop extends StatefulWidget {
  final String? initialSelectedKey;

  const CategoryPop({super.key, this.initialSelectedKey});

  @override
  State<CategoryPop> createState() => _CategoryPopState();
}

class _CategoryPopState extends State<CategoryPop> {
  static const List<_CategoryItem> _items = [
    _CategoryItem(key: 'wallet', label: 'General', icon: Icons.wallet),
    _CategoryItem(
      key: 'shopping',
      label: 'Shopping',
      icon: Icons.shopping_cart,
    ),
    _CategoryItem(key: 'food', label: 'Food', icon: Icons.restaurant),
    _CategoryItem(
      key: 'transport',
      label: 'Transport',
      icon: Icons.directions_car,
    ),
    _CategoryItem(key: 'movie', label: 'Entertainment', icon: Icons.movie),
    _CategoryItem(
      key: 'health',
      label: 'Health',
      icon: Icons.health_and_safety,
    ),
    _CategoryItem(key: 'travel', label: 'Travel', icon: Icons.flight),
    _CategoryItem(key: 'education', label: 'Education', icon: Icons.school),
    _CategoryItem(
      key: 'service',
      label: 'Services',
      icon: Icons.miscellaneous_services,
    ),
  ];

  late String _selectedKey;

  @override
  void initState() {
    super.initState();
    _selectedKey = widget.initialSelectedKey ?? _items.first.key;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380, minHeight: 300),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x447C8DFF)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xAA3D2E73), Color(0xAA3A4F9B)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 22,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose your category',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Divider(color: Color(0x889A62FF), thickness: 1),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  alignment: WrapAlignment.center,
                  children: _items
                      .map(
                        (item) => _IconChip(
                          icon: item.icon,
                          isSelected: _selectedKey == item.key,
                          onTap: () {
                            setState(() {
                              _selectedKey = item.key;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 34),
                Center(
                  child: SizedBox(
                    width: 120,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 227, 130, 60),
                            Color.fromARGB(255, 227, 60, 60),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          final item = _items.firstWhere(
                            (e) => e.key == _selectedKey,
                          );
                          Navigator.of(context).pop<String>(item.key);
                        },
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _IconChip({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        height: 58,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isSelected)
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x998B6BFF),
                      Color(0x448B6BFF),
                      Color(0x008B6BFF),
                    ],
                    stops: [0.15, 0.55, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xAA8B6BFF),
                      blurRadius: 14,
                      spreadRadius: 1.2,
                    ),
                  ],
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x223B2B67),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xAAAF8CFF)
                      : const Color(0x44A576FF),
                  width: isSelected ? 1.6 : 1,
                ),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? const Color(0xFFC7ADFF)
                    : const Color(0xFFE0D3FF),
                size: 27,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem {
  final String key;
  final String label;
  final IconData icon;

  const _CategoryItem({
    required this.key,
    required this.label,
    required this.icon,
  });
}
