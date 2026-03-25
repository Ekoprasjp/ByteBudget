import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF29184A), Color(0xFF1A1036)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 22,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                isActive: currentIndex == 0,
                onPressed: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.bar_chart,
                isActive: currentIndex == 1,
                onPressed: () => onTap(1),
              ),
              Transform.translate(
                offset: const Offset(0, -22),
                child: HexagonButton(
                  isActive: currentIndex == 2,
                  onPressed: () => onTap(2),
                ),
              ),

              _NavItem(
                icon: Icons.insert_chart_outlined,
                isActive: currentIndex == 3,
                onPressed: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.person_outline,
                isActive: currentIndex == 4,
                onPressed: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;

  const _NavItem({
    required this.icon,
    required this.isActive,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF8B6BFF) : const Color(0xFF8A93B8);

    return SizedBox(
      width: 52,
      height: 52,
      child: IconButton(
        onPressed: () {
          HapticFeedback.selectionClick();
          onPressed();
        },
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
        splashRadius: 24,
        icon: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 25,
          height: 25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isActive
                ? const RadialGradient(
                    colors: [
                      Color(0x668B6BFF),
                      Color(0x228B6BFF),
                      Color(0x008B6BFF),
                    ],
                    stops: [0.1, 0.58, 1.0],
                  )
                : null,
            boxShadow: isActive
                ? const [
                    BoxShadow(
                      color: Color(0xAA8B6BFF),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Color(0x558B6BFF),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: AnimatedScale(
              scale: isActive ? 1.0 : 0.95,
              duration: const Duration(milliseconds: 50),
              curve: Curves.easeOut,
              child: Icon(icon, color: color, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}

//Hexagon Button

class HexagonButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isActive;

  const HexagonButton({super.key, required this.onPressed, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: ClipPath(
        clipper: HexagonClipper(),
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B4A97), Color(0xFF252D66)],
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x553B4A97),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.add, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.25)
      ..lineTo(w, h * 0.75)
      ..lineTo(w * 0.5, h)
      ..lineTo(0, h * 0.75)
      ..lineTo(0, h * 0.25)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
